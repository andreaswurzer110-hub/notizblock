import 'package:flutter/gestures.dart' show PointerDeviceKind, kLongPressTimeout, kPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/widgets/shopping_list_view.dart';

/// Die Einkaufsliste läuft auch im **Sticky-Fenster**, das nur ein paar hundert
/// Pixel breit ist. Seit dem Anfasser fürs Umsortieren steht in einer Zeile
/// mehr nebeneinander (Anfasser, Name, Menge, Häkchen, Löschen) – passt das
/// nicht, meldet Flutter einen RenderFlex-Overflow und die Zeile ist im
/// Release nur ein gelb-schwarzer Balken. Deshalb hier festgenagelt.
///
/// ACHTUNG bei der Breiten-Wahl: Im Test rendert Flutter mit einer
/// Platzhalter-Schrift, in der JEDES Zeichen ein Quadrat der Schriftgröße ist –
/// „Artikel hinzufügen" misst hier ~256 px statt ~120 px. Ein Überlauf, der nur
/// an Text hängt, sagt also nichts über die echte App. Aussagekräftig ist
/// dagegen die Artikelzeile: sie besteht aus Symbolen fester Pixelgröße plus
/// dem Namensfeld, das den Rest bekommt.
void main() {
  Widget wrap(Widget child, double width) => MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: SingleChildScrollView(child: child),
            ),
          ),
        ),
      );

  const data = '['
      '{"name":"Zwiebeln"},'
      '{"name":"Äpfel","qty":3},'
      '{"name":"Butter","done":true}'
      ']';

  testWidgets('schmales Sticky-Fenster: keine Überläufe', (tester) async {
    await tester.pumpWidget(wrap(
      ShoppingListView(initialData: data, onChanged: (_) {}),
      260,
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Anfasser für jeden AKTIVEN Artikel (erledigte lassen sich nicht ziehen).
    expect(find.byIcon(Icons.drag_indicator), findsNWidgets(2));
    expect(find.byIcon(Icons.sort_by_alpha), findsOneWidget);
    // Für den Artikelnamen muss trotz Anfasser noch brauchbar Platz bleiben.
    expect(tester.getSize(find.byType(TextField).first).width,
        greaterThan(60.0));
  });

  group('Touch (Android)', () {
    setUp(() => ShoppingListViewState.debugForceDesktop = false);
    tearDown(() => ShoppingListViewState.debugForceDesktop = null);

    testWidgets('Anfasser hat KEINEN Tooltip', (tester) async {
      // Flutter loest Tooltips auf Touch per LANGEM DRUCK aus. Ein Tooltip am
      // Anfasser gewann damit gegen den Drag-Listener: statt zu ziehen kam nur
      // die Sprechblase "Verschieben", die wie ein toter Knopf wirkte (war real
      // ein Bug in 1.31.2).
      await tester.pumpWidget(wrap(
        ShoppingListView(initialData: data, onChanged: (_) {}),
        400,
      ));
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.byIcon(Icons.drag_indicator).first,
          matching: find.byType(Tooltip),
        ),
        findsNothing,
      );
    });

    testWidgets('langer Druck zieht die Zeile direkt', (tester) async {
      String? emitted;
      await tester.pumpWidget(wrap(
        ShoppingListView(initialData: data, onChanged: (j) => emitted = j),
        400,
      ));
      await tester.pumpAndSettle();

      final handles = find.byIcon(Icons.drag_indicator);
      final from = tester.getCenter(handles.at(0));
      final to = tester.getCenter(handles.at(1));

      final gesture = await tester.startGesture(from);
      // Erst nach der Long-Press-Verzoegerung greift der Drag-Listener.
      await tester.pump(kLongPressTimeout + kPressTimeout);
      // In Schritten ziehen: der MultiDrag-Erkenner braucht Bewegung, die
      // ueber mehrere Frames ankommt.
      await gesture.moveBy(Offset(0, (to.dy - from.dy) / 2));
      await tester.pump(kPressTimeout);
      await gesture.moveBy(Offset(0, (to.dy - from.dy) / 2 + 20));
      await tester.pump(kPressTimeout);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(emitted, isNotNull,
          reason: 'Ziehen hat keine Aenderung gemeldet - Geste kam nicht an');
      expect(emitted!.indexOf('Äpfel') < emitted!.indexOf('Zwiebeln'), isTrue,
          reason: 'Zwiebeln sollte hinter Äpfel liegen, war: $emitted');
    });
  });

  // Vorschläge beim Tippen (1.43.0): erledigte Artikel, die zum Text passen.
  group('Vorschläge aus „Erledigt"', () {
    tearDown(() => ShoppingListViewState.debugForceDesktop = null);

    const list = '['
        '{"name":"Zwiebeln"},'
        '{"name":"Milch","qty":2,"done":true},'
        '{"name":"Milchreis","done":true},'
        '{"name":"Butter","done":true}'
        ']';

    Future<String Function()> open(WidgetTester tester,
        {required bool desktop, String data = list, double width = 360}) async {
      ShoppingListViewState.debugForceDesktop = desktop;
      final key = GlobalKey<ShoppingListViewState>();
      var emitted = '';
      await tester.pumpWidget(wrap(
        ShoppingListView(
            key: key, initialData: data, onChanged: (j) => emitted = j),
        width,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      return () {
        expect(emitted, key.currentState!.currentJson,
            reason: 'letzter Stand wurde nicht gemeldet');
        return emitted;
      };
    }

    Finder chip(String text) => find.descendant(
        of: find.byType(TextFieldTapRegion), matching: find.text(text));

    testWidgets('Antippen holt den Artikel samt Menge nach oben',
        (tester) async {
      final json = await open(tester, desktop: false);
      expect(chip('Milch ×2'), findsNothing);

      await tester.enterText(find.byType(TextField).last, 'mi');
      await tester.pumpAndSettle();
      expect(chip('Milch ×2'), findsOneWidget);
      expect(chip('Milchreis'), findsOneWidget);
      expect(chip('Butter'), findsNothing);

      await tester.tap(chip('Milch ×2'));
      await tester.pumpAndSettle();
      expect(
          json(),
          '[{"name":"Zwiebeln"},{"name":"Milchreis","done":true},'
          '{"name":"Butter","done":true},{"name":"Milch","qty":2}]');
      expect(chip('Milchreis'), findsNothing);
      // Tastatur bleibt offen, man kann gleich weitertippen.
      final field = tester.widget<TextField>(find.byType(TextField).last);
      expect(field.controller!.text, 'Milch');
      expect(field.focusNode!.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('Mausklick am PC kommt an', (tester) async {
      final json = await open(tester, desktop: true, width: 300);
      await tester.enterText(find.byType(TextField).last, 'but');
      await tester.pumpAndSettle();
      await tester.tap(chip('Butter'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(json(), endsWith('{"name":"Butter"}]'));
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('PC: Pfeiltaste und Enter übernehmen, Esc schließt',
        (tester) async {
      final json = await open(tester, desktop: true);
      final field = find.byType(TextField).last;
      await tester.enterText(field, 'mi');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(chip('Milchreis'), findsNothing);

      await tester.enterText(field, 'mil');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(json(), endsWith('{"name":"Milchreis"}]'));
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('Enter ohne Auswahl legt wie bisher die nächste Zeile an',
        (tester) async {
      final json = await open(tester, desktop: true);
      final before = find.byType(TextField).evaluate().length;
      await tester.enterText(find.byType(TextField).last, 'Mil');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(before + 1));
      expect(json(), contains('{"name":"Mil"}'));
      expect(json(), contains('{"name":"Milch","qty":2,"done":true}'));
      expect(chip('Milchreis'), findsNothing);
    });

    testWidgets('nur beim Tippen, nicht beim Hineinklicken', (tester) async {
      await open(tester,
          desktop: false,
          data: '[{"name":"Milch"},{"name":"Milchreis","done":true}]');
      await tester.tap(find.byType(TextField).first);
      await tester.pumpAndSettle();
      expect(chip('Milchreis'), findsNothing);
      // Tippen zeigt sie, Verlassen des Feldes blendet sie aus.
      await tester.enterText(find.byType(TextField).first, 'Milchr');
      await tester.pumpAndSettle();
      expect(chip('Milchreis'), findsOneWidget);
      await tester.tap(find.byType(TextField).last);
      await tester.pumpAndSettle();
      expect(chip('Milchreis'), findsNothing);
    });

    for (final (lage, size, keyboard) in [
      ('hoch', const Size(1080, 2340), 900.0),
      ('quer', const Size(2340, 1080), 600.0),
    ]) {
    testWidgets('Handy $lage: Vorschläge und Feld über der Tastatur',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3.0;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.reset);
      final many = '[${[
        for (var i = 0; i < 14; i++) '{"name":"Artikel $i"}',
        '{"name":"Milch","done":true}',
        '{"name":"Milchreis","done":true}',
        '{"name":"Milchschokolade","done":true}',
        '{"name":"Buttermilch","done":true}',
      ].join(',')}]';
      ShoppingListViewState.debugForceDesktop = false;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(),
          body: SingleChildScrollView(
            child: ShoppingListView(initialData: many, onChanged: (_) {}),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final field = find.byType(TextField).last;
      await tester.showKeyboard(field);
      await tester.enterText(field, 'milch');
      await tester.pumpAndSettle();
      // Quer reicht der Platz nur für die erste Reihe.
      expect(
          tester
              .getRect(chip(lage == 'quer' ? 'Milch' : 'Buttermilch'))
              .bottom,
          lessThanOrEqualTo((size.height - keyboard) / 3));
      expect(tester.getRect(field).top, greaterThanOrEqualTo(kToolbarHeight));
    });
    }
  });

  testWidgets('Sortier-Knopf erscheint erst ab zwei Artikeln', (tester) async {
    await tester.pumpWidget(wrap(
      ShoppingListView(initialData: '[{"name":"Milch"}]', onChanged: (_) {}),
      400,
    ));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.sort_by_alpha), findsNothing);
  });

  testWidgets('Sortieren ordnet die Liste und meldet den neuen Stand',
      (tester) async {
    String? emitted;
    await tester.pumpWidget(wrap(
      ShoppingListView(initialData: data, onChanged: (j) => emitted = j),
      400,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.sort_by_alpha));
    await tester.pumpAndSettle();

    // A–Z, Umlaut beim Grundbuchstaben: Äpfel, Butter, Zwiebeln.
    expect(emitted, isNotNull);
    expect(
      emitted!.indexOf('Äpfel') < emitted!.indexOf('Butter') &&
          emitted!.indexOf('Butter') < emitted!.indexOf('Zwiebeln'),
      isTrue,
      reason: 'Erwartete Reihenfolge A–Z, war: $emitted',
    );

    // Zweiter Druck dreht auf Z–A.
    await tester.tap(find.byIcon(Icons.sort_by_alpha));
    await tester.pumpAndSettle();
    expect(
      emitted!.indexOf('Zwiebeln') < emitted!.indexOf('Äpfel'),
      isTrue,
      reason: 'Erwartete Reihenfolge Z–A, war: $emitted',
    );
  });
}
