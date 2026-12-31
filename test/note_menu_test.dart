import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/autopool_editor_screen.dart';
import 'package:notizblock/screens/home_screen.dart';
import 'package:notizblock/screens/note_editor_screen.dart';
import 'package:notizblock/screens/settings_screen.dart';
import 'package:notizblock/screens/shopping_list_editor_screen.dart';
import 'package:notizblock/screens/sticky_note_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/widgets/find_bar.dart';
import 'package:notizblock/widgets/note_card.dart';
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

/// Aufgeräumtes ⋮-Menü mit Untermenü (1.48.0). Andi: „das Menü gehört
/// aufgeräumt. vielleicht kann man da ein paar punkte noch in ein Untermenü
/// geben und ein bisschen ordnen.“
///
/// Bilder zum Ansehen: Umgebungsvariable MENU_BILDER = Zielordner.
void main() {
  final tmp = Directory.systemTemp.createTempSync('nb_menu_');
  PathProviderPlatform.instance = _TempPaths(tmp.path);

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    for (final ch in ['window_manager', 'home_widget']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (_) async => null);
    }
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
    final dir = Platform.environment['MENU_BILDER'];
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

  final windows = TargetPlatformVariant.only(TargetPlatform.windows);

  /// Beschriftungen des offenen Menüs von oben nach unten.
  List<String> entries(WidgetTester tester) => [
        for (final tile in tester.widgetList<ListTile>(find.descendant(
            of: find.byWidgetPredicate(
                (w) => w is BottomSheet || w is PopupMenuItem),
            matching: find.byType(ListTile))))
          (tile.title! as Text).data!,
      ];

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await settle(tester);
  }

  Future<void> choose(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await settle(tester);
    await tester.tap(find.text(text));
    await settle(tester);
  }

  const edit = ['Anheften', 'Als Widget anheften', 'Farbe', 'In Ordner verschieben'];
  const more = [
    'Weitere Optionen',
    'Drucken',
    'Frühere Versionen',
    'Archivieren',
    'Archiv & Wiederherstellen',
  ];

  testWidgets('Textnotiz: Reihenfolge, Untermenü und zurück', (tester) async {
    final note = Note(title: 'Obst', content: 'Birne');
    await start(tester, NoteEditorScreen(note: note), notes: [note]);
    await open(tester);
    expect(entries(tester),
        ['Suchen', ...edit, 'Weitere Optionen', 'Einstellungen', 'Löschen']);
    await picture(tester, 'editor');

    await choose(tester, 'Weitere Optionen');
    expect(entries(tester), more);
    expect(find.textContaining('Erstellt:'), findsOneWidget);
    await picture(tester, 'editor_mehr');
    await tester.tap(find.text('Weitere Optionen'));
    await settle(tester);
    expect(entries(tester).first, 'Suchen');

    await choose(tester, 'Einstellungen');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await finish(tester);
  }, variant: windows);

  testWidgets('neue Notiz: nichts, was es noch nicht gibt', (tester) async {
    await start(tester, const NoteEditorScreen());
    await open(tester);
    expect(entries(tester), [
      'Suchen',
      'Anheften',
      'Farbe',
      'In Ordner verschieben',
      'Weitere Optionen',
      'Einstellungen',
    ]);
    await choose(tester, 'Weitere Optionen');
    expect(entries(tester),
        ['Weitere Optionen', 'Drucken', 'Archiv & Wiederherstellen']);
    expect(find.textContaining('Erstellt:'), findsNothing);
    await finish(tester);
  }, variant: windows);

  for (final type in ['shopping', 'autopool']) {
    testWidgets('$type: gleich geordnet, ohne Suchen', (tester) async {
      final note = Note(title: 'Liste', content: '', type: type);
      await start(
          tester,
          type == 'shopping'
              ? ShoppingListEditorScreen(note: note)
              : AutopoolEditorScreen(note: note),
          notes: [note]);
      await open(tester);
      expect(entries(tester),
          [...edit, 'Weitere Optionen', 'Einstellungen', 'Löschen']);
      await choose(tester, 'Weitere Optionen');
      expect(entries(tester), more);
      // Einträge arbeiten nach dem Schließen weiter.
      await choose(tester, 'Drucken');
      expect(find.text('.pdf'), findsOneWidget);
      await finish(tester);
    }, variant: windows);
  }

  testWidgets('Notizzettel: Suchen im Menü, Untermenü', (tester) async {
    final note = Note(title: 'Obst', content: 'Birne');
    await start(tester, StickyNoteScreen(noteId: note.id),
        notes: [note], size: const Size(320, 500));
    await open(tester);
    expect(entries(tester), [
      'Suchen',
      'Anheften',
      'Widget lösen',
      'Farbe',
      'In Ordner verschieben',
      'Weitere Optionen',
      'Einstellungen',
      'Löschen',
    ]);
    await picture(tester, 'zettel');
    await choose(tester, 'Weitere Optionen');
    expect(entries(tester), [
      'Weitere Optionen',
      'Drucken',
      'Frühere Versionen',
      'Archivieren',
      'Hauptmenü öffnen',
    ]);
    await picture(tester, 'zettel_mehr');
    await tester.tap(find.text('Weitere Optionen'));
    await settle(tester);
    await choose(tester, 'Suchen');
    final field = tester.widget<TextField>(find.descendant(
        of: find.byType(FindBar), matching: find.byType(TextField)));
    expect(field.focusNode!.hasFocus, isTrue);
    await finish(tester);
  }, variant: windows);

  testWidgets('Übersicht: Rechtsklick und langes Drücken gleich geordnet',
      (tester) async {
    final note = Note(title: 'Obst', content: 'Birne');
    final provider = await start(tester, const HomeScreen(), notes: [note]);
    await tester.runAsync(provider.loadNotes);
    await settle(tester);

    Future<void> rightClick() async {
      await tester.tap(find.byType(NoteCard), buttons: kSecondaryButton);
      await settle(tester);
    }

    await rightClick();
    expect(entries(tester), [
      ...edit,
      'Auswählen',
      'Weitere Optionen',
      'Löschen',
    ]);
    await picture(tester, 'rechtsklick');
    await tester.tap(find.text('Weitere Optionen'));
    await settle(tester);
    expect(entries(tester), more.sublist(1));
    await picture(tester, 'rechtsklick_mehr');
    await tester.tap(find.text('Drucken'));
    await settle(tester);
    expect(find.text('.pdf'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    await rightClick();
    await tester.tap(find.text('Anheften'));
    await settle(tester);
    expect(provider.getNoteById(note.id)!.isPinned, isTrue);

    await tester.longPress(find.byType(NoteCard));
    await settle(tester);
    expect(entries(tester), [
      'Loslassen',
      'Als Sticky Note öffnen',
      'Farbe',
      'In Ordner verschieben',
      'Auswählen',
      'Weitere Optionen',
      'Löschen',
    ]);
    await choose(tester, 'Weitere Optionen');
    await choose(tester, 'Archivieren');
    expect(provider.getNoteById(note.id)?.isArchived ?? true, isTrue);
    expect(find.byType(NoteCard), findsNothing);
    await finish(tester);
  }, variant: windows);

  for (final (name, scaler) in [
    ('1,5-fach', const TextScaler.linear(maxTextScale)),
    ('Android 14 bei 200 %', const _Android14()),
  ]) {
    testWidgets('Handy 360 dp, $name', (tester) async {
      final note = Note(title: 'Obst', content: 'Birne');
      await start(tester, NoteEditorScreen(note: note),
          notes: [note],
          size: const Size(360, 780),
          scaler: scaler,
          brightness: Brightness.dark);
      final file = name.replaceAll(RegExp('[^A-Za-z0-9]'), '');
      await open(tester);
      await picture(tester, 'handy_$file');
      await choose(tester, 'Weitere Optionen');
      await picture(tester, 'handy_mehr_$file');
      expect(tester.takeException(), isNull);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
