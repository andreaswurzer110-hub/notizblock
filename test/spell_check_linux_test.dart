import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/services/hunspell.dart';
import 'package:notizblock/services/spell_check_linux.dart';
import 'package:notizblock/services/spell_check_service.dart';

/// Rechtschreibprüfung unter Linux (Hunspell, seit 1.40.0).
///
/// Die Gruppe „echtes Hunspell“ läuft nur unter Linux mit installierter
/// libhunspell und Wörterbüchern (in WSL: `libhunspell-1.7-0` +
/// `hunspell-de-de`, `-el`, `-pl`); Wörterbuch-Ordner per
/// `HUNSPELL_TEST_DIR`, sonst die üblichen Orte.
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

    test('über den Dienst im eigenen Isolate', () async {
      final backend =
          LinuxSpellBackend(wordsFile: '${tmp.path}/w.txt', directories: dirs);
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
  });
}
