import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import '../models/note.dart';
import '../services/database_service.dart';
import '../services/widget_service.dart';
import '../services/file_backup.dart';
import '../services/google_drive_service.dart';
import '../services/settings_store.dart';
import 'settings_provider.dart';

class NotesProvider with ChangeNotifier, WidgetsBindingObserver {
  // SettingsStore-Key für die explizite Ordner-Liste (lokal, JSON-Array).
  static const String foldersKey = 'folders';
  // Zeitstempel (ISO-UTC) der letzten lokalen Ordnerlisten-Änderung. Basis für
  // den last-write-wins-Abgleich der Ordnerliste über Drive (GoogleDriveService).
  static const String foldersModifiedAtKey = 'folders_modified_at';

  List<Note> _notes = [];
  String _searchQuery = '';
  // Aktueller Ordner-Filter; leer = "Alle Notizen".
  String _selectedFolder = '';
  // Vom Nutzer angelegte Ordner (Reihenfolge/leere Ordner). Im Drawer vereint mit
  // den Ordnern, die tatsächlich in Notizen vorkommen (siehe [folders]).
  List<String> _folders = [];
  bool _isLoading = false;
  String? _error;
  Timer? _autoSyncTimer;
  Timer? _externalChangeTimer;
  Timer? _remotePullTimer;
  DateTime? _lastDbMtime;

  // Auto-Sync und Fremdänderungs-Erkennung nur auf Desktop. Android hat keine
  // separaten Sticky-Fenster-Prozesse; das Auto-Sync-Verhalten dort ist offen.
  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  NotesProvider() {
    if (_isDesktop) {
      // Erkennt Änderungen, die andere Prozesse (Sticky-Note-Fenster) in die
      // DB schreiben, und hält Hauptfenster + Drive aktuell.
      _externalChangeTimer = Timer.periodic(
        const Duration(milliseconds: 800),
        (_) => _checkExternalChanges(),
      );
    }
    // Regelmäßiger Drive-Pull auf ALLEN Plattformen, damit Änderungen anderer
    // Geräte automatisch erscheinen. Auf Android NUR im Vordergrund – siehe
    // didChangeAppLifecycleState (dort angehalten/neu gestartet).
    _startRemotePull();
    // Sofort-Sync, wenn die App in den Vordergrund zurückkehrt.
    WidgetsBinding.instance.addObserver(this);
    // Einmaliger Sync kurz nach Start: holt Änderungen anderer Geräte herein.
    Timer(const Duration(seconds: 2), _runAutoSync);
    // Explizite Ordner-Liste laden.
    _loadFolders();
  }

  void _startRemotePull() {
    _remotePullTimer?.cancel();
    _remotePullTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _runAutoSync(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // resumed: Änderungen anderer Geräte holen. paused: eigene Änderungen noch
    // schnell hochladen.
    //
    // Android: den 15-s-Pull im Hintergrund ANHALTEN. Die frühere Annahme
    // „Android pausiert Timer im Hintergrund" stimmt nicht – der Dart-Isolate
    // läuft weiter, solange das System den Prozess nicht einfriert. Auf Andis
    // Handy lief so etwa jede Minute ein Drive-Abgleich bei geschlossener App
    // (fiel 2026-10-05 auf, weil 1.31.11 dabei den Widget-Ladekreis zeigte).
    // Im Hintergrund übernimmt der stündliche WorkManager-Abgleich.
    if (state == AppLifecycleState.resumed) {
      if (Platform.isAndroid) _startRemotePull();
      _runAutoSync();
    } else if (state == AppLifecycleState.paused) {
      if (Platform.isAndroid) {
        _remotePullTimer?.cancel();
        _remotePullTimer = null;
      }
      _runAutoSync();
    }
  }

  Future<void> _checkExternalChanges() async {
    if (_isLoading) return;
    final mtime = await DatabaseService.instance.getLastModified();
    if (mtime == null) return;
    if (_lastDbMtime != null && !mtime.isAfter(_lastDbMtime!)) return;

    final hadKnownState = _lastDbMtime != null;
    await loadNotes(silent: true); // lädt neu und merkt sich _lastDbMtime
    if (hadKnownState) {
      // Fremdänderung (z.B. aus einem Sticky-Fenster) -> auch zu Drive syncen.
      _scheduleAutoSync();
    }
  }

  /// Nach einer eigenen Schreiboperation: DB-Zeitstempel merken (sonst würde die
  /// Fremdänderungs-Erkennung den eigenen Schreibvorgang erneut laden) und
  /// Auto-Sync planen.
  Future<void> _afterLocalWrite() async {
    _lastDbMtime = await DatabaseService.instance.getLastModified();
    await _writeFoldersJson(); // Ordner-Widget aktuell halten (Android)
    _scheduleAutoSync();
  }

  /// Plant einen entprellten Auto-Sync nach einer Datenänderung.
  /// Mehrere schnelle Änderungen (z.B. Tippen) lösen nur einen Sync aus.
  /// Läuft auf allen Plattformen (Android lädt dank Delta nur die geänderte
  /// Notiz hoch); nur das Fremdänderungs-Polling bleibt Desktop-exklusiv.
  void _scheduleAutoSync() {
    if (!GoogleDriveService.instance.isSignedIn) return;
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer(const Duration(seconds: 2), _runAutoSync);
  }

  Future<void> _runAutoSync() async {
    await SettingsStore.load();
    if (!(SettingsStore.getBool(SettingsProvider.autoSyncKey) ?? false)) return;
    // Sicherheitsnetz: Ging die Anmeldung verloren (z.B. App lange im Hintergrund),
    // still neu anmelden, bevor synchronisiert wird – sonst bliebe der Status bis
    // zum nächsten App-Start auf "abgemeldet".
    if (!GoogleDriveService.instance.isSignedIn) {
      await GoogleDriveService.instance.signInSilently();
    }
    final result = await GoogleDriveService.instance.synchronize();
    if (result.success) {
      await loadNotes(silent: true);
    }
    // Erkannte Konflikte hat der Sync dauerhaft vermerkt (ConflictStore); den
    // Hinweis zeigt das ConflictBanner direkt an der betroffenen Notiz (Editor
    // bzw. Sticky-Fenster) – die Notizliste braucht ihn nicht.
  }

  /// Beim ÖFFNEN einer Notiz sofort abgleichen, statt auf den 15-s-Takt bzw.
  /// den stündlichen Hintergrund-Job zu warten. Damit sieht man die Änderung
  /// des anderen Geräts möglichst noch VOR dem eigenen Tippen; der Editor
  /// übernimmt eintreffende Fremdänderungen live (solange man nicht gerade in
  /// dem Feld schreibt). Läuft im Hintergrund und blockiert das Öffnen nicht.
  void syncOnOpen() {
    // Mehrfaches Öffnen kurz hintereinander soll nicht mehrfach anstoßen; der
    // Sync selbst dedupliziert zusätzlich über seinen _inFlight-Future.
    final now = DateTime.now();
    if (_lastOpenSync != null &&
        now.difference(_lastOpenSync!) < const Duration(seconds: 3)) {
      return;
    }
    _lastOpenSync = now;
    _runAutoSync();
  }

  DateTime? _lastOpenSync;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoSyncTimer?.cancel();
    _externalChangeTimer?.cancel();
    _remotePullTimer?.cancel();
    super.dispose();
  }

  // Getters. Die sichtbare Liste kombiniert Ordner-Filter UND Suche (live
  // berechnet – kein separater _filteredNotes-Cache mehr).
  List<Note> get notes {
    Iterable<Note> result = _notes;
    if (_selectedFolder.isNotEmpty) {
      result = result.where((n) => n.folder == _selectedFolder);
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((n) =>
          n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q));
    }
    return result.toList();
  }

  List<Note> get pinnedNotes => notes.where((n) => n.isPinned).toList();
  List<Note> get unpinnedNotes => notes.where((n) => !n.isPinned).toList();

  /// Alle (nicht archivierten) Notizen OHNE Ordner-/Suchfilter. Für „vorhandene
  /// Notiz zu Ordner hinzufügen", wo der aktive Ordnerfilter gerade NICHT greifen
  /// soll (sonst wären die Kandidaten leer, sobald man im Zielordner steht).
  List<Note> get allNotes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  // --- Ordner ---

  String get selectedFolder => _selectedFolder;

  /// Alle sichtbaren Ordnernamen: explizit angelegte + solche, die tatsächlich in
  /// (nicht archivierten) Notizen vorkommen. Alphabetisch sortiert.
  List<String> get folders {
    final set = <String>{..._folders};
    for (final n in _notes) {
      if (n.folder.isNotEmpty) set.add(n.folder);
    }
    final list = set.toList();
    list.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  /// Anzahl Notizen in einem Ordner (aus der aktuell geladenen, nicht
  /// archivierten Liste).
  int folderCount(String folder) =>
      _notes.where((n) => n.folder == folder).length;

  /// Gesamtzahl (für „Alle Notizen").
  int get totalCount => _notes.length;

  void selectFolder(String folder) {
    if (_selectedFolder == folder) return;
    _selectedFolder = folder;
    notifyListeners();
  }

  Future<void> _loadFolders() async {
    await _reloadFoldersFromStore();
    notifyListeners();
  }

  /// Ordnerliste frisch aus dem SettingsStore lesen (ohne notify – Aufrufer
  /// benachrichtigen selbst). Wird auch nach jedem Sync über [loadNotes]
  /// aufgerufen, damit vom Drive adoptierte Fremd-Ordner im Drawer erscheinen.
  ///
  /// Mobil `reload()`, damit auch Ordner-Änderungen des Hintergrund-Sync-Isolates
  /// (eigene shared_preferences-Sicht) sichtbar werden – dort per-Key-Store, also
  /// unkritisch. Desktop `load()`: der Ordner-Sync läuft im selben Prozess
  /// (Hauptapp) und hat den Cache bereits aktualisiert; ein `reload()` würde nur
  /// mit den eigenen setString-Schreibvorgängen um settings.json konkurrieren.
  Future<void> _reloadFoldersFromStore() async {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        await SettingsStore.reload();
      } else {
        await SettingsStore.load();
      }
      final raw = SettingsStore.getString(foldersKey);
      final list = <String>[];
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          list.addAll(
              decoded.map((e) => e.toString()).where((e) => e.isNotEmpty));
        }
      }
      _folders = list;
    } catch (e) {
      debugPrint('Ordner laden fehlgeschlagen: $e');
    }
  }

  Future<void> _saveFolders() async {
    try {
      await SettingsStore.setString(foldersKey, jsonEncode(_folders));
      // Zeitstempel für den last-write-wins-Abgleich der Ordnerliste über Drive.
      await SettingsStore.setString(
          foldersModifiedAtKey, DateTime.now().toUtc().toIso8601String());
    } catch (e) {
      debugPrint('Ordner speichern fehlgeschlagen: $e');
    }
  }

  // Zuletzt nach folders.json geschriebener Stand (Diff-Check, s. unten).
  String? _lastFoldersJson;

  /// Schreibt die Ordnerliste (Name + Notizanzahl) nach app_flutter/folders.json,
  /// damit das Android-Homescreen-Ordner-Widget sie lesen kann, und stößt dessen
  /// Neuzeichnen an. Nur bei tatsächlicher Änderung (spart I/O + Broadcasts).
  /// Nur Android (Desktop hat kein solches Widget).
  Future<void> _writeFoldersJson() async {
    if (!Platform.isAndroid) return;
    try {
      final list = [
        for (final name in folders) {'name': name, 'count': folderCount(name)},
      ];
      final json = jsonEncode(list);
      if (json == _lastFoldersJson) return; // unverändert -> nichts tun
      _lastFoldersJson = json;
      final dir = await getApplicationDocumentsDirectory();
      await File('${dir.path}/folders.json').writeAsString(json);
      await WidgetService.instance.updateFolderWidget();
    } catch (e) {
      debugPrint('folders.json schreiben fehlgeschlagen: $e');
    }
  }

  /// Neuen (leeren) Ordner anlegen.
  Future<void> createFolder(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || _folders.contains(trimmed)) return;
    _folders.add(trimmed);
    await _saveFolders();
    await _writeFoldersJson();
    notifyListeners();
  }

  /// Ordner umbenennen: explizite Liste anpassen und alle Notizen umhängen.
  Future<void> renameFolder(String oldName, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == oldName) return;
    final idx = _folders.indexOf(oldName);
    if (idx != -1) {
      _folders[idx] = trimmed;
    } else {
      _folders.add(trimmed);
    }
    _folders = _folders.toSet().toList(); // eventuelles Duplikat mergen
    await _saveFolders();

    for (final n in _notes.where((n) => n.folder == oldName).toList()) {
      final updated = n.copyWith(folder: trimmed, modifiedAt: DateTime.now());
      await DatabaseService.instance.updateNote(updated);
      final i = _notes.indexWhere((x) => x.id == n.id);
      if (i != -1) _notes[i] = updated;
    }
    if (_selectedFolder == oldName) _selectedFolder = trimmed;
    notifyListeners();
    await WidgetService.instance.updateWidget();
    await _afterLocalWrite();
  }

  /// Ordner löschen: aus der Liste entfernen; enthaltene Notizen bleiben erhalten
  /// und wandern zu „kein Ordner" (folder = '').
  Future<void> deleteFolder(String name) async {
    _folders.remove(name);
    await _saveFolders();

    for (final n in _notes.where((n) => n.folder == name).toList()) {
      final updated = n.copyWith(folder: '', modifiedAt: DateTime.now());
      await DatabaseService.instance.updateNote(updated);
      final i = _notes.indexWhere((x) => x.id == n.id);
      if (i != -1) _notes[i] = updated;
    }
    if (_selectedFolder == name) _selectedFolder = '';
    notifyListeners();
    await WidgetService.instance.updateWidget();
    await _afterLocalWrite();
  }

  /// Eine Notiz einem Ordner zuordnen (leer = kein Ordner). Holt den Stand frisch
  /// aus der DB (nicht die evtl. veraltete In-Memory-Notiz), damit ein gleichzeitiger
  /// Sync-Pull die Zuordnung nicht auf altem Inhalt vornimmt und die Operation
  /// nicht ins Leere läuft, falls die Liste gerade neu geladen wurde.
  Future<bool> setNoteFolder(String id, String folder) async {
    Note? note = await DatabaseService.instance.getNoteById(id);
    if (note == null) {
      final i = _notes.indexWhere((n) => n.id == id);
      if (i == -1) return false;
      note = _notes[i];
    }
    if (note.folder == folder) return true;
    return await updateNote(note.copyWith(folder: folder));
  }

  // Notizen laden
  Future<void> loadNotes({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      _notes = await DatabaseService.instance.getAllNotes();
      _lastDbMtime = await DatabaseService.instance.getLastModified();
      // Ordnerliste mitziehen: der Sync kann eine Fremd-Ordnerliste adoptiert
      // haben. Vor _writeFoldersJson, damit dessen JSON die neuen Ordner enthält.
      await _reloadFoldersFromStore();
      await _writeFoldersJson(); // Ordner-Widget nach (Sync-)Neuladen aktualisieren
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Laden der Notizen: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Notiz hinzufügen
  Future<Note?> addNote({
    required String title,
    required String content,
    String color = '#FFFDE7',
    String type = 'text',
    String autopoolData = '',
    String? folder,
  }) async {
    try {
      final note = Note(
        title: title,
        content: content,
        color: color,
        type: type,
        autopoolData: autopoolData,
        // Ohne explizite Angabe im aktuell gewählten Ordner anlegen (leer = kein
        // Ordner), damit eine neue Notiz dort erscheint, wo man gerade ist.
        folder: folder ?? _selectedFolder,
      );

      await DatabaseService.instance.insertNote(note);
      _notes.insert(0, note);

      notifyListeners();
      
      // Widget aktualisieren
      await WidgetService.instance.updateWidget();

      await _afterLocalWrite();
      return note;
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Hinzufügen: $e');
      notifyListeners();
      return null;
    }
  }

  // Notiz aktualisieren
  Future<bool> updateNote(Note note) async {
    try {
      final updatedNote = note.copyWith(modifiedAt: DateTime.now());
      await DatabaseService.instance.updateNote(updatedNote);

      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = updatedNote;
        _sortNotes();
      }

      notifyListeners();

      // Widget aktualisieren
      await WidgetService.instance.updateWidget();

      await _afterLocalWrite();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Aktualisieren: $e');
      notifyListeners();
      return false;
    }
  }

  // Notiz löschen
  Future<bool> deleteNote(String id) async {
    try {
      await DatabaseService.instance.deleteNote(id);
      _notes.removeWhere((n) => n.id == id);

      notifyListeners();

      // Widget aktualisieren
      await WidgetService.instance.updateWidget();

      await _afterLocalWrite();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Löschen: $e');
      notifyListeners();
      return false;
    }
  }

  // Notiz anheften/lösen
  Future<bool> togglePin(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    final updatedNote = note.copyWith(isPinned: !note.isPinned);
    return await updateNote(updatedNote);
  }

  // Notiz archivieren
  Future<bool> archiveNote(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    final updatedNote = note.copyWith(isArchived: true);
    
    try {
      await DatabaseService.instance.updateNote(updatedNote);
      _notes.removeWhere((n) => n.id == id);

      notifyListeners();

      await _afterLocalWrite();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Archivieren: $e');
      notifyListeners();
      return false;
    }
  }

  // Archivierte Notizen laden (für den Archiv-Bildschirm). Liegen nicht in der
  // sichtbaren Liste, daher direkt aus der DB.
  Future<List<Note>> getArchivedNotes() =>
      DatabaseService.instance.getArchivedNotes();

  // Archivierte Notiz wiederherstellen: isArchived zurücksetzen, frischer
  // modifiedAt-Stempel (damit die Änderung synct) und zurück in die Liste.
  Future<bool> unarchiveNote(String id) async {
    try {
      final note = await DatabaseService.instance.getNoteById(id);
      if (note == null) return false;
      final updated =
          note.copyWith(isArchived: false, modifiedAt: DateTime.now());
      await DatabaseService.instance.updateNote(updated);

      _notes.removeWhere((n) => n.id == id);
      _notes.insert(0, updated);
      _sortNotes();

      notifyListeners();
      await WidgetService.instance.updateWidget();
      await _afterLocalWrite();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Wiederherstellen (Archiv): $e');
      notifyListeners();
      return false;
    }
  }

  // Gelöschte Notiz wiederherstellen (Stand stammt aus dem Drive-Verlauf):
  // lokal neu anlegen, eventuellen lokalen Tombstone löschen und auf Drive den
  // Tombstone entfernen + frischen Stand hochladen, damit der nächste Sync sie
  // nicht erneut löscht. Frischer modifiedAt > deletedAt = gewinnt last-write-wins.
  Future<bool> restoreDeletedNote(Note snapshot) async {
    try {
      final restored =
          snapshot.copyWith(isArchived: false, modifiedAt: DateTime.now());
      await DatabaseService.instance.insertOrUpdateNotes([restored]);
      await DatabaseService.instance.clearDeletion(restored.id);
      await GoogleDriveService.instance.restoreDeletedNoteRemote(restored);

      await loadNotes(silent: true);
      _scheduleAutoSync();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Fehler beim Wiederherstellen (gelöscht): $e');
      notifyListeners();
      return false;
    }
  }

  /// Inhalt einer Sicherungsdatei mit allen Notizen (samt Archiv) und Ordnern,
  /// bei gesetztem [password] verschlüsselt.
  Future<Uint8List> buildFileBackup({String? password}) async =>
      FileBackup.build(
          await DatabaseService.instance.getAllNotes(includeArchived: true),
          folders,
          password: password);

  /// Sicherungsdatei einspielen: ergänzt und aktualisiert, löscht nie.
  Future<FileBackupPlan> restoreFileBackup(FileBackupData data) async {
    final db = DatabaseService.instance;
    final plan = FileBackup.plan(
        data.notes, await db.getAllNotes(includeArchived: true));
    var changed = [...plan.added, ...plan.updated];
    final drive = GoogleDriveService.instance;
    // Ohne Drive bleiben die Änderungszeiten aus der Datei erhalten.
    if (drive.isSignedIn || await drive.getLastSyncTime() != null) {
      changed = FileBackup.restamp(changed, DateTime.now());
    }
    if (changed.isNotEmpty) await db.insertOrUpdateNotes(changed);
    for (final n in plan.added) {
      await db.clearDeletion(n.id);
    }

    await _reloadFoldersFromStore();
    final missing =
        data.folders.toSet().difference(_folders.toSet()).toList();
    if (missing.isNotEmpty) {
      _folders.addAll(missing);
      await _saveFolders();
    }

    await loadNotes(silent: true);
    await WidgetService.instance.updateWidget();
    await _afterLocalWrite();
    unawaited(drive.removeTombstones({for (final n in plan.added) n.id}));
    return plan;
  }

  // Farbe ändern
  Future<bool> changeColor(String id, String color) async {
    final note = _notes.firstWhere((n) => n.id == id);
    final updatedNote = note.copyWith(color: color);
    return await updateNote(updatedNote);
  }

  // Suche (Filterung passiert live im notes-Getter, kombiniert mit dem Ordner).
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  void _sortNotes() {
    _notes.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.modifiedAt.compareTo(a.modifiedAt);
    });
  }

  // Notiz nach ID finden
  Note? getNoteById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  // Fehler zurücksetzen
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Alle Notizen neu laden (nach Sync)
  Future<void> refreshNotes() async {
    await loadNotes();
  }
}
