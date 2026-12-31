import 'package:flutter/material.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../models/note.dart';
import '../utils/date_display.dart';
import 'sheet_body.dart';

/// Ein Eintrag im Menü einer Notiz.
class NoteMenuItem {
  const NoteMenuItem({
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.shortcut,
    this.danger = false,
    required this.onTap,
  });

  final IconData? icon;

  /// Statt [icon], z.B. der Kreis in der Notizfarbe.
  final Widget? leading;
  final String title;
  final String? subtitle;

  /// Tastenkürzel rechts im Eintrag (nur am PC angeben).
  final String? shortcut;

  /// Rot (Löschen).
  final bool danger;

  /// Läuft erst, wenn das Menü zu ist – also mit dem Context des Bildschirms
  /// arbeiten, nicht mit dem des Menüs.
  final VoidCallback onTap;
}

/// Das Menü einer Notiz – überall gleich geordnet (⋮ in den Editoren und im
/// Notizzettel, langes Drücken und Rechtsklick in der Übersicht):
///
/// 1. Suchen ([find], nur Textnotizen)
/// 2. was man an der Notiz einstellt ([edit]) und „Weitere Optionen ›“
/// 3. Archivieren und Löschen ([remove])
///
/// [more] ist das Untermenü: seltener Gebrauchtes und alles, was nicht diese
/// eine Notiz betrifft. Neue Einträge zuerst dort unterbringen, damit das
/// Hauptmenü kurz bleibt.
class NoteMenu {
  const NoteMenu({
    this.find,
    required this.edit,
    required this.more,
    this.remove = const [],
  });

  final NoteMenuItem? find;
  final List<NoteMenuItem> edit;
  final List<NoteMenuItem> more;
  final List<NoteMenuItem> remove;
}

/// „Strg+F“ in der Sprache der App („Ctrl+F“ …).
String findShortcutLabel(BuildContext context) =>
    '${MaterialLocalizations.of(context).keyboardKeyControl}+F';

/// Der Farbkreis vor „Farbe“.
Widget noteColorDot(Color color) => Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade300),
      ),
    );

/// [menu] als Blatt von unten. [title] steht darüber, [info] liefert „Erstellt“
/// und „Geändert“ am Ende des Untermenüs.
Future<void> showNoteMenu(
  BuildContext context,
  NoteMenu menu, {
  String? title,
  Note? info,
}) async {
  final chosen = await showModalBottomSheet<NoteMenuItem>(
    context: context,
    // Scrollbar + volle Höhe erlauben, sonst ist das Menü auf dem Desktop
    // (kleines Fenster) unten abgeschnitten – siehe SheetBody.
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _NoteMenuSheet(menu: menu, title: title, info: info),
  );
  if (context.mounted) chosen?.onTap();
}

class _NoteMenuSheet extends StatefulWidget {
  const _NoteMenuSheet({required this.menu, this.title, this.info});

  final NoteMenu menu;
  final String? title;
  final Note? info;

  @override
  State<_NoteMenuSheet> createState() => _NoteMenuSheetState();
}

class _NoteMenuSheetState extends State<_NoteMenuSheet> {
  bool _more = false;

  Widget _tile(NoteMenuItem item) => ListTile(
        leading: item.leading ??
            Icon(item.icon, color: item.danger ? Colors.red : null),
        title: Text(item.title,
            style: item.danger ? const TextStyle(color: Colors.red) : null),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        trailing: item.shortcut == null
            ? null
            : Text(item.shortcut!,
                textDirection: TextDirection.ltr,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey)),
        onTap: () => Navigator.pop(context, item),
      );

  List<Widget> _mainPage(AppLocalizations l10n) {
    final menu = widget.menu;
    return [
      if (widget.title != null) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.title!,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 16),
        const Divider(height: 1),
      ],
      if (menu.find != null) ...[
        _tile(menu.find!),
        const Divider(height: 1),
      ],
      for (final item in menu.edit) _tile(item),
      ListTile(
        leading: const Icon(Icons.more_horiz),
        title: Text(l10n.moreOptions),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => setState(() => _more = true),
      ),
      if (menu.remove.isNotEmpty) ...[
        const Divider(height: 1),
        for (final item in menu.remove) _tile(item),
      ],
    ];
  }

  List<Widget> _morePage(AppLocalizations l10n) {
    final info = widget.info;
    final small =
        Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey);
    return [
      // Zurück ins Hauptmenü.
      ListTile(
        leading: const BackButtonIcon(),
        title: Text(l10n.moreOptions,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        onTap: () => setState(() => _more = false),
      ),
      const Divider(height: 1),
      for (final item in widget.menu.more) _tile(item),
      if (info != null) ...[
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.createdAt(DateDisplay.long(context, info.createdAt)),
                    style: small),
                const SizedBox(height: 4),
                Text(
                    l10n.modifiedAt(DateDisplay.long(context, info.modifiedAt)),
                    style: small),
              ],
            ),
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetBody(
      // Eigener Schlüssel je Seite: Das Untermenü beginnt immer oben.
      key: ValueKey(_more),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _more ? _morePage(l10n) : _mainPage(l10n),
        ),
      ),
    );
  }
}

/// [menu] als Kontextmenü an [position] (Rechtsklick am PC). „Weitere
/// Optionen“ öffnet das Untermenü an derselben Stelle.
Future<void> showNotePopupMenu(
    BuildContext context, NoteMenu menu, Offset position) async {
  final l10n = AppLocalizations.of(context)!;
  final more = NoteMenuItem(
    icon: Icons.more_horiz,
    title: l10n.moreOptions,
    onTap: () {},
  );
  var chosen = await _popup(context, position, [
    if (menu.find != null) [menu.find!],
    [...menu.edit, more],
    if (menu.remove.isNotEmpty) menu.remove,
  ], submenu: more);
  if (chosen == more && context.mounted) {
    chosen = await _popup(context, position, [menu.more]);
  }
  if (context.mounted) chosen?.onTap();
}

Future<NoteMenuItem?> _popup(
  BuildContext context,
  Offset position,
  List<List<NoteMenuItem>> groups, {
  NoteMenuItem? submenu,
}) {
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  return showMenu<NoteMenuItem>(
    context: context,
    position: RelativeRect.fromRect(
      position & const Size(40, 40),
      Offset.zero & overlay.size,
    ),
    items: [
      for (final (i, group) in groups.indexed) ...[
        if (i > 0) const PopupMenuDivider(),
        for (final item in group)
          PopupMenuItem(
            value: item,
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: item.leading ??
                  Icon(item.icon, color: item.danger ? Colors.red : null),
              title: Text(item.title,
                  style:
                      item.danger ? const TextStyle(color: Colors.red) : null),
              trailing: item == submenu ? const Icon(Icons.chevron_right) : null,
            ),
          ),
      ],
    ],
  );
}
