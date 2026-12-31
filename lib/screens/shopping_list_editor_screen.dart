import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../models/shopping_list.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../services/google_drive_service.dart';
import '../services/sticky_note_service.dart';
import '../widgets/editor_tab.dart';
import '../widgets/shopping_list_view.dart';
import '../widgets/color_picker.dart';
import '../widgets/conflict_banner.dart';
import '../widgets/find_bar.dart';
import '../widgets/folder_picker.dart';
import '../widgets/formatted_text_controller.dart';
import '../widgets/print_menu.dart';
import '../widgets/note_menu.dart';
import '../widgets/version_history.dart';
import 'archive_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import '../utils/sync_text.dart';
import '../utils/date_display.dart';

/// Vollbild-Editor für eine Einkaufslisten-Notiz. Nutzt das wiederverwendbare
/// [ShoppingListView]-Widget. Speichern verhält sich wie beim Text-/Autopool-
/// Editor (entprellt beim Tippen + beim Verlassen); `content` wird aus der Liste
/// als lesbarer Text erzeugt, die Struktur liegt in `autopoolData` (dem
/// generischen Struktur-Datenfeld, das für den Typ `'shopping'` mitgenutzt wird).
class ShoppingListEditorScreen extends StatefulWidget {
  final Note? note;
  final bool openedFromWidget;

  const ShoppingListEditorScreen({
    super.key,
    this.note,
    this.openedFromWidget = false,
  });

  @override
  State<ShoppingListEditorScreen> createState() =>
      _ShoppingListEditorScreenState();
}

class _ShoppingListEditorScreenState extends State<ShoppingListEditorScreen> {
  final GlobalKey<ShoppingListViewState> _listKey =
      GlobalKey<ShoppingListViewState>();
  // Formatiert wird hier nichts – der Controller hebt die Suchtreffer hervor.
  late FormattedTextController _titleController;
  final FocusNode _titleFocus = FocusNode();
  String _knownTitle = '';
  // Suche in der Notiz (Strg+F oder ⋮ → „Suchen“).
  bool _findOpen = false;
  final GlobalKey<FindBarState> _findBar = GlobalKey<FindBarState>();
  late String _selectedColor;
  late String _shoppingJson;
  bool _isPinned = false;
  // Ordner der Notiz (lokaler Zustand wie Farbe/Anheften). Neue Notiz startet im
  // aktuell gewählten Ordner.
  late String _folder;
  bool _hasChanges = false;
  bool _syncing = false;
  Timer? _saveDebounce;
  Note? _currentNote;
  Future<void>? _saveChain;

  bool get isNewNote => widget.note == null;

  // Tab-Modus (Desktop, 1.38.0): der Tab, in dem dieser Editor steckt; null =
  // eigene Seite wie bisher.
  EditorTab? _tab;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  void initState() {
    super.initState();
    _knownTitle = widget.note?.title ?? '';
    _titleController = FormattedTextController(text: _knownTitle);
    _selectedColor = widget.note?.color ?? '#FFFDE7';
    _isPinned = widget.note?.isPinned ?? false;
    _shoppingJson = widget.note?.autopoolData ?? '';
    _folder = widget.note?.folder ??
        context.read<NotesProvider>().selectedFolder;
    _currentNote = widget.note;
    _titleController.addListener(_onTitleChanged);
    // Beim Öffnen sofort abgleichen (siehe NotesProvider.syncOnOpen).
    if (!isNewNote) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<NotesProvider>().syncOnOpen();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tab == null) {
      _tab = EditorTab.of(context);
      _tab?.registerFlush(_flushForTab);
    }
    if (isNewNote && _selectedColor == '#FFFDE7') {
      _selectedColor = context.read<SettingsProvider>().defaultNoteColor;
    }
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  // Der Controller meldet auch Schreibmarke und Suchtreffer – gespeichert wird
  // nur, wenn sich der Text geändert hat.
  void _onTitleChanged() {
    if (_titleController.text == _knownTitle) return;
    _knownTitle = _titleController.text;
    _onChanged();
  }

  // Strg+F: Suchleiste öffnen bzw. zurück in den Suchbegriff springen.
  void _openFind() {
    if (_findOpen) {
      _findBar.currentState?.start();
    } else {
      setState(() => _findOpen = true);
    }
  }

  void _onChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) _saveNote();
    });
  }

  void _onListChanged(String json) {
    _shoppingJson = json;
    _onChanged();
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  // Speichern serialisieren, damit zwei schnelle Auslöser nicht zwei neue
  // Notizen anlegen (gleiche Logik wie im Text-/Autopool-Editor).
  Future<void> _saveNote() {
    final pending = _saveChain ?? Future<void>.value();
    final next = pending.then((_) => _doSaveNote());
    _saveChain = next.catchError((_) {});
    return next;
  }

  Future<void> _doSaveNote() async {
    final json = _listKey.currentState?.currentJson ?? _shoppingJson;
    _shoppingJson = json;
    final data = ShoppingListData.fromJsonString(json);
    final title = _titleController.text;
    final content = data.toDisplayText();
    final notesProvider = context.read<NotesProvider>();

    // Komplett leer (kein Titel, keine Artikel): bestehende löschen, neue gar
    // nicht erst anlegen.
    if (title.trim().isEmpty && data.isEmpty) {
      if (_currentNote != null) {
        await notesProvider.deleteNote(_currentNote!.id);
        _currentNote = null;
      }
      _hasChanges = false;
      return;
    }

    if (_currentNote == null) {
      final created = await notesProvider.addNote(
        title: title,
        content: content,
        color: _selectedColor,
        type: 'shopping',
        autopoolData: json,
        folder: _folder,
      );
      if (created != null) {
        _currentNote = created;
        // Tab-Modus: Der Tab kennt jetzt die Notiz.
        _tab?.noteCreated(created);
      }
    } else {
      if (title == _currentNote!.title &&
          json == _currentNote!.autopoolData &&
          _selectedColor == _currentNote!.color &&
          _isPinned == _currentNote!.isPinned &&
          _folder == _currentNote!.folder) {
        _hasChanges = false;
        return;
      }
      final updated = _currentNote!.copyWith(
        title: title,
        content: content,
        color: _selectedColor,
        isPinned: _isPinned,
        autopoolData: json,
        folder: _folder,
      );
      await notesProvider.updateNote(updated);
      _currentNote = updated;
    }
    _hasChanges = false;
  }

  Future<void> _handleBack() async {
    if (_hasChanges) await _saveNote();
    if (!mounted) return;
    // Im Tab-Modus schließt das den Tab.
    await leaveEditor(context);
  }

  // Tab wird geschlossen (×, Strg+W): anstehende Änderungen sofort speichern.
  Future<void> _flushForTab() async {
    _saveDebounce?.cancel();
    if (_hasChanges) await _saveNote();
  }

  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    if (_hasChanges) await _saveNote();
    final result = await GoogleDriveService.instance.synchronize();
    if (!mounted) return;
    setState(() => _syncing = false);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.success
            ? l10n.syncSuccess
            : syncFailureText(l10n, result)),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: result.success ? 3 : 6),
      ),
    );
  }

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

  void _showColorPicker() async {
    final newColor =
        await showColorPickerSheet(context, currentColor: _selectedColor);
    if (newColor != null) {
      setState(() {
        _selectedColor = newColor;
        _hasChanges = true;
      });
      _onChanged();
    }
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

  // Drucken/Exportieren (die Einkaufsliste wird als Kästchenliste gedruckt).
  // Vorher speichern, damit der Ausdruck den aktuellen Stand enthält.
  Future<void> _printNote() async {
    if (_hasChanges) await _saveNote();
    final note = _currentNote ?? widget.note;
    if (note == null || !mounted) return;
    final current = context.read<NotesProvider>().getNoteById(note.id) ?? note;
    await showPrintMenu(context, current);
  }

  // Frühere Versionen dieser Notiz aus dem Drive-Verlauf ansehen/zurückholen.
  Future<void> _showVersions() async {
    if (_hasChanges) await _saveNote();
    final note = _currentNote ?? widget.note;
    if (note == null || !mounted) return;
    await showVersionHistory(context, note);
  }

  Future<void> _archiveNote() async {
    _saveDebounce?.cancel();
    final note = _currentNote ?? widget.note;
    if (note == null) return;
    final notesProvider = context.read<NotesProvider>();
    if (_hasChanges) await _saveNote();
    final id = (_currentNote ?? note).id;
    await notesProvider.archiveNote(id);
    if (!mounted) return;
    await leaveEditor(context);
  }

  void _confirmDelete() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
              final id = _currentNote?.id ?? widget.note?.id;
              if (id != null) {
                dialogContext.read<NotesProvider>().deleteNote(id);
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

  Future<void> _toggleWidget() async {
    final note = _currentNote ?? widget.note;
    if (note == null) return;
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

  Future<void> _showMoreOptions() async {
    final l10n = AppLocalizations.of(context)!;
    // Widget-Status (nur Desktop) vorab ermitteln, um „anheften/lösen“ korrekt
    // zu beschriften.
    final note = _currentNote ?? widget.note;
    var isWidgetPinned = false;
    if (_isDesktop && !isNewNote && note != null) {
      isWidgetPinned = await StickyNoteService.instance.isWidget(note.id);
    }
    if (!mounted) return;

    await showNoteMenu(
      context,
      info: isNewNote ? null : note,
      NoteMenu(
        find: NoteMenuItem(
          icon: Icons.search,
          title: l10n.search,
          shortcut: findOnTouch ? null : findShortcutLabel(context),
          onTap: _openFind,
        ),
        edit: [
          NoteMenuItem(
            icon: _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            title: _isPinned ? l10n.unpin : l10n.pin,
            onTap: () {
              setState(() {
                _isPinned = !_isPinned;
                _hasChanges = true;
              });
              _onChanged();
            },
          ),
          if (_isDesktop && !isNewNote)
            NoteMenuItem(
              icon: isWidgetPinned ? Icons.widgets : Icons.widgets_outlined,
              title: isWidgetPinned ? l10n.unpinWidget : l10n.pinAsWidget,
              onTap: _toggleWidget,
            ),
          NoteMenuItem(
            leading: noteColorDot(_parseColor(_selectedColor)),
            title: l10n.color,
            onTap: _showColorPicker,
          ),
          NoteMenuItem(
            icon: Icons.drive_file_move_outlined,
            title: l10n.moveToFolder,
            onTap: _moveToFolder,
          ),
        ],
        more: [
          NoteMenuItem(
            icon: Icons.print_outlined,
            title: l10n.printExport,
            onTap: _printNote,
          ),
          // Frühere Versionen aus dem Drive-Verlauf
          if (!isNewNote)
            NoteMenuItem(
              icon: Icons.history,
              title: l10n.versionHistory,
              onTap: _showVersions,
            ),
          if (!isNewNote)
            NoteMenuItem(
              icon: Icons.archive_outlined,
              title: l10n.archive,
              onTap: _archiveNote,
            ),
          NoteMenuItem(
            icon: Icons.unarchive_outlined,
            title: l10n.archiveAndRestore,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ArchiveScreen()),
            ),
          ),
        ],
        last: [
          NoteMenuItem(
            icon: Icons.settings_outlined,
            title: l10n.settings,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          if (!isNewNote)
            NoteMenuItem(
              icon: Icons.delete_outlined,
              title: l10n.delete,
              danger: true,
              onTap: _confirmDelete,
            ),
        ],
      ),
    );
  }

  Future<void> _goToMainMenu() async {
    if (_hasChanges) await _saveNote();
    if (!mounted) return;
    // Hauptansicht heißt ALLE Notizen: einen noch aktiven Ordnerfilter (z.B. von
    // einem vorher getippten Ordner-Widget) zurücknehmen.
    context.read<NotesProvider>().selectFolder('');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  // Aktuellste bekannte Änderungszeit (Provider-Stand bevorzugt).
  DateTime _currentModifiedAt() {
    final id = _currentNote?.id ?? widget.note?.id;
    if (id != null) {
      final current = context.read<NotesProvider>().getNoteById(id);
      if (current != null) return current.modifiedAt;
    }
    return _currentNote?.modifiedAt ?? widget.note?.modifiedAt ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noteColor = _parseColor(_selectedColor);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final fontScale = context.watch<SettingsProvider>().noteFontScale;

    final noteTextColor =
        ThemeData.estimateBrightnessForColor(noteColor) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    final scaffoldColor = isDarkMode ? theme.scaffoldBackgroundColor : noteColor;
    final appBarColor = isDarkMode ? theme.appBarTheme.backgroundColor : noteColor;
    // Im Tab-Modus stehen die Knöpfe auf der Notizfarbe (EditorTabHeader).
    final foregroundColor =
        isDarkMode && _tab == null ? Colors.white : noteTextColor;
    final signedIn = GoogleDriveService.instance.isSignedIn;

    // Knöpfe oben rechts: ohne Tab in der AppBar, im Tab-Modus in einer
    // Zeile mit der Überschrift (EditorTabHeader).
    final actions = <Widget>[
      // Letzte Änderungs-/Sync-Zeit (tippbar = synchronisieren).
      if (!isNewNote)
        Center(
          child: Builder(
            builder: (context) {
              final timeText = Text(
                DateDisplay.shortDayTime(context, _currentModifiedAt()),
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
      if (widget.openedFromWidget)
        IconButton(
          icon: const Icon(Icons.home_outlined),
          tooltip: l10n.appTitle,
          onPressed: _goToMainMenu,
        ),
      IconButton(
        icon: _syncing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(signedIn ? Icons.sync : Icons.sync_disabled),
        tooltip: signedIn ? l10n.syncNow : l10n.notSignedIn,
        onPressed: _syncing
            ? null
            : (signedIn ? _syncNow : _showNotSignedIn),
      ),
      IconButton(
        icon: const Icon(Icons.more_vert),
        onPressed: _showMoreOptions,
      ),
    ];
    final titleField = TextField(
      controller: _titleController,
      focusNode: _titleFocus,
      style: TextStyle(
        fontSize: 22 * fontScale,
        fontWeight: FontWeight.bold,
        color: noteTextColor,
      ),
      decoration: InputDecoration(
        hintText: l10n.titleHint,
        hintStyle: TextStyle(
          color: noteTextColor.withValues(alpha: 0.4),
          fontWeight: FontWeight.normal,
        ),
        border: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
    );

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
          titleSpacing: _tab == null ? 0 : null,
          automaticallyImplyLeading: _tab == null,
          leading: _tab != null
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _handleBack,
                ),
          title: Text(l10n.shoppingList,
              style: TextStyle(fontSize: 16, color: foregroundColor)),
          actions: actions,
        ),
        // Im Dark Mode den Notizbereich mit der Notizfarbe hinterlegen, sonst
        // stünde dunkler Text auf dunklem Grund.
        body: Container(
          margin: isDarkMode ? const EdgeInsets.all(8) : EdgeInsets.zero,
          decoration: isDarkMode
              ? BoxDecoration(
                  color: noteColor,
                  borderRadius: BorderRadius.circular(16),
                )
              : null,
          child: withTabHeader(
            _tab == null
                ? null
                : EditorTabHeader(
                    title: titleField,
                    actions: actions,
                    foreground: noteTextColor,
                    padding: const EdgeInsets.fromLTRB(10, 4, 4, 0),
                  ),
            Column(children: [
            if (_findOpen)
              FindBar(
                key: _findBar,
                fields: () => [
                  FindField(_titleController, _titleFocus),
                  ...?_listKey.currentState?.findFields,
                ],
                changes: _listKey.currentState?.findChanges,
                noteColor: noteColor,
                foreground: noteTextColor,
                onClosed: () => setState(() => _findOpen = false),
              ),
            // Schlüssel: Mit und ohne Suchleiste dieselbe Bildlauffläche.
            Expanded(
            key: const ValueKey('noteScroll'),
            child: SingleChildScrollView(
            // Unten um die System-Navigationsleiste einrücken, sonst verschwindet
            // der „Artikel hinzufügen"-Button hinter den System-Buttons.
            padding: EdgeInsets.fromLTRB(10, _tab == null ? 8 : 4, 10,
                12 + MediaQuery.of(context).viewPadding.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hinweis, wenn beim Abgleich eine Änderung überschrieben wurde.
                ConflictBanner(
                  note: _currentNote ?? widget.note,
                  onShowVersions: _showVersions,
                ),
                // Im Tab-Modus steht die Überschrift oben neben den Knöpfen.
                if (_tab == null) ...[
                  titleField,
                  const SizedBox(height: 8),
                ],
                ShoppingListView(
                  key: _listKey,
                  initialData: _shoppingJson,
                  onChanged: _onListChanged,
                  textColor: noteTextColor,
                  fontScale: fontScale,
                ),
              ],
            ),
          ),
          ),
          ]),
          ),
        ),
      ),
      ),
    );
  }
}
