import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../models/text_format.dart';
import 'formatted_text_controller.dart';

/// Tasten der Suche (seit 1.47.0): Strg+F öffnet sie, F3 / Umschalt+F3 springt
/// weiter/zurück, Esc schließt.
///
/// Hört direkt auf die Tastatur statt über `CallbackShortcuts`: Eine frisch
/// geöffnete Notiz hat noch keinen Fokus, und dann kämen die Tasten dort nie
/// an – Strg+F ginge erst nach einem Klick in den Text. Dafür prüft es selbst,
/// ob seine Seite gerade vorne ist (kein Dialog darüber, Tab sichtbar).
class FindShortcuts extends StatefulWidget {
  const FindShortcuts({
    super.key,
    required this.onFind,
    this.isOpen = false,
    this.onNext,
    this.onPrevious,
    this.onClose,
    required this.child,
  });

  /// Strg+F; null = hier gibt es gerade nichts zu suchen.
  final VoidCallback? onFind;

  /// Suche ist offen – nur dann wirken F3 und Esc.
  final bool isOpen;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onClose;
  final Widget child;

  @override
  State<FindShortcuts> createState() => _FindShortcutsState();
}

class _FindShortcutsState extends State<FindShortcuts> {
  static const _find = SingleActivator(LogicalKeyboardKey.keyF,
      control: true, includeRepeats: false);
  static const _next = SingleActivator(LogicalKeyboardKey.f3);
  static const _previous =
      SingleActivator(LogicalKeyboardKey.f3, shift: true);
  static const _close = SingleActivator(LogicalKeyboardKey.escape);

  ModalRoute<dynamic>? _route;
  // Versteckte Tabs laufen ohne TickerMode (siehe _TabPage).
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _visible = TickerMode.valuesOf(context).enabled;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (!mounted || !_visible || !(_route?.isCurrent ?? true)) return false;
    final keys = HardwareKeyboard.instance;
    VoidCallback? action;
    if (_find.accepts(event, keys)) {
      action = widget.onFind;
    } else if (widget.isOpen) {
      if (_next.accepts(event, keys)) {
        action = widget.onNext;
      } else if (_previous.accepts(event, keys)) {
        action = widget.onPrevious;
      } else if (_close.accepts(event, keys)) {
        action = widget.onClose;
      }
    }
    if (action == null) return false;
    action();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Handy: Bildschirmtastatur statt Strg+F, gesucht wird über das ⋮-Menü.
/// `defaultTargetPlatform` statt `Platform`, damit Widget-Tests es setzen
/// können.
bool get findOnTouch =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// Ein durchsuchtes Textfeld (Überschrift, Notiztext, Artikel, Tabellenzelle).
class FindField {
  const FindField(this.controller, this.focusNode,
      {this.background, this.onReveal});

  final FormattedTextController controller;
  final FocusNode focusNode;

  /// Eigene Hintergrundfarbe (gefärbte Autopool-Zeile) statt der Notizfarbe –
  /// danach richtet sich die Farbe der Treffer.
  final Color? background;

  /// Nur für Text ohne Eingabefeld (erledigter Artikel): ins Bild holen.
  final VoidCallback? onReveal;

  // Listen und Tabellen liefern die Felder bei jedem Aufruf neu; gemeint ist
  // dasselbe Feld, solange es derselbe Controller ist.
  @override
  bool operator ==(Object other) =>
      other is FindField && identical(other.controller, controller);

  @override
  int get hashCode => identityHashCode(controller);
}

/// Suchleiste einer Notiz (Editoren und Notizzettel): Suchbegriff, „3/12“,
/// zurück, weiter, schließen. Die Treffer hebt [FormattedTextController] im
/// Text hervor; der Text selbst bleibt unberührt.
///
/// Beim Schließen steht der aktuelle Treffer markiert im Text – man kann dort
/// gleich weiterschreiben.
class FindBar extends StatefulWidget {
  const FindBar({
    super.key,
    required this.fields,
    this.changes,
    required this.noteColor,
    required this.foreground,
    required this.onClosed,
    this.margin = const EdgeInsets.fromLTRB(12, 8, 12, 0),
  });

  /// Alle Felder in Lesereihenfolge. Eine Funktion, weil Einkaufsliste und
  /// Autopool laufend Felder dazubekommen, verlieren und umsortieren.
  final List<FindField> Function() fields;

  /// Meldet solche Änderungen; null = immer dieselben Felder.
  final Listenable? changes;
  final Color noteColor;

  /// Textfarbe der Notiz.
  final Color foreground;

  /// Leiste ausblenden (die Hervorhebung ist da schon weg).
  final VoidCallback onClosed;
  final EdgeInsets margin;

  @override
  State<FindBar> createState() => FindBarState();
}

class FindBarState extends State<FindBar> {
  final TextEditingController _query = TextEditingController();
  final FocusNode _queryFocus = FocusNode();

  // Aktueller Treffer, gezählt über alle Felder; -1 = keiner.
  int _current = -1;
  // Ab hier wird beim Tippen des Suchbegriffs gesucht: Feld und Stelle.
  int _anchorField = 0;
  int _anchorOffset = 0;
  // Feld mit der Schreibmarke beim Öffnen – dorthin geht es zurück.
  FindField? _origin;
  // Feld und Nummer des aktuellen Treffers.
  FormattedTextController? _currentController;
  int _currentIndex = -1;

  @override
  void initState() {
    super.initState();
    // Erst nach dem Bild: Die Hervorhebung meldet sich bei den Bildschirmen,
    // und die dürfen nicht mitten im Aufbau neu bauen.
    WidgetsBinding.instance.addPostFrameCallback((_) => start());
    widget.changes?.addListener(_fieldsChanged);
  }

  @override
  void didUpdateWidget(FindBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.changes != widget.changes) {
      oldWidget.changes?.removeListener(_fieldsChanged);
      widget.changes?.addListener(_fieldsChanged);
    }
  }

  @override
  void dispose() {
    widget.changes?.removeListener(_fieldsChanged);
    _query.dispose();
    _queryFocus.dispose();
    super.dispose();
  }

  /// Alle Treffer: Feld, dessen Platz in der Reihenfolge, Nummer im Feld.
  List<({FindField field, int position, int index})> get _matches => [
        for (final (position, field) in widget.fields().indexed)
          for (var i = 0; i < field.controller.findMatches.length; i++)
            (field: field, position: position, index: i),
      ];

  bool _refreshing = false;

  // Zeilen dazugekommen, weg oder umsortiert (auch durch einen Abgleich): neue
  // Felder ebenso hervorheben, ohne zu springen. Erst nach dem Bild, die
  // Meldung kommt mitten aus einem setState.
  void _fieldsChanged() {
    if (_refreshing) return;
    _refreshing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshing = false;
      if (!mounted) return;
      _setQuery();
      final matches = _matches;
      var target = matches.indexWhere((match) =>
          identical(match.field.controller, _currentController) &&
          match.index == _currentIndex);
      if (target < 0) target = math.min(_current, matches.length - 1);
      _mark(target);
    });
  }

  void _setQuery() {
    for (final field in widget.fields()) {
      field.controller.setFind(_query.text,
          current: identical(field.controller, _currentController)
              ? _currentIndex
              : -1,
          colors: FindColors.on(field.background ?? widget.noteColor));
    }
  }

  /// Strg+F (auch bei schon offener Leiste): in den Suchbegriff springen, eine
  /// Markierung im Text wird zum Suchbegriff.
  void start() {
    if (!mounted) return;
    for (final (i, field) in widget.fields().indexed) {
      if (!field.focusNode.hasFocus) continue;
      final selection = field.controller.selection;
      _origin = field;
      _anchorField = i;
      _anchorOffset = math.max(0, selection.start);
      if (selection.isValid && !selection.isCollapsed) {
        final marked = selection.textInside(field.controller.text);
        if (marked.trim().isNotEmpty && !marked.contains('\n')) {
          _query.text = marked;
        }
      }
    }
    _query.selection =
        TextSelection(baseOffset: 0, extentOffset: _query.text.length);
    _queryFocus.requestFocus();
    _search();
  }

  // Suchbegriff geändert: erster Treffer ab der Ausgangsstelle, sonst von vorn.
  void _search() {
    _setQuery();
    final matches = _matches;
    var target = matches.indexWhere((match) =>
        match.position > _anchorField ||
        (match.position == _anchorField &&
            match.field.controller.findMatches[match.index].start >=
                _anchorOffset));
    if (target < 0 && matches.isNotEmpty) target = 0;
    _show(target);
  }

  void next() => _step(1);

  void previous() => _step(-1);

  void _step(int by) {
    final count = _matches.length;
    if (count == 0) return;
    // Der Text kann sich seit dem letzten Sprung geändert haben.
    final from = _current < 0 ? (by > 0 ? -1 : 0) : math.min(_current, count - 1);
    _show((from + by) % count);
  }

  // Treffer Nummer [target] als den aktuellen kennzeichnen (-1 = keiner).
  void _mark(int target) {
    final match = target < 0 ? null : _matches[target];
    _currentController = match?.field.controller;
    _currentIndex = match?.index ?? -1;
    _setQuery();
    setState(() => _current = target);
  }

  void _show(int target) {
    _mark(target);
    if (target < 0) return;
    final (:field, :position, :index) = _matches[target];
    final offset = field.controller.findMatches[index].start;
    // Weitertippen im Suchfeld sucht ab hier.
    _anchorField = position;
    _anchorOffset = offset;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _reveal(field, offset));
  }

  // Treffer ins Bild scrollen: im Text-Notizzettel scrollt das Textfeld selbst,
  // sonst die Seite darum herum (dort mit etwas Luft zum Rand).
  void _reveal(FindField field, int offset) {
    if (!mounted) return;
    if (field.onReveal != null) return field.onReveal!();
    final editable =
        field.focusNode.context?.findAncestorStateOfType<EditableTextState>();
    if (editable == null || offset > field.controller.text.length) return;
    final position = TextPosition(offset: offset);
    editable.bringIntoView(position);
    final render = editable.renderEditable;
    render.showOnScreen(
        rect: render.getLocalRectForCaret(position).inflate(48));
  }

  void close() {
    final matches = _matches;
    final match = _current >= 0 && matches.isNotEmpty
        ? matches[math.min(_current, matches.length - 1)]
        : null;
    final range = match?.field.controller.findMatches[match.index];
    final fields = widget.fields();
    // Wer schon wieder im Text schreibt, behält seine Schreibmarke.
    final writing = fields.any((f) => f.focusNode.hasFocus);
    // Am Handy nur gelesen und gesucht: Die Tastatur soll zugehen, nicht im
    // Text wieder aufgehen.
    final reading = findOnTouch && !writing && _origin == null;
    if (reading) _queryFocus.unfocus();
    for (final field in fields) {
      field.controller.setFind('');
    }
    widget.onClosed();
    if (writing || reading) return;
    if (match != null) {
      // Ein erledigter Artikel hat kein Feld zum Weiterschreiben.
      if (match.field.onReveal != null) return;
      final FindField(:controller, :focusNode) = match.field;
      final selection =
          TextSelection(baseOffset: range!.start, extentOffset: range.end);
      controller.selection = selection;
      focusNode.requestFocus();
      // Einzeilige Felder markieren am PC beim Fokussieren alles – danach
      // wieder nur den Treffer.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (focusNode.hasFocus && selection.end <= controller.text.length) {
          controller.selection = selection;
        }
      });
    } else if (fields.contains(_origin)) {
      _origin!.focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dim = widget.foreground.withValues(alpha: 0.6);
    Widget button(IconData icon, String tooltip, VoidCallback? onPressed) =>
        // Der Klick soll dem Suchfeld nicht den Fokus nehmen.
        TextFieldTapRegion(
          child: IconButton(
            icon: Icon(icon),
            iconSize: 20,
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            color: widget.foreground,
            disabledColor: widget.foreground.withValues(alpha: 0.3),
            tooltip: tooltip,
            onPressed: onPressed,
          ),
        );

    return Container(
      margin: widget.margin,
      padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
            widget.foreground.withValues(alpha: 0.08), widget.noteColor),
        borderRadius: BorderRadius.circular(8),
      ),
      // Der Text kann sich bei offener Leiste ändern (Tippen, Abgleich).
      child: ListenableBuilder(
        listenable: Listenable.merge(
            [for (final field in widget.fields()) field.controller]),
        builder: (context, field) {
          final count = _matches.length;
          return Row(
            children: [
              Icon(Icons.search, size: 18, color: dim),
              const SizedBox(width: 8),
              Expanded(child: field!),
              if (_query.text.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${math.min(_current + 1, count)}/$count',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 12, color: dim),
                      ),
                    ),
                  ),
                ),
              button(Icons.keyboard_arrow_up, l10n.findPrevious,
                  count > 0 ? previous : null),
              button(Icons.keyboard_arrow_down, l10n.findNext,
                  count > 0 ? next : null),
              button(Icons.close, l10n.close, close),
            ],
          );
        },
        child: Shortcuts(
          // Strg+Z/Y im Suchfeld gelten dem Suchbegriff – sonst nähme der
          // Editor (gleiche Tasten außen herum) die Notiz zurück.
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.keyZ, control: true):
                UndoTextIntent(SelectionChangedCause.keyboard),
            SingleActivator(LogicalKeyboardKey.keyY, control: true):
                RedoTextIntent(SelectionChangedCause.keyboard),
            SingleActivator(LogicalKeyboardKey.keyZ,
                control: true,
                shift: true): RedoTextIntent(SelectionChangedCause.keyboard),
          },
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter, shift: true):
                  previous,
              const SingleActivator(LogicalKeyboardKey.numpadEnter,
                  shift: true): previous,
              const SingleActivator(LogicalKeyboardKey.enter): next,
              const SingleActivator(LogicalKeyboardKey.numpadEnter): next,
            },
            child: TextField(
              controller: _query,
              focusNode: _queryFocus,
              style: TextStyle(fontSize: 14, color: widget.foreground),
              cursorColor: widget.foreground,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.search,
                hintStyle: TextStyle(
                    color: widget.foreground.withValues(alpha: 0.4)),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (_) => _search(),
              // Eingabetaste der Bildschirmtastatur: weiter, Fokus bleibt.
              onEditingComplete: next,
            ),
          ),
        ),
      ),
    );
  }
}
