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

/// Handy: „Suchen“ steht dort im ⋮-Menü der Notiz (keine Tasten für Strg+F).
/// `defaultTargetPlatform` statt `Platform`, damit Widget-Tests es setzen
/// können.
bool get findOnTouch =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// Ein durchsuchtes Textfeld (Überschrift oder Notiztext).
class FindField {
  const FindField(this.controller, this.focusNode);

  final FormattedTextController controller;
  final FocusNode focusNode;
}

/// Suchleiste einer Textnotiz (Editor und Notizzettel): Suchbegriff, „3/12“,
/// zurück, weiter, schließen. Die Treffer hebt [FormattedTextController] im
/// Text hervor; der Text selbst bleibt unberührt.
///
/// Beim Schließen steht der aktuelle Treffer markiert im Text – man kann dort
/// gleich weiterschreiben.
class FindBar extends StatefulWidget {
  const FindBar({
    super.key,
    required this.fields,
    required this.noteColor,
    required this.foreground,
    required this.onClosed,
    this.margin = const EdgeInsets.fromLTRB(12, 8, 12, 0),
  });

  /// In Lesereihenfolge.
  final List<FindField> fields;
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

  @override
  void initState() {
    super.initState();
    // Erst nach dem Bild: Die Hervorhebung meldet sich bei den Bildschirmen,
    // und die dürfen nicht mitten im Aufbau neu bauen.
    WidgetsBinding.instance.addPostFrameCallback((_) => start());
  }

  @override
  void dispose() {
    _query.dispose();
    _queryFocus.dispose();
    super.dispose();
  }

  List<(FindField, int)> get _matches => [
        for (final field in widget.fields)
          for (var i = 0; i < field.controller.findMatches.length; i++)
            (field, i),
      ];

  /// Strg+F (auch bei schon offener Leiste): in den Suchbegriff springen, eine
  /// Markierung im Text wird zum Suchbegriff.
  void start() {
    if (!mounted) return;
    for (var i = 0; i < widget.fields.length; i++) {
      final field = widget.fields[i];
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
    for (final field in widget.fields) {
      field.controller
          .setFind(_query.text, colors: FindColors.on(widget.noteColor));
    }
    final matches = _matches;
    var target = matches.indexWhere((match) {
      final field = widget.fields.indexOf(match.$1);
      return field > _anchorField ||
          (field == _anchorField &&
              match.$1.controller.findMatches[match.$2].start >=
                  _anchorOffset);
    });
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

  void _show(int target) {
    final matches = _matches;
    final match = target < 0 ? null : matches[target];
    for (final field in widget.fields) {
      field.controller.setFind(_query.text,
          current: identical(field, match?.$1) ? match!.$2 : -1);
    }
    setState(() => _current = target);
    if (match == null) return;
    final (field, index) = match;
    final offset = field.controller.findMatches[index].start;
    // Weitertippen im Suchfeld sucht ab hier.
    _anchorField = widget.fields.indexOf(field);
    _anchorOffset = offset;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _reveal(field, offset));
  }

  // Treffer ins Bild scrollen: im Notizzettel scrollt das Textfeld selbst, im
  // Editor die Seite darum herum (dort mit etwas Luft zum Rand).
  void _reveal(FindField field, int offset) {
    if (!mounted) return;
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
    final range = match?.$1.controller.findMatches[match.$2];
    // Wer schon wieder im Text schreibt, behält seine Schreibmarke.
    final writing = widget.fields.any((f) => f.focusNode.hasFocus);
    // Am Handy nur gelesen und gesucht: Die Tastatur soll zugehen, nicht im
    // Text wieder aufgehen.
    final reading = findOnTouch && !writing && _origin == null;
    if (reading) _queryFocus.unfocus();
    for (final field in widget.fields) {
      field.controller.setFind('');
    }
    widget.onClosed();
    if (writing || reading) return;
    if (match != null) {
      match.$1.controller.selection =
          TextSelection(baseOffset: range!.start, extentOffset: range.end);
      match.$1.focusNode.requestFocus();
    } else {
      _origin?.focusNode.requestFocus();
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
            [for (final field in widget.fields) field.controller]),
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
