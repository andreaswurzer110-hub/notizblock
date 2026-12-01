import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import 'package:notizblock/providers/settings_provider.dart';

/// Regressionsschutz gegen den „graues Bild bei anderer Sprache"-Bug
/// (bis 1.25.8.0): `SettingsProvider.supportedLocales` bot Sprachen an, für die
/// es KEINE Übersetzung gab → `AppLocalizations.of(context)` wurde null →
/// `!`-Zugriff warf → Haupt-/Einstellungsbildschirm grau und unbedienbar.
///
/// Daher: JEDE im Sprachwähler angebotene Locale MUSS von AppLocalizations
/// unterstützt werden und sich mit nicht-leeren Strings laden lassen. Wer künftig
/// eine Sprache zu supportedLocales hinzufügt, muss auch die `app_<locale>.arb`
/// anlegen – sonst schlägt dieser Test fehl.
void main() {
  test('alle angebotenen Sprachen werden von AppLocalizations geladen', () async {
    for (final locale in SettingsProvider.supportedLocales) {
      final code = locale.languageCode;
      expect(
        AppLocalizations.delegate.isSupported(locale),
        isTrue,
        reason: 'Locale "$code" ist in supportedLocales, aber AppLocalizations '
            'unterstützt sie nicht (fehlende app_$code.arb?) → Graubild-Bug.',
      );
      final l10n = await AppLocalizations.delegate.load(locale);
      // Stichproben: UI-Grundstring + die lokalisierten Bibelverse (Easter Egg).
      expect(l10n.settings, isNotEmpty, reason: '"settings" leer in "$code".');
      expect(l10n.bibleVerse1Ref, isNotEmpty,
          reason: 'Bibelvers-Referenz leer in "$code".');
      expect(l10n.bibleVerse2Text, isNotEmpty,
          reason: 'Bibelvers-Text leer in "$code".');
    }
  });

  test('Serbisch lateinisch hat eigene Texte (nicht die kyrillischen)', () {
    final latin = lookupAppLocalizations(SettingsProvider.serbianLatin);
    final cyrillic = lookupAppLocalizations(const Locale('sr'));
    expect(latin.newNote, 'Nova beleška');
    expect(cyrillic.newNote, 'Нова белешка');
  });

  test('jede Sprache hat einen eigenen Namen in der Auswahl', () {
    final names = SettingsProvider.supportedLocales
        .map(SettingsProvider.getLanguageName)
        .toList();
    expect(names.toSet().length, names.length);
    for (final locale in SettingsProvider.supportedLocales) {
      expect(SettingsProvider.getLanguageName(locale),
          isNot(SettingsProvider.localeTag(locale)));
    }
  });

  /// Gerätesprache (seit 1.35.0 Standard): erste Gerätesprache, die die App
  /// kann, sonst Englisch – vorher startete die App für alle auf Deutsch.
  group('Gerätesprache', () {
    Locale resolve(List<Locale> device) =>
        SettingsProvider.resolveLocale(device);

    test('bekannte Sprache wird genommen, Region egal', () {
      expect(resolve([const Locale('de', 'AT')]), const Locale('de'));
      expect(resolve([const Locale('de', 'CH')]), const Locale('de'));
      expect(resolve([const Locale('pt', 'BR')]), const Locale('pt'));
      expect(resolve([const Locale('hu', 'HU')]), const Locale('hu'));
      expect(
          resolve([
            const Locale.fromSubtags(
                languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW')
          ]),
          const Locale('zh'));
    });

    test('unbekannte Sprache → nächste Gerätesprache, zuletzt Englisch', () {
      expect(resolve([const Locale('sv', 'SE'), const Locale('fr', 'FR')]),
          const Locale('fr'));
      expect(resolve([const Locale('sv', 'SE')]), const Locale('en'));
      expect(resolve([]), const Locale('en'));
    });

    test('Serbisch, Bosnisch, Montenegrinisch', () {
      expect(resolve([const Locale('sr', 'RS')]), const Locale('sr'));
      expect(
          resolve([
            const Locale.fromSubtags(
                languageCode: 'sr', scriptCode: 'Latn', countryCode: 'RS')
          ]),
          SettingsProvider.serbianLatin);
      expect(resolve([const Locale('sr', 'ME')]),
          SettingsProvider.serbianLatin);
      expect(resolve([const Locale('cnr', 'ME')]),
          SettingsProvider.serbianLatin);
      expect(resolve([const Locale('bs', 'BA')]), const Locale('hr'));
    });

    test('Ergebnis ist immer eine angebotene Sprache', () {
      for (final device in [
        const Locale('ar', 'SY'),
        const Locale('sq', 'XK'),
        const Locale('el', 'GR'),
        const Locale('ja', 'JP'),
        const Locale('xx'),
      ]) {
        expect(SettingsProvider.supportedLocales,
            contains(resolve([device])), reason: '$device');
      }
    });
  });
}
