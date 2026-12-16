import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'spell_words.dart';

/// Rechtschreibprüfung mit Hunspell, dieselbe Prüfung wie in LibreOffice,
/// Firefox und GNOME.
/// - Linux (seit 1.40.0): Die Bibliothek bringt die GNOME-Laufzeit des Snaps
///   mit (`gnome-42-2204`), die Wörterbücher liegen im Snap unter
///   `$SNAP/usr/share/hunspell` (Teil `woerterbuecher` in
///   `snap/snapcraft.yaml`). Ein Snap darf die Wörterbücher des Systems nicht
///   lesen (dafür bräuchte es eine Store-Freigabe).
/// - Android (seit 1.40.1): `libhunspell.so` wird aus
///   `android/app/src/main/cpp` gebaut, die Wörterbücher liegen im APK
///   (`assets/hunspell`, dieselben wie im Snap).
///
/// Bewusst ohne Flutter: läuft im eigenen Isolate (`spell_check_hunspell.dart`),
/// weil das Laden eines Wörterbuchs bis ~170 ms dauert (Griechisch) und
/// Vorschläge spürbar rechnen.

/// Wörter: Buchstaben, Zeichen, Ziffern; Apostroph und Bindestrich nur
/// zwischen ihnen („geht's“, „E-Mail“).
final RegExp _wordPattern =
    RegExp(r"[\p{L}\p{M}\p{N}]+(?:['’\-][\p{L}\p{M}\p{N}]+)*", unicode: true);
final RegExp _digit = RegExp(r'\p{N}', unicode: true);

/// Nicht prüfen: einzelne Buchstaben, alles mit Ziffern und Abkürzungen in
/// Großbuchstaben („PC“, „ACP“) – wie in LibreOffice.
bool _skipWord(String word) {
  if (word.runes.length < 2) return true;
  if (_digit.hasMatch(word)) return true;
  if (word == word.toUpperCase() && word != word.toLowerCase()) return true;
  return false;
}

String _normalize(String word) => word.replaceAll('’', "'");

/// Falsche Wörter eines Absatzes als flache Liste `[start, ende, …]`
/// (UTF-16 wie Dart-Strings). Ein Wort mit Bindestrich ist richtig, wenn das
/// Wörterbuch es als Ganzes kennt oder jeder Teil stimmt („Notizblock-App“);
/// sonst werden nur die falschen Teile unterstrichen.
List<int> hunspellIssues(
    String paragraph, bool Function(String word) isCorrect) {
  final out = <int>[];
  for (final m in _wordPattern.allMatches(paragraph)) {
    final word = m[0]!;
    if (_skipWord(word)) continue;
    if (isCorrect(_normalize(word))) continue;
    if (!word.contains('-')) {
      out
        ..add(m.start)
        ..add(m.end);
      continue;
    }
    var pos = m.start;
    for (final part in word.split('-')) {
      if (!_skipWord(part) && !isCorrect(_normalize(part))) {
        out
          ..add(pos)
          ..add(pos + part.length);
      }
      pos += part.length + 1;
    }
  }
  return out;
}

/// Wörterbücher, deren Ländervariante nicht `xx_XX` heißt.
const Map<String, List<String>> _preferred = {
  'en': ['en_US', 'en_GB'],
  'pt': ['pt_BR', 'pt_PT'],
  'cs': ['cs_CZ'],
  'da': ['da_DK'],
  'el': ['el_GR'],
  'sl': ['sl_SI'],
  'uk': ['uk_UA'],
  'sr': ['sr_RS'],
  'sq': ['sq_AL'],
  'fr': ['fr_FR', 'fr'],
  'nl': ['nl_NL', 'nl'],
};

/// Passendes Wörterbuch zur Sprache (BCP-47 wie `de-AT`, `sr-Latn`) oder
/// null. Mit Schrift (`sr-Latn`) nur ein Wörterbuch derselben Schrift –
/// sonst würde lateinisch Geschriebenes gegen das kyrillische geprüft.
String? pickDictionary(String languageTag, Iterable<String> available) {
  final names = available.toSet();
  final parts = languageTag.replaceAll('_', '-').split('-');
  final lang = parts.first.toLowerCase();
  String? script;
  String? region;
  for (final part in parts.skip(1)) {
    if (part.length == 4) {
      script = part[0].toUpperCase() + part.substring(1).toLowerCase();
    } else if (part.length == 2 || part.length == 3) {
      region = part.toUpperCase();
    }
  }
  if (script != null) {
    final base = '${lang}_$script';
    if (region != null && names.contains('${base}_$region')) {
      return '${base}_$region';
    }
    if (names.contains(base)) return base;
    final any = names.where((n) => n.startsWith('${base}_')).toList()..sort();
    return any.isEmpty ? null : any.first;
  }
  if (region != null && names.contains('${lang}_$region')) {
    return '${lang}_$region';
  }
  for (final n in [
    ...?_preferred[lang],
    lang,
    '${lang}_${lang.toUpperCase()}',
  ]) {
    if (names.contains(n)) return n;
  }
  // Irgendeine Ländervariante, aber keine mit Schrift (sr_Latn_RS).
  final any = names
      .where((n) => n.startsWith('${lang}_') && n.split('_').length == 2)
      .toList()
    ..sort();
  return any.isEmpty ? null : any.first;
}

/// Englisch als Zweitsprache (seit 1.40.3): Was das Wörterbuch der Sprache
/// nicht kennt, ist auch richtig, wenn es Englisch ist. Andi am Handy:
/// „Audio“ und „Doomsday“ waren rot unterwellt (Windows kennt beide);
/// ebenso „App“, „Cloud“, „Email“ und „Do“ (Donnerstag). Englische Wörter
/// stehen in Notizen jeder Sprache.
List<String> fallbackDictionaries(
    String languageTag, Iterable<String> available) {
  final lang = languageTag.replaceAll('_', '-').split('-').first.toLowerCase();
  if (lang == 'en') return const [];
  final names = available.toSet();
  return [
    for (final n in const ['en_US', 'en_GB'])
      if (names.contains(n)) n,
  ];
}

/// Gilt für [word] die Zweitsprache Englisch? Im Deutschen nur bei großem
/// Anfangsbuchstaben (seit 1.40.5): Englische Wörter in deutschem Text sind
/// Hauptwörter („Audio“, „Doomsday“, „App“), ein kleingeschriebenes Wort, das
/// nur Englisch ist, ist dagegen fast immer ein Tippfehler. Andi in der
/// Zorin-VM: „halo“ und „test“ blieben ohne Linie. Windows macht es genauso:
/// „halo“, „test“, „the“ rot, „Halo“, „Audio“, „Doomsday“ richtig.
bool secondLanguageApplies(String word, String languageTag) {
  final lang = languageTag.replaceAll('_', '-').split('-').first.toLowerCase();
  if (lang != 'de') return true;
  return word.isNotEmpty && _isUpper(word[0]);
}

/// Deutsche Zusammensetzung aus zwei bekannten Wörtern, deren zweites ein
/// Hauptwort ist (seit 1.40.3): „Sabbatschule“, „Notizzettel“,
/// „Missionsbericht“. Das Wörterbuch setzt nur Wörter mit eigenem Kennzeichen
/// zusammen, „Sabbat“ und „Notiz“ haben keins. Hauptwort heißt: groß
/// geschrieben bekannt, aber kein Zeitwort in der Grundform – so bleibt
/// „Wasserkaufen“ (fehlendes Leerzeichen) falsch. [known] prüft nur gegen das
/// deutsche Wörterbuch.
bool isGermanCompound(String word, bool Function(String word) known) {
  if (word.length < 6 || !_isUpper(word[0])) return false;
  for (var i = 3; i <= word.length - 4; i++) {
    final right = word.substring(i);
    if (!_isLower(right[0])) continue;
    if (!_isNoun(right[0].toUpperCase() + right.substring(1), known)) continue;
    final left = word.substring(0, i);
    if (known(left)) return true;
    // Fugen-s: „Missions|bericht“
    if (left.length > 3 &&
        left.endsWith('s') &&
        known(left.substring(0, left.length - 1))) {
      return true;
    }
  }
  return false;
}

bool _isUpper(String c) => c != c.toLowerCase() && c == c.toUpperCase();
bool _isLower(String c) => c != c.toUpperCase() && c == c.toLowerCase();

bool _isNoun(String word, bool Function(String word) known) {
  if (word.length < 4 || !known(word)) return false;
  final low = word.toLowerCase();
  final infinitive =
      low.endsWith('en') || low.endsWith('ln') || low.endsWith('rn');
  return !(infinitive && known(low));
}

/// Ordner mit Wörterbüchern, der erste Fund gewinnt: zuerst die im Snap,
/// dann die üblichen Orte eines normalen Linux.
List<String> hunspellDirectories([Map<String, String>? environment]) {
  final env = environment ?? Platform.environment;
  final dirs = <String>[];
  final snap = env['SNAP'];
  if (snap != null && snap.isNotEmpty) {
    dirs
      ..add('$snap/usr/share/hunspell')
      ..add('$snap/gnome-platform/usr/share/hunspell');
  }
  for (final d in (env['XDG_DATA_DIRS'] ?? '').split(':')) {
    if (d.isNotEmpty) dirs.add('$d/hunspell');
  }
  dirs.addAll(const [
    '/usr/share/hunspell',
    '/usr/share/myspell/dicts',
    '/usr/share/myspell',
  ]);
  final seen = <String>{};
  return [
    for (final d in dirs)
      if (seen.add(d)) d
  ];
}

/// Name → Pfad ohne Endung, nur wo `.aff` und `.dic` beide da sind.
Map<String, String> scanDictionaries(List<String> directories) {
  final out = <String, String>{};
  for (final dir in directories) {
    final d = Directory(dir);
    if (!d.existsSync()) continue;
    try {
      for (final e in d.listSync()) {
        final path = e.path;
        if (!path.endsWith('.aff')) continue;
        final base = path.substring(0, path.length - 4);
        final name = base.substring(base.lastIndexOf(RegExp(r'[/\\]')) + 1);
        if (out.containsKey(name)) continue;
        if (File('$base.dic').existsSync() && File(path).existsSync()) {
          out[name] = base;
        }
      }
    } on FileSystemException {
      // Ordner nicht lesbar: nächster.
    }
  }
  return out;
}

/// libhunspell öffnen oder null (nicht installiert).
DynamicLibrary? openHunspellLibrary([Map<String, String>? environment]) {
  if (Platform.isAndroid) {
    try {
      return DynamicLibrary.open('libhunspell.so');
    } on ArgumentError {
      return null;
    }
  }
  final env = environment ?? Platform.environment;
  final snap = env['SNAP'];
  for (final name in [
    'libhunspell-1.7.so.0',
    if (snap != null && snap.isNotEmpty) ...[
      '$snap/gnome-platform/usr/lib/x86_64-linux-gnu/libhunspell-1.7.so.0',
      '$snap/gnome-platform/usr/lib/aarch64-linux-gnu/libhunspell-1.7.so.0',
      '$snap/usr/lib/x86_64-linux-gnu/libhunspell-1.7.so.0',
    ],
    'libhunspell-1.6.so.0',
    'libhunspell.so',
  ]) {
    try {
      return DynamicLibrary.open(name);
    } on ArgumentError {
      // nächster Kandidat
    }
  }
  return null;
}

typedef _CreateN = Pointer<Void> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _DestroyN = Void Function(Pointer<Void>);
typedef _DestroyD = void Function(Pointer<Void>);
typedef _WordN = Int32 Function(Pointer<Void>, Pointer<Uint8>);
typedef _WordD = int Function(Pointer<Void>, Pointer<Uint8>);
typedef _EncodingN = Pointer<Uint8> Function(Pointer<Void>);
typedef _SuggestN = Int32 Function(
    Pointer<Void>, Pointer<Pointer<Pointer<Uint8>>>, Pointer<Uint8>);
typedef _SuggestD = int Function(
    Pointer<Void>, Pointer<Pointer<Pointer<Uint8>>>, Pointer<Uint8>);
typedef _FreeListN = Void Function(
    Pointer<Void>, Pointer<Pointer<Pointer<Uint8>>>, Int32);
typedef _FreeListD = void Function(
    Pointer<Void>, Pointer<Pointer<Pointer<Uint8>>>, int);

/// Zeichen für die Bytes 0xA0–0xFF der Einbyte-Zeichensätze, die die
/// mitgelieferten Wörterbücher brauchen (el: ISO8859-7, pl/sl: ISO8859-2).
/// Darunter ist Byte = Zeichen. Bis 1.40.0 rechnete glib um (`g_convert`),
/// das gibt es am Handy nicht.
const Map<String, List<int>> _singleByteTables = {
  'ISO88592': [
    0x00A0, 0x0104, 0x02D8, 0x0141, 0x00A4, 0x013D, 0x015A, 0x00A7,
    0x00A8, 0x0160, 0x015E, 0x0164, 0x0179, 0x00AD, 0x017D, 0x017B,
    0x00B0, 0x0105, 0x02DB, 0x0142, 0x00B4, 0x013E, 0x015B, 0x02C7,
    0x00B8, 0x0161, 0x015F, 0x0165, 0x017A, 0x02DD, 0x017E, 0x017C,
    0x0154, 0x00C1, 0x00C2, 0x0102, 0x00C4, 0x0139, 0x0106, 0x00C7,
    0x010C, 0x00C9, 0x0118, 0x00CB, 0x011A, 0x00CD, 0x00CE, 0x010E,
    0x0110, 0x0143, 0x0147, 0x00D3, 0x00D4, 0x0150, 0x00D6, 0x00D7,
    0x0158, 0x016E, 0x00DA, 0x0170, 0x00DC, 0x00DD, 0x0162, 0x00DF,
    0x0155, 0x00E1, 0x00E2, 0x0103, 0x00E4, 0x013A, 0x0107, 0x00E7,
    0x010D, 0x00E9, 0x0119, 0x00EB, 0x011B, 0x00ED, 0x00EE, 0x010F,
    0x0111, 0x0144, 0x0148, 0x00F3, 0x00F4, 0x0151, 0x00F6, 0x00F7,
    0x0159, 0x016F, 0x00FA, 0x0171, 0x00FC, 0x00FD, 0x0163, 0x02D9,
  ],
  'ISO88597': [
    0x00A0, 0x2018, 0x2019, 0x00A3, 0x20AC, 0x20AF, 0x00A6, 0x00A7,
    0x00A8, 0x00A9, 0x037A, 0x00AB, 0x00AC, 0x00AD, 0xFFFD, 0x2015,
    0x00B0, 0x00B1, 0x00B2, 0x00B3, 0x0384, 0x0385, 0x0386, 0x00B7,
    0x0388, 0x0389, 0x038A, 0x00BB, 0x038C, 0x00BD, 0x038E, 0x038F,
    0x0390, 0x0391, 0x0392, 0x0393, 0x0394, 0x0395, 0x0396, 0x0397,
    0x0398, 0x0399, 0x039A, 0x039B, 0x039C, 0x039D, 0x039E, 0x039F,
    0x03A0, 0x03A1, 0xFFFD, 0x03A3, 0x03A4, 0x03A5, 0x03A6, 0x03A7,
    0x03A8, 0x03A9, 0x03AA, 0x03AB, 0x03AC, 0x03AD, 0x03AE, 0x03AF,
    0x03B0, 0x03B1, 0x03B2, 0x03B3, 0x03B4, 0x03B5, 0x03B6, 0x03B7,
    0x03B8, 0x03B9, 0x03BA, 0x03BB, 0x03BC, 0x03BD, 0x03BE, 0x03BF,
    0x03C0, 0x03C1, 0x03C2, 0x03C3, 0x03C4, 0x03C5, 0x03C6, 0x03C7,
    0x03C8, 0x03C9, 0x03CA, 0x03CB, 0x03CC, 0x03CD, 0x03CE, 0xFFFD,
  ],
  'ISO885915': [
    0x00A0, 0x00A1, 0x00A2, 0x00A3, 0x20AC, 0x00A5, 0x0160, 0x00A7,
    0x0161, 0x00A9, 0x00AA, 0x00AB, 0x00AC, 0x00AD, 0x00AE, 0x00AF,
    0x00B0, 0x00B1, 0x00B2, 0x00B3, 0x017D, 0x00B5, 0x00B6, 0x00B7,
    0x017E, 0x00B9, 0x00BA, 0x00BB, 0x0152, 0x0153, 0x0178, 0x00BF,
    0x00C0, 0x00C1, 0x00C2, 0x00C3, 0x00C4, 0x00C5, 0x00C6, 0x00C7,
    0x00C8, 0x00C9, 0x00CA, 0x00CB, 0x00CC, 0x00CD, 0x00CE, 0x00CF,
    0x00D0, 0x00D1, 0x00D2, 0x00D3, 0x00D4, 0x00D5, 0x00D6, 0x00D7,
    0x00D8, 0x00D9, 0x00DA, 0x00DB, 0x00DC, 0x00DD, 0x00DE, 0x00DF,
    0x00E0, 0x00E1, 0x00E2, 0x00E3, 0x00E4, 0x00E5, 0x00E6, 0x00E7,
    0x00E8, 0x00E9, 0x00EA, 0x00EB, 0x00EC, 0x00ED, 0x00EE, 0x00EF,
    0x00F0, 0x00F1, 0x00F2, 0x00F3, 0x00F4, 0x00F5, 0x00F6, 0x00F7,
    0x00F8, 0x00F9, 0x00FA, 0x00FB, 0x00FC, 0x00FD, 0x00FE, 0x00FF,
  ],
};

/// Einbyte-Zeichensatz ↔ Text.
class SingleByteCodec {
  SingleByteCodec._(List<int> high) {
    for (var i = 0; i < 0x100; i++) {
      final c = i < 0xA0 ? i : high[i - 0xA0];
      _chars[i] = c;
      if (c != 0xFFFD) _bytes.putIfAbsent(c, () => i);
    }
  }

  final List<int> _chars = List<int>.filled(0x100, 0);
  final Map<int, int> _bytes = {};

  static final Map<String, SingleByteCodec?> _cache = {};

  /// Codec zum Namen aus der `.aff` (`ISO8859-2`, `iso-8859-7`, …) oder null.
  static SingleByteCodec? forName(String name) {
    final key = name.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    return _cache.putIfAbsent(key, () {
      if (key == 'ISO88591' || key == 'LATIN1') {
        return SingleByteCodec._(List<int>.generate(0x60, (i) => 0xA0 + i));
      }
      final table = _singleByteTables[key];
      return table == null ? null : SingleByteCodec._(table);
    });
  }

  /// null, wenn ein Zeichen fehlt (griechisches Wort, polnisches Wörterbuch).
  List<int>? encode(String text) {
    final out = <int>[];
    for (final r in text.runes) {
      final b = _bytes[r];
      if (b == null || b == 0) return null;
      out.add(b);
    }
    return out;
  }

  String decode(List<int> bytes) =>
      String.fromCharCodes([for (final b in bytes) _chars[b & 0xFF]]);
}

class _Dictionary {
  _Dictionary(this.handle, String encoding)
      : isUtf8 = _isUtf8(encoding),
        codec = _isUtf8(encoding) ? null : SingleByteCodec.forName(encoding);

  final Pointer<Void> handle;
  final bool isUtf8;

  /// null bei UTF-8 und bei unbekanntem Zeichensatz (dann gilt jedes Wort als
  /// richtig – lieber nichts unterstreichen als alles).
  final SingleByteCodec? codec;

  static bool _isUtf8(String name) {
    final n = name.trim().toUpperCase();
    return n == 'UTF-8' || n == 'UTF8';
  }
}

/// Hunspell mit allen Wörterbüchern eines Prozesses. Nicht threadsicher –
/// nur aus einem Isolate benutzen.
class HunspellChecker {
  HunspellChecker._(DynamicLibrary lib, this._dictionaries, this._wordsFile)
      : _create = lib.lookupFunction<_CreateN, _CreateN>('Hunspell_create'),
        _destroy = lib.lookupFunction<_DestroyN, _DestroyD>('Hunspell_destroy'),
        _spell = lib.lookupFunction<_WordN, _WordD>('Hunspell_spell'),
        _add = lib.lookupFunction<_WordN, _WordD>('Hunspell_add'),
        _encoding = lib.lookupFunction<_EncodingN, _EncodingN>(
            'Hunspell_get_dic_encoding'),
        _suggest = lib.lookupFunction<_SuggestN, _SuggestD>('Hunspell_suggest'),
        _freeList =
            lib.lookupFunction<_FreeListN, _FreeListD>('Hunspell_free_list');

  /// null, wenn libhunspell fehlt. [dictionaries] (Name → Pfad ohne Endung)
  /// statt einer Suche in [directories]: am Handy, wo die Dateien erst bei
  /// Bedarf entpackt werden.
  static HunspellChecker? open(
      {String? wordsFile,
      List<String>? directories,
      Map<String, String>? dictionaries}) {
    final lib = openHunspellLibrary();
    if (lib == null) return null;
    return HunspellChecker._(
        lib,
        dictionaries ?? scanDictionaries(directories ?? hunspellDirectories()),
        wordsFile);
  }

  final Map<String, String> _dictionaries;
  final String? _wordsFile;
  final _CreateN _create;
  final _DestroyD _destroy;
  final _WordD _spell;
  final _WordD _add;
  final _EncodingN _encoding;
  final _SuggestD _suggest;
  final _FreeListD _freeList;

  /// Je Sprache das geladene Wörterbuch (null = keins vorhanden).
  final Map<String, _Dictionary?> _byLanguage = {};
  final Map<String, _Dictionary> _byName = {};

  /// Eigene Wörter („Zum Wörterbuch hinzufügen“), eins je Zeile.
  final Set<String> _ownWords = {};
  String? _wordsStamp;

  Iterable<String> get dictionaryNames => _dictionaries.keys;

  _Dictionary? _dictionaryFor(String language) {
    if (_byLanguage.containsKey(language)) return _byLanguage[language];
    final name = pickDictionary(language, _dictionaries.keys);
    final dict = name == null ? null : _load(name);
    _byLanguage[language] = dict;
    return dict;
  }

  /// Wörterbücher der Zweitsprache (siehe [fallbackDictionaries]).
  final Map<String, List<_Dictionary>> _extraByLanguage = {};

  List<_Dictionary> _extrasFor(String language) =>
      _extraByLanguage[language] ??= [
        for (final n in fallbackDictionaries(language, _dictionaries.keys))
          if (_load(n) case final d?) d,
      ];

  _Dictionary? _load(String name) {
    final cached = _byName[name];
    if (cached != null) return cached;
    final base = _dictionaries[name];
    if (base == null) return null;
    final aff = '$base.aff'.toNativeUtf8();
    final dic = '$base.dic'.toNativeUtf8();
    try {
      final handle = _create(aff, dic);
      if (handle == nullptr) return null;
      final dict = _Dictionary(handle, _cString(_encoding(handle)));
      _byName[name] = dict;
      for (final w in _ownWords) {
        _withWord(dict, w, (p) => _add(dict.handle, p));
      }
      return dict;
    } finally {
      malloc
        ..free(aff)
        ..free(dic);
    }
  }

  /// Wortliste neu lesen, wenn ein anderes Fenster (Notizzettel), der
  /// Abgleich oder die Einstellungen etwas geändert haben. Neue Wörter kommen
  /// in die geladenen Wörterbücher; ist eins entfernt worden (seit 1.42.0),
  /// werden sie neu geladen – `Hunspell_remove` würde das Wort sonst ganz
  /// verbieten, auch wenn das Wörterbuch es kennt.
  void _refreshOwnWords() {
    final path = _wordsFile;
    if (path == null) return;
    final file = File(path);
    final stamp = SpellWords.stampOf(file);
    if (stamp == null || stamp == _wordsStamp) return;
    _wordsStamp = stamp;
    final Set<String> words;
    try {
      words = SpellWords.activeWords(
          SpellWords.parseLog(file.readAsStringSync()));
    } on FileSystemException {
      return; // beim nächsten Mal wieder
    }
    if (_ownWords.difference(words).isNotEmpty) {
      // Entfernt: Wörterbücher schließen, sie laden beim nächsten Prüfen neu
      // (mit den geltenden eigenen Wörtern, siehe _load).
      for (final d in _byName.values) {
        _destroy(d.handle);
      }
      _byName.clear();
      _byLanguage.clear();
      _extraByLanguage.clear();
      _ownWords
        ..clear()
        ..addAll(words);
      return;
    }
    for (final w in words) {
      if (_ownWords.add(w)) {
        for (final d in _byName.values) {
          _withWord(d, w, (p) => _add(d.handle, p));
        }
      }
    }
  }

  /// Prüft Absätze; null = kein Wörterbuch für diese Sprache.
  List<List<int>>? check(List<String> paragraphs, String language) {
    // Zuerst: kann geladene Wörterbücher schließen (Wort entfernt).
    _refreshOwnWords();
    final dict = _dictionaryFor(language);
    if (dict == null) return null;
    final extras = _extrasFor(language);
    return [
      for (final p in paragraphs)
        hunspellIssues(p, (w) => _isCorrect(dict, extras, language, w)),
    ];
  }

  bool _isCorrect(_Dictionary dict, List<_Dictionary> extras, String language,
      String word) {
    if (_ownWords.contains(word)) return true;
    // Nicht im Zeichensatz des Wörterbuchs darstellbar (griechisches Wort in
    // deutschem Text): nicht unterstreichen.
    final known = _spellIn(dict, word);
    if (known != false) return true;
    // Abkürzung ohne Punkt („bzw“, „usw“, „Sa“): das Wörterbuch kennt sie
    // nur mit Punkt (seit 1.40.3).
    if (_spellIn(dict, '$word.') == true) return true;
    // Englisch im Deutschen nur großgeschrieben (seit 1.40.5).
    if (secondLanguageApplies(word, language)) {
      for (final e in extras) {
        if (_spellIn(e, word) == true) return true;
      }
    }
    return language.toLowerCase().startsWith('de') &&
        isGermanCompound(word, (w) => _spellIn(dict, w) == true);
  }

  /// true/false, null = im Zeichensatz des Wörterbuchs nicht darstellbar.
  bool? _spellIn(_Dictionary dict, String word) =>
      _withWord(dict, word, (p) => _spell(dict.handle, p) != 0);

  List<String> suggest(String word, String language, {int max = 6}) {
    _refreshOwnWords();
    final dict = _dictionaryFor(language);
    if (dict == null) return const [];
    return _withWord(dict, _normalize(word), (p) {
          final list = malloc<Pointer<Pointer<Uint8>>>();
          try {
            final n = _suggest(dict.handle, list, p);
            final out = <String>[];
            for (var i = 0; i < n && out.length < max; i++) {
              final s = _decode(dict, list.value[i]);
              // Hunspell schlägt auch Wortteile für Zusammensetzungen vor
              // („-rechtschreibung“) – als Ersatz unbrauchbar.
              if (s == null ||
                  s.isEmpty ||
                  s.startsWith('-') ||
                  s.endsWith('-')) {
                continue;
              }
              if (!out.contains(s)) out.add(s);
            }
            if (n > 0) _freeList(dict.handle, list, n);
            return out;
          } finally {
            malloc.free(list);
          }
        }) ??
        const [];
  }

  /// Wort aufnehmen: in die Wortliste der App (bleibt über den Neustart)
  /// und in alle geladenen Wörterbücher.
  bool addWord(String word) {
    final w = word.trim();
    if (!SpellWords.isValidWord(w)) return false;
    final path = _wordsFile;
    if (path != null) {
      try {
        final file = File(path);
        file.parent.createSync(recursive: true);
        file.writeAsStringSync('${SpellWords.logLine(w, DateTime.now())}\n',
            mode: FileMode.append, flush: true);
        // _wordsStamp bleibt: die nächste Prüfung liest die Datei neu und
        // sieht so auch, was andere Fenster kurz davor geschrieben haben.
      } on FileSystemException {
        return false;
      }
    }
    if (_ownWords.add(w)) {
      for (final d in _byName.values) {
        _withWord(d, w, (p) => _add(d.handle, p));
      }
    }
    return true;
  }

  /// Wort im Zeichensatz des Wörterbuchs an [body] geben; null, wenn es dort
  /// nicht darstellbar ist.
  T? _withWord<T>(
      _Dictionary dict, String word, T Function(Pointer<Uint8>) body) {
    final List<int>? bytes;
    if (dict.isUtf8) {
      bytes = utf8.encode(word);
    } else {
      bytes = dict.codec?.encode(word);
    }
    if (bytes == null) return null;
    final native = malloc<Uint8>(bytes.length + 1);
    try {
      native.asTypedList(bytes.length).setAll(0, bytes);
      native[bytes.length] = 0;
      return body(native);
    } finally {
      malloc.free(native);
    }
  }

  String? _decode(_Dictionary dict, Pointer<Uint8> s) {
    if (s == nullptr) return null;
    final bytes = _cBytes(s);
    if (dict.isUtf8) return utf8.decode(bytes, allowMalformed: true);
    return dict.codec?.decode(bytes);
  }

  static String _cString(Pointer<Uint8> s) =>
      utf8.decode(_cBytes(s), allowMalformed: true);

  static List<int> _cBytes(Pointer<Uint8> s) {
    var len = 0;
    while (s[len] != 0) {
      len++;
    }
    return s.asTypedList(len);
  }
}
