import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show BoxWidthStyle;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import '../models/note.dart';
import '../models/text_format.dart';
import '../models/autopool.dart';
import '../models/shopping_list.dart';
import '../services/database_service.dart';
import '../services/sticky_note_service.dart';
import '../services/google_drive_service.dart';
import '../services/settings_store.dart';
import '../services/spell_check_service.dart';
import '../providers/settings_provider.dart';
import '../providers/notes_provider.dart' show NotesProvider;
import '../widgets/autopool_table.dart';
import '../widgets/shopping_list_view.dart';
import '../widgets/color_picker.dart';
import '../widgets/conflict_banner.dart';
import '../widgets/find_bar.dart';
import '../widgets/format_bar.dart';
import '../widgets/formatted_text_controller.dart';
import '../widgets/note_context_menu.dart';
import '../widgets/print_menu.dart';
import '../widgets/sheet_body.dart';
import '../widgets/version_history.dart';
import '../utils/date_display.dart';
import '../utils/edit_history.dart';
import '../utils/prozess_start.dart';
import '../utils/sync_text.dart';

/// Sprache der Notizzettel-Fenster. Jedes Fenster ist ein eigener Prozess ohne
/// SettingsProvider → die Sprache kommt aus `settings.json` (Schreiber ist die
/// Hauptapp): main() setzt sie vor runApp, das Fenster liest sie bei jedem
/// Abgleich neu (wie die Schriftgröße), damit ein Sprachwechsel im Hauptfenster
/// auch offene Notizzettel umstellt. `StickyNoteApp` baut darauf auf.
final ValueNotifier<Locale> stickyLocale = ValueNotifier(const Locale('de'));

class StickyNoteScreen extends StatefulWidget {
  final String noteId;

  const StickyNoteScreen({super.key, required this.noteId});

  @override
  State<StickyNoteScreen> createState() => _StickyNoteScreenState();
}

class _StickyNoteScreenState extends State<StickyNoteScreen>
    with WindowListener {
  // Unsichtbar (die Überschrift steht in der Fenster-Titelleiste), führt aber
  // deren Formatierung mit, damit Speichern sie nicht verliert.
  late FormattedTextController _titleController;
  // Textnotizen: zeigt die Formatierung (seit 1.36.0) und führt sie beim
  // Tippen mit. Formatiert wird nur im Editor des Hauptfensters.
  late FormattedTextController _contentController;
  // Formatierung beim Laden/letzten Speichern – nur bei echter Änderung
  // speichern (kein modifiedAt-Bump).
  String _formatBaseline = '';
  // Kennzeichen eines Undo-Schnappschusses MIT Formatierung (Zeichen 0 kommt
  // in Notiztext nicht vor). Ohne Formatierung ist der Schnappschuss wie bisher
  // der reine Text.
  static final String _fmtMark = String.fromCharCode(0);
  // Textformatierung (Testfunktion) eingeschaltet? Aus settings.json, wie die
  // Schriftgröße – die Hauptapp ist der Schreiber.
  bool _textFormatting = false;
  // Rechtschreibprüfung (seit 1.39.0), Schalter aus der Hauptapp.
  bool _spellCheck = false;
  // Ist dieses Fenster gerade das aktive? Nur dann zeigt der Notizzettel die
  // Formatleiste (wie die Windows-Kurznotizen) – inaktive Zettel bleiben
  // aufgeräumt. Fenster-Ereignisse plus Abfrage im 1-s-Takt, weil die
  // Ereignisse unter Linux nicht zuverlässig kommen.
  bool _windowActive = false;
  final FocusNode _contentFocus = FocusNode();
  // Suche in der Notiz (Strg+F, seit 1.47.0), nur bei Textnotizen.
  bool _findOpen = false;
  final GlobalKey<FindBarState> _findBar = GlobalKey();
  // Autopool-Tabelle (nur bei type=='autopool'). Über den Key liest/setzt das
  // Fenster den Tabellenstand (z.B. externe Sync-Änderungen einspielen).
  final GlobalKey<AutopoolTableState> _autopoolKey =
      GlobalKey<AutopoolTableState>();
  String _autopoolJson = '';
  // Einkaufsliste (nur bei type=='shopping'), analog zur Autopool-Tabelle:
  // gleiche Key-API (currentJson/setData/hasFocus). Beide strukturierten Typen
  // liegen im selben Feld note.autopoolData.
  final GlobalKey<ShoppingListViewState> _shoppingKey =
      GlobalKey<ShoppingListViewState>();
  String _shoppingJson = '';
  Note? _note;
  bool _isLoading = true;
  bool _syncing = false;
  // Drive-Login-Status; bei false werden Sync-Button und Zeit durchgestrichen.
  // Wird im 1-s-Poll aktualisiert (der stille Login läuft async beim Start).
  bool _isSignedIn = false;
  double _fontScale = 1.0;
  Timer? _saveTimer;
  Timer? _pollTimer;
  Timer? _stickyAutoSyncTimer;
  Timer? _stickyPullTimer;
  Timer? _boundsSaveTimer;
  // Zuletzt gespeicherte Fenster-Lage – um nur bei echter Änderung zu schreiben.
  Rect? _lastSavedBounds;
  // Nur Linux: Lage erst speichern, wenn das Fenster die beim Start angeforderte
  // Größe wirklich hat (siehe StickyNoteService.pruefeStartLage).
  bool _startLageOffen = Platform.isLinux;
  final DateTime _gestartet = DateTime.now();
  DateTime? _letztesNachsetzen;
  int _nachsetzVersuche = 0;

  // Zeitpunkt der letzten echten Tastatureingabe in diesem Fenster.
  //
  // WARUM NICHT `FocusNode.hasFocus` (war real ein Bug bis 1.31.3): Der Fokus
  // bleibt in Flutter gesetzt, auch wenn das Fenster längst im Hintergrund
  // liegt – „fokussiert" heißt also NICHT „tippt gerade". Ein Sticky-Fenster,
  // in das irgendwann einmal geklickt wurde, hat dauerhaft `hasFocus == true`.
  // Damit wurde jede Fremdänderung als „nicht übernehmen, der Nutzer tippt"
  // behandelt, `_note` aber trotzdem auf die neue Fassung gesetzt → der nächste
  // `_saveNote()` sah einen Unterschied und schrieb den ALTEN Fensterinhalt mit
  // frischem `modifiedAt` zurück. Ergebnis: Der PC überschrieb im 15-s-Takt
  // Änderungen anderer Geräte, und auf dem Handy kam berechtigt Konflikt um
  // Konflikt. Deshalb zählt jetzt die letzte Eingabe, nicht der Fokus.
  DateTime? _lastTyped;

  /// Wird gerade wirklich getippt? Nur dann darf eine Fremdänderung den
  /// Fensterinhalt NICHT überschreiben.
  bool get _isTypingNow =>
      _lastTyped != null &&
      DateTime.now().difference(_lastTyped!) < const Duration(seconds: 5);

  // Lokale Rückgängig-Funktion (nur Inhalt; Titel steckt in der Fenstertitelleiste).
  // Ein Schritt je Wort, je Einfügen/Löschen/Formatieren und je Tipp-Pause,
  // bis zu 1000 Schritte (seit 1.40.2, siehe EditHistory). Autopool und
  // Einkaufsliste: ein Schritt je Pause wie bisher.
  final EditHistory<String> _history =
      EditHistory('', sizeOf: (s) => s.length);
  Timer? _undoCheckpointTimer;
  bool _restoringSnapshot = false;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  void initState() {
    super.initState();
    _titleController = FormattedTextController(isTitle: true);
    _contentController = FormattedTextController();
    _isSignedIn = GoogleDriveService.instance.isSignedIn;
    if (_isDesktop) {
      windowManager.addListener(this);
      // Eigene PID hinterlegen, damit die Hauptapp dieses Widget nicht doppelt öffnet.
      StickyNoteService.instance.markStickyOpen(widget.noteId);
      // Externe Änderungen (Sync, Hauptfenster) live übernehmen.
      _pollTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          _checkExternalUpdate();
          _pollWindowActive();
        },
      );
      // Selbstständig von Drive ziehen (falls Hauptfenster geschlossen ist).
      _stickyPullTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _runStickyAutoSync(),
      );
      // Fenster-Lage periodisch sichern. Wichtig v.a. auf Linux: dort feuern die
      // onWindowMoved/onWindowResized/onWindowClose-Events nicht zuverlässig, und
      // beim Reboot wird der Prozess hart beendet (kein sauberes Close) → ohne
      // dieses Polling würde die zuletzt eingestellte Größe/Position nie gemerkt.
      _boundsSaveTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => _saveBounds(),
      );
    }
    _loadNote();
    _loadFontScale();
  }

  Future<void> _loadFontScale() async {
    // Prozesssicher aus settings.json (Hauptapp ist der Schreiber). reload() für
    // den aktuellen Stand – die Hauptapp kann Schriftgröße/Sprache geändert haben.
    await SettingsStore.reload();
    final scale =
        SettingsStore.getDouble(SettingsProvider.noteFontScaleKey) ?? 1.0;
    if (mounted && scale != _fontScale) setState(() => _fontScale = scale);
    final formatting =
        SettingsStore.getBool(SettingsProvider.textFormattingKey) ?? false;
    if (mounted && formatting != _textFormatting) {
      setState(() => _textFormatting = formatting);
      _pollWindowActive();
    }
    final spellCheck =
        SettingsStore.getBool(SettingsProvider.spellCheckKey) ?? false;
    if (mounted && spellCheck != _spellCheck) {
      setState(() => _spellCheck = spellCheck);
    }
    stickyLocale.value = SettingsProvider.storedLocale();
  }

  // Fenstertitel bzw. Menü-Überschrift: Notiztitel, sonst „Notiz" in der
  // eingestellten Sprache.
  String _windowTitle(Note note) => note.title.isNotEmpty
      ? note.title
      : AppLocalizations.of(context)!.noteTypeNote;

  // Automatischer Sync aus dem Sticky-Fenster (nur bei aktivem Auto-Sync).
  Future<void> _runStickyAutoSync() async {
    if (!_isDesktop || _syncing) return;
    await SettingsStore.reload();
    if (!(SettingsStore.getBool(SettingsProvider.autoSyncKey) ?? false)) return;
    if (!GoogleDriveService.instance.isSignedIn) return;
    await _saveNote();
    final result = await GoogleDriveService.instance.synchronize();
    if (result.success && mounted) {
      await _checkExternalUpdate();
    }
  }

  // Übernimmt externe Änderungen an dieser Notiz, ohne aktives Tippen zu stören.
  Future<void> _checkExternalUpdate() async {
    if (_isLoading) return;
    _loadFontScale(); // Schriftgröße-Änderung aus der Hauptapp live übernehmen
    // An-/Abmeldung der Hauptapp übernehmen: Dieser Prozess meldet sich nur
    // einmal beim Start an und bekäme sonst bis zum Schließen des Fensters nichts
    // davon mit (war real ein Bug – Widget blieb „nicht angemeldet").
    await GoogleDriveService.instance.syncSignInWithStore();
    if (!mounted) return;
    // Login-Status live nachziehen (Durchstreichen von Sync-Button/Zeit).
    final signedIn = GoogleDriveService.instance.isSignedIn;
    if (mounted && signedIn != _isSignedIn) {
      setState(() => _isSignedIn = signedIn);
    }
    final note = await DatabaseService.instance.getNoteById(widget.noteId);
    if (!mounted) return;

    // Notiz wurde extern gelöscht (z.B. via Sync) -> Fenster schließen.
    if (note == null) {
      _pollTimer?.cancel();
      if (_isDesktop) await windowManager.close();
      return;
    }

    // Autopool: Tabellendaten extern übernehmen (nur wenn nicht gerade getippt),
    // plus Farbe/Titel. content ist abgeleitet -> nicht vergleichen.
    if (note.isAutopool) {
      final dataChanged = note.autopoolData != _note?.autopoolData;
      final colorChanged = note.color != _note?.color;
      final titleChanged = note.title != _note?.title;
      if (!dataChanged && !colorChanged && !titleChanged) return;
      if (dataChanged && !_isTypingNow) {
        _autopoolJson = note.autopoolData;
        _autopoolKey.currentState?.setData(note.autopoolData);
      }
      if (titleChanged) _titleController.text = note.title;
      setState(() => _note = note);
      if (_isDesktop) {
        await windowManager.setTitle(_windowTitle(note));
      }
      return;
    }

    // Einkaufsliste: analog zur Autopool-Tabelle die Struktur extern übernehmen
    // (nur wenn nicht gerade getippt), plus Farbe/Titel.
    if (note.isShopping) {
      final dataChanged = note.autopoolData != _note?.autopoolData;
      final colorChanged = note.color != _note?.color;
      final titleChanged = note.title != _note?.title;
      if (!dataChanged && !colorChanged && !titleChanged) return;
      if (dataChanged && !_isTypingNow) {
        _shoppingJson = note.autopoolData;
        _shoppingKey.currentState?.setData(note.autopoolData);
      }
      if (titleChanged) _titleController.text = note.title;
      setState(() => _note = note);
      if (_isDesktop) {
        await windowManager.setTitle(_windowTitle(note));
      }
      return;
    }

    final contentChanged = note.content != _contentController.text;
    final formatChanged = note.autopoolData != _note?.autopoolData;
    final colorChanged = note.color != _note?.color;
    final titleChanged = note.title != _note?.title;
    if (!contentChanged && !formatChanged && !colorChanged && !titleChanged) {
      return;
    }

    // Inhalt nur ersetzen, wenn nicht gerade getippt wird.
    if ((contentChanged || formatChanged) && !_isTypingNow) {
      // Text und Formatierung gemeinsam übernehmen.
      _contentController.setTextAndFormat(
        note.content,
        note.autopoolData,
        // Schreibmarke NICHT ans Ende setzen – sonst scrollt eine lange Notiz
        // bei jeder Fremdänderung nach unten (siehe NoteEditorScreen).
        selection: _keptSelection(_contentController, note.content),
      );
      _titleController.setTextAndFormat(note.title, note.autopoolData);
      _formatBaseline = _noteFormatData();
      // Rückgängig beginnt beim fremden Stand neu (siehe EditHistory.reset).
      _undoCheckpointTimer?.cancel();
      _history.reset(_textSnapshot());
    }
    // Titel-Controller (nicht sichtbar) für korrektes Speichern aktuell halten.
    if (titleChanged) _titleController.text = note.title;

    setState(() => _note = note); // Hintergrundfarbe aktualisieren
    if (_isDesktop) {
      await windowManager.setTitle(_windowTitle(note));
    }
  }

  Future<void> _loadNote() async {
    try {
      _note = await DatabaseService.instance.getNoteById(widget.noteId);
      if (_note != null) {
        final isText = !_note!.isAutopool && !_note!.isShopping;
        _titleController.setTextAndFormat(
            _note!.title, isText ? _note!.autopoolData : '');
        _contentController.setTextAndFormat(
          _note!.content,
          isText ? _note!.autopoolData : '',
          // Schreibmarke an den Anfang (siehe _keptSelection): sonst setzt
          // Flutter sie beim Fokussieren ans Textende und scrollt dorthin.
          selection: const TextSelection.collapsed(offset: 0),
        );
        _formatBaseline = _noteFormatData();
        _autopoolJson = _note!.autopoolData;
        _shoppingJson = _note!.autopoolData;
        _undoCheckpointTimer?.cancel();
        _history.reset(isText ? _textSnapshot() : _note!.autopoolData);
        if (_isDesktop) {
          await windowManager.setTitle(_windowTitle(_note!));
        }
      }
    } catch (e) {
      debugPrint('Fehler beim Laden: $e');
    }
    setState(() => _isLoading = false);
  }

  // Fensterposition/-größe merken. Wird sowohl von den Fenster-Events als auch
  // vom periodischen Timer aufgerufen → nur bei echter Änderung schreiben.
  Future<void> _saveBounds() async {
    if (!_isDesktop) return;
    try {
      // Minimiertes Fenster NIE speichern: Windows liefert dafür die
      // Platzhalter-Lage -32000/-32000 in Titelleisten-Größe. Landet die in der
      // Zustandsdatei, öffnet das Widget künftig unsichtbar außerhalb des
      // Bildschirms (siehe StickyNoteService.isPlausibleBounds).
      if (await windowManager.isMinimized()) return;
      final bounds = await windowManager.getBounds();
      // Zusätzliche Absicherung, falls isMinimized() den Zustand verpasst.
      if (!StickyNoteService.isPlausibleBounds(bounds)) return;
      if (_startLageOffen && !_startLageBestaetigt(bounds)) return;
      final last = _lastSavedBounds;
      if (last != null &&
          (last.left - bounds.left).abs() < 1 &&
          (last.top - bounds.top).abs() < 1 &&
          (last.width - bounds.width).abs() < 1 &&
          (last.height - bounds.height).abs() < 1) {
        return; // unverändert
      }
      _lastSavedBounds = bounds;
      await StickyNoteService.instance.saveBounds(widget.noteId, bounds);
    } catch (e) {
      debugPrint('Fenster-Bounds speichern fehlgeschlagen: $e');
    }
  }

  // Linux: Hat das Fenster die beim Start angeforderte Größe? Steht es noch auf
  // der Runner-Größe (Fenstermanager war beim Start beschäftigt), die
  // Lage höchstens einmal pro Sekunde erneut anfordern und nichts speichern –
  // sonst ginge der Zettel auch beim nächsten Start groß auf.
  bool _startLageBestaetigt(Rect bounds) {
    final service = StickyNoteService.instance;
    final pruefung = StickyNoteService.pruefeStartLage(
        bounds.size, service.startSize, DateTime.now().difference(_gestartet));
    if (pruefung != StartLage.nachsetzen) {
      _startLageOffen = false;
      // Nach dem Nachsetzen steht das Fenster meist 1 px zu hoch (siehe unten):
      // zum Schluss die genaue Größe, sonst wüchse der Zettel bei jedem Hänger
      // um 1 px.
      if (pruefung == StartLage.passt &&
          _nachsetzVersuche > 0 &&
          bounds.size != service.startSize) {
        _setzeStartLage(service.startSize);
      }
      return true;
    }
    final jetzt = DateTime.now();
    final zuletzt = _letztesNachsetzen;
    if (zuletzt == null ||
        jetzt.difference(zuletzt) >= const Duration(seconds: 1)) {
      _letztesNachsetzen = jetzt;
      // Abwechselnd 1 px höher: GTK schickt eine Größe, die es schon angefordert
      // hat, nicht noch einmal an den Fenstermanager – dieselbe Anforderung
      // bliebe wirkungslos (in WSL gesehen: Fenster blieb auf Runner-Größe). 1 px liegt
      // in der Toleranz von pruefeStartLage.
      _nachsetzVersuche++;
      _setzeStartLage(Size(service.startSize.width,
          service.startSize.height + (_nachsetzVersuche.isOdd ? 1 : 0)));
    }
    return false;
  }

  // Beim Start angeforderte Lage (gespeicherte Position, falls vorhanden) mit
  // dieser Größe erneut anfordern.
  void _setzeStartLage(Size groesse) {
    final ziel = StickyNoteService.instance.startBounds;
    if (ziel != null) {
      windowManager.setBounds(ziel.topLeft & groesse);
    } else {
      windowManager.setSize(groesse);
    }
  }

  @override
  void onWindowMoved() => _saveBounds();

  @override
  void onWindowResized() => _saveBounds();

  @override
  void onWindowClose() => _saveBounds();

  @override
  void onWindowFocus() => _setWindowActive(true);

  @override
  void onWindowBlur() => _setWindowActive(false);

  void _setWindowActive(bool active) {
    if (mounted && active != _windowActive) {
      setState(() => _windowActive = active);
    }
  }

  // Absicherung zu den Fenster-Ereignissen (unter Linux unzuverlässig): nur
  // nötig, solange die Formatierung eingeschaltet ist.
  Future<void> _pollWindowActive() async {
    if (!_isDesktop || !_textFormatting) return;
    try {
      _setWindowActive(await windowManager.isFocused());
    } catch (_) {}
  }

  // Strg+B/I/U im Notizzettel (wie im Editor), danach speichern.
  void _formatShortcut(VoidCallback action) {
    action();
    _onTextChanged();
  }

  @override
  void dispose() {
    if (_isDesktop) {
      windowManager.removeListener(this);
    }
    _pollTimer?.cancel();
    _stickyAutoSyncTimer?.cancel();
    _stickyPullTimer?.cancel();
    _boundsSaveTimer?.cancel();
    _saveTimer?.cancel();
    _undoCheckpointTimer?.cancel();
    _saveNote();
    _contentFocus.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // Echte Eingabe -> schützt den Fensterinhalt kurzzeitig vor Fremdänderungen.
    if (!_restoringSnapshot) _lastTyped = DateTime.now();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _saveNote);
    // Nach dem Tippen automatisch syncen (entprellt).
    _stickyAutoSyncTimer?.cancel();
    _stickyAutoSyncTimer =
        Timer(const Duration(seconds: 2), _runStickyAutoSync);
    // Rückgängig-Verlauf (beim Wiederherstellen selbst nichts eintragen).
    if (!_restoringSnapshot) _recordChange();
    // Undo-Button-Status aktualisieren.
    if (mounted) setState(() {});
  }

  // Aktueller Stand für Undo: bei Autopool/Einkaufsliste die jeweilige JSON,
  // sonst der Text.
  String get _currentSnapshot {
    if (_note?.isAutopool == true) {
      return _autopoolKey.currentState?.currentJson ?? _autopoolJson;
    }
    if (_note?.isShopping == true) {
      return _shoppingKey.currentState?.currentJson ?? _shoppingJson;
    }
    return _textSnapshot();
  }

  // Formatierung der ganzen Notiz (Überschrift + Text) für autopoolData.
  String _noteFormatData() =>
      FormattedTextController.noteFormatData(_titleController, _contentController);

  // Undo-Stand einer Textnotiz: der Text, bei Formatierung deren Daten (die
  // den Text enthalten) mit vorangestelltem Kennzeichen.
  String _textSnapshot() {
    final data = _contentController.formatData;
    return data.isEmpty ? _contentController.text : '$_fmtMark$data';
  }

  void _applyTextSnapshot(String target, TextSelection selection) {
    if (target.startsWith(_fmtMark)) {
      final data = target.substring(1);
      _contentController.setTextAndFormat(TextFormat.textOf(data), data,
          selection: selection);
    } else {
      _contentController.setTextAndFormat(target, '', selection: selection);
    }
  }

  // Änderung in den Rückgängig-Verlauf eintragen: bei Text je Wort, je
  // Einfügen/Löschen/Formatieren; immer auch nach einer Tipp-Pause.
  void _recordChange() {
    final now = _currentSnapshot;
    final before = _history.last;
    if (now == before) return;
    EditKind? kind; // Autopool/Einkaufsliste: nur die Pause zählt
    if (_note?.isAutopool != true && _note?.isShopping != true) {
      final a = _snapshotText(before);
      final b = _snapshotText(now);
      kind = a == b ? EditKind.other : classifyEdit(a, b);
    }
    _history.changed(now, kind: kind);
    _undoCheckpointTimer?.cancel();
    _undoCheckpointTimer = Timer(const Duration(seconds: 1), () {
      _history.commit();
      if (mounted) setState(() {});
    });
  }

  // Text eines Rückgängig-Stands (mit Formatierung: aus deren Daten).
  static String _snapshotText(String snapshot) => snapshot.startsWith(_fmtMark)
      ? TextFormat.textOf(snapshot.substring(1))
      : snapshot;

  bool get _canUndo => _history.canUndo(_currentSnapshot);

  bool get _canRedo => _history.canRedo;

  // Letzten Schritt zurücknehmen (Knopf oder Strg+Z); der verlassene Stand
  // wandert auf den Wiederholen-Stapel.
  void _undo() {
    _undoCheckpointTimer?.cancel();
    final current = _currentSnapshot;
    final target = _history.undo(current);
    if (target != null) _applySnapshot(target, current);
  }

  // Zurückgenommenen Schritt wiederherstellen (Knopf, Strg+Y, Strg+Umschalt+Z).
  void _redo() {
    _undoCheckpointTimer?.cancel();
    final current = _currentSnapshot;
    final target = _history.redo();
    if (target != null) _applySnapshot(target, current);
  }

  // Stand in das Inhaltsfeld schreiben und speichern + syncen (onChanged feuert
  // bei programmatischer Änderung nicht von selbst).
  void _applySnapshot(String target, String from) {
    _restoringSnapshot = true;
    if (_note?.isAutopool == true || _note?.isShopping == true) {
      // Autopool/Einkaufsliste: Struktur-Stand setzen (setData feuert kein
      // onChanged) und Speichern + Sync selbst anstoßen.
      if (_note?.isAutopool == true) {
        _autopoolJson = target;
        _autopoolKey.currentState?.setData(target);
      } else {
        _shoppingJson = target;
        _shoppingKey.currentState?.setData(target);
      }
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(milliseconds: 500), _saveNote);
      _stickyAutoSyncTimer?.cancel();
      _stickyAutoSyncTimer =
          Timer(const Duration(seconds: 2), _runStickyAutoSync);
      _restoringSnapshot = false;
      if (mounted) setState(() {});
      return;
    }
    // Schreibmarke an die geänderte Stelle (vorher immer ans Textende).
    _applyTextSnapshot(
        target,
        caretAfterChange(_snapshotText(from), _snapshotText(target),
            _contentController.selection));
    _onTextChanged();
    _restoringSnapshot = false;
  }

  /// Bisherige Schreibmarke beibehalten, auf die neue Textlänge begrenzt
  /// (siehe NoteEditorScreen – verhindert das Springen ans Textende).
  static TextSelection _keptSelection(
      TextEditingController controller, String newText) {
    final offset = controller.selection.baseOffset;
    if (offset < 0) return const TextSelection.collapsed(offset: 0);
    return TextSelection.collapsed(offset: offset.clamp(0, newText.length));
  }

  Future<void> _saveNote() async {
    if (_note == null) return;
    final newTitle = _titleController.text;
    // Autopool: Quelle ist die Tabelle (JSON); content wird daraus als lesbarer
    // Text erzeugt. Ohne echte Änderung NICHT speichern (kein modifiedAt-Bump).
    if (_note!.isAutopool) {
      final json = _autopoolKey.currentState?.currentJson ?? _autopoolJson;
      _autopoolJson = json;
      if (newTitle == _note!.title && json == _note!.autopoolData) return;
      final content = AutopoolData.fromJsonString(json).toDisplayText();
      final updated = _note!
          .copyWith(title: newTitle, content: content, autopoolData: json);
      await DatabaseService.instance.updateNote(updated);
      _note = updated;
      return;
    }
    // Einkaufsliste: Quelle ist die Liste (JSON); content wird daraus als
    // lesbarer Text erzeugt. Ohne echte Änderung NICHT speichern.
    if (_note!.isShopping) {
      final json = _shoppingKey.currentState?.currentJson ?? _shoppingJson;
      _shoppingJson = json;
      if (newTitle == _note!.title && json == _note!.autopoolData) return;
      final content = ShoppingListData.fromJsonString(json).toDisplayText();
      final updated = _note!
          .copyWith(title: newTitle, content: content, autopoolData: json);
      await DatabaseService.instance.updateNote(updated);
      _note = updated;
      return;
    }
    final newContent = _contentController.text;
    // Formatierung mitführen: Sie enthält den Text, zu dem sie gehört, ändert
    // sich also bei Textänderungen in formatierten Notizen mit.
    final newFormat = _noteFormatData();
    final formatChanged = newFormat != _formatBaseline;
    // Ohne echte Änderung NICHT speichern – sonst würde modifiedAt unnötig auf
    // "jetzt" gesetzt (verfälscht die Änderungszeit und gewinnt fälschlich beim
    // Sync gegen Änderungen anderer Geräte).
    if (newTitle == _note!.title &&
        newContent == _note!.content &&
        !formatChanged) {
      return;
    }
    final updatedNote = _note!.copyWith(
      title: newTitle,
      content: newContent,
      autopoolData: formatChanged ? newFormat : null,
    );
    _formatBaseline = newFormat;
    await DatabaseService.instance.updateNote(updatedNote);
    _note = updatedNote;
  }

  // Tabellenänderung (Autopool): entprellt speichern + syncen + Undo-Checkpoint.
  void _onAutopoolChanged(String json) {
    if (!_restoringSnapshot) _lastTyped = DateTime.now();
    _autopoolJson = json;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _saveNote);
    _stickyAutoSyncTimer?.cancel();
    _stickyAutoSyncTimer =
        Timer(const Duration(seconds: 2), _runStickyAutoSync);
    if (!_restoringSnapshot) _recordChange();
    if (mounted) setState(() {});
  }

  // Listenänderung (Einkaufsliste): identisch zu _onAutopoolChanged, nur die
  // Quelle ist die Einkaufsliste.
  void _onShoppingChanged(String json) {
    if (!_restoringSnapshot) _lastTyped = DateTime.now();
    _shoppingJson = json;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _saveNote);
    _stickyAutoSyncTimer?.cancel();
    _stickyAutoSyncTimer =
        Timer(const Duration(seconds: 2), _runStickyAutoSync);
    if (!_restoringSnapshot) _recordChange();
    if (mounted) setState(() {});
  }

  // --- Optionen-Menü des Widget-Fensters ---------------------------------
  //
  // Gleiche Möglichkeiten wie das Dreipunkte-Menü des Editors in der Hauptapp.
  // Erreichbar über den ⋮-Knopf der Leiste und per Rechtsklick auf die Leiste.
  //
  // Achtung: Das Sticky-Fenster ist ein EIGENER Prozess ohne NotesProvider – es
  // schreibt direkt über den DatabaseService. Und es darf `settings.json` NICHT
  // schreiben (siehe CLAUDE.md), deshalb lässt sich hier nur in EXISTIERENDE
  // Ordner verschieben; neue Ordner legt man in der Hauptapp an.
  Future<void> _showMoreOptions() async {
    if (_note == null) return;
    // Anstehende Eingaben sichern, damit das Menü auf dem aktuellen Stand
    // arbeitet (z.B. Drucken).
    _saveTimer?.cancel();
    await _saveNote();
    if (!mounted) return;
    final note = _note!;
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SheetBody(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _windowTitle(note),
                  style: Theme.of(sheetContext)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                    note.isPinned ? Icons.push_pin_outlined : Icons.push_pin),
                title: Text(note.isPinned ? l10n.unpin : l10n.pin),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _togglePin();
                },
              ),
              ListTile(
                leading: const Icon(Icons.widgets),
                title: Text(l10n.unpinWidget),
                subtitle: Text(l10n.stickyClosesWindow),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _unpinWidget();
                },
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(l10n.color),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickColor();
                },
              ),
              ListTile(
                leading: const Icon(Icons.drive_file_move_outlined),
                title: Text(l10n.moveToFolder),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _moveToFolder();
                },
              ),
              ListTile(
                leading: const Icon(Icons.print_outlined),
                title: Text(l10n.printExport),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showPrintMenu(context, _note ?? note);
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(l10n.versionHistory),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showVersions();
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(l10n.settings),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openSettings();
                },
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: Text(l10n.openMainMenu),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openMainApp();
                },
              ),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(l10n.archive),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _archiveNote();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outlined, color: Colors.red),
                title: Text(l10n.delete,
                    style: const TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete();
                },
              ),
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.createdAt(
                          DateDisplay.long(sheetContext, note.createdAt)),
                      style: Theme.of(sheetContext)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.modifiedAt(
                          DateDisplay.long(sheetContext, note.modifiedAt)),
                      style: Theme.of(sheetContext)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Notiz-Eigenschaft ändern und speichern (Farbe/Anheften/Ordner/Archiv).
  // Der Sticky-Prozess schreibt direkt in die DB; der eigene Auto-Sync lädt die
  // Änderung anschließend hoch.
  Future<void> _applyNoteChange(Note updated) async {
    await DatabaseService.instance.updateNote(updated);
    if (!mounted) return;
    setState(() => _note = updated);
    _stickyAutoSyncTimer?.cancel();
    _stickyAutoSyncTimer =
        Timer(const Duration(seconds: 2), _runStickyAutoSync);
  }

  /// Frühere Versionen aus dem Drive-Verlauf. Das Sticky-Fenster ist ein
  /// eigener Prozess OHNE NotesProvider – deshalb wird das Wiederherstellen
  /// hier selbst erledigt (direkt über den DatabaseService) und die Anzeige
  /// danach aktualisiert.
  Future<void> _showVersions() async {
    final note = _note;
    if (note == null) return;
    await showVersionHistory(
      context,
      note,
      onRestore: (version) async {
        final current = _note ?? note;
        final restored = current.copyWith(
          title: version.title,
          content: version.content,
          autopoolData: version.autopoolData,
        );
        await _applyNoteChange(restored);
        if (!mounted) return;
        // Eingabefelder/Tabelle auf den wiederhergestellten Stand setzen.
        _titleController.text = restored.title;
        if (restored.isAutopool) {
          _autopoolJson = restored.autopoolData;
          _autopoolKey.currentState?.setData(restored.autopoolData);
        } else if (restored.isShopping) {
          _shoppingJson = restored.autopoolData;
          _shoppingKey.currentState?.setData(restored.autopoolData);
        } else {
          _contentController.setTextAndFormat(
              restored.content, restored.autopoolData);
          _titleController.setTextAndFormat(
              restored.title, restored.autopoolData);
          _formatBaseline = _noteFormatData();
        }
        _undoCheckpointTimer?.cancel();
        _history.changed(
            (restored.isAutopool || restored.isShopping)
                ? restored.autopoolData
                : _textSnapshot(),
            kind: EditKind.other);
      },
    );
  }

  Future<void> _togglePin() async {
    final note = _note;
    if (note == null) return;
    await _applyNoteChange(note.copyWith(isPinned: !note.isPinned));
  }

  Future<void> _pickColor() async {
    final note = _note;
    if (note == null) return;
    final newColor =
        await showColorPickerSheet(context, currentColor: note.color);
    if (newColor == null || !mounted) return;
    await _applyNoteChange((_note ?? note).copyWith(color: newColor));
  }

  // Widget lösen: aus der Widget-Liste nehmen und das Fenster schließen.
  Future<void> _unpinWidget() async {
    await StickyNoteService.instance.setWidget(widget.noteId, false);
    await _closeWindow();
  }

  Future<void> _archiveNote() async {
    final note = _note;
    if (note == null) return;
    _saveTimer?.cancel();
    await DatabaseService.instance.updateNote(note.copyWith(isArchived: true));
    // Archivierte Notiz gehört nicht mehr auf den Desktop.
    await StickyNoteService.instance.setWidget(widget.noteId, false);
    await _runStickyAutoSync();
    await _closeWindow();
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.deleteNote),
        content: Text(l10n.deleteNoteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    _saveTimer?.cancel();
    await DatabaseService.instance.deleteNote(widget.noteId);
    await StickyNoteService.instance.setWidget(widget.noteId, false);
    await _runStickyAutoSync();
    await _closeWindow();
  }

  // Fenster schließen (der Poll-Timer würde es sonst gleich wieder tun, wenn die
  // Notiz weg ist – hier aber sofort und kontrolliert).
  Future<void> _closeWindow() async {
    _saveTimer?.cancel();
    _pollTimer?.cancel();
    try {
      await windowManager.destroy();
    } catch (e) {
      debugPrint('Fenster schließen fehlgeschlagen: $e');
    }
  }

  // In einen bestehenden Ordner verschieben. Die Ordnerliste kommt aus den
  // Einstellungen (nur gelesen!) plus den Ordnern, die in Notizen vorkommen.
  Future<void> _moveToFolder() async {
    final note = _note;
    if (note == null) return;
    final folders = <String>{};
    try {
      await SettingsStore.reload();
      final raw = SettingsStore.getString(NotesProvider.foldersKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          folders.addAll(
              decoded.map((e) => e.toString()).where((e) => e.isNotEmpty));
        }
      }
    } catch (e) {
      debugPrint('Ordnerliste lesen fehlgeschlagen: $e');
    }
    try {
      for (final n in await DatabaseService.instance.getAllNotes()) {
        if (n.folder.isNotEmpty) folders.add(n.folder);
      }
    } catch (e) {
      debugPrint('Ordner aus Notizen lesen fehlgeschlagen: $e');
    }
    final list = folders.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SheetBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.moveToFolder,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.folder_off_outlined),
              title: Text(l10n.noFolder),
              trailing: note.folder.isEmpty ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(ctx, ''),
            ),
            for (final f in list)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(f, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: note.folder == f ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, f),
              ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.stickyNoFoldersYet,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    final current = _note ?? note;
    if (selected == current.folder) return;
    await _applyNoteChange(current.copyWith(folder: selected));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(selected.isEmpty
          ? l10n.removedFromFolderSnack
          : l10n.movedToFolderSnack(selected)),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  // Öffnet die Hauptapp (Notizliste) als eigenen Prozess. `--show-main` erzwingt
  // das Hauptfenster, sonst würde der neue Prozess sich gemäß Start-Logik (nur
  // Widgets) sofort wieder beenden.
  Future<void> _openMainApp() async {
    if (!_isDesktop) return;
    try {
      await starteEigenstaendig(Platform.resolvedExecutable, const ['--show-main']);
    } catch (e) {
      debugPrint('Hauptfenster öffnen fehlgeschlagen: $e');
    }
  }

  // Öffnet die Einstellungen in der Hauptapp (eigener Prozess, --show-settings).
  // Bewusst NICHT im Sticky-Prozess anzeigen: ein Sticky-Prozess darf keine
  // Settings-Prefs schreiben (würde mit veraltetem prefs-Snapshot Werte der
  // Hauptapp überschreiben – siehe CLAUDE.md).
  Future<void> _openSettings() async {
    if (!_isDesktop) return;
    try {
      await starteEigenstaendig(
          Platform.resolvedExecutable, const ['--show-settings']);
    } catch (e) {
      debugPrint('Einstellungen öffnen fehlgeschlagen: $e');
    }
  }

  // Hinweis, wenn nicht bei Drive angemeldet (Sync-Button/Zeit durchgestrichen).
  void _showNotSignedIn() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.notSignedIn),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Manueller Sync direkt aus dem Sticky-Fenster (z.B. wenn das Hauptfenster zu ist).
  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    _saveTimer?.cancel();
    await _saveNote(); // aktuellen Stand sichern, dann syncen
    final result = await GoogleDriveService.instance.synchronize();
    if (!mounted) return;
    await _checkExternalUpdate(); // ggf. neuen Stand übernehmen
    if (!mounted) return;
    setState(() => _syncing = false);
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(syncFailureText(AppLocalizations.of(context)!, result)),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  // Lesbare Textfarbe je nach Helligkeit der Notizfarbe.
  Color get _textColor =>
      ThemeData.estimateBrightnessForColor(_parseColor(_note!.color)) ==
              Brightness.dark
          ? Colors.white
          : Colors.black87;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Rechtschreibprüfung (seit 1.39.0) nur für den Text von Textnotizen –
    // die Überschrift steht hier in der Titelleiste des Fensters.
    _contentController.configureSpellCheck(
      _spellCheck && _note != null && !_note!.isAutopool && !_note!.isShopping
          ? SpellingService.instance
          : null,
      spellLanguageFor(Localizations.localeOf(context)),
    );

    if (_note == null) {
      return Scaffold(
        body: Center(
          child: Text(AppLocalizations.of(context)!.noteNotFound),
        ),
      );
    }

    final backgroundColor = _parseColor(_note!.color);

    // Der Titel steht in der Fenster-Titelleiste (window_manager.setTitle),
    // daher hier nur Toolbar + Notiz-Inhalt – keine doppelte Überschrift.
    final isText = !_note!.isAutopool && !_note!.isShopping;
    return FindShortcuts(
      onFind: isText ? _openFind : null,
      isOpen: _findOpen && isText,
      onNext: () => _findBar.currentState?.next(),
      onPrevious: () => _findBar.currentState?.previous(),
      onClose: () => _findBar.currentState?.close(),
      child: Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          if (_isDesktop) _buildToolbar(),
          // Hinweis, wenn beim Abgleich eine Änderung überschrieben wurde.
          ConflictBanner(
            note: _note,
            onShowVersions: _showVersions,
            compact: true,
          ),
          if (_findOpen && isText)
            FindBar(
              key: _findBar,
              fields: [FindField(_contentController, _contentFocus)],
              noteColor: backgroundColor,
              foreground: _textColor,
              margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
              onClosed: () => setState(() => _findOpen = false),
            ),
          // Schlüssel: Mit und ohne Suchleiste dasselbe Textfeld.
          Expanded(
            key: const ValueKey('noteBody'),
            child: _note!.isAutopool
                ? SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                    child: AutopoolTable(
                      key: _autopoolKey,
                      initialData: _autopoolJson,
                      onChanged: _onAutopoolChanged,
                      textColor: _textColor,
                      fontScale: _fontScale,
                    ),
                  )
                : _note!.isShopping
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                        child: ShoppingListView(
                          key: _shoppingKey,
                          initialData: _shoppingJson,
                          onChanged: _onShoppingChanged,
                          textColor: _textColor,
                          fontScale: _fontScale,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                        child: CallbackShortcuts(
                          // Strg+Z/Y wie die Knöpfe (vorher eigener Verlauf
                          // des Textfelds von Flutter).
                          bindings: {
                            const SingleActivator(LogicalKeyboardKey.keyZ,
                                control: true): _undo,
                            const SingleActivator(LogicalKeyboardKey.keyY,
                                control: true): _redo,
                            const SingleActivator(LogicalKeyboardKey.keyZ,
                                control: true, shift: true): _redo,
                            if (_textFormatting) ...{
                                  const SingleActivator(LogicalKeyboardKey.keyB,
                                          control: true):
                                      () => _formatShortcut(
                                          _contentController.toggleBold),
                                  const SingleActivator(LogicalKeyboardKey.keyI,
                                          control: true):
                                      () => _formatShortcut(
                                          _contentController.toggleItalic),
                                  const SingleActivator(LogicalKeyboardKey.keyU,
                                          control: true):
                                      () => _formatShortcut(
                                          _contentController.toggleUnderline),
                                },
                          },
                          child: TextField(
                          controller: _contentController,
                          focusNode: _contentFocus,
                          style: TextStyle(
                            fontSize: 14 * _fontScale,
                            color: _textColor,
                            height: 1.5,
                          ),
                          // Zeilenhöhe an der eingestellten Schriftgröße festnageln
                          // (wie im Editor), damit eingefügter Text mit Fallback-
                          // Schrift-Zeichen die Zeilen nicht höher macht.
                          // Mit Größenstufen (Formatierung) nur Mindesthöhe,
                          // sonst überlappen große Zeilen.
                          strutStyle: StrutStyle(
                            fontSize: 14 * _fontScale,
                            height: 1.5,
                            forceStrutHeight: !_contentController.hasSizes,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                AppLocalizations.of(context)!.contentHint,
                            hintStyle: TextStyle(
                                color: _textColor.withValues(alpha: 0.35)),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          maxLines: null,
                          expands: true,
                          // Markierung eng an den Text legen (Flutter-Default ist
                          // .max → markiert sonst die ganze Zeile bis zum Rand mit).
                          selectionWidthStyle: BoxWidthStyle.tight,
                          contextMenuBuilder: buildNoteContextMenu,
                          onChanged: (_) => _onTextChanged(),
                        ),
                        ),
                      ),
          ),
          // Formatleiste (Testfunktion), nur im aktiven Fenster und nur bei
          // Textnotizen.
          if (_textFormatting &&
              _windowActive &&
              !_note!.isAutopool &&
              !_note!.isShopping)
            FormatBar(
              controller: _contentController,
              background: Color.alphaBlend(
                  Colors.black.withValues(alpha: 0.06), backgroundColor),
              foreground: _textColor,
              onFormatted: _onTextChanged,
            ),
        ],
      ),
      ),
    );
  }

  // Strg+F: Suchleiste öffnen bzw. zurück in den Suchbegriff springen.
  void _openFind() {
    if (_findOpen) {
      _findBar.currentState?.start();
    } else {
      setState(() => _findOpen = true);
    }
  }

  // Obere Leiste: Rückgängig/Wiederholen (links) – Zeit, Sync, Einstellungen,
  // Hauptmenü (rechts). Das Haus-Symbol bewusst ganz rechts, damit die Leiste
  // einheitlich rechtsbündig zu den Aktions-Buttons der übrigen Ansichten ist.
  Widget _buildToolbar() {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      // Rechtsklick auf die Leiste öffnet dasselbe Optionen-Menü wie der
      // ⋮-Knopf. (Im Textfeld selbst bleibt das normale Text-Kontextmenü –
      // Ausschneiden/Kopieren/Einfügen – erhalten.)
      onSecondaryTap: _showMoreOptions,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
        child: Row(
          children: [
            // Rückgängig/Wiederholen (für Text und Autopool-Tabelle).
            // TextFieldTapRegion: Ein Klick darauf nimmt dem Textfeld nicht den
            // Fokus – die Schreibmarke bleibt an der geänderten Stelle.
            TextFieldTapRegion(
                child: _toolButton(
                    Icons.undo, l10n.undo, _canUndo ? _undo : null)),
            TextFieldTapRegion(
                child: _toolButton(
                    Icons.redo, l10n.redo, _canRedo ? _redo : null)),
            // Zeit-Anzeige ist zugleich Sync-Auslöser (wie der Sync-Button rechts).
            // Nicht angemeldet -> durchgestrichen + Hinweis statt Sync.
            // Nimmt den freien Platz und wird bei großer Systemschrift kleiner,
            // statt den ⋮-Knopf aus dem schmalen Fenster zu schieben.
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Tooltip(
                  message: _isSignedIn ? l10n.sync : l10n.notSignedIn,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: _syncing
                        ? null
                        : (_isSignedIn ? _syncNow : _showNotSignedIn),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          DateDisplay.shortDayTime(
                              context, _note!.modifiedAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: _textColor.withValues(alpha: 0.6),
                            decoration: _isSignedIn
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            _buildSyncButton(),
            // Hauptmenü (öffnet die Hauptapp-Notizliste).
            _toolButton(Icons.home_outlined, l10n.openMainMenu, _openMainApp),
            // Alle weiteren Aktionen (wie das Dreipunkte-Menü im Editor):
            // Farbe, Ordner, Drucken, Archivieren, Löschen, Einstellungen …
            _toolButton(Icons.more_vert, l10n.moreOptions, _showMoreOptions),
          ],
        ),
      ),
    );
  }

  // Einheitlicher Icon-Button für die Toolbar (etwas größer als zuvor).
  Widget _toolButton(IconData icon, String tooltip, VoidCallback? onPressed) {
    return IconButton(
      iconSize: 22,
      padding: const EdgeInsets.all(6),
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(),
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon,
          size: 22,
          color: _textColor.withValues(alpha: onPressed == null ? 0.25 : 0.7)),
    );
  }

  Widget _buildSyncButton() {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      iconSize: 22,
      padding: const EdgeInsets.all(6),
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(),
      tooltip: _isSignedIn ? l10n.sync : l10n.notSignedIn,
      onPressed: _syncing ? null : (_isSignedIn ? _syncNow : _showNotSignedIn),
      icon: _syncing
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: _textColor.withValues(alpha: 0.7)),
            )
          // Nicht angemeldet -> durchgestrichenes Icon (sync_disabled).
          : Icon(_isSignedIn ? Icons.sync : Icons.sync_disabled,
              size: 22, color: _textColor.withValues(alpha: 0.7)),
    );
  }
}
