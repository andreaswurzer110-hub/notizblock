import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/providers/notes_provider.dart';
import 'package:notizblock/providers/settings_provider.dart';
import 'package:notizblock/screens/autopool_scan_screen.dart';
import 'package:notizblock/screens/settings_screen.dart';
import 'package:notizblock/screens/spell_words_screen.dart';
import 'package:notizblock/screens/sticky_note_screen.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/services/spell_check_service.dart';
import 'package:notizblock/services/spell_words.dart';
import 'package:notizblock/widgets/autopool_table.dart';
import 'package:notizblock/widgets/shopping_list_view.dart';
import 'package:notizblock/widgets/text_scale.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_scanner_platform.dart';

/// Rechtschreibprüfung ohne Wirkung – nur damit der Schalter in den
/// Einstellungen erscheint (in Tests gibt es sonst keinen Dienst).
class _NoSpell implements SpellBackend {
  @override
  bool get canAddWords => false;
  @override
  Future<List<List<SpellIssue>>?> check(List<String> p, String l) async =>
      [for (final _ in p) const <SpellIssue>[]];
  @override
  Future<List<String>> suggest(String w, String l) async => const [];
  @override
  Future<bool> addWord(String w, String l) async => false;

  @override
  Future<void> forgetWords(List<String> w, String l) async {}
}

/// Wie Android ab Version 14 bei 200 % (siehe text_scale_test.dart).
class _Android14 extends TextScaler {
  const _Android14();
  @override
  double scale(double fontSize) =>
      fontSize * (2.0 - ((fontSize - 12) / 48).clamp(0.0, 1.0));
  @override
  double get textScaleFactor => 2.0;
}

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

/// Große Systemschrift in ALLEN Sprachen (1.35.0, 25 Sprachen).
///
/// `text_scale_test.dart` prüft die engen Stellen auf Deutsch. Mit Ungarisch,
/// Griechisch, Russisch & Co. werden viele Beschriftungen deutlich länger, und
/// Arabisch läuft von rechts nach links – deshalb hier dieselben Stellen
/// (Einkaufsliste, Autopool, Scanner, Notizzettel-Leiste) plus die
/// Einstellungen für jede angebotene Sprache, bei 1,5-fach und bei der
/// Android-14-Kurve. Schrift: Roboto wie in der App, für Arabisch, Chinesisch
/// und Japanisch die Windows-Schriften als Ersatz (sonst zeichnet die
/// Testschrift Kästchen und meldet Scheinüberläufe).
void main() {
  final tmp = Directory.systemTemp.createTempSync('nb_textscale_lang_');
  PathProviderPlatform.instance = _TempPaths(tmp.path);

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    for (final ch in ['window_manager', 'home_widget']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (_) async => null);
    }
  });

  const fallback = ['SegoeUI', 'YaHei', 'YuGothic'];

  Future<void> loadFonts(WidgetTester tester) async {
    final dir = '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    if (!File('$dir/roboto-regular.ttf').existsSync()) return;
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      var any = false;
      for (final f in files) {
        if (!File(f).existsSync()) continue;
        loader.addFont(
            Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
        any = true;
      }
      if (any) await loader.load();
    }

    await tester.runAsync(() async {
      await load('Roboto', [
        '$dir/roboto-regular.ttf',
        '$dir/roboto-medium.ttf',
        '$dir/roboto-bold.ttf',
      ]);
      await load('MaterialIcons', ['$dir/materialicons-regular.otf']);
      await load('SegoeUI',
          ['C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/segoeuib.ttf']);
      await load('YaHei', ['C:/Windows/Fonts/msyh.ttc']);
      await load('YuGothic', ['C:/Windows/Fonts/YuGothM.ttc']);
    });
  }

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
  }

  /// Text ganz sichtbar: nicht gekürzt und innerhalb von [box] (Standard:
  /// 0…[width]; bei Arabisch steht ein schmaler Kasten rechts).
  void fullyVisible(WidgetTester tester, String text, double width,
      {String? reason, Rect? box}) {
    box ??= Rect.fromLTWH(0, 0, width, 100000);
    final finder = find.text(text).first;
    final p = tester.renderObject<RenderParagraph>(finder);
    expect(p.size.width,
        greaterThanOrEqualTo(p.getMaxIntrinsicWidth(double.infinity) - 0.5),
        reason: '$reason: „$text“ gekürzt');
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(box.left - 0.5),
        reason: '$reason: „$text“');
    expect(rect.right, lessThanOrEqualTo(box.right + 0.5),
        reason: '$reason: „$text“');
  }

  for (final (name, scaler) in [
    ('1,5-fach', const TextScaler.linear(maxTextScale)),
    ('Android 14 bei 200 %', const _Android14()),
  ]) {
    for (final locale in SettingsProvider.supportedLocales) {
      final tag = SettingsProvider.localeTag(locale);
      final l10n = lookupAppLocalizations(locale);
      final what = '$tag, $name';

      Widget app(Widget home) => MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => SettingsProvider()),
              ChangeNotifierProvider(create: (_) => NotesProvider()),
            ],
            child: MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: SettingsProvider.supportedLocales,
              theme: ThemeData(
                useMaterial3: true,
                fontFamily: 'Roboto',
                fontFamilyFallback: fallback,
              ),
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(c).copyWith(textScaler: scaler),
                child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: maxTextScale, child: child!),
              ),
              home: home,
            ),
          );

      testWidgets('$what: Einkaufsliste und Autopool', (tester) async {
        await loadFonts(tester);
        phone(tester);
        for (final width in [360.0, 308.0]) {
          await tester.pumpWidget(app(Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                key: const ValueKey('liste'),
                width: width,
                child: SingleChildScrollView(
                  child: ShoppingListView(
                    initialData: '[{"name":"Brot","qty":2},'
                        '{"name":"Milch"},{"name":"Butter","done":true}]',
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          )));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: what);
          final box = tester.getRect(find.byKey(const ValueKey('liste')));
          fullyVisible(tester, l10n.shoppingAddItem, width,
              reason: what, box: box);
          final sort = tester.getRect(find.byIcon(Icons.sort_by_alpha));
          expect(sort.left, greaterThanOrEqualTo(box.left - 0.5), reason: what);
          expect(sort.right, lessThanOrEqualTo(box.right + 0.5), reason: what);
        }

        await tester.pumpWidget(app(Scaffold(
          body: SingleChildScrollView(
            child: AutopoolTable(initialData: '', onChanged: (_) {}),
          ),
        )));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: what);
        for (final label in [l10n.autopoolAddRow, l10n.autopoolScan]) {
          fullyVisible(tester, label, 360, reason: what);
        }
      });

      testWidgets('$what: Scanner', (tester) async {
        await loadFonts(tester);
        phone(tester);
        final camera = FakeScannerPlatform();
        final original = MobileScannerPlatform.instance;
        MobileScannerPlatform.instance = camera;
        addTearDown(() => MobileScannerPlatform.instance = original);
        await tester.pumpWidget(app(AutopoolScanScreen(
          inventoryLabel: l10n.autopoolColInventory,
          serialLabel: l10n.autopoolColSerial,
          dateLabel: l10n.autopoolColDate,
          date: '16.10.26',
        )));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: what);
        for (final code in ['INV-2026-004711', 'SN-5CG1234XYZ']) {
          camera.emit([code]);
          await tester.pump(Duration.zero);
          await tester.pump(const Duration(seconds: 2));
        }
        expect(tester.takeException(), isNull, reason: what);
        final apply = tester.getRect(find.text(l10n.autopoolScanApply));
        expect(apply.bottom, lessThanOrEqualTo(780), reason: what);
        expect(apply.left, greaterThanOrEqualTo(-0.5), reason: what);
        expect(apply.right, lessThanOrEqualTo(360.5), reason: what);
      });

      testWidgets('$what: Einstellungen', (tester) async {
        await loadFonts(tester);
        // Sehr hoch, damit die ganze Liste auf einmal gebaut wird.
        tester.view.physicalSize = const Size(1080, 18000);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.reset);
        // Schalter „Rechtschreibung prüfen“ (Windows + Android) mit prüfen.
        SpellingService.debugInstance = SpellingService(_NoSpell());
        addTearDown(() => SpellingService.debugInstance = null);
        await tester.pumpWidget(app(const SettingsScreen()));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: what);
        expect(find.text(l10n.language), findsWidgets);
        expect(find.text(l10n.spellCheck), findsOneWidget, reason: what);
        // Zeile „Eigene Wörter“ (1.42.0) erscheint mit eingeschalteter Prüfung.
        final settings = Provider.of<SettingsProvider>(
            tester.element(find.byType(SettingsScreen)),
            listen: false);
        await tester.runAsync(() => settings.setSpellCheck(true));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: what);
        expect(find.text(l10n.spellOwnWords), findsOneWidget, reason: what);
        await tester.runAsync(() => settings.setSpellCheck(false));
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('$what: Eigene Wörter', (tester) async {
        await loadFonts(tester);
        phone(tester);
        final dir = Directory.systemTemp.createTempSync('nb_words_');
        SpellWords.debugDirectory = dir.path;
        addTearDown(() {
          SpellWords.debugDirectory = null;
          dir.deleteSync(recursive: true);
        });
        // Leer: Hinweis statt Liste.
        await tester.runAsync(() async {
          await tester.pumpWidget(app(const SpellWordsScreen(synced: true)));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pump();
        expect(tester.takeException(), isNull, reason: what);
        expect(find.text(l10n.spellOwnWordsEmpty), findsOneWidget);
        fullyVisible(tester, l10n.spellOwnWords, 360, reason: what);
        // Mit Wörtern, eins davon sehr lang.
        await tester.runAsync(() async {
          await SpellWords.add([
            'Ypsertal', 'Dubaro', 'ACP',
            'Donaudampfschifffahrtsgesellschaftskapitän',
          ]);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(app(const SpellWordsScreen(synced: true)));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pump();
        expect(tester.takeException(), isNull, reason: what);
        expect(find.text('Ypsertal'), findsOneWidget);
        expect(find.text(l10n.spellOwnWordsSynced), findsOneWidget);
        expect(find.byIcon(Icons.delete_outline), findsNWidgets(4));
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('$what: Notizzettel-Leiste', (tester) async {
        await loadFonts(tester);
        tester.view.physicalSize = const Size(320, 340);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        final note = Note(title: '', content: 'Text');
        await tester.runAsync(() async {
          expect((await getApplicationSupportDirectory()).path, tmp.path);
          await DatabaseService.instance.insertOrUpdateNotes([note]);
        });
        await tester.pumpWidget(app(StickyNoteScreen(noteId: note.id)));
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
              () => Future.delayed(const Duration(milliseconds: 50)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull, reason: what);
        final more = tester.getRect(find.byIcon(Icons.more_vert));
        expect(more.left, greaterThanOrEqualTo(-0.5), reason: what);
        expect(more.right, lessThanOrEqualTo(320.5), reason: what);

        // ⋮-Menü und sein Untermenü im schmalen Zettel (1.48.0).
        Future<void> settle() async {
          for (var i = 0; i < 6; i++) {
            await tester.runAsync(
                () => Future.delayed(const Duration(milliseconds: 20)));
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await tester.tap(find.byIcon(Icons.more_vert));
        await settle();
        expect(find.text(l10n.search), findsOneWidget, reason: what);
        expect(tester.takeException(), isNull, reason: what);
        final submenu = find.text(l10n.moreOptions);
        await tester.ensureVisible(submenu);
        await settle();
        await tester.tap(submenu);
        await settle();
        expect(find.text(l10n.printExport), findsOneWidget, reason: what);
        expect(find.text(l10n.delete), findsNothing, reason: what);
        expect(tester.takeException(), isNull, reason: what);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }
}
