import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../models/note.dart';
import '../providers/note_tabs_controller.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/editor_tab.dart';
import '../widgets/tab_open_menu.dart';
import 'autopool_editor_screen.dart';
import 'home_screen.dart';
import 'note_editor_screen.dart';
import 'shopping_list_editor_screen.dart';

/// Wurzel-Bildschirm des Hauptfensters: Notizliste oder – mit eingeschaltetem
/// Tab-Modus am Desktop – die Tabs.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  Widget build(BuildContext context) {
    final tabMode = context.select<SettingsProvider, bool>((s) => s.tabMode);
    return tabMode && _isDesktop ? const TabsScreen() : const HomeScreen();
  }
}

/// Tab-Modus (Windows/Linux, seit 1.38.0), im Prinzip wie der Editor von
/// Windows 11: oben eine Leiste mit den offenen Notizen, „+“ legt eine neue
/// an oder öffnet eine vorhandene (Strg+T neu, Strg+O öffnen), × / mittlere
/// Maustaste / Strg+W schließen, Strg+Tab wechselt. Ganz
/// links steht fest die gewohnte Übersicht („Alle Notizen“) mit Suche,
/// Ordnern usw. – von dort öffnen Notizen als Tab. Die Editoren sind
/// dieselben wie sonst, nur ohne Zurück-Pfeil. Offene Tabs bleiben beim
/// nächsten Start erhalten.
class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key, this.controller});

  /// Für Tests; sonst legt der Bildschirm ihn selbst an und stellt die Tabs
  /// vom letzten Mal wieder her.
  final NoteTabsController? controller;

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  late final NoteTabsController _tabs;
  late final bool _ownsController;
  final FocusScopeNode _overviewFocus =
      FocusScopeNode(debugLabel: 'Übersicht');
  final ScrollController _stripScroll = ScrollController();
  final Map<int, GlobalKey> _chipKeys = {};
  final GlobalKey _plusKey = GlobalKey();
  NotesProvider? _notes;
  NoteTab? _shown;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _tabs = widget.controller ?? NoteTabsController();
    _tabs.addListener(_onTabsChanged);
    if (_ownsController) _tabs.restore();
    _shown = _tabs.active;
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusActive());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final notes = context.read<NotesProvider>();
    if (!identical(notes, _notes)) {
      _notes?.removeListener(_onNotesChanged);
      _notes = notes..addListener(_onNotesChanged);
    }
  }

  @override
  void dispose() {
    _notes?.removeListener(_onNotesChanged);
    _tabs.removeListener(_onTabsChanged);
    if (_ownsController) _tabs.dispose();
    _overviewFocus.dispose();
    _stripScroll.dispose();
    super.dispose();
  }

  void _onNotesChanged() {
    final notes = _notes;
    if (notes != null) _tabs.notesChanged(notes.getNoteById);
  }

  void _onTabsChanged() {
    if (!mounted) return;
    setState(() {});
    _chipKeys.removeWhere(
        (uid, _) => !_tabs.tabs.any((tab) => tab.uid == uid));
    if (!identical(_shown, _tabs.active)) {
      _shown = _tabs.active;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusActive();
        _revealActiveChip();
      });
    }
  }

  /// Fokus in den sichtbaren Tab – dorthin, wo zuletzt getippt wurde. Sonst
  /// bliebe er im versteckten Tab und das Getippte landete unsichtbar dort.
  void _focusActive() {
    if (!mounted) return;
    final node = _tabs.active?.focus ?? _overviewFocus;
    if (node.context != null) node.requestFocus();
  }

  void _revealActiveChip() {
    final tab = _tabs.active;
    final chipContext = tab == null ? null : _chipKeys[tab.uid]?.currentContext;
    if (chipContext == null || !chipContext.mounted) return;
    Scrollable.ensureVisible(chipContext,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    Scrollable.ensureVisible(chipContext,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
  }

  /// „+“ bzw. Strg+O: neue Notiz anlegen oder eine vorhandene als Tab öffnen.
  Future<void> _openMenu() async {
    final box = _plusKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    final choice = await showTabOpenMenu(context, anchor: anchor);
    if (!mounted || choice == null) return;
    final note = choice.note;
    if (note != null) {
      _tabs.openNote(note);
    } else {
      _tabs.newNote(choice.type!);
    }
    // Das Menü gibt beim Schließen den Fokus zurück, wo er vorher war –
    // danach in den (neuen) sichtbaren Tab.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusActive());
  }

  void _closeActive() {
    final tab = _tabs.active;
    if (tab != null) _tabs.close(tab);
  }

  Widget _editorFor(NoteTab tab) {
    switch (tab.type) {
      case 'autopool':
        return AutopoolEditorScreen(note: tab.note);
      case 'shopping':
        return ShoppingListEditorScreen(note: tab.note);
      default:
        return NoteEditorScreen(note: tab.note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _tabs.active;
    return NoteTabsScope(
      controller: _tabs,
      child: CallbackShortcuts(
        // Wie im Windows-Editor.
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyT, control: true):
              _tabs.newNote,
          const SingleActivator(LogicalKeyboardKey.keyN, control: true):
              _tabs.newNote,
          const SingleActivator(LogicalKeyboardKey.keyO, control: true):
              _openMenu,
          const SingleActivator(LogicalKeyboardKey.keyW, control: true):
              _closeActive,
          const SingleActivator(LogicalKeyboardKey.f4, control: true):
              _closeActive,
          const SingleActivator(LogicalKeyboardKey.tab, control: true):
              _tabs.next,
          const SingleActivator(LogicalKeyboardKey.tab,
              control: true, shift: true): _tabs.previous,
          const SingleActivator(LogicalKeyboardKey.pageDown, control: true):
              _tabs.next,
          const SingleActivator(LogicalKeyboardKey.pageUp, control: true):
              _tabs.previous,
        },
        child: Material(
          color: tabStripColor(Theme.of(context)),
          child: Column(
            children: [
              _TabStrip(
                controller: _tabs,
                scroll: _stripScroll,
                chipKeys: _chipKeys,
                plusKey: _plusKey,
                onPlus: _openMenu,
              ),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _TabPage(
                      key: const ValueKey('overview'),
                      active: active == null,
                      focus: _overviewFocus,
                      child: const HomeScreen(),
                    ),
                    for (final tab in _tabs.tabs)
                      if (tab.built)
                        _TabPage(
                          key: ValueKey(tab.uid),
                          active: identical(tab, active),
                          focus: tab.focus,
                          child: EditorTab(
                            controller: _tabs,
                            tab: tab,
                            child: _editorFor(tab),
                          ),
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
}

/// Hintergrund der Tab-Leiste: etwas dunkler als der aktive Tab, der in die
/// Leiste der Seite darunter übergeht (wie im Windows-Editor).
Color tabStripColor(ThemeData theme) {
  final scheme = theme.colorScheme;
  return theme.brightness == Brightness.dark
      ? Color.alphaBlend(Colors.black.withValues(alpha: 0.45), scheme.surface)
      : scheme.surfaceContainerHighest;
}

/// Eine Seite im Tab-Stapel. Versteckte Seiten bleiben erhalten (Schreibmarke,
/// Rückgängig, Bildlauf), laufen aber nicht mit: keine Animationen, kein Fokus,
/// keine Hero-Übergänge (sonst kollidiert der „+“-Knopf der Übersicht).
class _TabPage extends StatelessWidget {
  const _TabPage({
    super.key,
    required this.active,
    required this.focus,
    required this.child,
  });

  final bool active;
  final FocusScopeNode focus;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: !active,
      child: TickerMode(
        enabled: active,
        child: HeroMode(
          enabled: active,
          child: FocusScope(node: focus, child: child),
        ),
      ),
    );
  }
}

/// Die Leiste oben: Übersicht, ein Reiter je offener Notiz, „+“.
class _TabStrip extends StatelessWidget {
  const _TabStrip({
    required this.controller,
    required this.scroll,
    required this.chipKeys,
    required this.plusKey,
    required this.onPlus,
  });

  final NoteTabsController controller;
  final ScrollController scroll;
  final Map<int, GlobalKey> chipKeys;
  final GlobalKey plusKey;
  final VoidCallback onPlus;

  static const double _plusWidth = 44;
  static const double _minTabWidth = 120;
  static const double _maxTabWidth = 220;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final notes = context.watch<NotesProvider>();
    final defaultColor =
        context.select<SettingsProvider, String>((s) => s.defaultNoteColor);
    // Der aktive Reiter geht in die Seite darunter über: bei der Übersicht in
    // ihre AppBar, bei einer Notiz im hellen Design in die Notizfarbe, im
    // dunklen in den Seitenhintergrund (Editoren im Tab haben keine AppBar).
    final barColor = theme.appBarTheme.backgroundColor ?? scheme.surface;
    final pageColor = theme.scaffoldBackgroundColor;
    final idleText = scheme.onSurfaceVariant;
    // Wächst mit großer Systemschrift (eine Zeile à 13 px).
    final height =
        math.max(38.0, MediaQuery.textScalerOf(context).scale(13) * 1.4 + 18);
    final tabs = controller.tabs;
    final active = controller.active;

    final overview = _TabChip(
      active: active == null,
      activeColor: barColor,
      activeText: scheme.onSurface,
      idleText: idleText,
      leading: Icon(Icons.notes_rounded,
          size: 16, color: active == null ? scheme.primary : idleText),
      label: l10n.allNotes,
      onTap: () => controller.activate(null),
    );

    return SizedBox(
      height: height,
      child: Row(
        // Reiter reichen bis an die Seite darunter.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: overview,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tabWidth = tabs.isEmpty
                    ? 0.0
                    : ((constraints.maxWidth - _plusWidth) / tabs.length)
                        .clamp(_minTabWidth, _maxTabWidth);
                return Listener(
                  // Mausrad scrollt die Leiste waagrecht (Flutter tut das nur
                  // mit Umschalt).
                  onPointerSignal: (event) {
                    if (event is! PointerScrollEvent ||
                        !scroll.hasClients ||
                        HardwareKeyboard.instance.isShiftPressed ||
                        event.scrollDelta.dx != 0) {
                      return;
                    }
                    final position = scroll.position;
                    scroll.jumpTo((position.pixels + event.scrollDelta.dy)
                        .clamp(0.0, position.maxScrollExtent));
                  },
                  child: SingleChildScrollView(
                    controller: scroll,
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final tab in tabs)
                          SizedBox(
                            key: chipKeys.putIfAbsent(
                                tab.uid, () => GlobalKey()),
                            width: tabWidth,
                            child: _noteChip(context, l10n, tab, notes,
                                isDark: isDark,
                                pageColor: pageColor,
                                idleText: idleText,
                                defaultColor: defaultColor),
                          ),
                        SizedBox(
                          width: _plusWidth,
                          child: Center(
                            child: IconButton(
                              key: plusKey,
                              icon: const Icon(Icons.add, size: 20),
                              tooltip: l10n.newOrOpenNote,
                              visualDensity: VisualDensity.compact,
                              onPressed: onPlus,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _noteChip(
    BuildContext context,
    AppLocalizations l10n,
    NoteTab tab,
    NotesProvider notes, {
    required bool isDark,
    required Color pageColor,
    required Color idleText,
    required String defaultColor,
  }) {
    final id = tab.noteId;
    final note = (id == null ? null : notes.getNoteById(id)) ?? tab.note;
    final noteColor = _parseColor(note?.color ?? defaultColor);
    final activeColor = isDark ? pageColor : noteColor;
    final activeText = isDark
        ? Colors.white
        : (ThemeData.estimateBrightnessForColor(noteColor) == Brightness.dark
            ? Colors.white
            : Colors.black87);
    return _TabChip(
      active: identical(tab, controller.active),
      activeColor: activeColor,
      activeText: activeText,
      idleText: idleText,
      leading: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: noteColor,
          shape: BoxShape.circle,
          border: Border.all(
              color: (isDark ? Colors.white : Colors.black)
                  .withValues(alpha: 0.35)),
        ),
      ),
      label: tabTitle(tab, note, l10n),
      onTap: () => controller.activate(tab),
      onClose: () => controller.close(tab),
      closeTooltip: l10n.closeTab,
      onContextMenu: (position) => _showMenu(context, l10n, tab, position),
    );
  }

  Future<void> _showMenu(BuildContext context, AppLocalizations l10n,
      NoteTab tab, Offset position) async {
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
          position & const Size(1, 1), Offset.zero & overlay.size),
      items: [
        PopupMenuItem(value: 'close', child: Text(l10n.closeTab)),
        PopupMenuItem(
          value: 'others',
          enabled: controller.tabs.length > 1,
          child: Text(l10n.closeOtherTabs),
        ),
      ],
    );
    if (choice == 'close') {
      await controller.close(tab);
    } else if (choice == 'others') {
      await controller.closeOthers(tab);
    }
  }

  static Color _parseColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
    } catch (_) {
      return const Color(0xFFFFFDE7);
    }
  }
}

/// Name eines Tabs (siehe [noteDisplayName]).
String tabTitle(NoteTab tab, Note? note, AppLocalizations l10n) =>
    noteDisplayName(note, tab.type, l10n);

/// Ein Reiter. × erscheint wie im Windows-Editor beim aktiven Reiter und
/// unter der Maus; die mittlere Maustaste schließt, die rechte zeigt das Menü.
class _TabChip extends StatefulWidget {
  const _TabChip({
    required this.active,
    required this.activeColor,
    required this.activeText,
    required this.idleText,
    required this.leading,
    required this.label,
    required this.onTap,
    this.onClose,
    this.closeTooltip,
    this.onContextMenu,
  });

  final bool active;
  final Color activeColor;
  final Color activeText;
  final Color idleText;
  final Widget leading;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClose;
  final String? closeTooltip;
  final ValueChanged<Offset>? onContextMenu;

  @override
  State<_TabChip> createState() => _TabChipState();
}

class _TabChipState extends State<_TabChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = widget.active
        ? widget.activeColor
        : (_hover
            ? scheme.onSurface.withValues(alpha: 0.06)
            : Colors.transparent);
    final textColor = widget.active ? widget.activeText : widget.idleText;
    final closable = widget.onClose != null;
    final showClose = closable && (widget.active || _hover);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Listener(
        onPointerDown: (event) {
          if (event.buttons & kMiddleMouseButton != 0) widget.onClose?.call();
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onSecondaryTapUp: widget.onContextMenu == null
              ? null
              : (details) => widget.onContextMenu!(details.globalPosition),
          child: Container(
            margin: const EdgeInsets.only(top: 6, left: 1, right: 1),
            padding: EdgeInsets.only(left: 10, right: closable ? 4 : 12),
            decoration: BoxDecoration(
              color: background,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Row(
              mainAxisSize: closable ? MainAxisSize.max : MainAxisSize.min,
              children: [
                widget.leading,
                const SizedBox(width: 8),
                Flexible(
                  fit: closable ? FlexFit.tight : FlexFit.loose,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: textColor,
                      fontWeight:
                          widget.active ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (closable)
                  Visibility(
                    visible: showClose,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Tooltip(
                        message: widget.closeTooltip ?? '',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: widget.onClose,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(Icons.close, size: 16, color: textColor),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
