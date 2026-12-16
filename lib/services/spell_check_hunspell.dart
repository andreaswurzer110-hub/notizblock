import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'hunspell.dart';
import 'spell_check_service.dart';

/// Wörterbücher, die erst bei Bedarf als Datei bereitgestellt werden
/// (Android: im APK, siehe `SpellDictionaries.kt`).
abstract class DictionaryAssets {
  /// Ordner, in den entpackt wird, und alle vorhandenen Namen (`de_AT`, …).
  Future<({String dir, List<String> names})> list();

  /// Sorgt dafür, dass `<dir>/<name>.aff` und `.dic` da sind.
  Future<bool> extract(String name);
}

/// Android: Kanal `at.aw.notizblock/hunspell` (`SpellDictionaries.kt`).
class AndroidDictionaryAssets implements DictionaryAssets {
  const AndroidDictionaryAssets();

  static const _channel = MethodChannel('at.aw.notizblock/hunspell');

  @override
  Future<({String dir, List<String> names})> list() async {
    final r = await _channel.invokeMapMethod<String, Object?>('list');
    return (
      dir: r?['dir'] as String? ?? '',
      names: [for (final n in (r?['names'] as List?) ?? const []) n as String],
    );
  }

  @override
  Future<bool> extract(String name) async =>
      await _channel.invokeMethod<bool>('extract', name) ?? false;
}

/// Hunspell (siehe `hunspell.dart`) in einem eigenen Isolate, damit Laden und
/// Vorschläge das Tippen nicht aufhalten. Linux (seit 1.40.0): Wörterbücher
/// im Snap. Android (seit 1.40.1): Wörterbücher im APK über [DictionaryAssets],
/// entpackt wird nur das gerade gebrauchte.
///
/// Jeder Prozess (Hauptfenster, jeder Notizzettel) hat seinen eigenen; die
/// Wortliste „Zum Wörterbuch hinzufügen“ teilen sie sich über
/// `spell_words.txt` im App-Ordner.
class HunspellSpellBackend implements SpellBackend {
  /// [wordsFile]: eigene Wortliste; ohne Angabe `spell_words.txt` im
  /// App-Ordner (Tests geben eine eigene an). [directories]: wo Wörterbücher
  /// liegen (Linux). [assets]: Wörterbücher, die erst entpackt werden.
  HunspellSpellBackend(
      {String? wordsFile, List<String>? directories, DictionaryAssets? assets})
      : _wordsFile = wordsFile,
        _directories = directories,
        _assets = assets;

  /// Gibt es libhunspell? Sonst bleibt die Einstellung ausgeblendet.
  static bool get libraryAvailable => openHunspellLibrary() != null;

  final String? _wordsFile;
  final List<String>? _directories;
  final DictionaryAssets? _assets;
  Future<SendPort>? _worker;
  final Map<int, Completer<Object?>> _pending = {};
  int _nextId = 0;

  /// Nur mit [_assets]: alle Namen und die schon bereitgestellten Sprachen.
  List<String> _assetNames = const [];
  final Map<String, Future<void>> _prepared = {};

  @override
  bool get canAddWords => true;

  Future<SendPort> _start() async {
    var words = _wordsFile;
    if (words == null) {
      try {
        words = p.join(
            (await getApplicationSupportDirectory()).path, 'spell_words.txt');
      } catch (e) {
        debugPrint('Rechtschreibprüfung: kein App-Ordner ($e)');
      }
    }
    Map<String, String>? dictionaries;
    final assets = _assets;
    if (assets != null) {
      final found = await assets.list();
      _assetNames = found.names;
      dictionaries = {
        for (final n in found.names) n: p.join(found.dir, n),
      };
    }
    final replies = ReceivePort();
    final ready = Completer<SendPort>();
    replies.listen((msg) {
      if (msg is SendPort) {
        ready.complete(msg);
        return;
      }
      final m = msg as List;
      final c = _pending.remove(m[0] as int);
      if (c == null) return;
      if (m[1] == true) {
        c.complete(m[2]);
      } else {
        c.completeError(StateError('${m[2]}'));
      }
    });
    await Isolate.spawn(
      _workerMain,
      [replies.sendPort, words, _directories, dictionaries],
      debugName: 'Rechtschreibprüfung',
    );
    return ready.future;
  }

  /// Wörterbuch der Sprache entpacken, bevor der Arbeiter es lädt. Dieselbe
  /// Wahl wie im Arbeiter (`pickDictionary` über dieselben Namen).
  Future<void> _prepare(String language) {
    final assets = _assets;
    if (assets == null) return Future<void>.value();
    return _prepared[language] ??= () async {
      final name = pickDictionary(language, _assetNames);
      if (name != null && !await assets.extract(name)) {
        throw StateError('Wörterbuch $name nicht entpackt');
      }
      // Zweitsprache Englisch (seit 1.40.3) – nur ein Zusatz: klappt das
      // Entpacken nicht, prüft die App ohne sie.
      for (final extra in fallbackDictionaries(language, _assetNames)) {
        await assets.extract(extra);
      }
    }()
        .catchError((Object e) {
      // Beim nächsten Mal neu versuchen.
      _prepared.remove(language);
      throw e;
    });
  }

  Future<Object?> _call(String op, String language, Object payload) async {
    final port = await (_worker ??= _start());
    if (op != 'add') await _prepare(language);
    final id = _nextId++;
    final c = Completer<Object?>();
    _pending[id] = c;
    port.send([id, op, language, payload]);
    return c.future;
  }

  @override
  Future<List<List<SpellIssue>>?> check(
      List<String> paragraphs, String language) async {
    final r = await _call('check', language, paragraphs);
    if (r == null) return null;
    return [
      for (final flat in r as List)
        [
          for (var i = 0; i + 1 < (flat as List).length; i += 2)
            SpellIssue(flat[i] as int, flat[i + 1] as int),
        ],
    ];
  }

  @override
  Future<List<String>> suggest(String word, String language) async {
    final r = await _call('suggest', language, word);
    return [for (final s in (r as List?) ?? const []) s as String];
  }

  @override
  Future<bool> addWord(String word, String language) async =>
      (await _call('add', language, word)) == true;

  /// Nichts zu tun: der Worker liest die Wortliste vor jeder Prüfung neu.
  @override
  Future<void> forgetWords(List<String> words, String language) async {}
}

/// Läuft im eigenen Isolate: hält Hunspell und beantwortet Anfragen der Reihe
/// nach (Hunspell ist nicht threadsicher).
void _workerMain(List<Object?> args) {
  final reply = args[0] as SendPort;
  final wordsFile = args[1] as String?;
  final directories = (args[2] as List?)?.cast<String>();
  final dictionaries = (args[3] as Map?)?.cast<String, String>();
  final port = ReceivePort();
  reply.send(port.sendPort);
  HunspellChecker? checker;
  var opened = false;
  port.listen((msg) {
    final m = msg as List;
    final id = m[0] as int;
    try {
      if (!opened) {
        opened = true;
        checker = HunspellChecker.open(
            wordsFile: wordsFile,
            directories: directories,
            dictionaries: dictionaries);
      }
      final h = checker;
      final op = m[1] as String;
      final language = m[2] as String;
      Object? result;
      if (h == null) {
        result = op == 'suggest' ? const <String>[] : null;
      } else if (op == 'check') {
        result = h.check((m[3] as List).cast<String>(), language);
      } else if (op == 'suggest') {
        result = h.suggest(m[3] as String, language);
      } else if (op == 'add') {
        result = h.addWord(m[3] as String);
      }
      reply.send([id, true, result]);
    } catch (e) {
      reply.send([id, false, '$e']);
    }
  });
}
