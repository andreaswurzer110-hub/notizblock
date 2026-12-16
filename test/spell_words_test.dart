import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/services/spell_check_service.dart';
import 'package:notizblock/services/spell_words.dart';

/// Eigenes Wörterbuch über Google Drive (seit 1.41.0): Andi will ein Wort
/// nur einmal aufnehmen müssen, egal auf welchem Gerät.

/// Meldet jedes Wort aus [wrong] als Fehler – auch eigene Wörter, wie die
/// Prüfung von Windows bei Wörtern, die ein anderes Gerät aufgenommen hat.
class _WindowsLikeBackend implements SpellBackend {
  static const wrong = {'Notitzblock', 'Ypsertal', 'Dubaro', 'andi', 'Andi'};

  @override
  bool get canAddWords => true;

  @override
  Future<List<List<SpellIssue>>?> check(
          List<String> paragraphs, String language) async =>
      [
        for (final p in paragraphs)
          [
            for (final m in RegExp(r'\p{L}+', unicode: true).allMatches(p))
              if (wrong.contains(m[0])) SpellIssue(m.start, m.end),
          ],
      ];

  @override
  Future<List<String>> suggest(String word, String language) async => const [];

  @override
  Future<bool> addWord(String word, String language) async =>
      SpellWords.append([word]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('nb_spell_words_');
    SpellWords.debugDirectory = dir.path;
    SpellWords.debugResetSync();
  });

  tearDown(() {
    SpellWords.debugDirectory = null;
    SpellingService.debugInstance = null;
    dir.deleteSync(recursive: true);
  });

  File wordsFile() => File('${dir.path}/${SpellWords.fileName}');

  group('Abgleich planen (Vereinigung)', () {
    test('noch keine Datei auf Drive: alle eigenen Wörter hochladen', () {
      final plan = planSpellWordsSync({'Ypsertal', 'Dubaro'}, null);
      expect(plan.toLocal, isEmpty);
      expect(plan.upload, {'Ypsertal', 'Dubaro'});
    });

    test('nichts eigenes und keine Datei: nichts tun', () {
      final plan = planSpellWordsSync({}, null);
      expect(plan.toLocal, isEmpty);
      expect(plan.upload, isNull);
    });

    test('Wörter anderer Geräte kommen dazu, Drive bleibt, wenn es alles hat',
        () {
      final plan = planSpellWordsSync({'Dubaro'}, {'Dubaro', 'Ypsertal'});
      expect(plan.toLocal, {'Ypsertal'});
      expect(plan.upload, isNull);
    });

    test('beide Seiten haben eigene Wörter: beide bekommen alle', () {
      final plan = planSpellWordsSync({'Dubaro', 'ACP'}, {'Ypsertal'});
      expect(plan.toLocal, {'Ypsertal'});
      expect(plan.upload, {'Dubaro', 'ACP', 'Ypsertal'});
    });
  });

  group('Drive-Datei', () {
    test('hin und zurück, sortiert, ohne Doppelte', () {
      final json = SpellWords.encodeRemote(['Ypsertal', 'Dubaro', 'Dubaro']);
      expect(json, '{"words":["Dubaro","Ypsertal"]}');
      expect(SpellWords.decodeRemote(json), {'Dubaro', 'Ypsertal'});
    });

    test('unlesbar = null, Unsinn in der Liste fällt weg', () {
      expect(SpellWords.decodeRemote('kaputt'), isNull);
      expect(SpellWords.decodeRemote('{"words": 3}'), isNull);
      expect(SpellWords.decodeRemote('{"words": ["a", 3, "", "b\\nc", " d "]}'),
          {'a', 'd'});
    });
  });

  group('Wortliste im App-Ordner', () {
    test('anhängen und lesen, Leerzeilen und Doppelte stören nicht', () async {
      expect(await SpellWords.read(), isEmpty);
      expect(await SpellWords.append(['Dubaro']), isTrue);
      wordsFile().writeAsStringSync('\n  \nYpsertal\n', mode: FileMode.append);
      expect(await SpellWords.append(['ACP', 'Dubaro', ' ', 'a\nb']), isTrue);
      expect(await SpellWords.read(), {'Dubaro', 'Ypsertal', 'ACP'});
    });
  });

  group('Abgleich zwischen zwei Geräten über eine Drive-Datei', () {
    String? drive; // Inhalt von spell_words.json, null = gibt es nicht
    var downloadFails = false;
    late Directory pc, handy;

    setUp(() {
      drive = null;
      downloadFails = false;
      pc = Directory('${dir.path}/pc')..createSync();
      handy = Directory('${dir.path}/handy')..createSync();
    });

    // Jedes Gerät ist ein eigener Prozess: Merker des Abstands zurücksetzen.
    Future<int> syncOn(Directory device) async {
      SpellWords.debugDirectory = device.path;
      SpellWords.debugResetSync();
      var changed = 0;
      await SpellWords.sync(
        fetchRemote: () async => (
          exists: drive != null,
          content: downloadFails ? null : drive,
        ),
        upload: (content) async => drive = content,
        onLocalChanged: () => changed++,
      );
      return changed;
    }

    Future<Set<String>> wordsOn(Directory device) {
      SpellWords.debugDirectory = device.path;
      return SpellWords.read();
    }

    Future<void> addOn(Directory device, String word) async {
      SpellWords.debugDirectory = device.path;
      await SpellWords.append([word]);
    }

    test('einmal am PC aufnehmen, das Handy bekommt es und umgekehrt',
        () async {
      await addOn(pc, 'Dubaro');
      expect(await syncOn(pc), 0);
      expect(SpellWords.decodeRemote(drive!), {'Dubaro'});

      expect(await syncOn(handy), 1);
      expect(await wordsOn(handy), {'Dubaro'});

      await addOn(handy, 'Ypsertal');
      await syncOn(handy);
      expect(await syncOn(pc), 1);
      expect(await wordsOn(pc), {'Dubaro', 'Ypsertal'});

      // Nichts mehr zu tun: kein Upload, nichts Neues.
      final before = drive;
      expect(await syncOn(pc), 0);
      expect(await syncOn(handy), 0);
      expect(drive, same(before));
    });

    test('Download gescheitert: nichts überschreiben', () async {
      drive = SpellWords.encodeRemote(['Ypsertal']);
      await addOn(pc, 'Dubaro');
      downloadFails = true;
      expect(await syncOn(pc), 0);
      expect(SpellWords.decodeRemote(drive!), {'Ypsertal'});
      expect(await wordsOn(pc), {'Dubaro'});
    });
  });

  group('Abgleich nicht bei jedem 15-s-Abgleich der Notizen', () {
    test('sofort bei neuem eigenem Wort, sonst höchstens alle 5 Minuten',
        () async {
      var fetches = 0;
      String? drive;
      Future<bool> syncAt(DateTime t) => SpellWords.sync(
            fetchRemote: () async {
              fetches++;
              return (exists: drive != null, content: drive);
            },
            upload: (c) async => drive = c,
            now: t,
          );
      final t0 = DateTime(2026, 12, 16, 20);
      expect(await syncAt(t0), isTrue);
      expect(await syncAt(t0.add(const Duration(seconds: 15))), isFalse);
      expect(await syncAt(t0.add(const Duration(minutes: 4))), isFalse);
      expect(fetches, 1);

      // Hier ein Wort aufgenommen: beim nächsten Abgleich gleich hinauf.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await SpellWords.append(['Dubaro']);
      expect(await syncAt(t0.add(const Duration(minutes: 4, seconds: 15))),
          isTrue);
      expect(SpellWords.decodeRemote(drive!), {'Dubaro'});

      // Wörter anderer Geräte: spätestens nach 5 Minuten.
      final t1 = t0.add(const Duration(minutes: 4, seconds: 15));
      expect(await syncAt(t1.add(const Duration(minutes: 1))), isFalse);
      expect(await syncAt(t1.add(const Duration(minutes: 5))), isTrue);
      expect(fetches, 3);
    });
  });

  group('Prüfung nimmt die Wörter aller Geräte', () {
    test('Wort von einem anderen Gerät ist nicht mehr rot', () async {
      final service = SpellingService(_WindowsLikeBackend());
      SpellingService.debugInstance = service;
      const text = 'Notitzblock am Dubaro im Ypsertal';
      expect((await service.checkText(text, 'de-AT'))!.length, 3);

      // Der Abgleich bringt „Dubaro“ und „Ypsertal“ vom Handy.
      var notified = 0;
      service.addListener(() => notified++);
      await SpellWords.append(['Dubaro', 'Ypsertal']);
      SpellingService.ownWordsChanged();
      expect(notified, 1);
      final issues = (await service.checkText(text, 'de-AT'))!;
      expect([for (final i in issues) text.substring(i.start, i.end)],
          ['Notitzblock']);
    });

    test('klein aufgenommen gilt auch großgeschrieben (wie Hunspell)',
        () async {
      await SpellWords.append(['andi']);
      final service = SpellingService(_WindowsLikeBackend());
      expect(await service.checkText('andi Andi', 'de-AT'), isEmpty);
    });

    test('ohne Prüfung im Prozess (Hintergrund-Abgleich): nichts anlegen', () {
      SpellingService.debugInstance = null;
      SpellingService.ownWordsChanged(); // darf nichts tun und nicht werfen
      expect(SpellingService.instance, isNull);
    });
  });

  group('Windows: Zum Wörterbuch hinzufügen', () {
    const channel = MethodChannel('at.aw.notizblock/spellcheck');
    final calls = <MethodCall>[];

    void mockWindows(bool? addResult) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return addResult;
      });
    }

    tearDown(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('auch in die Wortliste, damit es die anderen Geräte bekommen',
        () async {
      mockWindows(true);
      expect(await WindowsSpellBackend().addWord('Dubaro', 'de-AT'), isTrue);
      expect(calls.single.method, 'add');
      expect(await SpellWords.read(), {'Dubaro'});
    });

    test('Windows-Wörterbuch scheitert: die Wortliste reicht', () async {
      mockWindows(false);
      expect(await WindowsSpellBackend().addWord('Ypsertal', 'de-AT'), isTrue);
      expect(await SpellWords.read(), {'Ypsertal'});
    });
  });
}
