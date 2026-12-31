import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../models/text_format.dart';
import '../services/spell_check_service.dart';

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
///
/// Seit 1.39.0 unterstreicht er außerdem falsch geschriebene Wörter mit einer
/// roten Wellenlinie ([configureSpellCheck]). Auch das läuft nebenher: der
/// Text bleibt unberührt, nur die Anzeige bekommt die Linie.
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
      _spellTextChanged(_styledText, newValue.text,
          typing: newValue.text.length > _styledText.length &&
              newValue.selection.isCollapsed);
      _styles = TextFormat.realign(_styledText, _styles, newValue.text,
          insertStyle: _typingStyle);
      _styledText = newValue.text;
    } else if (newValue.selection != old.selection) {
      // Nur die Schreibmarke bewegt → Vorwahl verwerfen, ab jetzt gilt wieder
      // der Stil an der neuen Stelle.
      _typingStyle = null;
      // Wort fertig getippt und weitergeklickt → jetzt darf es unterstrichen
      // werden.
      _spellTyping = false;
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
    if (text != _styledText) _spellTextChanged(_styledText, text, typing: false);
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
      _spellTextChanged(_styledText, text, typing: false);
      _styles = TextFormat.realign(_styledText, _styles, text);
      _styledText = text;
    }
    final composing = withComposing && value.isComposingRangeValid
        ? value.composing
        : TextRange.empty;
    final misspelled = _visibleSpellRanges(composing);
    final found = findMatches;
    if (!hasFormatting && misspelled.isEmpty && found.isEmpty) {
      return super.buildTextSpan(
          context: context, style: style, withComposing: withComposing);
    }
    return TextSpan(
      style: style,
      children: TextFormat.spans(
        text,
        _styles,
        style?.fontSize ?? 14,
        baseColor: style?.color,
        composing: composing,
        misspelled: misspelled,
        found: found,
        currentFound: _findCurrent,
        findColors: _findColors,
      ),
    );
  }

  // --- Suche in der Notiz (Strg+F, seit 1.47.0) ----------------------------

  String _findQuery = '';
  int _findCurrent = -1;
  FindColors _findColors = FindColors.warm;
  String? _findText;
  List<TextRange> _findMatches = const [];

  /// Fundstellen des Suchbegriffs im aktuellen Text, Groß-/Kleinschreibung
  /// egal. Nach einer Textänderung sucht der nächste Aufruf neu.
  List<TextRange> get findMatches {
    if (_findText != text) {
      _findText = text;
      _findMatches = _findQuery.isEmpty
          ? const []
          : [
              for (final m in RegExp(RegExp.escape(_findQuery),
                      caseSensitive: false, unicode: true)
                  .allMatches(text))
                TextRange(start: m.start, end: m.end),
            ];
    }
    return _findMatches;
  }

  /// Suchbegriff ('' = Suche aus) und angesprungener Treffer (-1 = keiner).
  /// Ändert nur die Anzeige, weder Text noch Schreibmarke.
  void setFind(String query, {int current = -1, FindColors? colors}) {
    colors ??= _findColors;
    if (query == _findQuery &&
        current == _findCurrent &&
        identical(colors, _findColors)) {
      return;
    }
    if (query != _findQuery) _findText = null;
    _findQuery = query;
    _findCurrent = current;
    _findColors = colors;
    notifyListeners();
  }

  // --- Rechtschreibprüfung (seit 1.39.0) -----------------------------------

  SpellingService? _spell;
  String _spellLanguage = '';
  List<SpellIssue> _spellIssues = const [];
  Timer? _spellTimer;
  int _spellRun = 0;
  bool _disposed = false;

  /// Letzte Änderung war Tippen an der Schreibmarke: das Wort direkt davor
  /// wird noch geschrieben und erst unterstrichen, wenn es fertig ist (Leer-
  /// oder Satzzeichen, Klick woanders) – wie im Windows-Editor.
  bool _spellTyping = false;

  /// Pause nach dem Tippen, bis neu geprüft wird.
  static const Duration spellDelay = Duration(milliseconds: 400);

  /// Gefundene Fehler (Positionen im aktuellen Text).
  List<SpellIssue> get spellIssues => _spellIssues;

  /// Prüfung dieses Feldes und Sprache (für Vorschläge im Kontextmenü).
  SpellingService? get spellService => _spell;
  String get spellLanguage => _spellLanguage;

  /// Prüfung ein- ([service] gesetzt) oder ausschalten. Darf in `build`
  /// aufgerufen werden: tut nur etwas, wenn sich Dienst oder Sprache ändern.
  void configureSpellCheck(SpellingService? service, String language) {
    if (_disposed) return;
    if (identical(service, _spell) && language == _spellLanguage) return;
    _spell?.removeListener(_onSpellServiceChanged);
    _spell = service;
    _spellLanguage = language;
    _spell?.addListener(_onSpellServiceChanged);
    _spellTimer?.cancel();
    _spellRun++;
    if (service == null) {
      if (_spellIssues.isNotEmpty) {
        _spellIssues = const [];
        // Nicht mitten im build benachrichtigen.
        scheduleMicrotask(_notifyIfAlive);
      }
      return;
    }
    _scheduleSpellCheck(Duration.zero);
  }

  /// Fehler, in dem [offset] liegt (Anfang bis Ende einschließlich).
  SpellIssue? spellIssueAt(int offset) {
    for (final issue in _spellIssues) {
      if (issue.contains(offset)) return issue;
    }
    return null;
  }

  void _notifyIfAlive() {
    if (!_disposed) notifyListeners();
  }

  // Wort aufgenommen/ignoriert (auch in einem anderen Feld) → neu prüfen.
  void _onSpellServiceChanged() => _scheduleSpellCheck(Duration.zero);

  void _scheduleSpellCheck(Duration delay) {
    if (_spell == null || _disposed) return;
    _spellTimer?.cancel();
    _spellTimer = Timer(delay, _runSpellCheck);
  }

  Future<void> _runSpellCheck() async {
    final service = _spell;
    if (service == null || _disposed) return;
    final checked = text;
    final language = _spellLanguage;
    final run = ++_spellRun;
    final issues = await service.checkText(checked, language);
    if (_disposed ||
        run != _spellRun ||
        !identical(service, _spell) ||
        text != checked) {
      return;
    }
    final next = issues ?? const <SpellIssue>[];
    if (listEquals(next, _spellIssues)) return;
    _spellIssues = next;
    notifyListeners();
  }

  /// Text geändert: Fehler vor und nach der Änderung mitschieben, Wörter im
  /// geänderten Bereich verwerfen (die prüft der nächste Durchgang).
  void _spellTextChanged(String oldText, String newText,
      {required bool typing}) {
    _spellTyping = typing;
    if (_spellIssues.isNotEmpty) {
      _spellIssues = mapSpellIssues(_spellIssues, oldText, newText);
    }
    _scheduleSpellCheck(spellDelay);
  }

  static final RegExp _wordChar = RegExp(r"[\p{L}\p{N}\p{M}'’\-]", unicode: true);

  static bool _isWordChar(String text, int index) =>
      index >= 0 &&
      index < text.length &&
      _wordChar.hasMatch(text[index]);

  /// Fehlerstellen von [oldText] auf [newText] übertragen.
  @visibleForTesting
  static List<SpellIssue> mapSpellIssues(
      List<SpellIssue> issues, String oldText, String newText) {
    final minLen =
        oldText.length < newText.length ? oldText.length : newText.length;
    var prefix = 0;
    while (prefix < minLen &&
        oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }
    var suffix = 0;
    while (suffix < minLen - prefix &&
        oldText.codeUnitAt(oldText.length - 1 - suffix) ==
            newText.codeUnitAt(newText.length - 1 - suffix)) {
      suffix++;
    }
    final oldEnd = oldText.length - suffix;
    final newEnd = newText.length - suffix;
    final delta = newText.length - oldText.length;
    final out = <SpellIssue>[];
    for (final issue in issues) {
      if (issue.end < prefix ||
          // Direkt dahinter geändert, aber nicht am Wort weitergeschrieben
          // (Leerzeichen, Satzzeichen getippt).
          (issue.end == prefix && !_isWordChar(newText, prefix))) {
        out.add(issue);
      } else if (issue.start > oldEnd ||
          (issue.start == oldEnd && !_isWordChar(newText, newEnd - 1))) {
        out.add(issue.shifted(delta));
      }
    }
    return out;
  }

  /// Bereiche, die gerade eine Wellenlinie bekommen.
  List<TextRange> _visibleSpellRanges(TextRange composing) {
    if (_spellIssues.isEmpty || _spell == null) return const [];
    final sel = selection;
    final cursor = sel.isValid && sel.isCollapsed ? sel.baseOffset : -1;
    final out = <TextRange>[];
    for (final issue in _spellIssues) {
      if (issue.end > text.length) continue;
      // Wort wird gerade getippt.
      if (_spellTyping && cursor == issue.end) continue;
      // Wort steckt noch in der Eingabe der Tastatur (Android, IME).
      if (composing.isValid &&
          !composing.isCollapsed &&
          issue.start < composing.end &&
          composing.start < issue.end) {
        continue;
      }
      out.add(TextRange(start: issue.start, end: issue.end));
    }
    return out;
  }

  @override
  void dispose() {
    _disposed = true;
    _spellTimer?.cancel();
    _spell?.removeListener(_onSpellServiceChanged);
    _spell = null;
    super.dispose();
  }
}
