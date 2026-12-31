// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Nová poznámka';

  @override
  String get settings => 'Nastavenia';

  @override
  String get search => 'Hľadať';

  @override
  String get searchHint => 'Hľadať v poznámkach...';

  @override
  String get findPrevious => 'Predchádzajúci výskyt';

  @override
  String get findNext => 'Ďalší výskyt';

  @override
  String get delete => 'Odstrániť';

  @override
  String get deleteNote => 'Odstrániť poznámku';

  @override
  String get deleteNoteConfirm => 'Naozaj chcete odstrániť túto poznámku?';

  @override
  String get save => 'Uložiť';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get noNotes => 'Žiadne poznámky';

  @override
  String get noNotesHint => 'Ťuknutím na + vytvoríte novú poznámku';

  @override
  String get noSearchResults => 'Žiadne výsledky';

  @override
  String get emptyNote => 'Prázdna poznámka';

  @override
  String get pin => 'Pripnúť';

  @override
  String get unpin => 'Odopnúť';

  @override
  String get color => 'Farba';

  @override
  String get archive => 'Archivovať';

  @override
  String get titleHint => 'Názov';

  @override
  String get contentHint => 'Napíšte poznámku...';

  @override
  String createdAt(String date) {
    return 'Vytvorené: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Zmenené: $date';
  }

  @override
  String get language => 'Jazyk';

  @override
  String get theme => 'Vzhľad';

  @override
  String get themeSystem => 'Systém';

  @override
  String get themeLight => 'Svetlý';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get defaultColor => 'Predvolená farba';

  @override
  String get googleDrive => 'Disk Google';

  @override
  String get signIn => 'Prihlásiť sa';

  @override
  String get signOut => 'Odhlásiť sa';

  @override
  String signedInAs(String email) {
    return 'Prihlásený ako $email';
  }

  @override
  String get sync => 'Synchronizovať';

  @override
  String get autoSync => 'Automaticky synchronizovať';

  @override
  String lastSync(String date) {
    return 'Posledná synchronizácia: $date';
  }

  @override
  String get neverSynced => 'Zatiaľ nesynchronizované';

  @override
  String get syncSuccess => 'Synchronizácia prebehla úspešne';

  @override
  String get syncFailed => 'Synchronizácia zlyhala';

  @override
  String uploaded(int count) {
    return 'Nahrané: $count';
  }

  @override
  String downloaded(int count) {
    return 'Stiahnuté: $count';
  }

  @override
  String get createBackup => 'Vytvoriť zálohu';

  @override
  String get restoreBackup => 'Obnoviť zálohu';

  @override
  String get restore => 'Obnoviť';

  @override
  String get restoreConfirm =>
      'Všetky miestne poznámky sa prepíšu. Pokračovať?';

  @override
  String get backupSuccess => 'Záloha bola úspešne vytvorená';

  @override
  String get backupFailed => 'Zálohovanie zlyhalo';

  @override
  String get restoreSuccess => 'Záloha bola úspešne obnovená';

  @override
  String get restoreFailed => 'Obnovenie zlyhalo';

  @override
  String get about => 'O aplikácii';

  @override
  String get version => 'Verzia';

  @override
  String get openInWindow => 'Otvoriť v novom okne';

  @override
  String get pinAsWidget => 'Pripnúť ako widget';

  @override
  String get unpinWidget => 'Odopnúť widget';

  @override
  String get stickyClosesWindow => 'Zatvorí toto okno';

  @override
  String get openMainMenu => 'Otvoriť hlavnú ponuku';

  @override
  String get moreOptions => 'Ďalšie možnosti';

  @override
  String get noteNotFound => 'Poznámka sa nenašla';

  @override
  String get stickyNoFoldersYet =>
      'Zatiaľ žiadne priečinky. Nové priečinky vytvoríte v hlavnom okne.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Presunuté do „$folder“';
  }

  @override
  String get chooseColor => 'Vybrať farbu';

  @override
  String get syncNow => 'Synchronizovať teraz';

  @override
  String get autostart => 'Spúšťať automaticky';

  @override
  String get autostartSubtitle =>
      'Otvárať widgety automaticky pri štarte systému';

  @override
  String get showMainWindow => 'Pri spustení otvoriť hlavné okno';

  @override
  String get showMainWindowSubtitle =>
      'Predvolene sa otvoria len pripnuté widgety';

  @override
  String get fontSize => 'Veľkosť písma';

  @override
  String get fontSizeSample => 'Ukážkový text';

  @override
  String get undo => 'Späť';

  @override
  String get redo => 'Znova';

  @override
  String get notSignedIn => 'Nie ste prihlásený do Disku Google';

  @override
  String get archiveAndRestore => 'Archív a obnovenie';

  @override
  String get archivedTab => 'Archivované';

  @override
  String get deletedTab => 'Odstránené';

  @override
  String get noArchivedNotes => 'Žiadne archivované poznámky';

  @override
  String get noDeletedNotes => 'Žiadne odstránené poznámky';

  @override
  String get deletedSignInHint =>
      'Ak chcete zobraziť odstránené poznámky, prihláste sa do Disku Google';

  @override
  String get deletedLoadFailed => 'Odstránené poznámky sa nepodarilo načítať';

  @override
  String get noteRestored => 'Poznámka obnovená';

  @override
  String deletedOn(String date) {
    return 'Odstránené: $date';
  }

  @override
  String get deletePermanently => 'Odstrániť natrvalo';

  @override
  String get deletePermanentlyConfirm =>
      'Odstrániť túto poznámku natrvalo? Túto akciu nemožno vrátiť.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Čo chcete vytvoriť?';

  @override
  String get noteTypeNote => 'Poznámka';

  @override
  String get noteTypeNoteSubtitle => 'Jednoduchá textová poznámka';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabuľka (zoznam zariadení)';

  @override
  String get noteTypeShoppingSubtitle => 'Odškrtávať položky, počítať množstvá';

  @override
  String get shoppingList => 'Nákupný zoznam';

  @override
  String get shoppingItemHint => 'Položka';

  @override
  String get shoppingAddItem => 'Pridať položku';

  @override
  String shoppingCompleted(int count) {
    return 'Hotovo ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Odstrániť položku';

  @override
  String get shoppingSortAZ => 'Zoradiť abecedne (A–Z)';

  @override
  String get shoppingSortZA => 'Zoradiť abecedne (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total zostáva';
  }

  @override
  String get allNotes => 'Všetky poznámky';

  @override
  String get folders => 'Priečinky';

  @override
  String get newFolder => 'Nový priečinok';

  @override
  String get folderName => 'Názov priečinka';

  @override
  String get renameFolder => 'Premenovať priečinok';

  @override
  String get deleteFolder => 'Odstrániť priečinok';

  @override
  String deleteFolderConfirm(String name) {
    return 'Odstrániť priečinok „$name“? Poznámky v ňom zostanú zachované a nebudú potom v žiadnom priečinku.';
  }

  @override
  String get moveToFolder => 'Presunúť do priečinka';

  @override
  String get noFolder => 'Bez priečinka';

  @override
  String get addExistingNote => 'Pridať existujúcu poznámku';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Pridať poznámky do „$folder“';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Pridané do „$folder“';
  }

  @override
  String get removedFromFolderSnack => 'Odstránené z priečinka';

  @override
  String get noNotesToAdd => 'Žiadne ďalšie poznámky na pridanie';

  @override
  String get add => 'Pridať';

  @override
  String get autopoolColName => 'Označenie';

  @override
  String get autopoolColOfficeVersion => 'Útvar a verzia';

  @override
  String get autopoolColLocation => 'Miesto';

  @override
  String get autopoolColInventory => 'Inventárne číslo';

  @override
  String get autopoolColSerial => 'Sériové číslo';

  @override
  String get autopoolColDate => 'Dátum';

  @override
  String get autopoolAddRow => 'Pridať riadok';

  @override
  String get autopoolAddRowFull => 'Celý riadok (6 polí)';

  @override
  String get autopoolAddRow4 => 'Krátky riadok (4 polia)';

  @override
  String get autopoolAddRow2 => 'Krátky riadok (2 polia)';

  @override
  String get autopoolMoveRow => 'Presunúť';

  @override
  String get autopoolDuplicateRow => 'Duplikovať riadok';

  @override
  String get autopoolDeleteRow => 'Odstrániť riadok';

  @override
  String get autopoolMarkRow => 'Označiť / zrušiť označenie';

  @override
  String get autopoolRowColor => 'Farba riadka';

  @override
  String get autopoolNoColor => 'Bez farby';

  @override
  String get autopoolRenameColumn => 'Premenovať stĺpec';

  @override
  String get autopoolResetColumn => 'Obnoviť predvolené';

  @override
  String get autopoolColumnLabel => 'Názov stĺpca';

  @override
  String get autopoolScan => 'Skenovať';

  @override
  String get autopoolScanTitle => 'Naskenovať zariadenie';

  @override
  String autopoolScanAim(String field) {
    return 'Podržte čiarový kód pre „$field“ v rámčeku';
  }

  @override
  String get autopoolScanComplete =>
      'Obe čísla načítané – zapíšete ich tlačidlom „Použiť“';

  @override
  String get autopoolScanApply => 'Použiť';

  @override
  String get autopoolScanTorch => 'Baterka';

  @override
  String get autopoolScanNoPermission =>
      'Chýba prístup ku kamere. Povoľte ho pre Notizblock AW v nastaveniach Androidu.';

  @override
  String get autopoolScanCameraError => 'Kameru sa nepodarilo spustiť.';

  @override
  String get autopoolScanPhoto => 'Foto';

  @override
  String get autopoolScanGallery => 'Galéria';

  @override
  String get autopoolScanSmallHint =>
      'Malý kód? Priblížte dvoma prstami alebo ťuknite na „Foto“';

  @override
  String get autopoolScanSearching => 'Hľadajú sa kódy …';

  @override
  String get autopoolScanNothing =>
      'Nenašiel sa žiadny kód. Priblížte sa, pridajte svetlo alebo držte telefón rovnejšie.';

  @override
  String get autopoolScanUnreadable => 'Obrázok sa nepodarilo prečítať.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplikáciu fotoaparátu sa nepodarilo otvoriť.';

  @override
  String autopoolScanChoose(String field) {
    return 'Čo má byť v „$field“?';
  }

  @override
  String get autopoolScanWhole => 'celý obsah';

  @override
  String get moveUp => 'Nahor';

  @override
  String get moveDown => 'Nadol';

  @override
  String get openLink => 'Otvoriť odkaz';

  @override
  String get searchWeb => 'Hľadať na webe';

  @override
  String get linkOpenFailed => 'Odkaz sa nepodarilo otvoriť';

  @override
  String get ctxCut => 'Vystrihnúť';

  @override
  String get ctxPaste => 'Vložiť';

  @override
  String get readOnly => 'Iba na čítanie';

  @override
  String get creator => 'Autor';

  @override
  String get toolsUsed => 'Použité nástroje';

  @override
  String get aiNotice =>
      'Táto aplikácia bola vyvinutá s pomocou umelej inteligencie (Claude Code). Kód a texty sú čiastočne vytvorené umelou inteligenciou a autor ich skontroloval.';

  @override
  String get feedback => 'Spätná väzba a otázky';

  @override
  String get supportDevelopment => 'Podporiť vývoj';

  @override
  String get supportDevelopmentText =>
      'Notizblock je zadarmo a bez reklám. Ak sa vám aplikácia páči, môžete jej ďalší vývoj podporiť dobrovoľnou sumou. Nič sa tým neodomyká – je to len poďakovanie.';

  @override
  String get supportThanks => 'Veľmi pekne ďakujeme za vašu podporu!';

  @override
  String get supportPending => 'Platba sa ešte spracúva. Ďakujeme!';

  @override
  String get supportUnavailable =>
      'Podpora teraz nie je možná. Skúste to prosím neskôr.';

  @override
  String get supportFailed => 'Platba neprebehla.';

  @override
  String get close => 'Zavrieť';

  @override
  String get bibleVerse1Ref => 'Kolosanom 3,17';

  @override
  String get bibleVerse1Text =>
      'A všetko, čokoľvek by ste činili slovom alebo skutkom, všetko čiňte v mene Pána Ježiša a ďakujte Bohu a Otcovi skrze neho.';

  @override
  String get bibleVerse2Ref => 'Ján 14,6';

  @override
  String get bibleVerse2Text =>
      'Ježiš mu povedal: Ja som cesta i pravda i život. Nikto neprichádza k Otcovi, iba skrze mňa.';

  @override
  String get printExport => 'Tlač';

  @override
  String get printExportTitle => 'Tlač a export';

  @override
  String get printSystem => 'Tlačiť';

  @override
  String get printSystemSubtitle => 'Systémový dialóg (tlačiareň/PDF)';

  @override
  String get exportPdf => 'Uložiť ako PDF';

  @override
  String get exportTxt => 'Uložiť ako textový súbor';

  @override
  String get exportWord => 'Uložiť ako dokument Word';

  @override
  String exportSaved(String file) {
    return 'Uložené: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Export zlyhal: $error';
  }

  @override
  String get shareImportTitle => 'Prevziať text';

  @override
  String get shareImportNewNote => 'Do novej poznámky';

  @override
  String get shareImportNewNoteSubtitle => 'Vytvorí novú poznámku s textom';

  @override
  String get shareImportExisting => 'Do existujúcej poznámky';

  @override
  String get shareImportExistingSubtitle =>
      'Vloží text do existujúcej poznámky';

  @override
  String get shareImportChooseNote => 'Vybrať poznámku';

  @override
  String get shareInsertPositionTitle => 'Kam vložiť?';

  @override
  String get shareInsertTop => 'Vložiť hore';

  @override
  String get shareInsertBottom => 'Vložiť dole';

  @override
  String shareInsertedSnack(String title) {
    return 'Text vložený do „$title“';
  }

  @override
  String get selectNotes => 'Vybrať';

  @override
  String selectedCount(int count) {
    return 'Vybrané: $count';
  }

  @override
  String get selectAllNotes => 'Vybrať všetko';

  @override
  String deleteNotesConfirm(int count) {
    return 'Naozaj odstrániť vybrané poznámky ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Presunuté poznámky: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Archivované poznámky: $count';
  }

  @override
  String get versionHistory => 'Staršie verzie';

  @override
  String get versionHistoryHint =>
      'Verzie z histórie Disku Google (posledných 30 na poznámku)';

  @override
  String get versionHistoryEmpty => 'Zatiaľ žiadne staršie verzie';

  @override
  String get versionHistoryFailed => 'Históriu sa nepodarilo načítať';

  @override
  String get versionDeletedMarker => 'odstránené';

  @override
  String get versionCurrent => 'Práve zobrazené';

  @override
  String get versionDiverged => 'Odlišná verzia';

  @override
  String get versionCommon => 'Posledná spoločná verzia';

  @override
  String get versionOnlyHere => 'Iba v tejto verzii';

  @override
  String get versionOnlyCurrent => 'Iba v aktuálnej poznámke';

  @override
  String get versionSameText => 'Rovnaký text ako v aktuálnej poznámke';

  @override
  String get versionRestore => 'Obnoviť';

  @override
  String versionRestoreConfirm(String date) {
    return 'Obnoviť verziu z $date? Aktuálna verzia zostane v histórii.';
  }

  @override
  String versionRestored(String date) {
    return 'Verzia z $date obnovená';
  }

  @override
  String conflictDetected(String title) {
    return 'Konflikt: „$title“ sa zmenila na dvoch zariadeniach. Skontrolujte staršiu verziu.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Konflikt: poznámky zmenené na dvoch zariadeniach ($count). Skontrolujte staršie verzie.';
  }

  @override
  String get yesterday => 'Včera';

  @override
  String get pinned => 'Pripnuté';

  @override
  String get languageSystem => 'Jazyk zariadenia';

  @override
  String get openAsStickyNote => 'Otvoriť ako lístok';

  @override
  String get openAsStickyNoteSubtitle => 'Otvorí sa vo vlastnom okne';

  @override
  String get syncBusyOtherWindow => 'V inom okne už prebieha synchronizácia';

  @override
  String get syncFolderFailed =>
      'Priečinok na Disku Google sa nepodarilo vytvoriť';

  @override
  String get syncSignInExpired =>
      'Prihlásenie vypršalo – prihláste sa znova v nastaveniach';

  @override
  String get desktopSection => 'Počítač';

  @override
  String get textFormatting => 'Formátovanie textu';

  @override
  String get textFormattingSubtitle =>
      'Tučné, kurzíva, podčiarknutie, farba a veľkosť pre označený text. Náhľad v zozname, tlač a staršie verzie aplikácie zobrazujú len obyčajný text.';

  @override
  String get spellCheck => 'Kontrolovať pravopis';

  @override
  String get spellCheckSubtitle =>
      'Podčiarkne preklepy červenou vlnovkou, návrhy nájdete v kontextovej ponuke slova. Kontroluje sa v jazyku aplikácie.';

  @override
  String get spellAddToDictionary => 'Pridať do slovníka';

  @override
  String get spellIgnore => 'Ignorovať';

  @override
  String get spellNoSuggestions => 'Žiadne návrhy';

  @override
  String get spellDeleteRepeated => 'Odstrániť opakované slovo';

  @override
  String get spellOwnWords => 'Vlastné slová';

  @override
  String get spellOwnWordsSubtitle =>
      'Zobraziť a odstrániť slová pridané do slovníka';

  @override
  String get spellOwnWordsEmpty => 'Zatiaľ žiadne vlastné slová';

  @override
  String get spellOwnWordsSynced =>
      'Synchronizuje sa s vašimi ďalšími zariadeniami cez Google Drive.';

  @override
  String get formatBold => 'Tučné';

  @override
  String get formatItalic => 'Kurzíva';

  @override
  String get formatUnderline => 'Podčiarknuté';

  @override
  String get formatColor => 'Farba textu';

  @override
  String get formatColorAuto => 'Automaticky';

  @override
  String get formatSizeSmall => 'Malé';

  @override
  String get formatSizeNormal => 'Normálne';

  @override
  String get formatSizeLarge => 'Veľké';

  @override
  String get formatSizeHuge => 'Veľmi veľké';

  @override
  String get formatClear => 'Odstrániť formátovanie';

  @override
  String get tabMode => 'Režim kariet';

  @override
  String get tabModeSubtitle =>
      'Poznámky sa otvárajú vedľa seba ako karty v hlavnom okne. Otvorené karty sa pri ďalšom spustení obnovia.';

  @override
  String get closeTab => 'Zavrieť kartu';

  @override
  String get closeOtherTabs => 'Zavrieť ostatné karty';

  @override
  String get newOrOpenNote => 'Nová poznámka alebo otvoriť existujúcu';

  @override
  String get tabMenuNew => 'Nové';

  @override
  String get tabMenuOpen => 'Otvoriť';

  @override
  String get fileBackupSection => 'Záloha bez Disku Google';

  @override
  String get fileBackupCreate => 'Zálohovať do súboru';

  @override
  String get fileBackupCreateSubtitle =>
      'Všetky poznámky vrátane archívu a priečinkov v jednom súbore, voliteľne s heslom';

  @override
  String get fileBackupRestore => 'Obnoviť zo súboru';

  @override
  String get fileBackupRestoreConfirm =>
      'Chýbajúce poznámky sa doplnia, staršie sa nahradia verziou zo súboru. Novšie poznámky zostanú, nič sa nevymaže.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Pridané: $added, aktualizované: $updated, bez zmeny: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Tento súbor nie je záloha aplikácie Notizblock alebo je poškodený';

  @override
  String get fileBackupEncrypt => 'Zašifrovať heslom';

  @override
  String get fileBackupPassword => 'Heslo';

  @override
  String get fileBackupPasswordRepeat => 'Heslo znova';

  @override
  String get fileBackupPasswordMismatch => 'Heslá sa nezhodujú';

  @override
  String get fileBackupPasswordWarning =>
      'Bez tohto hesla sa záloha nedá otvoriť. Heslo sa nedá obnoviť.';

  @override
  String get fileBackupPasswordWrong => 'Nesprávne heslo alebo poškodený súbor';
}
