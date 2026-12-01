import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/models/text_format.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/note_editor_screen.dart';
import 'package:notizblock/screens/read_only_note_screen.dart';
import 'package:notizblock/screens/sticky_note_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/widgets/format_bar.dart';
import 'package:notizblock/widgets/formatted_text_controller.dart';
import 'package:path_provider/path_provider.dart';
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

const bold = CharStyle(bold: true);
const red = CharStyle(color: 0xFFD32F2F);
const plain = CharStyle.plain;

/// Stile als lesbare Kurzform: je Zeichen „.“ normal, „b“ fett, „r“ rot,
/// „?“ etwas anderes.
String marks(List<CharStyle> styles) => styles
    .map((s) => s == plain
        ? '.'
        : s == bold
            ? 'b'
            : s == red
                ? 'r'
                : '?')
    .join();

/// Stile aus der Kurzform (siehe [marks]).
List<CharStyle> fromMarks(String m) =>
    m.split('').map((c) => c == 'b' ? bold : (c == 'r' ? red : plain)).toList();

/// Textformatierung (1.36.0, Testfunktion): Speichern, Mitführen beim Tippen
/// und beim Abgleich mit älteren App-Versionen, Editor, Notizzettel, Ansicht.
void main() {
  group('Speicherformat', () {
    test('ohne Formatierung bleibt das Feld leer', () {
      expect(TextFormat.encode('Hallo', fromMarks('.....')), '');
      expect(TextFormat.load('Hallo', ''), fromMarks('.....'));
    });

    test('hin und zurück', () {
      const text = 'Hallo Welt';
      final styles = [
        ...fromMarks('bbbbb'),
        plain,
        const CharStyle(
            italic: true, underline: true, color: 0xFF1565C0, size: 2),
        ...fromMarks('rrr'),
      ];
      final data = TextFormat.encode(text, styles);
      expect(TextFormat.isFormatData(data), isTrue);
      expect(TextFormat.textOf(data), text);
      expect(TextFormat.load(text, data), styles);
      // Kompakt: Läufe, nicht ein Eintrag je Zeichen.
      expect((jsonDecode(data)['runs'] as List).length, 4);
    });

    test('fremde oder kaputte Daten ergeben normalen Text', () {
      // Autopool-/Einkaufslisten-JSON, Unsinn, abgeschnittene Läufe.
      for (final data in [
        '{"columns":[],"rows":[]}',
        'kein json',
        '{"fmt":1,"text":"Hallo","runs":[{"n":2,"b":1}]}',
      ]) {
        final styles = TextFormat.load('Hallo', data);
        expect(styles.length, 5, reason: data);
      }
      expect(
          marks(TextFormat.load(
              'Hallo', '{"fmt":1,"text":"Hallo","runs":[{"n":2,"b":1}]}')),
          'bb...');
    });
  });

  group('Formatierung folgt dem Text', () {
    test('Tippen erbt den Stil davor', () {
      final out =
          TextFormat.realign('ab cd', fromMarks('bb...'), 'abX cd');
      expect(marks(out), 'bbb...');
    });

    test('Einfügen ganz am Anfang erbt den Stil danach', () {
      final out = TextFormat.realign('ab', fromMarks('bb'), 'Xab');
      expect(marks(out), 'bbb');
    });

    test('Ersetzen übernimmt den Stil des ersetzten Textes', () {
      final out =
          TextFormat.realign('aa bb cc', fromMarks('...rr...'), 'aa X cc');
      expect(marks(out), '...r...');
    });

    test('Löschen nimmt die Stile mit', () {
      final out =
          TextFormat.realign('aa bb cc', fromMarks('bb.rr...'), 'aa cc');
      expect(marks(out), 'bb...');
    });

    test('vorgewählter Stil gilt für eingefügten Text', () {
      final out = TextFormat.realign('ab', fromMarks('..'), 'aXb',
          insertStyle: bold);
      expect(marks(out), '.b.');
    });

    test('Abgleich mit älterer Version: Änderungen oben UND unten', () {
      // Die alte Version kennt die Formatierung nicht und ändert die erste und
      // die letzte Zeile. Die fette Zeile dazwischen muss fett bleiben – ein
      // einfacher Anfang/Ende-Vergleich würde sie mit überschreiben.
      const oldText = 'eins\nFETT\nzwei\ndrei';
      final oldStyles = fromMarks('.....bbbb.........');
      const newText = 'EINS!\nFETT\nzwei\ndrei und mehr';
      final out = TextFormat.realign(oldText, oldStyles, newText);
      expect(out.length, newText.length);
      final fett = newText.indexOf('FETT');
      expect(marks(out.sublist(fett, fett + 4)), 'bbbb');
      expect(marks(out.sublist(0, 5)), '.....');
    });

    test('gespeicherter Text weicht ab → beim Laden angepasst', () {
      final data = TextFormat.encode('Hallo Welt', fromMarks('.....,rrrr'
          .replaceAll(',', '.')));
      final styles = TextFormat.load('Hallo schöne Welt', data);
      expect(marks(styles), '.............rrrr');
    });
  });

  group('Überschrift (1.37.0)', () {
    test('Überschrift und Text getrennt gespeichert', () {
      final data = TextFormat.encodeNote(
        text: 'Hallo',
        styles: fromMarks('.....'),
        title: 'Titel',
        titleStyles: fromMarks('rrr..'),
      );
      expect(TextFormat.titleOf(data), 'Titel');
      expect(marks(TextFormat.loadTitle('Titel', data)), 'rrr..');
      expect(marks(TextFormat.load('Hallo', data)), '.....');
      // Ohne formatierte Überschrift bleibt sie draußen (wie 1.36.0).
      final ohne = TextFormat.encodeNote(
          text: 'Hallo',
          styles: fromMarks('bb...'),
          title: 'Titel',
          titleStyles: fromMarks('.....'));
      expect(ohne.contains('titleRuns'), isFalse);
      expect(marks(TextFormat.loadTitle('Titel', ohne)), '.....');
    });

    test('geänderte Überschrift wird angepasst', () {
      final data = TextFormat.encodeNote(
          text: '',
          styles: const [],
          title: 'Einkauf',
          titleStyles: fromMarks('rrrrrrr'));
      expect(marks(TextFormat.loadTitle('Einkauf heute', data)),
          'rrrrrrrrrrrrr');
    });

    test('Überschrift-Controller liest seinen Teil', () {
      final data = TextFormat.encodeNote(
          text: 'ab',
          styles: fromMarks('bb'),
          title: 'T',
          titleStyles: fromMarks('r'));
      final title =
          FormattedTextController(text: 'T', formatData: data, isTitle: true);
      final content = FormattedTextController(text: 'ab', formatData: data);
      expect(marks(title.styles), 'r');
      expect(marks(content.styles), 'bb');
      expect(FormattedTextController.noteFormatData(title, content), data);
    });

    test('notes.json fürs Android-Widget passt immer zum Text', () {
      // Eine ältere Version hat Text und Überschrift geändert.
      final stale = TextFormat.encodeNote(
          text: 'Hallo Welt',
          styles: fromMarks('bbbbb.....'),
          title: 'Ti',
          titleStyles: fromMarks('rr'));
      final note = Note(
          title: 'Tipp', content: 'Hallo schöne Welt', autopoolData: stale);
      final json = DatabaseService.widgetJson(note);
      final data = json['autopoolData'] as String;
      expect(TextFormat.textOf(data), 'Hallo schöne Welt');
      expect(TextFormat.titleOf(data), 'Tipp');
      expect(marks(TextFormat.load('Hallo schöne Welt', data)),
          'bbbbb............');
      // Andere Notiztypen bleiben unangetastet.
      const shopping = '{"items":[]}';
      final s = Note(
          title: 'E', content: '', type: 'shopping', autopoolData: shopping);
      expect(DatabaseService.widgetJson(s)['autopoolData'], shopping);
    });
  });

  group('Controller', () {
    test('Markierung fett machen und wieder normal', () {
      final c = FormattedTextController(text: 'Hallo Welt');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
      expect(c.currentStyle.bold, isFalse);
      c.toggleBold();
      expect(marks(c.styles), 'bbbbb.....');
      expect(c.currentStyle.bold, isTrue);
      // Teilweise fett → erst alles fett, dann alles normal.
      c.selection = const TextSelection(baseOffset: 3, extentOffset: 8);
      c.toggleBold();
      expect(marks(c.styles), 'bbbbbbbb..');
      c.toggleBold();
      expect(marks(c.styles), 'bbb.......');
    });

    test('ohne Markierung gilt die Wahl für das nächste Tippen', () {
      final c = FormattedTextController(text: 'ab');
      c.selection = const TextSelection.collapsed(offset: 1);
      c.toggleBold();
      expect(c.currentStyle.bold, isTrue);
      expect(c.hasFormatting, isFalse); // noch nichts getippt
      c.value = const TextEditingValue(
          text: 'aXYb', selection: TextSelection.collapsed(offset: 3));
      expect(marks(c.styles), '.bb.');
      // Schreibmarke woanders hin → Vorwahl verworfen.
      c.selection = const TextSelection.collapsed(offset: 4);
      expect(c.currentStyle.bold, isFalse);
    });

    test('Farbe, Größe, entfernen und Speicherwert', () {
      final c = FormattedTextController(text: 'Hallo');
      expect(c.formatData, '');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
      c.setColor(0xFFD32F2F);
      c.setSize(FormatSize.large);
      expect(c.hasSizes, isTrue);
      expect(c.currentStyle.color, 0xFFD32F2F);
      final data = c.formatData;
      expect(TextFormat.load('Hallo', data).first.size, FormatSize.large);
      c.clearFormatting();
      expect(c.hasFormatting, isFalse);
      expect(c.formatData, '');
      // Laden aus gespeicherten Daten.
      final c2 = FormattedTextController(text: 'Hallo', formatData: data);
      expect(c2.hasSizes, isTrue);
    });

    test('Anzeige: Größe relativ zur Feldschrift', () {
      final c = FormattedTextController(text: 'ab');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 1);
      c.setSize(FormatSize.huge);
      c.toggleBold();
      final span = TextFormat.spans(c.text, c.styles, 20);
      final first = span.first as TextSpan;
      expect(first.text, 'a');
      expect(first.style!.fontSize, closeTo(34, 0.01));
      expect(first.style!.fontWeight, FontWeight.bold);
      expect((span[1] as TextSpan).style, isNull);
    });
  });

  testWidgets('Desktop: Klick auf die Leiste lässt Fokus und Markierung',
      (tester) async {
    // Am Desktop nimmt ein Klick außerhalb dem Textfeld den Fokus – die
    // Leiste muss als „drinnen“ zählen (TextFieldTapRegion).
    final controller = FormattedTextController(text: 'Hallo Welt');
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: SettingsProvider.supportedLocales,
      locale: const Locale('de'),
      home: Scaffold(
        body: Column(children: [
          Expanded(
            child: TextField(
                controller: controller, focusNode: focus, maxLines: null),
          ),
          FormatBar(
              controller: controller,
              background: Colors.white,
              foreground: Colors.black),
        ]),
      ),
    ));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    controller.selection = const TextSelection(baseOffset: 6, extentOffset: 10);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.format_bold));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    expect(controller.selection,
        const TextSelection(baseOffset: 6, extentOffset: 10));
    expect(marks(controller.styles), '......bbbb');
    // Farbe über die zweite Zeile, Fokus bleibt auch dabei.
    await tester.tap(find.byIcon(Icons.format_color_text));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Desktop: Strg+B im Editor', (tester) async {
    // Temp-Pfade setzt die Gruppe „In der App“ schon beim Einlesen der Tests.
    SharedPreferences.setMockInitialValues({});
    for (final ch in ['window_manager', 'home_widget']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (_) async => null);
    }
    final note = Note(title: 'T', content: 'Hallo Welt');
    final settings = SettingsProvider();
    await tester.runAsync(() async {
      await DatabaseService.instance.insertOrUpdateNotes([note]);
      await settings.loadSettings();
      await settings.setTextFormatting(true);
    });
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => NotesProvider()),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: SettingsProvider.supportedLocales,
        home: NoteEditorScreen(note: note),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    final field = find.byType(TextField).last;
    final controller =
        tester.widget<TextField>(field).controller! as FormattedTextController;
    await tester.tap(field);
    await tester.pump();
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(marks(controller.styles), 'bbbbb.....');
    expect(controller.text, 'Hallo Welt'); // kein Zeichen getippt
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 11));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  group('In der App', () {
    final tmp = Directory.systemTemp.createTempSync('nb_format_');
    PathProviderPlatform.instance = _TempPaths(tmp.path);

    setUpAll(() {
      SharedPreferences.setMockInitialValues({});
      for (final ch in ['window_manager', 'home_widget']) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(MethodChannel(ch), (_) async => null);
      }
    });

    Future<void> settle(WidgetTester tester, {int rounds = 6}) async {
      for (var i = 0; i < rounds; i++) {
        await tester.runAsync(
            () => Future.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<Note?> fromDb(WidgetTester tester, String id) async =>
        (await tester
            .runAsync<Note?>(() => DatabaseService.instance.getNoteById(id)));

    Widget app(Widget home, SettingsProvider settings) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider(create: (_) => NotesProvider()),
          ],
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: SettingsProvider.supportedLocales,
            home: home,
          ),
        );

    testWidgets('Editor: Leiste nur mit Einstellung, fett wird gespeichert',
        (tester) async {
      final note = Note(title: 'T', content: 'Hallo Welt');
      final settings = SettingsProvider();
      await tester.runAsync(() async {
        expect((await getApplicationSupportDirectory()).path, tmp.path);
        await DatabaseService.instance.insertOrUpdateNotes([note]);
        await settings.loadSettings();
        await settings.setTextFormatting(false);
      });

      await tester.pumpWidget(app(NoteEditorScreen(note: note), settings));
      await settle(tester);
      expect(find.byType(FormatBar), findsNothing);

      await tester.runAsync(() => settings.setTextFormatting(true));
      await tester.pump();
      expect(find.byType(FormatBar), findsOneWidget);

      // „Hallo“ markieren und fett machen.
      final field = tester.widget<TextField>(find.byType(TextField).last);
      final controller = field.controller! as FormattedTextController;
      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      controller.selection =
          const TextSelection(baseOffset: 0, extentOffset: 5);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.format_bold));
      await tester.pump();
      expect(marks(controller.styles), 'bbbbb.....');
      // Fokus bleibt im Textfeld (Klick auf die Leiste zählt als drinnen).
      expect(field.focusNode!.hasFocus, isTrue);

      // Entprelltes Speichern abwarten.
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      final saved = await fromDb(tester, note.id);
      expect(saved!.content, 'Hallo Welt');
      expect(marks(TextFormat.load(saved.content, saved.autopoolData)),
          'bbbbb.....');

      // Rückgängig nimmt die Formatierung zurück.
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      expect(controller.hasFormatting, isFalse);
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      expect((await fromDb(tester, note.id))!.autopoolData, '');

      await tester.pumpWidget(const SizedBox());
      // sqflite legt für Abfragen aus der Testzeit einen 10-s-Zeitwächter an.
      await tester.pump(const Duration(seconds: 11));
    });

    testWidgets('Editor fasst die Struktur anderer Notiztypen nie an',
        (tester) async {
      const json = '{"items":[{"text":"Milch","qty":"1","done":false}]}';
      final note = Note(
          title: 'Einkauf',
          content: 'Milch',
          type: 'shopping',
          autopoolData: json);
      final settings = SettingsProvider();
      await tester.runAsync(() async {
        await DatabaseService.instance.insertOrUpdateNotes([note]);
        await settings.loadSettings();
        await settings.setTextFormatting(true);
      });
      await tester.pumpWidget(app(NoteEditorScreen(note: note), settings));
      await settle(tester);
      expect(find.byType(FormatBar), findsNothing);
      await tester.enterText(find.byType(TextField).last, 'Milch und Brot');
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      expect((await fromDb(tester, note.id))!.autopoolData, json);
      await tester.pumpWidget(const SizedBox());
      // sqflite legt für Abfragen aus der Testzeit einen 10-s-Zeitwächter an.
      await tester.pump(const Duration(seconds: 11));
    });

    testWidgets('Notizzettel zeigt die Formatierung und führt sie mit',
        (tester) async {
      tester.view.physicalSize = const Size(320, 340);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      const text = 'Hallo Welt';
      final note = Note(
          title: '',
          content: text,
          autopoolData: TextFormat.encode(text, fromMarks('bbbbb.....')));
      await tester.runAsync(
          () => DatabaseService.instance.insertOrUpdateNotes([note]));
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: SettingsProvider.supportedLocales,
        home: StickyNoteScreen(noteId: note.id),
      ));
      await settle(tester);
      final controller = tester
          .widget<TextField>(find.byType(TextField))
          .controller! as FormattedTextController;
      expect(marks(controller.styles), 'bbbbb.....');

      // Am Notizzettel tippen: Wort einfügen, Formatierung rückt mit, das
      // Eingefügte erbt den Stil davor (hier normal).
      await tester.enterText(find.byType(TextField), 'Hallo liebe Welt');
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      final saved = await fromDb(tester, note.id);
      expect(saved!.content, 'Hallo liebe Welt');
      expect(marks(TextFormat.load(saved.content, saved.autopoolData)),
          'bbbbb...........');
      // Der Text der Formatierung ist mitgewandert (kein Abgleich nötig).
      expect(TextFormat.textOf(saved.autopoolData), 'Hallo liebe Welt');

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Editor: Leiste wirkt auf die Überschrift, Fett gesperrt',
        (tester) async {
      final note = Note(title: 'Einkauf', content: 'Brot');
      final settings = SettingsProvider();
      await tester.runAsync(() async {
        await DatabaseService.instance.insertOrUpdateNotes([note]);
        await settings.loadSettings();
        await settings.setTextFormatting(true);
      });
      await tester.pumpWidget(app(NoteEditorScreen(note: note), settings));
      await settle(tester);
      final titleField = find.byType(TextField).first;
      final title = tester.widget<TextField>(titleField).controller!
          as FormattedTextController;
      await tester.tap(titleField);
      await tester.pump();
      title.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
      await tester.pump();
      // Fett ist bei der Überschrift gesperrt.
      final bold = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.format_bold));
      expect(bold.onPressed, isNull);
      await tester.tap(find.byIcon(Icons.format_italic));
      await tester.tap(find.byIcon(Icons.format_color_text));
      await tester.pump();
      await tester.tap(find.byType(InkResponse).at(1)); // erste Farbe: Rot
      await tester.pump();
      expect(title.styles.first.italic, isTrue);
      expect(title.styles.first.color, FormatColors.all.first);
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      final saved = await fromDb(tester, note.id);
      expect(TextFormat.loadTitle(saved!.title, saved.autopoolData).first,
          const CharStyle(italic: true, color: 0xFFD32F2F));
      expect(TextFormat.load(saved.content, saved.autopoolData),
          fromMarks('....'));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 11));
    });

    testWidgets('Notizzettel: Leiste im aktiven Fenster, Überschrift bleibt',
        (tester) async {
      tester.view.physicalSize = const Size(320, 340);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      // Fenster meldet sich als aktiv.
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          (call) async => call.method == 'isFocused' ? true : null);
      addTearDown(() => messenger.setMockMethodCallHandler(
          const MethodChannel('window_manager'), (_) async => null));
      final settings = SettingsProvider();
      await tester.runAsync(() async {
        await settings.loadSettings();
        await settings.setTextFormatting(true);
      });
      const text = 'Hallo Welt';
      final note = Note(
          title: 'Plan',
          content: text,
          autopoolData: TextFormat.encodeNote(
              text: text,
              styles: fromMarks('..........'),
              title: 'Plan',
              titleStyles: fromMarks('rrrr')));
      await tester.runAsync(
          () => DatabaseService.instance.insertOrUpdateNotes([note]));
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: SettingsProvider.supportedLocales,
        home: StickyNoteScreen(noteId: note.id),
      ));
      await settle(tester);
      expect(find.byType(FormatBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      final field = find.byType(TextField);
      final controller =
          tester.widget<TextField>(field).controller! as FormattedTextController;
      await tester.tap(field);
      await tester.pump();
      controller.selection =
          const TextSelection(baseOffset: 6, extentOffset: 10);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.format_bold));
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      final saved = await fromDb(tester, note.id);
      expect(marks(TextFormat.load(saved!.content, saved.autopoolData)),
          '......bbbb');
      // Die Überschrift-Formatierung (im Notizzettel unsichtbar) bleibt.
      expect(marks(TextFormat.loadTitle(saved.title, saved.autopoolData)),
          'rrrr');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 11));
    });

    testWidgets('Nur-Lesen-Ansicht zeigt die Formatierung', (tester) async {
      const text = 'Hallo Welt';
      final note = Note(
          title: '',
          content: text,
          autopoolData: TextFormat.encode(text, fromMarks('rrrrr.....')));
      final settings = SettingsProvider();
      await tester.pumpWidget(app(ReadOnlyNoteScreen(note: note), settings));
      await tester.pump();
      final rich = tester.widget<SelectableText>(find.byType(SelectableText));
      final first = rich.textSpan!.children!.first as TextSpan;
      expect(first.text, 'Hallo');
      expect(first.style!.color, const Color(0xFFD32F2F));
    });
  });
}
