import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../services/background_sync_service.dart';
import '../services/settings_store.dart';

class SettingsProvider with ChangeNotifier {
  static const String _localeKey = 'locale';
  static const String _themeKey = 'theme_mode';
  static const String _defaultColorKey = 'default_note_color';
  static const String _gridViewKey = 'grid_view';
  static const String autoSyncKey = 'auto_sync';
  // Desktop: ob beim Start zusätzlich zum Widget-Öffnen das Hauptfenster
  // erscheint. Standard false -> nur angeheftete Widgets (siehe main.dart).
  static const String showMainWindowOnStartKey = 'show_main_window_on_start';
  // Skalierungsfaktor für die Schriftgröße der Notiztexte (Editor + Sticky).
  static const String noteFontScaleKey = 'note_font_scale';
  // Textformatierung (Testfunktion seit 1.36.0): blendet im Editor die
  // Formatleiste ein. Bereits formatierte Notizen werden unabhängig davon
  // immer formatiert angezeigt.
  static const String textFormattingKey = 'text_formatting';
  // Tab-Modus (Windows/Linux, seit 1.38.0): Notizen öffnen im Hauptfenster als
  // Tabs nebeneinander wie im Windows-Editor. Pro Gerät, wie alle Einstellungen.
  static const String tabModeKey = 'tab_mode';
  // Rechtschreibprüfung (seit 1.39.0, Windows + Android): rote Wellenlinie
  // unter Tippfehlern in Textnotizen. Pro Gerät, Standard aus (Andis Wunsch:
  // wie die Textformatierung über einen Schalter).
  static const String spellCheckKey = 'spell_check';

  // null = Gerätesprache (seit 1.35.0 Standard, vorher fest Deutsch).
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;
  String _defaultNoteColor = '#FFFDE7';
  bool _isGridView = true;
  bool _autoSync = false;
  bool _showMainWindowOnStart = false;
  double _noteFontScale = 1.0;
  bool _textFormatting = false;
  // Gleich beim Anlegen aus dem Store (am Desktop vor runApp geladen), damit das
  // Hauptfenster nicht erst die Liste und dann die Tabs baut.
  bool _tabMode = SettingsStore.getBool(tabModeKey) ?? false;
  bool _spellCheck = false;

  // Getters
  /// Gewählte Sprache; null = Gerätesprache (MaterialApp löst sie dann über
  /// [resolveLocale] auf).
  Locale? get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  String get defaultNoteColor => _defaultNoteColor;
  bool get isGridView => _isGridView;
  bool get autoSync => _autoSync;
  bool get showMainWindowOnStart => _showMainWindowOnStart;
  double get noteFontScale => _noteFontScale;
  bool get textFormatting => _textFormatting;
  bool get tabMode => _tabMode;
  bool get spellCheck => _spellCheck;

  // Unterstützte Sprachen (25, gemeinsame Vorgabe aller öffentlichen Apps:
  // Apps/Sprachen-Vorgabe.md).
  //
  // WICHTIG: Zu JEDER Sprache hier MUSS eine vollständige `lib/l10n/app_<code>.arb`
  // existieren – sonst ist AppLocalizations für sie null und die App wird grau
  // und unbedienbar (siehe CLAUDE.md). Abgesichert durch
  // `test/l10n_locales_test.dart`.
  //
  // Auswahl: die 13 Sprachen bis 1.34 (Store-Zahlen + große Desktop-Sprachen),
  // seit 1.35.0 dazu die Nachbarländer des DACH-Raums und die Sprachen der
  // größten Gruppen aus dem Ausland in Deutschland, Österreich und der Schweiz.
  // Reihenfolge = Reihenfolge in der Sprachauswahl.
  static const Locale serbianLatin =
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn');

  static const List<Locale> supportedLocales = [
    Locale('de'), // Deutsch
    Locale('en'), // Englisch
    Locale('cs'), // Tschechisch
    Locale('da'), // Dänisch
    Locale('es'), // Spanisch
    Locale('fr'), // Französisch
    Locale('hr'), // Kroatisch (auch für Bosnisch)
    Locale('it'), // Italienisch
    Locale('hu'), // Ungarisch
    Locale('nl'), // Niederländisch
    Locale('pl'), // Polnisch
    Locale('pt'), // Portugiesisch (Brasilien/Portugal)
    Locale('ro'), // Rumänisch
    Locale('sq'), // Albanisch
    Locale('sk'), // Slowakisch
    Locale('sl'), // Slowenisch
    serbianLatin, // Serbisch lateinisch (automatisch aus app_sr.arb)
    Locale('tr'), // Türkisch
    Locale('el'), // Griechisch
    Locale('bg'), // Bulgarisch
    Locale('ru'), // Russisch
    Locale('sr'), // Serbisch kyrillisch
    Locale('uk'), // Ukrainisch
    Locale('ar'), // Arabisch (von rechts nach links)
    Locale('zh'), // Chinesisch (vereinfacht)
    Locale('ja'), // Japanisch
  ];

  /// Gespeicherter Wert für „Gerätesprache“.
  static const String systemLocaleTag = 'system';

  /// Kennung zum Speichern: „de“, „sr-Latn“ …
  static String localeTag(Locale locale) => locale.scriptCode == null
      ? locale.languageCode
      : '${locale.languageCode}-${locale.scriptCode}';

  /// Gespeicherte Kennung → Sprache; „system“, leer oder unbekannt → null
  /// (= Gerätesprache).
  static Locale? _fromTag(String? tag) {
    if (tag == null || tag == systemLocaleTag) return null;
    for (final locale in supportedLocales) {
      if (localeTag(locale) == tag) return locale;
    }
    return null;
  }

  /// Name einer Sprache in ihrer eigenen Sprache (nie übersetzt).
  static String getLanguageName(Locale locale) {
    switch (localeTag(locale)) {
      case 'de':
        return 'Deutsch';
      case 'en':
        return 'English';
      case 'cs':
        return 'Čeština';
      case 'da':
        return 'Dansk';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'hr':
        return 'Hrvatski';
      case 'it':
        return 'Italiano';
      case 'hu':
        return 'Magyar';
      case 'nl':
        return 'Nederlands';
      case 'pl':
        return 'Polski';
      case 'pt':
        return 'Português';
      case 'ro':
        return 'Română';
      case 'sq':
        return 'Shqip';
      case 'sk':
        return 'Slovenčina';
      case 'sl':
        return 'Slovenščina';
      case 'sr-Latn':
        return 'Srpski (latinica)';
      case 'tr':
        return 'Türkçe';
      case 'el':
        return 'Ελληνικά';
      case 'bg':
        return 'Български';
      case 'ru':
        return 'Русский';
      case 'sr':
        return 'Српски';
      case 'uk':
        return 'Українська';
      case 'ar':
        return 'العربية';
      case 'zh':
        return '中文';
      case 'ja':
        return '日本語';
      default:
        return localeTag(locale);
    }
  }

  /// Gerätesprache(n) → Sprache der App: die erste Gerätesprache, die die App
  /// kann, sonst Englisch. Bosnisch → Kroatisch, Montenegrinisch und
  /// „sr-Latn“ → Serbisch lateinisch.
  static Locale resolveLocale(Iterable<Locale>? deviceLocales) {
    for (final device in deviceLocales ?? const <Locale>[]) {
      final match = _matchDeviceLocale(device);
      if (match != null) return match;
    }
    return const Locale('en');
  }

  static Locale? _matchDeviceLocale(Locale device) {
    final lang = device.languageCode.toLowerCase();
    if (lang == 'sr' || lang == 'cnr') {
      final latin = device.scriptCode == 'Latn' ||
          lang == 'cnr' ||
          (device.scriptCode == null && device.countryCode == 'ME');
      return latin ? serbianLatin : const Locale('sr');
    }
    if (lang == 'bs') return const Locale('hr');
    for (final locale in supportedLocales) {
      if (locale.scriptCode == null && locale.languageCode == lang) {
        return locale;
      }
    }
    return null;
  }

  /// Die Sprache, in der die App gerade läuft (Gerätesprache aufgelöst).
  static Locale effectiveLocale(Locale? chosen) =>
      chosen ?? resolveLocale(ui.PlatformDispatcher.instance.locales);

  /// Die gespeicherte Sprache direkt aus dem [SettingsStore] (nach load/reload),
  /// für die Notizzettel-Prozesse ohne SettingsProvider – „Gerätesprache“ ist
  /// hier schon aufgelöst, damit nie eine Locale ohne Übersetzung gesetzt wird.
  static Locale storedLocale() =>
      effectiveLocale(_fromTag(SettingsStore.getString(_localeKey)));

  // Einstellungen laden
  Future<void> loadSettings() async {
    // Auf Desktop aus der eigenen settings.json (prozesssicher), auf Mobil aus
    // shared_preferences – siehe SettingsStore.
    await SettingsStore.load();

    // Sprache
    _locale = _fromTag(SettingsStore.getString(_localeKey));

    // Theme
    final themeIndex = SettingsStore.getInt(_themeKey) ?? 0;
    _themeMode = ThemeMode.values[themeIndex];

    // Standard-Notizfarbe
    _defaultNoteColor = SettingsStore.getString(_defaultColorKey) ?? '#FFFDE7';

    // Ansicht
    _isGridView = SettingsStore.getBool(_gridViewKey) ?? true;

    // Auto-Sync
    _autoSync = SettingsStore.getBool(autoSyncKey) ?? false;

    // Hauptfenster beim Start (Desktop)
    _showMainWindowOnStart =
        SettingsStore.getBool(showMainWindowOnStartKey) ?? false;

    // Schriftgröße der Notizen
    _noteFontScale = SettingsStore.getDouble(noteFontScaleKey) ?? 1.0;

    // Textformatierung (Testfunktion)
    _textFormatting = SettingsStore.getBool(textFormattingKey) ?? false;

    // Tab-Modus (Desktop)
    _tabMode = SettingsStore.getBool(tabModeKey) ?? false;

    // Rechtschreibprüfung
    _spellCheck = SettingsStore.getBool(spellCheckKey) ?? false;

    notifyListeners();
  }

  // Sprache ändern; null = Gerätesprache.
  Future<void> setLocale(Locale? locale) async {
    if (locale != null && !supportedLocales.contains(locale)) return;

    _locale = locale;
    await SettingsStore.setString(
        _localeKey, locale == null ? systemLocaleTag : localeTag(locale));
    notifyListeners();
  }

  // Theme ändern
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await SettingsStore.setInt(_themeKey, mode.index);
    notifyListeners();
  }

  // Standard-Notizfarbe ändern
  Future<void> setDefaultNoteColor(String color) async {
    _defaultNoteColor = color;
    await SettingsStore.setString(_defaultColorKey, color);
    notifyListeners();
  }

  // Ansicht umschalten
  Future<void> toggleViewMode() async {
    _isGridView = !_isGridView;
    await SettingsStore.setBool(_gridViewKey, _isGridView);
    notifyListeners();
  }

  // Auto-Sync umschalten
  Future<void> setAutoSync(bool value) async {
    _autoSync = value;
    await SettingsStore.setBool(autoSyncKey, value);
    notifyListeners();
    // Android-Hintergrund-Sync passend mitschalten (no-op auf anderen Plattformen).
    if (value) {
      await BackgroundSyncService.enable();
    } else {
      await BackgroundSyncService.disable();
    }
  }

  // Hauptfenster beim Start umschalten (Desktop)
  Future<void> setShowMainWindowOnStart(bool value) async {
    _showMainWindowOnStart = value;
    await SettingsStore.setBool(showMainWindowOnStartKey, value);
    notifyListeners();
  }

  // Schriftgröße der Notizen setzen (0.8–1.8)
  Future<void> setNoteFontScale(double value) async {
    _noteFontScale = value.clamp(0.8, 1.8);
    await SettingsStore.setDouble(noteFontScaleKey, _noteFontScale);
    notifyListeners();
  }

  // Textformatierung (Testfunktion) ein-/ausschalten
  Future<void> setTextFormatting(bool value) async {
    _textFormatting = value;
    await SettingsStore.setBool(textFormattingKey, value);
    notifyListeners();
  }

  // Tab-Modus (Desktop) ein-/ausschalten
  Future<void> setTabMode(bool value) async {
    _tabMode = value;
    await SettingsStore.setBool(tabModeKey, value);
    notifyListeners();
  }

  // Rechtschreibprüfung ein-/ausschalten
  Future<void> setSpellCheck(bool value) async {
    _spellCheck = value;
    await SettingsStore.setBool(spellCheckKey, value);
    notifyListeners();
  }
}
