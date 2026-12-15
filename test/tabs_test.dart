import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/providers/note_tabs_controller.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/tabs_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/widgets/note_card.dart';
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

/// Tab-Modus (1.38.0, Windows/Linux): Notizen öffnen im Hauptfenster als
/// Tabs wie im Editor von Windows 11.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tab-Verwaltung', () {
    final a = Note(title: 'A', content: '');
    final b = Note(title: 'B', content: '');
    final c = Note(title: 'C', content: '');

    test('dieselbe Notiz nie in zwei Tabs', () {
      final tabs = NoteTabsController(store: TabSessionStore(
          directory: Directory.systemTemp.createTempSync('nb_tabs_')));
      tabs.openNote(a);
      tabs.openNote(b);
      tabs.openNote(a);
      expect(tabs.tabs.map((t) => t.noteId), [a.id, b.id]);
      expect(tabs.active!.noteId, a.id);
    });

    test('Schließen: rechter Nachbar, dann linker, zuletzt die Übersicht',
        () async {
      final tabs = NoteTabsController(store: TabSessionStore(
          directory: Directory.systemTemp.createTempSync('nb_tabs_')));
      tabs.openNote(a);
      tabs.openNote(b);
      tabs.openNote(c);
      tabs.activate(tabs.tabFor(b.id));
      await tabs.close(tabs.active!);
      expect(tabs.active!.noteId, c.id);
      await tabs.close(tabs.active!);
      expect(tabs.active!.noteId, a.id);
      await tabs.close(tabs.active!);
      expect(tabs.active, isNull);
      expect(tabs.tabs, isEmpty);
    });

    test('Strg+Tab läuft im Kreis über die Übersicht', () {
      final tabs = NoteTabsController(store: TabSessionStore(
          directory: Directory.systemTemp.createTempSync('nb_tabs_')));
      tabs.openNote(a);
      tabs.openNote(b);
      tabs.next();
      expect(tabs.active, isNull);
      tabs.next();
      expect(tabs.active!.noteId, a.id);
      tabs.previous();
      tabs.previous();
      expect(tabs.active!.noteId, b.id);
    });

    test('Notiz woanders archiviert: ihr Tab geht zu, der sichtbare bleibt',
        () {
      final tabs = NoteTabsController(store: TabSessionStore(
          directory: Directory.systemTemp.createTempSync('nb_tabs_')));
      tabs.openNote(a);
      tabs.openNote(b); // sichtbar
      tabs.notesChanged((id) => id == b.id ? b : null);
      expect(tabs.tabs.map((t) => t.noteId), [b.id]);
      tabs.notesChanged((_) => null);
      expect(tabs.tabs.map((t) => t.noteId), [b.id]);
    });

    test('offene Tabs sind beim nächsten Start wieder da', () async {
      final dir = Directory.systemTemp.createTempSync('nb_tabs_');
      final archived = Note(title: 'Weg', content: '', isArchived: true);
      final db = {a.id: a, b.id: b, archived.id: archived};
      final firstStore = TabSessionStore(directory: dir);
      final first = NoteTabsController(
          store: firstStore, loadNote: (id) async => db[id]);
      first.openNote(a);
      first.openNote(archived);
      first.openNote(b);
      first.openNote(c); // inzwischen gelöscht
      first.newNote(); // leer und ungespeichert – bleibt seit 1.38.1 trotzdem
      first.newNote('shopping');
      first.activate(first.tabFor(b.id));
      await firstStore.idle;

      final second = NoteTabsController(
          store: TabSessionStore(directory: dir),
          loadNote: (id) async => db[id]);
      await second.restore();
      expect(second.tabs.map((t) => t.noteId), [a.id, b.id, null, null]);
      expect(second.tabs.map((t) => t.type),
          ['text', 'text', 'text', 'shopping']);
      expect(second.active!.noteId, b.id);
      expect(second.active!.built, isTrue);
      expect(second.tabs.first.built, isFalse); // erst beim Anklicken gebaut
      // Beim Start lädt die Liste noch (leer) – deshalb nichts schließen.
      second.notesChanged((_) => null);
      expect(second.tabs, hasLength(4));
    });

    test('leerer neuer Tab bleibt über den Neustart, auch als sichtbarer',
        () async {
      // Andi (1.38.0 auf Zorin): „das Tab ohne einer Notiz war weg nach dem
      // Neustart“ – im Windows-Editor bleibt auch ein leerer Tab.
      final dir = Directory.systemTemp.createTempSync('nb_tabs_');
      final firstStore = TabSessionStore(directory: dir);
      final first = NoteTabsController(
          store: firstStore, loadNote: (id) async => id == a.id ? a : null);
      first.openNote(a);
      first.newNote();
      await firstStore.idle;

      final secondStore = TabSessionStore(directory: dir);
      final second = NoteTabsController(
          store: secondStore, loadNote: (id) async => id == a.id ? a : null);
      await second.restore();
      expect(second.tabs.map((t) => t.noteId), [a.id, null]);
      final fresh = second.active!;
      expect(fresh.noteId, isNull);
      expect(fresh.isFresh, isTrue); // Schreibmarke gleich im Text
      expect(fresh.built, isTrue);

      // Selbst geschlossen ist er weg – auch beim nächsten Start.
      await second.close(fresh);
      await secondStore.idle;
      final third = NoteTabsController(
          store: TabSessionStore(directory: dir),
          loadNote: (id) async => id == a.id ? a : null);
      await third.restore();
      expect(third.tabs.map((t) => t.noteId), [a.id]);
    });

    test('tabs.json von 1.38.0 (nur IDs, sichtbarer Tab als ID) geht weiter',
        () async {
      final dir = Directory.systemTemp.createTempSync('nb_tabs_');
      File('${dir.path}/${TabSessionStore.fileName}')
          .writeAsStringSync('{"tabs":["${a.id}","${b.id}"],"active":"${b.id}"}');
      final tabs = NoteTabsController(
          store: TabSessionStore(directory: dir),
          loadNote: (id) async => {a.id: a, b.id: b}[id]);
      await tabs.restore();
      expect(tabs.tabs.map((t) => t.noteId), [a.id, b.id]);
      expect(tabs.active!.noteId, b.id);
    });
  });

  group('Im Hauptfenster', () {
    final tmp = Directory.systemTemp.createTempSync('nb_tabs_app_');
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

    Future<NoteTabsController> start(
        WidgetTester tester, List<Note> notes) async {
      tester.view.physicalSize = const Size(1100, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final settings = SettingsProvider();
      await tester.runAsync(() async {
        await DatabaseService.instance.insertOrUpdateNotes(notes);
        await settings.loadSettings();
      });
      final tabs = NoteTabsController(
          store: TabSessionStore(
              directory: Directory.systemTemp.createTempSync('nb_tabs_')));
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(create: (_) => NotesProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: SettingsProvider.supportedLocales,
          home: TabsScreen(controller: tabs),
        ),
      ));
      // Liste in echter Zeit laden (das Laden aus dem ersten Bild heraus
      // wartet in der Testzeit auf die Datei-Zugriffe).
      final list = Provider.of<NotesProvider>(
          tester.element(find.byType(TabsScreen)),
          listen: false);
      await tester.runAsync(() => list.loadNotes());
      await settle(tester);
      return tabs;
    }

    Future<void> finish(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      // sqflite legt für Abfragen aus der Testzeit einen 10-s-Zeitwächter an.
      await tester.pump(const Duration(seconds: 11));
    }

    Finder card(Note note) => find.byWidgetPredicate(
        (w) => w is NoteCard && w.note.id == note.id);

    Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key,
        {bool shift = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    /// „+“ in der Tab-Leiste: Menü mit „Neu“ und „Öffnen“.
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Neue Notiz oder vorhandene öffnen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Öffnen'), findsOneWidget);
    }

    Future<void> menuClosed(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Öffnen'), findsNothing);
    }

    /// Überschrift steht im Tab in einer Zeile mit den Knöpfen (keine
    /// eigene Leiste darüber).
    void expectTitleBesideButtons(WidgetTester tester) {
      expect(find.byType(AppBar), findsNothing);
      final title = tester.getCenter(find.byType(TextField).first);
      final menu = tester.getCenter(find.byIcon(Icons.more_vert));
      expect((title.dy - menu.dy).abs(), lessThan(8));
      expect(title.dx, lessThan(menu.dx));
    }

    testWidgets('Übersicht öffnet Notizen als Tab, ohne Zurück-Pfeil',
        (tester) async {
      final plan = Note(title: 'Wochenplan', content: 'Montag');
      final tabs = await start(tester, [plan]);
      expect(find.text('Alle Notizen'), findsOneWidget);

      await tester.tap(card(plan));
      await tester.pump();
      expect(tabs.tabs.map((t) => t.noteId), [plan.id]);
      // Editor sichtbar, Liste versteckt, kein Zurück-Pfeil.
      expect(card(plan), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      expect(find.text('Wochenplan'), findsWidgets); // Reiter + Überschrift

      // Zurück zur Übersicht und dieselbe Notiz noch einmal: kein zweiter Tab.
      await tester.tap(find.text('Alle Notizen'));
      await tester.pump();
      expect(card(plan), findsOneWidget);
      await tester.tap(card(plan));
      await tester.pump();
      expect(tabs.tabs, hasLength(1));
      expect(tabs.active!.noteId, plan.id);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('„+“: gleich tippen, Name aus der ersten Zeile, Strg+W speichert',
        (tester) async {
      final tabs = await start(tester, []);
      await openMenu(tester);
      await tester.tap(find.text('Notiz').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final tab = tabs.active!;
      expect(tab.note, isNull);
      final field = find.byType(TextField).last;
      final editable = tester.widget<TextField>(field);
      expect(editable.focusNode!.hasFocus, isTrue,
          reason: 'Schreibmarke gleich im Text');

      await tester.enterText(field, 'Erste Zeile\nZweite');
      await tester.pump(const Duration(milliseconds: 1100));
      // Nach dem Anlegen prüft der Provider noch einige Dateien (Änderungszeit
      // der DB) – jede braucht eine Runde echter Zeit.
      await settle(tester, rounds: 20);
      expect(tab.note, isNotNull, reason: 'Tab kennt die gespeicherte Notiz');
      expect(find.text('Erste Zeile'), findsOneWidget); // Reitername
      // Derselbe Editor (nicht neu aufgebaut): Text und Feld bleiben.
      expect(tester.widget<TextField>(find.byType(TextField).last).controller,
          same(editable.controller));

      // Weitertippen und sofort Strg+W – nichts geht verloren.
      await tester.enterText(field, 'Erste Zeile\nZweite\nDritte');
      await tester.pump();
      await ctrl(tester, LogicalKeyboardKey.keyW);
      await settle(tester, rounds: 20);
      expect(tabs.tabs, isEmpty);
      expect(tabs.active, isNull);
      final saved = await fromDb(tester, tab.noteId!);
      expect(saved!.content, 'Erste Zeile\nZweite\nDritte');

      // Strg+T öffnet wieder einen neuen Tab, leer geschlossen bleibt nichts.
      await ctrl(tester, LogicalKeyboardKey.keyT);
      await tester.pump();
      expect(tabs.tabs, hasLength(1));
      await tester.tap(find.byTooltip('Tab schließen'));
      await settle(tester);
      expect(tabs.tabs, isEmpty);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('„+“ und Strg+O öffnen vorhandene Notizen als Tab',
        (tester) async {
      final a = Note(title: 'Gemeindeplan', content: 'Montag');
      final b = Note(title: 'Predigttitel', content: 'Psalm 23');
      final c = Note(
          title: 'Ganz neu', content: '', modifiedAt: DateTime(2030, 1, 2));
      final d = Note(
          title: 'Fast neu', content: '', modifiedAt: DateTime(2030, 1, 1));
      final tabs = await start(tester, [a, b, c, d]);

      // „+“ → Klick auf die Notiz.
      await openMenu(tester);
      await tester.tap(find.text('Gemeindeplan').last);
      await menuClosed(tester);
      expect(tabs.active!.noteId, a.id);
      expectTitleBesideButtons(tester);

      // Strg+O, suchen (auch im Text), Enter: Schreibmarke im neuen Tab.
      await ctrl(tester, LogicalKeyboardKey.keyO);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField).last, 'psalm');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await menuClosed(tester);
      expect(tabs.active!.noteId, b.id);
      expect(tabs.tabs, hasLength(2));
      expect(tabs.active!.focus.hasFocus, isTrue, reason: 'Fokus im Tab');

      // Schon offen: kein zweiter Tab, nur hin.
      await ctrl(tester, LogicalKeyboardKey.keyO);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField).last, 'gemeinde');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await menuClosed(tester);
      expect(tabs.active!.noteId, a.id);
      expect(tabs.tabs, hasLength(2));

      // ↓ ↓ Enter: zweite der zuletzt bearbeiteten.
      await ctrl(tester, LogicalKeyboardKey.keyO);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await menuClosed(tester);
      expect(tabs.active!.noteId, d.id);

      // Esc schließt, ohne etwas zu öffnen.
      await openMenu(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await menuClosed(tester);
      expect(tabs.tabs, hasLength(3));

      // Neue Einkaufsliste: auch dort die Überschrift neben den Knöpfen.
      await openMenu(tester);
      await tester.tap(find.text('Einkaufsliste').last);
      await menuClosed(tester);
      expect(tabs.active!.type, 'shopping');
      expect(tabs.tabs, hasLength(4));
      expectTitleBesideButtons(tester);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Strg+Tab: Getipptes landet immer im sichtbaren Tab',
        (tester) async {
      final a = Note(title: 'Erste', content: 'Text A');
      final b = Note(title: 'Zweite', content: 'Text B');
      final tabs = await start(tester, [a, b]);
      tabs.openNote(a);
      tabs.openNote(b);
      await tester.pump();
      await tester.pump();

      final fieldB = find.byType(TextField).last;
      await tester.tap(fieldB);
      await tester.pump();
      final focusB = tester.widget<TextField>(fieldB).focusNode!;
      expect(focusB.hasPrimaryFocus, isTrue);

      // B → Übersicht: B verliert den Fokus.
      await ctrl(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(tabs.active, isNull);
      expect(focusB.hasFocus, isFalse);
      // Strg+Umschalt+Tab: zurück zu B, Schreibmarke wieder dort.
      await ctrl(tester, LogicalKeyboardKey.tab, shift: true);
      await tester.pump();
      expect(tabs.active!.noteId, b.id);
      expect(focusB.hasPrimaryFocus, isTrue);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Archivieren aus der Übersicht schließt den Tab',
        (tester) async {
      final a = Note(title: 'Alt', content: 'weg damit');
      final tabs = await start(tester, [a]);
      await tester.tap(card(a));
      await tester.pump();
      await tester.tap(find.text('Alle Notizen'));
      await tester.pump();
      expect(tabs.tabs, hasLength(1));
      final notes =
          Provider.of<NotesProvider>(tester.element(card(a)), listen: false);
      await tester.runAsync(() => notes.archiveNote(a.id));
      await settle(tester);
      expect(tabs.tabs, isEmpty);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });
}
