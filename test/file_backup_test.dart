import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
// ignore: implementation_imports
import 'package:file_picker/src/platform/file_picker_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/settings_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/services/file_backup.dart';
import 'package:notizblock/widgets/text_scale.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Datei-Dialoge ohne Dialog: Speichern und Öffnen treffen [path].
class _FakePicker extends FilePickerPlatform with MockPlatformInterfaceMixin {
  _FakePicker(this.path);
  final String path;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async =>
      path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
    bool cancelUploadOnWindowBlur = true,
  }) async =>
      FilePickerResult(
          [PlatformFile(name: 'sicherung.json', size: 1, path: path)]);
}

class _Android14 extends TextScaler {
  const _Android14();
  @override
  double scale(double f) => f * (2.0 - ((f - 12) / 48).clamp(0.0, 1.0));
  @override
  double get textScaleFactor => 2.0;
}

/// Sicherung in eine Datei ohne Google Drive (1.44.0).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('nb_backup_');
  final file = File('${dir.path}/sicherung.json');
  final t1 = DateTime(2026, 5, 1, 10);
  final t2 = DateTime(2026, 6, 1, 10);

  Note note(String id, DateTime at, {String text = 'Text', String type = 'text',
          String data = '', bool archived = false, String folder = ''}) =>
      Note(id: id, title: 'T $id', content: text, createdAt: t1,
          modifiedAt: at, color: '#A1887F', isPinned: true,
          isArchived: archived, type: type, autopoolData: data, folder: folder);

  setUp(() async {
    for (final ch in ['plugins.flutter.io/path_provider', 'home_widget']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch),
              (_) async => ch == 'home_widget' ? null : dir.path);
    }
    SharedPreferences.setMockInitialValues({});
    FilePickerPlatform.instance = _FakePicker(file.path);
  });

  test('alle Felder überstehen Sichern und Einlesen', () {
    final list = [
      note('a', t1, text: 'Größe „ß“ 中文 😀\nZeile 2', data: '{"f":1}'),
      note('b', t2, type: 'shopping', data: '[{"name":"Milch","done":true}]',
          archived: true, folder: 'Einkauf'),
      note('c', t2, type: 'autopool', data: '[{"cells":["x"]}]'),
    ];
    final back =
        FileBackup.decode(utf8.encode(FileBackup.encode(list, ['Leer'])));
    expect([for (final n in back.notes) n.toJson()],
        [for (final n in list) n.toJson()]);
    expect(back.folders, ['Leer']);
  });

  test('fremde und beschädigte Dateien werden abgelehnt', () {
    final good = FileBackup.encode([note('a', t1)], []);
    for (final bad in [
      '',
      'kein json',
      '[]',
      '{"notes":[]}',
      good.substring(0, good.length - 20),
      good.replaceFirst('"title"', '"titel"'),
    ]) {
      expect(() => FileBackup.decode(utf8.encode(bad)), throwsFormatException,
          reason: bad);
    }
    expect(() => FileBackup.decode([0xff, 0xd8, 0xff]), throwsFormatException);
  });

  test('Fehlendes ergänzen, Älteres ersetzen, Neueres behalten', () {
    final p = FileBackup.plan(
      [note('neu', t1), note('alt', t2), note('gleich', t1), note('aelter', t1)],
      [note('alt', t1), note('gleich', t1), note('aelter', t2), note('x', t1)],
    );
    expect(p.added.map((n) => n.id), ['neu']);
    expect(p.updated.map((n) => n.id), ['alt']);
    expect(p.unchanged, 2);
  });

  test('neue Zeitstempel behalten die Reihenfolge', () {
    final now = DateTime(2026, 12, 27);
    final r = FileBackup.restamp([note('b', t2), note('a', t1)], now);
    expect(r.map((n) => n.id), ['a', 'b']);
    expect(r.first.modifiedAt, now);
    expect(r.last.modifiedAt.isAfter(now), isTrue);
  });

  group('mit Passwort', () {
    final plain = utf8.encode(FileBackup.encode([note('a', t1)], ['X']));

    test('verschlüsselt, mit richtigem Passwort lesbar', () async {
      final watch = Stopwatch()..start();
      final bytes = await FileBackup.build([note('a', t1, text: 'geheim')],
          ['X'], password: 'Größe 😀');
      debugPrint('Verschlüsseln: ${watch.elapsedMilliseconds} ms');
      final text = utf8.decode(bytes);
      for (final leak in ['geheim', 'T a', 'Größe']) {
        expect(text, isNot(contains(leak)));
      }
      final source = FileBackup.open(bytes);
      expect(source.data, isNull);
      final data = await source.decrypt('Größe 😀');
      expect(data.notes.single.content, 'geheim');
      expect(data.folders, ['X']);
      final out = Platform.environment['NB_KRYPTO'];
      if (out != null) File(out).writeAsBytesSync(bytes);
    });

    test('falsches Passwort und veränderte Datei schlagen fehl', () async {
      final bytes =
          await FileBackup.encryptBytes(plain, 'richtig', iterations: 10);
      await expectLater(
          FileBackup.open(bytes).decrypt('falsch'), throwsA(anything));
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final data = base64.decode(json['data'] as String);
      data[3] ^= 1;
      json['data'] = base64.encode(data);
      await expectLater(
          FileBackup.open(utf8.encode(jsonEncode(json))).decrypt('richtig'),
          throwsA(anything));
      json['iterations'] = 2000000000;
      expect(() => FileBackup.open(utf8.encode(jsonEncode(json))),
          throwsFormatException);
    });

    test('jede Datei hat eigenes Salz und eigene Nonce', () async {
      final a = jsonDecode(utf8.decode(
          await FileBackup.encryptBytes(plain, 'x', iterations: 10))) as Map;
      final b = jsonDecode(utf8.decode(
          await FileBackup.encryptBytes(plain, 'x', iterations: 10))) as Map;
      expect(a['salt'], isNot(b['salt']));
      expect(a['nonce'], isNot(b['nonce']));
    });
  });

  for (final synced in [false, true]) {
    test('sichern, löschen, einlesen (Drive-Abgleich: $synced)', () async {
      if (synced) {
        SharedPreferences.setMockInitialValues(
            {'last_sync_timestamp': DateTime.now().toIso8601String()});
      }
      final db = DatabaseService.instance;
      final before = DateTime.now();
      await db.insertOrUpdateNotes([
        note('weg', t1, folder: 'Privat'),
        note('archiv', t1, archived: true),
        note('bleibt', t1),
      ]);
      final provider = NotesProvider();
      // Der Provider lädt seine Ordner beim Anlegen im Hintergrund.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await provider.createFolder('Leer');
      expect(await FileBackup.save(await provider.buildFileBackup()), file.path);

      await provider.deleteFolder('Leer');
      expect(provider.folders, isNot(contains('Leer')));
      await db.deleteNote('weg');
      await db.deleteNote('archiv');
      await db.insertOrUpdateNotes([note('bleibt', t2, text: 'neuer')]);
      expect(await db.getPendingDeletions(), hasLength(2));

      final r = await provider.restoreFileBackup((await FileBackup.pick())!.data!);
      expect(r.added, hasLength(2));
      expect(r.unchanged, 1);
      expect(await db.getPendingDeletions(), isEmpty,
          reason: 'sonst löscht der nächste Abgleich sie wieder');
      expect((await db.getNoteById('bleibt'))!.content, 'neuer');
      expect((await db.getNoteById('archiv'))!.isArchived, isTrue);
      final weg = (await db.getNoteById('weg'))!;
      expect(weg.folder, 'Privat');
      // Mit Abgleich frisch (wird sonst nie hochgeladen), ohne unverändert.
      expect(weg.modifiedAt.isAfter(before), synced);
      if (!synced) expect(weg.modifiedAt, t1);
      expect(provider.folders, containsAll(['Leer', 'Privat']));
      for (final id in ['weg', 'archiv', 'bleibt']) {
        await db.deleteNote(id);
        await db.clearDeletion(id);
      }
      provider.dispose();
    });
  }

  testWidgets('Dialog und Meldung bei großer Schrift, alle Sprachen',
      (tester) async {
    final fonts = '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      Future<void> load(String fam, String f) async {
        if (!File(f).existsSync()) return;
        await (FontLoader(fam)
              ..addFont(Future.value(
                  ByteData.sublistView(File(f).readAsBytesSync()))))
            .load();
      }

      await load('Roboto', '$fonts/roboto-regular.ttf');
      await load('MaterialIcons', '$fonts/materialicons-regular.otf');
      await load('SegoeUI', 'C:/Windows/Fonts/segoeui.ttf');
      await load('YaHei', 'C:/Windows/Fonts/msyh.ttc');
    });
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    // Verschlüsselte Datei: der Dialog zeigt zusätzlich das Passwortfeld.
    file.writeAsBytesSync((await tester.runAsync(() => FileBackup.encryptBytes(
        utf8.encode(FileBackup.encode([], [])), 'richtig',
        iterations: 10)))!);

    for (final locale in SettingsProvider.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MultiProvider(
          key: UniqueKey(),
          providers: [
            ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ChangeNotifierProvider(create: (_) => NotesProvider()),
          ],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: SettingsProvider.supportedLocales,
            theme: ThemeData(
                fontFamily: 'Roboto',
                fontFamilyFallback: const ['SegoeUI', 'YaHei']),
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c)
                  .copyWith(textScaler: const _Android14()),
              child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: maxTextScale, child: child!),
            ),
            home: const SettingsScreen(),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.scrollUntilVisible(find.text(l10n.fileBackupRestore), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.pump(const Duration(milliseconds: 300));
      final shots = Platform.environment['NB_BILDER'];
      Future<void> shot(String name) async {
        if (shots == null || !['de', 'hu', 'ar'].contains('$locale')) return;
        await tester.runAsync(() async {
          final b = key.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final img = await b.toImage(pixelRatio: 1.2);
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/${name}_$locale.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      await shot('liste');
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.fileBackupRestore));
        await Future<void>.delayed(const Duration(milliseconds: 80));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(l10n.fileBackupRestoreConfirm), findsOneWidget,
          reason: '$locale');
      expect(tester.takeException(), isNull, reason: '$locale');
      // Falsches Passwort: Meldung im Dialog, neuer Versuch möglich.
      await tester.enterText(find.byType(TextField), 'falsch');
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.restore));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(l10n.fileBackupPasswordWrong), findsOneWidget,
          reason: '$locale');
      expect(tester.takeException(), isNull, reason: '$locale');
      await shot('dialog');
      await tester.enterText(find.byType(TextField), 'richtig');
      await tester.pump();
      if (locale.languageCode == 'de') {
        await tester.runAsync(() async {
          await tester.tap(find.text(l10n.restore));
          await Future<void>.delayed(const Duration(milliseconds: 800));
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(l10n.fileBackupRestored(0, 0, 0)), findsOneWidget);
      } else {
        await tester.tap(find.text(l10n.cancel));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Sichern: Schalter an, zwei verschiedene Passwörter.
      await tester.scrollUntilVisible(find.text(l10n.fileBackupCreate), -100,
          scrollable: find.byType(Scrollable).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(l10n.fileBackupCreate));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      TextButton save() => tester
          .widget<TextButton>(find.widgetWithText(TextButton, l10n.save));
      expect(save().onPressed, isNotNull, reason: 'ohne Passwort möglich');
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(Switch)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(save().onPressed, isNull, reason: 'leeres Passwort');
      await tester.enterText(find.byType(TextField).first, 'eins');
      await tester.enterText(find.byType(TextField).last, 'zwei');
      await tester.pump();
      await tester.tap(find.widgetWithText(TextButton, l10n.save));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(l10n.fileBackupPasswordMismatch), findsOneWidget);
      expect(find.text(l10n.fileBackupPasswordWarning), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$locale');
      await shot('sichern');
      await tester.tap(find.text(l10n.cancel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: '$locale');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
