# Notizblock AW

Notizblock AW – eine schlichte, mehrsprachige Notiz-App mit Home-Screen-Widgets und Google-Drive-Synchronisierung. Verfügbar für **Android, Windows und Linux**.

## Download

- **Windows** – Microsoft Store: https://apps.microsoft.com/detail/9N8MGP7GQV4L
- **Linux** – Snap Store: https://snapcraft.io/notizblock-aw
  (Installation: `sudo snap install notizblock-aw`)
- **Android** – Google Play (derzeit geschlossener Test, Zugang auf Anfrage per E-Mail an andi-w-apps@tuta.com): https://play.google.com/store/apps/details?id=at.aw.notizblock

## Features

- ✏️ **Notizen erstellen, bearbeiten, löschen** - Einfache Textnotizen; Rückgängig nimmt Wort für Wort zurück (bis zu 1000 Schritte, Knopf oder Strg+Z, Wiederholen mit Strg+Y), ein Klick irgendwo unter den Text führt ans Textende (seit 1.40.2, `lib/utils/edit_history.dart`, `lib/widgets/fill_down_column.dart`)
- 🅱️ **Textformatierung (seit 1.36.0)** - fett, kursiv, unterstrichen, Farbe und Größe für Text und Überschrift, auch in den Notizzetteln am PC und im Android-Widget; in den Einstellungen unter „Design“ einschalten
- 🔤 **Rechtschreibprüfung (Windows seit 1.39.0, Linux seit 1.40.0, Android seit 1.40.1 mit eigener Prüfung)** - rote Wellenlinie unter Tippfehlern wie im Windows-Editor, Vorschläge im Kontextmenü des Wortes; in den Einstellungen unter „Design“ einschalten
- 🗂️ **Tab-Modus (Windows/Linux, seit 1.38.0)** - Notizen öffnen im Hauptfenster als Tabs nebeneinander wie im Editor von Windows 11; in den Einstellungen unter „Desktop“ einschalten
- 🛒 **Einkaufsliste mit Vorschlägen (seit 1.43.0)** - beim Tippen erscheinen passende Artikel aus „Erledigt“, Antippen holt sie samt Menge wieder in die Liste (siehe „Einkaufsliste: Vorschläge“)
- 📌 **Anheften** - Wichtige Notizen oben fixieren
- 🎨 **Farbauswahl** - 8 verschiedene Post-it Farben
- 🔍 **Suche** - Notizen schnell finden
- 📱 **Home-Screen Widgets** - Einzelne Notizen als Post-it auf dem Startbildschirm (Android)
- 💾 **Sicherung in eine Datei (seit 1.44.0)** - ohne Google-Konto, mit Wiederherstellen (siehe „Sicherung in eine Datei“)
- ☁️ **Google Drive Backup** - Automatische und manuelle Sicherung
- 🔄 **Plattformübergreifende Synchronisierung** - Zwischen Android, Windows und Linux
- 🌍 **25 Sprachen** - startet in der Gerätesprache (sonst Englisch), in den Einstellungen umstellbar
- 🌗 **Dark Mode** - Hell, Dunkel oder System

## Systemanforderungen

- Flutter SDK 3.0.0 oder höher
- Dart SDK 3.0.0 oder höher
- Android: minSdkVersion 21 (Android 5.0)
- Windows: Windows 10 oder höher
- Linux: Ubuntu 20.04 oder kompatible Distribution

## Installation & Einrichtung

### 1. Flutter installieren

Falls noch nicht installiert: [Flutter Installation Guide](https://docs.flutter.dev/get-started/install)

### 2. Projekt klonen/kopieren

```bash
cd notizblock_app
```

### 3. Abhängigkeiten installieren

```bash
flutter pub get
```

### 4. Lokalisierung generieren

```bash
flutter gen-l10n
```

### 5. Google Cloud Projekt einrichten (für Google Drive Sync)

1. Gehe zu [Google Cloud Console](https://console.cloud.google.com)
2. Erstelle ein neues Projekt oder wähle ein bestehendes
3. Aktiviere die **Google Drive API**
4. Erstelle OAuth 2.0 Anmeldedaten:
   - **Android**: OAuth-Client-ID für Android
     - Package name: `com.notizblock.app`
     - SHA-1 Fingerprint deines Signing Keys
   - **Desktop (Windows/Linux)**: OAuth-Client-ID für Desktop-App

5. Für Android: Füge die Client-ID in `android/app/src/main/res/values/strings.xml` hinzu:
   ```xml
   <string name="default_web_client_id">DEINE_CLIENT_ID</string>
   ```

### 6. App bauen und ausführen

**Android:**
```bash
flutter run
```

**Windows:**
```bash
flutter run -d windows
```

**Linux:**
```bash
flutter run -d linux
```

## Projektstruktur

```
notizblock_app/
├── lib/
│   ├── main.dart                 # App-Einstiegspunkt
│   ├── models/
│   │   └── note.dart             # Notiz-Datenmodell
│   ├── providers/
│   │   ├── notes_provider.dart   # State Management für Notizen
│   │   └── settings_provider.dart # Einstellungen
│   ├── screens/
│   │   ├── home_screen.dart      # Hauptbildschirm
│   │   ├── note_editor_screen.dart # Notiz-Editor
│   │   └── settings_screen.dart  # Einstellungen
│   ├── services/
│   │   ├── database_service.dart # SQLite Datenbank
│   │   ├── google_drive_service.dart # Google Drive API
│   │   └── widget_service.dart   # Home Widget Service
│   ├── widgets/
│   │   ├── note_card.dart        # Notiz-Karten
│   │   └── color_picker.dart     # Farbauswahl
│   └── l10n/
│       ├── app_de.arb            # Deutsche Übersetzungen
│       └── app_en.arb            # Englische Übersetzungen
├── android/                       # Android-spezifischer Code
├── windows/                       # Windows-spezifischer Code
├── linux/                         # Linux-spezifischer Code
├── pubspec.yaml                   # Abhängigkeiten
└── l10n.yaml                      # Lokalisierungskonfiguration
```

## Widget (Android)

Das Widget zeigt eine einzelne Notiz im Post-it Stil auf dem Startbildschirm an.

**So fügst du ein Widget hinzu:**
1. Halte lange auf dem Startbildschirm
2. Wähle "Widgets"
3. Suche nach "Notizblock"
4. Ziehe das Widget auf den Startbildschirm
5. Tippe auf das Widget um eine Notiz auszuwählen

Das Widget passt sich der Größe an und zeigt Titel und Inhalt der Notiz.

## Sicherung in eine Datei (seit 1.44.0)

Einstellungen → „Sicherung ohne Google Drive“, alle Plattformen (`lib/services/file_backup.dart`).

- **In Datei sichern**: eine `.json` mit allen Notizen (alle Typen, Formatierung, Farbe, Archiv) und der Ordnerliste. Nicht enthalten: Einstellungen, eigene Wörter, gelöschte Notizen.
- **Aus Datei wiederherstellen**: ergänzt Fehlendes, ersetzt Älteres, behält Neueres, löscht nie. Beschädigte oder fremde Dateien werden ganz abgelehnt.
- **Mit Drive-Abgleich** bekommen zurückgeholte Notizen eine frische Änderungszeit (sonst würden sie nie hochgeladen bzw. von einer alten Löschung wieder entfernt) und ihre Löschmarke in Drive verschwindet. Ohne Abgleich bleibt das Datum aus der Datei.
- Android: Beim Öffnen werden alle Dateien angeboten, weil manche Dateianbieter `.json` anders melden und sie sonst ausgegraut wären.
- **Mit Passwort (seit 1.45.0, wahlweise)**: Schalter im Dialog beim Sichern. AES-256-GCM, Schlüssel per PBKDF2-HMAC-SHA256 (600 000 Durchläufe), Paket `cryptography`, gerechnet im eigenen Isolate. Das Passwort wird nirgends gespeichert und lässt sich nicht zurücksetzen. Version 1.44.0 lehnt verschlüsselte Dateien als „keine Sicherung“ ab.
- Tests: `test/file_backup_test.dart`.

## Google Drive Synchronisierung

Die App unterstützt bidirektionale Synchronisierung:

- **Manuelles Backup**: Erstellt eine Sicherung aller Notizen
- **Manuelles Restore**: Stellt Notizen aus der Sicherung wieder her
- **Synchronisieren**: Merged lokale und Cloud-Notizen (neuere Version gewinnt)
- **Auto-Sync**: Automatische Synchronisierung beim App-Start (optional)

Die Daten werden als JSON-Datei im Ordner "Notizblock Backup" in Google Drive gespeichert.

## Frühere Versionen (Kennzeichnung seit 1.46.0)

„Frühere Versionen“ listet die Stände aus dem Drive-Ordner `history/` (neueste 30 je Notiz) und kennzeichnet:

- **Aktuell angezeigt** – der Stand, den die Notiz gerade zeigt. Steht er noch nicht im Verlauf (eben erst getippt), bekommt er eine eigene Zeile obenauf.
- **Abweichende Fassung** – auf einem anderen Gerät entstanden und beim Abgleich überschrieben. Bei mehreren Zwischenständen nur der letzte.
- **Letzter gemeinsamer Stand** – ab hier liefen die Geräte auseinander.

Eine geöffnete Version zeigt die Unterschiede zur aktuellen Notiz zeilenweise in beschrifteten Kästen („Nur in dieser Version“ / „Nur in der aktuellen Notiz“) und rollt zur ersten Abweichung (`lib/widgets/version_diff_view.dart`).

- **Woher:** Jeder Snapshot trägt als Drive-Eigenschaft seine Fassung (`version` = `modifiedAt`) und die, auf der er aufsetzt (`basedOn`). `markVersions` (`lib/utils/version_compare.dart`) geht von der aktuellen Fassung rückwärts; was davon abzweigt, wurde überschrieben. `properties`, nicht `appProperties`: Letztere sieht nur derselbe OAuth-Client, Handy und PC haben verschiedene.
- **Ältere Snapshots** haben die Angaben nicht: „Aktuell angezeigt“ wird dann über den Inhalt der neuesten 5 gefunden, Abweichungen von früher bleiben ohne Kennzeichnung (lieber keine als eine falsche). Auch Geräte mit älterer App schreiben ohne Angaben – es müssen also alle Geräte 1.46.0 haben.
- Tests: `test/version_history_test.dart` (Bilder mit `NB_BILDER=<Ordner>`).

## Plattformübergreifende Nutzung

1. Installiere die App auf allen Geräten (Android, Windows, Linux)
2. Melde dich auf jedem Gerät mit demselben Google-Konto an
3. Nutze "Synchronisieren" um Notizen zwischen Geräten zu teilen

## Textformatierung (seit 1.36.0)

Angefragt von einer Nutzerin (Schriftfarbe/-größe/-dicke). Einschalten unter
Einstellungen → Design → „Textformatierung“ (bis 1.40.3 „(Test)“, Andi am
2026-12-16: „ich habe den Eindruck beides funktioniert … das Test einfach
weglassen bei beiden“); dann erscheint im Editor
für Textnotizen unten eine Leiste: Fett, Kursiv, Unterstrichen, Textfarbe
(automatisch + 6 Farben), Größe (klein/normal/groß/sehr groß), Formatierung
entfernen. Wirkt auf die Markierung im Feld mit dem Cursor (Überschrift oder
Text, seit 1.37.0); ohne Markierung auf das, was als Nächstes getippt wird. Die
Überschrift ist immer fett (B dort gesperrt). Am PC zusätzlich Strg+B/I/U.
Notizzettel (seit 1.37.0): dieselbe Leiste unten, aber nur solange das Fenster
aktiv ist (Fenster-Ereignisse + `isFocused` im 1-s-Takt, weil die Ereignisse
unter Linux nicht zuverlässig kommen).

- **Speicherung:** Der reine Text bleibt in `content` (Liste, Suche,
  Android-Widget, Druck, ältere Versionen sehen ihn wie bisher). Die
  Formatierung steht im Struktur-Feld `autopoolData` (bei Textnotizen sonst
  leer) als `{"fmt":1,"text":…,"runs":[{"n":5,"b":1,"c":"#D32F2F","s":1},…]}`
  – lauflängen-kodiert, samt dem Text, zu dem sie gehört. Ist die Überschrift
  formatiert, kommen `"title"` und `"titleRuns"` dazu (1.36.0 kennt sie nicht
  und lässt sie beim Speichern weg). Ohne Formatierung bleibt das Feld leer,
  unformatierte Notizen ändern sich also nicht.
- **Ältere Versionen** behalten `autopoolData` beim Abgleich (`copyWith`),
  auch wenn sie den Text ändern. Passt der mitgespeicherte Text nicht mehr zu
  `content`, passt `TextFormat.realign` die Formatierung an (gleiche Zeilen
  zuordnen, dann gemeinsamer Anfang/Ende). Text geht nie verloren, im
  schlimmsten Fall verrutscht eine Markierung.
- **Wo sie angezeigt wird:** Editor, Notizzettel am PC (seit 1.37.0 auch mit
  Leiste; die Überschrift steht dort in der Fenster-Titelleiste und bleibt
  unformatiert), Nur-Lesen-Ansicht (Archiv), Android-Widget (seit 1.37.0:
  `NoteWidgetProvider.formatted` baut Spans; `notes.json` gleicht die
  Formatierung beim Schreiben an Text und Überschrift an,
  `DatabaseService.widgetJson`). **Nicht:** Kartenvorschau in der Liste,
  Drucken/PDF – das sagt der Hinweis unter dem Schalter. Formatierte Notizen
  bleiben auch mit ausgeschaltetem Schalter formatiert; er blendet nur die
  Leiste ein.
- **Code:** `lib/models/text_format.dart` (Stil je Zeichen, Laden/Speichern,
  `realign`), `lib/widgets/formatted_text_controller.dart` (zeichnet die
  Formatierung im normalen `TextField`), `lib/widgets/format_bar.dart`.
  Tests: `test/text_format_test.dart`, Leiste bei großer Schrift in
  `test/text_scale_test.dart`.

## Einkaufsliste: Vorschläge (seit 1.43.0)

Andi: „Ich möchte das Vorschlag die schon unten in der liste sind beim reinschreiben
erscheinen bei der Einkaufsliste“. Gilt in Editor, Tab-Modus und Notizzettel
(`lib/widgets/shopping_list_view.dart`, Treffersuche `matchShoppingNames` in
`lib/models/shopping_list.dart`).

- **Treffer:** nur Artikel unter „Erledigt“ derselben Liste, höchstens vier. Reihenfolge:
  Name beginnt so, ein Wort darin beginnt so, ab drei Zeichen auch mitten im Wort
  („milch“ → „Vollmilch“). Groß/klein und Akzente zählen nicht.
- **Übernehmen:** Antippen, am PC auch ↓/↑ und Enter (Esc schließt). Der Artikel wandert
  samt Menge in die Zeile, in der getippt wird, und verschwindet unter „Erledigt“. Eine in
  der Zeile schon eingestellte Menge geht vor. Enter ohne Auswahl legt wie immer die
  nächste Zeile an.
- **In der Liste statt als schwebendes Menü:** Das wäre im kleinen Notizzettel
  abgeschnitten und am Handy hinter der Tastatur. Das Feld rollt per `scrollPadding`
  weiter hoch, solange Vorschläge da sind.
- **Fallen:** Die Leiste steckt in einer `TextFieldTapRegion`, sonst nimmt am PC schon das
  Drücken der Maustaste dem Feld den Fokus und die Vorschläge sind weg, bevor der Klick
  ankommt. Beim Übernehmen bleibt die getippte Zeile dieselbe (Text wird hineinkopiert,
  die erledigte Zeile gelöscht), damit die Handy-Tastatur offen bleibt.
- Tests: `test/shopping_list_view_test.dart`, `test/shopping_sort_test.dart`, große Schrift
  in `test/text_scale_test.dart`.

## Suchen mit Strg+F oder ⋮ → „Suchen“ (seit 1.47.0)

- **Übersicht:** Strg+F öffnet die Suche über alle Notizen (wie die Lupe), Esc
  beendet sie.
- **Textnotiz (Editor, Tab, Notizzettel):** Strg+F blendet eine Leiste ein
  (`lib/widgets/find_bar.dart`): Suchbegriff, „3/12“, zurück, weiter, schließen.
  Enter/F3 = weiter, Umschalt+Enter/Umschalt+F3 = zurück, Esc = schließen (der
  Treffer steht dann markiert im Text). Groß-/Kleinschreibung egal; eine
  Markierung im Text wird zum Suchbegriff. Der Editor sucht auch in der Überschrift.
- Die Treffer sind nur Hintergrundfarbe in `FormattedTextController.buildTextSpan`
  (`setFind`), Text und `modifiedAt` bleiben unberührt. Farben je nach Notizfarbe
  (`FindColors`): orange, auf gelb/orange/rot blau.
- **Einkaufsliste und Autopool (seit 1.49.0):** gleiche Leiste über alle Felder,
  im Editor samt Überschrift. `ShoppingListViewState`/`AutopoolTableState` liefern
  die Felder als `findFields` in Anzeige-Reihenfolge und melden Änderungen
  (Zeile neu/weg/umsortiert, Abgleich) über `findChanges`; die Leiste hebt dann neu
  hervor, ohne zu springen. „Erledigt“ wird mitdurchsucht und bei einem Treffer
  aufgeklappt (dort Text statt Feld, daher `FindField.onReveal`). Gefärbte
  Autopool-Zeilen bestimmen die Trefferfarbe selbst (`FindField.background`).
  Spaltenüberschriften werden nicht durchsucht.
- **Falle:** Einzeilige Felder markieren am PC beim Fokussieren alles – `close()`
  setzt die Markierung des Treffers deshalb nach dem Bild noch einmal.
- **Falle:** `FindShortcuts` hört über `HardwareKeyboard` statt über
  `CallbackShortcuts` – eine frisch geöffnete Notiz hat keinen Fokus, Strg+F käme
  sonst erst nach einem Klick in den Text an. Deshalb prüft es selbst, ob seine
  Seite vorne ist (Dialog darüber, versteckter Tab).
- **⋮ → „Suchen“** öffnet dieselbe Leiste, am PC (seit 1.48.0) mit „Strg+F“
  daneben. **Android:** Die Eingabetaste der Tastatur springt
  weiter, Zurück schließt zuerst die Leiste. Wer nur gelesen hat, bekommt danach
  keine Tastatur; wer gerade geschrieben hat, findet den Treffer markiert.

## Menü einer Notiz (seit 1.48.0)

Alle Menüs zu einer Notiz kommen aus `lib/widgets/note_menu.dart` und sind gleich
geordnet: ⋮ in den drei Editoren und im Notizzettel, langes Drücken und
Rechtsklick in der Übersicht.

1. Suchen (nicht in der Übersicht, dort oben die Lupe)
2. Anheften, Widget, Farbe, In Ordner verschieben, „Weitere Optionen ›“
3. Einstellungen (nicht in der Übersicht, dort steht das Zahnrad oben), Löschen

Untermenü „Weitere Optionen“: Drucken, Frühere Versionen, Archivieren, Archiv &
Wiederherstellen (im Notizzettel „Hauptmenü öffnen“), darunter „Erstellt“ und
„Geändert“ (Andi, 1.48.1: Archivieren und Einstellungen getauscht). Neue Einträge zuerst ins Untermenü, damit das
Hauptmenü kurz bleibt. `onTap` läuft erst nach dem Schließen, also mit dem Context
des Bildschirms. Tests: `test/note_menu_test.dart` (Bilder: `MENU_BILDER`).

## Tab-Modus (Windows/Linux, seit 1.38.0)

Andis Wunsch: „vom Prinzip so wie der Editor bei W11“, aber die einfachen
Funktionen behalten und nicht zu kompliziert. Einschalten unter Einstellungen →
Desktop → „Tab-Modus“ (pro Gerät, Standard aus; Android hat ihn nicht).

- **Leiste oben:** ganz links fest „Alle Notizen“ – die gewohnte Übersicht mit
  Suche, Ordnern, Auswahl usw. Von dort öffnet eine Notiz als Tab (ist sie schon
  offen, wird nur hingewechselt). Daneben ein Reiter je offener Notiz mit
  Farbpunkt und Namen (Überschrift, sonst erste Textzeile). „Neue Notiz“ in der
  Übersicht bietet weiter alle drei Arten an, auch als Tab.
- **„+“ (oder Strg+O): neu oder vorhandene öffnen.** Nach Andis erstem Test
  („nicht nur über das Plus neue Notizen hinzufügen, sondern auch bestehende als
  Tab öffnen“) klappt unter „+“ ein Menü auf: oben „Neu“ (Notiz, Einkaufsliste,
  Autopool), darunter „Öffnen“ mit Suchfeld (Schreibmarke gleich drin, sucht in
  Überschrift und Text) und den Notizen, zuletzt bearbeitete zuerst. ↑/↓ wählen,
  Enter öffnet, Esc oder Klick daneben schließt. Strg+T bleibt „sofort neue
  Notiz“ wie im Windows-Editor (`lib/widgets/tab_open_menu.dart`).
- **Bedienen wie im Windows-Editor:** × am aktiven Reiter bzw. unter der Maus,
  mittlere Maustaste schließt, Rechtsklick → „Tab schließen“ / „Andere Tabs
  schließen“. Strg+T oder Strg+N = neuer Tab, Strg+W oder Strg+F4 = schließen,
  Strg+Tab / Strg+Umschalt+Tab (oder Strg+Bild↓/↑) = wechseln, das Mausrad über
  der Leiste scrollt sie bei vielen Tabs.
- **Editoren:** dieselben wie sonst (Text, Einkaufsliste, Autopool), aber ohne
  eigene Leiste: Überschrift und Knöpfe (Rückgängig, Zeit/Abgleich, ⋮) stehen in
  EINER Zeile oben (`EditorTabHeader`), die Überschrift bleibt beim Scrollen
  stehen. Andi nach dem ersten Test: „Überschrift viel zu weit unten … viel
  Platz verschwendet“ – die AppBar trug im Tab nur noch die Knöpfe rechts.
  Archivieren/Löschen schließt den Tab. Beim Schließen wird sofort
  gespeichert, was noch in der Tipp-Pause stand. Wird eine offene Notiz woanders
  archiviert oder gelöscht (Übersicht, anderes Gerät), geht ihr Tab zu – außer
  dem sichtbaren.
- **Wie beim Windows-Editor bleiben offene Tabs beim nächsten Start erhalten:**
  `tabs.json` im AppSupport-Ordner (neben `settings.json`, aber eigene Datei,
  weil sie bei jedem Wechsel geschrieben wird und die Notizzettel-Prozesse
  `settings.json` mitlesen). Seit 1.38.1 auch ein noch leerer neuer Tab (in der
  Datei als `{"neu": "<Typ>"}`, der sichtbare Tab als `activeIndex`) – Andi:
  „das Tab ohne einer Notiz war weg nach dem Neustart“. Schließt man einen
  leeren Tab selbst, verschwindet er ohne Spur.
- **Technik:** `lib/providers/note_tabs_controller.dart` (Tabs, Speichern der
  Sitzung), `lib/screens/tabs_screen.dart` (`MainScreen` wählt Liste oder Tabs,
  Leiste, Seitenstapel), `lib/widgets/editor_tab.dart` (Editor ↔ Tab:
  `leaveEditor`, `noteCreated`, `registerFlush`). Versteckte Tabs bleiben
  aufgebaut (Schreibmarke, Rückgängig), aber ohne Fokus/Animationen; jeder Tab
  hat einen eigenen `FocusScope`, damit die Schreibmarke beim Zurückwechseln
  wieder dort steht und nie in einem versteckten Tab getippt wird. Wird eine
  neue Notiz zum ersten Mal gespeichert, bekommt derselbe Editor (gleicher
  `State`) die Notiz als `widget.note` – damit gelten ab dann die Menüpunkte und
  der Abgleich wie bei einer bestehenden Notiz.
- **Tests:** `test/tabs_test.dart` (Tabs öffnen/schließen, „+“-Menü mit Suche,
  ↑/↓ und Esc, Strg+O, Überschrift neben den Knöpfen, Strg+W speichert, Fokus
  beim Wechsel, Wiederherstellen samt leerem Tab und `tabs.json` von 1.38.0,
  woanders archiviert), Leiste, Kopfzeile und Menü bei großer Schrift in
  `test/text_scale_test.dart`.

## Fensterlage unter Linux (seit 1.38.1)

- **Hauptfenster** öffnet wie unter Windows dort, wo es zuletzt war: Lage,
  Größe und „maximiert“ in `~/.local/share/at.aw.notizblock/fensterlage.ini`
  (im Snap unter `~/snap/notizblock-aw/current/.local/share/…`). Beim ersten
  Start mittig auf dem Bildschirm mit dem Mauszeiger, höchstens 1280×720 und
  85 % des freien Bereichs (größer maximiert GNOME ein neues Fenster von
  selbst). Liegt die gespeicherte Titelleiste auf keinem Bildschirm mehr,
  zählt es als erster Start. Code: `linux/runner/window_placement.cc`, gesetzt
  vor dem ersten Zeigen – so geht die Größe auch bei beschäftigtem
  Fenstermanager nicht verloren. „Maximiert“ erst beim ersten Bild
  (`window_placement_before_show`), weil `window_manager` in
  `waitUntilReadyToShow` ein früheres Maximieren wieder aufhebt.
- **Notizzettel** legt der Runner mit 320×340 an (`--sticky-note`), ihre Lage
  setzt Dart aus `sticky_state` (siehe Stolpersteine, „Notizzettel ging immer
  wieder mit 1280×720 auf“).
- **Nachstellen in WSL** (Bildschirm wie in Andis Zorin-VM): Xvfb `1024x768`,
  `dbus-run-session`, `mutter --x11 --replace`, Mutter beim Start eines
  Zettels per `kill -STOP` 1 s anhalten; Lage per `xdotool getwindowgeometry`
  und `xprop _NET_WM_STATE`, Größe ändern per `wmctrl -e`.

## Rechtschreibprüfung (Windows seit 1.39.0, Linux seit 1.40.0, Android seit 1.40.1)

Andis Wunsch: Tippfehler „so unterwellt wie beim Windows-Editor“, mit Schalter
in den Einstellungen. Einstellungen → Design → „Rechtschreibung prüfen“, pro
Gerät, **Standard aus**, nicht synchronisiert (`spell_check`). Gilt für
Überschrift und Text von Textnotizen in Editor und Tab, im Notizzettel für den
Text; nicht für Einkaufsliste und Autopool.

- **Windows:** die Rechtschreibprüfung von Windows selbst (`ISpellChecker`,
  dieselbe wie im Windows-Editor) über den Kanal `at.aw.notizblock/spellcheck`
  in `windows/runner/spell_check.cpp`. „Zum Wörterbuch hinzufügen“ schreibt ins
  Benutzerwörterbuch von Windows. Wörterbücher gibt es nur für installierte
  Windows-Sprachen (auf Andis PC nur Deutsch: de-AT/-CH/-DE/-LI/-LU); fehlt
  eins, bleibt der Text ohne Linie.
- **Android (seit 1.40.1): Hunspell wie unter Linux, nicht mehr Gboard.** In 1.39.0
  nahm die App Gboards Rechtschreibprüfung (Flutters `SpellCheck.initiateSpellCheck`).
  Andi am Handy: „da wird nichts unterwellt“ – **Gboards Prüfung antwortet nur,
  solange Gboard die aktive Tastatur ist**; mit einer anderen Tastatur (Andis
  Phone-Connect-Tastatur) meldet sie „Failed to reset decoder“ und liefert keine
  Fehler. Der Schalter erschien trotzdem, weil Flutter nur prüft, ob Gboards
  Prüfung eingeschaltet ist. Im Emulator nachgestellt; mit Gboard als Tastatur
  ging es (offline mit falscher Sprache). Jetzt: `libhunspell.so` wird von Gradle
  aus `android/app/src/main/cpp/hunspell` gebaut (Hunspell 1.7.2 unverändert,
  `externalNativeBuild`, C++-Laufzeit statisch, 16-KB-Seiten), die Wörterbücher
  liegen im APK unter `assets/hunspell` (dieselben 27 wie im Snap, aus den
  Ubuntu-22.04-Paketen, Lizenztexte in `assets/hunspell-lizenzen`; APK ~21 MB
  größer). Hunspell braucht echte Dateien: `SpellDictionaries.kt` (Kanal
  `at.aw.notizblock/hunspell`) entpackt nur das Wörterbuch der App-Sprache nach
  `noBackupFilesDir/hunspell`, nach einem App-Update neu. Dart wählt es mit
  derselben `pickDictionary` wie der Arbeiter (`DictionaryAssets` in
  `spell_check_hunspell.dart`). „Zum Wörterbuch hinzufügen“ geht damit auch am
  Handy.
- **Linux (seit 1.40.0, Andi: „Auch für Linux bauen“):** Hunspell – dieselbe
  Prüfung wie LibreOffice/Firefox – per `dart:ffi` (`lib/services/hunspell.dart`)
  in einem eigenen Isolate (`spell_check_hunspell.dart`): ein Wörterbuch laden dauert
  bis ~170 ms (Griechisch), Vorschläge rechnen spürbar. libhunspell bringt die
  gnome-42-2204-Laufzeit mit. **Wörterbücher liegen im Snap** (Teil
  `woerterbuecher` in `snap/snapcraft.yaml`, ~45 MB): Ein Snap darf
  `/usr/share/hunspell` des Systems nicht lesen (bräuchte `system-files` bzw.
  `mount-control` mit Store-Freigabe wie bei Firefox). Eins je App-Sprache, die es
  für Hunspell gibt – Albanisch, Chinesisch, Japanisch: keins, dort keine Linie.
  Außerhalb des Snaps nimmt die App `/usr/share/hunspell` des Systems. Wörter
  zerlegt die App selbst (Buchstaben/Ziffern, `'`/`-` dazwischen); nicht geprüft:
  einzelne Buchstaben, alles mit Ziffern, Abkürzungen in Großbuchstaben („ACP“,
  „PC“). Bindestrich-Wörter gelten, wenn das Ganze oder jeder Teil stimmt
  („Notizblock-App“). Wörterbücher mit 8-Bit-Zeichensatz (Griechisch ISO 8859-7,
  Polnisch/Slowenisch ISO 8859-2) rechnet die App selbst um (`SingleByteCodec`
  in `hunspell.dart`; bis 1.40.0 `g_convert` aus GLib, das es am Handy nicht
  gibt). „Zum Wörterbuch hinzufügen“ schreibt in `spell_words.txt` im
  App-Ordner (ein Wort je Zeile); andere Fenster (Notizzettel) übernehmen neue
  Wörter beim nächsten Prüfen.
- **Eigene Wörter über Google Drive (alle Plattformen, seit 1.41.0).** Andi:
  „wäre noch gut wenn sich das Wörterbuch auch über drive synct das ich das wort
  nur einmal hinzufügen muss“. Die Wortliste `spell_words.txt` im App-Ordner gibt
  es jetzt auf allen Plattformen (`lib/services/spell_words.dart`); Windows
  schreibt ein aufgenommenes Wort zusätzlich zum Benutzerwörterbuch von Windows
  hinein. Der Abgleich (`_syncSpellWords` in `google_drive_service.dart`) führt
  sie mit `spell_words.json` im Drive-Ordner der App zusammen: **Vereinigung**,
  die Liste wächst nur (Entfernen gibt es seit 1.42.0, siehe unten). Lokal wird nur angehängt, nie
  neu geschrieben – so geht kein Wort verloren, das ein anderes Fenster
  gleichzeitig aufnimmt. Scheitert der Download, wird nichts hochgeladen
  (überschriebe sonst die Wörter der anderen Geräte). Läuft in jedem Prozess
  (Hauptfenster, Notizzettel, Hintergrund-Abgleich am Handy), aber nicht bei
  jedem 15-s-Abgleich: sofort, wenn hier ein Wort dazukam (Zeitstempel der
  Datei), sonst höchstens alle 5 Minuten (`SpellWords.syncInterval`). Die
  Prüfung (`SpellingService`) liest die Liste auf allen Plattformen und lässt
  ihre Wörter aus – nötig für Windows, das nur die dort aufgenommenen kennt
  (klein aufgenommen gilt auch großgeschrieben, wie bei Hunspell). Kommen beim
  Abgleich Wörter dazu, prüfen die Felder sofort neu
  (`SpellingService.ownWordsChanged`). Wörter, die vor 1.41.0 unter Windows
  aufgenommen wurden, stehen nur im Windows-Wörterbuch und wandern nicht mit.
  Tests: `test/spell_words_test.dart` (zwei Geräte über eine Drive-Datei,
  gescheiterter Download, Abstand, Windows-Aufnahme, Prüfung lässt die Wörter aus).
- **Eigene Wörter entfernen (alle Plattformen, seit 1.42.0).** Andi: „Es soll in
  den Einstellungen noch eine Möglichkeit geben die selbst gespeicherten
  Wörterbuchwörter zu bereinigen falls man ein falsche hinzugefügt hat“.
  Einstellungen → Design → „Eigene Wörter“ (nur mit eingeschalteter Prüfung)
  zeigt die Liste mit Papierkorb je Wort (`lib/screens/spell_words_screen.dart`).
  - **Wortliste als Protokoll:** `spell_words.txt` bekommt je Änderung eine
    Zeile `Wort<Tab>Zeitpunkt` bzw. `-Wort<Tab>Zeitpunkt` (entfernt); alte Zeilen
    ohne Zeitpunkt (bis 1.41.0) gelten als aufgenommen. Je Wort zählt die
    jüngste Zeile, bei gleichem Zeitpunkt gewinnt das Entfernen. Weiterhin nur
    anhängen.
  - **Drive:** `spell_words.json` trägt `words` (aktive Wörter, damit 1.41.0 sie
    weiter liest) und `added`/`removed` mit Zeitpunkten. Je Wort gewinnt die
    jüngste Änderung aller Geräte (`planSpellWordsSync`) – ein entferntes Wort
    kommt also nicht vom anderen Gerät zurück. Eine Datei von 1.41.0 (nur
    `words`) zählt als alt. **Übergang:** Ein Gerät mit 1.41.0 kennt das
    Entfernen nicht, behält das Wort und schreibt beim Abgleich (höchstens alle
    5 min) die Drive-Datei wieder nur mit `words`. Die Geräte mit 1.42.0 bleiben
    trotzdem beim Entfernen (Zeile ohne Zeitpunkt ist älter) und schreiben die
    Zeitpunkte wieder hinein – Ruhe ist, sobald alle Geräte 1.42.0 haben.
  - **Hunspell** (Android, Linux): Nach einem Entfernen lädt der Prüf-Isolate
    die Wörterbücher neu (`Hunspell_destroy`), statt `Hunspell_remove` zu nehmen
    – das würde das Wort als verboten markieren, auch wenn das Wörterbuch es
    kennt („Haus“ bliebe rot).
  - **Windows:** Die Zeile fällt aus dem Benutzerwörterbuch
    `%APPDATA%\Microsoft\Spelling\neutral\default.dic` (und dem der Sprache)
    weg (`windows/runner/user_dictionary.cpp`). **Nicht** über
    `ISpellChecker2::Remove`: ausprobiert, das trägt das Wort in die
    Ausschlussliste `default.exc` ein – danach wäre es überall rot, auch im
    Windows-Editor und auch, wenn Windows es ohnehin kennt. Die Prüfung von
    Windows übernimmt die geänderte Datei sofort (auch in schon laufenden
    Prozessen). Jedes Entfernen nimmt die App je Gerät nur einmal heraus
    (`spell_words_forgotten.txt`), damit sie nicht gegen ein später im
    Windows-Editor wieder aufgenommenes Wort kämpft.
  - Tests: `test/spell_words_test.dart` (Protokoll, Abgleich nach jüngster
    Änderung, Datei von 1.41.0, zwei Geräte entfernen und nehmen wieder auf,
    Windows vergisst je Gerät einmal, Seite mit Löschen),
    `test/spell_check_hunspell_test.dart` (echtes Hunspell in WSL: entferntes
    Wort wieder rot, „Haus“ bleibt richtig), `text_scale_languages_test.dart`
    (Zeile und Seite in allen 25 Sprachen bei großer Schrift).
- **Hunspell nachgebessert (Android + Linux, seit 1.40.3).** Andi am Handy:
  „Audio“, „Do“ und „Doomsday“ rot unterwellt, „auch in der Windows App wird
  Doomsday erkannt“. Die Wörterbücher allein sind enger als die Prüfung von
  Windows. Was das Wörterbuch der Sprache nicht kennt, gilt jetzt auch als
  richtig, wenn es (1) mit Punkt eine Abkürzung ist („bzw“, „usw“, „Sa“),
  (2) **Englisch** ist (`fallbackDictionaries`: en_US + en_GB für jede andere
  Sprache – „Audio“, „Doomsday“, „App“, „Cloud“, „Email“, „Do“) oder (3) im
  Deutschen eine **Zusammensetzung** aus einem bekannten Wort und einem
  Hauptwort (`isGermanCompound`: „Sabbatschule“, „Notizzettel“,
  „Missionsbericht“ mit Fugen-s – das Wörterbuch setzt nur Wörter mit eigenem
  Kennzeichen zusammen). Ein Zeitwort in der Grundform zählt nicht als zweiter
  Teil, damit fehlende Leerzeichen rot bleiben („Wasserkaufen“). Tippfehler wie
  „Fehlr“, „Notitzblock“, „Sabatschule“ bleiben rot; Vorschläge kommen weiter
  nur aus dem Wörterbuch der Sprache. Am Handy werden dafür die zwei englischen
  Wörterbücher mit entpackt (de_AT + en_US + en_GB = 3,2 MB). Windows ist nicht
  betroffen (eigene Prüfung von Windows).
- **Englisch im Deutschen nur großgeschrieben (Android + Linux, seit 1.40.5).**
  Andi in der Zorin-VM: In „halo halo Audio predigt test“ war nichts rot –
  „halo“ und „test“ sind Englisch und galten deshalb seit 1.40.3 als richtig.
  Jetzt gilt Englisch im Deutschen nur für Wörter mit großem Anfangsbuchstaben
  (`secondLanguageApplies`): englische Wörter in deutschem Text sind Hauptwörter
  („Audio“, „Doomsday“, „App“), ein kleingeschriebenes rein englisches Wort ist
  fast immer ein Tippfehler. Windows urteilt hier gleich (gemessen mit
  `ISpellChecker` de-AT: „halo“, „test“, „the“, „house“ rot; „Halo“, „Audio“,
  „Doomsday“, „Do“ richtig). Preis: kleingeschriebene Wörter, die nur Englisch
  sind, werden rot, auch wenn man sie im Deutschen verwendet („sorry“, „nice“,
  „happy“, „easy“ – Windows kennt sie, das deutsche Hunspell-Wörterbuch nicht) –
  „cool“, „online“, „okay“, „smart“, „fair“ stehen im deutschen Wörterbuch.
  Abhilfe: „Zum Wörterbuch hinzufügen“. Andere Sprachen schreiben Hauptwörter
  klein und bekommen Englisch weiter auch kleingeschrieben.
- **Sprache:** die App-Sprache, mit dem Land der Gerätesprache, wenn die Sprache
  passt (`spellLanguageFor`: de + Gerät de-AT → de-AT). Windows nimmt sonst die
  nächste passende Variante (`de` → `de-DE`).
- **Ablauf** (`lib/services/spell_check_service.dart`,
  `FormattedTextController`): 400 ms nach dem Tippen wird geprüft, absatzweise
  mit Zwischenspeicher (nur der geänderte Absatz geht neu an Windows), lange
  Notizen in Häppchen zu 3000 Zeichen (Windows prüft im Plattform-Thread, rund
  8 ms je 1000 Zeichen, der erste Aufruf ~250 ms). Fehlerstellen rücken beim
  Tippen mit, Wörter im geänderten Bereich fallen bis zur nächsten Prüfung weg.
  Das Wort an der Schreibmarke wird erst unterwellt, wenn es fertig ist
  (Leerzeichen, Klick woanders). Adressen und E-Mails bleiben ohne Linie.
- **Anzeige:** `TextFormat.spans(misspelled: …)` – rote Wellenlinie, auch in
  formatiertem Text (eine eigene Unterstreichung weicht dort der Wellenlinie).
- **Kontextmenü** (`lib/widgets/spell_context_menu.dart`): Rechtsklick nimmt das
  Wort unter der Maus (die Schreibmarke bleibt stehen), am Handy das lange
  gedrückte Wort. Oben bis zu 5 Vorschläge, dann „Zum Wörterbuch hinzufügen“
  (Windows, Linux, seit 1.40.1 auch Android) und „Ignorieren“ (bis zum Beenden der App, je Prozess – jeder
  Notizzettel ist einer), am PC nach einer Trennlinie die gewohnten Einträge.
- **Tests:** `test/spell_check_test.dart` (Mitrücken, Wellenlinie, Dienst mit
  Ersatz-Prüfung, Kontextmenü am PC – Windows und Linux – und am Handy bei
  1,5-facher Schrift); der Schalter läuft in `text_scale_languages_test.dart` in
  allen 25 Sprachen mit. `test/spell_check_hunspell_test.dart`: Wörter zerlegen,
  Wörterbuch zur Sprache, Ordner, Zeichensätze; die Gruppe „echtes Hunspell“
  läuft nur unter Linux – in WSL: `apt install libhunspell-1.7-0 hunspell-de-de
  hunspell-el hunspell-pl`, Projekt per rsync nach `~/…` kopieren (dazu
  `android/app/src/main/assets/hunspell`), dort `~/flutter/bin/flutter test
  test/spell_check_hunspell_test.dart`. Sie prüft auch das Entpacken wie am Handy
  (`_FakeAssets`) und dass alle 27 Wörterbücher der Android-App laden und
  Unsinn finden (das ukrainische lässt lateinische Wörter durch).
- **Echt prüfen ohne die installierte App anzufassen:** Wegwerf-Einstieg (eigene
  `main` mit zwei Feldern) per `flutter build windows --debug -t <datei>`, die
  Exe mit `--sticky-note` starten (Runner merkt sich dann keine Fensterlage),
  Bild per `PrintWindow` – erst ~2 s nach dem letzten Schritt, sonst fehlt das
  gerade geöffnete Menü. Ein Kontextmenü per Code öffnen braucht vorher eine
  echte Auswahl-Änderung (`renderEditable.selectPositionAt`), sonst gibt es kein
  Auswahl-Overlay.

## Sprachen

Seit 1.35.0 dieselben 25 Sprachen wie alle öffentlichen Apps von Andreas
(Vorgabe: `Apps/Sprachen-Vorgabe.md`): de, en, cs, da, es, fr,
hr, it, hu, nl, pl, pt, ro, sq, sk, sl, Serbisch lateinisch, tr, el, bg, ru,
Serbisch kyrillisch, uk, ar, zh, ja.

- **Erster Start:** Gerätesprache, sonst Englisch (`SettingsProvider.resolveLocale`;
  Bosnisch → Kroatisch, Montenegrinisch → Serbisch lateinisch). Oberster Eintrag
  der Sprachauswahl: „Gerätesprache“. Bis 1.34 startete die App fest auf Deutsch.
- **Neuer Text:** Schlüssel in ALLE `lib/l10n/app_*.arb` (Vorlage `app_de.arb`),
  dann `python scripts/sr_latn.py` (erzeugt `app_sr_Latn.arb` aus `app_sr.arb`)
  und `flutter gen-l10n`. `test/l10n_arb_keys_test.dart` prüft die Schlüssel.
- **Android-Widgets:** eigene Texte in `android/app/src/main/res/values*/` –
  erzeugt von `python scripts/android_widget_strings.py` (dort ändern, nicht in
  den XML-Dateien), samt `res/xml/locales_config.xml` für die Android-Einstellung
  „App-Sprache“. `values` ohne Sprache ist Englisch.
- **Arabisch** läuft von rechts nach links; `test/text_scale_languages_test.dart`
  prüft große Schrift und Ränder in allen Sprachen (mit Segoe UI/YaHei/Yu Gothic
  aus Windows als Ersatzschrift).
- **Store-Texte:** `python scripts/store_texte.py` baut `store/store-texte.json`
  (Play + Microsoft Store, alle Sprachen) aus übersetzten Bausteinen;
  `python scripts/play_listing.py` überträgt sie nach Play.

## Release Build

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle (für Play Store):**
```bash
flutter build appbundle --release
```

**Windows:**
```bash
flutter build windows --release
```

**Linux:**
```bash
flutter build linux --release
```

## Lizenz

MIT License - Frei verwendbar für persönliche und kommerzielle Projekte.

## Bekannte Einschränkungen

- Widgets sind nur auf Android verfügbar
- Google Sign-In auf Desktop erfordert manuelle OAuth-Konfiguration
- Bilder und Anhänge werden aktuell nicht unterstützt

## Beitragen

Pull Requests und Issues sind willkommen!
