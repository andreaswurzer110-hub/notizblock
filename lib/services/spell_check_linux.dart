import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'hunspell.dart';
import 'spell_check_service.dart';

/// Linux: Hunspell (siehe `hunspell.dart`) in einem eigenen Isolate, damit
/// Laden und Vorschläge das Tippen nicht aufhalten. Jeder Prozess (Hauptfenster,
/// jeder Notizzettel) hat seinen eigenen; die Wortliste „Zum Wörterbuch
/// hinzufügen“ teilen sie sich über `spell_words.txt` im App-Ordner.
class LinuxSpellBackend implements SpellBackend {
  /// [wordsFile]: eigene Wortliste; ohne Angabe `spell_words.txt` im
  /// App-Ordner (Tests geben eine eigene an).
  LinuxSpellBackend({String? wordsFile, List<String>? directories})
      : _wordsFile = wordsFile,
        _directories = directories;

  /// Gibt es libhunspell? Sonst bleibt die Einstellung ausgeblendet.
  static bool get libraryAvailable => openHunspellLibrary() != null;

  final String? _wordsFile;
  final List<String>? _directories;
  Future<SendPort>? _worker;
  final Map<int, Completer<Object?>> _pending = {};
  int _nextId = 0;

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
      [replies.sendPort, words, _directories],
      debugName: 'Rechtschreibprüfung',
    );
    return ready.future;
  }

  Future<Object?> _call(String op, String language, Object payload) async {
    final port = await (_worker ??= _start());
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
}

/// Läuft im eigenen Isolate: hält Hunspell und beantwortet Anfragen der Reihe
/// nach (Hunspell ist nicht threadsicher).
void _workerMain(List<Object?> args) {
  final reply = args[0] as SendPort;
  final wordsFile = args[1] as String?;
  final directories = (args[2] as List?)?.cast<String>();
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
            wordsFile: wordsFile, directories: directories);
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
