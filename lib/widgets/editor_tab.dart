import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../providers/note_tabs_controller.dart';

/// Verbindung eines Editors zu seinem Tab im Tab-Modus (Windows/Linux, seit
/// 1.38.0). Fehlt sie, läuft der Editor wie bisher als eigene Seite.
class EditorTab extends InheritedWidget {
  const EditorTab({
    super.key,
    required this.controller,
    required this.tab,
    required super.child,
  });

  final NoteTabsController controller;
  final NoteTab tab;

  /// Ohne Abhängigkeit: ein Editor gehört immer zum selben Tab.
  static EditorTab? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<EditorTab>();

  /// Den eigenen Tab schließen (nach Zurück, Archivieren, Löschen).
  void close() => controller.closeFromEditor(tab);

  /// Eine neue Notiz wurde zum ersten Mal gespeichert.
  void noteCreated(Note note) => controller.noteCreated(tab, note);

  /// Der Editor meldet, wie er anstehende Änderungen sofort speichert.
  void registerFlush(Future<void> Function() flush) => tab.flush = flush;

  /// Über „+“ neu angelegt: Schreibmarke gleich in den Text.
  bool get focusOnStart => tab.isFresh;

  @override
  bool updateShouldNotify(EditorTab oldWidget) =>
      !identical(tab, oldWidget.tab);
}

/// Editor verlassen: im Tab-Modus den Tab schließen, sonst zurück zur
/// vorigen Seite bzw. die App verlassen (Editor aus einem Android-Widget
/// geöffnet, also einzige Seite).
Future<void> leaveEditor(BuildContext context) async {
  final tab = EditorTab.of(context);
  if (tab != null) {
    tab.close();
    return;
  }
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
  } else {
    await SystemNavigator.pop();
  }
}

/// Kopfzeile eines Editors im Tab-Modus: Überschrift und Knöpfe in EINER
/// Zeile. Andi (1.38.0): „Die Überschrift der Notiz ist viel zu weit unten …
/// da ist viel Platz verschwendet“ – die AppBar trug im Tab nur noch die
/// Knöpfe rechts. Ohne Tab bleibt es bei AppBar + Überschrift darunter.
/// Die Zeile steht auf der Notizfarbe, deshalb Knöpfe in der Textfarbe der
/// Notiz (im dunklen Design sonst weiß auf hellgelb).
class EditorTabHeader extends StatelessWidget {
  const EditorTabHeader({
    super.key,
    required this.title,
    required this.actions,
    required this.foreground,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 4, 0),
  });

  final Widget title;
  final List<Widget> actions;
  final Color foreground;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return IconTheme.merge(
      data: IconThemeData(color: foreground),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: foreground,
            disabledForegroundColor: foreground.withValues(alpha: 0.38),
          ),
        ),
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              Expanded(child: title),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// Im Tab-Modus ([header] gesetzt) steht die Kopfzeile fest über dem
/// Bildlauf, sonst bleibt es beim Bildlauf allein.
Widget withTabHeader(Widget? header, Widget scroll) {
  if (header == null) return scroll;
  return Column(children: [header, Expanded(child: scroll)]);
}
