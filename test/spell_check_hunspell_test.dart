import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/services/hunspell.dart';
import 'package:notizblock/services/spell_words.dart';
import 'package:notizblock/services/spell_check_hunspell.dart';
import 'package:notizblock/services/spell_check_service.dart';

/// Rechtschreibprüfung mit Hunspell: Linux (seit 1.40.0), Android (seit
/// 1.40.1).
///
/// Die Gruppe „echtes Hunspell“ läuft nur unter Linux mit installierter
/// libhunspell und Wörterbüchern (in WSL: `libhunspell-1.7-0` +
/// `hunspell-de-de`, `-el`, `-pl`); Wörterbuch-Ordner per
/// `HUNSPELL_TEST_DIR`, sonst die üblichen Orte. Die mitgelieferten
/// Wörterbücher der Android-App (`android/app/src/main/assets/hunspell`)
/// prüft sie mit, wenn der Ordner da ist.
void main() {
  List<String> words(String text, List<int> flat) => [
        for (var i = 0; i + 1 < flat.length; i += 2)
          text.substring(flat[i], flat[i + 1]),
      ];

  group('Wörter finden', () {
    const known = {
      'Ich',
      'und',
      'Notizblock',
      'App',
      "geht's",
      'Text',
    };
    bool ok(String w) => known.contains(w);

    test('meldet unbekannte Wörter mit Position', () {
      const text = 'Ich und Notitzblock und rechtschreibung';
      expect(words(text, hunspellIssues(text, ok)),
          ['Notitzblock', 'rechtschreibung']);
    });

    test('lässt Abkürzungen, Zahlen und einzelne Buchstaben aus', () {
      const text = 'PC ACP Raum12 3D a x Ich';
      expect(hunspellIssues(text, ok), isEmpty);
    });

    test('Bindestrich: ganz bekannt oder jeder Teil bekannt', () {
      expect(hunspellIssues('Notizblock-App', ok), isEmpty);
      const text = 'Notizblock-Abb Text';
      expect(words(text, hunspellIssues(text, ok)), ['Abb']);
    });

    test('typografischer Apostroph wird wie der gerade geprüft', () {
      expect(hunspellIssues('geht’s', ok), isEmpty);
    });

    test('Wörter in anderen Schriften', () {
      const text = 'Καλημερα und белешке';
      expect(words(text, hunspellIssues(text, ok)), ['Καλημερα', 'белешке']);
    });
  });

  group('Wörterbuch zur Sprache', () {
    const all = [
      'de_DE',
      'de_AT',
      'de_CH',
      'en_US',
      'en_GB',
      'sr_RS',
      'sr_Latn_RS',
      'fr',
      'fr_FR',
      'cs_CZ',
      'ar',
      'ar_AE',
      'pt_PT',
      'pt_BR',
      'el_GR',
    ];

    test('Land, Sprache, übliche Variante', () {
      expect(pickDictionary('de-AT', all), 'de_AT');
      expect(pickDictionary('de-DE', all), 'de_DE');
      expect(pickDictionary('de', all), 'de_DE');
      expect(pickDictionary('de-LU', all), 'de_DE');
      expect(pickDictionary('en-AT', all), 'en_US');
      expect(pickDictionary('en-GB', all), 'en_GB');
      expect(pickDictionary('cs-AT', all), 'cs_CZ');
      expect(pickDictionary('ar', all), 'ar');
      expect(pickDictionary('pt-PT', all), 'pt_PT');
      expect(pickDictionary('el', all), 'el_GR');
      expect(pickDictionary('fr-AT', all), 'fr_FR');
      expect(pickDictionary('pt', const ['pt_PT']), 'pt_PT');
    });

    test('Schrift: nur ein Wörterbuch derselben Schrift', () {
      expect(pickDictionary('sr', all), 'sr_RS');
      expect(pickDictionary('sr-Latn', all), 'sr_Latn_RS');
      expect(pickDictionary('sr-Latn-RS', all), 'sr_Latn_RS');
      expect(pickDictionary('sr-Latn', const ['sr_RS']), isNull);
      expect(pickDictionary('sr', const ['sr_Latn_RS']), isNull);
    });

    test('keine Prüfung, wo es kein Wörterbuch gibt', () {
      expect(pickDictionary('ja', all), isNull);
      expect(pickDictionary('zh', all), isNull);
      expect(pickDictionary('sq', all), isNull);
    });
  });

  test('Ordner: zuerst die im Snap, dann die des Systems', () {
    final dirs = hunspellDirectories({
      'SNAP': '/snap/notizblock-aw/62',
      'XDG_DATA_DIRS': '/snap/notizblock-aw/62/usr/share:/usr/share',
    });
    expect(dirs.take(3), [
      '/snap/notizblock-aw/62/usr/share/hunspell',
      '/snap/notizblock-aw/62/gnome-platform/usr/share/hunspell',
      '/usr/share/hunspell',
    ]);
    expect(dirs.where((d) => d == '/usr/share/hunspell'), hasLength(1));
    expect(hunspellDirectories(const {}).first, '/usr/share/hunspell');
  });

  test('nur Wörterbücher mit .aff und .dic zählen, der erste Ordner gewinnt',
      () {
    final tmp = Directory.systemTemp.createTempSync('hunspell_test');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final a = Directory('${tmp.path}/a')..createSync();
    final b = Directory('${tmp.path}/b')..createSync();
    for (final f in ['de_DE.aff', 'de_DE.dic', 'en_US.aff']) {
      File('${a.path}/$f').writeAsStringSync('');
    }
    for (final f in ['de_DE.aff', 'de_DE.dic', 'fr.aff', 'fr.dic']) {
      File('${b.path}/$f').writeAsStringSync('');
    }
    final found = scanDictionaries([
      a.path.replaceAll('\\', '/'),
      b.path.replaceAll('\\', '/'),
      '/gibt/es/nicht'
    ]);
    expect(found.keys.toSet(), {'de_DE', 'fr'});
    expect(found['de_DE']!.replaceAll('\\', '/'),
        '${a.path.replaceAll('\\', '/')}/de_DE');
  });

  group('Einbyte-Zeichensätze (ohne glib, auch am Handy)', () {
    test('Polnisch und Slowenisch: ISO 8859-2', () {
      final c = SingleByteCodec.forName('ISO8859-2')!;
      expect(c.encode('Zażółć'), [90, 97, 191, 243, 179, 230]);
      expect(c.decode([90, 97, 191, 243, 179, 230]), 'Zażółć');
      expect(SingleByteCodec.forName('iso-8859-2'), same(c));
    });

    test('Griechisch: ISO 8859-7', () {
      final c = SingleByteCodec.forName('ISO8859-7')!;
      const bytes = [202, 225, 235, 231, 236, 221, 241, 225];
      expect(c.encode('Καλημέρα'), bytes);
      expect(c.decode(bytes), 'Καλημέρα');
    });

    test('nicht darstellbar oder unbekannt', () {
      expect(SingleByteCodec.forName('ISO8859-2')!.encode('Καλημέρα'), isNull);
      expect(SingleByteCodec.forName('ISO8859-1')!.encode('Grüße'),
          [71, 114, 252, 223, 101]);
      expect(SingleByteCodec.forName('KOI8-R'), isNull);
    });
  });

  group('echtes Hunspell', () {
    final available = Platform.isLinux && openHunspellLibrary() != null;
    final testDir = Platform.environment['HUNSPELL_TEST_DIR'];
    final dirs = testDir != null ? [testDir] : hunspellDirectories();
    final skip = available
        ? (scanDictionaries(dirs).containsKey('de_DE')
            ? false
            : 'kein de_DE-Wörterbuch')
        : 'nur unter Linux mit libhunspell';

    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('hunspell_real'));
    tearDown(() => tmp.deleteSync(recursive: true));

    const satz = 'Ich möchte noch einbauen beim Notitzblock das auch die '
        'rechtschreibung geprüft wird und es dann so unterwellt ist.';

    test('findet dieselben Wörter wie der Windows-Editor', () {
      final h = HunspellChecker.open(directories: dirs)!;
      final r = h.check([satz], 'de-AT')!;
      expect(words(satz, r.single),
          containsAll(['Notitzblock', 'rechtschreibung']));
      expect(words(satz, r.single), isNot(contains('möchte')));
      expect(h.suggest('Notitzblock', 'de-AT'), contains('Notizblock'));
      final vorschlaege = h.suggest('rechtschreibung', 'de-AT');
      expect(vorschlaege.first, 'Rechtschreibung');
      expect(vorschlaege.where((v) => v.startsWith('-') || v.endsWith('-')),
          isEmpty);
      expect(h.check(['こんにちは'], 'ja'), isNull);
    }, skip: skip);

    test('Wörterbücher in anderen Zeichensätzen (ISO 8859-2/-7)', () {
      final h = HunspellChecker.open(directories: dirs)!;
      final names = h.dictionaryNames.toSet();
      if (names.contains('pl_PL')) {
        expect(h.check(['Zażółć gęślą jaźń notatkii'], 'pl')!.single,
            hasLength(2));
        expect(h.suggest('notatkii', 'pl'), contains('notatki'));
      }
      if (names.contains('el_GR')) {
        expect(h.check(['Καλημέρα σημειώσεις'], 'el')!.single, isEmpty);
        expect(h.suggest('Καλημερα', 'el'), contains('Καλημέρα'));
      }
      // Griechisches Wort in einem 8-Bit-Wörterbuch (Polnisch): dort nicht
      // darstellbar → nicht unterstreichen. In UTF-8-Wörterbüchern (Deutsch)
      // wird es unterstrichen – wie im Windows-Editor.
      if (names.contains('pl_PL')) {
        expect(h.check(['Καλημέρα'], 'pl')!.single, isEmpty);
      }
      expect(h.check(['Καλημέρα'], 'de-DE')!.single, [0, 8]);
    }, skip: skip);

    test('Zum Wörterbuch hinzufügen bleibt über den Neustart', () {
      final file = '${tmp.path}/spell_words.txt';
      final h = HunspellChecker.open(wordsFile: file, directories: dirs)!;
      expect(h.check(['Ypsertal'], 'de-DE')!.single, isNotEmpty);
      expect(h.addWord('Ypsertal'), isTrue);
      expect(h.check(['Ypsertal'], 'de-DE')!.single, isEmpty);
      final again = HunspellChecker.open(wordsFile: file, directories: dirs)!;
      expect(again.check(['Ypsertal'], 'de-DE')!.single, isEmpty);
      // Ein anderes Fenster nimmt ein Wort auf: wird beim nächsten Prüfen
      // übernommen.
      h.check(['x'], 'de-DE');
      sleep(const Duration(milliseconds: 1100));
      again.addWord('Dubaro');
      expect(h.check(['Dubaro'], 'de-DE')!.single, isEmpty);
    }, skip: skip);

    test('Entfernen (1.42.0): Wort wieder rot, Wörterbuch-Wörter bleiben',
        () {
      final file = File('${tmp.path}/entfernen.txt');
      // Alte Zeile ohne Zeitpunkt (bis 1.41.0) gilt weiter.
      file.writeAsStringSync('Ypsertal\n');
      final h =
          HunspellChecker.open(wordsFile: file.path, directories: dirs)!;
      expect(h.addWord('Dubaro'), isTrue);
      expect(h.addWord('Haus'), isTrue); // kennt das Wörterbuch ohnehin
      expect(h.check(['Ypsertal Dubaro Haus'], 'de-DE')!.single, isEmpty);
      // Die Einstellungen (anderer Prozess) entfernen alle drei.
      final t = DateTime.now().add(const Duration(seconds: 1));
      file.writeAsStringSync(
          [
            for (final w in ['Ypsertal', 'Dubaro', 'Haus'])
              SpellWords.logLine(w, t, removed: true),
          ].join('\n'),
          mode: FileMode.append);
      // Nur die eigenen sind wieder rot; „Haus“ ist nicht verboten.
      expect(h.check(['Ypsertal Dubaro Haus'], 'de-DE')!.single,
          [0, 8, 9, 15]);
      expect(h.suggest('Dubaro', 'de-DE'), isNot(contains('Dubaro')));
    }, skip: skip);

    test('über den Dienst im eigenen Isolate', () async {
      final backend =
          HunspellSpellBackend(wordsFile: '${tmp.path}/w.txt', directories: dirs);
      final service = SpellingService(backend);
      final issues = (await service.checkText(satz, 'de-AT'))!;
      expect(issues.map((i) => satz.substring(i.start, i.end)),
          containsAll(['Notitzblock', 'rechtschreibung']));
      final issue = issues
          .firstWhere((i) => satz.substring(i.start, i.end) == 'Notitzblock');
      expect(await service.suggestionsFor(issue, 'Notitzblock', 'de-AT'),
          contains('Notizblock'));
      await service.addWord('Notitzblock', 'de-AT');
      final after = (await service.checkText(satz, 'de-AT'))!;
      expect(after.map((i) => satz.substring(i.start, i.end)),
          isNot(contains('Notitzblock')));
      expect(await service.checkText('こんにちは', 'ja'), isNull);
    }, skip: skip);

    test('Android: nur das gebrauchte Wörterbuch wird entpackt', () async {
      final assets = _FakeAssets(scanDictionaries(dirs), '${tmp.path}/apk');
      final service = SpellingService(HunspellSpellBackend(
          wordsFile: '${tmp.path}/w.txt', assets: assets));
      final issues = (await service.checkText(satz, 'de-DE'))!;
      expect(issues.map((i) => satz.substring(i.start, i.end)),
          containsAll(['Notitzblock', 'rechtschreibung']));
      // Dazu die Zweitsprache Englisch (seit 1.40.3), sonst nichts.
      final expected = [
        'de_DE',
        ...fallbackDictionaries('de-DE', scanDictionaries(dirs).keys),
      ];
      expect(assets.extracted, expected);
      expect(File('${tmp.path}/apk/de_DE.dic').existsSync(), isTrue);
      // Ohne Wörterbuch: nichts entpacken, keine Prüfung.
      expect(await service.checkText('こんにちは', 'ja'), isNull);
      expect(assets.extracted, expected);
      // Ein Fehler beim Entpacken wird beim nächsten Mal neu versucht.
      final broken = _FakeAssets(scanDictionaries(dirs), '${tmp.path}/apk2')
        ..fail = true;
      final backend = HunspellSpellBackend(
          wordsFile: '${tmp.path}/w2.txt', assets: broken);
      await expectLater(backend.check(['Fehlr'], 'de-DE'), throwsStateError);
      broken.fail = false;
      expect((await backend.check(['Fehlr'], 'de-DE'))!.single, hasLength(1));
    }, skip: skip);

    test('alle Wörterbücher der Android-App laden und prüfen', () {
      const apk = 'android/app/src/main/assets/hunspell';
      if (!Directory(apk).existsSync()) {
        markTestSkipped('Ordner $apk fehlt');
        return;
      }
      final found = scanDictionaries([apk]);
      expect(found.length, 27);
      final h = HunspellChecker.open(directories: const [apk])!;
      for (final name in found.keys) {
        final tag = name.replaceAll('_', '-');
        expect(pickDictionary(tag, found.keys), name, reason: name);
        // Unsinn in der Schrift der Sprache (das ukrainische Wörterbuch
        // lässt lateinische Wörter durch).
        final unsinn = switch (name.split('_').first) {
          'bg' || 'ru' || 'uk' => 'Щжзщжк',
          'sr' => name.contains('Latn') ? 'Xqzvwk' : 'Щжзщжк',
          'el' => 'Ξψζξψκ',
          'ar' => 'ثقثقثق',
          _ => 'Xqzvwk',
        };
        final r = h.check([unsinn], tag);
        expect(r, isNotNull, reason: name);
        expect(r!.single, [0, 6], reason: name);
      }
      expect(h.check(['Ich schreibe eine Notiz'], 'de-AT')!.single, isEmpty);
      expect(h.check(['I write a note'], 'en-US')!.single, isEmpty);
      expect(h.check(['Καλημέρα'], 'el')!.single, isEmpty);
      expect(h.check(['notatki'], 'pl')!.single, isEmpty);
      expect(h.check(['Dober dan'], 'sl')!.single, isEmpty);
      expect(h.check(['привет'], 'ru')!.single, isEmpty);
      expect(h.suggest('notatkii', 'pl'), contains('notatki'));
      expect(h.suggest('Fehlr', 'de-AT'), contains('Fehler'));
    }, skip: skip == false ? false : 'nur unter Linux mit libhunspell');

    test('Englisch, Abkürzungen ohne Punkt, Zusammensetzungen (1.40.3)', () {
      const apk = 'android/app/src/main/assets/hunspell';
      if (!Directory(apk).existsSync()) {
        markTestSkipped('Ordner $apk fehlt');
        return;
      }
      final h = HunspellChecker.open(directories: const [apk])!;
      // Andis Notiz vom Handy: „Audio“, „Do“ und „Doomsday“ waren rot.
      const notiz = 'Glas entsorgen Predigt Audio hochladen Do: Wasser kaufen '
          'klein für Kino Kino Doomsday 16:00 Uhr';
      expect(h.check([notiz], 'de-AT')!.single, isEmpty);
      for (final w in [
        'App', 'Cloud', 'Email', 'bzw', 'usw', 'evtl', 'Sa', 'Mo', //
        'Sabbatschule', 'Notizzettel', 'Missionsbericht',
      ]) {
        expect(h.check([w], 'de-AT')!.single, isEmpty, reason: w);
      }
      // Tippfehler bleiben rot.
      for (final w in [
        'Fehlr', 'Notitzblock', 'rechtschreibung', 'falsh', 'Tipfeler', //
        'Wasserkaufen', 'Sabatschule', 'Notizzetel', 'Gemeindausflug',
      ]) {
        expect(h.check([w], 'de-AT')!.single, isNotEmpty, reason: w);
      }
      // Andi in der Zorin-VM (1.40.5): kleingeschriebenes Englisch ist im
      // Deutschen ein Tippfehler – wie unter Windows.
      expect(h.check(['halo halo Audio predigt test'], 'de-AT')!.single,
          [0, 4, 5, 9, 24, 28]);
      for (final w in ['the', 'house', 'nice']) {
        expect(h.check([w], 'de-AT')!.single, isNotEmpty, reason: w);
      }
      for (final w in ['Halo', 'Test', 'cool', 'online', 'okay']) {
        expect(h.check([w], 'de-AT')!.single, isEmpty, reason: w);
      }
      // Andere Sprachen bekommen Englisch auch klein, Englisch selbst nicht
      // Deutsch.
      expect(h.check(['Doomsday'], 'fr')!.single, isEmpty);
      expect(h.check(['halo'], 'fr')!.single, isEmpty);
      expect(h.check(['Wasser'], 'en-US')!.single, isNotEmpty);
    }, skip: skip == false ? false : 'nur unter Linux mit libhunspell');
  });

  group('Zweitsprache und Zusammensetzungen (ohne Hunspell)', () {
    test('Englisch als Zweitsprache, nicht für Englisch selbst', () {
      const names = ['de_AT', 'en_US', 'en_GB', 'fr'];
      expect(fallbackDictionaries('de-AT', names), ['en_US', 'en_GB']);
      expect(fallbackDictionaries('fr', names), ['en_US', 'en_GB']);
      expect(fallbackDictionaries('en-GB', names), isEmpty);
      expect(fallbackDictionaries('de', const ['de_DE', 'en_GB']), ['en_GB']);
    });

    test('Im Deutschen gilt Englisch nur großgeschrieben (1.40.5)', () {
      expect(secondLanguageApplies('Audio', 'de-AT'), isTrue);
      expect(secondLanguageApplies('Doomsday', 'de'), isTrue);
      expect(secondLanguageApplies('halo', 'de-AT'), isFalse);
      expect(secondLanguageApplies('test', 'de_DE'), isFalse);
      expect(secondLanguageApplies('halo', 'fr'), isTrue);
      expect(secondLanguageApplies('test', 'it'), isTrue);
    });

    test('Zusammensetzung: zweiter Teil ein Hauptwort, kein Zeitwort', () {
      const known = {
        'Sabbat', 'Schule', 'Notiz', 'Zettel', 'Mission', 'Bericht', //
        'Wasser', 'Kaufen', 'kaufen', 'Garten', 'schule',
      };
      bool k(String w) => known.contains(w);
      expect(isGermanCompound('Sabbatschule', k), isTrue);
      expect(isGermanCompound('Notizzettel', k), isTrue);
      expect(isGermanCompound('Missionsbericht', k), isTrue); // Fugen-s
      expect(isGermanCompound('Wasserkaufen', k), isFalse); // Zeitwort
      expect(isGermanCompound('sabbatschule', k), isFalse); // klein
      expect(isGermanCompound('Sabatschule', k), isFalse);
      expect(isGermanCompound('Gartenzwerg', k), isFalse);
    });
  });
}

/// Wie `SpellDictionaries.kt`: Wörterbücher erst bei Bedarf in einen Ordner
/// kopieren.
class _FakeAssets implements DictionaryAssets {
  _FakeAssets(this.source, this.dir);

  final Map<String, String> source;
  final String dir;
  final List<String> extracted = [];
  bool fail = false;

  @override
  Future<({String dir, List<String> names})> list() async =>
      (dir: dir, names: source.keys.toList());

  @override
  Future<bool> extract(String name) async {
    if (fail) return false;
    Directory(dir).createSync(recursive: true);
    for (final ext in ['aff', 'dic']) {
      File('${source[name]}.$ext').copySync('$dir/$name.$ext');
    }
    extracted.add(name);
    return true;
  }
}
