# CLAUDE.md – Notizblock App

> Projektkontext für Claude Code. Kurz halten – wird in jeder Session komplett geladen.
> Wenn Claude etwas falsch macht und ich es korrigiere: hier eine Regel ergänzen, damit der Fehler nicht wiederkommt.

## Was das ist

Plattformübergreifende Notizblock-App in **Flutter (Dart)**.
Eine Codebasis für **Android, Windows und Linux**.

Kernfunktionen:
- Notiz-Typen: Text (kein Markdown/keine Bilder; seit 1.36.0 optional formatiert – Testfunktion, README „Textformatierung“), Autopool-Tabelle (Geräteliste), Einkaufsliste (Artikel mit Menge + Abhaken)
- Notizen in Ordner sortieren (Seitenmenü/Drawer-Filter); optionales Android-Ordner-Widget öffnet die App direkt im Ordner
- Post-it-Style Widgets: auf Android Homescreen-Widgets (Notiz + Ordner), auf Windows „Sticky Notes"-Fenster
- Schlichtes Design, abgerundete Ecken
- 25 Sprachen, **startet in der Gerätesprache** (sonst Englisch), Sprache umschaltbar (seit 1.35.0; vorher fest Deutsch)
- Google-Drive-Backup/Sync für plattformübergreifenden Abgleich

## Tech-Stack

- **State:** provider
- **Lokale DB:** sqflite (+ sqflite_common_ffi für Windows/Linux), path, path_provider
- **Google Drive:** googleapis, googleapis_auth, google_sign_in, http
- **Widgets (Android):** home_widget
- **Desktop-Fenster:** window_manager (Position/Größe der Sticky-Notes), url_launcher (OAuth-Browser)
- **UI:** flutter_staggered_grid_view, Material Design
- **Barcode-Scan (nur Android, Autopool „Scannen"):** mobile_scanner (gebündeltes ML Kit)
- **Sonstiges:** uuid, intl, shared_preferences, flutter_localizations

## Architektur

```
lib/
  models/      # Note-Datenklasse
  providers/   # State (provider)
  screens/     # Bildschirme/Seiten
  widgets/     # wiederverwendbare UI-Komponenten
  services/    # database_service.dart, google_drive_service.dart, …
  l10n/        # Lokalisierung (de = Standard)
```

**Note-Model:** id (uuid), title, content, createdAt, modifiedAt, color (Default `#FFFDE7`), isPinned, isArchived, `type` (`text`/`autopool`/`shopping`), `autopoolData` (generisches Struktur-JSON, von autopool UND shopping genutzt; bei Textnotizen seit 1.36.0 die Formatierung, sonst leer), `folder` (Ordnername, leer = keiner; wird mit der Notiz synchronisiert).
**DatabaseService:** Singleton; auf Windows/Linux `sqfliteFfiInit()` + `databaseFactoryFfi`; Tabelle `notes` mit Indizes auf `modifiedAt` und `isPinned`. DB-Version aktuell **5** → Schema-Änderungen über `_onUpgrade` migrieren, nicht hart neu anlegen (v2 = `deletions`-Tabelle; v3 = Spalten `type`+`autopoolData`; v4 = Spalte `folder`; v5 = `sync_base`-Tabelle für die Konflikt-Erkennung). **DB-Speicherort:** Desktop (Windows/Linux) = `getApplicationSupportDirectory()` (`%APPDATA%\com.example\notizblock\` bzw. `~/.local/share/…`, neben `sticky_state/`); Android/iOS = `getApplicationDocumentsDirectory()` (dort liest das Home-Widget `notes.json`). Früher lag die DB auf Desktop im Dokumente-Ordner → einmalige Migration via `_migrateDbFromDocuments` (kopiert DB + WAL/SHM/Journal, falls am neuen Ort noch keine existiert).

## App-Icon

Design: **blaue Kachel (`#1E88E5`) + gelber Notizblock (`#FFEB3B`) + roter Stift**. Quelle: `assets/icon/icon_full.png` (Voll-Icon) + `assets/icon/icon_foreground.png` (transparenter Vordergrund für Android-Adaptive); beide via PowerShell/GDI+ erzeugt. Eingebunden via `flutter_launcher_icons` (Config in `pubspec.yaml`): Android (legacy mipmaps + adaptive, Hintergrund `#1E88E5`). Für **Windows** wird zusätzlich eine **Multi-Size-`.ico`** (16–256 px) per Skript nach `windows/runner/resources/app_icon.ico` geschrieben (flutter_launcher_icons macht nur eine Größe → kleine Icons sonst leer/„weißer Zettel").
- **Stolpersteine beim Icon:** (1) CMake verfolgt `app_icon.ico` nicht zuverlässig → nach Icon-Wechsel ggf. `flutter clean` vor dem Windows-Build, sonst bleibt das alte Icon eingebettet. Eingebettetes Icon prüfen via `[System.Drawing.Icon]::ExtractAssociatedIcon(exe)`. (2) Windows cached Icons → nach Wechsel Icon-Cache leeren (`IconCache.db` + `Explorer\iconcache_*.db` löschen, Explorer neu starten), sonst zeigt die Verknüpfung weiter das alte/leere Icon.

## Befehle

```powershell
flutter pub get              # Abhängigkeiten
flutter analyze              # Statische Analyse – vor jedem Commit
flutter run -d windows       # Lokal testen (Windows)
flutter build apk --release  # Android
flutter build windows --release

# Windows-Installer (Setup.exe) bauen – baut Release + bündelt VC++-Runtime,
# kompiliert via Inno Setup nach installer\output\Notizblock-Setup-<ver>.exe:
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1
#   -SkipBuild      # nutzt vorhandenen Release-Build (kein Neu-Build)
#   -Version 1.2.0  # Versionsnummer für diesen Lauf überschreiben
```

Bei verkeiltem `flutter clean` (Datei in Verwendung): laufende `dart.exe`/App schließen, dann erneut.

## Konventionen

- Code-Kommentare und UI-Texte auf **Deutsch**.
- UI-Strings nicht hartkodieren → über l10n (de zuerst), damit Mehrsprachigkeit nicht bricht. **WICHTIG – `SettingsProvider.supportedLocales` MUSS zu den vorhandenen `lib/l10n/app_<locale>.arb` passen:** Bietet der Sprachwähler eine Locale ohne eigene `.arb` an, ist `AppLocalizations.of(context)` für sie **null** → `!`-Zugriff wirft → Haupt-/Einstellungsbildschirm wird **grau und unbedienbar** (war real ein Bug bis 1.25.8.0: es/fr/it wurden angeboten, aber nur de/en hatten Übersetzungen). Aktuell vollständig: de, en, es, fr, it. Neue Sprache = `app_<locale>.arb` (alle Keys) anlegen, `flutter gen-l10n`, in `supportedLocales` eintragen. Geschützt durch `test/l10n_locales_test.dart` (jede angebotene Locale muss laden). Seit 1.35.0 alle 25 Sprachen der gemeinsamen Vorgabe `Apps/Sprachen-Vorgabe.md`; Ablauf für neue Texte steht in der README unter „Sprachen“ (`app_sr_Latn.arb` NIE von Hand, sondern `scripts/sr_latn.py`). Apostrophe in fr/it als typografisches `’` schreiben (das straight `'` ist das ICU-Quote-Zeichen und kann in Strings MIT Platzhaltern Text verschlucken).
- Plattformabhängigen Code (Desktop vs. Android) sauber über `Platform.is…` bzw. bedingte Importe kapseln.
- **Große Systemschrift (seit 1.32.0):** beide `MaterialApp.builder` (Hauptapp + Notizzettel) begrenzen auf `maxTextScale` = 1,5 (`lib/widgets/text_scale.dart`). Einzeilige Beschriftungen in enger Zeile → `FittedBox(scaleDown)` statt Ellipse; Kartentitel → `WordSafeText` (verkleinert statt mitten im Wort zu trennen, höchstens auf ¾). `test/text_scale_test.dart` prüft normal / 1,5 / Android-14-Kurve mit echter Roboto. Damals gefunden: Notizzettel-Leiste lief 16 px über (⋮ weg), „Artikel hinzufügen“ bekam per `Spacer` nur die halbe Zeile (auf 360 dp schon bei normaler Schrift gekürzt).
- **Ausliefern nur, was betroffen ist (Andi, 2026-10-05):** Betrifft eine Änderung nur Android, wird nur Android aktualisiert – Windows und Linux bleiben unangetastet (und umgekehrt): `Release.ps1 -Plattform Android` (bzw. `Windows`, `Linux`, `"Windows,Linux"`, ohne Angabe alle). Die Versionsnummer bleibt EINE gemeinsame und steigt bei jedem Release. **Fehlerbehebung = Patch** (1.31.12 → 1.31.13), nur für die betroffenen Plattformen; **neue Funktion = Minor für ALLE Plattformen** – die nächste wird **1.32.0** auf Android, Windows und Linux.

## Bekannte Stolpersteine → `docs/archiv/stolpersteine.md`

Rund 80 ausgemessene Fallstricke stehen **nicht mehr hier**, sondern in
`docs/archiv/stolpersteine.md` (83 KB). Diese Datei wird komplett in jede Session
geladen – deshalb nur der Wegweiser. **Vor Arbeit an einem dieser Bereiche dort
nachschlagen, nicht neu ausprobieren:**

- **Sync / Google Drive** – Delta-Sync-Layout, `last_sync_timestamp` = Sync-**Start**,
  Android-Access-Token lebt nur ~1 h, Konflikterkennung + Versionsverlauf, Uhr-Versatz,
  `modifiedAt` nie ohne echte Änderung bumpen, `ConflictStore` als Datei
- **DB & Prozessgrenzen** – `sqlite3.dll`-Laden, `busy_timeout` + WAL sind Pflicht,
  **kein `shared_preferences` für prozessübergreifende Writes**, `PrefsRepairService`
- **Widgets & Sticky Notes** – Android `home_widget` + Ordner-Widget, Windows-Stickys als
  eigene Prozesse, Fensterlage bei minimiertem Fenster nie speichern
- **Editor & UI** – Tipp-Entprellung, Schreibmarke bei Fremdänderungen, `SheetBody`,
  `DialogBody`, Mehrfachauswahl, PDF-Text braucht `TextOverflow.span`
- **Notiz-Typen** – Autopool-Format abwärtskompatibel halten, Einkaufsliste, Ordner (DB v4)
- **Windows/Linux-Betrieb** – Autostart, Neustart nach Update, MSIX-Reinstall,
  **nie die Build-Exe starten**, VS-C++-Workload, warme Hauptinstanz (Linux, entfernt 1.31.14),
  **Linux-Hilfsschrift für LF/CR + `anzeigeText()` für Vorschauen** (fontconfig-Suche)
- **Packaging & Release** – Inno-Installer, Snap (**lokal in WSL**, `scripts/snap_bauen.sh`,
  Tag baut keinen Snap mehr; Start-Performance im Snap), Flatpak, `store-upload.yml`,
  Workflow-Änderungen greifen erst für **spätere** Tags, GitHub-Release ≠ Store-Upload
- **Textformatierung** – Formatierung in `autopoolData` mit Text (+ Überschrift), `TextFormat.realign`
  für ältere Versionen, Text-Editor fasst `autopoolData` anderer Typen nie an, Notizzettel muss die
  Überschrift-Formatierung mitspeichern (README „Textformatierung“)
- **Sprachen & Datum** – 25 Sprachen (README „Sprachen“), `utils/date_display.dart` statt `DateFormat(…,'de')`

Vollständige alte Fassung dieser Datei: `docs/archiv/CLAUDE.md.vollstaendig-2026-08-23.md`

## Offen fürs nächste Release

- **1.49.0 (2026-12-31) – Suchen auch in Einkaufsliste und Autopool, alle Plattformen.** Andi: „warum kann bei der Einkaufsliste und beim Autopool nichts durchsuchen? das bitte noch einbauen“. Strg+F bzw. ⋮ → „Suchen“ im Editor, Tab und Notizzettel; Details + Falle README „Suchen mit Strg+F“. Keine neuen Texte, MS-Store-„Neuigkeiten“ passen unverändert. Geprüft: `test/find_test.dart` (neue Gruppe „Listen“, u. a. große Schrift 360/320 dp), Bilder angesehen, alle Tests grün; **nicht** im echten Fenster oder Emulator. Versionsfelder auf 1.49.0 (`+14900`). **Ausgeliefert 2026-12-31 auf Andis Wort („Ja, ausliefern“):** Commit b02950e, hier installiert (Hauptfenster + 4 Notizzettel wieder da), Play intern (14900, Tag `v1.49.0.0`, Store-Upload-Lauf grün) und auf sein Wort auch geschlossener Test „alpha“ (per API, ersetzt 1.48.1), Snap Rev. 77 edge (stable bleibt 73 = 1.46.0), `E:\Notizblock-1.49.0.0-Store.msix` reicht Andi ein (ersetzt 1.48.1). Auf Andis Wort („passt, gib es in die Produktion und Snap auf stable“) am selben Tag Play-Produktion (per API, 100 %, ersetzt 1.46.0) + Snap Rev. 77 stable. Offen: Google-Prüfung.

- **1.48.1 (2026-12-31) – Menü: „Einstellungen“ und „Archivieren“ getauscht, alle Plattformen.** Andi nach 1.48.0: „ich denke es wäre besser archivieren in die weitern optionen zu geben und dafür die Einstellungen gleich da hinzugeben stattdesen“. In der Übersicht steht „Einstellungen“ nicht im Notizmenü (Zahnrad oben). Alle Tests grün, Bilder und große Schrift angesehen, nicht im echten Fenster/Emulator. Versionsfelder auf 1.48.1 (`+14801`). **Ausgeliefert 2026-12-31 auf Andis Wort („Ja, ausliefern“):** Commit 763b748, hier installiert (Hauptfenster + 4 Notizzettel wieder da), Play intern (14801, Tag `v1.48.1.0`; erster Lauf scheiterte beim Abschluss an „The service is currently unavailable“, `gh run rerun <id> --failed` half), Snap Rev. 76 edge (stable bleibt 73 = 1.46.0), `E:\Notizblock-1.48.1.0-Store.msix` reicht Andi ein (ersetzt 1.48.0). Nach Andis „passt gib android auf den geschlossenen test“ am selben Tag auch geschlossener Test „alpha“ (per API, ersetzt 1.46.0). Offen: Google-Prüfung; Play-Produktion (steht auf 1.46.0) und Snap stable auf sein Wort.

- **1.48.0 (2026-12-31) – Menü einer Notiz aufgeräumt, „Suchen“ auch am PC, alle Plattformen.** Andi: „möchte am Desktop auch das suchen in dem drei punkte Menü weil vielleicht nicht jeder strg f kennt. und das Menü gehört aufgeräumt. vielleicht kann man da ein paar punkte noch in ein Untermenü geben“. Gemeinsames `lib/widgets/note_menu.dart` für ⋮ (Editoren, Notizzettel), langes Drücken und Rechtsklick; Untermenü „Weitere Optionen“. Details README „Menü einer Notiz“. Keine neuen Texte. Geprüft: `test/note_menu_test.dart`, Notizzettel-Menü in allen Sprachen bei großer Schrift, Bilder hell/dunkel angesehen, alle Tests grün; **nicht** im echten Fenster oder Emulator. Versionsfelder auf 1.48.0 (`+14800`). **Ausgeliefert 2026-12-31 auf Andis Wort („ja“):** Commit 602a361, hier installiert (Hauptfenster + 4 Notizzettel wieder da), Play intern (14800, Tag `v1.48.0.0`, Store-Upload-Lauf grün; Android springt von 1.46.0 direkt auf 1.48.0), Snap Rev. 75 edge (stable bleibt 73 = 1.46.0), `E:\Notizblock-1.48.0.0-Store.msix` reicht Andi ein (ersetzt 1.47.0). Offen: Andis Test, danach Play-Produktion und Snap stable auf sein Wort.

- **1.47.0 (2026-12-31) – Suchen mit Strg+F, am Handy ⋮ → „Suchen“, alle Plattformen.** Andi: „mir fehlt beim Notizblock aw noch strg+f für suchen“. Übersicht: öffnet die vorhandene Suche; Textnotiz und Notizzettel: Suchleiste mit Trefferzahl, Enter/F3 weiter, Esc zurück in den Text. Details README „Suchen mit Strg+F, am Handy im ⋮-Menü“. 2 neue Texte in 25 Sprachen. Geprüft: `test/find_test.dart` (u. a. Notizzettel 320 px bei 1,5 und Android-14-Kurve, de + ar), Bilder hell/dunkel angesehen; **nicht** im echten Fenster. Versionsfelder auf 1.47.0 (`+14700`). **Ausgeliefert 2026-12-31 auf Andis Wort („Ja, ausliefern“) für Windows + Linux:** Commit 067fd9f, hier installiert (Hauptfenster + 4 Notizzettel wieder da), Snap Rev. 74 edge (stable bleibt 73 = 1.46.0), `E:\Notizblock-1.47.0.0-Store.msix` reicht Andi ein. Danach Andi: „die suche soll auch auf android verfügbar sein da halt im drei punkte menü“ → Menüpunkt nur auf Android, darum gelten die Windows-/Linux-Pakete weiter. Emulator (eigene Tastatur, `font_scale 2.0`, 3 Tasten): ⋮ → Suchen, Pfeile, Eingabetaste, Zurück geprüft. Android bekam die Suche erst mit 1.48.0. MS-Store-„Neuigkeiten“: neue Zeile (26 Einträge, direkt in `store/store-texte.json`).

- **1.46.0 (2026-12-28) – Frühere Versionen: Abweichung und aktueller Stand sichtbar, alle Plattformen.** Andi: „Es sollte noch angezeigt werden bei den früheren Versionen wo die Abweichung entstanden ist und was aktuell angezeigt wird“. Liste kennzeichnet „Aktuell angezeigt“, „Abweichende Fassung“, „Letzter gemeinsamer Stand“; geöffnete Version hebt Unterschiede zur aktuellen Notiz hervor. Details + Grenzen (alte Snapshots) README „Frühere Versionen“. 6 neue Texte in 25 Sprachen. Geprüft: `test/version_history_test.dart` (u. a. große Schrift in allen Sprachen), Bilder hell/dunkel angesehen; **nicht** mit echtem Drive zwischen zwei Geräten. Versionsfelder auf 1.46.0 (`+14600`). **Ausgeliefert 2026-12-28 auf Andis Wort („Ja“):** Commit aa4064f, hier installiert (Hauptfenster + 4 Notizzettel wieder da), Play intern (14600, Store-Upload-Lauf grün), am selben Tag auf Andis Wort auch geschlossener Test „alpha“ (per API, ersetzt 1.43.0), Snap Rev. 73 edge, `E:\Notizblock-1.46.0.0-Store.msix` reicht Andi ein (ersetzt 1.45.0). Auf Andis Wort („passt gehe in produktion und snap auf stable“) am selben Tag Play-Produktion (per API, 100 %, ersetzt 1.45.0) + Snap stable. Offen: Google-Prüfung; ob ein echter Konflikt zwischen zwei Geräten mit 1.46.0 ausprobiert wurde, hat Andi nicht gesagt. MS-Store-„Neuigkeiten“: neue Zeile (26 Einträge), direkt in `store/store-texte.json` – `scripts/store_texte.py` NICHT laufen lassen, seine `release`-Texte stehen noch auf 1.38 und überschreiben die JSON.

- **1.45.0 (2026-12-27) – Dateisicherung wahlweise mit Passwort, alle Plattformen.** Andi: „so das beide Sachen möglich sind einmal ohne Verschlüsselung und einmal mit“. Schalter „Mit Passwort verschlüsseln“ im Dialog beim Sichern (Standard aus), Einlesen fragt das Passwort ab. AES-256-GCM + PBKDF2, Format mit Python gegengeprüft, Details README „Sicherung in eine Datei“. Ausgeliefert 2026-12-27 auf Andis Wort: Commit c07989f, hier installiert, Play intern (14500), Snap Rev. 72 edge, `E:\Notizblock-1.45.0.0-Store.msix` (ersetzt 1.44.0). Nach Andis Test („klappt“) am selben Tag Play-Produktion (per API, 100 %) + Snap stable. Offen: Google-Prüfung, danach beantwortet Andi die Bewertung; MSIX reicht er ein.

- **1.44.0 (2026-12-27) – Sicherung in eine Datei ohne Google Drive, alle Plattformen.** Anlass: Play-Bewertung (4 Sterne, 22.12.): „Eine Backup Funktion ohne Google Drive (Backup Export) ist mMn essentiell“. Einstellungen → „Sicherung ohne Google Drive“, Details README. Enthält auch den Konflikt-Fix unten (1.43.1 wurde nie ausgeliefert, Andi hat den Bau gestoppt). Ausgeliefert 2026-12-27 auf Andis Wort: Commit 89459ae, hier installiert, Play intern (14400), Snap Rev. 71 edge, `E:\Notizblock-1.44.0.0-Store.msix`. Offen: Dateidialoge am Handy/PC/Linux in echt prüfen, Produktion/stable auf sein Wort, danach die Bewertung beantworten.

- **Falscher Konflikt nach abgebrochenem Upload (1.43.1, 2026-12-27):** alle Plattformen (gemeinsamer Code), wirken muss es vor allem am Handy. Details `docs/archiv/stolpersteine.md`, Eintrag „Eigener Upload ohne gespeicherte Basis“.

- **1.43.0 (2026-12-24) – Einkaufsliste: Vorschläge aus „Erledigt“, alle Plattformen.** Andi: „Ich möchte das Vorschlag die schon unten in der liste sind beim reinschreiben erscheinen bei der Einkaufsliste“. Beim Tippen stehen bis zu vier passende erledigte Artikel direkt unter der Zeile, Antippen (PC auch ↓ + Enter) holt sie samt Menge hoch. Details + Fallen README „Einkaufsliste: Vorschläge“. Keine neuen UI-Texte. Geprüft: Widget-Tests für Touch und Maus/Tasten, Vorschläge über der Handy-Tastatur hoch und quer, große Schrift (360/308 dp, 1,5 und Android-14-Kurve, Bilder angesehen), alle 539 Tests grün. **Nicht** im Emulator oder echten Fenster angesehen. Versionsfelder auf 1.43.0 (`+14300`), MS-Store-„Neuigkeiten“: neue Zeile (26 Einträge). **Ausgeliefert 2026-12-24 auf Andis Wort („Ja“):** Commit `d48d4e8`, hier installiert (1.43.0.0, Hauptfenster + 4 Notizzettel wieder da), Play **interner Test** (Tag `v1.43.0.0`, Store-Upload-Lauf grün), Snap Rev. **70** in **edge**, nach Andis „Ja passt“ am selben Tag auch **stable** und Play-**Produktion** (per API, Track production = 14300, ersetzt 1.42.0; geschlossener Test „alpha“ auf Andis Wort ebenfalls 1.43.0), Store-MSIX `E:\Notizblock-1.43.0.0-Store.msix` reicht Andi ein (ersetzt die 1.42.0-MSIX). Play-Eintrag am 2026-12-24 auf Andis Wort in allen 25 Sprachen hochgeladen (`scripts/play_listing.py`, 29 Play-Einträge mit Texten + Bildern, zurückgelesen: stimmt; vorher nur Deutsch). Offen: Google-Prüfung von 1.43.0 und Eintrag.

- **1.42.0 (2026-12-16) – Eigene Wörter entfernen, alle Plattformen.** Andi: „Es soll in den Einstellungen noch eine Möglichkeit geben die selbst gespeicherten Wörterbuchwörter zu bereinigen falls man ein falsche hinzugefügt hat“. Einstellungen → Design → „Eigene Wörter“ (nur mit eingeschalteter Prüfung) → Liste mit Papierkorb (`lib/screens/spell_words_screen.dart`, 4 neue Texte in 25 Sprachen). `spell_words.txt` ist jetzt ein Protokoll mit Zeitpunkten (`-Wort` = entfernt), Drive-Datei mit `added`/`removed`, je Wort gewinnt die jüngste Änderung aller Geräte (liest 1.41.0-Dateien, Übergang siehe README). Hunspell lädt nach einem Entfernen neu (`Hunspell_remove` würde das Wort verbieten). **Windows:** Zeile aus `%APPDATA%\Microsoft\Spelling\neutral\default.dic` (`windows/runner/user_dictionary.cpp`), **nicht** `ISpellChecker2::Remove` – ausprobiert: das trägt das Wort in die Ausschlussliste `default.exc` ein (danach überall rot, auch im Windows-Editor und bei Wörtern, die Windows kennt). Je Entfernen nur einmal je Gerät (`spell_words_forgotten.txt`). Details README „Rechtschreibprüfung“. Geprüft: `spell_words_test.dart` (29 Fälle: Protokoll, Abgleich, 1.41.0-Übergang, zwei Geräte entfernen/wieder aufnehmen, Windows einmal je Gerät, Seite mit Löschen), WSL mit echtem Hunspell (24, neu: entfernt → wieder rot, „Haus“ bleibt richtig), alle 517 Tests grün, große Schrift: Zeile + Seite in allen 25 Sprachen (1,5 und Android-14-Kurve), Bilder angesehen; **echter Windows-Runner** mit Wegwerf-Einstieg (`--sticky-note`, eigene Wortliste im Scratchpad): Unsinnswort aufnehmen → richtig, entfernen → wieder rot und aus `default.dic`, „Haus“ bleibt richtig; Andis Windows-Wörterbuch vorher gesichert und danach Byte für Byte gleich. (Dabei: Die erste Probe mit `ISpellChecker2::Remove` hatte „Zqxwvyto“ in Andis `default.dic` und `default.exc` geschrieben – sofort wieder entfernt.) Versionsfelder auf 1.42.0 (`+14200`). MS-Store-„Neuigkeiten“: neue Zeile (26 Einträge). **Ausgeliefert 2026-12-16 auf Andis Wort („Ja, ausliefern“):** Commit `bf459e0`, hier installiert (1.42.0.0, Hauptfenster + 4 Notizzettel wieder da, Windows-Wörterbuch unverändert), Play **interner Test** (Tag `v1.42.0.0`, Store-Upload-Lauf grün), Snap Rev. **69** in **edge**, auf Andis Wort („Snap auf stable schieben“) am selben Tag auch **stable** (Store: stable + edge = 1.42.0.0, Rev. 69), Store-MSIX `E:\Notizblock-1.42.0.0-Store.msix` reicht Andi ein (ersetzt alle älteren MSIX auf E:). Offen: echter Abgleich zwischen Andis Geräten (Entfernen wandert mit); Play-Produktion auf sein Wort.

- **1.41.0 (2026-12-16) – Eigene Wörter über Google Drive, alle Plattformen.** Andi: „wäre noch gut wenn sich das Wörterbuch auch über drive synct das ich das wort nur einmal hinzufügen muss“. `spell_words.txt` im App-Ordner jetzt auf allen Plattformen (`lib/services/spell_words.dart`), Windows schreibt beim Aufnehmen zusätzlich dorthin; Abgleich mit `spell_words.json` im Drive-Ordner als Vereinigung (nur anhängen, Download gescheitert → kein Upload), sofort nach neuem eigenem Wort, sonst höchstens alle 5 min je Prozess; `SpellingService` lässt die Wörter auf allen Plattformen aus (Windows kennt nur die dort aufgenommenen) und prüft nach dem Abgleich neu. Vor 1.41.0 unter Windows aufgenommene Wörter stehen nur im Windows-Wörterbuch und wandern nicht mit. Details README „Rechtschreibprüfung“. Geprüft: `test/spell_words_test.dart` (15 Fälle: zwei Geräte über eine Drive-Datei, gescheiterter Download, Abstand, Windows-Aufnahme per Kanal-Attrappe, Prüfung lässt Wörter aus), alle 452 Tests grün, WSL-Hunspell-Tests (23) grün. **Nicht** mit echtem Drive zwischen zwei Geräten ausprobiert. Große Schrift: keine neue Oberfläche. MS-Store-„Neuigkeiten“: neue Zeile (25 Sprachen). Versionsfelder auf 1.41.0 (`+14100`). **Ausgeliefert 2026-12-16 auf Andis Wort („Ja, ausliefern“):** Commit `11b59fa`, hier installiert (1.41.0.0, Hauptfenster + 4 Notizzettel wieder da), Play **interner Test** (Tag `v1.41.0.0`, Store-Upload-Lauf grün), Snap Rev. **68** in **edge** (stable weiter 62 = 1.38.1.0), Store-MSIX `E:\Notizblock-1.41.0.0-Store.msix` reicht Andi ein (ersetzt alle älteren MSIX auf E:). Offen: echter Abgleich zwischen Andis Geräten; Snap stable und Play-Produktion auf sein Wort.

- **1.40.5 (2026-12-16) – Fehlerbehebung Rechtschreibung, nur Android + Linux (Hunspell).** Andi in der Zorin-VM (Snap edge 1.40.4, Bild): „bei zorin ist auch nichts unterwellt“ – Text „halo halo Audio predigt test“. Im gebauten Snap 1.40.4 in WSL nachgestellt: Prüfung läuft („Fehlr“, „Notitzblock“ rot), aber „halo“ und „test“ sind Englisch und galten seit 1.40.3 als richtig („predigt“ ist ein Zeitwort, richtig). Windows (`ISpellChecker` de-AT, Wegwerf-Probe) streicht „halo“, „test“, „the“, „house“ an, nicht „Halo“, „Audio“, „Doomsday“. Jetzt: im Deutschen gilt Englisch nur großgeschrieben (`secondLanguageApplies` in `lib/services/hunspell.dart`), andere Sprachen unverändert. Preis: „sorry“, „nice“, „happy“, „easy“ klein werden rot (Windows kennt sie). Details README „Rechtschreibprüfung“. Geprüft: `spell_check_hunspell_test.dart` in WSL mit echtem Hunspell (23 Fälle, Andis Zorin-Text → genau „halo“, „halo“, „test“; Andis Handy-Notiz „Plan“ weiter ohne Linie), alle 437 Tests grün. Große Schrift: keine neue Oberfläche. Windows bleibt 1.40.4 (eigene Prüfung von Windows). Versionsfelder auf 1.40.5 (`+14005`). **Ausgeliefert 2026-12-16 auf Andis Wort („ja …“):** Commit `2b6b21c`, Play **interner Test** (Tag `v1.40.5.0`, Store-Upload-Lauf grün), Snap Rev. **67** in **edge** (stable weiter 62 = 1.38.1.0); gebauter Snap vorher in WSL angesehen (halo/test/Fehlr/Notitzblock rot, Audio/predigt/Doomsday/Halo nicht). Offen: Andis Blick in der Zorin-VM; Snap stable und Play-Produktion auf sein Wort.

- **1.40.4 (2026-12-16) – „(Test)“ weg, alle Plattformen.** Andi: „das Formatierungen wird als Test bemerkt in den Einstellungen und die Rechtschreibprüfung nicht … ich habe den Eindruck beides funktioniert … vielleicht sollte man das test einfach weglassen bei beiden“. Einstellungen → Design: „Textformatierung“ ohne „(Test)“, im Untertitel fällt nur „Testfunktion:“ weg (Hinweis auf Vorschau/Drucken/ältere Versionen bleibt), 25 Sprachen, `app_sr_Latn.arb` per `scripts/sr_latn.py`. Store-Texte erwähnen die Formatierung nicht. Alle 436 Tests grün (`text_scale_languages_test` mit beiden Schaltern in allen Sprachen). Versionsfelder auf 1.40.4 (`+14004`). **Ausgeliefert 2026-12-16 auf Andis Wort („Jetzt ausliefern“):** Commit `e2a1cdf`, hier installiert (1.40.4.0, Hauptfenster + 4 Notizzettel wieder da), Play **interner Test** (Tag `v1.40.4.0`, Store-Upload-Lauf grün), Snap Rev. **66** in **edge** (stable weiter 62 = 1.38.1.0), Store-MSIX `E:\Notizblock-1.40.4.0-Store.msix` reicht Andi ein (ersetzt alle älteren MSIX auf E:). MS-Store-„Neuigkeiten“ unverändert. Offen: Snap stable und Play-Produktion auf Andis Wort.

- **1.40.3 (2026-12-16) – Fehlerbehebung Rechtschreibung, nur Android + Linux (Hunspell).** Andi am Handy (Bild seiner Notiz „Plan“): „sowas wie Audio ist ja schon ein eingedeutschtes Wort und auch in der Windows App wird Doomsday erkannt. also da muss man noch nachbessern“ – rot waren „Audio“, „Do“, „Doomsday“. Jetzt gilt zusätzlich als richtig: Abkürzung ohne Punkt (Wörterbuch kennt „bzw.“), Englisch als Zweitsprache (`fallbackDictionaries`, en_US + en_GB) und deutsche Zusammensetzungen aus bekanntem Wort + Hauptwort (`isGermanCompound`, „Sabbatschule“, „Notizzettel“; Zeitwort als zweiter Teil zählt nicht → „Wasserkaufen“ bleibt rot). Details README „Rechtschreibprüfung“. Geprüft: `spell_check_hunspell_test.dart` in WSL mit echtem Hunspell (22 Fälle, neu: Andis Notiz ohne Linie, Tippfehler bleiben rot, Französisch bekommt Englisch, Englisch nicht Deutsch), alle 436 Tests grün; **Emulator** (Profil-x64, read-only): Andis Notiz ohne Linie, nur „Fehlr“, „Notitzblock“, „falsh“, „Wasserkaufen“ rot, langes Drücken → „Fehl / Fehler / Fehle / Fehlt“, entpackt de_AT + en_US + en_GB (3,2 MB). Große Schrift: keine neue Oberfläche. Windows bleibt 1.40.2 (eigene Prüfung von Windows). Versionsfelder stehen auf 1.40.3 (`+14003`). **Ausgeliefert 2026-12-16 auf Andis Wort („Ja, ausliefern“):** Commit `c82ccdf`, Play **interner Test** (Tag `v1.40.3.0`, AAB 102,6 MB, Store-Upload-Lauf grün), Snap Rev. **65** in **edge** (stable weiter 62 = 1.38.1.0). Offen: Andis Test am Handy; Snap stable und Play-Produktion auf sein Wort.

- **1.40.2 (2026-12-16) – Fehlerbehebung Editor + Notizzettel, alle Plattformen (gemeinsamer Code).** Andi am PC: (1) „wenn ich in das Notizenfeld irgendwo unten hin klicke dann komm ich nicht rein“ – das Feld war nur 10 Zeilen hoch → `FillDownColumn` (Feld bis zum unteren Rand). (2) „bei dem Zurückbutton … schaut so aus als würde das mit der Sicherung kollidieren … sollte einfach das letzte Wort retour machen, am besten relativ viel“ → Ursache: Editor übernahm nach jedem Speichern/Abgleich den Provider-Stand als „Fremdänderung“, wenn das Feld keinen Fokus hatte (Klick auf den Knopf nahm ihn) – Rückgängig wurde überschrieben; dazu nur Schritte je Tipp-Pause, höchstens 50. Jetzt `EditHistory` (`lib/utils/edit_history.dart`) für Editor und Notizzettel: Wort für Wort, bis 1000 Schritte, Strg+Z/Y gleicher Verlauf, Marke an der geänderten Stelle, Fokus bleibt. Details `docs/archiv/stolpersteine.md` (3 neue Einträge unter Editor). Geprüft: `test/undo_test.dart` (13 Fälle, die 4 Bildschirm-Tests scheitern gegen den alten Code, u. a. Feld zeigt nach `loadNotes` wieder den alten Stand), alle 434 Tests grün, große Schrift (`text_scale_test`, Editor bei 1,5 und Android-14-Kurve) ohne Befund – keine neue Beschriftung. Nicht im echten Fenster angesehen. Android war 1.40.1, Windows 1.39.0, Linux 1.40.0 → alle bekommen 1.40.2 (`+14002`). MS-Store-„Neuigkeiten“: neue Zeile zu Rückgängig/Klick (25 Sprachen). **Ausgeliefert 2026-12-16 auf Andis Wort („ja installieren und auf snap edge und android auf internten test“):** Commit `c717e21`, hier installiert (1.40.2.0, Hauptfenster + 4 Notizzettel wieder da), Play **interner Test** (Tag `v1.40.2.0`, Store-Upload-Lauf grün), Snap Rev. **64** in **edge** (stable weiter 62 = 1.38.1.0), Store-MSIX `E:\Notizblock-1.40.2.0-Store.msix` reicht Andi ein (ersetzt die 1.38.x/1.39.0-MSIX). Offen: Andis Rückmeldung am PC; Snap stable und Play-Produktion auf sein Wort.

- **1.40.1 (2026-12-16) – nur Android: Rechtschreibprüfung mit Hunspell statt Gboard.** Andi nach
  1.39.0 am Handy: „da wird nichts unterwellt“ (Schalter an, Phone-Connect-Tastatur). Ursache im
  Emulator nachgestellt: Gboards Prüfung antwortet nur, solange Gboard die aktive Tastatur ist
  („Failed to reset decoder“), Flutter zeigt den Schalter trotzdem. Jetzt wie unter Linux: Hunspell
  1.7.2 (`android/app/src/main/cpp`, Gradle `externalNativeBuild`), 27 Wörterbücher im APK
  (`assets/hunspell`, aus den Ubuntu-22.04-Paketen des Snap-Baus, Lizenzen in
  `assets/hunspell-lizenzen`, APK ~28 MB größer), entpackt wird nur das der App-Sprache
  (`SpellDictionaries.kt`). `g_convert` durch `SingleByteCodec` ersetzt (am Handy gibt es kein glib),
  `spell_check_linux.dart` heißt jetzt `spell_check_hunspell.dart` (`HunspellSpellBackend`), der
  Gboard-Teil ist weg. Details README „Rechtschreibprüfung“. Andi wählte „fest einbauen“ statt
  Wörterbuch bei Bedarf laden. Geprüft: `test/spell_check_hunspell_test.dart` in WSL (19 Fälle mit
  echtem Hunspell: Entpacken wie am Handy, alle 27 Wörterbücher laden und finden Unsinn, el/pl/sl über
  den neuen Codec), neuer Handy-Test „Zum Wörterbuch hinzufügen“ bei 1,5-facher Schrift; **Emulator**
  (Profil-x64, read-only) **mit eigener Tastatur** (`at.aw.tastatur`): genau „Fehlr“, „Notitzblock“,
  „rechtschreibung“, „falsh“ unterwellt, nur `de_AT` entpackt, langes Drücken → „Fehl / Fehler / Fehle /
  Fehlt“, ⋮ → „Zum Wörterbuch hinzufügen“ (schreibt `files/spell_words.txt`, Linie weg), Vorschlag
  „Notizblock“ ersetzt. Windows bleibt 1.39.0, Linux 1.40.0 (der Codec ändert dort nichts am
  Ergebnis, kommt mit dem nächsten Linux-Release). Release-APK (x64) startet und unterwellt, alle 421
  Tests grün. **Ausgeliefert 2026-12-16 auf Andis Wort („Ja, hochladen“):** Commit `197b0c3`, Play
  **interner Test** (`+14001`, Tag `v1.40.1.0`, AAB 102,6 MB statt 77 MB, Store-Upload-Lauf grün).
  Die Wörterbücher sind in `.gitattributes` als `-text` markiert (keine Zeilenend-Umwandlung).
  Offen: Andis Test am Handy mit seiner Tastatur; Play-Produktion auf sein Wort.

- **1.40.0 (2026-12-15) – Rechtschreibprüfung auch unter Linux, nur Linux.** Andi nach 1.39.0
  („Auch für Linux bauen“). Hunspell per `dart:ffi` (`lib/services/hunspell.dart`) in einem eigenen
  Isolate (`spell_check_linux.dart`); libhunspell aus der gnome-42-2204-Laufzeit, **Wörterbücher im Snap**
  (Teil `woerterbuecher`, 22 Sprachen, Snap 18 → 45 MB) – ein Snap darf `/usr/share/hunspell` nicht lesen.
  „Zum Wörterbuch hinzufügen“ → `spell_words.txt` im App-Ordner. Details README „Rechtschreibprüfung“.
  Geprüft: `test/spell_check_linux_test.dart` (14 Fälle, davon 4 mit echtem Hunspell in WSL: de/el/pl,
  eigene Wörter, Isolate), Kontextmenü-Tests auch als Linux, alle 417 Tests grün; **gebauter Snap in WSL**
  (Xvfb + mutter, de-AT): Andis Satz → genau „Notitzblock“ + „rechtschreibung“ unterwellt, beim Öffnen
  eines Tabs sofort geprüft, Rechtsklick → Vorschläge (Wortteile wie „-rechtschreibung“ gefiltert),
  Ersetzen, „Zum Wörterbuch hinzufügen“ schreibt die Wortliste. Große Schrift: keine neue Oberfläche
  (Schalter/Menü wie Windows, in den Tests). Windows/Android bleiben auf 1.39.0 (Code wirkt dort nicht).
  **Ausgeliefert 2026-12-15:** Commit `8d477f5`, Snap Rev. **63** in **edge** (Store: edge 63 = 1.40.0.0,
  stable weiter 62 = 1.38.1.0). Offen: Andis Test in der Zorin-VM, stable auf sein Wort.

- **1.39.0 (2026-12-15) – Rechtschreibprüfung, Windows + Android.** Andis
  Wunsch: „das auch die Rechtschreibung geprüft wird und es dann so unterwellt ist wie bei dem Windows
  Editor“ – „aber bitte wieder mit Schalter in den Einstellungen“. Einstellungen → Design →
  „Rechtschreibung prüfen“ (pro Gerät, Standard aus). Windows = Prüfung von Windows selbst
  (`windows/runner/spell_check.cpp`), Android = Prüfung des Handys (Gboard), Linux ohne (Schalter
  fehlt). Details README „Rechtschreibprüfung“. Geprüft: `test/spell_check_test.dart` (17 Fälle), alle
  Tests grün, Schalter bei großer Schrift in allen 25 Sprachen; **echter Windows-Runner** mit
  Wegwerf-Einstieg: findet in Andis Satz genau „Notitzblock“ und „rechtschreibung“ wie der
  Windows-Editor, Wellenlinie auch in fett/rot formatiertem Text, Kontextmenü mit „Notizblock /
  Notizblocks / Notizblocke“, „Zum Wörterbuch hinzufügen“, „Ignorieren“. **Emulator** (Profil-x64,
  read-only, Gboard): Linie und Menü beim langen Drücken gehen, aber Gboard prüfte dort mit falschen
  Sprachen (offline, deutsches Wörterbuch fehlt wohl) → Qualität am echten Handy prüfen.
  „Zum Wörterbuch hinzufügen“ ist nicht ausprobiert (hätte Andis Windows-Wörterbuch verändert).
  Name `SpellingService`, weil Flutter selbst eine Klasse `SpellCheckService` hat.
  Linux bleibt auf 1.38.1. Beim Ausliefern MS-Store-„Neuigkeiten“ (`store/store-texte.json`) anpassen.
  **2026-12-15 auf Andis Wort („Ja, installieren“) nur hier lokal installiert** (`Release.ps1 -Plattform
  Windows -SkipRelease -Force`, 1.39.0.0, nicht committet; alle 4 Notizzettel wieder da). Ändert sich bis
  zum Ausliefern noch etwas, als Test-MSIX 1.39.0.1 installieren (wie bei 1.38.0).
  **Ausgeliefert 2026-12-15 auf Andis Wort („ok passt … auf edge und in den internen test“):** Commit
  `b2c9e3e`, Play **interner Test** (`+13900`, Tag `v1.39.0.0`, Store-Upload-Lauf grün), Store-MSIX
  `E:\Notizblock-1.39.0.0-Store.msix` reicht Andi ein (ersetzt die 1.38.x-MSIX; MS-Store-„Neuigkeiten“:
  Rechtschreibprüfung + Tab-Modus, 25 Sprachen). Windows hier schon 1.39.0.0 (gleicher Code). **Kein Snap:**
  Linux hat die Prüfung nicht, „edge“ an Andi zurückgefragt. Offen: Gboard-Qualität am echten Handy,
  „Zum Wörterbuch hinzufügen“ bei Andi, Play-Produktion auf sein Wort.

- **1.38.1 (2026-12-15) – Fehlerbehebung Windows + Linux.** Andi testete 1.38.0
  (Snap stable) in seiner Zorin-VM: „nach dem Neustart sind ein Widget und das Hauptfenster in Vollbild …
  merkt sich nicht mehr die Fenstergröße von den Widget und auch beim Tab-Modus das Tab ohne einer Notiz
  war weg“. (1) **Linux, Zettel:** Runner-Größe 1280×720 wurde auf dem schmalen VM-Bildschirm zugeschnitten
  und gespeichert → Runner legt Zettel jetzt mit 320×340 an (Stolpersteine „Zettel ging nach dem Neustart
  bildschirmbreit auf“). Andis schon falsch gespeicherter Zettel „Hyper V“ bleibt groß, bis er ihn einmal
  verkleinert. (2) **Linux, Hauptfenster:** merkt sich jetzt Lage, Größe und „maximiert“ wie unter Windows
  (`linux/runner/window_placement.cc`, README „Fensterlage unter Linux“). (3) **Windows + Linux, Tab-Modus:**
  ein leerer neuer Tab bleibt über den Neustart (`tabs.json`: `{"neu": Typ}` + `activeIndex`, liest Dateien
  von 1.38.0). Geprüft: in WSL nachgestellt (Xvfb 1024×768 + Mutter, Zettel mit 0/1/3 s Hänger, Hauptfenster
  über 8 Starts inkl. maximiert und Lage außerhalb des Bildschirms), alle 388 Tests grün. Große Schrift:
  keine sichtbare Oberfläche geändert. Android bleibt auf 1.37.2. **Ausgeliefert 2026-12-15 auf Andis Wort
  („Ja, ausliefern“):** Commit `658458a`, hier installiert (1.38.1.0, alle 4 Notizzettel wieder da),
  Store-MSIX `E:\Notizblock-1.38.1.0-Store.msix` reicht Andi ein (ersetzt die 1.38.0-MSIX; Neuigkeiten
  unverändert, Tab-Modus), Snap Rev. **62** in **edge**; nach Andis Test in der Zorin-VM („passt in der VM, auf
  stable“) am selben Tag auch **stable** (Store: stable + edge = 1.38.1.0, Rev. 62). Offen: Andi reicht
  die Store-MSIX ein.

- **1.38.0 (2026-12-14) – Tab-Modus, Windows + Linux.** Andis Wunsch: „Tab Modus … vom Prinzip so wie
  der Editor bei W11 … die einfachen Funktionen beibehalten und nicht zu kompliziert“. Einstellungen →
  Desktop → „Tab-Modus“ (pro Gerät, Standard aus): oben fest „Alle Notizen“ (gewohnte Übersicht), je
  offene Notiz ein Reiter, „+“, ×/Mittelklick/Strg+W, Strg+T, Strg+Tab, offene Tabs beim nächsten Start
  wieder da. Details README „Tab-Modus“, Fallen in den Stolpersteinen. Geprüft: `test/tabs_test.dart`
  (9 Fälle), Leiste bei großer Schrift (`text_scale_test.dart`, normal/1,5/Android-14-Kurve), alle 384
  Tests grün, Bildschirmfotos hell/dunkel per Wegwerf-Test angesehen. Android: Der gemeinsame Code wirkt
  nur im Tab-Modus (den es dort nicht gibt) → bleibt auf 1.37.2 und springt beim nächsten Android-Release
  mit. **2026-12-14 auf Andis Wort („mach mal nur hier in Windows dann schau ich mal“) nur hier lokal
  installiert** (`Release.ps1 -Plattform Windows -SkipRelease -Force`, noch nicht committet; alle 4
  Notizzettel wieder da). **Andis erste Rückmeldung (2026-12-15, als Notiz im Tab):** Überschrift viel zu
  weit unten (Platz verschwendet) → im Tab stehen Überschrift und Knöpfe jetzt in einer Zeile
  (`EditorTabHeader`, keine AppBar); „+“ soll auch vorhandene Notizen öffnen → Menü „Neu“/„Öffnen“ mit
  Suche (`tab_open_menu.dart`, auch Strg+O). 385 Tests grün, Bilder hell/dunkel angesehen, wieder nur hier
  installiert – als Test-MSIX **1.38.0.1** (`dart run msix:create --version 1.38.0.1`, pubspec bleibt
  1.38.0.0; gleiche Version mit neuem Inhalt blockiert Windows). **Ausgeliefert 2026-12-15 auf Andis Wort
  („passt, jetzt ausliefern“):** Commit `0cc329e`, Store-MSIX `E:\Notizblock-1.38.0.0-Store.msix` reicht
  Andi ein (MS-Store-„Neuigkeiten“ in `store/store-texte.json` auf den Tab-Modus umgestellt, 25 Sprachen),
  Snap Rev. **61** in **edge**. Hier NICHT neu installiert: 1.38.0.1 hat denselben Code, 1.38.0.0 wäre ein
  Downgrade; das nächste Release (≥ 1.38.1) ist ohnehin höher. Kein Tag/GitHub-Release (ohne Android).
  **Snap stable:** auf Andis Wort („ja habe es getest auf stable“, 2026-12-15) Rev. 61 nach **stable**
  (Store: stable + edge = 1.38.0.0, Rev. 61). Offen: Andi reicht die Store-MSIX ein.

- **1.37.3 (2026-12-03) – nur Linux: Notizzettel behält seine
  Größe.** Andi auf Zorin: Zettel „Ypsertal PC“ ging immer wieder mit 1280×720 auf, die
  verkleinerte Größe hielt nicht. Ursache: beschäftigter Fenstermanager beim Start → Runner-Größe
  blieb UND wurde gespeichert. Details + Nachstellen in WSL: `docs/archiv/stolpersteine.md`,
  Eintrag „Linux: Notizzettel ging immer wieder mit 1280×720 auf“. Geprüft in WSL (Mutter X11
  mit 1/3/6/15 s Hänger, ohne Hänger, Ziehen, SIGTERM/SIGKILL/Schließen, Wayland/XWayland),
  alle 372 Tests grün. Windows und Android sind nicht betroffen (Prüfung nur unter
  `Platform.isLinux`) und bleiben auf 1.37.2. **Ausgeliefert 2026-12-03 auf Andis Wort („Ja edge
  und dann gleich auch stable“):** Snap Rev. **60** in **edge** und **stable** (Store-API: 1.37.3.0),
  Commit `5bc217f`, kein Tag/GitHub-Release (nur Linux). Offen: Andis Prüfung am Zorin-Gerät.

- **1.37.2 (2026-12-02) – alle Plattformen: Widget-Fett so dick wie in der App (Android) +
  Datum in der App-Sprache (alle).** Andi nach dem Play-Update auf 1.37.1: Überschrift im Widget
  mit MiSans jetzt fett, aber dünner als im Editor („14 würde besser passen“). Zweites Test-Widget
  (Redmi mit MiSans + Emulator mit Roboto): „sans-serif-black“ (14) passt bei MiSans, ist auf allen
  anderen Handys aber viel dicker; die Strichstärke `'wght' 700` ist auf beiden genau so dick wie
  das Fett der App. Eingebaut als Stil `WidgetFett`/`WidgetFettKursiv` (`res/values-v26`),
  `TextAppearanceSpan(context, Stil)` in `WidgetFett.kt`. Emulator: Widget sieht aus wie vorher;
  alle 367 Tests grün. **Ausgeliefert 2026-12-02 auf Andis Wort („Ja, ausliefern“):** Play
  **interner Test** (`+13702`, Tag `v1.37.2.0`, Store-Upload-Lauf grün), Windows hier installiert
  (alle 4 Notizzettel wieder da), Store-MSIX `E:\Notizblock-1.37.2.0-Store.msix` reicht Andi ein,
  Snap Rev. **59** in **edge**, auf Andis Wort am selben Tag nach **stable** (Store-API: stable 59 =
  1.37.2.0). Offen: am Redmi mit MiSans prüfen; Play-Produktion auf Andis Wort.
  Dazu der Datums-Fix aus einer anderen Sitzung (Commit `71229d0`):
- **Datum in Einkaufsliste und
  Autopool folgt der App-Sprache.** Oben im Editor stand die Zeit fest deutsch („2.12. 09:21“),
  auch in einer englischen App – gefunden bei den englischen Play-Bildern (2026-12-02). Jetzt
  `DateDisplay.shortDayTime` wie im Text-Editor; `test/date_format_locale_test.dart` verbietet
  `DateFormat(…, 'de')` außerhalb von `utils/date_display.dart`. Noch fest: Datum + „Notiz“ im
  Export (`export_service.dart`).

- **1.37.1 (2026-12-01) – nur Android: Fett im Widget auch mit Xiaomis Schrift „MiSans“.** Die
  Nutzerin (Redmi Note 11 Pro) schickte Bilder: Widget-Überschrift nicht fett, Text dünn, in der App
  normal. Auf Andis Redmi Note 12S (HyperOS 2) nachgestellt: mit Schrift „MiSans“ statt „Default“
  verschwindet jedes Fett aus `textStyle`, `textFontWeight 700` und `StyleSpan(BOLD)` – also auch das
  Fett der neuen Formatierung. Test-Widget mit 15 Varianten (per USB-Debugging, danach wieder
  deinstalliert): fett bleibt nur, was die Schrift über den Familiennamen neu anfordert –
  `TextAppearanceSpan("sans-serif", BOLD)`. Eingebaut in `WidgetFett.kt`, genutzt für Überschrift
  (Notiz-Widget), Fett der Formatierung und Ordnernamen (Ordner-Widget). Eine mitgelieferte Schrift
  hilft nicht (Widgets laufen im eingeschränkten Kontext, siehe Stolpersteine). Gegenprobe im Emulator
  mit Standardschrift: sieht aus wie vorher; alle 366 Tests grün. Windows/Linux bleiben auf 1.37.0.
  **Ausgeliefert 2026-12-01 auf Andis Wort („Ja, hochladen“):** Play **interner Test** (`+13701`, Tag
  `v1.37.1.0`, Store-Upload-Lauf grün). Offen: nach Andis Play-Update auf seinem Redmi mit MiSans
  prüfen (Bildschirmfoto per USB).

- **1.37.0 (2026-12-01) – Formatierung auch im Notizzettel, im Android-Widget und für die
  Überschrift, alle Plattformen.** Andi nach 1.36.0: „am Desktop nutze ich fast nur die Widgets“
  (Notizzettel hatten keine Leiste), „warum wird es im Android-Widget nicht angezeigt“, „die
  Überschrift lässt sich nicht formatieren“. Notizzettel: Leiste unten nur im aktiven Fenster +
  Strg+B/I/U; Android-Widget: Spans in `NoteWidgetProvider`; Überschrift: eigener Teil
  `title`/`titleRuns`, Leiste wirkt auf das Feld mit dem Cursor, B dort gesperrt (immer fett).
  Hinweistext ohne „Android-Widgets“ (25 Sprachen). Geprüft: `text_format_test.dart` (26 Fälle,
  neu: Überschrift, notes.json, Notizzettel-Leiste, Editor-Überschrift), Leiste bei großer Schrift
  auch in 320 px, alle 366 Tests grün, Bildschirmfoto Notizzettel mit Leiste. **Emulator**
  (Profil-x64, read-only): Überschrift markiert → B gesperrt, kursiv + blau; „Milch“ fett + rot;
  Notiz-Widget auf den Startbildschirm gelegt → zeigt beides formatiert. **Ausgeliefert
  2026-12-01 auf Andis Wort („Ja, ausliefern“):** Play **interner Test** (`+13700`, Tag
  `v1.37.0.0`, Store-Upload-Lauf grün), Windows hier installiert (alle 4 Notizzettel wieder da),
  Store-MSIX `E:\Notizblock-1.37.0.0-Store.msix` reicht Andi ein, Snap Rev. **58** in **edge**,
  auf Andis Wort am selben Tag nach **stable** (Store-API zeigt stable 58 = 1.37.0.0).
  Offen: Andis Blick auf die Leiste im echten Notizzettel; Play-Produktion auf sein Wort.

- **1.36.0 (2026-12-01) – Textformatierung als Testfunktion, alle Plattformen.** Anlass: Mail einer
  Nutzerin („wie kann ich Schriftfarbe/Größe/Dicke verändern?“, Desktop + Handy). Andis Wunsch:
  zuerst nur als Schalter in den Einstellungen mit Warnung, weil nicht garantiert ist, dass es überall
  gleich aussieht. Einstellungen → Design → „Textformatierung (Test)“ blendet im Editor eine Leiste
  ein (fett, kursiv, unterstrichen, 6 Farben, 4 Größen, entfernen; am PC Strg+B/I/U). Speicherung und
  Verhalten: README „Textformatierung“. Dazu randlose Anzeige im Editor: ohne Leiste endet die Notiz
  über der Navigationsleiste. Geprüft: `test/text_format_test.dart` (18 Fälle: Speicherformat,
  Mitführen beim Tippen und beim Abgleich mit alter Version, Editor speichert/Rückgängig, fasst
  Einkaufsliste nicht an, Notizzettel führt mit, Nur-Lesen-Ansicht), Leiste bei großer Schrift auf
  360 dp (`text_scale_test.dart`), Strg+B und Fokus am Desktop, alle 357 Tests grün,
  Bildschirmfotos hell/dunkel angesehen (dabei gefunden: Unterstreichung im Dunkelmodus fast
  unsichtbar → Strichfarbe = Textfarbe). **Emulator** (Profil-x64, read-only): mit Gboard fett
  weitertippen, Wort markieren → rot + sehr groß, Zeile wächst mit; Leiste über 3-Tasten- und
  Gestennavigation, `font_scale 2.0` passt. Dabei gefunden: Schalter war nach App-Neustart aus –
  `SettingsStore` liest am Handy nur `_managedKeys` → Key eingetragen, neu
  `test/settings_store_keys_test.dart` prüft alle Keys. **Ausgeliefert 2026-12-01 auf Andis Wort
  („Ja, ausliefern“):** Play **interner Test** (`+13600`, Tag `v1.36.0.0`, Store-Upload-Lauf grün),
  Windows hier installiert (alle 4 Notizzettel wieder da), Store-MSIX
  `E:\Notizblock-1.36.0.0-Store.msix` reicht Andi im Partner Center ein, Snap Rev. **57** in **edge**.
  Offen: Snap stable und Play-Produktion auf Andis Wort; Rückmeldung der Nutzerin abwarten.

- **1.35.0 (2026-11-30) – 25 Sprachen, alle Plattformen (Andis Wunsch: alle öffentlichen
  Apps mit denselben Sprachen, `Apps/Sprachen-Vorgabe.md`).** Neu: cs, da, hr, hu, ro, sq,
  sk, sl, sr (kyrillisch + lateinisch), el, bg, ar. Erster Start in der Gerätesprache statt
  fest Deutsch, oberster Eintrag „Gerätesprache“. Abgleich-Fehlermeldungen kamen fest
  deutsch aus dem Dienst → jetzt `SyncFailure` + `utils/sync_text.dart`. Fest deutsche
  Texte „Als Sticky Note öffnen“ und Überschrift „Desktop“ übersetzt. Android-Widgets
  hatten nur deutsche Texte („auswaehlen“) → `scripts/android_widget_strings.py`, dazu
  `localeConfig`. MSIX meldet alle 26 Sprachcodes. Store-Texte aller Sprachen in
  `store/store-texte.json`. Geprüft: alle Tests (neu `text_scale_languages_test.dart`,
  208 Fälle), Bilder in ar/hu/el/ru angesehen. **Ausgeliefert 2026-12-01 auf Andis Wort („mache den
  Notizblock fertig“):** Play **interner Test** (`+13500`, Tag `v1.35.0.0`), Windows hier
  installiert (alle 4 Notizzettel wieder da), Store-MSIX `E:\Notizblock-1.35.0.0-Store.msix`,
  Snap Rev. **56** in **edge**. Partner Center: Einreichung 23 als Entwurf angelegt, Einträge
  en-US und de-AT (Beschreibung, Neuigkeiten, Kurzbeschreibung, 14 Merkmale) auf 25 Sprachen
  gebracht – Andi zieht die MSIX hinein und reicht ein. Das Paket meldet 26 Sprachen; die
  neuen Paketsprachen erscheinen unter „Store listings“ ohne Eintrag → entfernen (wie de-DE)
  oder später füllen. **2026-12-02 gefüllt:** Einreichung 24 (Paket 1.37.0) hat alle 24 neuen
  Sprachen per „Einträge importieren“ in der Einreichungsübersicht (Texte aus
  `store/store-texte.json`, Bilder = die des en-us-Eintrags); Andi reicht ein.
  **Erledigt 2026-12-24:** Play-Eintrag in 25 Sprachen (`scripts/play_listing.py`); geplant war er beim Heben in
  Produktion; englische Play-Bilder liegen seit 2026-12-02 in `store/en/` (Entstehung in
  `docs/store-eintrag.md`), das Skript lädt sie mit; Produktion auf Andis Wort.

- **1.34.1 (2026-11-29) – Windows + Linux: kein falscher Konflikt mehr am PC.** Andi tippte am
  PC in „Plan“ (beide Geräte vorher auf demselben Stand) und bekam am PC die rote
  Konfliktwarnung. Ursache: die Notizzettel-Fenster syncen als eigene Prozesse gleichzeitig.
  Fix: Dateisperre `SyncLock` (`lib/services/sync_lock.dart`), Details in
  `docs/archiv/stolpersteine.md`, Eintrag „Nie zwei Abgleiche gleichzeitig“. Android ist
  nicht betroffen und bleibt auf 1.34.0.
  Ausgeliefert 2026-11-29: Windows hier lokal installiert (alle 4 Notizzettel wieder da,
  Gegentest mit fremd gehaltener Sperre: 25 s kein Abgleich, danach sofort weiter),
  Store-MSIX `E:\Notizblock-1.34.1.0-Store.msix` reicht Andi ein. Snap
  1.34.1.0 auf Andis OK nach **edge** und **stable** (Rev. 55).
  Vor dem Bau musste `build/windows/x64/CMakeCache.txt` + `CMakeFiles/` weg (Cache zeigte
  noch auf MSVC 14.51).

- **1.34.0 (2026-11-06) – nur Android, mit Andis OK im internen Test (Tag `v1.34.0.0`):** Autopool-Scanner
  liest kleine und hell auf dunkel gelaserte Codes („Foto“/„Galerie“ + `CodeFinder.kt`), bietet bei
  Codes mit mehreren Angaben die Teile zur Auswahl an (Seriennummer aus dem Data-Matrix-Code einer
  HP-Dockingstation) und zoomt live mit zwei Fingern. Details: `docs/archiv/stolpersteine.md`,
  Eintrag „Autopool Scannen“. Windows/Linux bleiben auf 1.33.3 bzw. 1.33.2. Offen: Zoom am Handy
  prüfen (Emulator-Kamera zoomt nicht).

- **1.33.3 (2026-10-30) – nur Windows:** Das Hauptfenster öffnet wieder dort, wo es
  zuletzt war (vorher fest bei (10, 10), hinter Andis linker Taskleiste). Beim ersten
  Start öffnet es mittig im freien Bereich. Gemeinsamer Code `windows/runner/win32_window.cpp`
  (wie Wetter AW, Registry `HKCU\Software\AW\Fensterlage`). Notizzettel (`--sticky-note`)
  bekommen in `main.cpp` `SetRememberPlacement(false)` und merken ihre Lage weiter selbst.
  Ausgeliefert: hier lokal installiert (`Release.ps1 -Plattform Windows -SkipRelease`, alle
  4 Notizzettel wieder da), Store-MSIX `E:\Notizblock-1.33.3.0-Store.msix` reicht Andi ein.
  Android und Linux bleiben auf 1.33.2.

- **1.33.2 (2026-10-21) – Sync: keine falschen Konfliktwarnungen, alle Plattformen.**
  Andi bekam am Handy die rote Konfliktwarnung, obwohl er nur dort geändert hatte (PC
  lief mit offenen Notizzetteln). Ursache + Fix: `docs/archiv/stolpersteine.md`, Eintrag
  „Nur hochladen, was das Gerät selbst geändert hat". Am 2026-10-21 auf Andis Wort
  ausgeliefert: Play **interner Test** (`+13302`, die gespeicherte Datensicherheit ging
  damit ausdrücklich mit in die Prüfung), Snap **edge** Rev. 54, Windows hier lokal
  installiert; Store-MSIX `build\msix\Notizblock-1.33.2.0-Store.msix` reicht Andi selbst
  ein. Wirkt erst, wenn ALLE Geräte (Handy, PC, Linux-Laptop) 1.33.2 haben.
  **2026-10-22 per API in Produktion** (Andis Auftrag): Hochstufen in der Console
  scheiterte an „Track verfügt bereits über einen Versionsentwurf“ – im Track
  production lag neben dem fertigen 1.33.1 ein alter 1.33.1-Entwurf. Den Track per
  `edits.tracks.update` nur mit 1.33.2 (`completed`) gesetzt, das ersetzt den Entwurf.
  Nebenbei: `output_name` der Test-MSIX in `pubspec.yaml` steht noch auf 1.31.12.0
  (nur der Dateiname, Inhalt stimmt).

- **Autopool „Scannen" (Android) – 1.33.1 im internen Test, von Andi am Handy getestet**
  (2026-10-16): Button „Scannen" neben „Zeile hinzufügen" → Kamera → erst Inventar-,
  dann Seriennummer per Barcode → neue Zeile, das heutige Datum kommt von selbst dazu
  (zweistelliges Jahr, de „16.10.26"). In einer Cloud-Session gebaut (PR #1, per
  Fast-Forward nach `main`), lokal auf Andis Wunsch umgebaut (Cloud hatte Seriennummer
  zuerst und kein Datum). Details + Schutzmechanismen: `docs/archiv/stolpersteine.md`,
  Eintrag „Autopool Scannen". **Geprüft:** Widget-Tests mit Fake-Kamera, große Schrift
  (Test + Emulator mit `font_scale 2.0`), Release-Build x64 im Emulator: Scanner öffnet
  die Kamera, ML Kit lädt, kein Absturz (R8). **Release:** 1.33.0 (`+13300`) nur für
  Android (Scan-Knopf gibt es nur dort), Tag `v1.33.0.0`, Play intern am 2026-10-16.
  Windows/Linux bleiben auf 1.32.0. Andi hat 1.33.0 am Handy getestet: „funktioniert
  grundsätzlich". Daraus **1.33.1:** „Scannen" auch im Zeilen-Kontextmenü – überschreibt
  Nummern + Datum dieser Zeile (Duplizieren → Scannen), dazu brechen die Autopool-Menüs
  bei großer Schrift um; Tag `v1.33.1.0`, Play intern am 2026-10-16. **ML Kit bleibt**
  (Andi 2026-10-16: Diagnosedaten an Google sind ihm egal). Datenschutz-PR
  `notizblock-privacy` #1 am 2026-10-16 auf Andis Auftrag gemergt, Seite online.
  **Datensicherheit (Play Console) am 2026-10-16 angepasst und GESPEICHERT, aber noch
  NICHT eingereicht:** vorher „keine Daten erhoben“, jetzt erhoben (optional, Zweck
  Analyse, nicht geteilt, nicht nur sitzungsspezifisch): App-Info → Diagnosedaten +
  Geräte- oder andere IDs (ML Kit, Kennung pro Installation); verschlüsselt übertragen;
  Konto: keins in der App, Anmeldung mit bestehendem Google-Konto nur für Drive;
  Löschfrage (optional) leer. **Offen:** Sobald die laufende Prüfung von 1.33.1
  (geschlossener Test „Alpha“, eingereicht 2026-10-16) durch ist, unter
  „Veröffentlichungen – Übersicht“ → „1 Änderung zur Überprüfung einreichen“. Andi will
  die laufende Prüfung NICHT neu starten lassen (Einreichen während einer Prüfung bricht
  sie ab und verlängert die Wartezeit). **Achtung:** Verwaltete Veröffentlichung ist aus –
  ein neuer Upload über `Release.ps1`/Store-Upload reicht die gespeicherte Änderung
  automatisch mit ein. Bis dahin also nichts hochladen.

- **„Entwicklung unterstützen" (Android, 1.32.0) – Code fertig, Play Console fehlt noch**
  (2026-10-11): Zeile unter „Ersteller" → Dialog mit Beträgen aus Google Play Billing
  (`lib/services/support_service.dart`). **Kein PayPal-/Ko-fi-Link auf Android** – Play
  verbietet externe Zahlungen an den Entwickler (WireGuard, AnkiDroid u. a. deswegen
  beanstandet). Windows/Linux: Link auf `ko-fi.com/andreaswurzer` im Browser. Vor dem
  Release in der Play Console: (1) Zahlungsprofil/Händlerkonto, (2) EU-Händlerstatus
  (Adresse + Telefon werden öffentlich – Andi holt eigene SIM), (3) AAB mit der neuen
  BILLING-Berechtigung in den internen Test laden, (4) In-App-Produkte
  `support_small`/`support_medium`/`support_large` anlegen + aktivieren, (5) mit
  Lizenztester kaufen (wird nicht abgebucht). Ohne Produkte meldet der Dialog nur
  „gerade nicht möglich".
  **Stand 2026-10-12:** (1) Zahlungsprofil besteht, (3) AAB 1.32.0 im internen
  Test, (4) alle drei Produkte aktiv (Play Console → Notizblock → Mit Google Play
  monetarisieren → Produkte → **Einmalkaufprodukte**; Kaufoption `kaufen`,
  „Abwärtskompatibel“, 174 Länder, de + en-US): 1,99 / 4,99 / 9,99 € in AT/DE.
  **Falle:** Der Bulk-Preis wird als NETTO genommen (1,99 → 2,39 € in AT) –
  deshalb 1,65 / 4,16 / 8,33 eingegeben. Lizenztester = Liste „Intern Tester nur
  Ich“. (5) Testkauf durch Andi hat funktioniert (2026-10-12). Offen: (2)
  EU-Händlerstatus (in der Console nicht gefunden, Richtlinienstatus ohne
  Probleme; Play-Eintrag zeigt Name/E-Mail/Adresse, keine Telefonnummer),
  15-%-Servicegebühr: von Andi angemeldet (2026-10-12).
  **ACHTUNG Adresse:** Sobald ein privates Konto über Play Geld verdient, zeigt
  Google die volle Anschrift aus dem Zahlungsprofil öffentlich im Store-Eintrag
  („App-Support“ → „Informationen zum Entwickler“). Andi will das nicht und
  sieht sich nicht als Händler (Hobby). Entscheidung 2026-10-12: Play-Käufe
  bleiben, die Adresse ist relativ versteckt. Andere öffentliche Adresse wäre im
  Zahlungscenter → Einstellungen → „Öffentliches Händlerprofil“ →
  „Informationen zum Unternehmen“ möglich (Google: „Adresse des Unternehmens
  oder private Adresse“), muss aber eine echte, erreichbare Anschrift sein.
  Produktion von 1.32.0 auf Android erst auf Andis Wort.

- **Notizzettel-Fenster folgen jetzt der App-Sprache – erledigt im Code für 1.32.0**
  (2026-10-11): `stickyLocale` in `sticky_note_screen.dart` liest die Sprache aus
  `settings.json` (vor runApp + bei jedem Abgleich, Sprachwechsel greift live),
  alle Sticky-Texte über l10n, Datum über `DateDisplay`. Unter Linux/Xvfb
  geprüft (en/fr). Das 5. englische MS-Store-Bild (Einkaufsliste als
  Notizzettel) ist gemacht: `store/windows/en/windows_en_5.png` (2026-10-12).
  Andi lädt es mit der 1.32.0-MSIX im Partner Center hoch.

- **Linux/Snap: „In Datei drucken" über den System-Druckdialog scheitert** (gemeldet
  von Andi am 2026-08-23 auf Zorin, Snap-Build). Symptom: Der GTK-Speichern-Dialog
  kann den Zielordner nicht öffnen — `Error opening directory '/home/andi/Dokumente':
  Permission denied` — und die App meldet danach
  `Export fehlgeschlagen: Fehler beim Öffnen der Datei »/home/andi/Dokumente/Ausgabe.pdf«:
  Permission denied`.
  **Wichtig zur Abgrenzung:** Der *eigene* PDF-Export der App (Menü „Exportieren")
  funktioniert auf Linux normal — nur der Weg über den **System-Druckdialog**
  bricht ab. Deshalb ist es Andi lange nicht aufgefallen. Kein kritischer Fehler,
  aber beim nächsten Release beheben.
  **Erste Schritte zur Eingrenzung** (noch nicht gemacht, nicht raten):
  `snap connections notizblock-aw` → ist `home` verbunden? Dann in der Sandbox
  gegenprüfen (`snap run --shell notizblock-aw`, dort `ls /home/andi/Dokumente`),
  und testen, ob ein anderes Ziel (z. B. `~/Downloads`) klappt. Falls es an der
  strikten Confinement-Grenze liegt, ist der saubere Weg der
  xdg-desktop-portal-Dialog statt des GTK-Choosers **innerhalb** der Sandbox —
  vergleichbar zum zenity-Problem in [[pdf-zu-bild-projekt]].

## Anpassen / prüfen ‹von Andi›

- **applicationId / Package-Name:** **`at.aw.notizblock`** (finale Play-Store-Identität, in `android/app/build.gradle.kts`). Interner Kotlin-Namespace bleibt bewusst `com.example.notizblock` (die 3 Klassen unter `kotlin/com/example/notizblock/`) – für OAuth/Store zählt nur die applicationId.
- **Android Google-OAuth:** Cloud-Projekt `445597891658`, OAuth-Client Typ „Android" mit Paketname `at.aw.notizblock` + Debug-SHA-1 `61:7D:C8:19:42:12:32:FC:71:B4:48:16:26:B7:BD:BC:FE:D5:F0:60`. `google_sign_in` matcht über Paketname+SHA-1, KEIN client_id/secret in der App nötig. **Für Release/Play Store:** zusätzlich den Play-App-Signing-SHA-1 als weiteren Android-OAuth-Client (gleicher Paketname) anlegen (ein Android-Client = 1 Paket + 1 SHA-1, mehrere Zertifikate = mehrere Clients).
- **Play-Store-Onboarding (Internal Testing, kein 12-Tester-Zwang):** Upload-Keystore unter `C:\Users\awurz\keys\upload-keystore.jks` (Alias `upload`, Passwort nur in Andis Passwort-Manager – NICHT in Git/Docs), verdrahtet über `android/key.properties` (gitignored; build.gradle.kts fällt ohne die Datei auf Debug-Keys zurück). Upload-Key-SHA-1: `E3:C5:A3:8B:B7:99:10:1D:32:33:ED:D7:81:2C:4B:B3:AB:5B:62:CD`. Release: `flutter build appbundle --release` → AAB unter `build/app/outputs/bundle/release/app-release.aab` (Play will AAB, nicht APK). `versionCode` = die Build-Nummer `+N` in pubspec `version:` (eine reine Ganzzahl, **muss** pro Upload streng steigen, unabhängig vom Versionsnamen – kann also nicht „25.3" sein). **Schema ab 1.25.3:** `major*10000 + minor*100 + patch` → 1.25.3 = `12503`, 1.25.4 = `12504`, 1.26.0 = `12600` (so spiegelt der Code die Version wider). Davor lief eine fortlaufende Zählung (…, 25, 26); der Sprung auf 12503 ist ok, weil nur „größer als zuletzt" zählt. **Play App Signing:** Play re-signt mit eigenem Schlüssel (Zertifikat `CN=Android, O=Google Inc.`) → für den Login im Play-Build zählt der **Play-App-Signing-SHA-1** (Play Console → Test & Veröffentlichung → Einrichtung → App-Integrität), nicht der Upload-Key-SHA-1 (den nutzt kein installiertes App). Konkreter Play-App-Signing-SHA-1 dieser App: `83:7D:6A:A1:31:A2:2C:3D:06:93:3E:45:E3:26:7D:43:96:21:95:7C` (per `apksigner verify --print-certs` aus der vom Store gezogenen APK ausgelesen). **WICHTIG – Symptom bei fehlender/falscher Registrierung:** `PlatformException(..., UnregisteredOnApiConsole, ...)` beim ersten Drive-Request („Fehler beim Ordner erstellen" / „Sync Fehler"). Die Basis-Anmeldung (E-Mail/Profil) klappt trotzdem (lenient), nur der Drive-Scope-Token wird verweigert → Sync rot/durchgestrichen, sieht fälschlich nach „ausgeloggt" aus. Fix ist reine Cloud-Config: Android-OAuth-Client mit Paketname `at.aw.notizblock` + genau diesem SHA-1 anlegen (SHA-1 eines bestehenden Android-Clients ist nicht editierbar → ggf. neuen Client anlegen). NICHT mit dem 1-h-Access-Token-Bug verwechseln. Datenschutzerklärung (Play-Pflicht): https://andreaswurzer110-hub.github.io/notizblock-privacy/ (eigenes öffentliches Repo `notizblock-privacy`, Pages-Quelle Branch master/root; Verantwortlicher „Andreas Wurzer", Kontakt-E-Mail `andi-w-apps@tuta.com`). Scope `drive.file` = non-sensitive → keine Google-OAuth-Verifizierung nötig.
- Pfad-Hinweis: Projekt liegt verschachtelt unter `…\notizblock_app\notizblock_app` (innerer Ordner mit `pubspec.yaml` ist das Projektroot – die `CLAUDE.md` gehört dorthin).
