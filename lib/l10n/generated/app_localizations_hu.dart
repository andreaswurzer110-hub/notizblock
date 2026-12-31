// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Új jegyzet';

  @override
  String get settings => 'Beállítások';

  @override
  String get search => 'Keresés';

  @override
  String get searchHint => 'Keresés a jegyzetekben...';

  @override
  String get findPrevious => 'Előző találat';

  @override
  String get findNext => 'Következő találat';

  @override
  String get delete => 'Törlés';

  @override
  String get deleteNote => 'Jegyzet törlése';

  @override
  String get deleteNoteConfirm => 'Biztosan törlöd ezt a jegyzetet?';

  @override
  String get save => 'Mentés';

  @override
  String get cancel => 'Mégse';

  @override
  String get noNotes => 'Nincsenek jegyzetek';

  @override
  String get noNotesHint => 'Új jegyzethez koppints a + gombra';

  @override
  String get noSearchResults => 'Nincs találat';

  @override
  String get emptyNote => 'Üres jegyzet';

  @override
  String get pin => 'Kitűzés';

  @override
  String get unpin => 'Kitűzés megszüntetése';

  @override
  String get color => 'Szín';

  @override
  String get archive => 'Archiválás';

  @override
  String get titleHint => 'Cím';

  @override
  String get contentHint => 'Írj egy jegyzetet...';

  @override
  String createdAt(String date) {
    return 'Létrehozva: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Módosítva: $date';
  }

  @override
  String get language => 'Nyelv';

  @override
  String get theme => 'Megjelenés';

  @override
  String get themeSystem => 'Rendszer';

  @override
  String get themeLight => 'Világos';

  @override
  String get themeDark => 'Sötét';

  @override
  String get defaultColor => 'Alapértelmezett szín';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Bejelentkezés';

  @override
  String get signOut => 'Kijelentkezés';

  @override
  String signedInAs(String email) {
    return 'Bejelentkezve: $email';
  }

  @override
  String get sync => 'Szinkronizálás';

  @override
  String get autoSync => 'Automatikus szinkronizálás';

  @override
  String lastSync(String date) {
    return 'Utolsó szinkronizálás: $date';
  }

  @override
  String get neverSynced => 'Még nem volt szinkronizálva';

  @override
  String get syncSuccess => 'Sikeres szinkronizálás';

  @override
  String get syncFailed => 'A szinkronizálás nem sikerült';

  @override
  String uploaded(int count) {
    return '$count feltöltve';
  }

  @override
  String downloaded(int count) {
    return '$count letöltve';
  }

  @override
  String get createBackup => 'Biztonsági mentés készítése';

  @override
  String get restoreBackup => 'Biztonsági mentés visszaállítása';

  @override
  String get restore => 'Visszaállítás';

  @override
  String get restoreConfirm => 'Minden helyi jegyzet felülíródik. Folytatod?';

  @override
  String get backupSuccess => 'A biztonsági mentés elkészült';

  @override
  String get backupFailed => 'A biztonsági mentés nem sikerült';

  @override
  String get restoreSuccess => 'A biztonsági mentés visszaállítva';

  @override
  String get restoreFailed => 'A visszaállítás nem sikerült';

  @override
  String get about => 'Névjegy';

  @override
  String get version => 'Verzió';

  @override
  String get openInWindow => 'Megnyitás új ablakban';

  @override
  String get pinAsWidget => 'Kitűzés widgetként';

  @override
  String get unpinWidget => 'Widget levétele';

  @override
  String get stickyClosesWindow => 'Bezárja ezt az ablakot';

  @override
  String get openMainMenu => 'Főmenü megnyitása';

  @override
  String get moreOptions => 'További lehetőségek';

  @override
  String get noteNotFound => 'A jegyzet nem található';

  @override
  String get stickyNoFoldersYet =>
      'Még nincsenek mappák. Új mappát a főablakban hozhatsz létre.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Áthelyezve ide: „$folder”';
  }

  @override
  String get chooseColor => 'Szín kiválasztása';

  @override
  String get syncNow => 'Szinkronizálás most';

  @override
  String get autostart => 'Automatikus indítás';

  @override
  String get autostartSubtitle =>
      'A widgetek automatikus megnyitása a rendszer indulásakor';

  @override
  String get showMainWindow => 'Főablak megnyitása induláskor';

  @override
  String get showMainWindowSubtitle =>
      'Alapból csak a kitűzött widgetek nyílnak meg';

  @override
  String get fontSize => 'Betűméret';

  @override
  String get fontSizeSample => 'Mintaszöveg';

  @override
  String get undo => 'Visszavonás';

  @override
  String get redo => 'Újra';

  @override
  String get notSignedIn => 'Nincs bejelentkezve a Google Drive-ba';

  @override
  String get archiveAndRestore => 'Archívum és visszaállítás';

  @override
  String get archivedTab => 'Archivált';

  @override
  String get deletedTab => 'Törölt';

  @override
  String get noArchivedNotes => 'Nincsenek archivált jegyzetek';

  @override
  String get noDeletedNotes => 'Nincsenek törölt jegyzetek';

  @override
  String get deletedSignInHint =>
      'A törölt jegyzetek megtekintéséhez jelentkezz be a Google Drive-ba';

  @override
  String get deletedLoadFailed => 'A törölt jegyzeteket nem sikerült betölteni';

  @override
  String get noteRestored => 'Jegyzet visszaállítva';

  @override
  String deletedOn(String date) {
    return 'Törölve: $date';
  }

  @override
  String get deletePermanently => 'Végleges törlés';

  @override
  String get deletePermanentlyConfirm =>
      'Véglegesen törlöd ezt a jegyzetet? Ez nem vonható vissza.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Mit szeretnél létrehozni?';

  @override
  String get noteTypeNote => 'Jegyzet';

  @override
  String get noteTypeNoteSubtitle => 'Egyszerű szöveges jegyzet';

  @override
  String get noteTypeAutopoolSubtitle => 'Táblázat (eszközlista)';

  @override
  String get noteTypeShoppingSubtitle =>
      'Tételek kipipálása, mennyiségek számolása';

  @override
  String get shoppingList => 'Bevásárlólista';

  @override
  String get shoppingItemHint => 'Tétel';

  @override
  String get shoppingAddItem => 'Tétel hozzáadása';

  @override
  String shoppingCompleted(int count) {
    return 'Kész ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Tétel törlése';

  @override
  String get shoppingSortAZ => 'Rendezés ábécé szerint (A–Z)';

  @override
  String get shoppingSortZA => 'Rendezés ábécé szerint (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total hátra';
  }

  @override
  String get allNotes => 'Összes jegyzet';

  @override
  String get folders => 'Mappák';

  @override
  String get newFolder => 'Új mappa';

  @override
  String get folderName => 'Mappa neve';

  @override
  String get renameFolder => 'Mappa átnevezése';

  @override
  String get deleteFolder => 'Mappa törlése';

  @override
  String deleteFolderConfirm(String name) {
    return 'Törlöd a(z) „$name” mappát? A benne lévő jegyzetek megmaradnak, de egyik mappában sem lesznek.';
  }

  @override
  String get moveToFolder => 'Áthelyezés mappába';

  @override
  String get noFolder => 'Nincs mappa';

  @override
  String get addExistingNote => 'Meglévő jegyzet hozzáadása';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Jegyzetek hozzáadása ehhez: „$folder”';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Hozzáadva ehhez: „$folder”';
  }

  @override
  String get removedFromFolderSnack => 'Eltávolítva a mappából';

  @override
  String get noNotesToAdd => 'Nincs több hozzáadható jegyzet';

  @override
  String get add => 'Hozzáadás';

  @override
  String get autopoolColName => 'Megnevezés';

  @override
  String get autopoolColOfficeVersion => 'Részleg és verzió';

  @override
  String get autopoolColLocation => 'Hely';

  @override
  String get autopoolColInventory => 'Leltári szám';

  @override
  String get autopoolColSerial => 'Sorozatszám';

  @override
  String get autopoolColDate => 'Dátum';

  @override
  String get autopoolAddRow => 'Sor hozzáadása';

  @override
  String get autopoolAddRowFull => 'Teljes sor (6 mező)';

  @override
  String get autopoolAddRow4 => 'Rövid sor (4 mező)';

  @override
  String get autopoolAddRow2 => 'Rövid sor (2 mező)';

  @override
  String get autopoolMoveRow => 'Áthelyezés';

  @override
  String get autopoolDuplicateRow => 'Sor duplikálása';

  @override
  String get autopoolDeleteRow => 'Sor törlése';

  @override
  String get autopoolMarkRow => 'Megjelölés / jelölés törlése';

  @override
  String get autopoolRowColor => 'Sor színe';

  @override
  String get autopoolNoColor => 'Nincs szín';

  @override
  String get autopoolRenameColumn => 'Oszlop átnevezése';

  @override
  String get autopoolResetColumn => 'Alapértelmezés visszaállítása';

  @override
  String get autopoolColumnLabel => 'Oszlop neve';

  @override
  String get autopoolScan => 'Beolvasás';

  @override
  String get autopoolScanTitle => 'Eszköz beolvasása';

  @override
  String autopoolScanAim(String field) {
    return 'Tartsd a(z) „$field” vonalkódját a keretbe';
  }

  @override
  String get autopoolScanComplete =>
      'Mindkét szám beolvasva – az „Átvétel” gombbal írhatod be';

  @override
  String get autopoolScanApply => 'Átvétel';

  @override
  String get autopoolScanTorch => 'Zseblámpa';

  @override
  String get autopoolScanNoPermission =>
      'Nincs hozzáférés a kamerához. Engedélyezd a Notizblock AW számára az Android beállításaiban.';

  @override
  String get autopoolScanCameraError => 'A kamerát nem sikerült elindítani.';

  @override
  String get autopoolScanPhoto => 'Fotó';

  @override
  String get autopoolScanGallery => 'Galéria';

  @override
  String get autopoolScanSmallHint =>
      'Kicsi a kód? Nagyíts két ujjal, vagy koppints a „Fotó” gombra';

  @override
  String get autopoolScanSearching => 'Kódok keresése …';

  @override
  String get autopoolScanNothing =>
      'Nem található kód. Menj közelebb, adj több fényt, vagy tartsd egyenesebben a telefont.';

  @override
  String get autopoolScanUnreadable => 'A képet nem sikerült beolvasni.';

  @override
  String get autopoolScanPhotoFailed =>
      'A kameraalkalmazást nem sikerült megnyitni.';

  @override
  String autopoolScanChoose(String field) {
    return 'Mi kerüljön ide: „$field”?';
  }

  @override
  String get autopoolScanWhole => 'teljes tartalom';

  @override
  String get moveUp => 'Feljebb';

  @override
  String get moveDown => 'Lejjebb';

  @override
  String get openLink => 'Hivatkozás megnyitása';

  @override
  String get searchWeb => 'Keresés a weben';

  @override
  String get linkOpenFailed => 'A hivatkozást nem sikerült megnyitni';

  @override
  String get ctxCut => 'Kivágás';

  @override
  String get ctxPaste => 'Beillesztés';

  @override
  String get readOnly => 'Csak olvasható';

  @override
  String get creator => 'Készítő';

  @override
  String get toolsUsed => 'Használt eszközök';

  @override
  String get aiNotice =>
      'Ez az alkalmazás mesterséges intelligencia (Claude Code) segítségével készült. A programkód és a szövegek egy része MI által generált, és a készítő ellenőrizte őket.';

  @override
  String get feedback => 'Visszajelzés és kérdések';

  @override
  String get supportDevelopment => 'Fejlesztés támogatása';

  @override
  String get supportDevelopmentText =>
      'A Notizblock ingyenes és reklámmentes. Ha tetszik az alkalmazás, önkéntes összeggel támogathatod a további fejlesztést. Semmi sem válik elérhetővé általa – ez csupán egy köszönet.';

  @override
  String get supportThanks => 'Köszönjük szépen a támogatásodat!';

  @override
  String get supportPending =>
      'A fizetés feldolgozása folyamatban van. Köszönjük!';

  @override
  String get supportUnavailable =>
      'A támogatás most nem lehetséges. Próbáld újra később.';

  @override
  String get supportFailed => 'A fizetés nem sikerült.';

  @override
  String get close => 'Bezárás';

  @override
  String get bibleVerse1Ref => 'Kolossé 3,17';

  @override
  String get bibleVerse1Text =>
      'És valamit cselekesztek szóval vagy cselekedettel, mindent az Úr Jézusnak nevében cselekedjetek, hálát adván az Istennek és Atyának ő általa.';

  @override
  String get bibleVerse2Ref => 'János 14,6';

  @override
  String get bibleVerse2Text =>
      'Monda néki Jézus: Én vagyok az út, az igazság és az élet; senki sem mehet az Atyához, hanemha én általam.';

  @override
  String get printExport => 'Nyomtatás';

  @override
  String get printExportTitle => 'Nyomtatás és exportálás';

  @override
  String get printSystem => 'Nyomtatás';

  @override
  String get printSystemSubtitle => 'Rendszerpárbeszéd (nyomtató/PDF)';

  @override
  String get exportPdf => 'Mentés PDF-ként';

  @override
  String get exportTxt => 'Mentés szövegfájlként';

  @override
  String get exportWord => 'Mentés Word-dokumentumként';

  @override
  String exportSaved(String file) {
    return 'Mentve: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Az exportálás nem sikerült: $error';
  }

  @override
  String get shareImportTitle => 'Szöveg átvétele';

  @override
  String get shareImportNewNote => 'Új jegyzetbe';

  @override
  String get shareImportNewNoteSubtitle => 'Új jegyzetet hoz létre a szöveggel';

  @override
  String get shareImportExisting => 'Meglévő jegyzetbe';

  @override
  String get shareImportExistingSubtitle =>
      'A szöveg beillesztése egy meglévő jegyzetbe';

  @override
  String get shareImportChooseNote => 'Jegyzet kiválasztása';

  @override
  String get shareInsertPositionTitle => 'Hová illesszem be?';

  @override
  String get shareInsertTop => 'Beillesztés fölé';

  @override
  String get shareInsertBottom => 'Beillesztés alá';

  @override
  String shareInsertedSnack(String title) {
    return 'Szöveg beillesztve ide: „$title”';
  }

  @override
  String get selectNotes => 'Kijelölés';

  @override
  String selectedCount(int count) {
    return '$count kijelölve';
  }

  @override
  String get selectAllNotes => 'Összes kijelölése';

  @override
  String deleteNotesConfirm(int count) {
    return 'Biztosan törlöd a(z) $count jegyzetet?';
  }

  @override
  String notesMovedSnack(int count) {
    return '$count jegyzet áthelyezve';
  }

  @override
  String notesArchivedSnack(int count) {
    return '$count jegyzet archiválva';
  }

  @override
  String get versionHistory => 'Korábbi verziók';

  @override
  String get versionHistoryHint =>
      'Verziók a Google Drive előzményeiből (jegyzetenként a legutóbbi 30)';

  @override
  String get versionHistoryEmpty => 'Még nincsenek korábbi verziók';

  @override
  String get versionHistoryFailed => 'Az előzményeket nem sikerült betölteni';

  @override
  String get versionDeletedMarker => 'törölve';

  @override
  String get versionCurrent => 'Jelenleg látható';

  @override
  String get versionDiverged => 'Eltérő verzió';

  @override
  String get versionCommon => 'Utolsó közös verzió';

  @override
  String get versionOnlyHere => 'Csak ebben a verzióban';

  @override
  String get versionOnlyCurrent => 'Csak a jelenlegi jegyzetben';

  @override
  String get versionSameText => 'A szöveg megegyezik a jelenlegi jegyzettel';

  @override
  String get versionRestore => 'Visszaállítás';

  @override
  String versionRestoreConfirm(String date) {
    return 'Visszaállítod a(z) $date állapotot? A jelenlegi állapot megmarad az előzményekben.';
  }

  @override
  String versionRestored(String date) {
    return 'A(z) $date állapot visszaállítva';
  }

  @override
  String conflictDetected(String title) {
    return 'Ütközés: a(z) „$title” két eszközön is módosult. Nézd meg a korábbi verziót.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Ütközés: $count jegyzet két eszközön is módosult. Nézd meg a korábbi verziókat.';
  }

  @override
  String get yesterday => 'Tegnap';

  @override
  String get pinned => 'Kitűzve';

  @override
  String get languageSystem => 'Eszköz nyelve';

  @override
  String get openAsStickyNote => 'Megnyitás öntapadós cetliként';

  @override
  String get openAsStickyNoteSubtitle => 'Saját ablakban nyílik meg';

  @override
  String get syncBusyOtherWindow =>
      'Egy másik ablakban már folyik a szinkronizálás';

  @override
  String get syncFolderFailed =>
      'Nem sikerült létrehozni a mappát a Google Drive-on';

  @override
  String get syncSignInExpired =>
      'A bejelentkezés lejárt – jelentkezz be újra a beállításokban';

  @override
  String get desktopSection => 'Számítógép';

  @override
  String get textFormatting => 'Szövegformázás';

  @override
  String get textFormattingSubtitle =>
      'Félkövér, dőlt, aláhúzott, szín és méret a kijelölt szöveghez. A lista előnézete, a nyomtatás és a régebbi alkalmazásverziók csak egyszerű szöveget mutatnak.';

  @override
  String get spellCheck => 'Helyesírás-ellenőrzés';

  @override
  String get spellCheckSubtitle =>
      'Piros hullámos vonallal húzza alá az elírásokat, a javaslatok a szó helyi menüjében vannak. Az alkalmazás nyelvén ellenőriz.';

  @override
  String get spellAddToDictionary => 'Hozzáadás a szótárhoz';

  @override
  String get spellIgnore => 'Kihagyás';

  @override
  String get spellNoSuggestions => 'Nincs javaslat';

  @override
  String get spellDeleteRepeated => 'Ismétlődő szó törlése';

  @override
  String get spellOwnWords => 'Saját szavak';

  @override
  String get spellOwnWordsSubtitle =>
      'A szótárba felvett szavak megtekintése és eltávolítása';

  @override
  String get spellOwnWordsEmpty => 'Még nincsenek saját szavak';

  @override
  String get spellOwnWordsSynced =>
      'A Google Drive-on keresztül szinkronizálódik a többi eszközöddel.';

  @override
  String get formatBold => 'Félkövér';

  @override
  String get formatItalic => 'Dőlt';

  @override
  String get formatUnderline => 'Aláhúzott';

  @override
  String get formatColor => 'Szövegszín';

  @override
  String get formatColorAuto => 'Automatikus';

  @override
  String get formatSizeSmall => 'Kicsi';

  @override
  String get formatSizeNormal => 'Normál';

  @override
  String get formatSizeLarge => 'Nagy';

  @override
  String get formatSizeHuge => 'Nagyon nagy';

  @override
  String get formatClear => 'Formázás törlése';

  @override
  String get tabMode => 'Lapos mód';

  @override
  String get tabModeSubtitle =>
      'A jegyzetek egymás mellett, lapokként nyílnak meg a főablakban. A nyitott lapok a következő indításkor visszaállnak.';

  @override
  String get closeTab => 'Lap bezárása';

  @override
  String get closeOtherTabs => 'Többi lap bezárása';

  @override
  String get newOrOpenNote => 'Új jegyzet vagy meglévő megnyitása';

  @override
  String get tabMenuNew => 'Új';

  @override
  String get tabMenuOpen => 'Megnyitás';

  @override
  String get fileBackupSection => 'Biztonsági mentés Google Drive nélkül';

  @override
  String get fileBackupCreate => 'Mentés fájlba';

  @override
  String get fileBackupCreateSubtitle =>
      'Minden jegyzet az archívummal és a mappákkal egy fájlban, kívánságra jelszóval';

  @override
  String get fileBackupRestore => 'Visszaállítás fájlból';

  @override
  String get fileBackupRestoreConfirm =>
      'A hiányzó jegyzetek hozzáadódnak, a régebbieket a fájlban lévő változat váltja fel. Az újabb jegyzetek megmaradnak, semmi sem törlődik.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Hozzáadva: $added, frissítve: $updated, változatlan: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ez a fájl nem Notizblock biztonsági mentés, vagy sérült';

  @override
  String get fileBackupEncrypt => 'Titkosítás jelszóval';

  @override
  String get fileBackupPassword => 'Jelszó';

  @override
  String get fileBackupPasswordRepeat => 'Jelszó újra';

  @override
  String get fileBackupPasswordMismatch => 'A jelszavak nem egyeznek';

  @override
  String get fileBackupPasswordWarning =>
      'E jelszó nélkül a mentés nem nyitható meg. A jelszó nem állítható vissza.';

  @override
  String get fileBackupPasswordWrong => 'Hibás jelszó vagy sérült fájl';
}
