import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/screens/spell_words_screen.dart';
import 'package:notizblock/services/spell_check_service.dart';
import 'package:notizblock/services/spell_words.dart';

/// Eigenes Wörterbuch über Google Drive (seit 1.41.0): Andi will ein Wort
/// nur einmal aufnehmen müssen, egal auf welchem Gerät. Seit 1.42.0 lassen
/// sich falsch aufgenommene Wörter in den Einstellungen wieder entfernen –
/// auch auf den anderen Geräten.

/// Meldet jedes Wort aus [wrong] als Fehler – auch eigene Wörter, wie die
/// Prüfung von Windows bei Wörtern, die ein anderes Gerät aufgenommen hat.
class _WindowsLikeBackend implements SpellBackend {
  static const wrong = {'Notitzblock', 'Ypsertal', 'Dubaro', 'andi', 'Andi'};
  final List<String> forgotten = [];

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
      SpellWords.add([word]);

  @override
  Future<void> forgetWords(List<String> words, String language) async =>
      forgotten.addAll(words);
}

class _FailingForgetBackend extends _WindowsLikeBackend {
  int calls = 0;

  @override
  Future<void> forgetWords(List<String> words, String language) async {
    calls++;
    throw PlatformException(code: 'kaputt');
  }
}

SpellWordState added(int minute) =>
    SpellWordState(DateTime.utc(2026, 12, 16, 20, minute));
SpellWordState removed(int minute) =>
    SpellWordState(DateTime.utc(2026, 12, 16, 20, minute), removed: true);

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

  group('Wortliste im App-Ordner (Protokoll)', () {
    test('alte Zeilen ohne Zeitpunkt gelten weiter', () {
      final log = SpellWords.parseLog('Dubaro\n\n  \nYpsertal\n');
      expect(SpellWords.activeWords(log), {'Dubaro', 'Ypsertal'});
      expect(log['Dubaro']!.time, SpellWords.legacyTime);
    });

    test('je Wort gilt die jüngste Zeile', () {
      final log = SpellWords.parseLog([
        'Dubaro',
        SpellWords.logLine('Dubaro', added(5).time, removed: true),
        SpellWords.logLine('Ypsertal', added(1).time),
        SpellWords.logLine('Ypsertal', added(9).time, removed: true),
        SpellWords.logLine('Ypsertal', added(12).time),
        SpellWords.logLine('ACP', added(7).time),
        // ältere Zeile später angehängt (vom Abgleich): zählt nicht
        SpellWords.logLine('ACP', added(3).time, removed: true),
        'Kaputt\tkein-Datum',
        '-\t2026-12-16T20:00:00.000Z',
      ].join('\n'));
      expect(SpellWords.activeWords(log), {'Ypsertal', 'ACP'});
      expect(SpellWords.removedWords(log), {'Dubaro'});
    });

    test('aufnehmen, entfernen, wieder aufnehmen', () async {
      expect(await SpellWords.read(), isEmpty);
      expect(await SpellWords.add(['Dubaro', 'Ypsertal', ' ', 'a\nb', '-x']),
          isTrue);
      expect(await SpellWords.read(), {'Dubaro', 'Ypsertal'});
      expect(await SpellWords.remove('Dubaro'), isTrue);
      expect(await SpellWords.read(), {'Ypsertal'});
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await SpellWords.add(['Dubaro']);
      expect(await SpellWords.read(), {'Dubaro', 'Ypsertal'});
      // Datei wird nur angehängt.
      expect(wordsFile().readAsLinesSync(), hasLength(4));
    });
  });

  group('Abgleich planen: je Wort die jüngere Änderung', () {
    test('noch keine Datei auf Drive: alles hochladen', () {
      final plan = planSpellWordsSync({'Dubaro': added(1)}, null);
      expect(plan.toLocal, isEmpty);
      expect(plan.upload, {'Dubaro': added(1)});
    });

    test('nichts eigenes und keine Datei: nichts tun', () {
      final plan = planSpellWordsSync({}, null);
      expect(plan.toLocal, isEmpty);
      expect(plan.upload, isNull);
    });

    test('neue Wörter anderer Geräte kommen dazu, Drive bleibt', () {
      final plan = planSpellWordsSync(
          {'Dubaro': added(1)}, {'Dubaro': added(1), 'Ypsertal': added(2)});
      expect(plan.toLocal, {'Ypsertal': added(2)});
      expect(plan.upload, isNull);
    });

    test('anderswo entfernt: hier auch weg', () {
      final plan = planSpellWordsSync(
          {'Dubaro': added(1)}, {'Dubaro': removed(4)});
      expect(plan.toLocal, {'Dubaro': removed(4)});
      expect(plan.upload, isNull);
    });

    test('hier entfernt: Drive bekommt das Entfernen', () {
      final plan = planSpellWordsSync(
          {'Dubaro': removed(4), 'ACP': added(2)},
          {'Dubaro': added(1), 'Ypsertal': added(2)});
      expect(plan.toLocal, {'Ypsertal': added(2)});
      expect(plan.upload,
          {'Dubaro': removed(4), 'ACP': added(2), 'Ypsertal': added(2)});
    });

    test('nach dem Entfernen wieder aufgenommen: Aufnehmen gewinnt', () {
      final plan = planSpellWordsSync(
          {'Dubaro': added(9)}, {'Dubaro': removed(4)});
      expect(plan.toLocal, isEmpty);
      expect(plan.upload, {'Dubaro': added(9)});
    });

    test('gleicher Zeitpunkt: Entfernen gewinnt', () {
      final plan = planSpellWordsSync(
          {'Dubaro': added(4)}, {'Dubaro': removed(4)});
      expect(plan.toLocal, {'Dubaro': removed(4)});
    });
  });

  group('Drive-Datei', () {
    test('hin und zurück, mit Zeitpunkten und Entferntem', () {
      final states = {
        'Ypsertal': added(2),
        'Dubaro': removed(4),
        'ACP': added(1)
      };
      final json = SpellWords.encodeRemote(states);
      expect(json, startsWith('{"words":["ACP","Ypsertal"],'));
      expect(SpellWords.decodeRemote(json), states);
    });

    test('Datei von 1.41.0 (nur „words“): Wörter gelten als alt', () {
      final states = SpellWords.decodeRemote('{"words":["Dubaro","Ypsertal"]}');
      expect(states, {
        'Dubaro': SpellWordState(SpellWords.legacyTime),
        'Ypsertal': SpellWordState(SpellWords.legacyTime),
      });
      // Ein hier entferntes Wort kommt damit nicht zurück.
      final plan =
          planSpellWordsSync({'Dubaro': removed(4)}, states);
      expect(plan.toLocal, {'Ypsertal': SpellWordState(SpellWords.legacyTime)});
      expect(plan.upload!['Dubaro'], removed(4));
    });

    test('unlesbar = null, Unsinn fällt weg', () {
      expect(SpellWords.decodeRemote('kaputt'), isNull);
      expect(SpellWords.decodeRemote('{"words": 3}'), isNull);
      expect(
          SpellWords.decodeRemote(
                  '{"words": ["a", 3, "", "b\\nc", " d ", "-e"]}')!
              .keys,
          {'a', 'd'});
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

    Future<void> on(Directory device, Future<void> Function() action) async {
      SpellWords.debugDirectory = device.path;
      // Zeitpunkte sollen sich unterscheiden.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await action();
    }

    test('einmal aufnehmen, überall da; einmal entfernen, überall weg',
        () async {
      await on(pc, () => SpellWords.add(['Dubaro', 'Ypsertal']));
      expect(await syncOn(pc), 0);
      expect(await syncOn(handy), 1);
      expect(await wordsOn(handy), {'Dubaro', 'Ypsertal'});

      // Falsch aufgenommen: am Handy in den Einstellungen entfernt.
      await on(handy, () => SpellWords.remove('Dubaro'));
      await syncOn(handy);
      expect(await syncOn(pc), 1);
      expect(await wordsOn(pc), {'Ypsertal'});

      // Später am PC doch wieder aufgenommen.
      await on(pc, () => SpellWords.add(['Dubaro']));
      await syncOn(pc);
      expect(await syncOn(handy), 1);
      expect(await wordsOn(handy), {'Dubaro', 'Ypsertal'});

      // Nichts mehr zu tun: kein Upload, nichts Neues.
      final before = drive;
      expect(await syncOn(pc), 0);
      expect(await syncOn(handy), 0);
      expect(drive, same(before));
    });

    test('Gerät mit 1.41.0 schreibt nur „words“: Entfernen bleibt', () async {
      await on(pc, () => SpellWords.add(['Dubaro', 'Ypsertal']));
      await syncOn(pc);
      await on(pc, () => SpellWords.remove('Dubaro'));
      await syncOn(pc);
      // Das alte Gerät hat „Dubaro“ noch und schreibt die Datei wie 1.41.0.
      drive = '{"words":["Dubaro","Ypsertal"]}';
      expect(await syncOn(pc), 0);
      expect(await wordsOn(pc), {'Ypsertal'});
      // Das Entfernen steht wieder mit Zeitpunkt auf Drive.
      expect(SpellWords.decodeRemote(drive!)!['Dubaro']!.removed, isTrue);
      expect(await syncOn(handy), 1);
      expect(await wordsOn(handy), {'Ypsertal'});
    });

    test('Download gescheitert: nichts überschreiben', () async {
      drive = SpellWords.encodeRemote({'Ypsertal': added(1)});
      await on(pc, () => SpellWords.add(['Dubaro']));
      downloadFails = true;
      expect(await syncOn(pc), 0);
      expect(SpellWords.decodeRemote(drive!)!.keys, {'Ypsertal'});
      expect(await wordsOn(pc), {'Dubaro'});
    });
  });

  group('Abgleich nicht bei jedem 15-s-Abgleich der Notizen', () {
    test('sofort nach eigener Änderung, sonst höchstens alle 5 Minuten',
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
      await SpellWords.add(['Dubaro']);
      final t1 = t0.add(const Duration(minutes: 4, seconds: 15));
      expect(await syncAt(t1), isTrue);
      expect(SpellWords.decodeRemote(drive!)!.keys, {'Dubaro'});

      // Entfernen zählt genauso.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await SpellWords.remove('Dubaro');
      expect(await syncAt(t1.add(const Duration(seconds: 15))), isTrue);
      expect(SpellWords.decodeRemote(drive!)!['Dubaro']!.removed, isTrue);

      // Änderungen anderer Geräte: spätestens nach 5 Minuten.
      final t2 = t1.add(const Duration(seconds: 15));
      expect(await syncAt(t2.add(const Duration(minutes: 1))), isFalse);
      expect(await syncAt(t2.add(const Duration(minutes: 5))), isTrue);
      expect(fetches, 4);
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
      await SpellWords.add(['Dubaro', 'Ypsertal']);
      SpellingService.ownWordsChanged();
      expect(notified, 1);
      final issues = (await service.checkText(text, 'de-AT'))!;
      expect([for (final i in issues) text.substring(i.start, i.end)],
          ['Notitzblock']);
    });

    test('klein aufgenommen gilt auch großgeschrieben (wie Hunspell)',
        () async {
      await SpellWords.add(['andi']);
      final service = SpellingService(_WindowsLikeBackend());
      expect(await service.checkText('andi Andi', 'de-AT'), isEmpty);
    });

    test('ohne Prüfung im Prozess (Hintergrund-Abgleich): nichts anlegen', () {
      SpellingService.debugInstance = null;
      SpellingService.ownWordsChanged(); // darf nichts tun und nicht werfen
      expect(SpellingService.instance, isNull);
    });
  });

  group('Entfernen (Einstellungen → Eigene Wörter)', () {
    test('entferntes Wort ist wieder rot, Windows vergisst es', () async {
      await SpellWords.add(['Dubaro', 'Ypsertal']);
      final backend = _WindowsLikeBackend();
      final service = SpellingService(backend);
      const text = 'Dubaro im Ypsertal';
      expect(await service.checkText(text, 'de-AT'), isEmpty);

      var notified = 0;
      service.addListener(() => notified++);
      expect(await service.removeWord('Dubaro'), isTrue);
      expect(notified, 1);
      final issues = (await service.checkText(text, 'de-AT'))!;
      expect([for (final i in issues) text.substring(i.start, i.end)],
          ['Dubaro']);
      expect(backend.forgotten, ['Dubaro']);
      // Nur einmal – auch nach dem Neustart nicht wieder: ein später im
      // Windows-Editor neu aufgenommenes „Dubaro“ bleibt dort.
      await service.checkText('$text.', 'de-AT');
      final restarted = SpellingService(backend);
      await restarted.checkText(text, 'en-US');
      expect(backend.forgotten, ['Dubaro']);
    });

    test('Windows-Kanal scheitert: nach dem Neustart noch einmal', () async {
      await SpellWords.add(['Dubaro']);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await SpellWords.remove('Dubaro');
      final failing = _FailingForgetBackend();
      await SpellingService(failing).checkText('Dubaro', 'de-AT');
      await SpellingService(failing).checkText('Dubaro', 'de-AT');
      expect(failing.calls, 2);
      final backend = _WindowsLikeBackend();
      await SpellingService(backend).checkText('Dubaro', 'de-AT');
      await SpellingService(backend).checkText('Dubaro', 'de-AT');
      expect(backend.forgotten, ['Dubaro']);
    });

    test('anderswo entfernt: Windows vergisst es auch hier', () async {
      await SpellWords.add(['Dubaro']);
      final backend = _WindowsLikeBackend();
      final service = SpellingService(backend);
      expect(await service.checkText('Dubaro', 'de-AT'), isEmpty);
      // Der Abgleich bringt das Entfernen vom Handy.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await SpellWords.remove('Dubaro');
      SpellingService.debugInstance = service;
      SpellingService.ownWordsChanged();
      expect(await service.checkText('Dubaro', 'de-AT'), isNotEmpty);
      expect(backend.forgotten, ['Dubaro']);
    });

    test('wieder aufgenommen und wieder entfernt: Windows vergisst erneut',
        () async {
      final backend = _WindowsLikeBackend();
      final service = SpellingService(backend);
      await SpellWords.add(['Dubaro']);
      await service.checkText('x', 'de-AT');
      await service.removeWord('Dubaro');
      await service.checkText('x', 'de-AT');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await service.addWord('Dubaro', 'de-AT');
      await service.checkText('x', 'de-AT');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await service.removeWord('Dubaro');
      await service.checkText('x', 'de-AT');
      expect(backend.forgotten, ['Dubaro', 'Dubaro']);
    });
  });

  group('Einstellungen → Eigene Wörter', () {
    Future<void> open(WidgetTester tester, {bool synced = false}) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SpellWordsScreen(synced: synced),
        ));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
    }

    testWidgets('Liste sortiert, Löschen entfernt das Wort', (tester) async {
      final backend = _WindowsLikeBackend();
      final service = SpellingService(backend);
      SpellingService.debugInstance = service;
      await tester.runAsync(
          () => SpellWords.add(['ypsertal', 'Dubaro', 'ACP', 'Andi']));
      await open(tester, synced: true);
      expect(find.text('Eigene Wörter'), findsOneWidget);
      expect(find.textContaining('Google Drive'), findsOneWidget);
      final titles = [
        for (final t in tester.widgetList<ListTile>(find.byType(ListTile)))
          ((t.title as Text).data)!,
      ];
      expect(titles, ['ACP', 'Andi', 'Dubaro', 'ypsertal']);

      var notified = 0;
      service.addListener(() => notified++);
      await tester.runAsync(() async {
        await tester.tap(find.byTooltip('Löschen').at(2)); // Dubaro
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.text('Dubaro'), findsNothing);
      expect(find.byType(ListTile), findsNWidgets(3));
      expect(notified, 1);
      expect(await tester.runAsync(SpellWords.read),
          {'ACP', 'Andi', 'ypsertal'});
    });

    testWidgets('leer: Hinweis, ohne Drive-Hinweis', (tester) async {
      await open(tester);
      expect(find.text('Noch keine eigenen Wörter'), findsOneWidget);
      expect(find.textContaining('Google Drive'), findsNothing);
    });
  });

  group('Windows: Kanal zum Benutzerwörterbuch', () {
    const channel = MethodChannel('at.aw.notizblock/spellcheck');
    final calls = <MethodCall>[];

    void mockWindows(Object? reply) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return reply;
      });
    }

    tearDown(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('Aufnehmen auch in die Wortliste, damit es die anderen bekommen',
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

    test('Vergessen schickt die Wörter an Windows', () async {
      mockWindows(1);
      await WindowsSpellBackend().forgetWords(['Dubaro'], 'de-AT');
      expect(calls.single.method, 'remove');
      expect(calls.single.arguments,
          {'language': 'de-AT', 'words': ['Dubaro']});
    });
  });
}
