import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/text_format.dart';
import 'package:notizblock/services/spell_check_service.dart';
import 'package:notizblock/widgets/formatted_text_controller.dart';
import 'package:notizblock/widgets/note_context_menu.dart';

/// Ersatz für die echte Prüfung (Windows, Hunspell): kennt ein paar falsche Wörter –
/// die zwei aus Andis Beispielsatz, die auch der Windows-Editor unterwellt.
class FakeSpellBackend implements SpellBackend {
  FakeSpellBackend({this.canAdd = true});

  final bool canAdd;
  static const Map<String, List<String>> wrong = {
    'Notitzblock': ['Notizblock', 'Notizblocks'],
    'rechtschreibung': ['Rechtschreibung'],
    'Xyzq': [],
  };
  final Set<String> added = {};
  final List<String> checked = [];
  String? unsupported;

  @override
  bool get canAddWords => canAdd;

  @override
  Future<List<List<SpellIssue>>?> check(
      List<String> paragraphs, String language) async {
    if (language == unsupported) return null;
    checked.addAll(paragraphs);
    return [
      for (final p in paragraphs)
        [
          for (final m in RegExp(r'\p{L}+', unicode: true).allMatches(p))
            if (wrong.containsKey(m[0]) && !added.contains(m[0]))
              SpellIssue(m.start, m.end),
        ],
    ];
  }

  @override
  Future<List<String>> suggest(String word, String language) async =>
      wrong[word] ?? const [];

  @override
  Future<bool> addWord(String word, String language) async {
    added.add(word);
    return true;
  }

  final List<String> forgotten = [];

  @override
  Future<void> forgetWords(List<String> words, String language) async {
    forgotten.addAll(words);
    added.removeAll(words);
  }
}

const String andi = 'Ich möchte noch einbauen beim Notitzblock das auch die '
    'rechtschreibung geprüft wird';

/// Ausschnitte des Textes, die eine rote Wellenlinie bekommen.
List<String> wavyParts(TextSpan span) {
  final out = <String>[];
  span.visitChildren((child) {
    if (child is TextSpan &&
        child.style?.decorationStyle == TextDecorationStyle.wavy &&
        child.style?.decorationColor == TextFormat.misspelledColor) {
      out.add(child.text ?? '');
    }
    return true;
  });
  return out;
}

/// Rechtschreibprüfung (1.39.0): Mitschieben beim Tippen, Wellenlinie, Dienst
/// mit Absatz-Zwischenspeicher, Kontextmenü mit Vorschlägen.
void main() {
  group('Fehlerstellen beim Tippen mitschieben', () {
    const text = 'Ein Notitzblock hier';
    const issue = SpellIssue(4, 15);
    List<SpellIssue> map(String newText) =>
        FormattedTextController.mapSpellIssues([issue], text, newText);

    test('Änderung dahinter: bleibt', () {
      expect(map('Ein Notitzblock hier!'), [issue]);
    });
    test('Leerzeichen direkt dahinter: bleibt', () {
      expect(map('Ein Notitzblock  hier'), [issue]);
    });
    test('Buchstabe direkt dahinter: Wort ändert sich, fällt weg', () {
      expect(map('Ein Notitzblockx hier'), isEmpty);
    });
    test('Text davor: rückt mit', () {
      expect(map('Ja. Ein Notitzblock hier'), [const SpellIssue(8, 19)]);
      expect(map('Ein  Notitzblock hier'), [const SpellIssue(5, 16)]);
    });
    test('Buchstabe direkt davor: fällt weg', () {
      expect(map('Ein xNotitzblock hier'), isEmpty);
    });
    test('im Wort verbessert: fällt weg', () {
      expect(map('Ein Notizblock hier'), isEmpty);
    });
  });

  group('Wellenlinie', () {
    test('nur das falsche Wort, auch in formatiertem Text', () {
      const text = 'Ein Notitzblock';
      final styles = [
        ...List.filled(4, CharStyle.plain),
        ...List.filled(11, const CharStyle(bold: true)),
      ];
      final spans = TextFormat.spans(text, styles, 16,
          misspelled: [const TextRange(start: 4, end: 15)]);
      final root = TextSpan(children: spans);
      expect(wavyParts(root), ['Notitzblock']);
      final word =
          spans.cast<TextSpan>().firstWhere((s) => s.text == 'Notitzblock');
      expect(word.style!.fontWeight, FontWeight.bold);
    });
  });

  group('Dienst', () {
    test('prüft absatzweise, Positionen im ganzen Text', () async {
      final backend = FakeSpellBackend();
      final service = SpellingService(backend);
      const text = 'Erste Zeile\nein Notitzblock\n\nund rechtschreibung';
      final issues = await service.checkText(text, 'de-AT');
      expect(issues!.map((i) => text.substring(i.start, i.end)),
          ['Notitzblock', 'rechtschreibung']);
      // Leere Absätze werden gar nicht erst gefragt.
      expect(backend.checked,
          ['Erste Zeile', 'ein Notitzblock', 'und rechtschreibung']);

      // Beim Tippen in einer Zeile wird nur diese neu geprüft.
      backend.checked.clear();
      await service.checkText(
          'Erste Zeile!\nein Notitzblock\n\nund rechtschreibung', 'de-AT');
      expect(backend.checked, ['Erste Zeile!']);
    });

    test('Adressen und E-Mails bleiben ohne Linie', () async {
      final service = SpellingService(FakeSpellBackend());
      const text = 'www.Notitzblock.at und a@Notitzblock.at, aber Notitzblock';
      final issues = await service.checkText(text, 'de');
      expect(issues, hasLength(1));
      expect(issues!.single.start, text.lastIndexOf('Notitzblock'));
    });

    test('Ignorieren und ins Wörterbuch aufnehmen', () async {
      final backend = FakeSpellBackend();
      final service = SpellingService(backend);
      var notified = 0;
      service.addListener(() => notified++);
      expect(await service.checkText(andi, 'de'), hasLength(2));

      service.ignoreWord('rechtschreibung');
      expect(notified, 1);
      expect(await service.checkText(andi, 'de'), hasLength(1));

      await service.addWord('Notitzblock', 'de');
      expect(backend.added, {'Notitzblock'});
      expect(notified, 2);
      expect(await service.checkText(andi, 'de'), isEmpty);
    });

    test('Sprache ohne Wörterbuch: keine Prüfung, kein zweiter Versuch',
        () async {
      final backend = FakeSpellBackend()..unsupported = 'en-US';
      final service = SpellingService(backend);
      expect(await service.checkText('Hello', 'en-US'), isNull);
      expect(await service.checkText('Hello again', 'en-US'), isNull);
      expect(backend.checked, isEmpty);
    });
  });

  group('Feld', () {
    testWidgets('Wellenlinie erst, wenn das Wort fertig getippt ist',
        (tester) async {
      final service = SpellingService(FakeSpellBackend());
      final c = FormattedTextController();
      addTearDown(c.dispose);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(body: TextField(controller: c, maxLines: null))));
      c.configureSpellCheck(service, 'de-AT');

      TextSpan shown() => c.buildTextSpan(
          context: tester.element(find.byType(TextField)),
          withComposing: false);

      // Tippen: „… beim Notitzblock“ – Schreibmarke am Wortende.
      c.value = const TextEditingValue(
          text: 'beim Notitzblock',
          selection: TextSelection.collapsed(offset: 16));
      await tester.pump(FormattedTextController.spellDelay * 2);
      expect(c.spellIssues, hasLength(1));
      expect(wavyParts(shown()), isEmpty, reason: 'Wort wird noch getippt');

      // Leerzeichen getippt → Wort fertig.
      c.value = const TextEditingValue(
          text: 'beim Notitzblock ',
          selection: TextSelection.collapsed(offset: 17));
      await tester.pump(FormattedTextController.spellDelay * 2);
      expect(wavyParts(shown()), ['Notitzblock']);

      // Schalter aus.
      c.configureSpellCheck(null, 'de-AT');
      await tester.pump();
      expect(wavyParts(shown()), isEmpty);
    });

    testWidgets('Ausbessern: Linie verschwindet nach der nächsten Prüfung',
        (tester) async {
      final service = SpellingService(FakeSpellBackend());
      final c = FormattedTextController(text: 'Ein Notitzblock.');
      addTearDown(c.dispose);
      await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: TextField(controller: c))));
      c.configureSpellCheck(service, 'de');
      await tester.pump(const Duration(milliseconds: 10));
      expect(c.spellIssues, [const SpellIssue(4, 15)]);
      c.text = 'Ein Notizblock.';
      expect(c.spellIssues, isEmpty, reason: 'geänderte Stelle sofort weg');
      await tester.pump(FormattedTextController.spellDelay * 2);
      expect(c.spellIssues, isEmpty);
    });
  });

  group('Kontextmenü', () {
    Future<(FormattedTextController, FakeSpellBackend)> pumpField(
        WidgetTester tester,
        {TextScaler scaler = TextScaler.noScaling}) async {
      final backend = FakeSpellBackend();
      final service = SpellingService(backend);
      final c = FormattedTextController(text: andi);
      addTearDown(c.dispose);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scaler),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: c,
              maxLines: null,
              contextMenuBuilder: buildNoteContextMenu,
            ),
          ),
        ),
      ));
      c.configureSpellCheck(service, 'de-AT');
      await tester.pump(const Duration(milliseconds: 10));
      expect(c.spellIssues, hasLength(2));
      return (c, backend);
    }

    Offset wordCenter(WidgetTester tester, int offset) {
      final render = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final rect = render.getLocalRectForCaret(TextPosition(offset: offset));
      return render.localToGlobal(rect.center + const Offset(4, 0));
    }

    testWidgets('Handy: lange drücken zeigt Vorschläge, Antippen ersetzt',
        (tester) async {
      // Schmales Handy und 1,5-fache Schrift: die Leiste muss trotzdem passen.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final (c, _) =
          await pumpField(tester, scaler: const TextScaler.linear(1.5));
      final start = andi.indexOf('Notitzblock');
      await tester.longPressAt(wordCenter(tester, start + 3));
      await tester.pumpAndSettle();
      // Erster Vorschlag vorne in der Leiste (der Rest rutscht bei großer
      // Schrift ins „⋮“).
      expect(find.text('Notizblock'), findsOneWidget);
      await tester.tap(find.text('Notizblock'));
      await tester.pumpAndSettle();
      expect(c.text, andi.replaceFirst('Notitzblock', 'Notizblock'));
      expect(c.selection, TextSelection.collapsed(offset: start + 10));
      await tester.pump(FormattedTextController.spellDelay * 2);
      expect(c.spellIssues, hasLength(1));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('Handy: Zum Wörterbuch hinzufügen (seit 1.40.1)',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final (c, backend) =
          await pumpField(tester, scaler: const TextScaler.linear(1.5));
      await tester
          .longPressAt(wordCenter(tester, andi.indexOf('rechtschreibung') + 4));
      await tester.pumpAndSettle();
      // Bei großer Schrift steckt der Eintrag hinter „⋮“.
      if (find.text('Zum Wörterbuch hinzufügen').evaluate().isEmpty) {
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Zum Wörterbuch hinzufügen'));
      await tester.pumpAndSettle();
      expect(backend.added, {'rechtschreibung'});
      expect(c.text, andi);
      expect(c.spellIssues.map((i) => andi.substring(i.start, i.end)),
          ['Notitzblock']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('PC: Rechtsklick zeigt Vorschläge, Wörterbuch, Ignorieren',
        (tester) async {
      final (c, backend) = await pumpField(tester);
      // Schreibmarke woanders lassen – Rechtsklick nimmt das Wort unter der
      // Maus.
      c.selection = const TextSelection.collapsed(offset: 0);
      final start = andi.indexOf('rechtschreibung');
      final gesture = await tester.startGesture(wordCenter(tester, start + 4),
          kind: PointerDeviceKind.mouse, buttons: kSecondaryMouseButton);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Rechtschreibung'), findsOneWidget);
      expect(find.text('Zum Wörterbuch hinzufügen'), findsOneWidget);
      expect(find.text('Ignorieren'), findsOneWidget);
      // Gewohnte Einträge bleiben darunter.
      expect(find.text('Alle auswählen'), findsOneWidget);

      await tester.tap(find.text('Zum Wörterbuch hinzufügen'));
      await tester.pumpAndSettle();
      expect(backend.added, {'rechtschreibung'});
      expect(c.text, andi, reason: 'Text bleibt unverändert');
      expect(c.spellIssues.map((i) => andi.substring(i.start, i.end)),
          ['Notitzblock']);

      // Ignorieren
      final gesture2 = await tester.startGesture(
          wordCenter(tester, andi.indexOf('Notitzblock') + 2),
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton);
      await gesture2.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ignorieren'));
      await tester.pumpAndSettle();
      expect(c.spellIssues, isEmpty);
    },
        variant: const TargetPlatformVariant(
            {TargetPlatform.windows, TargetPlatform.linux}));

    testWidgets('Rechtsklick auf ein richtiges Wort: gewohntes Menü',
        (tester) async {
      await pumpField(tester);
      final gesture = await tester.startGesture(wordCenter(tester, 1),
          kind: PointerDeviceKind.mouse, buttons: kSecondaryMouseButton);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Alle auswählen'), findsOneWidget);
      expect(find.text('Ignorieren'), findsNothing);
    },
        variant: const TargetPlatformVariant(
            {TargetPlatform.windows, TargetPlatform.linux}));
  });

  test('in Tests gibt es keinen Dienst (kein Kanal, keine Timer)', () {
    expect(SpellingService.instance, isNull);
    expect(debugDefaultTargetPlatformOverride, isNull);
  });
}
