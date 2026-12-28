import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/services/google_drive_service.dart';
import 'package:notizblock/utils/version_compare.dart';
import 'package:notizblock/widgets/text_scale.dart';
import 'package:notizblock/widgets/version_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// „Frühere Versionen“ (1.46.0): Welcher Stand wird gerade angezeigt, welche
/// Fassung wurde überschrieben, wo liefen die Geräte auseinander – und was
/// unterscheidet eine Version von der aktuellen Notiz?
///
/// Bilder ansehen: Umgebungsvariable `NB_BILDER` auf einen Ordner setzen.
class _Android14 extends TextScaler {
  const _Android14();
  @override
  double scale(double fontSize) =>
      fontSize * (2.0 - ((fontSize - 12) / 48).clamp(0.0, 1.0));
  @override
  double get textScaleFactor => 2.0;
}

http.Response _json(Object o) => http.Response(jsonEncode(o), 200,
    headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = GoogleDriveService.instance;

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('version_history_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => dir.path,
    );
  });
  tearDown(() => service.driveApiForTest = null);

  group('markVersions', () {
    // Liste wie aus Drive: neueste zuerst. Die Fassung ist hier nur ein Name.
    NoteVersion v(String id, String device, [String? basedOn]) => NoteVersion(
          fileId: 'f_$id',
          savedAt: DateTime(2026),
          title: 'Plan',
          device: device,
          version: id,
          basedOn: basedOn,
        );

    test('gerader Verlauf: nur der aktuelle Stand ist gekennzeichnet', () {
      final m = markVersions(
        [v('c', 'PC', 'b'), v('b', 'Handy', 'a'), v('a', 'PC')],
        current: 'c',
      );
      expect(m.current, 0);
      expect(m.diverged, isEmpty);
      expect(m.common, isEmpty);
    });

    test('Handy überschreibt den PC: PC-Fassung und Trennstelle', () {
      final m = markVersions(
        [v('pc', 'PC', 'a'), v('handy', 'Handy', 'a'), v('a', 'PC')],
        current: 'handy',
      );
      expect(m.current, 1);
      expect(m.diverged, {0});
      expect(m.common, {2});
    });

    test('Abweichung bleibt nach weiteren Änderungen sichtbar', () {
      final m = markVersions(
        [
          v('h2', 'Handy', 'h1'),
          v('pc', 'PC', 'a'),
          v('h1', 'Handy', 'a'),
          v('a', 'PC'),
        ],
        current: 'h2',
      );
      expect(m.current, 0);
      expect(m.diverged, {1});
      expect(m.common, {3});
    });

    test('mehrere Zwischenstände eines Zweigs: nur der letzte zählt', () {
      final m = markVersions(
        [
          v('handy', 'Handy', 'a'),
          v('pc2', 'PC', 'pc1'),
          v('pc1', 'PC', 'a'),
          v('a', 'PC'),
        ],
        current: 'handy',
      );
      expect(m.diverged, {1});
      expect(m.common, {3});
    });

    test('noch nicht hochgeladen: Basis aus der Datenbank', () {
      final list = [v('handy', 'Handy', 'a'), v('a', 'PC')];
      final m = markVersions(list, current: 'neu', currentBase: 'a');
      expect(m.current, isNull);
      expect(m.diverged, {0});
      expect(m.common, {1});
      // Setzt die eigene Änderung auf dem Handy-Stand auf, fehlt nichts.
      expect(markVersions(list, current: 'neu', currentBase: 'handy').diverged,
          isEmpty);
    });

    test('neuerer, noch nicht geholter Stand ist keine Abweichung', () {
      final m = markVersions([v('b', 'Handy', 'a'), v('a', 'PC')],
          current: 'a', currentBase: 'a');
      expect(m.current, 1);
      expect(m.diverged, isEmpty);
    });

    test('selbes Gerät hat nichts Fremdes überschrieben', () {
      final m = markVersions(
        [v('c', 'Handy', 'a'), v('b', 'Handy', 'a'), v('a', 'PC')],
        current: 'c',
      );
      expect(m.diverged, isEmpty);
    });

    test('alte Snapshots ohne Basis werden nicht verdächtigt', () {
      final m = markVersions(
        [v('c', 'PC', 'b'), v('b', 'Handy'), v('x', 'PC'), v('a', 'PC')],
        current: 'c',
      );
      expect(m.current, 0);
      expect(m.diverged, isEmpty);
    });

    test('Kreis in den Angaben hängt nicht', () {
      final m = markVersions([v('b', 'PC', 'c'), v('c', 'PC', 'b')],
          current: 'a');
      expect(m.current, isNull);
      expect(m.diverged, isEmpty);
    });
  });

  group('diffText', () {
    const same = DiffKind.same,
        version = DiffKind.onlyVersion,
        current = DiffKind.onlyCurrent;

    test('gleicher Text, auch mit Leerraum am Zeilenende', () {
      expect(diffText('a\nb', 'a\nb '), [const DiffBlock(same, 'a\nb')]);
      expect(diffText('', ''), isEmpty);
    });

    test('geänderte, fehlende und neue Zeile', () {
      expect(diffText('Kopf\nalt\nMitte\nweg\nEnde', 'Kopf\nneu\nMitte\nEnde'), [
        const DiffBlock(same, 'Kopf'),
        const DiffBlock(version, 'alt'),
        const DiffBlock(current, 'neu'),
        const DiffBlock(same, 'Mitte'),
        const DiffBlock(version, 'weg'),
        const DiffBlock(same, 'Ende'),
      ]);
      expect(diffText('a', 'a\nb'),
          [const DiffBlock(same, 'a'), const DiffBlock(current, 'b')]);
      expect(diffText('', 'b'), [const DiffBlock(current, 'b')]);
    });

    test('mehrere geänderte Zeilen am Stück bleiben zwei Kästen', () {
      expect(diffText('1\n2\n3\nx', 'a\nb\nc\nx'), [
        const DiffBlock(version, '1\n2\n3'),
        const DiffBlock(current, 'a\nb\nc'),
        const DiffBlock(same, 'x'),
      ]);
    });

    test('nichts geht verloren, auch bei sehr langem Text', () {
      for (final n in [40, 3000]) {
        final a = [for (var i = 0; i < n; i++) i.isEven ? 'z$i' : 'a$i'];
        final b = [for (var i = 0; i < n; i++) i % 4 == 0 ? 'z$i' : 'b$i'];
        final blocks = diffText(a.join('\n'), b.join('\n'));
        String without(DiffKind k) =>
            blocks.where((x) => x.kind != k).map((x) => x.text).join('\n');
        expect(without(current), a.join('\n'));
        expect(without(version), b.join('\n'));
      }
    });
  });

  test('Abgleich schreibt Fassung und Basis an den Snapshot', () async {
    SharedPreferences.setMockInitialValues({'delta_migrated': true});
    final db = DatabaseService.instance;
    final base = DateTime(2026, 12, 28, 9).toIso8601String();
    final note = Note(
        id: 'snap',
        title: 'Plan',
        content: 'neu',
        modifiedAt: DateTime(2026, 12, 28, 10));
    await db.insertNote(note);
    await db.setSyncBase('snap', base);

    String? snapshot;
    service.driveApiForTest = drive.DriveApi(MockClient((req) async {
      if (req.method == 'GET') {
        final q = req.url.queryParameters['q'] ?? '';
        final name = RegExp("name='([^']+)'").firstMatch(q)?.group(1);
        return _json({
          'files': [
            if (q.contains('application/vnd.google-apps.folder'))
              {'id': 'ordner_$name', 'name': name}
          ]
        });
      }
      if (req.body.contains('ordner_history')) snapshot = req.body;
      return _json({
        'id': 'neu',
        'modifiedTime': DateTime.now().toUtc().toIso8601String()
      });
    }));
    final result = await service.synchronize();
    expect(result.success, isTrue, reason: '${result.detail}');
    expect(
        snapshot,
        contains(jsonEncode({
          'version': note.modifiedAt.toIso8601String(),
          'basedOn': base,
        })));
  });

  // ---- Oberfläche ----

  final t0 = DateTime(2026, 12, 28, 8, 0);
  final tPc = DateTime(2026, 12, 28, 9, 12);
  final tHandy = DateTime(2026, 12, 28, 9, 30);
  Note plan(DateTime at, String content) =>
      Note(id: 'plan', title: 'Plan', content: content, modifiedAt: at);
  final base = plan(t0, 'Montag: Einkaufen\nDienstag: frei');
  final pc = plan(tPc, 'Montag: Einkaufen\nDienstag: Werkstatt anrufen');
  final handy = plan(tHandy, 'Montag: Einkaufen\nDienstag: Zahnarzt 14 Uhr');

  /// Verlauf nach einem Konflikt: Das Handy hat gewonnen, die PC-Fassung wurde
  /// beim Überschreiben gesichert. [properties]: false = Snapshots vor 1.46.0.
  void fakeDrive({bool properties = true, String basePrefix = ''}) {
    final notes = {
      'handy': handy,
      'pc': pc,
      'base': plan(t0, '$basePrefix${base.content}'),
    };
    Map<String, Object> file(
            String id, String at, String device, DateTime version,
            [DateTime? basedOn]) =>
        {
          'id': id,
          'name': 'plan__2026-12-28T$at.000Z__Plan__$device.json',
          if (properties)
            'properties': {
              'version': version.toIso8601String(),
              if (basedOn != null) 'basedOn': basedOn.toIso8601String(),
            },
        };
    service.driveApiForTest = drive.DriveApi(MockClient((req) async {
      final id = req.url.pathSegments.last;
      if (notes.containsKey(id)) return _json(notes[id]!.toJson());
      final q = req.url.queryParameters['q'] ?? '';
      if (q.contains('application/vnd.google-apps.folder')) {
        final name = RegExp("name='([^']+)'").firstMatch(q)!.group(1);
        return _json({
          'files': [
            {'id': 'ordner_$name', 'name': name}
          ]
        });
      }
      return _json({
        'files': [
          file('pc', '08-31-00', 'Windows - ANDI-PC', tPc, t0),
          file('handy', '08-30-05', 'Android - Redmi Note 12S', tHandy, t0),
          file('base', '07-00-05', 'Windows - ANDI-PC', t0),
        ]
      });
    }));
  }

  Future<void> loadFonts(WidgetTester tester) async {
    final dir = '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    if (!File('$dir/roboto-regular.ttf').existsSync()) return;
    Future<void> load(String family, List<String> files) async {
      final present = files.where((f) => File(f).existsSync());
      if (present.isEmpty) return;
      final loader = FontLoader(family);
      for (final f in present) {
        loader.addFont(
            Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
      }
      await loader.load();
    }

    await tester.runAsync(() async {
      await load('Roboto', [
        '$dir/roboto-regular.ttf',
        '$dir/roboto-medium.ttf',
        '$dir/roboto-bold.ttf',
      ]);
      await load('MaterialIcons', ['$dir/materialicons-regular.otf']);
      await load('SegoeUI', ['C:/Windows/Fonts/segoeui.ttf']);
      await load('YaHei', ['C:/Windows/Fonts/msyh.ttc']);
      await load('YuGothic', ['C:/Windows/Fonts/YuGothM.ttc']);
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final shot = GlobalKey();
  Future<void> save(WidgetTester tester, String name) async {
    final dir = Platform.environment['NB_BILDER'];
    if (dir == null) return;
    await tester.runAsync(() async {
      final image = await (shot.currentContext!.findRenderObject()
              as RenderRepaintBoundary)
          .toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('de'),
    TextScaler scaler = TextScaler.noScaling,
    Brightness brightness = Brightness.light,
    Note? current,
  }) async {
    await loadFonts(tester);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(
      key: shot,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF5C6BC0), brightness: brightness),
          fontFamily: 'Roboto',
          fontFamilyFallback: const ['SegoeUI', 'YaHei', 'YuGothic'],
        ),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: scaler),
          child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: maxTextScale, child: child!),
        ),
        home: Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () => showVersionHistory(c, current ?? handy,
                  onRestore: (_) async {}),
              child: const Text('auf'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('auf'));
    await settle(tester);
  }

  Finder tileWith(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(ListTile));

  testWidgets('Liste kennzeichnet aktuell, abweichend und gemeinsam',
      (tester) async {
    fakeDrive();
    await open(tester);
    Finder inTile(String mark, String device) => find.descendant(
        of: tileWith(mark), matching: find.textContaining(device));
    expect(tileWith('Aktuell angezeigt'), findsOneWidget);
    expect(inTile('Aktuell angezeigt', 'Redmi'), findsOneWidget);
    expect(inTile('Abweichende Fassung', 'ANDI-PC'), findsOneWidget);
    expect(inTile('Letzter gemeinsamer Stand', 'ANDI-PC'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(3));
    await save(tester, 'liste');

    await tester.tap(tileWith('Abweichende Fassung'));
    await settle(tester);
    expect(find.text('Nur in dieser Version'), findsOneWidget);
    expect(find.text('Dienstag: Werkstatt anrufen'), findsOneWidget);
    expect(find.text('Nur in der aktuellen Notiz'), findsOneWidget);
    expect(find.text('Dienstag: Zahnarzt 14 Uhr'), findsOneWidget);
    expect(find.text('Wiederherstellen'), findsOneWidget);
    await save(tester, 'vergleich');
  });

  testWidgets('aktueller Stand: gleicher Text, kein Wiederherstellen',
      (tester) async {
    fakeDrive();
    await open(tester);
    await tester.tap(tileWith('Aktuell angezeigt'));
    await settle(tester);
    expect(
        find.text('Gleicher Text wie in der aktuellen Notiz'), findsOneWidget);
    expect(find.text('Wiederherstellen'), findsNothing);
  });

  testWidgets('Snapshots vor 1.46.0: aktueller Stand trotzdem gefunden',
      (tester) async {
    fakeDrive(properties: false);
    await open(tester);
    expect(
        find.descendant(
            of: tileWith('Aktuell angezeigt'),
            matching: find.textContaining('Redmi')),
        findsOneWidget);
    expect(find.text('Abweichende Fassung'), findsNothing);
  });

  testWidgets('noch nicht hochgeladener Stand steht obenauf', (tester) async {
    fakeDrive();
    await tester.runAsync(() =>
        DatabaseService.instance.setSyncBase('plan', tHandy.toIso8601String()));
    await open(tester,
        current: plan(DateTime(2026, 12, 28, 11), 'gerade getippt'));
    expect(find.byType(ListTile), findsNWidgets(4));
    expect(
        find.descendant(
            of: find.byType(ListTile).first,
            matching: find.text('Aktuell angezeigt')),
        findsOneWidget);
    expect(find.text('Abweichende Fassung'), findsOneWidget);
  });

  final long = [for (var i = 0; i < 200; i++) 'Zeile $i'].join('\n');
  for (final (name, before, after) in [
    ('Abweichung höher als das Fenster', '', '\n$long'),
    ('Abweichung weit unten', '$long\n', '\nneu'),
  ]) {
    testWidgets('langer Text, $name: rollt dorthin', (tester) async {
      fakeDrive(basePrefix: before);
      await open(tester,
          current: plan(tHandy, '$before${base.content}$after'));
      await tester.tap(tileWith('Letzter gemeinsamer Stand'));
      await settle(tester);
      expect(find.text('Nur in der aktuellen Notiz').hitTestable(),
          findsOneWidget);
    });
  }

  // Große Systemschrift in allen Sprachen: nichts läuft über, nichts gekürzt.
  for (final locale in SettingsProvider.supportedLocales) {
    for (final (name, scaler) in [
      ('1,5-fach', const TextScaler.linear(maxTextScale)),
      ('Android 14', const _Android14()),
    ]) {
      testWidgets('große Schrift $locale $name', (tester) async {
        fakeDrive();
        final l10n = lookupAppLocalizations(locale);
        final dark = name != '1,5-fach';
        await open(tester,
            locale: locale,
            scaler: scaler,
            brightness: dark ? Brightness.dark : Brightness.light);
        expect(tester.takeException(), isNull);

        void whole(String text) {
          final f = find.text(text);
          expect(f, findsOneWidget, reason: text);
          final p = tester.renderObject<RenderParagraph>(f);
          expect(p.didExceedMaxLines, isFalse, reason: text);
          // Kein Wort breiter als sein Platz, sonst wird es getrennt.
          expect(p.size.width,
              greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity) - 0.5),
              reason: '„$text“ mitten im Wort getrennt');
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(360));
        }

        whole(l10n.versionCurrent);
        whole(l10n.versionDiverged);
        whole(l10n.versionCommon);
        await save(tester, 'liste_${locale}_${dark ? 'dunkel' : 'hell'}');

        await tester.tap(tileWith(l10n.versionDiverged));
        await settle(tester);
        expect(tester.takeException(), isNull);
        whole(l10n.versionOnlyHere);
        whole(l10n.versionOnlyCurrent);
        await save(tester, 'vergleich_${locale}_${dark ? 'dunkel' : 'hell'}');
      });
    }
  }
}
