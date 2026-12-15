import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../utils/steuerzeichen.dart';

/// Auswahl im „+“-Menü des Tab-Modus: eine neue Notiz dieser Art oder eine
/// vorhandene Notiz.
class TabOpenChoice {
  const TabOpenChoice.create(String this.type) : note = null;
  const TabOpenChoice.open(Note this.note) : type = null;

  final String? type;
  final Note? note;
}

/// „+“ im Tab-Modus (seit 1.38.0). Andi: „ich brauche nicht nur eine
/// Möglichkeit über das Plus neue Notizen hinzuzufügen, sondern auch die
/// Möglichkeit, bestehende als Tab zu öffnen“. Oben die drei Arten zum
/// Anlegen, darunter ein Suchfeld (Schreibmarke gleich drin) und die Notizen,
/// zuletzt bearbeitete zuerst. ↑/↓ wählen, Enter öffnet, Esc schließt.
Future<TabOpenChoice?> showTabOpenMenu(
  BuildContext context, {
  required Rect anchor,
}) {
  return showGeneralDialog<TabOpenChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (context, animation, secondaryAnimation) =>
        _TabOpenMenu(anchor: anchor),
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// Name einer Notiz für Reiter und Menü: Überschrift, sonst die erste Zeile
/// des Textes (wie der Windows-Editor bei ungespeicherten Dateien), sonst die
/// Art der Notiz.
String noteDisplayName(Note? note, String type, AppLocalizations l10n) {
  if (note != null) {
    final title = _firstLine(note.title);
    if (title.isNotEmpty) return title;
    if (!note.isAutopool && !note.isShopping) {
      final line = _firstLine(note.content);
      if (line.isNotEmpty) return line;
    }
  }
  switch (type) {
    case 'shopping':
      return l10n.shoppingList;
    case 'autopool':
      return l10n.autopool;
    default:
      return l10n.newNote;
  }
}

String _firstLine(String text) {
  for (final line in anzeigeText(text).split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isNotEmpty) return trimmed;
  }
  return '';
}

class _TabOpenMenu extends StatefulWidget {
  const _TabOpenMenu({required this.anchor});

  final Rect anchor;

  @override
  State<_TabOpenMenu> createState() => _TabOpenMenuState();
}

class _TabOpenMenuState extends State<_TabOpenMenu> {
  static const double _width = 340;

  final TextEditingController _query = TextEditingController();
  final ScrollController _list = ScrollController();
  // Markierte Zeile für Enter; -1 = keine (erst beim Tippen oder mit ↓).
  int _highlight = -1;

  @override
  void dispose() {
    _query.dispose();
    _list.dispose();
    super.dispose();
  }

  List<Note> _matches(NotesProvider notes) {
    final q = _query.text.trim().toLowerCase();
    final all = notes.allNotes
        .where((n) =>
            q.isEmpty ||
            n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return all;
  }

  void _move(int delta, int count, double rowHeight) {
    if (count == 0) return;
    setState(() => _highlight = (_highlight + delta).clamp(0, count - 1));
    if (!_list.hasClients) return;
    final top = _highlight * rowHeight;
    final position = _list.position;
    if (top < position.pixels) {
      _list.jumpTo(top);
    } else if (top + rowHeight > position.pixels + position.viewportDimension) {
      _list.jumpTo(top + rowHeight - position.viewportDimension);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final media = MediaQuery.of(context);
    final notes = context.watch<NotesProvider>();
    final matches = _matches(notes);
    final scaler = MediaQuery.textScalerOf(context);
    // Zeilenhöhe wächst mit großer Systemschrift (eine Zeile à 14 px).
    final rowHeight = math.max(40.0, scaler.scale(14) * 1.4 + 16);

    final width = math.min(_width, media.size.width - 16);
    final left = widget.anchor.left
        .clamp(8.0, math.max(8.0, media.size.width - width - 8))
        .toDouble();
    final top = widget.anchor.bottom + 2;
    final maxHeight = math.max(200.0, media.size.height - top - 12);

    Widget caption(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Text(
            text,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
          ),
        );

    Widget createRow(IconData icon, String label, String type) => InkWell(
          onTap: () => Navigator.pop(context, TabOpenChoice.create(type)),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: rowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),
          ),
        );

    void openHighlighted() {
      final index = _highlight >= 0 ? _highlight : -1;
      if (index < 0 || index >= matches.length) return;
      Navigator.pop(context, TabOpenChoice.open(matches[index]));
    }

    final search = CallbackShortcuts(
      // ↑/↓ wählen in der Liste statt die Schreibmarke im Feld zu bewegen.
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _move(1, matches.length, rowHeight),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _move(-1, matches.length, rowHeight),
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
        child: TextField(
          controller: _query,
          autofocus: true,
          // Gefüllt und ohne Rahmen wie die Suche der Übersicht (Design der
          // App), nur flacher.
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search, size: 20),
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          onChanged: (_) => setState(() {
            _highlight = _query.text.trim().isEmpty ? -1 : 0;
            if (_list.hasClients) _list.jumpTo(0);
          }),
          onSubmitted: (_) => openHighlighted(),
        ),
      ),
    );

    final list = matches.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.noNotes,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          )
        : ListView.builder(
            controller: _list,
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 6),
            itemExtent: rowHeight,
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final note = matches[index];
              return _NoteRow(
                note: note,
                name: noteDisplayName(note, note.type, l10n),
                highlighted: index == _highlight,
                onTap: () =>
                    Navigator.pop(context, TabOpenChoice.open(note)),
              );
            },
          );

    return Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          width: width,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Material(
              elevation: 8,
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  caption(l10n.tabMenuNew),
                  createRow(Icons.notes, l10n.noteTypeNote, 'text'),
                  createRow(Icons.shopping_cart_outlined, l10n.shoppingList,
                      'shopping'),
                  createRow(
                      Icons.table_chart_outlined, l10n.autopool, 'autopool'),
                  const Divider(height: 9),
                  caption(l10n.tabMenuOpen),
                  search,
                  Flexible(child: list),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({
    required this.note,
    required this.name,
    required this.highlighted,
    required this.onTap,
  });

  final Note note;
  final String name;
  final bool highlighted;
  final VoidCallback onTap;

  static Color _parseColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
    } catch (_) {
      return const Color(0xFFFFFDE7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: highlighted
          ? scheme.primary.withValues(alpha: 0.12)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _parseColor(note.color),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: (isDark ? Colors.white : Colors.black)
                          .withValues(alpha: 0.35)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              if (note.isShopping || note.isAutopool) ...[
                const SizedBox(width: 8),
                Icon(
                  note.isShopping
                      ? Icons.shopping_cart_outlined
                      : Icons.table_chart_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
