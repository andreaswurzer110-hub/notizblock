// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovenian (`sl`).
class AppLocalizationsSl extends AppLocalizations {
  AppLocalizationsSl([String locale = 'sl']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Nov zapisek';

  @override
  String get settings => 'Nastavitve';

  @override
  String get search => 'Iskanje';

  @override
  String get searchHint => 'Išči po zapiskih...';

  @override
  String get findPrevious => 'Prejšnji zadetek';

  @override
  String get findNext => 'Naslednji zadetek';

  @override
  String get delete => 'Izbriši';

  @override
  String get deleteNote => 'Izbriši zapisek';

  @override
  String get deleteNoteConfirm => 'Ali res želite izbrisati ta zapisek?';

  @override
  String get save => 'Shrani';

  @override
  String get cancel => 'Prekliči';

  @override
  String get noNotes => 'Ni zapiskov';

  @override
  String get noNotesHint => 'Za nov zapisek tapnite +';

  @override
  String get noSearchResults => 'Ni rezultatov';

  @override
  String get emptyNote => 'Prazen zapisek';

  @override
  String get pin => 'Pripni';

  @override
  String get unpin => 'Odpni';

  @override
  String get color => 'Barva';

  @override
  String get archive => 'Arhiviraj';

  @override
  String get titleHint => 'Naslov';

  @override
  String get contentHint => 'Napišite zapisek...';

  @override
  String createdAt(String date) {
    return 'Ustvarjeno: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Spremenjeno: $date';
  }

  @override
  String get language => 'Jezik';

  @override
  String get theme => 'Videz';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Svetlo';

  @override
  String get themeDark => 'Temno';

  @override
  String get defaultColor => 'Privzeta barva';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Prijava';

  @override
  String get signOut => 'Odjava';

  @override
  String signedInAs(String email) {
    return 'Prijavljeni kot $email';
  }

  @override
  String get sync => 'Sinhroniziraj';

  @override
  String get autoSync => 'Samodejna sinhronizacija';

  @override
  String lastSync(String date) {
    return 'Zadnja sinhronizacija: $date';
  }

  @override
  String get neverSynced => 'Še ni sinhronizirano';

  @override
  String get syncSuccess => 'Sinhronizacija je uspela';

  @override
  String get syncFailed => 'Sinhronizacija ni uspela';

  @override
  String uploaded(int count) {
    return 'Naloženo: $count';
  }

  @override
  String downloaded(int count) {
    return 'Preneseno: $count';
  }

  @override
  String get createBackup => 'Ustvari varnostno kopijo';

  @override
  String get restoreBackup => 'Obnovi varnostno kopijo';

  @override
  String get restore => 'Obnovi';

  @override
  String get restoreConfirm =>
      'Vsi lokalni zapiski bodo prepisani. Želite nadaljevati?';

  @override
  String get backupSuccess => 'Varnostna kopija je ustvarjena';

  @override
  String get backupFailed => 'Varnostno kopiranje ni uspelo';

  @override
  String get restoreSuccess => 'Varnostna kopija je obnovljena';

  @override
  String get restoreFailed => 'Obnovitev ni uspela';

  @override
  String get about => 'O aplikaciji';

  @override
  String get version => 'Različica';

  @override
  String get openInWindow => 'Odpri v novem oknu';

  @override
  String get pinAsWidget => 'Pripni kot pripomoček';

  @override
  String get unpinWidget => 'Odpni pripomoček';

  @override
  String get stickyClosesWindow => 'Zapre to okno';

  @override
  String get openMainMenu => 'Odpri glavni meni';

  @override
  String get moreOptions => 'Več možnosti';

  @override
  String get noteNotFound => 'Zapiska ni mogoče najti';

  @override
  String get stickyNoFoldersYet =>
      'Še ni map. Nove mape ustvarite v glavnem oknu.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Premaknjeno v »$folder«';
  }

  @override
  String get chooseColor => 'Izberi barvo';

  @override
  String get syncNow => 'Sinhroniziraj zdaj';

  @override
  String get autostart => 'Samodejni zagon';

  @override
  String get autostartSubtitle =>
      'Ob zagonu sistema samodejno odpri pripomočke';

  @override
  String get showMainWindow => 'Ob zagonu odpri glavno okno';

  @override
  String get showMainWindowSubtitle =>
      'Privzeto se odprejo samo pripeti pripomočki';

  @override
  String get fontSize => 'Velikost pisave';

  @override
  String get fontSizeSample => 'Vzorčno besedilo';

  @override
  String get undo => 'Razveljavi';

  @override
  String get redo => 'Uveljavi znova';

  @override
  String get notSignedIn => 'Niste prijavljeni v Google Drive';

  @override
  String get archiveAndRestore => 'Arhiv in obnovitev';

  @override
  String get archivedTab => 'Arhivirano';

  @override
  String get deletedTab => 'Izbrisano';

  @override
  String get noArchivedNotes => 'Ni arhiviranih zapiskov';

  @override
  String get noDeletedNotes => 'Ni izbrisanih zapiskov';

  @override
  String get deletedSignInHint =>
      'Za ogled izbrisanih zapiskov se prijavite v Google Drive';

  @override
  String get deletedLoadFailed => 'Izbrisanih zapiskov ni bilo mogoče naložiti';

  @override
  String get noteRestored => 'Zapisek je obnovljen';

  @override
  String deletedOn(String date) {
    return 'Izbrisano: $date';
  }

  @override
  String get deletePermanently => 'Trajno izbriši';

  @override
  String get deletePermanentlyConfirm =>
      'Trajno izbrisati ta zapisek? Tega ni mogoče razveljaviti.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Kaj želite ustvariti?';

  @override
  String get noteTypeNote => 'Zapisek';

  @override
  String get noteTypeNoteSubtitle => 'Preprost besedilni zapisek';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabela (seznam naprav)';

  @override
  String get noteTypeShoppingSubtitle => 'Odkljukajte artikle, štejte količine';

  @override
  String get shoppingList => 'Nakupovalni seznam';

  @override
  String get shoppingItemHint => 'Artikel';

  @override
  String get shoppingAddItem => 'Dodaj artikel';

  @override
  String shoppingCompleted(int count) {
    return 'Opravljeno ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Izbriši artikel';

  @override
  String get shoppingSortAZ => 'Razvrsti po abecedi (A–Ž)';

  @override
  String get shoppingSortZA => 'Razvrsti po abecedi (Ž–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'Še $open/$total';
  }

  @override
  String get allNotes => 'Vsi zapiski';

  @override
  String get folders => 'Mape';

  @override
  String get newFolder => 'Nova mapa';

  @override
  String get folderName => 'Ime mape';

  @override
  String get renameFolder => 'Preimenuj mapo';

  @override
  String get deleteFolder => 'Izbriši mapo';

  @override
  String deleteFolderConfirm(String name) {
    return 'Izbrisati mapo »$name«? Zapiski v njej ostanejo in potem niso v nobeni mapi.';
  }

  @override
  String get moveToFolder => 'Premakni v mapo';

  @override
  String get noFolder => 'Brez mape';

  @override
  String get addExistingNote => 'Dodaj obstoječi zapisek';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Dodaj zapiske v »$folder«';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Dodano v »$folder«';
  }

  @override
  String get removedFromFolderSnack => 'Odstranjeno iz mape';

  @override
  String get noNotesToAdd => 'Ni več zapiskov za dodajanje';

  @override
  String get add => 'Dodaj';

  @override
  String get autopoolColName => 'Oznaka';

  @override
  String get autopoolColOfficeVersion => 'Enota in različica';

  @override
  String get autopoolColLocation => 'Kraj';

  @override
  String get autopoolColInventory => 'Inventarna številka';

  @override
  String get autopoolColSerial => 'Serijska številka';

  @override
  String get autopoolColDate => 'Datum';

  @override
  String get autopoolAddRow => 'Dodaj vrstico';

  @override
  String get autopoolAddRowFull => 'Cela vrstica (6 polj)';

  @override
  String get autopoolAddRow4 => 'Kratka vrstica (4 polja)';

  @override
  String get autopoolAddRow2 => 'Kratka vrstica (2 polji)';

  @override
  String get autopoolMoveRow => 'Premakni';

  @override
  String get autopoolDuplicateRow => 'Podvoji vrstico';

  @override
  String get autopoolDeleteRow => 'Izbriši vrstico';

  @override
  String get autopoolMarkRow => 'Označi / odstrani oznako';

  @override
  String get autopoolRowColor => 'Barva vrstice';

  @override
  String get autopoolNoColor => 'Brez barve';

  @override
  String get autopoolRenameColumn => 'Preimenuj stolpec';

  @override
  String get autopoolResetColumn => 'Ponastavi na privzeto';

  @override
  String get autopoolColumnLabel => 'Ime stolpca';

  @override
  String get autopoolScan => 'Skeniraj';

  @override
  String get autopoolScanTitle => 'Skeniraj napravo';

  @override
  String autopoolScanAim(String field) {
    return 'Črtno kodo za »$field« držite v okvirju';
  }

  @override
  String get autopoolScanComplete =>
      'Obe številki sta zajeti – vnesete ju z gumbom »Prevzemi«';

  @override
  String get autopoolScanApply => 'Prevzemi';

  @override
  String get autopoolScanTorch => 'Svetilka';

  @override
  String get autopoolScanNoPermission =>
      'Ni dostopa do kamere. Dovolite ga za Notizblock AW v nastavitvah Androida.';

  @override
  String get autopoolScanCameraError => 'Kamere ni bilo mogoče zagnati.';

  @override
  String get autopoolScanPhoto => 'Fotografija';

  @override
  String get autopoolScanGallery => 'Galerija';

  @override
  String get autopoolScanSmallHint =>
      'Majhna koda? Povečajte z dvema prstoma ali tapnite »Fotografija«';

  @override
  String get autopoolScanSearching => 'Iskanje kod …';

  @override
  String get autopoolScanNothing =>
      'Koda ni bila najdena. Približajte se, dodajte svetlobo ali držite telefon bolj naravnost.';

  @override
  String get autopoolScanUnreadable => 'Slike ni bilo mogoče prebrati.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplikacije za kamero ni bilo mogoče odpreti.';

  @override
  String autopoolScanChoose(String field) {
    return 'Kaj naj bo v »$field«?';
  }

  @override
  String get autopoolScanWhole => 'celotna vsebina';

  @override
  String get moveUp => 'Premakni gor';

  @override
  String get moveDown => 'Premakni dol';

  @override
  String get openLink => 'Odpri povezavo';

  @override
  String get searchWeb => 'Išči po spletu';

  @override
  String get linkOpenFailed => 'Povezave ni bilo mogoče odpreti';

  @override
  String get ctxCut => 'Izreži';

  @override
  String get ctxPaste => 'Prilepi';

  @override
  String get readOnly => 'Samo za branje';

  @override
  String get creator => 'Avtor';

  @override
  String get toolsUsed => 'Uporabljena orodja';

  @override
  String get aiNotice =>
      'Ta aplikacija je bila razvita s pomočjo umetne inteligence (Claude Code). Programska koda in besedila so delno ustvarjeni z umetno inteligenco in jih je avtor pregledal.';

  @override
  String get feedback => 'Povratne informacije in vprašanja';

  @override
  String get supportDevelopment => 'Podpri razvoj';

  @override
  String get supportDevelopmentText =>
      'Notizblock je brezplačen in brez oglasov. Če vam je aplikacija všeč, lahko nadaljnji razvoj podprete s prostovoljnim zneskom. Nič se ne odklene – to je zgolj zahvala.';

  @override
  String get supportThanks => 'Najlepša hvala za vašo podporo!';

  @override
  String get supportPending => 'Plačilo se še obdeluje. Hvala!';

  @override
  String get supportUnavailable =>
      'Podpora trenutno ni mogoča. Poskusite znova pozneje.';

  @override
  String get supportFailed => 'Plačilo ni uspelo.';

  @override
  String get close => 'Zapri';

  @override
  String get bibleVerse1Ref => 'Kološanom 3,17';

  @override
  String get bibleVerse1Text =>
      'In vse, kar koli delate z besedo ali dejanjem, delajte v imenu Gospoda Jezusa in po njem zahvaljujte Boga Očeta.';

  @override
  String get bibleVerse2Ref => 'Janez 14,6';

  @override
  String get bibleVerse2Text =>
      'Jezus mu je rekel: »Jaz sem pot, resnica in življenje. Nihče ne pride k Očetu razen po meni.«';

  @override
  String get printExport => 'Natisni';

  @override
  String get printExportTitle => 'Tiskanje in izvoz';

  @override
  String get printSystem => 'Natisni';

  @override
  String get printSystemSubtitle => 'Sistemsko pogovorno okno (tiskalnik/PDF)';

  @override
  String get exportPdf => 'Shrani kot PDF';

  @override
  String get exportTxt => 'Shrani kot besedilno datoteko';

  @override
  String get exportWord => 'Shrani kot dokument Word';

  @override
  String exportSaved(String file) {
    return 'Shranjeno: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Izvoz ni uspel: $error';
  }

  @override
  String get shareImportTitle => 'Prevzemi besedilo';

  @override
  String get shareImportNewNote => 'V nov zapisek';

  @override
  String get shareImportNewNoteSubtitle => 'Ustvari nov zapisek z besedilom';

  @override
  String get shareImportExisting => 'V obstoječi zapisek';

  @override
  String get shareImportExistingSubtitle =>
      'Vstavi besedilo v obstoječi zapisek';

  @override
  String get shareImportChooseNote => 'Izberi zapisek';

  @override
  String get shareInsertPositionTitle => 'Kam vstaviti?';

  @override
  String get shareInsertTop => 'Vstavi zgoraj';

  @override
  String get shareInsertBottom => 'Vstavi spodaj';

  @override
  String shareInsertedSnack(String title) {
    return 'Besedilo vstavljeno v »$title«';
  }

  @override
  String get selectNotes => 'Izberi';

  @override
  String selectedCount(int count) {
    return 'Izbrano: $count';
  }

  @override
  String get selectAllNotes => 'Izberi vse';

  @override
  String deleteNotesConfirm(int count) {
    return 'Res izbrisati izbrane zapiske ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Premaknjeni zapiski: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Arhivirani zapiski: $count';
  }

  @override
  String get versionHistory => 'Prejšnje različice';

  @override
  String get versionHistoryHint =>
      'Različice iz zgodovine Google Drive (zadnjih 30 na zapisek)';

  @override
  String get versionHistoryEmpty => 'Še ni prejšnjih različic';

  @override
  String get versionHistoryFailed => 'Zgodovine ni bilo mogoče naložiti';

  @override
  String get versionDeletedMarker => 'izbrisano';

  @override
  String get versionCurrent => 'Trenutno prikazano';

  @override
  String get versionDiverged => 'Različica, ki odstopa';

  @override
  String get versionCommon => 'Zadnja skupna različica';

  @override
  String get versionOnlyHere => 'Samo v tej različici';

  @override
  String get versionOnlyCurrent => 'Samo v trenutnem zapisku';

  @override
  String get versionSameText => 'Enako besedilo kot v trenutnem zapisku';

  @override
  String get versionRestore => 'Obnovi';

  @override
  String versionRestoreConfirm(String date) {
    return 'Obnoviti različico z dne $date? Trenutna različica ostane v zgodovini.';
  }

  @override
  String versionRestored(String date) {
    return 'Različica z dne $date je obnovljena';
  }

  @override
  String conflictDetected(String title) {
    return 'Spor: »$title« je bil spremenjen na dveh napravah. Preverite prejšnjo različico.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Spor: zapiski, spremenjeni na dveh napravah: $count. Preverite prejšnje različice.';
  }

  @override
  String get yesterday => 'Včeraj';

  @override
  String get pinned => 'Pripeto';

  @override
  String get languageSystem => 'Jezik naprave';

  @override
  String get openAsStickyNote => 'Odpri kot lepljiv listek';

  @override
  String get openAsStickyNoteSubtitle => 'Odpre se v lastnem oknu';

  @override
  String get syncBusyOtherWindow => 'V drugem oknu že poteka sinhronizacija';

  @override
  String get syncFolderFailed => 'Mape v Google Drive ni bilo mogoče ustvariti';

  @override
  String get syncSignInExpired =>
      'Prijava je potekla – znova se prijavite v nastavitvah';

  @override
  String get desktopSection => 'Računalnik';

  @override
  String get textFormatting => 'Oblikovanje besedila';

  @override
  String get textFormattingSubtitle =>
      'Krepko, ležeče, podčrtano, barva in velikost za označeno besedilo. Predogled na seznamu, tiskanje in starejše različice aplikacije prikazujejo le navadno besedilo.';

  @override
  String get spellCheck => 'Preveri črkovanje';

  @override
  String get spellCheckSubtitle =>
      'Tipkarske napake podčrta z rdečo valovito črto, predlogi so v priročnem meniju besede. Preverja se v jeziku aplikacije.';

  @override
  String get spellAddToDictionary => 'Dodaj v slovar';

  @override
  String get spellIgnore => 'Prezri';

  @override
  String get spellNoSuggestions => 'Ni predlogov';

  @override
  String get spellDeleteRepeated => 'Izbriši ponovljeno besedo';

  @override
  String get spellOwnWords => 'Lastne besede';

  @override
  String get spellOwnWordsSubtitle =>
      'Ogled in odstranitev besed, dodanih v slovar';

  @override
  String get spellOwnWordsEmpty => 'Še ni lastnih besed';

  @override
  String get spellOwnWordsSynced =>
      'Sinhronizira se z vašimi drugimi napravami prek Google Drive.';

  @override
  String get formatBold => 'Krepko';

  @override
  String get formatItalic => 'Ležeče';

  @override
  String get formatUnderline => 'Podčrtano';

  @override
  String get formatColor => 'Barva besedila';

  @override
  String get formatColorAuto => 'Samodejno';

  @override
  String get formatSizeSmall => 'Majhno';

  @override
  String get formatSizeNormal => 'Običajno';

  @override
  String get formatSizeLarge => 'Veliko';

  @override
  String get formatSizeHuge => 'Zelo veliko';

  @override
  String get formatClear => 'Počisti oblikovanje';

  @override
  String get tabMode => 'Način z zavihki';

  @override
  String get tabModeSubtitle =>
      'Zapiski se odprejo drug ob drugem kot zavihki v glavnem oknu. Odprti zavihki se ob naslednjem zagonu obnovijo.';

  @override
  String get closeTab => 'Zapri zavihek';

  @override
  String get closeOtherTabs => 'Zapri druge zavihke';

  @override
  String get newOrOpenNote => 'Nov zapisek ali odpri obstoječega';

  @override
  String get tabMenuNew => 'Novo';

  @override
  String get tabMenuOpen => 'Odpri';

  @override
  String get fileBackupSection => 'Varnostna kopija brez Google Drive';

  @override
  String get fileBackupCreate => 'Shrani kopijo v datoteko';

  @override
  String get fileBackupCreateSubtitle =>
      'Vsi zapiski z arhivom in mapami v eni datoteki, po želji z geslom';

  @override
  String get fileBackupRestore => 'Obnovi iz datoteke';

  @override
  String get fileBackupRestoreConfirm =>
      'Manjkajoči zapiski se dodajo, starejši se zamenjajo z različico iz datoteke. Novejši zapiski ostanejo, nič se ne izbriše.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Dodano: $added, posodobljeno: $updated, nespremenjeno: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ta datoteka ni varnostna kopija aplikacije Notizblock ali je poškodovana';

  @override
  String get fileBackupEncrypt => 'Šifriraj z geslom';

  @override
  String get fileBackupPassword => 'Geslo';

  @override
  String get fileBackupPasswordRepeat => 'Ponovi geslo';

  @override
  String get fileBackupPasswordMismatch => 'Gesli se ne ujemata';

  @override
  String get fileBackupPasswordWarning =>
      'Brez tega gesla varnostne kopije ni mogoče odpreti. Gesla ni mogoče ponastaviti.';

  @override
  String get fileBackupPasswordWrong =>
      'Napačno geslo ali poškodovana datoteka';
}
