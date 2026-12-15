import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'spell_check_linux.dart';

/// Rechtschreibprüfung (seit 1.39.0): Windows nimmt die Prüfung von Windows
/// selbst (dieselbe wie im Windows-Editor, `windows/runner/spell_check.cpp`),
/// Android die Rechtschreibprüfung des Handys (Flutter-Kanal
/// `SpellCheck.initiateSpellCheck`, meist die von Gboard), Linux seit 1.40.0
/// Hunspell mit den Wörterbüchern im Snap (`hunspell.dart`). Fehlt die
/// Prüfung, ist [SpellingService.instance] null und die Einstellung
/// ausgeblendet.
///
/// Geprüft wird absatzweise mit Zwischenspeicher: Beim Tippen wird nur der
/// geänderte Absatz neu geprüft.

/// Ein falsch geschriebenes Wort: Bereich im Text (UTF-16 wie Dart-Strings).
@immutable
class SpellIssue {
  const SpellIssue(
    this.start,
    this.end, {
    this.replacement,
    this.deleteWord = false,
    this.suggestions,
  });

  final int start;
  final int end;

  /// Windows: genau eine Ersetzung (Autokorrektur-Regel wie „teh“ → „the“).
  final String? replacement;

  /// Windows: doppeltes Wort – der Vorschlag ist Löschen.
  final bool deleteWord;

  /// Android liefert die Vorschläge gleich mit.
  final List<String>? suggestions;

  SpellIssue shifted(int delta) => delta == 0
      ? this
      : SpellIssue(start + delta, end + delta,
          replacement: replacement,
          deleteWord: deleteWord,
          suggestions: suggestions);

  bool contains(int offset) => start <= offset && offset <= end;

  @override
  bool operator ==(Object other) =>
      other is SpellIssue &&
      other.start == start &&
      other.end == end &&
      other.replacement == replacement &&
      other.deleteWord == deleteWord;

  @override
  int get hashCode => Object.hash(start, end, replacement, deleteWord);

  @override
  String toString() => 'SpellIssue($start, $end)';
}

/// Plattformteil der Prüfung (austauschbar für Tests).
abstract class SpellBackend {
  /// Prüft jeden Absatz einzeln; Positionen je Absatz. null = für diese
  /// Sprache gibt es keine Prüfung.
  Future<List<List<SpellIssue>>?> check(
      List<String> paragraphs, String language);

  /// Vorschläge für ein Wort (höchstens ein paar).
  Future<List<String>> suggest(String word, String language);

  /// Kann Wörter ins Wörterbuch aufnehmen (Windows: Benutzerwörterbuch von
  /// Windows, dasselbe wie im Windows-Editor).
  bool get canAddWords;

  Future<bool> addWord(String word, String language);
}

class SpellingService extends ChangeNotifier {
  SpellingService(this._backend);

  static SpellingService? _instance;
  static bool _created = false;

  /// Prüfung dieser Plattform oder null (Tests, Linux ohne libhunspell).
  static SpellingService? get instance {
    if (!_created) {
      _created = true;
      _instance = _createForPlatform();
    }
    return _instance;
  }

  /// Für Tests: eigene Prüfung einsetzen (null = keine).
  @visibleForTesting
  static set debugInstance(SpellingService? service) {
    _created = true;
    _instance = service;
  }

  static SpellingService? _createForPlatform() {
    if (kIsWeb) return null;
    // In `flutter test` gibt es weder den Windows- noch den Android-Kanal;
    // ohne diese Ausnahme hingen in jedem Widget-Test Timer der Prüfung.
    if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
    if (Platform.isWindows) return SpellingService(WindowsSpellBackend());
    if (Platform.isAndroid &&
        ui.PlatformDispatcher.instance.nativeSpellCheckServiceDefined) {
      return SpellingService(AndroidSpellBackend());
    }
    if (Platform.isLinux && LinuxSpellBackend.libraryAvailable) {
      return SpellingService(LinuxSpellBackend());
    }
    return null;
  }

  final SpellBackend _backend;

  /// Ergebnisse je Absatz (Schlüssel: Sprache + Absatz).
  final Map<String, List<SpellIssue>> _cache = {};
  final Map<String, List<String>> _suggestions = {};

  /// „Ignorieren“: gilt bis zum Beenden der App (wie im Windows-Editor).
  final Set<String> _ignored = {};
  final Set<String> _unsupported = {};
  bool _broken = false;

  /// Prüfungen nacheinander: Android bricht eine zweite gleichzeitige Anfrage
  /// ab („canceled due to pending request“).
  Future<void> _queue = Future<void>.value();

  /// Größe eines Aufrufs: lange Notizen in Häppchen, damit das Fenster
  /// zwischendurch reagiert (Windows prüft im Plattform-Thread, ~8 ms je
  /// 1000 Zeichen gemessen).
  static const int _batchChars = 3000;
  static const int _maxCache = 4000;

  bool get canAddWords => _backend.canAddWords;

  static String _key(String language, String paragraph) =>
      '$language\u0000$paragraph';

  /// Prüft den ganzen Text; Positionen im Text, sortiert. null = keine
  /// Prüfung möglich (Sprache fehlt, Kanal fehlt).
  Future<List<SpellIssue>?> checkText(String text, String language) async {
    if (_broken || _unsupported.contains(language)) return null;
    final paragraphs = text.split('\n');
    final local = <String, List<SpellIssue>>{};
    final missing = <String>[];
    final seen = <String>{};
    for (final p in paragraphs) {
      if (p.trim().isEmpty || !seen.add(p)) continue;
      final cached = _cache[_key(language, p)];
      if (cached != null) {
        local[p] = cached;
      } else {
        missing.add(p);
      }
    }
    var i = 0;
    while (i < missing.length) {
      final batch = <String>[];
      var chars = 0;
      while (i < missing.length &&
          (batch.isEmpty || chars + missing[i].length <= _batchChars)) {
        batch.add(missing[i]);
        chars += missing[i].length;
        i++;
      }
      final results = await _run(batch, language);
      if (results == null) return null;
      if (_cache.length + batch.length > _maxCache) _cache.clear();
      for (var k = 0; k < batch.length; k++) {
        final issues = k < results.length ? results[k] : const <SpellIssue>[];
        local[batch[k]] = issues;
        _cache[_key(language, batch[k])] = issues;
      }
    }
    final out = <SpellIssue>[];
    var offset = 0;
    for (final p in paragraphs) {
      for (final issue in local[p] ?? const <SpellIssue>[]) {
        if (issue.end > p.length || issue.start >= issue.end) continue;
        if (_skip(p, issue)) continue;
        out.add(issue.shifted(offset));
      }
      offset += p.length + 1;
    }
    return out;
  }

  Future<List<List<SpellIssue>>?> _run(
      List<String> batch, String language) {
    final completer = Completer<List<List<SpellIssue>>?>();
    _queue = _queue.then((_) async {
      try {
        final r = await _backend.check(batch, language);
        if (r == null) _unsupported.add(language);
        completer.complete(r);
      } on MissingPluginException {
        _broken = true;
        completer.complete(null);
      } catch (e) {
        debugPrint('Rechtschreibprüfung: $e');
        completer.complete(null);
      }
    });
    return completer.future;
  }

  static final RegExp _space = RegExp(r'\s');

  /// Ignorierte Wörter und alles, was nach Adresse aussieht (Web, E-Mail),
  /// nicht unterstreichen.
  bool _skip(String paragraph, SpellIssue issue) {
    final word = paragraph.substring(issue.start, issue.end);
    if (_ignored.contains(word)) return true;
    var s = issue.start, e = issue.end;
    while (s > 0 && !_space.hasMatch(paragraph[s - 1])) {
      s--;
    }
    while (e < paragraph.length && !_space.hasMatch(paragraph[e])) {
      e++;
    }
    final token = paragraph.substring(s, e);
    return token.contains('@') ||
        token.contains('://') ||
        token.toLowerCase().contains('www.');
  }

  /// Schon bekannte Vorschläge (ohne Warten) oder null.
  List<String>? cachedSuggestions(
      SpellIssue issue, String word, String language) {
    if (issue.deleteWord) return const [];
    if (issue.replacement != null && issue.replacement!.isNotEmpty) {
      return [issue.replacement!];
    }
    if (issue.suggestions != null) return issue.suggestions;
    return _suggestions[_key(language, word)];
  }

  Future<List<String>> suggestionsFor(
      SpellIssue issue, String word, String language) async {
    final known = cachedSuggestions(issue, word, language);
    if (known != null) return known;
    try {
      final list = await _backend.suggest(word, language);
      _suggestions[_key(language, word)] = list;
      return list;
    } catch (e) {
      debugPrint('Rechtschreibprüfung (Vorschläge): $e');
      return const [];
    }
  }

  /// Wort ins Wörterbuch aufnehmen; danach prüfen alle Felder neu.
  Future<void> addWord(String word, String language) async {
    var ok = false;
    try {
      ok = await _backend.addWord(word, language);
    } catch (e) {
      debugPrint('Rechtschreibprüfung (Wörterbuch): $e');
    }
    // Klappt das Aufnehmen nicht, wenigstens bis zum Beenden ignorieren.
    if (!ok) _ignored.add(word);
    _cache.clear();
    notifyListeners();
  }

  /// Wort bis zum Beenden der App nicht mehr unterstreichen.
  void ignoreWord(String word) {
    _ignored.add(word);
    notifyListeners();
  }
}

/// Sprache der Prüfung: die App-Sprache; passt die Gerätesprache dazu, mit
/// deren Land (de-AT statt nur de).
String spellLanguageFor(ui.Locale appLocale) {
  final device = ui.PlatformDispatcher.instance.locale;
  final country = device.countryCode;
  if (device.languageCode == appLocale.languageCode &&
      appLocale.countryCode == null &&
      appLocale.scriptCode == null &&
      country != null &&
      country.isNotEmpty) {
    return '${device.languageCode}-$country';
  }
  return appLocale.toLanguageTag();
}

/// Windows: Rechtschreibprüfung von Windows über den Kanal im Runner.
class WindowsSpellBackend implements SpellBackend {
  static const MethodChannel _channel =
      MethodChannel('at.aw.notizblock/spellcheck');

  // CORRECTIVE_ACTION aus spellcheck.h
  static const int _actionSuggest = 1;
  static const int _actionReplace = 2;
  static const int _actionDelete = 3;

  @override
  bool get canAddWords => true;

  @override
  Future<List<List<SpellIssue>>?> check(
      List<String> paragraphs, String language) async {
    final reply = await _channel.invokeMapMethod<String, Object?>('check', {
      'language': language,
      'texts': paragraphs,
    });
    if (reply == null || reply['language'] == null) return null;
    final results = (reply['results'] as List?) ?? const [];
    return [
      for (final r in results) _decode((r as List?) ?? const []),
    ];
  }

  static List<SpellIssue> _decode(List flat) {
    final out = <SpellIssue>[];
    for (var i = 0; i + 3 < flat.length; i += 4) {
      final start = flat[i] as int;
      final length = flat[i + 1] as int;
      final action = flat[i + 2] as int;
      final replacement = flat[i + 3] as String? ?? '';
      if (length <= 0) continue;
      if (action != _actionSuggest &&
          action != _actionReplace &&
          action != _actionDelete) {
        continue;
      }
      out.add(SpellIssue(
        start,
        start + length,
        replacement: action == _actionReplace && replacement.isNotEmpty
            ? replacement
            : null,
        deleteWord: action == _actionDelete,
      ));
    }
    return out;
  }

  @override
  Future<List<String>> suggest(String word, String language) async {
    final list = await _channel.invokeListMethod<String>('suggest', {
      'language': language,
      'word': word,
    });
    return list ?? const [];
  }

  @override
  Future<bool> addWord(String word, String language) async {
    final ok = await _channel.invokeMethod<bool>('add', {
      'language': language,
      'word': word,
    });
    return ok ?? false;
  }
}

/// Android: Rechtschreibprüfung des Handys (Einstellungen → Sprache →
/// Rechtschreibprüfung, meist Gboard). Wörter aufnehmen kann eine App dort
/// nicht – Gboard lernt sie beim Tippen.
class AndroidSpellBackend implements SpellBackend {
  @override
  bool get canAddWords => false;

  static ui.Locale _locale(String tag) {
    final parts = tag.split('-');
    if (parts.length >= 3) {
      return ui.Locale.fromSubtags(
          languageCode: parts[0], scriptCode: parts[1], countryCode: parts[2]);
    }
    if (parts.length == 2) {
      return parts[1].length == 4
          ? ui.Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1])
          : ui.Locale(parts[0], parts[1]);
    }
    return ui.Locale(tag);
  }

  @override
  Future<List<List<SpellIssue>>?> check(
      List<String> paragraphs, String language) async {
    final joined = paragraphs.join('\n');
    // Je Aufruf ein eigener Dienst: der von Flutter mischt sonst Ergebnisse
    // früherer Texte hinein.
    final spans = await DefaultSpellCheckService()
        .fetchSpellCheckSuggestions(_locale(language), joined);
    if (spans == null) throw StateError('Prüfung abgebrochen');
    final starts = <int>[];
    var offset = 0;
    for (final p in paragraphs) {
      starts.add(offset);
      offset += p.length + 1;
    }
    final out = [for (final _ in paragraphs) <SpellIssue>[]];
    for (final span in spans) {
      final s = span.range.start, e = span.range.end;
      if (s < 0 || e <= s || e > joined.length) continue;
      // Absatz finden, in dem das Wort liegt.
      var k = starts.length - 1;
      while (k > 0 && starts[k] > s) {
        k--;
      }
      final local = s - starts[k];
      final localEnd = e - starts[k];
      if (localEnd > paragraphs[k].length) continue;
      out[k].add(SpellIssue(local, localEnd,
          suggestions: List.unmodifiable(span.suggestions.take(6))));
    }
    return out;
  }

  @override
  Future<List<String>> suggest(String word, String language) async {
    final spans = await DefaultSpellCheckService()
        .fetchSpellCheckSuggestions(_locale(language), word);
    if (spans == null || spans.isEmpty) return const [];
    return spans.first.suggestions.take(6).toList();
  }

  @override
  Future<bool> addWord(String word, String language) async => false;
}
