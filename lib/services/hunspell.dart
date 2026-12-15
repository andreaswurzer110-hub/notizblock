import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Rechtschreibprüfung unter Linux (seit 1.40.0): Hunspell, dieselbe Prüfung
/// wie in LibreOffice, Firefox und GNOME. Die Bibliothek bringt die
/// GNOME-Laufzeit des Snaps mit (`gnome-42-2204`), die Wörterbücher liegen im
/// Snap unter `$SNAP/usr/share/hunspell` (Teil `woerterbuecher` in
/// `snap/snapcraft.yaml`). Ein Snap darf die Wörterbücher des Systems nicht
/// lesen (dafür bräuchte es eine Store-Freigabe).
///
/// Bewusst ohne Flutter: läuft im eigenen Isolate (`spell_check_linux.dart`),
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
typedef _ConvertN = Pointer<Uint8> Function(Pointer<Uint8>, IntPtr,
    Pointer<Utf8>, Pointer<Utf8>, Pointer<Void>, Pointer<Void>, Pointer<Void>);
typedef _ConvertD = Pointer<Uint8> Function(Pointer<Uint8>, int, Pointer<Utf8>,
    Pointer<Utf8>, Pointer<Void>, Pointer<Void>, Pointer<Void>);
typedef _FreeN = Void Function(Pointer<Void>);
typedef _FreeD = void Function(Pointer<Void>);

class _Dictionary {
  _Dictionary(this.handle, String encoding)
      : encoding = _codeset(encoding),
        isUtf8 = _codeset(encoding) == 'UTF-8';

  final Pointer<Void> handle;
  final String encoding;
  final bool isUtf8;

  /// Hunspell meldet manche Zeichensätze anders, als iconv sie kennt.
  static String _codeset(String name) {
    final n = name.trim().toUpperCase();
    if (n == 'UTF-8' || n == 'UTF8') return 'UTF-8';
    if (n.startsWith('MICROSOFT-CP')) return 'CP${n.substring(12)}';
    return n;
  }
}

/// Hunspell mit allen Wörterbüchern eines Prozesses. Nicht threadsicher –
/// nur aus einem Isolate benutzen.
class HunspellChecker {
  HunspellChecker._(DynamicLibrary lib, this._dictionaries, this._wordsFile)
      : _create = lib.lookupFunction<_CreateN, _CreateN>('Hunspell_create'),
        _spell = lib.lookupFunction<_WordN, _WordD>('Hunspell_spell'),
        _add = lib.lookupFunction<_WordN, _WordD>('Hunspell_add'),
        _encoding = lib.lookupFunction<_EncodingN, _EncodingN>(
            'Hunspell_get_dic_encoding'),
        _suggest = lib.lookupFunction<_SuggestN, _SuggestD>('Hunspell_suggest'),
        _freeList =
            lib.lookupFunction<_FreeListN, _FreeListD>('Hunspell_free_list');

  /// null, wenn libhunspell fehlt.
  static HunspellChecker? open({String? wordsFile, List<String>? directories}) {
    final lib = openHunspellLibrary();
    if (lib == null) return null;
    return HunspellChecker._(
        lib, scanDictionaries(directories ?? hunspellDirectories()), wordsFile);
  }

  final Map<String, String> _dictionaries;
  final String? _wordsFile;
  final _CreateN _create;
  final _WordD _spell;
  final _WordD _add;
  final _EncodingN _encoding;
  final _SuggestD _suggest;
  final _FreeListD _freeList;
  _ConvertD? _convert;
  _FreeD? _gFree;

  /// Je Sprache das geladene Wörterbuch (null = keins vorhanden).
  final Map<String, _Dictionary?> _byLanguage = {};
  final Map<String, _Dictionary> _byName = {};

  /// Eigene Wörter („Zum Wörterbuch hinzufügen“), eins je Zeile.
  final Set<String> _ownWords = {};
  DateTime? _wordsStamp;

  Iterable<String> get dictionaryNames => _dictionaries.keys;

  _Dictionary? _dictionaryFor(String language) {
    if (_byLanguage.containsKey(language)) return _byLanguage[language];
    final name = pickDictionary(language, _dictionaries.keys);
    _Dictionary? dict;
    if (name != null) {
      dict = _byName[name];
      if (dict == null) {
        final base = _dictionaries[name]!;
        final aff = '$base.aff'.toNativeUtf8();
        final dic = '$base.dic'.toNativeUtf8();
        try {
          final handle = _create(aff, dic);
          if (handle != nullptr) {
            dict = _Dictionary(handle, _cString(_encoding(handle)));
            _byName[name] = dict;
            for (final w in _ownWords) {
              _withWord(dict, w, (p) => _add(dict!.handle, p));
            }
          }
        } finally {
          malloc
            ..free(aff)
            ..free(dic);
        }
      }
    }
    _byLanguage[language] = dict;
    return dict;
  }

  /// Wortliste neu lesen, wenn ein anderes Fenster (Notizzettel) etwas
  /// aufgenommen hat.
  void _refreshOwnWords() {
    final path = _wordsFile;
    if (path == null) return;
    final file = File(path);
    DateTime? stamp;
    try {
      stamp = file.existsSync() ? file.lastModifiedSync() : null;
    } on FileSystemException {
      return;
    }
    if (stamp == null || stamp == _wordsStamp) return;
    _wordsStamp = stamp;
    try {
      for (final line in file.readAsLinesSync()) {
        final w = line.trim();
        if (w.isNotEmpty && _ownWords.add(w)) {
          for (final d in _byName.values) {
            _withWord(d, w, (p) => _add(d.handle, p));
          }
        }
      }
    } on FileSystemException {
      // beim nächsten Mal wieder
    }
  }

  /// Prüft Absätze; null = kein Wörterbuch für diese Sprache.
  List<List<int>>? check(List<String> paragraphs, String language) {
    final dict = _dictionaryFor(language);
    if (dict == null) return null;
    _refreshOwnWords();
    return [
      for (final p in paragraphs) hunspellIssues(p, (w) => _isCorrect(dict, w)),
    ];
  }

  bool _isCorrect(_Dictionary dict, String word) {
    if (_ownWords.contains(word)) return true;
    // Nicht im Zeichensatz des Wörterbuchs darstellbar (griechisches Wort in
    // deutschem Text): nicht unterstreichen.
    return _withWord(dict, word, (p) => _spell(dict.handle, p) != 0) ?? true;
  }

  List<String> suggest(String word, String language, {int max = 6}) {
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
    if (w.isEmpty) return false;
    final path = _wordsFile;
    if (path != null) {
      try {
        final file = File(path);
        file.parent.createSync(recursive: true);
        file.writeAsStringSync('$w\n', mode: FileMode.append, flush: true);
        _wordsStamp = file.lastModifiedSync();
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
    final utf8Word = word.toNativeUtf8();
    try {
      if (dict.isUtf8) return body(utf8Word.cast<Uint8>());
      final converted =
          _gConvert(utf8Word.cast<Uint8>(), dict.encoding, 'UTF-8');
      if (converted == nullptr) return null;
      try {
        return body(converted);
      } finally {
        _gFree!(converted.cast<Void>());
      }
    } finally {
      malloc.free(utf8Word);
    }
  }

  String? _decode(_Dictionary dict, Pointer<Uint8> s) {
    if (s == nullptr) return null;
    if (dict.isUtf8) return _cString(s);
    final converted = _gConvert(s, 'UTF-8', dict.encoding);
    if (converted == nullptr) return null;
    try {
      return _cString(converted);
    } finally {
      _gFree!(converted.cast<Void>());
    }
  }

  Pointer<Uint8> _gConvert(Pointer<Uint8> text, String to, String from) {
    if (_convert == null) {
      final glib = DynamicLibrary.open('libglib-2.0.so.0');
      _convert = glib.lookupFunction<_ConvertN, _ConvertD>('g_convert');
      _gFree = glib.lookupFunction<_FreeN, _FreeD>('g_free');
    }
    final toPtr = to.toNativeUtf8();
    final fromPtr = from.toNativeUtf8();
    try {
      return _convert!(text, -1, toPtr, fromPtr, nullptr, nullptr, nullptr);
    } finally {
      malloc
        ..free(toPtr)
        ..free(fromPtr);
    }
  }

  static String _cString(Pointer<Uint8> s) {
    var len = 0;
    while (s[len] != 0) {
      len++;
    }
    return utf8.decode(s.asTypedList(len), allowMalformed: true);
  }
}
