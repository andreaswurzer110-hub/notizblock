import 'package:flutter/material.dart';

import '../models/text_format.dart';
import 'formatted_text_controller.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

/// Formatleiste unter dem Textfeld (Testfunktion „Textformatierung“).
///
/// Wirkt auf den markierten Text; ohne Markierung gilt die Wahl für das, was
/// als Nächstes getippt wird. Farbe und Größe klappen eine zweite Zeile ÜBER
/// der Leiste auf – bewusst kein Popup-Menü: Ein Menü ist eine eigene Route,
/// nimmt dem Textfeld den Fokus und auf dem Desktop damit die sichtbare
/// Markierung. Aus demselben Grund steckt alles in einer
/// [TextFieldTapRegion]: Ein Klick auf die Leiste zählt als Klick ins
/// Textfeld, der Fokus (und am Handy die Tastatur) bleibt.
class FormatBar extends StatefulWidget {
  final FormattedTextController controller;
  final Color background;
  final Color foreground;

  /// Nach jeder Formatierung über die Leiste (der Notizzettel speichert damit
  /// – sein Textfeld meldet sich nur bei getipptem Text).
  final VoidCallback? onFormatted;

  /// Fett ist fest an (Überschrift ist immer fett) – Knopf gesperrt.
  final bool boldLocked;

  const FormatBar({
    super.key,
    required this.controller,
    required this.background,
    required this.foreground,
    this.onFormatted,
    this.boldLocked = false,
  });

  @override
  State<FormatBar> createState() => _FormatBarState();
}

enum _Panel { none, color, size }

class _FormatBarState extends State<FormatBar> {
  _Panel _panel = _Panel.none;

  void _togglePanel(_Panel p) =>
      setState(() => _panel = _panel == p ? _Panel.none : p);

  /// Formatierung ausführen und melden.
  void _format(VoidCallback action) {
    action();
    widget.onFormatted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fg = widget.foreground;
    return TextFieldTapRegion(
      child: Material(
        color: widget.background,
        child: SafeArea(
          top: false,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final style = widget.controller.currentStyle;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Divider(height: 1, color: fg.withValues(alpha: 0.15)),
                  if (_panel == _Panel.color) _colorRow(l10n, style),
                  if (_panel == _Panel.size) _sizeRow(l10n, style),
                  _row([
                    _button(
                      icon: Icons.format_bold,
                      tooltip: l10n.formatBold,
                      active: style.bold || widget.boldLocked,
                      onPressed: widget.boldLocked
                          ? null
                          : () => _format(widget.controller.toggleBold),
                    ),
                    _button(
                      icon: Icons.format_italic,
                      tooltip: l10n.formatItalic,
                      active: style.italic,
                      onPressed: () => _format(widget.controller.toggleItalic),
                    ),
                    _button(
                      icon: Icons.format_underlined,
                      tooltip: l10n.formatUnderline,
                      active: style.underline,
                      onPressed: () => _format(widget.controller.toggleUnderline),
                    ),
                    _button(
                      icon: Icons.format_color_text,
                      tooltip: l10n.formatColor,
                      active: _panel == _Panel.color,
                      iconColor:
                          style.color != null ? Color(style.color!) : null,
                      onPressed: () => _togglePanel(_Panel.color),
                    ),
                    _button(
                      icon: Icons.format_size,
                      tooltip: l10n.fontSize,
                      active: _panel == _Panel.size ||
                          style.size != FormatSize.normal,
                      onPressed: () => _togglePanel(_Panel.size),
                    ),
                    _button(
                      icon: Icons.format_clear,
                      tooltip: l10n.formatClear,
                      active: false,
                      onPressed: () {
                        _format(widget.controller.clearFormatting);
                        setState(() => _panel = _Panel.none);
                      },
                    ),
                  ]),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Knöpfe gleichmäßig verteilt; wird es zu eng (sehr schmales Fenster),
  /// lässt sich die Zeile seitlich schieben statt überzulaufen.
  Widget _row(List<Widget> children) {
    return LayoutBuilder(builder: (context, constraints) {
      const minWidth = 6 * 44.0;
      final row = Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: children,
      );
      if (constraints.maxWidth >= minWidth) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: row,
        );
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: minWidth, child: row),
      );
    });
  }

  Widget _button({
    required IconData icon,
    required String tooltip,
    required bool active,
    required VoidCallback? onPressed,
    Color? iconColor,
  }) {
    final fg = widget.foreground;
    return IconButton(
      icon: Icon(icon,
          color: iconColor ??
              (onPressed == null ? fg.withValues(alpha: 0.45) : fg)),
      tooltip: tooltip,
      isSelected: active,
      style: IconButton.styleFrom(
        foregroundColor: fg,
        backgroundColor: active ? fg.withValues(alpha: 0.14) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onPressed,
    );
  }

  Widget _colorRow(AppLocalizations l10n, CharStyle style) {
    final fg = widget.foreground;
    Widget swatch({
      required int? color,
      required String? tooltip,
    }) {
      final selected = style.color == color;
      final circle = Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color != null ? Color(color) : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? fg : fg.withValues(alpha: 0.25),
            width: selected ? 3 : 1,
          ),
        ),
        child: color == null
            ? Icon(Icons.format_color_reset, size: 18, color: fg)
            : null,
      );
      final button = InkResponse(
        radius: 22,
        onTap: () {
          _format(() => widget.controller.setColor(color));
          setState(() => _panel = _Panel.none);
        },
        child: Padding(padding: const EdgeInsets.all(7), child: circle),
      );
      return tooltip != null
          ? Tooltip(message: tooltip, child: button)
          : Semantics(button: true, selected: selected, child: button);
    }

    return _panelRow([
      swatch(color: null, tooltip: l10n.formatColorAuto),
      for (final c in FormatColors.all) swatch(color: c, tooltip: null),
    ], minWidth: 7 * 44.0);
  }

  Widget _sizeRow(AppLocalizations l10n, CharStyle style) {
    final fg = widget.foreground;
    final names = {
      FormatSize.small: l10n.formatSizeSmall,
      FormatSize.normal: l10n.formatSizeNormal,
      FormatSize.large: l10n.formatSizeLarge,
      FormatSize.huge: l10n.formatSizeHuge,
    };
    return _panelRow([
      for (final s in FormatSize.all)
        Tooltip(
          message: names[s]!,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              _format(() => widget.controller.setSize(s));
              setState(() => _panel = _Panel.none);
            },
            child: Ink(
              width: 52,
              height: 44,
              decoration: BoxDecoration(
                color: style.size == s ? fg.withValues(alpha: 0.14) : null,
                borderRadius: BorderRadius.circular(10),
              ),
              // Größenmuster „A“: ein Bild der Stufe, kein Lesetext – deshalb
              // nicht mit der Systemschrift skalieren (sonst sprengt es die
              // Zeile).
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    'A',
                    style: TextStyle(
                      color: fg,
                      fontSize: 16 * FormatSize.factor(s),
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ], minWidth: 4 * 56.0);
  }

  Widget _panelRow(List<Widget> children, {required double minWidth}) {
    return LayoutBuilder(builder: (context, constraints) {
      final row = Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: children,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: constraints.maxWidth >= minWidth
            ? row
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: minWidth, child: row),
              ),
      );
    });
  }
}
