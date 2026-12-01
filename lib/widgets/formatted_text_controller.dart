import 'package:flutter/material.dart';

import '../models/text_format.dart';

/// TextEditingController mit Textformatierung (fett, kursiv, unterstrichen,
/// Farbe, Größe) für Textnotizen.
///
/// Der Text bleibt ein ganz normaler String – das Textfeld, die Tastatur, das
/// Kontextmenü und alles Bisherige funktionieren unverändert. Die Formatierung
/// läuft als ein Stil je Zeichen nebenher und wird bei jeder Textänderung
/// über [TextFormat.realign] mitgeführt (Tippen erbt den Stil davor, wie in
/// Textverarbeitungen). Angezeigt wird sie in [buildTextSpan].
///
/// Ohne Formatierung zeichnet der Controller genau wie ein normaler
/// TextEditingController.
class FormattedTextController extends TextEditingController {
  /// [isTitle]: Controller der Überschrift – liest/schreibt deren Teil der
  /// gespeicherten Formatierung (`title`/`titleRuns`).
  FormattedTextController({
    super.text,
    String formatData = '',
    this.isTitle = false,
  }) {
    _styledText = value.text;
    _styles = _load(_styledText, formatData);
  }

  final bool isTitle;

  List<CharStyle> _load(String text, String data) => isTitle
      ? TextFormat.loadTitle(text, data)
      : TextFormat.load(text, data);

  /// Wert für `Note.autopoolData` aus Überschrift und Notiztext ('' ohne
  /// jede Formatierung).
  static String noteFormatData(
          FormattedTextController title, FormattedTextController content) =>
      TextFormat.encodeNote(
        text: content.text,
        styles: content._styles,
        title: title.text,
        titleStyles: title._styles,
      );

  late String _styledText;
  late List<CharStyle> _styles;

  /// Vorgewählter Stil für die nächste Eingabe (Knopf gedrückt ohne
  /// Markierung). Gilt, bis die Schreibmarke woanders hingesetzt wird.
  CharStyle? _typingStyle;

  @override
  set value(TextEditingValue newValue) {
    final old = super.value;
    if (newValue.text != _styledText) {
      _styles = TextFormat.realign(_styledText, _styles, newValue.text,
          insertStyle: _typingStyle);
      _styledText = newValue.text;
    } else if (newValue.selection != old.selection) {
      // Nur die Schreibmarke bewegt → Vorwahl verwerfen, ab jetzt gilt wieder
      // der Stil an der neuen Stelle.
      _typingStyle = null;
    }
    super.value = newValue;
  }

  /// Stil je Zeichen (nur lesen).
  List<CharStyle> get styles => List.unmodifiable(_styles);

  /// Gibt es irgendeine Formatierung?
  bool get hasFormatting => _styles.any((s) => !s.isPlain);

  /// Gibt es Text mit geänderter Größe? Dann darf das Textfeld die Zeilenhöhe
  /// nicht fest vorgeben (sonst überlappen große Zeilen).
  bool get hasSizes => _styles.any((s) => s.size != FormatSize.normal);

  /// Formatierung NUR dieses Feldes als `autopoolData`-Wert ('' ohne
  /// Formatierung). Für die ganze Notiz [noteFormatData] nehmen.
  String get formatData => TextFormat.encode(_styledText, _styles);

  /// Kompakter Vergleichswert der Formatierung (ohne Text), z.B. für Undo.
  String get runsKey => TextFormat.runsKey(_styles);

  /// Text und Formatierung gemeinsam ersetzen (Laden, Fremdänderung, Undo).
  void setTextAndFormat(String text, String formatData,
      {TextSelection? selection}) {
    _applyStyles(text, _load(text, formatData), selection);
  }

  /// Wie [setTextAndFormat], aber mit fertigen Stilen (Undo-Schnappschuss).
  void setTextAndStyles(String text, List<CharStyle> styles,
      {TextSelection? selection}) {
    _applyStyles(
        text,
        styles.length == text.length
            ? List<CharStyle>.of(styles)
            : TextFormat.realign(text, styles, text),
        selection);
  }

  void _applyStyles(
      String text, List<CharStyle> styles, TextSelection? selection) {
    final changedFormat = TextFormat.runsKey(styles) != runsKey;
    _styles = styles;
    _styledText = text;
    _typingStyle = null;
    final newValue = TextEditingValue(
      text: text,
      selection: selection ??
          TextSelection.collapsed(
              offset: value.selection.baseOffset.clamp(0, text.length)),
    );
    if (newValue == super.value) {
      if (changedFormat) notifyListeners();
    } else {
      super.value = newValue;
    }
  }

  bool get _hasRange =>
      selection.isValid && !selection.isCollapsed && text.isNotEmpty;

  /// Stil an der Schreibmarke bzw. gemeinsamer Stil der Markierung – für die
  /// Anzeige der Knöpfe (fett ist nur „an“, wenn ALLES Markierte fett ist).
  CharStyle get currentStyle {
    if (_typingStyle != null) return _typingStyle!;
    final sel = selection;
    if (!sel.isValid || _styles.isEmpty) return CharStyle.plain;
    if (_hasRange) {
      final start = sel.start.clamp(0, _styles.length);
      final end = sel.end.clamp(0, _styles.length);
      if (start >= end) return CharStyle.plain;
      final first = _styles[start];
      var bold = true, italic = true, underline = true;
      int? color = first.color;
      int size = first.size;
      for (var i = start; i < end; i++) {
        final s = _styles[i];
        bold &= s.bold;
        italic &= s.italic;
        underline &= s.underline;
        if (s.color != color) color = null;
        if (s.size != size) size = FormatSize.normal;
      }
      return CharStyle(
          bold: bold,
          italic: italic,
          underline: underline,
          color: color,
          size: size);
    }
    final offset = sel.baseOffset;
    if (offset > 0 && offset <= _styles.length) return _styles[offset - 1];
    if (offset == 0) return _styles.first;
    return CharStyle.plain;
  }

  void toggleBold() => _toggle((s) => s.bold, (s, v) => s.copyWith(bold: v));

  void toggleItalic() =>
      _toggle((s) => s.italic, (s, v) => s.copyWith(italic: v));

  void toggleUnderline() =>
      _toggle((s) => s.underline, (s, v) => s.copyWith(underline: v));

  /// Textfarbe setzen (`null` = automatisch).
  void setColor(int? color) => _apply((s) => s.copyWith(color: () => color));

  /// Größenstufe setzen, siehe [FormatSize].
  void setSize(int size) => _apply((s) => s.copyWith(size: size));

  /// Alle Formatierungen der Markierung entfernen.
  void clearFormatting() => _apply((_) => CharStyle.plain);

  void _toggle(bool Function(CharStyle) get,
      CharStyle Function(CharStyle, bool) set) {
    final on = !get(currentStyle);
    _apply((s) => set(s, on));
  }

  void _apply(CharStyle Function(CharStyle) change) {
    final sel = selection;
    if (!sel.isValid) return;
    if (!_hasRange) {
      _typingStyle = change(currentStyle);
      notifyListeners();
      return;
    }
    final start = sel.start.clamp(0, _styles.length);
    final end = sel.end.clamp(0, _styles.length);
    final updated = List<CharStyle>.of(_styles);
    for (var i = start; i < end; i++) {
      updated[i] = change(updated[i]);
    }
    _styles = updated;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    // Sicherheitsnetz: Stile immer passend zum angezeigten Text.
    if (_styledText != text) {
      _styles = TextFormat.realign(_styledText, _styles, text);
      _styledText = text;
    }
    if (!hasFormatting) {
      return super.buildTextSpan(
          context: context, style: style, withComposing: withComposing);
    }
    final composing = withComposing && value.isComposingRangeValid
        ? value.composing
        : TextRange.empty;
    return TextSpan(
      style: style,
      children: TextFormat.spans(
        text,
        _styles,
        style?.fontSize ?? 14,
        baseColor: style?.color,
        composing: composing,
      ),
    );
  }
}
