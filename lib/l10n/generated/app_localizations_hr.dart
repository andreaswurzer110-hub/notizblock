// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Nova bilješka';

  @override
  String get settings => 'Postavke';

  @override
  String get search => 'Pretraži';

  @override
  String get searchHint => 'Pretraži bilješke...';

  @override
  String get findPrevious => 'Prethodni rezultat';

  @override
  String get findNext => 'Sljedeći rezultat';

  @override
  String get delete => 'Izbriši';

  @override
  String get deleteNote => 'Izbriši bilješku';

  @override
  String get deleteNoteConfirm => 'Želite li stvarno izbrisati ovu bilješku?';

  @override
  String get save => 'Spremi';

  @override
  String get cancel => 'Odustani';

  @override
  String get noNotes => 'Nema bilješki';

  @override
  String get noNotesHint => 'Dodirnite + za novu bilješku';

  @override
  String get noSearchResults => 'Nema rezultata';

  @override
  String get emptyNote => 'Prazna bilješka';

  @override
  String get pin => 'Prikvači';

  @override
  String get unpin => 'Otkvači';

  @override
  String get color => 'Boja';

  @override
  String get archive => 'Arhiviraj';

  @override
  String get titleHint => 'Naslov';

  @override
  String get contentHint => 'Napišite bilješku...';

  @override
  String createdAt(String date) {
    return 'Stvoreno: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Izmijenjeno: $date';
  }

  @override
  String get language => 'Jezik';

  @override
  String get theme => 'Izgled';

  @override
  String get themeSystem => 'Sustav';

  @override
  String get themeLight => 'Svijetli';

  @override
  String get themeDark => 'Tamni';

  @override
  String get defaultColor => 'Zadana boja';

  @override
  String get googleDrive => 'Google disk';

  @override
  String get signIn => 'Prijava';

  @override
  String get signOut => 'Odjava';

  @override
  String signedInAs(String email) {
    return 'Prijavljeni ste kao $email';
  }

  @override
  String get sync => 'Sinkroniziraj';

  @override
  String get autoSync => 'Automatska sinkronizacija';

  @override
  String lastSync(String date) {
    return 'Zadnja sinkronizacija: $date';
  }

  @override
  String get neverSynced => 'Još nije sinkronizirano';

  @override
  String get syncSuccess => 'Sinkronizacija uspješna';

  @override
  String get syncFailed => 'Sinkronizacija nije uspjela';

  @override
  String uploaded(int count) {
    return 'Preneseno: $count';
  }

  @override
  String downloaded(int count) {
    return 'Preuzeto: $count';
  }

  @override
  String get createBackup => 'Napravi sigurnosnu kopiju';

  @override
  String get restoreBackup => 'Vrati sigurnosnu kopiju';

  @override
  String get restore => 'Vrati';

  @override
  String get restoreConfirm =>
      'Sve lokalne bilješke bit će prepisane. Nastaviti?';

  @override
  String get backupSuccess => 'Sigurnosna kopija je napravljena';

  @override
  String get backupFailed => 'Izrada sigurnosne kopije nije uspjela';

  @override
  String get restoreSuccess => 'Sigurnosna kopija je vraćena';

  @override
  String get restoreFailed => 'Vraćanje nije uspjelo';

  @override
  String get about => 'O aplikaciji';

  @override
  String get version => 'Verzija';

  @override
  String get openInWindow => 'Otvori u novom prozoru';

  @override
  String get pinAsWidget => 'Prikvači kao widget';

  @override
  String get unpinWidget => 'Otkvači widget';

  @override
  String get stickyClosesWindow => 'Zatvara ovaj prozor';

  @override
  String get openMainMenu => 'Otvori glavni izbornik';

  @override
  String get moreOptions => 'Više mogućnosti';

  @override
  String get noteNotFound => 'Bilješka nije pronađena';

  @override
  String get stickyNoFoldersYet =>
      'Još nema mapa. Nove mape stvarate u glavnom prozoru.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Premješteno u „$folder”';
  }

  @override
  String get chooseColor => 'Odaberi boju';

  @override
  String get syncNow => 'Sinkroniziraj sada';

  @override
  String get autostart => 'Pokreni automatski';

  @override
  String get autostartSubtitle =>
      'Automatski otvori widgete pri pokretanju sustava';

  @override
  String get showMainWindow => 'Otvori glavni prozor pri pokretanju';

  @override
  String get showMainWindowSubtitle =>
      'Prema zadanim postavkama otvaraju se samo prikvačeni widgeti';

  @override
  String get fontSize => 'Veličina slova';

  @override
  String get fontSizeSample => 'Primjer teksta';

  @override
  String get undo => 'Poništi';

  @override
  String get redo => 'Ponovi';

  @override
  String get notSignedIn => 'Niste prijavljeni na Google disk';

  @override
  String get archiveAndRestore => 'Arhiva i vraćanje';

  @override
  String get archivedTab => 'Arhivirano';

  @override
  String get deletedTab => 'Izbrisano';

  @override
  String get noArchivedNotes => 'Nema arhiviranih bilješki';

  @override
  String get noDeletedNotes => 'Nema izbrisanih bilješki';

  @override
  String get deletedSignInHint =>
      'Prijavite se na Google disk za prikaz izbrisanih bilješki';

  @override
  String get deletedLoadFailed => 'Izbrisane bilješke nije moguće učitati';

  @override
  String get noteRestored => 'Bilješka je vraćena';

  @override
  String deletedOn(String date) {
    return 'Izbrisano: $date';
  }

  @override
  String get deletePermanently => 'Izbriši trajno';

  @override
  String get deletePermanentlyConfirm =>
      'Trajno izbrisati ovu bilješku? To se ne može poništiti.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Što želite stvoriti?';

  @override
  String get noteTypeNote => 'Bilješka';

  @override
  String get noteTypeNoteSubtitle => 'Jednostavna tekstna bilješka';

  @override
  String get noteTypeAutopoolSubtitle => 'Tablica (popis uređaja)';

  @override
  String get noteTypeShoppingSubtitle =>
      'Označavanje artikala, brojanje količina';

  @override
  String get shoppingList => 'Popis za kupnju';

  @override
  String get shoppingItemHint => 'Artikl';

  @override
  String get shoppingAddItem => 'Dodaj artikl';

  @override
  String shoppingCompleted(int count) {
    return 'Gotovo ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Izbriši artikl';

  @override
  String get shoppingSortAZ => 'Poredaj abecedno (A–Ž)';

  @override
  String get shoppingSortZA => 'Poredaj abecedno (Ž–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'Preostalo $open/$total';
  }

  @override
  String get allNotes => 'Sve bilješke';

  @override
  String get folders => 'Mape';

  @override
  String get newFolder => 'Nova mapa';

  @override
  String get folderName => 'Naziv mape';

  @override
  String get renameFolder => 'Preimenuj mapu';

  @override
  String get deleteFolder => 'Izbriši mapu';

  @override
  String deleteFolderConfirm(String name) {
    return 'Izbrisati mapu „$name”? Bilješke u njoj ostaju sačuvane i više neće biti ni u jednoj mapi.';
  }

  @override
  String get moveToFolder => 'Premjesti u mapu';

  @override
  String get noFolder => 'Bez mape';

  @override
  String get addExistingNote => 'Dodaj postojeću bilješku';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Dodaj bilješke u „$folder”';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Dodano u „$folder”';
  }

  @override
  String get removedFromFolderSnack => 'Uklonjeno iz mape';

  @override
  String get noNotesToAdd => 'Nema drugih bilješki za dodavanje';

  @override
  String get add => 'Dodaj';

  @override
  String get autopoolColName => 'Naziv';

  @override
  String get autopoolColOfficeVersion => 'Odjel i verzija';

  @override
  String get autopoolColLocation => 'Mjesto';

  @override
  String get autopoolColInventory => 'Inventarni broj';

  @override
  String get autopoolColSerial => 'Serijski broj';

  @override
  String get autopoolColDate => 'Datum';

  @override
  String get autopoolAddRow => 'Dodaj redak';

  @override
  String get autopoolAddRowFull => 'Cijeli redak (6 polja)';

  @override
  String get autopoolAddRow4 => 'Kratki redak (4 polja)';

  @override
  String get autopoolAddRow2 => 'Kratki redak (2 polja)';

  @override
  String get autopoolMoveRow => 'Premjesti';

  @override
  String get autopoolDuplicateRow => 'Udvostruči redak';

  @override
  String get autopoolDeleteRow => 'Izbriši redak';

  @override
  String get autopoolMarkRow => 'Označi / ukloni oznaku';

  @override
  String get autopoolRowColor => 'Boja retka';

  @override
  String get autopoolNoColor => 'Bez boje';

  @override
  String get autopoolRenameColumn => 'Preimenuj stupac';

  @override
  String get autopoolResetColumn => 'Vrati na zadano';

  @override
  String get autopoolColumnLabel => 'Naziv stupca';

  @override
  String get autopoolScan => 'Skeniraj';

  @override
  String get autopoolScanTitle => 'Skeniraj uređaj';

  @override
  String autopoolScanAim(String field) {
    return 'Držite crtični kod za „$field” unutar okvira';
  }

  @override
  String get autopoolScanComplete =>
      'Oba broja su očitana – upišite ih gumbom „Preuzmi”';

  @override
  String get autopoolScanApply => 'Preuzmi';

  @override
  String get autopoolScanTorch => 'Svjetiljka';

  @override
  String get autopoolScanNoPermission =>
      'Nema pristupa kameri. Dopustite ga za Notizblock AW u postavkama Androida.';

  @override
  String get autopoolScanCameraError => 'Kamera se nije mogla pokrenuti.';

  @override
  String get autopoolScanPhoto => 'Fotografija';

  @override
  String get autopoolScanGallery => 'Galerija';

  @override
  String get autopoolScanSmallHint =>
      'Mali kod? Zumirajte s dva prsta ili dodirnite „Fotografija”';

  @override
  String get autopoolScanSearching => 'Traženje kodova …';

  @override
  String get autopoolScanNothing =>
      'Kod nije pronađen. Približite se, dodajte svjetla ili držite telefon ravnije.';

  @override
  String get autopoolScanUnreadable => 'Sliku nije moguće pročitati.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplikaciju kamere nije moguće otvoriti.';

  @override
  String autopoolScanChoose(String field) {
    return 'Što treba biti u „$field”?';
  }

  @override
  String get autopoolScanWhole => 'cijeli sadržaj';

  @override
  String get moveUp => 'Pomakni gore';

  @override
  String get moveDown => 'Pomakni dolje';

  @override
  String get openLink => 'Otvori poveznicu';

  @override
  String get searchWeb => 'Pretraži web';

  @override
  String get linkOpenFailed => 'Poveznicu nije moguće otvoriti';

  @override
  String get ctxCut => 'Izreži';

  @override
  String get ctxPaste => 'Zalijepi';

  @override
  String get readOnly => 'Samo za čitanje';

  @override
  String get creator => 'Autor';

  @override
  String get toolsUsed => 'Korišteni alati';

  @override
  String get aiNotice =>
      'Ova je aplikacija razvijena uz pomoć umjetne inteligencije (Claude Code). Programski kod i tekstovi djelomično su generirani umjetnom inteligencijom i autor ih je provjerio.';

  @override
  String get feedback => 'Povratne informacije i pitanja';

  @override
  String get supportDevelopment => 'Podrži razvoj';

  @override
  String get supportDevelopmentText =>
      'Notizblock je besplatan i bez oglasa. Ako vam se aplikacija sviđa, možete podržati daljnji razvoj dobrovoljnim iznosom. Ništa se ne otključava – to je samo zahvala.';

  @override
  String get supportThanks => 'Hvala vam puno na podršci!';

  @override
  String get supportPending => 'Plaćanje se još obrađuje. Hvala!';

  @override
  String get supportUnavailable =>
      'Podrška trenutačno nije moguća. Pokušajte ponovno kasnije.';

  @override
  String get supportFailed => 'Plaćanje nije uspjelo.';

  @override
  String get close => 'Zatvori';

  @override
  String get bibleVerse1Ref => 'Kološanima 3,17';

  @override
  String get bibleVerse1Text =>
      'I sve što god činite riječju ili djelom, činite sve u ime Gospodina Isusa, zahvaljujući po njemu Bogu i Ocu.';

  @override
  String get bibleVerse2Ref => 'Ivan 14,6';

  @override
  String get bibleVerse2Text =>
      'Isus mu reče: Ja sam put, istina i život. Nitko ne dolazi k Ocu osim po meni.';

  @override
  String get printExport => 'Ispis';

  @override
  String get printExportTitle => 'Ispis i izvoz';

  @override
  String get printSystem => 'Ispis';

  @override
  String get printSystemSubtitle => 'Dijalog sustava (pisač/PDF)';

  @override
  String get exportPdf => 'Spremi kao PDF';

  @override
  String get exportTxt => 'Spremi kao tekstnu datoteku';

  @override
  String get exportWord => 'Spremi kao Word dokument';

  @override
  String exportSaved(String file) {
    return 'Spremljeno: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Izvoz nije uspio: $error';
  }

  @override
  String get shareImportTitle => 'Preuzmi tekst';

  @override
  String get shareImportNewNote => 'U novu bilješku';

  @override
  String get shareImportNewNoteSubtitle => 'Stvara novu bilješku s tekstom';

  @override
  String get shareImportExisting => 'U postojeću bilješku';

  @override
  String get shareImportExistingSubtitle => 'Umetni tekst u postojeću bilješku';

  @override
  String get shareImportChooseNote => 'Odaberi bilješku';

  @override
  String get shareInsertPositionTitle => 'Gdje umetnuti?';

  @override
  String get shareInsertTop => 'Umetni iznad';

  @override
  String get shareInsertBottom => 'Umetni ispod';

  @override
  String shareInsertedSnack(String title) {
    return 'Tekst umetnut u „$title”';
  }

  @override
  String get selectNotes => 'Odaberi';

  @override
  String selectedCount(int count) {
    return 'Odabrano: $count';
  }

  @override
  String get selectAllNotes => 'Odaberi sve';

  @override
  String deleteNotesConfirm(int count) {
    return 'Stvarno izbrisati odabrane bilješke ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Premješteno bilješki: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Arhivirano bilješki: $count';
  }

  @override
  String get versionHistory => 'Ranije verzije';

  @override
  String get versionHistoryHint =>
      'Verzije iz povijesti Google diska (najnovijih 30 po bilješci)';

  @override
  String get versionHistoryEmpty => 'Još nema ranijih verzija';

  @override
  String get versionHistoryFailed => 'Povijest nije moguće učitati';

  @override
  String get versionDeletedMarker => 'izbrisano';

  @override
  String get versionCurrent => 'Trenutačno prikazano';

  @override
  String get versionDiverged => 'Verzija koja odstupa';

  @override
  String get versionCommon => 'Zadnja zajednička verzija';

  @override
  String get versionOnlyHere => 'Samo u ovoj verziji';

  @override
  String get versionOnlyCurrent => 'Samo u trenutačnoj bilješci';

  @override
  String get versionSameText => 'Isti tekst kao u trenutačnoj bilješci';

  @override
  String get versionRestore => 'Vrati';

  @override
  String versionRestoreConfirm(String date) {
    return 'Vratiti verziju od $date? Trenutačna verzija ostaje u povijesti.';
  }

  @override
  String versionRestored(String date) {
    return 'Verzija od $date je vraćena';
  }

  @override
  String conflictDetected(String title) {
    return 'Sukob: „$title” je izmijenjena na dva uređaja. Provjerite raniju verziju.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Sukob: bilješke izmijenjene na dva uređaja ($count). Provjerite ranije verzije.';
  }

  @override
  String get yesterday => 'Jučer';

  @override
  String get pinned => 'Prikvačeno';

  @override
  String get languageSystem => 'Jezik uređaja';

  @override
  String get openAsStickyNote => 'Otvori kao ljepljivu bilješku';

  @override
  String get openAsStickyNoteSubtitle => 'Otvara se u vlastitom prozoru';

  @override
  String get syncBusyOtherWindow =>
      'Sinkronizacija je već u tijeku u drugom prozoru';

  @override
  String get syncFolderFailed => 'Mapu na Google disku nije moguće stvoriti';

  @override
  String get syncSignInExpired =>
      'Prijava je istekla – prijavite se ponovno u postavkama';

  @override
  String get desktopSection => 'Računalo';

  @override
  String get textFormatting => 'Oblikovanje teksta';

  @override
  String get textFormattingSubtitle =>
      'Podebljano, kurziv, podcrtano, boja i veličina za označeni tekst. Pregled na popisu, ispis i starije verzije aplikacije prikazuju samo običan tekst.';

  @override
  String get spellCheck => 'Provjeri pravopis';

  @override
  String get spellCheckSubtitle =>
      'Podcrtava tipfelere crvenom valovitom crtom, prijedlozi su u kontekstnom izborniku riječi. Provjerava se na jeziku aplikacije.';

  @override
  String get spellAddToDictionary => 'Dodaj u rječnik';

  @override
  String get spellIgnore => 'Zanemari';

  @override
  String get spellNoSuggestions => 'Nema prijedloga';

  @override
  String get spellDeleteRepeated => 'Izbriši ponovljenu riječ';

  @override
  String get spellOwnWords => 'Vlastite riječi';

  @override
  String get spellOwnWordsSubtitle =>
      'Pregled i uklanjanje riječi dodanih u rječnik';

  @override
  String get spellOwnWordsEmpty => 'Još nema vlastitih riječi';

  @override
  String get spellOwnWordsSynced =>
      'Sinkronizira se s vašim drugim uređajima putem Google Drivea.';

  @override
  String get formatBold => 'Podebljano';

  @override
  String get formatItalic => 'Kurziv';

  @override
  String get formatUnderline => 'Podcrtano';

  @override
  String get formatColor => 'Boja teksta';

  @override
  String get formatColorAuto => 'Automatski';

  @override
  String get formatSizeSmall => 'Malo';

  @override
  String get formatSizeNormal => 'Normalno';

  @override
  String get formatSizeLarge => 'Veliko';

  @override
  String get formatSizeHuge => 'Vrlo veliko';

  @override
  String get formatClear => 'Ukloni oblikovanje';

  @override
  String get tabMode => 'Način rada s karticama';

  @override
  String get tabModeSubtitle =>
      'Bilješke se otvaraju jedna pokraj druge kao kartice u glavnom prozoru. Otvorene kartice vraćaju se pri sljedećem pokretanju.';

  @override
  String get closeTab => 'Zatvori karticu';

  @override
  String get closeOtherTabs => 'Zatvori ostale kartice';

  @override
  String get newOrOpenNote => 'Nova bilješka ili otvori postojeću';

  @override
  String get tabMenuNew => 'Novo';

  @override
  String get tabMenuOpen => 'Otvori';

  @override
  String get fileBackupSection => 'Sigurnosna kopija bez Google diska';

  @override
  String get fileBackupCreate => 'Spremi kopiju u datoteku';

  @override
  String get fileBackupCreateSubtitle =>
      'Sve bilješke s arhivom i mapama u jednoj datoteci, po želji s lozinkom';

  @override
  String get fileBackupRestore => 'Vrati iz datoteke';

  @override
  String get fileBackupRestoreConfirm =>
      'Bilješke koje nedostaju se dodaju, starije se zamjenjuju verzijom iz datoteke. Novije bilješke ostaju, ništa se ne briše.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Dodano: $added, ažurirano: $updated, nepromijenjeno: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ova datoteka nije sigurnosna kopija aplikacije Notizblock ili je oštećena';

  @override
  String get fileBackupEncrypt => 'Šifriraj lozinkom';

  @override
  String get fileBackupPassword => 'Lozinka';

  @override
  String get fileBackupPasswordRepeat => 'Ponovi lozinku';

  @override
  String get fileBackupPasswordMismatch => 'Lozinke se ne podudaraju';

  @override
  String get fileBackupPasswordWarning =>
      'Bez ove lozinke sigurnosna kopija ne može se otvoriti. Lozinka se ne može vratiti.';

  @override
  String get fileBackupPasswordWrong =>
      'Pogrešna lozinka ili oštećena datoteka';
}
