// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Nová poznámka';

  @override
  String get settings => 'Nastavení';

  @override
  String get search => 'Hledat';

  @override
  String get searchHint => 'Hledat v poznámkách...';

  @override
  String get findPrevious => 'Předchozí výskyt';

  @override
  String get findNext => 'Další výskyt';

  @override
  String get delete => 'Smazat';

  @override
  String get deleteNote => 'Smazat poznámku';

  @override
  String get deleteNoteConfirm => 'Opravdu chcete tuto poznámku smazat?';

  @override
  String get save => 'Uložit';

  @override
  String get cancel => 'Zrušit';

  @override
  String get noNotes => 'Žádné poznámky';

  @override
  String get noNotesHint => 'Klepnutím na + vytvoříte novou poznámku';

  @override
  String get noSearchResults => 'Žádné výsledky';

  @override
  String get emptyNote => 'Prázdná poznámka';

  @override
  String get pin => 'Připnout';

  @override
  String get unpin => 'Odepnout';

  @override
  String get color => 'Barva';

  @override
  String get archive => 'Archivovat';

  @override
  String get titleHint => 'Název';

  @override
  String get contentHint => 'Napište poznámku...';

  @override
  String createdAt(String date) {
    return 'Vytvořeno: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Změněno: $date';
  }

  @override
  String get language => 'Jazyk';

  @override
  String get theme => 'Vzhled';

  @override
  String get themeSystem => 'Systém';

  @override
  String get themeLight => 'Světlý';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get defaultColor => 'Výchozí barva';

  @override
  String get googleDrive => 'Disk Google';

  @override
  String get signIn => 'Přihlásit se';

  @override
  String get signOut => 'Odhlásit se';

  @override
  String signedInAs(String email) {
    return 'Přihlášen(a) jako $email';
  }

  @override
  String get sync => 'Synchronizovat';

  @override
  String get autoSync => 'Automaticky synchronizovat';

  @override
  String lastSync(String date) {
    return 'Poslední synchronizace: $date';
  }

  @override
  String get neverSynced => 'Zatím nesynchronizováno';

  @override
  String get syncSuccess => 'Synchronizace proběhla úspěšně';

  @override
  String get syncFailed => 'Synchronizace selhala';

  @override
  String uploaded(int count) {
    return 'Nahráno: $count';
  }

  @override
  String downloaded(int count) {
    return 'Staženo: $count';
  }

  @override
  String get createBackup => 'Vytvořit zálohu';

  @override
  String get restoreBackup => 'Obnovit zálohu';

  @override
  String get restore => 'Obnovit';

  @override
  String get restoreConfirm =>
      'Všechny místní poznámky budou přepsány. Pokračovat?';

  @override
  String get backupSuccess => 'Záloha byla úspěšně vytvořena';

  @override
  String get backupFailed => 'Zálohování selhalo';

  @override
  String get restoreSuccess => 'Záloha byla úspěšně obnovena';

  @override
  String get restoreFailed => 'Obnovení selhalo';

  @override
  String get about => 'O aplikaci';

  @override
  String get version => 'Verze';

  @override
  String get openInWindow => 'Otevřít v novém okně';

  @override
  String get pinAsWidget => 'Připnout jako widget';

  @override
  String get unpinWidget => 'Odepnout widget';

  @override
  String get stickyClosesWindow => 'Zavře toto okno';

  @override
  String get openMainMenu => 'Otevřít hlavní nabídku';

  @override
  String get moreOptions => 'Další možnosti';

  @override
  String get noteNotFound => 'Poznámka nenalezena';

  @override
  String get stickyNoFoldersYet =>
      'Zatím žádné složky. Nové složky vytvoříte v hlavním okně.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Přesunuto do „$folder“';
  }

  @override
  String get chooseColor => 'Vybrat barvu';

  @override
  String get syncNow => 'Synchronizovat nyní';

  @override
  String get autostart => 'Spouštět automaticky';

  @override
  String get autostartSubtitle =>
      'Otevírat widgety automaticky při spuštění systému';

  @override
  String get showMainWindow => 'Při spuštění otevřít hlavní okno';

  @override
  String get showMainWindowSubtitle =>
      'Standardně se otevřou jen připnuté widgety';

  @override
  String get fontSize => 'Velikost písma';

  @override
  String get fontSizeSample => 'Ukázkový text';

  @override
  String get undo => 'Zpět';

  @override
  String get redo => 'Znovu';

  @override
  String get notSignedIn => 'Nepřihlášeno k Disku Google';

  @override
  String get archiveAndRestore => 'Archiv a obnovení';

  @override
  String get archivedTab => 'Archivované';

  @override
  String get deletedTab => 'Smazané';

  @override
  String get noArchivedNotes => 'Žádné archivované poznámky';

  @override
  String get noDeletedNotes => 'Žádné smazané poznámky';

  @override
  String get deletedSignInHint =>
      'Pro zobrazení smazaných poznámek se přihlaste k Disku Google';

  @override
  String get deletedLoadFailed => 'Smazané poznámky se nepodařilo načíst';

  @override
  String get noteRestored => 'Poznámka obnovena';

  @override
  String deletedOn(String date) {
    return 'Smazáno: $date';
  }

  @override
  String get deletePermanently => 'Smazat natrvalo';

  @override
  String get deletePermanentlyConfirm =>
      'Smazat tuto poznámku natrvalo? Tuto akci nelze vrátit.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Co chcete vytvořit?';

  @override
  String get noteTypeNote => 'Poznámka';

  @override
  String get noteTypeNoteSubtitle => 'Jednoduchá textová poznámka';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabulka (seznam zařízení)';

  @override
  String get noteTypeShoppingSubtitle => 'Odškrtávat položky, počítat množství';

  @override
  String get shoppingList => 'Nákupní seznam';

  @override
  String get shoppingItemHint => 'Položka';

  @override
  String get shoppingAddItem => 'Přidat položku';

  @override
  String shoppingCompleted(int count) {
    return 'Hotovo ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Smazat položku';

  @override
  String get shoppingSortAZ => 'Seřadit abecedně (A–Z)';

  @override
  String get shoppingSortZA => 'Seřadit abecedně (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total zbývá';
  }

  @override
  String get allNotes => 'Všechny poznámky';

  @override
  String get folders => 'Složky';

  @override
  String get newFolder => 'Nová složka';

  @override
  String get folderName => 'Název složky';

  @override
  String get renameFolder => 'Přejmenovat složku';

  @override
  String get deleteFolder => 'Smazat složku';

  @override
  String deleteFolderConfirm(String name) {
    return 'Smazat složku „$name“? Poznámky v ní zůstanou zachovány a nebudou pak v žádné složce.';
  }

  @override
  String get moveToFolder => 'Přesunout do složky';

  @override
  String get noFolder => 'Bez složky';

  @override
  String get addExistingNote => 'Přidat existující poznámku';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Přidat poznámky do „$folder“';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Přidáno do „$folder“';
  }

  @override
  String get removedFromFolderSnack => 'Odebráno ze složky';

  @override
  String get noNotesToAdd => 'Žádné další poznámky k přidání';

  @override
  String get add => 'Přidat';

  @override
  String get autopoolColName => 'Označení';

  @override
  String get autopoolColOfficeVersion => 'Útvar a verze';

  @override
  String get autopoolColLocation => 'Místo';

  @override
  String get autopoolColInventory => 'Inventární číslo';

  @override
  String get autopoolColSerial => 'Sériové číslo';

  @override
  String get autopoolColDate => 'Datum';

  @override
  String get autopoolAddRow => 'Přidat řádek';

  @override
  String get autopoolAddRowFull => 'Celý řádek (6 polí)';

  @override
  String get autopoolAddRow4 => 'Krátký řádek (4 pole)';

  @override
  String get autopoolAddRow2 => 'Krátký řádek (2 pole)';

  @override
  String get autopoolMoveRow => 'Přesunout';

  @override
  String get autopoolDuplicateRow => 'Duplikovat řádek';

  @override
  String get autopoolDeleteRow => 'Smazat řádek';

  @override
  String get autopoolMarkRow => 'Označit / zrušit označení';

  @override
  String get autopoolRowColor => 'Barva řádku';

  @override
  String get autopoolNoColor => 'Bez barvy';

  @override
  String get autopoolRenameColumn => 'Přejmenovat sloupec';

  @override
  String get autopoolResetColumn => 'Obnovit výchozí';

  @override
  String get autopoolColumnLabel => 'Název sloupce';

  @override
  String get autopoolScan => 'Skenovat';

  @override
  String get autopoolScanTitle => 'Naskenovat zařízení';

  @override
  String autopoolScanAim(String field) {
    return 'Podržte čárový kód pro „$field“ v rámečku';
  }

  @override
  String get autopoolScanComplete =>
      'Obě čísla načtena – zapíšete je tlačítkem „Použít“';

  @override
  String get autopoolScanApply => 'Použít';

  @override
  String get autopoolScanTorch => 'Svítilna';

  @override
  String get autopoolScanNoPermission =>
      'Chybí přístup ke kameře. Povolte jej prosím pro Notizblock AW v nastavení Androidu.';

  @override
  String get autopoolScanCameraError => 'Kameru se nepodařilo spustit.';

  @override
  String get autopoolScanPhoto => 'Foto';

  @override
  String get autopoolScanGallery => 'Galerie';

  @override
  String get autopoolScanSmallHint =>
      'Malý kód? Přibližte dvěma prsty nebo klepněte na „Foto“';

  @override
  String get autopoolScanSearching => 'Hledají se kódy …';

  @override
  String get autopoolScanNothing =>
      'Nenalezen žádný kód. Jděte blíž, přidejte světlo nebo držte telefon rovněji.';

  @override
  String get autopoolScanUnreadable => 'Obrázek se nepodařilo přečíst.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplikaci fotoaparátu se nepodařilo otevřít.';

  @override
  String autopoolScanChoose(String field) {
    return 'Co má být v „$field“?';
  }

  @override
  String get autopoolScanWhole => 'celý obsah';

  @override
  String get moveUp => 'Nahoru';

  @override
  String get moveDown => 'Dolů';

  @override
  String get openLink => 'Otevřít odkaz';

  @override
  String get searchWeb => 'Hledat na webu';

  @override
  String get linkOpenFailed => 'Odkaz se nepodařilo otevřít';

  @override
  String get ctxCut => 'Vyjmout';

  @override
  String get ctxPaste => 'Vložit';

  @override
  String get readOnly => 'Jen pro čtení';

  @override
  String get creator => 'Autor';

  @override
  String get toolsUsed => 'Použité nástroje';

  @override
  String get aiNotice =>
      'Tato aplikace byla vyvinuta s pomocí umělé inteligence (Claude Code). Kód a texty jsou zčásti vytvořeny umělou inteligencí a autor je zkontroloval.';

  @override
  String get feedback => 'Zpětná vazba a dotazy';

  @override
  String get supportDevelopment => 'Podpořit vývoj';

  @override
  String get supportDevelopmentText =>
      'Notizblock je zdarma a bez reklam. Pokud se vám aplikace líbí, můžete její další vývoj podpořit dobrovolnou částkou. Nic se tím neodemyká – je to jen poděkování.';

  @override
  String get supportThanks => 'Mnohokrát děkujeme za vaši podporu!';

  @override
  String get supportPending => 'Platba se ještě zpracovává. Děkujeme!';

  @override
  String get supportUnavailable =>
      'Podpora teď není možná. Zkuste to prosím později.';

  @override
  String get supportFailed => 'Platba neproběhla.';

  @override
  String get close => 'Zavřít';

  @override
  String get bibleVerse1Ref => 'Koloským 3,17';

  @override
  String get bibleVerse1Text =>
      'A všecko, cožkoli činíte slovem nebo skutkem, všecko čiňte ve jménu Pána Ježíše, díky činíce Bohu a Otci skrze něho.';

  @override
  String get bibleVerse2Ref => 'Jan 14,6';

  @override
  String get bibleVerse2Text =>
      'Dí jemu Ježíš: Jáť jsem ta cesta, i pravda, i život. Žádný nepřichází k Otci než skrze mne.';

  @override
  String get printExport => 'Tisk';

  @override
  String get printExportTitle => 'Tisk a export';

  @override
  String get printSystem => 'Tisk';

  @override
  String get printSystemSubtitle => 'Systémový dialog (tiskárna/PDF)';

  @override
  String get exportPdf => 'Uložit jako PDF';

  @override
  String get exportTxt => 'Uložit jako textový soubor';

  @override
  String get exportWord => 'Uložit jako dokument Word';

  @override
  String exportSaved(String file) {
    return 'Uloženo: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Export selhal: $error';
  }

  @override
  String get shareImportTitle => 'Převzít text';

  @override
  String get shareImportNewNote => 'Do nové poznámky';

  @override
  String get shareImportNewNoteSubtitle => 'Vytvoří novou poznámku s textem';

  @override
  String get shareImportExisting => 'Do existující poznámky';

  @override
  String get shareImportExistingSubtitle => 'Vloží text do existující poznámky';

  @override
  String get shareImportChooseNote => 'Vybrat poznámku';

  @override
  String get shareInsertPositionTitle => 'Kam vložit?';

  @override
  String get shareInsertTop => 'Vložit nahoru';

  @override
  String get shareInsertBottom => 'Vložit dolů';

  @override
  String shareInsertedSnack(String title) {
    return 'Text vložen do „$title“';
  }

  @override
  String get selectNotes => 'Vybrat';

  @override
  String selectedCount(int count) {
    return 'Vybráno: $count';
  }

  @override
  String get selectAllNotes => 'Vybrat vše';

  @override
  String deleteNotesConfirm(int count) {
    return 'Opravdu smazat vybrané poznámky ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Přesunuto poznámek: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Archivováno poznámek: $count';
  }

  @override
  String get versionHistory => 'Starší verze';

  @override
  String get versionHistoryHint =>
      'Verze z historie Disku Google (posledních 30 na poznámku)';

  @override
  String get versionHistoryEmpty => 'Zatím žádné starší verze';

  @override
  String get versionHistoryFailed => 'Historii se nepodařilo načíst';

  @override
  String get versionDeletedMarker => 'smazáno';

  @override
  String get versionCurrent => 'Právě zobrazeno';

  @override
  String get versionDiverged => 'Odlišná verze';

  @override
  String get versionCommon => 'Poslední společná verze';

  @override
  String get versionOnlyHere => 'Jen v této verzi';

  @override
  String get versionOnlyCurrent => 'Jen v aktuální poznámce';

  @override
  String get versionSameText => 'Stejný text jako v aktuální poznámce';

  @override
  String get versionRestore => 'Obnovit';

  @override
  String versionRestoreConfirm(String date) {
    return 'Obnovit verzi z $date? Aktuální verze zůstane v historii.';
  }

  @override
  String versionRestored(String date) {
    return 'Verze z $date obnovena';
  }

  @override
  String conflictDetected(String title) {
    return 'Konflikt: „$title“ byla změněna na dvou zařízeních. Zkontrolujte prosím starší verzi.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Konflikt: poznámky změněné na dvou zařízeních ($count). Zkontrolujte prosím starší verze.';
  }

  @override
  String get yesterday => 'Včera';

  @override
  String get pinned => 'Připnuté';

  @override
  String get languageSystem => 'Jazyk zařízení';

  @override
  String get openAsStickyNote => 'Otevřít jako lísteček';

  @override
  String get openAsStickyNoteSubtitle => 'Otevře se ve vlastním okně';

  @override
  String get syncBusyOtherWindow => 'V jiném okně právě probíhá synchronizace';

  @override
  String get syncFolderFailed =>
      'Složku na Disku Google se nepodařilo vytvořit';

  @override
  String get syncSignInExpired =>
      'Přihlášení vypršelo – přihlaste se prosím znovu v nastavení';

  @override
  String get desktopSection => 'Počítač';

  @override
  String get textFormatting => 'Formátování textu';

  @override
  String get textFormattingSubtitle =>
      'Tučné, kurzíva, podtržení, barva a velikost pro označený text. Náhled v seznamu, tisk a starší verze aplikace zobrazují jen prostý text.';

  @override
  String get spellCheck => 'Kontrolovat pravopis';

  @override
  String get spellCheckSubtitle =>
      'Podtrhne překlepy červenou vlnovkou, návrhy najdete v kontextové nabídce slova. Kontroluje se v jazyce aplikace.';

  @override
  String get spellAddToDictionary => 'Přidat do slovníku';

  @override
  String get spellIgnore => 'Ignorovat';

  @override
  String get spellNoSuggestions => 'Žádné návrhy';

  @override
  String get spellDeleteRepeated => 'Odstranit opakované slovo';

  @override
  String get spellOwnWords => 'Vlastní slova';

  @override
  String get spellOwnWordsSubtitle =>
      'Zobrazit a odebrat slova přidaná do slovníku';

  @override
  String get spellOwnWordsEmpty => 'Zatím žádná vlastní slova';

  @override
  String get spellOwnWordsSynced =>
      'Synchronizuje se s vašimi dalšími zařízeními přes Google Drive.';

  @override
  String get formatBold => 'Tučné';

  @override
  String get formatItalic => 'Kurzíva';

  @override
  String get formatUnderline => 'Podtržené';

  @override
  String get formatColor => 'Barva textu';

  @override
  String get formatColorAuto => 'Automaticky';

  @override
  String get formatSizeSmall => 'Malé';

  @override
  String get formatSizeNormal => 'Normální';

  @override
  String get formatSizeLarge => 'Velké';

  @override
  String get formatSizeHuge => 'Velmi velké';

  @override
  String get formatClear => 'Odstranit formátování';

  @override
  String get tabMode => 'Režim karet';

  @override
  String get tabModeSubtitle =>
      'Poznámky se otevírají vedle sebe jako karty v hlavním okně. Otevřené karty se při dalším spuštění obnoví.';

  @override
  String get closeTab => 'Zavřít kartu';

  @override
  String get closeOtherTabs => 'Zavřít ostatní karty';

  @override
  String get newOrOpenNote => 'Nová poznámka nebo otevřít existující';

  @override
  String get tabMenuNew => 'Nové';

  @override
  String get tabMenuOpen => 'Otevřít';

  @override
  String get fileBackupSection => 'Záloha bez Disku Google';

  @override
  String get fileBackupCreate => 'Zálohovat do souboru';

  @override
  String get fileBackupCreateSubtitle =>
      'Všechny poznámky včetně archivu a složek v jednom souboru, volitelně s heslem';

  @override
  String get fileBackupRestore => 'Obnovit ze souboru';

  @override
  String get fileBackupRestoreConfirm =>
      'Chybějící poznámky se doplní, starší se nahradí verzí ze souboru. Novější poznámky zůstanou, nic se nesmaže.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Přidáno: $added, aktualizováno: $updated, beze změny: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Tento soubor není záloha aplikace Notizblock nebo je poškozený';

  @override
  String get fileBackupEncrypt => 'Zašifrovat heslem';

  @override
  String get fileBackupPassword => 'Heslo';

  @override
  String get fileBackupPasswordRepeat => 'Heslo znovu';

  @override
  String get fileBackupPasswordMismatch => 'Hesla se neshodují';

  @override
  String get fileBackupPasswordWarning =>
      'Bez tohoto hesla nelze zálohu otevřít. Heslo nelze obnovit.';

  @override
  String get fileBackupPasswordWrong => 'Nesprávné heslo nebo poškozený soubor';
}
