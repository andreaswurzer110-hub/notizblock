import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/autopool.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/models/shopping_list.dart';
import 'package:notizblock/models/text_format.dart';
import 'package:notizblock/providers/note_tabs_controller.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/autopool_editor_screen.dart';
import 'package:notizblock/screens/home_screen.dart';
import 'package:notizblock/screens/note_editor_screen.dart';
import 'package:notizblock/screens/shopping_list_editor_screen.dart';
import 'package:notizblock/screens/sticky_note_screen.dart';
import 'package:notizblock/screens/tabs_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/widgets/autopool_table.dart';
import 'package:notizblock/widgets/find_bar.dart';
import 'package:notizblock/widgets/formatted_text_controller.dart';
import 'package:notizblock/widgets/note_card.dart';
import 'package:notizblock/widgets/shopping_list_view.dart';
import 'package:notizblock/widgets/text_scale.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TempPaths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TempPaths(this.dir);
  final String dir;
  @override
  Future<String?> getApplicationSupportPath() async => dir;
  @override
  Future<String?> getApplicationDocumentsPath() async => dir;
  @override
  Future<String?> getTemporaryPath() async => dir;
}

/// Nachgebaute Android-14-Kurve: kleine Schrift wächst stärker als große.
class _Android14 extends TextScaler {
  const _Android14();
  @override
  double scale(double fontSize) =>
      fontSize * (2.0 - ((fontSize - 12) / 48).clamp(0.0, 1.0));
  @override
  double get textScaleFactor => 2.0;
}

/// Suche mit Strg+F (1.47.0). Andi: „mir fehlt beim Notizblock aw noch
/// strg+f für suchen“.
///
/// Bilder zum Ansehen: Umgebungsvariable FIND_BILDER = Zielordner.
void main() {
  final tmp = Directory.systemTemp.createTempSync('nb_find_');
  PathProviderPlatform.instance = _TempPaths(tmp.path);

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    for (final ch in ['window_manager', 'home_widget']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (_) async => null);
    }
  });

  group('Treffer im Text', () {
    FormattedTextController search(String text, String query) =>
        FormattedTextController(text: text)..setFind(query);

    List<String> hits(FormattedTextController c) =>
        [for (final m in c.findMatches) m.textInside(c.text)];

    test('Groß-/Kleinschreibung egal, Sonderzeichen wörtlich', () {
      expect(hits(search('Milch, milch, BUTTERMILCH', 'milch')),
          ['Milch', 'milch', 'MILCH']);
      expect(hits(search('Öl und öl', 'ÖL')), ['Öl', 'öl']);
      expect(hits(search('a.b axb', 'a.b')), ['a.b']);
      expect(hits(search('Text', '')), isEmpty);
      // İ wird klein zu zwei Zeichen – die Stellen dürfen nicht verrutschen.
      expect(hits(search('İİ Plan', 'plan')), ['Plan']);
      const signs = r'^$*+?.()[]{}|\/-_#&~!"%=<>@:;, ';
      for (final sign in signs.split('')) {
        expect(hits(search('x${sign}y', sign)), [sign], reason: sign);
      }
      expect(hits(search('ja 😀 nein', '😀')), ['😀']);
    });

    test('Textänderung sucht neu, Text und Schreibmarke bleiben', () {
      final c = search('eins zwei eins', 'eins');
      final before = c.value;
      c.setFind('zwei', current: 0);
      expect(c.value, before);
      expect(hits(c), ['zwei']);
      c.text = 'zwei zwei zwei';
      expect(hits(c), hasLength(3));
    });

    test('Farben gehen auf keiner Notizfarbe unter', () {
      double distance(Color a, Color b) =>
          (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs();
      for (final hex in NoteColors.all) {
        final note =
            Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
        final colors = FindColors.on(note);
        expect(distance(note, colors.match), greaterThan(0.35), reason: hex);
        expect(distance(note, colors.current), greaterThan(0.35), reason: hex);
      }
      // Auf der Standardfarbe orange (Blau sähe aus wie eine Markierung).
      expect(FindColors.on(const Color(0xFFFFFDE7)), FindColors.warm);
    });
  });

  Future<void> loadFonts(WidgetTester tester) async {
    final dir = '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    if (!File('$dir/roboto-regular.ttf').existsSync()) return;
    await tester.runAsync(() async {
      Future<ByteData> read(String f) async =>
          ByteData.sublistView(File('$dir/$f').readAsBytesSync());
      await (FontLoader('Roboto')
            ..addFont(read('roboto-regular.ttf'))
            ..addFont(read('roboto-medium.ttf'))
            ..addFont(read('roboto-bold.ttf')))
          .load();
      await (FontLoader('MaterialIcons')
            ..addFont(read('materialicons-regular.otf')))
          .load();
    });
  }

  final shot = GlobalKey();

  Future<void> picture(WidgetTester tester, String name) async {
    final dir = Platform.environment['FIND_BILDER'];
    if (dir == null) return;
    // Farbwechsel der Knöpfe zu Ende laufen lassen.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() async {
      final image = await (shot.currentContext!.findRenderObject()!
              as RenderRepaintBoundary)
          .toImage(pixelRatio: 1.5);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<NotesProvider> start(WidgetTester tester, Widget home,
      {List<Note> notes = const [],
      Size size = const Size(900, 600),
      TextScaler scaler = TextScaler.noScaling,
      Locale locale = const Locale('de'),
      Brightness brightness = Brightness.light}) async {
    await loadFonts(tester);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final settings = SettingsProvider();
    final provider = NotesProvider();
    await tester.runAsync(() async {
      for (final old in await DatabaseService.instance.getAllNotes()) {
        await DatabaseService.instance.deleteNote(old.id);
      }
      await DatabaseService.instance.insertOrUpdateNotes(notes);
      await settings.loadSettings();
      await provider.loadNotes();
    });
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(lazy: false, create: (_) => provider),
      ],
      child: RepaintBoundary(
        key: shot,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: SettingsProvider.supportedLocales,
          theme: ThemeData(
              useMaterial3: true, fontFamily: 'Roboto', brightness: brightness),
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c).copyWith(textScaler: scaler),
            child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: maxTextScale, child: child!),
          ),
          home: home,
        ),
      ),
    ));
    await settle(tester);
    return provider;
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 11));
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k,
      {bool ctrl = false, bool shift = false}) async {
    if (ctrl) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(k);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    if (ctrl) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  Future<void> ctrlF(WidgetTester tester) =>
      key(tester, LogicalKeyboardKey.keyF, ctrl: true);

  final bar = find.byType(FindBar);
  final query = find.descendant(of: bar, matching: find.byType(TextField));
  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(query, text);
    await tester.pump();
    await tester.pump();
  }

  TextField content(WidgetTester tester) => tester
      .widgetList<TextField>(find.byType(TextField))
      .lastWhere((f) => f.controller is FormattedTextController);

  final windows = TargetPlatformVariant.only(TargetPlatform.windows);

  final long = [
    for (var i = 1; i <= 120; i++)
      i == 5 || i == 60 || i == 110 ? 'Zeile $i mit Birne' : 'Zeile $i',
  ].join('\n');

  /// Der Treffer steht im sichtbaren Teil des Fensters (unter der Leiste).
  void expectVisible(WidgetTester tester, int offset) {
    final state = content(tester)
        .focusNode!
        .context!
        .findAncestorStateOfType<EditableTextState>()!;
    final render = state.renderEditable;
    final caret = MatrixUtils.transformRect(render.getTransformTo(null),
        render.getLocalRectForCaret(TextPosition(offset: offset)));
    expect(caret.top, greaterThanOrEqualTo(tester.getRect(bar).bottom - 1));
    expect(
        caret.bottom,
        lessThanOrEqualTo(
            tester.view.physicalSize.height / tester.view.devicePixelRatio));
  }

  testWidgets('Editor: ohne Klick Strg+F, springen, Esc markiert den Treffer',
      (tester) async {
    final note = Note(title: 'Obst mit Birne', content: long);
    await start(tester, NoteEditorScreen(note: note), notes: [note]);
    expect(bar, findsNothing);
    await ctrlF(tester);
    expect(bar, findsOneWidget);
    expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);

    await search(tester, 'birne');
    expect(find.text('1/4'), findsOneWidget); // Überschrift zuerst
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('2/4'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('3/4'), findsOneWidget);
    expectVisible(tester, long.indexOf('Birne', long.indexOf('Zeile 60')));
    await key(tester, LogicalKeyboardKey.f3);
    expect(find.text('4/4'), findsOneWidget);
    final last = long.lastIndexOf('Birne');
    expectVisible(tester, last);
    await picture(tester, 'editor');
    await key(tester, LogicalKeyboardKey.enter); // wieder von vorn
    expect(find.text('1/4'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter, shift: true);
    expect(find.text('4/4'), findsOneWidget);
    // Suchfeld behält bei allem den Fokus, auch beim Klick auf die Pfeile.
    await tester.tap(find.byTooltip('Vorheriger Treffer'));
    await tester.pump();
    expect(find.text('3/4'), findsOneWidget);
    await tester.tap(find.byTooltip('Nächster Treffer'));
    await tester.pump();
    expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);

    final scroll = tester
        .state<ScrollableState>(find
            .descendant(
                of: find.byKey(const ValueKey('noteScroll')),
                matching: find.byType(Scrollable))
            .first)
        .position;
    final before = scroll.pixels;
    expect(before, greaterThan(1000));
    await key(tester, LogicalKeyboardKey.escape);
    expect(bar, findsNothing);
    final field = content(tester);
    expect(field.focusNode!.hasFocus, isTrue);
    expect(field.controller!.selection,
        TextSelection(baseOffset: last, extentOffset: last + 5));
    expect((field.controller! as FormattedTextController).findMatches, isEmpty);
    // Die Seite springt beim Schließen nicht.
    expect((scroll.pixels - before).abs(), lessThan(80));
    await finish(tester);
  }, variant: windows);

  testWidgets('Editor: Suchen ändert die Notiz nicht', (tester) async {
    final note = Note(title: 'T', content: 'Birne und Apfel');
    await start(tester, NoteEditorScreen(note: note), notes: [note]);
    final saved = (await tester
        .runAsync(() => DatabaseService.instance.getNoteById(note.id)))!;
    await ctrlF(tester);
    await search(tester, 'apfel');
    await key(tester, LogicalKeyboardKey.keyZ, ctrl: true);
    expect(content(tester).controller!.text, 'Birne und Apfel');
    await key(tester, LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 1200));
    await settle(tester);
    final after = (await tester
        .runAsync(() => DatabaseService.instance.getNoteById(note.id)))!;
    expect(after.modifiedAt, saved.modifiedAt);
    expect(after.content, saved.content);
    await finish(tester);
  }, variant: windows);

  testWidgets('Editor: Strg+Z im Suchfeld gilt dem Suchbegriff',
      (tester) async {
    final note = Note(title: 'T', content: '');
    await start(tester, NoteEditorScreen(note: note), notes: [note]);
    content(tester).focusNode!.requestFocus();
    await tester.pump();
    for (final t in ['e', 'ei', 'ein', 'eins', 'eins ', 'eins z']) {
      tester.testTextInput.enterText(t);
      await tester.pump();
    }
    await ctrlF(tester);
    await search(tester, 'eins');
    await key(tester, LogicalKeyboardKey.keyZ, ctrl: true);
    expect(content(tester).controller!.text, 'eins z');
    await finish(tester);
  }, variant: windows);

  testWidgets('Editor: Markierung wird Suchbegriff, Text ändert sich mit',
      (tester) async {
    const text = 'Birne Apfel Birne Apfel Birne';
    final note = Note(title: 'T', content: text);
    await start(tester, NoteEditorScreen(note: note), notes: [note]);
    final field = content(tester);
    field.focusNode!.requestFocus();
    await tester.pump();
    field.controller!.selection =
        const TextSelection(baseOffset: 12, extentOffset: 17);
    await tester.pump();
    await ctrlF(tester);
    expect(tester.widget<TextField>(query).controller!.text, 'Birne');
    expect(find.text('2/3'), findsOneWidget);
    // Bei offener Leiste weiterschreiben: Zähler zieht nach, Esc lässt die
    // Schreibmarke, wo sie ist.
    field.focusNode!.requestFocus();
    await tester.pump();
    tester.testTextInput.enterText('Birne Apfel');
    await tester.pump();
    expect(find.text('1/1'), findsOneWidget);
    final caret = field.controller!.selection;
    await key(tester, LogicalKeyboardKey.escape);
    expect(field.controller!.selection, caret);
    // Kein Treffer.
    await ctrlF(tester);
    await search(tester, 'Kiwi');
    expect(find.text('0/0'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.enter);
    expect(tester.takeException(), isNull);
    await key(tester, LogicalKeyboardKey.escape);
    expect(field.focusNode!.hasFocus, isTrue);
    await tester.pump(const Duration(milliseconds: 1200));
    await settle(tester);
    await finish(tester);
  }, variant: windows);

  testWidgets('Editor dunkel mit formatiertem Text', (tester) async {
    const text = 'Birne rot, birne normal, noch eine Birne';
    final styles = [
      for (var i = 0; i < text.length; i++)
        i < 5 ? const CharStyle(bold: true, color: 0xFFE53935) : CharStyle.plain
    ];
    final note = Note(
        title: 'Birnen',
        content: text,
        color: NoteColors.amber,
        autopoolData: TextFormat.encode(text, styles));
    await start(tester, NoteEditorScreen(note: note),
        notes: [note], brightness: Brightness.dark);
    await ctrlF(tester);
    await search(tester, 'birne');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('2/4'), findsOneWidget);
    await picture(tester, 'editor_dunkel');
    await finish(tester);
  }, variant: windows);

  testWidgets('Dialog darüber: Strg+F sucht nicht dahinter', (tester) async {
    final note = Note(title: 'T', content: 'Birne');
    await start(tester, NoteEditorScreen(note: note), notes: [note]);
    showDialog<void>(
        context: tester.element(find.byType(FindShortcuts)),
        builder: (_) => const AlertDialog(content: Text('Frage')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await ctrlF(tester);
    expect(bar, findsNothing);
    await finish(tester);
  }, variant: windows);

  testWidgets('Übersicht: Strg+F öffnet die Suche, Esc beendet sie',
      (tester) async {
    final notes = [
      Note(title: 'Obst', content: 'Birne'),
      Note(title: 'Werkzeug', content: 'Hammer'),
    ];
    final provider = await start(tester, const HomeScreen(), notes: notes);
    // Wie in tabs_test: Das Laden aus dem ersten Bild hängt in der Testzeit.
    await tester.runAsync(() => provider.loadNotes());
    await settle(tester);
    expect(find.byType(NoteCard), findsNWidgets(2));
    await ctrlF(tester);
    final field = find.byType(TextField);
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    await tester.enterText(field, 'birne');
    await tester.pump();
    expect(find.byType(NoteCard), findsOneWidget);
    // Noch einmal: alter Begriff ist markiert und wird überschrieben.
    await ctrlF(tester);
    expect(tester.widget<TextField>(field).controller!.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5));
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.byType(TextField), findsNothing);
    expect(provider.searchQuery, '');
    expect(find.byType(NoteCard), findsNWidgets(2));
    await finish(tester);
  }, variant: windows);

  testWidgets('Tab-Modus: nur der sichtbare Tab sucht', (tester) async {
    final a = Note(title: 'A', content: 'Birne');
    final b = Note(title: 'B', content: 'Birne Birne');
    final tabs = NoteTabsController(
        store: TabSessionStore(
            directory: Directory.systemTemp.createTempSync('nb_find_tabs_')));
    final provider =
        await start(tester, TabsScreen(controller: tabs), notes: [a, b]);
    tabs.openNote(a);
    await tester.pump();
    tabs.openNote(b);
    await tester.pump();
    await tester.pump();
    await ctrlF(tester);
    expect(find.byType(FindBar, skipOffstage: false), findsOneWidget);
    await search(tester, 'birne');
    expect(find.text('1/2'), findsOneWidget);
    await picture(tester, 'tabs');
    // Übersicht: eigene Suche, die Leiste im Tab bleibt, wie sie ist.
    tabs.activate(null);
    await tester.pump();
    await tester.pump();
    await ctrlF(tester);
    await tester.enterText(find.byType(TextField), 'birne birne');
    await tester.pump();
    expect(provider.searchQuery, 'birne birne');
    await key(tester, LogicalKeyboardKey.escape);
    expect(provider.searchQuery, '');
    expect(find.byType(FindBar, skipOffstage: false), findsOneWidget);
    await finish(tester);
  }, variant: windows);

  // Einkaufsliste und Autopool: viele einzelne Felder (seit 1.49.0). Andi:
  // „warum kann bei der Einkaufsliste und beim Autopool nichts durchsuchen?“
  group('Listen', () {
    Note shopping() => Note(
          title: 'Milch und mehr',
          content: '',
          type: 'shopping',
          autopoolData: ShoppingListData([
            for (var i = 1; i <= 30; i++)
              ShoppingItem(i == 20 ? 'Hafermilch' : 'Artikel $i',
                  quantity: 1, done: false),
            for (var i = 1; i <= 30; i++)
              ShoppingItem(i == 30 ? 'Milchreis' : 'Fertig $i',
                  quantity: 1, done: true),
          ]).toJsonString(),
        );

    Note autopool() => Note(
          title: 'Geräte',
          content: '',
          type: 'autopool',
          autopoolData: AutopoolData([
            for (var i = 1; i <= 25; i++)
              AutopoolRow(
                  ['Notebook $i', 'Win 11', 'Linz', 'INV$i', 'SN-$i-X', '1.1.26'],
                  marked: i == 25, color: i == 25 ? '#FFCC80' : null),
          ]).toJsonString(),
        );

    /// Angesprungener Treffer: Text seines Felds und Platz im Fenster.
    (String, Rect) hit(WidgetTester tester) {
      for (final element in find.byType(RichText).evaluate()) {
        final rich = element.widget as RichText;
        var found = false;
        rich.text.visitChildren((span) {
          final color = span.style?.backgroundColor;
          found |= color == FindColors.warm.current ||
              color == FindColors.cool.current;
          return !found;
        });
        if (found) {
          return (
            rich.text.toPlainText(),
            tester.getRect(find.byWidget(rich))
          );
        }
      }
      for (final element in find.byType(EditableText).evaluate()) {
        final field = element.widget as EditableText;
        final span = field.controller.buildTextSpan(
            context: element, style: field.style, withComposing: false);
        var found = false;
        span.visitChildren((s) {
          final color = s.style?.backgroundColor;
          found |= color == FindColors.warm.current ||
              color == FindColors.cool.current;
          return !found;
        });
        if (found) {
          return (field.controller.text, tester.getRect(find.byWidget(field)));
        }
      }
      fail('kein angesprungener Treffer');
    }

    void expectHit(WidgetTester tester, String text) {
      final (shown, rect) = hit(tester);
      expect(shown, text);
      expect(rect.top, greaterThanOrEqualTo(tester.getRect(bar).bottom - 1));
      expect(
          rect.bottom,
          lessThanOrEqualTo(tester.view.physicalSize.height /
              tester.view.devicePixelRatio));
    }

    testWidgets('Einkaufsliste: Überschrift, Artikel, eingeklapptes Erledigt',
        (tester) async {
      final note = shopping();
      final provider = await start(
          tester, ShoppingListEditorScreen(note: note),
          notes: [note]);
      final before = provider.getNoteById(note.id)!.modifiedAt;
      final header = find.textContaining('Erledigt');
      await tester.ensureVisible(header);
      await settle(tester);
      await tester.tap(header);
      await settle(tester);
      expect(find.text('Milchreis'), findsNothing);

      await ctrlF(tester);
      await search(tester, 'milch');
      expect(find.text('1/3'), findsOneWidget);
      expectHit(tester, 'Milch und mehr');
      await key(tester, LogicalKeyboardKey.f3);
      await settle(tester);
      expectHit(tester, 'Hafermilch');
      await picture(tester, 'liste');
      await key(tester, LogicalKeyboardKey.f3);
      await settle(tester);
      expect(find.text('3/3'), findsOneWidget);
      expectHit(tester, 'Milchreis');
      await picture(tester, 'liste_erledigt');

      // Zurück zum Artikel, Esc: Treffer steht markiert im Feld.
      await key(tester, LogicalKeyboardKey.f3, shift: true);
      await key(tester, LogicalKeyboardKey.escape);
      await settle(tester);
      expect(bar, findsNothing);
      final item = tester
          .widgetList<TextField>(find.byType(TextField))
          .firstWhere((f) => f.controller!.text == 'Hafermilch');
      expect(item.focusNode!.hasFocus, isTrue);
      expect(item.controller!.selection.textInside('Hafermilch'), 'milch');

      // Nur gesucht: nichts gespeichert.
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      expect(provider.getNoteById(note.id)!.modifiedAt, before);
      await finish(tester);
    }, variant: windows);

    testWidgets('Einkaufsliste: abhaken und Abgleich bei offener Suche',
        (tester) async {
      final note = shopping();
      await start(tester, ShoppingListEditorScreen(note: note), notes: [note]);
      await ctrlF(tester);
      await search(tester, 'hafer');
      expect(find.text('1/1'), findsOneWidget);
      await settle(tester);
      // Abgehakt: Treffer bleibt, jetzt unter „Erledigt“.
      final row = find.ancestor(
          of: find.widgetWithText(TextField, 'Hafermilch'),
          matching: find.byType(Row));
      await tester.tap(
          find.descendant(of: row.first, matching: find.byType(Checkbox)));
      await settle(tester);
      expect(find.text('1/1'), findsOneWidget);
      expect(hit(tester).$1, 'Hafermilch');
      // Andere Liste vom Abgleich: neue Felder werden mit durchsucht.
      tester.state<ShoppingListViewState>(find.byType(ShoppingListView)).setData(
          ShoppingListData([
            ShoppingItem('Haferflocken', quantity: 1, done: false),
            ShoppingItem('Hafer', quantity: 1, done: false),
          ]).toJsonString());
      await settle(tester);
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await key(tester, LogicalKeyboardKey.escape);
      await finish(tester);
    }, variant: windows);

    testWidgets('Autopool: Zellen, gefärbte Zeile, Zeile löschen',
        (tester) async {
      final note = autopool();
      final provider = await start(tester, AutopoolEditorScreen(note: note),
          notes: [note], size: const Size(1000, 600));
      final before = provider.getNoteById(note.id)!.modifiedAt;
      await ctrlF(tester);
      await search(tester, 'sn-25');
      await settle(tester);
      expect(find.text('1/1'), findsOneWidget);
      expectHit(tester, 'SN-25-X');
      await picture(tester, 'autopool');
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      expect(provider.getNoteById(note.id)!.modifiedAt, before);

      await search(tester, 'linz');
      expect(find.text('1/25'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.f3, shift: true);
      await settle(tester);
      expect(find.text('25/25'), findsOneWidget);
      final table = tester.state<AutopoolTableState>(find.byType(AutopoolTable));
      table.setData(AutopoolData([
        AutopoolRow(['A', 'B', 'Linz', '', '', '']),
        AutopoolRow(['Linz', 'Wels']),
      ]).toJsonString());
      await settle(tester);
      expect(find.text('2/2'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.enter);
      await settle(tester);
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester);
    }, variant: windows);

    for (final (name, scaler) in [
      ('normal', TextScaler.noScaling),
      ('1,5-fach', const TextScaler.linear(maxTextScale)),
      ('Android 14 bei 200 %', const _Android14()),
    ]) {
      final file = name.replaceAll(RegExp('[^A-Za-z0-9]'), '');
      for (final (kind, make, term, last) in [
        ('liste', shopping, 'milch', 'Milchreis'),
        ('autopool', autopool, 'sn-2', 'SN-25-X'),
      ]) {
        testWidgets('$kind im Notizzettel, $name', (tester) async {
          final note = make();
          await start(tester, StickyNoteScreen(noteId: note.id),
              notes: [note], size: const Size(320, 340), scaler: scaler);
          await ctrlF(tester);
          await search(tester, term);
          await key(tester, LogicalKeyboardKey.enter, shift: true);
          await settle(tester);
          expectHit(tester, last);
          expect(tester.getRect(bar).right, lessThanOrEqualTo(320));
          await picture(tester, 'zettel_${kind}_$file');
          await key(tester, LogicalKeyboardKey.escape);
          expect(bar, findsNothing);
          expect(tester.takeException(), isNull);
          await finish(tester);
        }, variant: windows);

        testWidgets('$kind am Handy, $name', (tester) async {
          final note = make();
          await start(
              tester,
              kind == 'liste'
                  ? ShoppingListEditorScreen(note: note)
                  : AutopoolEditorScreen(note: note),
              notes: [note],
              size: const Size(360, 780),
              scaler: scaler,
              brightness: Brightness.dark);
          await tester.tap(find.byIcon(Icons.more_vert));
          await settle(tester);
          await tester.tap(find.text('Suchen'));
          await settle(tester);
          expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);
          await search(tester, term);
          await tester.tap(find.byTooltip('Vorheriger Treffer'));
          await settle(tester);
          expectHit(tester, last);
          await picture(tester, 'handy_${kind}_$file');
          await tester.binding.handlePopRoute();
          await settle(tester);
          expect(bar, findsNothing);
          expect(tester.testTextInput.isVisible, isFalse);
          expect(find.byType(Scaffold), findsOneWidget);
          expect(tester.takeException(), isNull);
          await finish(tester);
        }, variant: TargetPlatformVariant.only(TargetPlatform.android));
      }
    }
  });

  group('Handy', () {
    final android = TargetPlatformVariant.only(TargetPlatform.android);

    Future<void> openFromMenu(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await settle(tester);
      expect(find.text('Suchen'), findsOneWidget);
      expect(find.textContaining('+F'), findsNothing);
      await tester.tap(find.text('Suchen'));
      await settle(tester);
      expect(bar, findsOneWidget);
      expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    }

    for (final (name, scaler) in [
      ('normal', TextScaler.noScaling),
      ('1,5-fach', const TextScaler.linear(maxTextScale)),
      ('Android 14 bei 200 %', const _Android14()),
    ]) {
      testWidgets('⋮ → Suchen, Zurück schließt die Leiste ($name)',
          (tester) async {
        final note = Note(title: 'Obst', content: long);
        await start(tester, NoteEditorScreen(note: note),
            notes: [note], size: const Size(360, 780), scaler: scaler);
        await openFromMenu(tester);
        await search(tester, 'birne');
        expect(find.text('1/3'), findsOneWidget);
        await tester.tap(find.byTooltip('Nächster Treffer'));
        await settle(tester);
        // Eingabetaste der Bildschirmtastatur: weiter, Tastatur bleibt.
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await settle(tester);
        expect(find.text('3/3'), findsOneWidget);
        expect(tester.testTextInput.isVisible, isTrue);
        expectVisible(tester, long.lastIndexOf('Birne'));
        expect(tester.takeException(), isNull);
        expect(tester.getRect(bar).right, lessThanOrEqualTo(360));
        expect(tester.getSize(query).width, greaterThan(90));
        await picture(tester,
            'handy_${name.replaceAll(RegExp('[^A-Za-z0-9]'), '')}');

        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(bar, findsNothing);
        // Nur gelesen: Tastatur zu, Notiz weiter offen.
        expect(tester.testTextInput.isVisible, isFalse);
        expect(content(tester).focusNode!.hasFocus, isFalse);
        expect(find.byType(NoteEditorScreen), findsOneWidget);
        await finish(tester);
      }, variant: android);
    }

    testWidgets('beim Schreiben gesucht: danach steht der Treffer markiert',
        (tester) async {
      final note = Note(title: 'Obst', content: 'Apfel Birne');
      await start(tester, NoteEditorScreen(note: note),
          notes: [note], size: const Size(360, 780));
      content(tester).focusNode!.requestFocus();
      await tester.pump();
      await openFromMenu(tester);
      await search(tester, 'birne');
      await tester.tap(find.descendant(
          of: bar, matching: find.byIcon(Icons.close)));
      await settle(tester);
      expect(content(tester).focusNode!.hasFocus, isTrue);
      expect(content(tester).controller!.selection,
          const TextSelection(baseOffset: 6, extentOffset: 11));
      await finish(tester);
    }, variant: android);

    testWidgets('am PC steht Strg+F neben dem Menüpunkt', (tester) async {
      final note = Note(title: 'Obst', content: 'Birne');
      await start(tester, NoteEditorScreen(note: note), notes: [note]);
      await tester.tap(find.byIcon(Icons.more_vert));
      await settle(tester);
      expect(find.text('Strg+F'), findsOneWidget);
      await tester.tap(find.text('Suchen'));
      await settle(tester);
      expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);
      await finish(tester);
    }, variant: windows);
  });

  for (final (name, scaler) in [
    ('normal', TextScaler.noScaling),
    ('1,5-fach', const TextScaler.linear(maxTextScale)),
    ('Android 14 bei 200 %', const _Android14()),
  ]) {
    for (final locale in const [Locale('de'), Locale('ar')]) {
      testWidgets('Notizzettel ${locale.languageCode}, $name: suchen und passen',
          (tester) async {
        final note = Note(title: '', content: long);
        await start(tester, StickyNoteScreen(noteId: note.id),
            notes: [note],
            size: const Size(320, 340),
            scaler: scaler,
            locale: locale);
        await ctrlF(tester);
        await search(tester, 'birne');
        await key(tester, LogicalKeyboardKey.enter);
        await key(tester, LogicalKeyboardKey.enter);
        expect(find.text('3/3'), findsOneWidget);
        expectVisible(tester, long.lastIndexOf('Birne'));
        await picture(tester, 'zettel_${locale.languageCode}_'
            '${name.replaceAll(RegExp('[^A-Za-z0-9]'), '')}');
        // Viele Treffer: Knöpfe bleiben im Fenster, Suchfeld benutzbar.
        await search(tester, 'e');
        expect(tester.takeException(), isNull);
        final box = tester.getRect(bar);
        expect(box.left, greaterThanOrEqualTo(0));
        expect(box.right, lessThanOrEqualTo(320));
        for (final icon in [
          Icons.keyboard_arrow_up,
          Icons.keyboard_arrow_down,
          Icons.close
        ]) {
          final rect =
              tester.getRect(find.descendant(of: bar, matching: find.byIcon(icon)));
          expect(rect.left, greaterThanOrEqualTo(box.left));
          expect(rect.right, lessThanOrEqualTo(box.right));
        }
        expect(tester.getSize(query).width, greaterThan(90));
        await key(tester, LogicalKeyboardKey.escape);
        expect(bar, findsNothing);
        expect(content(tester).focusNode!.hasFocus, isTrue);
        await finish(tester);
      }, variant: windows);
    }
  }
}
