import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// Textformatierung für Textnotizen (seit 1.36.0, Testfunktion).
///
/// SPEICHERUNG: Der reine Text bleibt unverändert in `Note.content` – Liste,
/// Suche, Android-Widget, Druck und ältere App-Versionen sehen ihn wie bisher.
/// Die Formatierung steht im Struktur-Datenfeld `Note.autopoolData`, das bei
/// Textnotizen sonst leer ist. Ältere Versionen reichen dieses Feld beim
/// Abgleich unverändert weiter (`copyWith` behält es), auch wenn sie den Text
/// ändern. Deshalb speichert die Formatierung den Text mit, auf den sie sich
/// bezieht: Passt er nicht mehr zu `content`, wird sie per [TextFormat.realign]
/// an den neuen Text angepasst – Text geht dabei nie verloren, im
/// schlimmsten Fall verrutscht eine Markierung.
///
/// Ohne jede Formatierung bleibt das Feld leer – unformatierte Notizen sehen
/// in der Datenbank und auf Drive genau aus wie vor 1.36.0.

/// Größenstufen. Gespeichert wird die Stufe, nicht die Punktgröße, damit die
/// eingestellte Schriftgröße der App (Einstellungen → Design) weiter wirkt.
class FormatSize {
  static const int small = -1;
  static const int normal = 0;
  static const int large = 1;
  static const int huge = 2;

  static const List<int> all = [small, normal, large, huge];

  static double factor(int size) {
    switch (size) {
      case small:
        return 0.85;
      case large:
        return 1.3;
      case huge:
        return 1.7;
      default:
        return 1.0;
    }
  }
}

/// Feste Textfarben. Kräftig genug für die hellen Notizfarben; `null` heißt
/// „automatisch“ (dunkel oder hell je nach Notizfarbe, wie bisher).
class FormatColors {
  static const List<int> all = [
    0xFFD32F2F, // Rot
    0xFFEF6C00, // Orange
    0xFF2E7D32, // Grün
    0xFF1565C0, // Blau
    0xFF7B1FA2, // Lila
    0xFF757575, // Grau
  ];
}

/// Stil eines einzelnen Zeichens.
@immutable
class CharStyle {
  final bool bold;
  final bool italic;
  final bool underline;

  /// ARGB-Farbe, `null` = automatische Textfarbe der Notiz.
  final int? color;

  /// Größenstufe, siehe [FormatSize].
  final int size;

  const CharStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.color,
    this.size = FormatSize.normal,
  });

  static const CharStyle plain = CharStyle();

  bool get isPlain =>
      !bold && !italic && !underline && color == null && size == 0;

  CharStyle copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    int? Function()? color,
    int? size,
  }) {
    return CharStyle(
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      color: color != null ? color() : this.color,
      size: size ?? this.size,
    );
  }

  /// Flutter-Stil für diesen Zeichenstil; [baseFontSize] ist die Schriftgröße
  /// des Textfelds (Größenstufen sind Faktoren darauf), [baseColor] seine
  /// Textfarbe.
  ///
  /// Die Unterstreichung bekommt die Farbe des Textes ausdrücklich: Das
  /// dunkle Material-Design gibt Textfeldern eine HELLE Strichfarbe mit, auf
  /// den hellen Notizfarben war der Strich dann kaum zu sehen.
  TextStyle? toTextStyle(double baseFontSize, {Color? baseColor}) {
    if (isPlain) return null;
    return TextStyle(
      fontWeight: bold ? FontWeight.bold : null,
      fontStyle: italic ? FontStyle.italic : null,
      decoration: underline ? TextDecoration.underline : null,
      decorationColor:
          underline ? (color != null ? Color(color!) : baseColor) : null,
      color: color != null ? Color(color!) : null,
      fontSize: size != FormatSize.normal
          ? baseFontSize * FormatSize.factor(size)
          : null,
    );
  }

  Map<String, dynamic> _toJson(int length) {
    final m = <String, dynamic>{'n': length};
    if (bold) m['b'] = 1;
    if (italic) m['i'] = 1;
    if (underline) m['u'] = 1;
    if (color != null) {
      m['c'] = '#${(color! & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    }
    if (size != FormatSize.normal) m['s'] = size;
    return m;
  }

  static CharStyle _fromJson(Map<String, dynamic> m) {
    int? color;
    final c = m['c'];
    if (c is String && c.startsWith('#') && c.length == 7) {
      final v = int.tryParse(c.substring(1), radix: 16);
      if (v != null) color = 0xFF000000 | v;
    }
    final s = m['s'];
    var size = s is int ? s : FormatSize.normal;
    if (!FormatSize.all.contains(size)) size = FormatSize.normal;
    return CharStyle(
      bold: m['b'] == 1 || m['b'] == true,
      italic: m['i'] == 1 || m['i'] == true,
      underline: m['u'] == 1 || m['u'] == true,
      color: color,
      size: size,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CharStyle &&
      other.bold == bold &&
      other.italic == italic &&
      other.underline == underline &&
      other.color == color &&
      other.size == size;

  @override
  int get hashCode => Object.hash(bold, italic, underline, color, size);
}

/// Laden, Speichern, Anpassen und Darstellen der Formatierung.
///
/// Intern gibt es einen [CharStyle] je UTF-16-Einheit des Textes (so zählt
/// auch der TextEditingController). Gespeichert wird lauflängen-kodiert.
class TextFormat {
  static const String _marker = 'fmt';
  static const int _version = 1;

  /// Ist [data] (aus `Note.autopoolData`) eine gespeicherte Formatierung?
  static bool isFormatData(String data) {
    if (data.isEmpty || !data.startsWith('{')) return false;
    try {
      final m = jsonDecode(data);
      return m is Map && m[_marker] is int;
    } catch (_) {
      return false;
    }
  }

  /// Der in [data] mitgespeicherte Text ('' bei fremden/kaputten Daten).
  static String textOf(String data) {
    try {
      final m = jsonDecode(data);
      if (m is Map && m[_marker] is int) return m['text'] as String? ?? '';
    } catch (_) {}
    return '';
  }

  /// Die in [data] mitgespeicherte Überschrift ('' wenn keine).
  static String titleOf(String data) {
    try {
      final m = jsonDecode(data);
      if (m is Map && m[_marker] is int) return m['title'] as String? ?? '';
    } catch (_) {}
    return '';
  }

  /// Formatierung des Notiztextes aus [data] lesen und an [content]
  /// anpassen. Fehlende, fremde oder kaputte Daten ergeben einfach
  /// unformatierten Text.
  static List<CharStyle> load(String content, String data) =>
      _loadPart(content, data, 'text', 'runs');

  /// Formatierung der Überschrift (seit 1.37.0, Schlüssel `title` +
  /// `titleRuns`; 1.36.0 kennt sie nicht und lässt sie beim Lesen weg).
  static List<CharStyle> loadTitle(String title, String data) =>
      _loadPart(title, data, 'title', 'titleRuns');

  static List<CharStyle> _loadPart(
      String current, String data, String textKey, String runsKey) {
    final plain = List<CharStyle>.filled(current.length, CharStyle.plain);
    if (data.isEmpty || !data.startsWith('{')) return plain;
    try {
      final m = jsonDecode(data);
      if (m is! Map || m[_marker] is! int) return plain;
      final text = m[textKey];
      if (text is! String) return plain;
      final runs = m[runsKey];
      final styles = <CharStyle>[];
      if (runs is List) {
        for (final r in runs) {
          if (r is! Map) continue;
          final n = r['n'];
          if (n is! int || n <= 0) continue;
          final style = CharStyle._fromJson(Map<String, dynamic>.from(r));
          for (var i = 0; i < n && styles.length < text.length; i++) {
            styles.add(style);
          }
        }
      }
      // Zu kurze Läufe (kaputte Daten) mit „normal“ auffüllen.
      while (styles.length < text.length) {
        styles.add(CharStyle.plain);
      }
      if (text == current) return styles;
      // Text wurde woanders geändert (z.B. mit einer älteren App-Version, die
      // die Formatierung nicht kennt) → Formatierung an den neuen Text anpassen.
      return realign(text, styles, current);
    } catch (_) {
      return plain;
    }
  }

  /// Formatierung des Notiztextes allein ('' ohne Formatierung).
  static String encode(String text, List<CharStyle> styles) =>
      encodeNote(text: text, styles: styles);

  /// Formatierung für `Note.autopoolData`: Notiztext und – falls formatiert –
  /// Überschrift. Leer, wenn nichts formatiert ist (unformatierte Notizen
  /// sehen so aus wie vor 1.36.0).
  static String encodeNote({
    required String text,
    required List<CharStyle> styles,
    String title = '',
    List<CharStyle> titleStyles = const [],
  }) {
    final textPlain = styles.every((s) => s.isPlain);
    final titlePlain = titleStyles.every((s) => s.isPlain);
    if (textPlain && titlePlain) return '';
    final m = <String, dynamic>{
      _marker: _version,
      'text': text,
      'runs': _runs(text, styles),
    };
    if (!titlePlain) {
      m['title'] = title;
      m['titleRuns'] = _runs(title, titleStyles);
    }
    return jsonEncode(m);
  }

  static List<Map<String, dynamic>> _runs(String text, List<CharStyle> styles) {
    final runs = <Map<String, dynamic>>[];
    var i = 0;
    while (i < text.length && i < styles.length) {
      var j = i + 1;
      while (j < text.length && j < styles.length && styles[j] == styles[i]) {
        j++;
      }
      runs.add(styles[i]._toJson(j - i));
      i = j;
    }
    return runs;
  }

  /// Nur die Läufe (ohne Text) – kompakter Vergleichswert, z.B. für Undo.
  static String runsKey(List<CharStyle> styles) {
    if (styles.every((s) => s.isPlain)) return '';
    final b = StringBuffer();
    var i = 0;
    while (i < styles.length) {
      var j = i + 1;
      while (j < styles.length && styles[j] == styles[i]) {
        j++;
      }
      b.write(jsonEncode(styles[i]._toJson(j - i)));
      i = j;
    }
    return b.toString();
  }

  /// Formatierung von [oldText] auf [newText] übertragen.
  ///
  /// Gemeinsamer Anfang und gemeinsames Ende behalten ihren Stil. Neu
  /// eingefügter Text bekommt [insertStyle] (vom Nutzer vorgewählt) bzw. den
  /// Stil des ersetzten Textes oder – reines Einfügen – des Zeichens davor
  /// (wie in Textverarbeitungen). Sind mehrere Zeilen betroffen (Abgleich mit
  /// einem anderen Gerät), werden zuerst unveränderte Zeilen einander
  /// zugeordnet, damit Formatierungen zwischen zwei Änderungen erhalten bleiben.
  static List<CharStyle> realign(
    String oldText,
    List<CharStyle> oldStyles,
    String newText, {
    CharStyle? insertStyle,
  }) {
    if (oldStyles.length != oldText.length) {
      oldStyles = [
        ...oldStyles.take(oldText.length),
        for (var i = oldStyles.length; i < oldText.length; i++) CharStyle.plain,
      ];
    }
    if (oldText == newText) return List<CharStyle>.of(oldStyles);
    final out = List<CharStyle>.filled(newText.length, CharStyle.plain);
    _alignRange(oldText, oldStyles, 0, oldText.length, newText, out, 0,
        newText.length, insertStyle,
        allowLines: true);
    return out;
  }

  static void _alignRange(
    String oldText,
    List<CharStyle> oldStyles,
    int os,
    int oe,
    String newText,
    List<CharStyle> out,
    int ns,
    int ne,
    CharStyle? insertStyle, {
    required bool allowLines,
  }) {
    // Gemeinsamer Anfang.
    var p = 0;
    while (os + p < oe &&
        ns + p < ne &&
        oldText.codeUnitAt(os + p) == newText.codeUnitAt(ns + p)) {
      out[ns + p] = oldStyles[os + p];
      p++;
    }
    // Gemeinsames Ende (ohne den Anfang zu überlappen).
    var s = 0;
    while (oe - s - 1 >= os + p &&
        ne - s - 1 >= ns + p &&
        oldText.codeUnitAt(oe - s - 1) == newText.codeUnitAt(ne - s - 1)) {
      out[ne - s - 1] = oldStyles[oe - s - 1];
      s++;
    }
    final oMidS = os + p, oMidE = oe - s;
    final nMidS = ns + p, nMidE = ne - s;
    if (nMidS >= nMidE) return; // nur gelöscht (oder gar nichts geändert)

    if (allowLines &&
        insertStyle == null &&
        oMidE > oMidS &&
        _hasNewline(oldText, oMidS, oMidE) &&
        _hasNewline(newText, nMidS, nMidE) &&
        _alignLines(oldText, oldStyles, oMidS, oMidE, newText, out, nMidS,
            nMidE)) {
      return;
    }

    final CharStyle fill;
    if (insertStyle != null) {
      fill = insertStyle;
    } else if (oMidE > oMidS) {
      fill = oldStyles[oMidS]; // ersetzt: Stil des ersetzten Textes
    } else if (oMidS > 0) {
      fill = oldStyles[oMidS - 1]; // eingefügt: Stil des Zeichens davor
    } else if (oMidS < oldStyles.length) {
      fill = oldStyles[oMidS]; // ganz am Anfang: Stil des Zeichens danach
    } else {
      fill = CharStyle.plain;
    }
    for (var i = nMidS; i < nMidE; i++) {
      out[i] = fill;
    }
  }

  static bool _hasNewline(String t, int s, int e) {
    for (var i = s; i < e; i++) {
      if (t.codeUnitAt(i) == 0x0A) return true;
    }
    return false;
  }

  /// Zeilen in den geänderten Bereichen paaren (längste gemeinsame
  /// Teilfolge). Gibt false zurück, wenn der Bereich zu groß ist – dann bleibt
  /// es beim einfachen Verfahren.
  static bool _alignLines(
    String oldText,
    List<CharStyle> oldStyles,
    int os,
    int oe,
    String newText,
    List<CharStyle> out,
    int ns,
    int ne,
  ) {
    final oldLines = _lineStarts(oldText, os, oe);
    final newLines = _lineStarts(newText, ns, ne);
    final n = oldLines.length - 1, m = newLines.length - 1;
    if (n * m > 400000) return false;

    String line(String t, List<int> starts, int k) =>
        t.substring(starts[k], starts[k + 1]);

    // LCS-Tabelle von hinten: lcs[i][j] = Länge ab Zeile i bzw. j.
    final w = m + 1;
    final lcs = Int32List((n + 1) * (m + 1));
    for (var i = n - 1; i >= 0; i--) {
      final a = line(oldText, oldLines, i);
      for (var j = m - 1; j >= 0; j--) {
        lcs[i * w + j] = a == line(newText, newLines, j)
            ? lcs[(i + 1) * w + j + 1] + 1
            : (lcs[(i + 1) * w + j] >= lcs[i * w + j + 1]
                ? lcs[(i + 1) * w + j]
                : lcs[i * w + j + 1]);
      }
    }
    if (lcs[0] == 0) return false;

    // Abschnitte zwischen gleichen Zeilen einzeln anpassen.
    var i = 0, j = 0;
    var pendI = 0, pendJ = 0; // Beginn des offenen ungleichen Abschnitts
    void flush(int toI, int toJ) {
      if (toJ > pendJ) {
        _alignRange(oldText, oldStyles, oldLines[pendI], oldLines[toI],
            newText, out, newLines[pendJ], newLines[toJ], null,
            allowLines: false);
      }
    }

    while (i < n && j < m) {
      if (line(oldText, oldLines, i) == line(newText, newLines, j)) {
        flush(i, j);
        final o0 = oldLines[i], n0 = newLines[j];
        final len = oldLines[i + 1] - o0;
        for (var k = 0; k < len; k++) {
          out[n0 + k] = oldStyles[o0 + k];
        }
        i++;
        j++;
        pendI = i;
        pendJ = j;
      } else if (lcs[(i + 1) * w + j] >= lcs[i * w + j + 1]) {
        i++;
      } else {
        j++;
      }
    }
    flush(n, m);
    return true;
  }

  /// Zeilenanfänge im Bereich [s, e) plus [e] als Abschluss. Jede Zeile
  /// enthält ihr abschließendes `\n`.
  static List<int> _lineStarts(String t, int s, int e) {
    final starts = <int>[s];
    for (var i = s; i < e; i++) {
      if (t.codeUnitAt(i) == 0x0A && i + 1 < e) starts.add(i + 1);
    }
    starts.add(e);
    return starts;
  }

  /// Rote Wellenlinie unter falsch geschriebenen Wörtern (wie im
  /// Windows-Editor und in Flutters eigener Rechtschreibprüfung).
  static const Color misspelledColor = Color(0xFFE53935);

  /// Text mit Formatierung als [TextSpan]-Kinder (für Anzeige ohne Editor).
  /// [composing] wird zusätzlich unterstrichen (Eingabe der Tastatur),
  /// [misspelled] (sortiert, ohne Überlappung) bekommt eine rote Wellenlinie,
  /// [found] (ebenso) den Hintergrund eines Suchtreffers, [currentFound] ist
  /// der gerade angesprungene davon.
  static List<InlineSpan> spans(
    String text,
    List<CharStyle> styles,
    double baseFontSize, {
    Color? baseColor,
    TextRange composing = TextRange.empty,
    List<TextRange> misspelled = const [],
    List<TextRange> found = const [],
    int currentFound = -1,
    FindColors findColors = FindColors.warm,
  }) {
    final children = <InlineSpan>[];
    bool inComposing(int i) =>
        composing.isValid &&
        !composing.isCollapsed &&
        i >= composing.start &&
        i < composing.end;
    CharStyle styleAt(int i) =>
        i < styles.length ? styles[i] : CharStyle.plain;
    // Nächster Rechtschreibfehler; i wächst nur, also reicht ein Zeiger.
    var m = 0;
    bool inMisspelled(int i) {
      while (m < misspelled.length && misspelled[m].end <= i) {
        m++;
      }
      return m < misspelled.length && misspelled[m].start <= i;
    }

    // Suchtreffer an der Stelle i (Nummer in [found]) oder -1.
    var f = 0;
    int foundAt(int i) {
      while (f < found.length && found[f].end <= i) {
        f++;
      }
      return f < found.length && found[f].start <= i ? f : -1;
    }

    var i = 0;
    while (i < text.length) {
      final st = styleAt(i);
      final comp = inComposing(i);
      final mis = inMisspelled(i);
      final hit = foundAt(i);
      var j = i + 1;
      while (j < text.length &&
          styleAt(j) == st &&
          inComposing(j) == comp &&
          inMisspelled(j) == mis &&
          foundAt(j) == hit) {
        j++;
      }
      var ts = st.toTextStyle(baseFontSize, baseColor: baseColor);
      if (comp) {
        ts = (ts ?? const TextStyle()).copyWith(
          decoration: TextDecoration.underline,
          decorationColor: ts?.color ?? baseColor,
        );
      } else if (mis) {
        ts = (ts ?? const TextStyle()).copyWith(
          decoration: TextDecoration.underline,
          decorationStyle: TextDecorationStyle.wavy,
          decorationColor: misspelledColor,
        );
      }
      if (hit >= 0) {
        // Eigene Textfarbe: Weiß auf dunkler Notiz oder eine gewählte
        // Schriftfarbe wäre auf dem Treffer nicht lesbar.
        final current = hit == currentFound;
        ts = (ts ?? const TextStyle()).copyWith(
          backgroundColor: current ? findColors.current : findColors.match,
          color: current ? findColors.currentText : const Color(0xDD000000),
        );
      }
      children.add(TextSpan(text: text.substring(i, j), style: ts));
      i = j;
    }
    return children;
  }
}

/// Farben der Suchtreffer: orange, auf gelben/orangen/roten Notizen blau –
/// sonst gingen sie im Hintergrund unter.
class FindColors {
  const FindColors._(this.match, this.current, this.currentText);

  final Color match;
  final Color current;
  final Color currentText;

  static const FindColors warm =
      FindColors._(Color(0xFFFFCC80), Color(0xFFFF6D00), Color(0xFF000000));
  static const FindColors cool =
      FindColors._(Color(0xFF90CAF9), Color(0xFF1565C0), Color(0xFFFFFFFF));

  static FindColors on(Color background) {
    final dr = background.r - warm.match.r;
    final dg = background.g - warm.match.g;
    final db = background.b - warm.match.b;
    return dr * dr + dg * dg + db * db < 0.15 ? cool : warm;
  }
}
