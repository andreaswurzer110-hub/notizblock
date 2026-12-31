import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show BoxWidthStyle;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../models/text_format.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../services/google_drive_service.dart';
import '../services/spell_check_service.dart';
import '../services/sticky_note_service.dart';
import '../widgets/color_picker.dart';
import '../widgets/conflict_banner.dart';
import '../widgets/editor_tab.dart';
import '../widgets/fill_down_column.dart';
import '../widgets/find_bar.dart';
import '../widgets/note_context_menu.dart';
import '../widgets/folder_picker.dart';
import '../widgets/format_bar.dart';
import '../widgets/formatted_text_controller.dart';
import '../widgets/print_menu.dart';
import '../widgets/selection_scroll_guard.dart';
import '../widgets/sheet_body.dart';
import '../widgets/version_history.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'archive_screen.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import '../utils/date_display.dart';
import '../utils/edit_history.dart';
import '../utils/sync_text.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  // true, wenn der Editor direkt aus einem (Android-)Widget geöffnet wurde:
  // dann ist er der einzige Screen -> Zurück verlässt die App, Menü-Button führt
  // zur Hauptansicht.
  final bool openedFromWidget;
  // Vorbelegung für eine NEUE Notiz (z.B. per „Teilen" aus einer anderen App
  // übernommener Text samt Link). Bei [note] != null ohne Wirkung.
  final String? initialTitle;
  final String? initialContent;

  const NoteEditorScreen({
    super.key,
    this.note,
    this.openedFromWidget = false,
    this.initialTitle,
    this.initialContent,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen>
    with WidgetsBindingObserver {
  // Überschrift seit 1.37.0 ebenfalls formatierbar (eigener Teil der
  // gespeicherten Formatierung, siehe TextFormat.loadTitle).
  late FormattedTextController _titleController;
  late FormattedTextController _contentController;
  // Textformatierung (1.36.0): nur bei Textnotizen. Andere Typen nutzen das
  // Feld autopoolData für ihre Struktur – das darf der Text-Editor (der z.B.
  // aus einem Widget heraus auch eine Einkaufsliste als Text zeigen kann)
  // niemals überschreiben.
  late final bool _supportsFormat;
  // Formatierung beim Laden/letzten Speichern (normalisiert, siehe
  // FormattedTextController.formatData) – nur bei echter Abweichung speichern,
  // sonst gäbe es einen modifiedAt-Bump ohne Änderung.
  String _formatBaseline = '';
  // autopoolData der zuletzt bekannten Fassung der Notiz – erkennt
  // Formatierungs-Änderungen von außen (Notizzettel, Abgleich, Verlauf).
  String _formatSeen = '';
  bool _hasSizes = false;
  bool _titleHasSizes = false;
  late String _selectedColor;
  late bool _isPinned;
  // Ordner der Notiz (lokaler Zustand wie Farbe/Anheften). Beim Speichern
  // geschrieben. Neue Notiz startet im aktuell gewählten Ordner.
  late String _folder;
  bool _hasChanges = false;
  bool _syncing = false;
  bool _applyingExternal = false;
  Timer? _saveDebounce;
  DateTime? _lastShownModified;
  // Die tatsächlich in der DB liegende Notiz. Für neue Notizen anfangs null;
  // nach dem ersten Speichern gesetzt, damit weitere Speichervorgänge die
  // gleiche Notiz AKTUALISIEREN statt neu anzulegen (verhindert Duplikate).
  Note? _currentNote;
  // Serialisiert Speichervorgänge, damit zwei schnelle Auslöser nicht beide
  // eine neue Notiz anlegen.
  Future<void>? _saveChain;
  final FocusNode _titleFocus = FocusNode();
  final FocusNode _contentFocus = FocusNode();
  // Scrollfläche der Seite: Der SelectionScrollGuard braucht dieselbe Instanz,
  // um beim Markieren selbst (und gebremst) mitzuscrollen.
  final ScrollController _pageScroll = ScrollController();
  NotesProvider? _notesProvider;
  // Tab-Modus (Desktop, 1.38.0): der Tab, in dem dieser Editor steckt; null =
  // eigene Seite wie bisher.
  EditorTab? _tab;

  // Lokale Rückgängig-Funktion: nur für die offene Notiz, nicht persistent.
  // Ein Schritt je Wort, je Einfügen/Löschen/Formatieren und je Tipp-Pause,
  // bis zu 1000 Schritte (seit 1.40.2, siehe EditHistory).
  late EditHistory<_EditorSnapshot> _history;
  Timer? _undoCheckpointTimer;
  bool _restoringSnapshot = false;
  // Zuletzt gebauter Zustand der Knöpfe Rückgängig/Wiederholen – neu gebaut
  // wird nur bei einem Wechsel, nicht bei jedem Zeichen.
  bool _undoShown = false;
  bool _redoShown = false;
  // Suche in der Notiz (Strg+F, seit 1.47.0).
  bool _findOpen = false;
  final GlobalKey<FindBarState> _findBar = GlobalKey();
  // Stand der Notiz, den der Editor zuletzt aus der Datenbank übernommen oder
  // selbst gespeichert hat. Nur was davon abweicht, ist eine Fremdänderung.
  Note? _seenNote;

  bool get isNewNote => widget.note == null;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  void initState() {
    super.initState();
    _supportsFormat = widget.note == null || widget.note!.type == 'text';
    _formatSeen = widget.note?.autopoolData ?? '';
    _titleController = FormattedTextController(
      text: widget.note?.title ?? widget.initialTitle ?? '',
      formatData: _supportsFormat ? _formatSeen : '',
      isTitle: true,
    );
    _contentController = FormattedTextController(
      text: widget.note?.content ?? widget.initialContent ?? '',
      formatData: _supportsFormat ? _formatSeen : '',
    );
    _formatBaseline = _noteFormatData();
    _hasSizes = _contentController.hasSizes;
    _titleHasSizes = _titleController.hasSizes;
    // Schreibmarke bewusst an den ANFANG: Ohne gesetzte Position stellt Flutter
    // sie beim Fokussieren ans Textende und scrollt dorthin – eine lange Notiz
    // stünde dann sofort am unteren Ende.
    _titleController.selection = const TextSelection.collapsed(offset: 0);
    _contentController.selection = const TextSelection.collapsed(offset: 0);
    _selectedColor = widget.note?.color ?? '#FFFDE7';
    _isPinned = widget.note?.isPinned ?? false;
    _folder = widget.note?.folder ??
        context.read<NotesProvider>().selectedFolder;
    _lastShownModified = widget.note?.modifiedAt;
    _currentNote = widget.note;
    _seenNote = widget.note;
    _history = EditHistory(_snapshot(),
        sizeOf: (s) => s.title.length + s.content.length);

    WidgetsBinding.instance.addObserver(this);
    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
    _titleController.addListener(_onFormatMaybeChanged);
    _contentController.addListener(_onFormatMaybeChanged);
    // Die Formatleiste wirkt auf das Feld mit dem Cursor.
    _titleFocus.addListener(_onFieldFocusChanged);
    _contentFocus.addListener(_onFieldFocusChanged);

    // Beim Öffnen einer bestehenden Notiz sofort abgleichen, damit Änderungen
    // vom anderen Gerät möglichst noch vor dem eigenen Tippen ankommen (der
    // Editor übernimmt sie live, solange das Feld nicht fokussiert ist).
    if (!isNewNote) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<NotesProvider>().syncOnOpen();
      });
    }

    // Neue Notiz mit vorbelegtem Text (per „Teilen" übernommen): sofort anlegen,
    // damit sie auch dann existiert, wenn der Nutzer die App direkt wieder
    // verlässt. Die Listener oben feuern für den Startwert nicht.
    if (isNewNote &&
        ((widget.initialTitle?.isNotEmpty ?? false) ||
            (widget.initialContent?.isNotEmpty ?? false))) {
      _hasChanges = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _saveNote();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App geht in den Hintergrund/wird beendet -> ungesicherte Änderungen noch
    // schreiben (sonst gehen neue Notizen verloren, wenn der Editor nicht über
    // den Zurück-Pfad verlassen wird).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      if (_hasChanges) _saveNote();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tab == null) {
      _tab = EditorTab.of(context);
      _tab?.registerFlush(_flushForTab);
    }
    // Standard-Farbe für neue Notizen aus Einstellungen
    if (isNewNote && _selectedColor == '#FFFDE7') {
      final settings = context.read<SettingsProvider>();
      _selectedColor = settings.defaultNoteColor;
    }

    // Live-Aktualisierung bei externen Änderungen (z.B. aus Sticky-Fenstern)
    final provider = context.read<NotesProvider>();
    if (provider != _notesProvider) {
      _notesProvider?.removeListener(_onExternalNoteChange);
      _notesProvider = provider;
      _notesProvider!.addListener(_onExternalNoteChange);
    }
  }

  // Übernimmt externe Änderungen an dieser Notiz, ohne aktives Tippen zu stören.
  void _onExternalNoteChange() {
    if (isNewNote || !mounted) return;
    final note = _notesProvider?.getNoteById(widget.note!.id);
    if (note == null) return;

    // Titel/Inhalt nur ersetzen, wenn das Feld nicht fokussiert ist
    // (sonst würde es die gerade getippte Eingabe überschreiben).
    //
    // WICHTIG – die Schreibmarke NICHT ans Ende setzen: Das Textfeld steckt in
    // einer scrollbaren Seite; sitzt die Marke am Ende, scrollt Flutter sie ins
    // Bild und eine lange Notiz springt beim Öffnen ganz nach unten. Seit dem
    // „Abgleich beim Öffnen" (1.30.0) trifft das regelmäßig, weil kurz nach dem
    // Öffnen ein Sync durchläuft; auf Windows zusätzlich durch das 0,8-s-Polling
    // auf Fremdänderungen (war real ein Bug). Stattdessen die bisherige Position
    // behalten (auf die neue Länge begrenzt).
    // Nur echte Fremdänderungen übernehmen (bis 1.40.1 ein Fehler): Der
    // Provider meldet sich auch nach jedem eigenen Speichern, bei jedem
    // Abgleich und beim Neuladen. Stand die Notiz dort noch auf dem Stand vor
    // der letzten eigenen Änderung – etwa gleich nach „Rückgängig“, dessen
    // Speichern noch aussteht, während der Knopf dem Feld den Fokus genommen
    // hatte –, schrieb der Editor diesen alten Stand zurück ins Feld, und
    // „Rückgängig“ war verpufft. Solange eigenes Speichern aussteht, gewinnt
    // die eigene Eingabe (wie beim Tippen im Feld).
    final seen = _seenNote;
    final foreign = seen == null ||
        note.title != seen.title ||
        note.content != seen.content ||
        (_supportsFormat && note.autopoolData != seen.autopoolData);
    if (foreign && !(_saveDebounce?.isActive ?? false)) {
      _applyForeignNote(note);
    }
    final colorChanged = note.color != _selectedColor && !_hasChanges;
    // Neu rendern, wenn sich Farbe ODER die angezeigte Änderungszeit ändert.
    if (colorChanged || note.modifiedAt != _lastShownModified) {
      _lastShownModified = note.modifiedAt;
      setState(() {
        if (colorChanged) _selectedColor = note.color;
      });
    }
  }

  // Fremdänderung (anderes Gerät, Notizzettel-Fenster) in die Felder
  // übernehmen – ein Feld mit Cursor nicht (sonst überschriebe sie die gerade
  // getippte Eingabe), es holt sie später nach.
  void _applyForeignNote(Note note) {
    _applyingExternal = true;
    final formatChanged = _supportsFormat && note.autopoolData != _formatSeen;
    var appliedFormat = formatChanged;
    if (!_titleFocus.hasFocus &&
        (note.title != _titleController.text || formatChanged)) {
      if (_supportsFormat) {
        _titleController.setTextAndFormat(
          note.title,
          note.autopoolData,
          selection: _keptSelection(_titleController, note.title),
        );
      } else {
        _titleController.value = TextEditingValue(
          text: note.title,
          selection: _keptSelection(_titleController, note.title),
        );
      }
    } else if (formatChanged) {
      appliedFormat = false; // Überschrift wird gerade bearbeitet
    }
    if (!_contentFocus.hasFocus &&
        (note.content != _contentController.text || formatChanged)) {
      if (_supportsFormat) {
        // Text und Formatierung gemeinsam übernehmen.
        _contentController.setTextAndFormat(
          note.content,
          note.autopoolData,
          selection: _keptSelection(_contentController, note.content),
        );
      } else {
        _contentController.value = TextEditingValue(
          text: note.content,
          selection: _keptSelection(_contentController, note.content),
        );
      }
    } else if (formatChanged) {
      appliedFormat = false; // Text wird gerade bearbeitet
    }
    // Erst als gesehen merken, wenn beide Felder sie übernommen haben – sonst
    // holt das gerade bearbeitete Feld sie beim Verlassen nach.
    if (appliedFormat) {
      _formatSeen = note.autopoolData;
      _formatBaseline = _noteFormatData();
    }
    _applyingExternal = false;
    // Rückgängig beginnt beim fremden Stand neu (siehe EditHistory.reset).
    final now = _snapshot();
    if (now != _history.last) {
      _undoCheckpointTimer?.cancel();
      _history.reset(now);
      _refreshUndoButtons(now);
    }
    // Gesehen ist die Fremdänderung erst, wenn beide Felder sie zeigen.
    if (_titleController.text == note.title &&
        _contentController.text == note.content &&
        (!_supportsFormat || note.autopoolData == _formatSeen)) {
      _seenNote = note;
    }
  }

  /// Bisherige Schreibmarke beibehalten, auf die neue Textlänge begrenzt.
  /// Ist keine gesetzt (Feld noch nie angetippt), bleibt sie am Anfang – so
  /// springt eine lange Notiz nicht nach unten.
  static TextSelection _keptSelection(
      TextEditingController controller, String newText) {
    final offset = controller.selection.baseOffset;
    if (offset < 0) return const TextSelection.collapsed(offset: 0);
    return TextSelection.collapsed(
        offset: offset.clamp(0, newText.length));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveDebounce?.cancel();
    _undoCheckpointTimer?.cancel();
    _notesProvider?.removeListener(_onExternalNoteChange);
    _titleController.removeListener(_onTextChanged);
    _contentController.removeListener(_onTextChanged);
    _titleController.removeListener(_onFormatMaybeChanged);
    _contentController.removeListener(_onFormatMaybeChanged);
    _titleFocus.removeListener(_onFieldFocusChanged);
    _contentFocus.removeListener(_onFieldFocusChanged);
    _titleController.dispose();
    _contentController.dispose();
    _titleFocus.dispose();
    _contentFocus.dispose();
    _pageScroll.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // Externe Übernahme (Sync/anderes Fenster) markiert die Notiz NICHT als
    // geändert – sonst würde sie beim Schließen unnötig neu gespeichert (bump).
    if (_applyingExternal) return;
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
    // Schon beim Tippen automatisch speichern (entprellt), damit der Auto-Sync
    // zeitnah hochlädt und nichts verloren geht. Auch neue Notizen: nach dem
    // ersten Speichern merkt sich `_currentNote` die Notiz -> kein Duplikat.
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) _saveNote();
    });
    // Rückgängig-Verlauf: ein Schritt je Wort, je Einfügen/Löschen/Formatieren
    // und je Tipp-Pause (siehe EditHistory). Beim Wiederherstellen selbst
    // nichts eintragen. Reine Bewegungen der Schreibmarke (der Listener meldet
    // auch die) ändern nichts – früher leerten sie den Wiederholen-Stapel.
    if (!_restoringSnapshot) {
      final now = _snapshot();
      final before = _history.last;
      if (now != before) {
        final titleChanged = now.title != before.title;
        final contentChanged = now.content != before.content;
        var kind = EditKind.other; // Formatieren, beide Felder
        Object? field;
        if (titleChanged != contentChanged) {
          field = titleChanged ? _titleController : _contentController;
          kind = titleChanged
              ? classifyEdit(before.title, now.title)
              : classifyEdit(before.content, now.content);
        }
        _history.changed(now, kind: kind, field: field);
        _undoCheckpointTimer?.cancel();
        _undoCheckpointTimer = Timer(const Duration(seconds: 1), () {
          _history.commit();
          _refreshUndoButtons();
        });
        _refreshUndoButtons(now);
      }
    }
  }

  // Text mit Größenstufen braucht eine mitwachsende Zeilenhöhe (siehe
  // strutStyle im Build) – bei jedem Wechsel neu bauen.
  void _onFormatMaybeChanged() {
    final hasSizes = _contentController.hasSizes;
    final titleHasSizes = _titleController.hasSizes;
    if ((hasSizes != _hasSizes || titleHasSizes != _titleHasSizes) &&
        mounted) {
      setState(() {
        _hasSizes = hasSizes;
        _titleHasSizes = titleHasSizes;
      });
    }
  }

  // Leiste neu bauen, wenn der Cursor zwischen Überschrift und Text wechselt.
  void _onFieldFocusChanged() {
    if (mounted) setState(() {});
  }

  // Feld, auf das die Formatleiste wirkt: Überschrift, solange sie den
  // Cursor hat, sonst der Notiztext.
  FormattedTextController get _formatTarget =>
      _titleFocus.hasFocus ? _titleController : _contentController;

  // Formatierung der ganzen Notiz (Überschrift + Text) für autopoolData.
  String _noteFormatData() =>
      FormattedTextController.noteFormatData(_titleController, _contentController);

  // Momentaufnahme für Rückgängig: Titel, Text und Formatierung.
  _EditorSnapshot _snapshot() => _EditorSnapshot(
      _titleController.text,
      _contentController.text,
      _contentController.styles,
      _titleController.styles);

  bool get _canUndo => _history.canUndo(_snapshot());

  bool get _canRedo => _history.canRedo;

  // Knöpfe Rückgängig/Wiederholen neu bauen, wenn sich ihr Zustand ändert
  // (nicht bei jedem Zeichen den ganzen Editor).
  void _refreshUndoButtons([_EditorSnapshot? current]) {
    if (!mounted) return;
    final undo = _history.canUndo(current ?? _snapshot());
    if (undo != _undoShown || _history.canRedo != _redoShown) {
      setState(() {});
    }
  }

  // Letzten Schritt zurücknehmen (Knopf oder Strg+Z); der verlassene Stand
  // wandert auf den Wiederholen-Stapel.
  void _undo() {
    _undoCheckpointTimer?.cancel();
    final current = _snapshot();
    final target = _history.undo(current);
    if (target != null) _applySnapshot(target, current);
  }

  // Zurückgenommenen Schritt wiederherstellen (Knopf, Strg+Y, Strg+Umschalt+Z).
  void _redo() {
    _undoCheckpointTimer?.cancel();
    final current = _snapshot();
    final target = _history.redo();
    if (target != null) _applySnapshot(target, current);
  }

  // Stand in die Felder schreiben (Speichern läuft über _onTextChanged an).
  // Die Schreibmarke steht danach an der geänderten Stelle.
  void _applySnapshot(_EditorSnapshot target, _EditorSnapshot from) {
    _restoringSnapshot = true;
    _titleController.setTextAndStyles(
      target.title,
      target.titleStyles,
      selection: caretAfterChange(
          from.title, target.title, _titleController.selection),
    );
    _contentController.setTextAndStyles(
      target.content,
      target.styles,
      selection: caretAfterChange(
          from.content, target.content, _contentController.selection),
    );
    _restoringSnapshot = false;
    setState(() => _hasChanges = true);
  }

  // Strg+F: Suchleiste öffnen bzw. zurück in den Suchbegriff springen.
  void _openFind() {
    if (_findOpen) {
      _findBar.currentState?.start();
    } else {
      setState(() => _findOpen = true);
    }
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    // Leere Notiz
    if (_titleController.text.isEmpty && _contentController.text.isEmpty) {
      return true;
    }

    // Automatisch speichern
    await _saveNote();
    return true;
  }

  // Zurück: erst speichern, dann je nach Stack zurück oder App verlassen.
  // Aus einem Widget geöffnet ist der Editor der einzige Screen -> einmal Zurück
  // führt direkt zum Homescreen (App in den Hintergrund). Im Tab-Modus schließt
  // es den Tab.
  Future<void> _handleBack() async {
    await _onWillPop();
    if (!mounted) return;
    await leaveEditor(context);
  }

  // Tab wird geschlossen (×, Strg+W): anstehende Änderungen sofort speichern.
  // Anders als beim Zurück-Pfeil auch eine geleerte Notiz – _doSaveNote löscht
  // sie dann, wie es die Tipp-Pause getan hätte.
  Future<void> _flushForTab() async {
    _saveDebounce?.cancel();
    if (_hasChanges) await _saveNote();
  }

  // Zur Hauptansicht (Notizliste) wechseln – als neuer Wurzel-Screen.
  Future<void> _goToMainMenu() async {
    await _onWillPop();
    if (!mounted) return;
    // Hauptansicht heißt ALLE Notizen: einen noch aktiven Ordnerfilter (z.B. von
    // einem vorher getippten Ordner-Widget) zurücknehmen – sonst landet man auf
    // der Ordnerübersicht statt im Hauptmenü.
    context.read<NotesProvider>().selectFolder('');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  // Hinweis, wenn nicht bei Drive angemeldet (Sync-Button/Zeit sind dann
  // durchgestrichen). Macht den abgemeldeten Zustand sichtbar.
  void _showNotSignedIn() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.notSignedIn),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Manueller Sync aus dem Editor (Absicherung).
  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    if (_hasChanges) await _saveNote();
    final result = await GoogleDriveService.instance.synchronize();
    if (!mounted) return;
    setState(() => _syncing = false);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.success ? l10n.syncSuccess : syncFailureText(l10n, result)),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: result.success ? 3 : 6),
      ),
    );
  }

  // Speichern serialisieren: ein laufender Speichervorgang wird erst beendet,
  // bevor der nächste startet. So legt ein zweiter schneller Auslöser keine
  // zweite neue Notiz an (er sieht dann das bereits gesetzte `_currentNote`).
  Future<void> _saveNote() {
    final pending = _saveChain ?? Future<void>.value();
    final next = pending.then((_) => _doSaveNote());
    // Kette nicht durch einen Fehler dauerhaft blockieren.
    _saveChain = next.catchError((_) {});
    return next;
  }

  Future<void> _doSaveNote() async {
    // Text ungetrimmt speichern, damit bewusst gesetzte Leerzeilen (auch oben)
    // erhalten bleiben – wie beim Windows-Sticky. (Android löschte führende
    // Leerzeilen früher durch das trim().) Für „leer?"/„geändert?" trotzdem
    // getrimmt prüfen.
    final title = _titleController.text;
    final content = _contentController.text;
    // Formatierung (nur Textnotizen); null = Feld nicht anfassen.
    final formatData = _supportsFormat ? _noteFormatData() : null;
    final notesProvider = _notesProvider ?? context.read<NotesProvider>();

    // Leere Notiz: bestehende löschen, neue gar nicht erst anlegen.
    if (title.trim().isEmpty && content.trim().isEmpty) {
      if (_currentNote != null) {
        await notesProvider.deleteNote(_currentNote!.id);
        _currentNote = null;
      }
      _hasChanges = false;
      return;
    }

    if (_currentNote == null) {
      // Erstes Speichern -> anlegen und merken (danach Update-Modus).
      final created = await notesProvider.addNote(
        title: title,
        content: content,
        color: _selectedColor,
        autopoolData: formatData ?? '',
        folder: _folder,
      );
      if (created != null) {
        _currentNote = created;
        _seenNote = created;
        _formatBaseline = formatData ?? '';
        _formatSeen = created.autopoolData;
        // Tab-Modus: Der Tab kennt jetzt die Notiz (Titel in der Leiste,
        // Wiederherstellen beim nächsten Start).
        _tab?.noteCreated(created);
      }
    } else {
      // Nichts wirklich geändert? Dann nicht speichern (sonst unnötiger
      // modifiedAt-Bump).
      if (title == _currentNote!.title &&
          content == _currentNote!.content &&
          _selectedColor == _currentNote!.color &&
          _isPinned == _currentNote!.isPinned &&
          _folder == _currentNote!.folder &&
          (formatData == null || formatData == _formatBaseline)) {
        _hasChanges = false;
        return;
      }
      final updated = _currentNote!.copyWith(
        title: title,
        content: content,
        color: _selectedColor,
        isPinned: _isPinned,
        folder: _folder,
        // Formatierung nur schreiben, wenn sie sich geändert hat (eine
        // Formatierung enthält den Text, zu dem sie gehört – Textänderungen
        // in formatierten Notizen ändern sie also mit).
        autopoolData: formatData != null && formatData != _formatBaseline
            ? formatData
            : null,
      );
      // Vor dem await merken: updateNote benachrichtigt den Provider, und
      // _onExternalNoteChange darf die eigene Fassung nicht als fremd sehen.
      _formatSeen = updated.autopoolData;
      if (formatData != null) _formatBaseline = formatData;
      _seenNote = updated;
      await notesProvider.updateNote(updated);
      _currentNote = updated;
    }

    _hasChanges = false;
  }

  void _showColorPicker() async {
    final newColor = await showColorPickerSheet(
      context,
      currentColor: _selectedColor,
    );
    if (newColor != null) {
      setState(() {
        _selectedColor = newColor;
        _hasChanges = true;
      });
    }
  }

  void _togglePin() {
    setState(() {
      _isPinned = !_isPinned;
      _hasChanges = true;
    });
  }

  // Notiz einem Ordner zuordnen (lokaler Zustand, beim Speichern geschrieben).
  Future<void> _moveToFolder() async {
    final target = await showFolderPicker(context, currentFolder: _folder);
    if (target == null || !mounted) return;
    setState(() {
      _folder = target;
      _hasChanges = true;
    });
    _saveNote();
  }

  // Notiz als Desktop-Widget anheften/lösen (nur Desktop). Beim Anheften öffnet
  // sich direkt das Sticky-Fenster, beim Lösen wird ein offenes geschlossen.
  Future<void> _toggleWidget() async {
    final note = _currentNote ?? widget.note;
    if (note == null) return;
    // Aktuellen Stand sichern, damit ein frisch geöffnetes Sticky-Fenster den
    // neuesten Inhalt zeigt.
    if (_hasChanges) await _saveNote();
    final current = _currentNote ?? note;
    final isWidget = await StickyNoteService.instance.isWidget(current.id);
    await StickyNoteService.instance.setWidget(current.id, !isWidget);
    if (!isWidget) {
      await StickyNoteService.instance.openStickyNote(current);
    } else {
      await StickyNoteService.instance.closeStickyNote(current.id);
    }
  }

  // Drucken/Exportieren. Vorher den aktuellen Stand sichern, damit der Ausdruck
  // das Getippte enthält (und nicht den Stand beim Öffnen).
  Future<void> _printNote() async {
    if (_hasChanges) await _saveNote();
    final note = _currentNote ?? widget.note;
    if (note == null || !mounted) return;
    // Frisch gespeicherten Stand nehmen (Titel/Inhalt/Ordner aktuell).
    final current = _notesProvider?.getNoteById(note.id) ?? note;
    await showPrintMenu(context, current);
  }

  // Frühere Versionen dieser Notiz aus dem Drive-Verlauf ansehen/zurückholen.
  Future<void> _showVersions() async {
    if (_hasChanges) await _saveNote();
    final note = _currentNote ?? widget.note;
    if (note == null || !mounted) return;
    await showVersionHistory(context, note);
  }

  // Notiz archivieren und den Editor schließen (sie verschwindet aus der Liste).
  Future<void> _archiveNote() async {
    // Anstehenden Auto-Save abbrechen, sonst könnte er nach dem Archivieren den
    // (im Speicher noch un-archivierten) Stand zurückschreiben.
    _saveDebounce?.cancel();
    final note = _currentNote ?? widget.note;
    if (note == null) return;
    if (_hasChanges) await _saveNote();
    final id = (_currentNote ?? note).id;
    await (_notesProvider ?? context.read<NotesProvider>()).archiveNote(id);
    if (!mounted) return;
    await leaveEditor(context);
  }

  void _confirmDelete() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(l10n.deleteNote),
        content: Text(l10n.deleteNoteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              if (!isNewNote) {
                dialogContext.read<NotesProvider>().deleteNote(widget.note!.id);
              }
              // Tab-Modus: Tab schließen; sonst die Editor-Seite unter dem
              // Dialog verlassen (wie bisher).
              if (_tab != null) {
                _tab!.close();
              } else {
                Navigator.pop(dialogContext);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  Future<void> _showMoreOptions() async {
    final l10n = AppLocalizations.of(context)!;
    // Widget-Status (nur Desktop) vorab ermitteln, um „anheften/lösen" korrekt
    // zu beschriften. showModalBottomSheet baut synchron -> vorher awaiten.
    final noteId = _currentNote?.id ?? widget.note?.id;
    var isWidgetPinned = false;
    if (_isDesktop && !isNewNote && noteId != null) {
      isWidgetPinned = await StickyNoteService.instance.isWidget(noteId);
    }
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      // Scrollbar + volle Höhe erlauben, sonst ist das Menü auf dem Desktop
      // (kleines Fenster) unten abgeschnitten – siehe SheetBody.
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SheetBody(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Suchen: am PC mit Strg+F, am Handy hier.
                if (findOnTouch)
                  ListTile(
                    leading: const Icon(Icons.search),
                    title: Text(l10n.search),
                    onTap: () {
                      Navigator.pop(context);
                      _openFind();
                    },
                  ),

                // Anheften (aus der oberen Leiste hierher verschoben)
                ListTile(
                  leading: Icon(
                    _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  ),
                  title: Text(_isPinned ? l10n.unpin : l10n.pin),
                  onTap: () {
                    Navigator.pop(context);
                    _togglePin();
                  },
                ),

                // Als Widget anheften/lösen (nur Desktop, nur bestehende Notiz)
                if (_isDesktop && !isNewNote)
                  ListTile(
                    leading: Icon(
                      isWidgetPinned ? Icons.widgets : Icons.widgets_outlined,
                    ),
                    title: Text(
                        isWidgetPinned ? l10n.unpinWidget : l10n.pinAsWidget),
                    onTap: () {
                      Navigator.pop(context);
                      _toggleWidget();
                    },
                  ),

                // Farbe
                ListTile(
                  leading: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _parseColor(_selectedColor),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                  ),
                  title: Text(l10n.color),
                  onTap: () {
                    Navigator.pop(context);
                    _showColorPicker();
                  },
                ),

                // In Ordner verschieben
                ListTile(
                  leading: const Icon(Icons.drive_file_move_outlined),
                  title: Text(l10n.moveToFolder),
                  onTap: () {
                    Navigator.pop(context);
                    _moveToFolder();
                  },
                ),

                // Drucken/Exportieren (PDF, Text, Word, Systemdruck)
                ListTile(
                  leading: const Icon(Icons.print_outlined),
                  title: Text(l10n.printExport),
                  onTap: () {
                    Navigator.pop(context);
                    _printNote();
                  },
                ),

                // Frühere Versionen aus dem Drive-Verlauf (nur bestehende Notiz)
                if (!isNewNote)
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(l10n.versionHistory),
                    onTap: () {
                      Navigator.pop(context);
                      _showVersions();
                    },
                  ),

                // Einstellungen direkt aus dem Editor öffnen
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l10n.settings),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                ),

                // Archivieren (nur bestehende Notiz)
                if (!isNewNote)
                  ListTile(
                    leading: const Icon(Icons.archive_outlined),
                    title: Text(l10n.archive),
                    onTap: () {
                      Navigator.pop(context);
                      _archiveNote();
                    },
                  ),

                // Archiv & Wiederherstellen (Liste der archivierten/gelöschten)
                ListTile(
                  leading: const Icon(Icons.unarchive_outlined),
                  title: Text(l10n.archiveAndRestore),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ArchiveScreen(),
                      ),
                    );
                  },
                ),

                // Löschen
                if (!isNewNote)
                  ListTile(
                    leading: const Icon(Icons.delete_outlined, color: Colors.red),
                    title: Text(
                      l10n.delete,
                      style: const TextStyle(color: Colors.red),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _confirmDelete();
                    },
                  ),

                // Info
                if (!isNewNote && widget.note != null) ...[
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.createdAt(_formatDateTime(widget.note!.createdAt)),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.modifiedAt(
                              _formatDateTime(widget.note!.modifiedAt)),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // Aktuellste bekannte Änderungszeit: bevorzugt der Provider-Stand (zieht nach
  // Speichern/Sync nach), sonst der Stand beim Öffnen.
  DateTime get _currentModifiedAt {
    final id = _currentNote?.id ?? widget.note?.id;
    if (id != null) {
      final current = _notesProvider?.getNoteById(id);
      if (current != null) return current.modifiedAt;
    }
    return _currentNote?.modifiedAt ?? widget.note?.modifiedAt ?? DateTime.now();
  }

  String _formatDateTime(DateTime date) {
    return DateDisplay.long(context, date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noteColor = _parseColor(_selectedColor);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    // Schriftgröße der Notiztexte aus den Einstellungen.
    final settings = context.watch<SettingsProvider>();
    final fontScale = settings.noteFontScale;
    // Formatleiste (Testfunktion „Textformatierung“) nur bei Textnotizen.
    final showFormatBar = settings.textFormatting && _supportsFormat;
    // Rechtschreibprüfung (seit 1.39.0, Schalter in den Einstellungen) für
    // Überschrift und Text; geprüft wird in der App-Sprache.
    final spellService = settings.spellCheck && _supportsFormat
        ? SpellingService.instance
        : null;
    final spellLanguage = spellLanguageFor(Localizations.localeOf(context));
    _titleController.configureSpellCheck(spellService, spellLanguage);
    _contentController.configureSpellCheck(spellService, spellLanguage);
    // Textfarbe je nach Helligkeit der Notizfarbe (kräftige/dunkle Farben ->
    // heller Text), damit es immer lesbar bleibt.
    final noteTextColor =
        ThemeData.estimateBrightnessForColor(noteColor) == Brightness.dark
            ? Colors.white
            : Colors.black87;
    final noteHintColor = noteTextColor.withValues(alpha: 0.4);

    // Im Dark Mode: Scaffold dunkel, Notizbereich in Notizfarbe
    // Im Light Mode: Alles in Notizfarbe
    final scaffoldColor = isDarkMode ? theme.scaffoldBackgroundColor : noteColor;
    final appBarColor = isDarkMode ? theme.appBarTheme.backgroundColor : noteColor;
    // Im Tab-Modus stehen die Knöpfe auf der Notizfarbe (EditorTabHeader).
    final foregroundColor =
        isDarkMode && _tab == null ? Colors.white : noteTextColor;

    // Knöpfe oben rechts: ohne Tab in der AppBar, im Tab-Modus in einer
    // Zeile mit der Überschrift (EditorTabHeader).
    _undoShown = _canUndo;
    _redoShown = _canRedo;
    final actions = <Widget>[
      // Rückgängig: letzte Änderung der offenen Notiz lokal zurücknehmen.
      // TextFieldTapRegion: Ein Klick darauf nimmt dem Textfeld am PC nicht den
      // Fokus – die Schreibmarke bleibt an der geänderten Stelle.
      TextFieldTapRegion(
        child: IconButton(
          icon: const Icon(Icons.undo),
          tooltip: l10n.undo,
          onPressed: _undoShown ? _undo : null,
        ),
      ),
      // Wiederholen: zurückgenommene Änderung erneut anwenden.
      TextFieldTapRegion(
        child: IconButton(
          icon: const Icon(Icons.redo),
          tooltip: l10n.redo,
          onPressed: _redoShown ? _redo : null,
        ),
      ),
      // Letzte Änderungs-/Sync-Zeit (nur bei bestehenden Notizen).
      // Bei angemeldetem Drive ist die Zeit zugleich Sync-Auslöser
      // (gleiche Funktion wie der Sync-Button rechts).
      if (!isNewNote)
        Center(
          child: Builder(
            builder: (context) {
              final signedIn = GoogleDriveService.instance.isSignedIn;
              // Zeit/Datum durchgestrichen, wenn nicht angemeldet – damit
              // der abgemeldete Zustand sofort auffällt.
              final timeText = Text(
                DateDisplay.shortDayTime(context, _currentModifiedAt),
                style: TextStyle(
                  fontSize: 12,
                  color: foregroundColor.withValues(alpha: 0.6),
                  decoration:
                      signedIn ? null : TextDecoration.lineThrough,
                ),
              );
              return Tooltip(
                message: signedIn ? l10n.syncNow : l10n.notSignedIn,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: _syncing
                      ? null
                      : (signedIn ? _syncNow : _showNotSignedIn),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 8),
                    child: timeText,
                  ),
                ),
              );
            },
          ),
        ),
      // Aus Widget geöffnet: Button zur Hauptansicht (Notizliste)
      if (widget.openedFromWidget)
        IconButton(
          icon: const Icon(Icons.home_outlined),
          tooltip: l10n.appTitle,
          onPressed: _goToMainMenu,
        ),
      // Manueller Sync (Absicherung). Bleibt immer sichtbar; nicht
      // angemeldet -> durchgestrichenes Icon (sync_disabled) + Hinweis.
      IconButton(
        icon: _syncing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(GoogleDriveService.instance.isSignedIn
                ? Icons.sync
                : Icons.sync_disabled),
        tooltip: GoogleDriveService.instance.isSignedIn
            ? l10n.syncNow
            : l10n.notSignedIn,
        onPressed: _syncing
            ? null
            : (GoogleDriveService.instance.isSignedIn
                ? _syncNow
                : _showNotSignedIn),
      ),
      // Mehr-Optionen (inkl. Anheften – spart oben Platz, v.a. auf Android)
      IconButton(
        icon: const Icon(Icons.more_vert),
        onPressed: _showMoreOptions,
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        // Im Tab-Modus schließt nur der Tab selbst (×, Strg+W) den Editor.
        if (didPop || _tab != null) return;
        // Zurück-Geste bei offener Suche schließt zuerst die Suchleiste.
        final find = _findBar.currentState;
        if (_findOpen && find != null) {
          find.close();
          return;
        }
        await _handleBack();
      },
      child: FindShortcuts(
        onFind: _openFind,
        isOpen: _findOpen,
        onNext: () => _findBar.currentState?.next(),
        onPrevious: () => _findBar.currentState?.previous(),
        onClose: () => _findBar.currentState?.close(),
        child: Scaffold(
        backgroundColor: scaffoldColor,
        appBar: _tab != null ? null : AppBar(
          backgroundColor: appBarColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          // Im Tab-Modus kein Zurück-Pfeil – der Tab hat sein ×.
          automaticallyImplyLeading: _tab == null,
          leading: _tab != null
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _handleBack,
                ),
          actions: actions,
        ),
        body: Column(
          children: [
            // Randlose Anzeige (Android 15+): Ohne Formatleiste endet die
            // Notiz über der Navigationsleiste; mit Leiste rechnet diese den
            // Rand selbst ein (SafeArea in FormatBar).
            Expanded(
              child: SafeArea(
                top: false,
                bottom: !showFormatBar,
                child: _buildNoteArea(
                  isDarkMode: isDarkMode,
                  noteColor: noteColor,
                  noteTextColor: noteTextColor,
                  noteHintColor: noteHintColor,
                  fontScale: fontScale,
                  showFormatBar: showFormatBar,
                  l10n: l10n,
                  headerActions: _tab != null ? actions : null,
                ),
              ),
            ),
            // Unten, direkt über der Tastatur (der Body endet an ihr).
            if (showFormatBar)
              FormatBar(
                controller: _formatTarget,
                // Die Überschrift ist immer fett.
                boldLocked: _titleFocus.hasFocus,
                background: isDarkMode
                    ? theme.colorScheme.surfaceContainerHigh
                    : Color.alphaBlend(
                        Colors.black.withValues(alpha: 0.06), noteColor),
                foreground: isDarkMode ? Colors.white : noteTextColor,
              ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildNoteArea({
    required bool isDarkMode,
    required Color noteColor,
    required Color noteTextColor,
    required Color noteHintColor,
    required double fontScale,
    required bool showFormatBar,
    required AppLocalizations l10n,
    List<Widget>? headerActions,
  }) {
    // Tab-Modus: Überschrift oben neben den Knöpfen statt unter einer
    // eigenen Leiste.
    final inTab = headerActions != null;
    // Titel (Strg+I/U formatieren; fett ist er immer)
    final titleField = CallbackShortcuts(
      bindings: showFormatBar
          ? {
              const SingleActivator(LogicalKeyboardKey.keyI,
                  control: true): _titleController.toggleItalic,
              const SingleActivator(LogicalKeyboardKey.keyU,
                      control: true):
                  _titleController.toggleUnderline,
            }
          : const {},
      child: TextField(
        controller: _titleController,
        focusNode: _titleFocus,
        style: TextStyle(
          fontSize: 24 * fontScale,
          fontWeight: FontWeight.bold,
          color: noteTextColor,
        ),
        // Zeilenhöhe an der eingestellten Schriftgröße festnageln –
        // siehe Inhalt-Feld unten (mit Größenstufen nur Mindesthöhe).
        strutStyle: StrutStyle(
          fontSize: 24 * fontScale,
          forceStrutHeight: !_titleHasSizes,
        ),
        decoration: InputDecoration(
          hintText: l10n.titleHint,
          hintStyle: TextStyle(
            color: noteHintColor,
            fontWeight: FontWeight.normal,
          ),
          border: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        maxLines: null,
        textCapitalization: TextCapitalization.sentences,
        // Markierung eng an den Text legen (Flutter-Default auf
        // Android/Desktop ist .max → markiert sonst die ganze Zeile
        // bis zum rechten Rand mit, sobald ein Zeilenumbruch im
        // markierten Bereich liegt).
        selectionWidthStyle: BoxWidthStyle.tight,
        contextMenuBuilder: buildNoteContextMenu,
      ),
    );
    // Strg+Z / Strg+Y / Strg+Umschalt+Z gehen über denselben Verlauf wie die
    // Knöpfe (vorher hatte jedes Textfeld dafür einen eigenen von Flutter).
    return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): _redo,
          const SingleActivator(LogicalKeyboardKey.keyZ,
              control: true, shift: true): _redo,
        },
        child: Container(
          margin: isDarkMode ? const EdgeInsets.all(12) : EdgeInsets.zero,
          decoration: isDarkMode
              ? BoxDecoration(
                  color: noteColor,
                  borderRadius: BorderRadius.circular(16),
                )
              : null,
          child: withTabHeader(
            headerActions == null
                ? null
                : EditorTabHeader(
                    title: titleField,
                    actions: headerActions,
                    foreground: noteTextColor,
                  ),
            Column(children: [
            if (_findOpen)
              FindBar(
                key: _findBar,
                fields: [
                  FindField(_titleController, _titleFocus),
                  FindField(_contentController, _contentFocus),
                ],
                noteColor: noteColor,
                foreground: noteTextColor,
                onClosed: () => setState(() => _findOpen = false),
              ),
            // Schlüssel: Mit und ohne Suchleiste dieselbe Bildlauffläche.
            Expanded(
            key: const ValueKey('noteScroll'),
            child: LayoutBuilder(builder: (context, viewport) {
            final pagePadding = inTab
                ? const EdgeInsets.fromLTRB(16, 4, 16, 16)
                : const EdgeInsets.all(16);
            return SingleChildScrollView(
            controller: _pageScroll,
            padding: pagePadding,
            // Markieren über den sichtbaren Bereich hinaus: Das Mitscrollen
            // übernimmt der Wächter – Flutter würde pro Touch-Event rund 40 px
            // springen und beim oberen Anfasser zum Auswahlende zurück.
            child: SelectionScrollGuard(
              controller: _pageScroll,
              // Der Notiztext reicht bis ans untere Fensterende: ein Klick
              // irgendwo unter dem Text führt hinein (seit 1.40.2, siehe
              // FillDownColumn).
              child: FillDownColumn(
                minHeight: viewport.hasBoundedHeight
                    ? math.max(0.0, viewport.maxHeight - pagePadding.vertical)
                    : 0.0,
                children: [
                  // Hinweis, wenn beim Abgleich eine Änderung überschrieben wurde
                  // (nur bei echtem Verlust – siehe GoogleDriveService).
                  ConflictBanner(
                    note: _currentNote ?? widget.note,
                    onShowVersions: _showVersions,
                  ),
                  if (!inTab) ...[
                    titleField,
                    const SizedBox(height: 16),
                  ],

                  // Inhalt (Strg+B/I/U formatieren, wenn die Formatierung
                  // eingeschaltet ist)
                  CallbackShortcuts(
                    bindings: showFormatBar
                        ? {
                            const SingleActivator(LogicalKeyboardKey.keyB,
                                control: true): _contentController.toggleBold,
                            const SingleActivator(LogicalKeyboardKey.keyI,
                                control: true): _contentController.toggleItalic,
                            const SingleActivator(LogicalKeyboardKey.keyU,
                                    control: true):
                                _contentController.toggleUnderline,
                          }
                        : const {},
                    child: TextField(
                    controller: _contentController,
                    focusNode: _contentFocus,
                    // Neuer Tab („+“, Strg+T): gleich lostippen können.
                    autofocus: _tab?.focusOnStart ?? false,
                    style: TextStyle(
                      fontSize: 16 * fontScale,
                      height: 1.6,
                      color: noteTextColor,
                    ),
                    // Zeilenhöhe fest an der eingestellten Schriftgröße ausrichten.
                    // Ohne Strut bestimmt das JEWEILS größte Zeichen einer Zeile die
                    // Zeilenhöhe: eingefügter Text mit Zeichen, die eine Fallback-
                    // Schrift braucht (Emoji, Symbole aus Web/PDF), macht die Zeilen
                    // höher und wirkt dadurch größer als der Rest der Notiz –
                    // gemeldet als „eingefügter Text ist größer".
                    // Ausnahme: Text mit Größenstufen (Formatierung) – dann ist
                    // der Strut nur die Mindesthöhe, sonst überlappen große
                    // Zeilen die darüber.
                    strutStyle: StrutStyle(
                      fontSize: 16 * fontScale,
                      height: 1.6,
                      forceStrutHeight: !_hasSizes,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.contentHint,
                      hintStyle: TextStyle(
                        color: noteHintColor,
                      ),
                      border: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    maxLines: null,
                    minLines: 10,
                    textCapitalization: TextCapitalization.sentences,
                    // s. Titel: enge Markierung statt voller Zeilenbreite.
                    selectionWidthStyle: BoxWidthStyle.tight,
                    contextMenuBuilder: buildNoteContextMenu,
                  ),
                  ),
                ],
              ),
            ),
          );
          }),
          ),
          ]),
          ),
        ),
        );
  }
}

// Momentaufnahme von Titel/Inhalt/Formatierung für die lokale
// Rückgängig-Funktion.
class _EditorSnapshot {
  final String title;
  final String content;
  final List<CharStyle> styles;
  final List<CharStyle> titleStyles;
  // Vergleichswert der Formatierung (Läufe ohne Text).
  final String formatKey;
  _EditorSnapshot(this.title, this.content, this.styles, this.titleStyles)
      : formatKey =
            '${TextFormat.runsKey(styles)}|${TextFormat.runsKey(titleStyles)}';

  @override
  bool operator ==(Object other) =>
      other is _EditorSnapshot &&
      other.title == title &&
      other.content == content &&
      other.formatKey == formatKey;

  @override
  int get hashCode => Object.hash(title, content, formatKey);
}