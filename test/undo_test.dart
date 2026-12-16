import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/note_editor_screen.dart';
import 'package:notizblock/screens/sticky_note_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/utils/edit_history.dart';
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

/// Rückgängig/Wiederholen und Klick unter den Text (1.40.2).
///
/// Andi am PC: „wenn ich in das Notizenfeld irgendwo unten hin klicke dann
/// komm ich nicht rein“ und „bei dem Zurückbutton … schaut so aus als würde
/// das mit der Sicherung kollidieren … der Button oben sollte einfach das
/// letzte Wort retour machen, am besten sollte da relativ viel retour möglich
/// sein“.
void main() {
  final lf = String.fromCharCode(10);

  // Text Zeichen für Zeichen tippen (wie an der Tastatur).
  List<String> typed(String text, {String start = ''}) => [
        for (var i = 1; i <= text.length; i++) start + text.substring(0, i),
      ];

  // Tippen in den Verlauf eintragen, wie es die Bildschirme tun.
  void feed(EditHistory<String> h, Iterable<String> states) {
    for (final s in states) {
      h.changed(s, kind: classifyEdit(h.last, s));
    }
  }

  // Alle Rückgängig-Schritte bis zum Anfang.
  List<String> undoAll(EditHistory<String> h, String current) {
    final out = <String>[];
    var cur = current;
    for (var t = h.undo(cur); t != null; t = h.undo(cur)) {
      out.add(t);
      cur = t;
    }
    return out;
  }

  group('Einordnung der Änderung', () {
    test('Wortende, Tippen, Löschen, Sonstiges', () {
      expect(classifyEdit('Hallo', 'Hallo '), EditKind.wordEnd);
      expect(classifyEdit('Hallo', 'Hallo$lf'), EditKind.wordEnd);
      expect(classifyEdit('Hallo ', 'Hallo  '), EditKind.typed);
      expect(classifyEdit('', ' '), EditKind.typed);
      expect(classifyEdit('Hal', 'Hall'), EditKind.typed);
      expect(classifyEdit('Hlo', 'Hallo'), EditKind.other);
      expect(classifyEdit('Hallo', 'Hall'), EditKind.deleted);
      expect(classifyEdit('Hallo', 'allo'), EditKind.deleted);
      expect(classifyEdit('ab', 'abxyz'), EditKind.other); // Einfügen
      expect(classifyEdit('abc', 'xbc'), EditKind.other); // ersetzt
      expect(classifyEdit('Wort Welt', 'Wort  Welt'), EditKind.typed);
      // Mitten im Text: Leerzeichen nach einem Wort beendet es auch.
      expect(classifyEdit('einszwei', 'eins zwei'), EditKind.wordEnd);
    });

    test('Schreibmarke an der geänderten Stelle', () {
      const none = TextSelection.collapsed(offset: -1);
      expect(caretAfterChange('Hallo Welt foo', 'Hallo Welt ', none).baseOffset,
          11);
      expect(caretAfterChange('Hallo', 'Hallo Welt', none).baseOffset, 10);
      expect(caretAfterChange('eins drei', 'eins zwei drei', none).baseOffset,
          10);
      expect(caretAfterChange('ab', 'ab', const TextSelection.collapsed(offset: 1)),
          const TextSelection.collapsed(offset: 1));
      expect(caretAfterChange('ab', 'ab', none).baseOffset, 0);
    });
  });

  group('EditHistory', () {
    test('ein Wort je Schritt, ganz zurück und wieder vor', () {
      final h = EditHistory('');
      feed(h, typed('eins zwei drei'));
      expect(undoAll(h, 'eins zwei drei'), ['eins zwei ', 'eins ', '']);
      expect(h.redo(), 'eins ');
      expect(h.redo(), 'eins zwei ');
      expect(h.redo(), 'eins zwei drei');
      expect(h.redo(), isNull);
    });

    test('Löschen ist ein Schritt bis zum nächsten Tippen', () {
      final h = EditHistory('');
      feed(h, typed('Hallo Welt'));
      feed(h, ['Hallo Wel', 'Hallo We']); // zweimal Rücktaste
      feed(h, typed('lt!', start: 'Hallo We'));
      expect(undoAll(h, 'Hallo Welt!'), ['Hallo We', 'Hallo Welt', 'Hallo ', '']);
    });

    test('Einfügen und Formatieren sind eigene Schritte', () {
      final h = EditHistory('');
      feed(h, typed('ab'));
      feed(h, ['abxyz']); // eingefügt
      feed(h, typed('c', start: 'abxyz'));
      expect(undoAll(h, 'abxyzc'), ['abxyz', 'ab', '']);
    });

    test('Pause beendet den Schritt, neue Eingabe leert Wiederholen', () {
      final h = EditHistory('');
      feed(h, typed('Hal'));
      h.commit();
      feed(h, typed('lo', start: 'Hal'));
      expect(h.undo('Hallo'), 'Hal');
      expect(h.canRedo, isTrue);
      feed(h, ['Halt']);
      expect(h.canRedo, isFalse);
      expect(undoAll(h, 'Halt'), ['Hal', '']);
    });

    test('nur Schreibmarke bewegt: Wiederholen bleibt', () {
      final h = EditHistory('');
      feed(h, typed('eins zwei'));
      expect(h.undo('eins zwei'), 'eins ');
      h.changed('eins '); // gleicher Stand (Listener meldet auch Bewegungen)
      expect(h.canRedo, isTrue);
    });

    test('viele Schritte, ältester fällt bei der Grenze weg', () {
      final words = List.generate(1200, (i) => 'w$i ').join();
      final h = EditHistory('');
      feed(h, typed(words));
      expect(h.undoSteps, 1000);
      final small = EditHistory('', maxSteps: 3);
      feed(small, typed('a b c d e '));
      expect(undoAll(small, 'a b c d e '), ['a b c d ', 'a b c ', 'a b ']);
      final sized = EditHistory('', maxSize: 10, sizeOf: (s) => s.length);
      feed(sized, typed('aaa bbb ccc ddd '));
      // Mehr als 10 Zeichen passen nicht – der letzte Stand bleibt immer.
      expect(sized.undoSteps, 1);
    });

    test('Fremdänderung: Verlauf beginnt neu', () {
      final h = EditHistory('');
      feed(h, typed('eins zwei'));
      h.reset('vom Handy');
      expect(h.canUndo('vom Handy'), isFalse);
      expect(h.canRedo, isFalse);
    });
  });

  group('In der App', () {
    final tmp = Directory.systemTemp.createTempSync('nb_undo_');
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

    Future<void> type(WidgetTester tester, String text,
        {String start = ''}) async {
      for (final s in typed(text, start: start)) {
        tester.testTextInput.enterText(s);
        await tester.pump();
      }
    }

    Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key,
        {bool shift = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    Future<void> pumpEditor(WidgetTester tester, Note note) async {
      final settings = SettingsProvider();
      await tester.runAsync(() async {
        await DatabaseService.instance.insertOrUpdateNotes([note]);
        await settings.loadSettings();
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
      await settle(tester);
    }

    Future<void> finish(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      // sqflite legt für Abfragen aus der Testzeit einen 10-s-Zeitwächter an.
      await tester.pump(const Duration(seconds: 11));
    }

    testWidgets(
        'Editor: Rückgängig Wort für Wort, Speichern und Neuladen '
        'überschreiben es nicht', (tester) async {
      final note = Note(title: 'T', content: '');
      await pumpEditor(tester, note);
      final field = find.byType(TextField).last;
      final textField = tester.widget<TextField>(field);
      final controller = textField.controller!;
      await tester.tap(field);
      await tester.pump();
      await type(tester, 'Hallo Welt foo');

      // Gespeichert wird nach einer Sekunde Pause.
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      expect((await fromDb(tester, note.id))!.content, 'Hallo Welt foo');

      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      final afterUndo = controller.text;
      // Der Knopf lässt dem Feld den Fokus, die Marke steht am Wortende.
      expect(textField.focusNode!.hasFocus, isTrue);

      // Wie früher nach dem Klick: Feld ohne Fokus, und der Provider meldet
      // sich (Abgleich/Neuladen), bevor das Speichern des Rückgängig dran ist.
      // Bis 1.40.1 schrieb der Editor dabei den alten Stand zurück.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      final notes = Provider.of<NotesProvider>(tester.element(field),
          listen: false);
      await tester.runAsync(() => notes.loadNotes(silent: true));
      await tester.pump();
      expect(controller.text, afterUndo,
          reason: 'Neuladen darf Rückgängig nicht überschreiben');
      expect(afterUndo, 'Hallo Welt ');
      expect(controller.selection, const TextSelection.collapsed(offset: 11));

      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      expect((await fromDb(tester, note.id))!.content, 'Hallo Welt ');
      // Auch nach dem Speichern bleibt der Verlauf ganz.
      await tester.runAsync(() => notes.loadNotes(silent: true));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      expect(controller.text, 'Hallo ');
      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      expect(controller.text, '');
      await tester.tap(find.byIcon(Icons.redo));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.redo));
      await tester.pump();
      expect(controller.text, 'Hallo Welt ');
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      expect((await fromDb(tester, note.id))!.content, 'Hallo Welt ');
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Editor: Strg+Z / Strg+Y gehen über denselben Verlauf',
        (tester) async {
      final note = Note(title: 'T', content: '');
      await pumpEditor(tester, note);
      final field = find.byType(TextField).last;
      final controller = tester.widget<TextField>(field).controller!;
      await tester.tap(field);
      await tester.pump();
      await type(tester, 'eins zwei drei');
      await ctrl(tester, LogicalKeyboardKey.keyZ);
      expect(controller.text, 'eins zwei ');
      await ctrl(tester, LogicalKeyboardKey.keyZ);
      expect(controller.text, 'eins ');
      await ctrl(tester, LogicalKeyboardKey.keyY);
      expect(controller.text, 'eins zwei ');
      await ctrl(tester, LogicalKeyboardKey.keyZ);
      await ctrl(tester, LogicalKeyboardKey.keyZ, shift: true);
      expect(controller.text, 'eins zwei ');
      // Der Knopf kennt dieselben Schritte.
      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      expect(controller.text, 'eins ');
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Editor: Klick weit unter den Text führt hinein',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final note = Note(title: 'T', content: 'Kurz');
      await pumpEditor(tester, note);
      final field = find.byType(TextField).last;
      final textField = tester.widget<TextField>(field);
      expect(textField.focusNode!.hasFocus, isFalse);
      // Das Feld reicht bis an den unteren Rand der Seite (16 px Rand).
      expect(tester.getRect(field).bottom, closeTo(884, 1));
      await tester.tapAt(const Offset(500, 860), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(textField.focusNode!.hasFocus, isTrue);
      final sel = textField.controller!.selection;
      expect(sel.isCollapsed, isTrue);
      expect(sel.baseOffset, 4); // Ende der letzten Zeile
      // Langer Text: das Feld wächst mit, die Seite scrollt wie bisher.
      tester.testTextInput.enterText(List.filled(80, 'Zeile').join(lf));
      await tester.pump();
      expect(tester.getSize(field).height, greaterThan(900));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 1100));
      await settle(tester);
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Notizzettel: Rückgängig Wort für Wort, Marke an der Stelle',
        (tester) async {
      tester.view.physicalSize = const Size(320, 340);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final settings = SettingsProvider();
      await tester.runAsync(() => settings.loadSettings());
      final note = Note(title: 'Zettel', content: '');
      await tester.runAsync(
          () => DatabaseService.instance.insertOrUpdateNotes([note]));
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: SettingsProvider.supportedLocales,
        home: StickyNoteScreen(noteId: note.id),
      ));
      await settle(tester);
      final field = find.byType(TextField);
      final textField = tester.widget<TextField>(field);
      final controller = textField.controller!;
      await tester.tap(field);
      await tester.pump();
      await type(tester, 'Hallo Welt foo');
      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      expect(controller.text, 'Hallo Welt ');
      expect(controller.selection, const TextSelection.collapsed(offset: 11));
      expect(textField.focusNode!.hasFocus, isTrue);
      await tester.tap(find.byIcon(Icons.undo));
      await tester.pump();
      expect(controller.text, 'Hallo ');
      await ctrl(tester, LogicalKeyboardKey.keyY);
      expect(controller.text, 'Hallo Welt ');
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      expect((await fromDb(tester, note.id))!.content, 'Hallo Welt ');
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });
}
