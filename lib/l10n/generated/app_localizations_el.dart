// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Νέα σημείωση';

  @override
  String get settings => 'Ρυθμίσεις';

  @override
  String get search => 'Αναζήτηση';

  @override
  String get searchHint => 'Αναζήτηση σημειώσεων...';

  @override
  String get findPrevious => 'Προηγούμενο αποτέλεσμα';

  @override
  String get findNext => 'Επόμενο αποτέλεσμα';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get deleteNote => 'Διαγραφή σημείωσης';

  @override
  String get deleteNoteConfirm =>
      'Θέλετε σίγουρα να διαγράψετε αυτή τη σημείωση;';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get noNotes => 'Δεν υπάρχουν σημειώσεις';

  @override
  String get noNotesHint => 'Πατήστε + για νέα σημείωση';

  @override
  String get noSearchResults => 'Κανένα αποτέλεσμα';

  @override
  String get emptyNote => 'Κενή σημείωση';

  @override
  String get pin => 'Καρφίτσωμα';

  @override
  String get unpin => 'Ξεκαρφίτσωμα';

  @override
  String get color => 'Χρώμα';

  @override
  String get archive => 'Αρχειοθέτηση';

  @override
  String get titleHint => 'Τίτλος';

  @override
  String get contentHint => 'Γράψτε μια σημείωση...';

  @override
  String createdAt(String date) {
    return 'Δημιουργία: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Τροποποίηση: $date';
  }

  @override
  String get language => 'Γλώσσα';

  @override
  String get theme => 'Εμφάνιση';

  @override
  String get themeSystem => 'Σύστημα';

  @override
  String get themeLight => 'Φωτεινό';

  @override
  String get themeDark => 'Σκούρο';

  @override
  String get defaultColor => 'Προεπιλεγμένο χρώμα';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Σύνδεση';

  @override
  String get signOut => 'Αποσύνδεση';

  @override
  String signedInAs(String email) {
    return 'Συνδεθήκατε ως $email';
  }

  @override
  String get sync => 'Συγχρονισμός';

  @override
  String get autoSync => 'Αυτόματος συγχρονισμός';

  @override
  String lastSync(String date) {
    return 'Τελευταίος συγχρονισμός: $date';
  }

  @override
  String get neverSynced => 'Δεν έχει συγχρονιστεί ακόμη';

  @override
  String get syncSuccess => 'Ο συγχρονισμός ολοκληρώθηκε';

  @override
  String get syncFailed => 'Ο συγχρονισμός απέτυχε';

  @override
  String uploaded(int count) {
    return 'Μεταφορτώθηκαν: $count';
  }

  @override
  String downloaded(int count) {
    return 'Λήφθηκαν: $count';
  }

  @override
  String get createBackup => 'Δημιουργία αντιγράφου ασφαλείας';

  @override
  String get restoreBackup => 'Επαναφορά αντιγράφου ασφαλείας';

  @override
  String get restore => 'Επαναφορά';

  @override
  String get restoreConfirm =>
      'Όλες οι τοπικές σημειώσεις θα αντικατασταθούν. Συνέχεια;';

  @override
  String get backupSuccess => 'Το αντίγραφο ασφαλείας δημιουργήθηκε';

  @override
  String get backupFailed => 'Η δημιουργία αντιγράφου ασφαλείας απέτυχε';

  @override
  String get restoreSuccess => 'Το αντίγραφο ασφαλείας επαναφέρθηκε';

  @override
  String get restoreFailed => 'Η επαναφορά απέτυχε';

  @override
  String get about => 'Πληροφορίες';

  @override
  String get version => 'Έκδοση';

  @override
  String get openInWindow => 'Άνοιγμα σε νέο παράθυρο';

  @override
  String get pinAsWidget => 'Καρφίτσωμα ως widget';

  @override
  String get unpinWidget => 'Ξεκαρφίτσωμα widget';

  @override
  String get stickyClosesWindow => 'Κλείνει αυτό το παράθυρο';

  @override
  String get openMainMenu => 'Άνοιγμα κύριου μενού';

  @override
  String get moreOptions => 'Περισσότερες επιλογές';

  @override
  String get noteNotFound => 'Η σημείωση δεν βρέθηκε';

  @override
  String get stickyNoFoldersYet =>
      'Δεν υπάρχουν ακόμη φάκελοι. Νέους φακέλους δημιουργείτε στο κύριο παράθυρο.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Μετακινήθηκε στο «$folder»';
  }

  @override
  String get chooseColor => 'Επιλογή χρώματος';

  @override
  String get syncNow => 'Συγχρονισμός τώρα';

  @override
  String get autostart => 'Αυτόματη εκκίνηση';

  @override
  String get autostartSubtitle =>
      'Αυτόματο άνοιγμα των widget κατά την εκκίνηση του συστήματος';

  @override
  String get showMainWindow => 'Άνοιγμα κύριου παραθύρου κατά την εκκίνηση';

  @override
  String get showMainWindowSubtitle =>
      'Από προεπιλογή ανοίγουν μόνο τα καρφιτσωμένα widget';

  @override
  String get fontSize => 'Μέγεθος γραμματοσειράς';

  @override
  String get fontSizeSample => 'Δείγμα κειμένου';

  @override
  String get undo => 'Αναίρεση';

  @override
  String get redo => 'Επανάληψη';

  @override
  String get notSignedIn => 'Δεν έχετε συνδεθεί στο Google Drive';

  @override
  String get archiveAndRestore => 'Αρχείο και επαναφορά';

  @override
  String get archivedTab => 'Αρχειοθετημένες';

  @override
  String get deletedTab => 'Διαγραμμένες';

  @override
  String get noArchivedNotes => 'Δεν υπάρχουν αρχειοθετημένες σημειώσεις';

  @override
  String get noDeletedNotes => 'Δεν υπάρχουν διαγραμμένες σημειώσεις';

  @override
  String get deletedSignInHint =>
      'Συνδεθείτε στο Google Drive για να δείτε τις διαγραμμένες σημειώσεις';

  @override
  String get deletedLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση των διαγραμμένων σημειώσεων';

  @override
  String get noteRestored => 'Η σημείωση επαναφέρθηκε';

  @override
  String deletedOn(String date) {
    return 'Διαγραφή: $date';
  }

  @override
  String get deletePermanently => 'Οριστική διαγραφή';

  @override
  String get deletePermanentlyConfirm =>
      'Οριστική διαγραφή αυτής της σημείωσης; Δεν μπορεί να αναιρεθεί.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Τι θέλετε να δημιουργήσετε;';

  @override
  String get noteTypeNote => 'Σημείωση';

  @override
  String get noteTypeNoteSubtitle => 'Απλή σημείωση κειμένου';

  @override
  String get noteTypeAutopoolSubtitle => 'Πίνακας (λίστα συσκευών)';

  @override
  String get noteTypeShoppingSubtitle => 'Τσεκάρισμα ειδών, μέτρηση ποσοτήτων';

  @override
  String get shoppingList => 'Λίστα αγορών';

  @override
  String get shoppingItemHint => 'Είδος';

  @override
  String get shoppingAddItem => 'Προσθήκη είδους';

  @override
  String shoppingCompleted(int count) {
    return 'Ολοκληρώθηκαν ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Διαγραφή είδους';

  @override
  String get shoppingSortAZ => 'Αλφαβητική ταξινόμηση (Α–Ω)';

  @override
  String get shoppingSortZA => 'Αλφαβητική ταξινόμηση (Ω–Α)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'Απομένουν $open/$total';
  }

  @override
  String get allNotes => 'Όλες οι σημειώσεις';

  @override
  String get folders => 'Φάκελοι';

  @override
  String get newFolder => 'Νέος φάκελος';

  @override
  String get folderName => 'Όνομα φακέλου';

  @override
  String get renameFolder => 'Μετονομασία φακέλου';

  @override
  String get deleteFolder => 'Διαγραφή φακέλου';

  @override
  String deleteFolderConfirm(String name) {
    return 'Διαγραφή του φακέλου «$name»; Οι σημειώσεις του διατηρούνται και δεν θα ανήκουν πλέον σε φάκελο.';
  }

  @override
  String get moveToFolder => 'Μετακίνηση σε φάκελο';

  @override
  String get noFolder => 'Χωρίς φάκελο';

  @override
  String get addExistingNote => 'Προσθήκη υπάρχουσας σημείωσης';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Προσθήκη σημειώσεων στο «$folder»';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Προστέθηκε στο «$folder»';
  }

  @override
  String get removedFromFolderSnack => 'Αφαιρέθηκε από τον φάκελο';

  @override
  String get noNotesToAdd => 'Δεν υπάρχουν άλλες σημειώσεις για προσθήκη';

  @override
  String get add => 'Προσθήκη';

  @override
  String get autopoolColName => 'Ονομασία';

  @override
  String get autopoolColOfficeVersion => 'Τμήμα & έκδοση';

  @override
  String get autopoolColLocation => 'Τοποθεσία';

  @override
  String get autopoolColInventory => 'Αρ. απογραφής';

  @override
  String get autopoolColSerial => 'Σειριακός αριθμός';

  @override
  String get autopoolColDate => 'Ημερομηνία';

  @override
  String get autopoolAddRow => 'Προσθήκη γραμμής';

  @override
  String get autopoolAddRowFull => 'Πλήρης γραμμή (6 πεδία)';

  @override
  String get autopoolAddRow4 => 'Σύντομη γραμμή (4 πεδία)';

  @override
  String get autopoolAddRow2 => 'Σύντομη γραμμή (2 πεδία)';

  @override
  String get autopoolMoveRow => 'Μετακίνηση';

  @override
  String get autopoolDuplicateRow => 'Διπλασιασμός γραμμής';

  @override
  String get autopoolDeleteRow => 'Διαγραφή γραμμής';

  @override
  String get autopoolMarkRow => 'Επισήμανση / κατάργηση επισήμανσης';

  @override
  String get autopoolRowColor => 'Χρώμα γραμμής';

  @override
  String get autopoolNoColor => 'Χωρίς χρώμα';

  @override
  String get autopoolRenameColumn => 'Μετονομασία στήλης';

  @override
  String get autopoolResetColumn => 'Επαναφορά προεπιλογής';

  @override
  String get autopoolColumnLabel => 'Όνομα στήλης';

  @override
  String get autopoolScan => 'Σάρωση';

  @override
  String get autopoolScanTitle => 'Σάρωση συσκευής';

  @override
  String autopoolScanAim(String field) {
    return 'Κρατήστε τον γραμμωτό κώδικα για «$field» μέσα στο πλαίσιο';
  }

  @override
  String get autopoolScanComplete =>
      'Καταγράφηκαν και οι δύο αριθμοί – πατήστε «Εφαρμογή» για καταχώριση';

  @override
  String get autopoolScanApply => 'Εφαρμογή';

  @override
  String get autopoolScanTorch => 'Φακός';

  @override
  String get autopoolScanNoPermission =>
      'Δεν υπάρχει πρόσβαση στην κάμερα. Επιτρέψτε την για το Notizblock AW στις ρυθμίσεις του Android.';

  @override
  String get autopoolScanCameraError =>
      'Δεν ήταν δυνατή η εκκίνηση της κάμερας.';

  @override
  String get autopoolScanPhoto => 'Φωτογραφία';

  @override
  String get autopoolScanGallery => 'Συλλογή';

  @override
  String get autopoolScanSmallHint =>
      'Μικρός κώδικας; Μεγεθύνετε με δύο δάχτυλα ή πατήστε «Φωτογραφία»';

  @override
  String get autopoolScanSearching => 'Αναζήτηση κωδικών …';

  @override
  String get autopoolScanNothing =>
      'Δεν βρέθηκε κώδικας. Πλησιάστε, προσθέστε φως ή κρατήστε το τηλέφωνο πιο ίσια.';

  @override
  String get autopoolScanUnreadable =>
      'Δεν ήταν δυνατή η ανάγνωση της εικόνας.';

  @override
  String get autopoolScanPhotoFailed =>
      'Δεν ήταν δυνατό το άνοιγμα της εφαρμογής κάμερας.';

  @override
  String autopoolScanChoose(String field) {
    return 'Τι να μπει στο «$field»;';
  }

  @override
  String get autopoolScanWhole => 'όλο το περιεχόμενο';

  @override
  String get moveUp => 'Μετακίνηση πάνω';

  @override
  String get moveDown => 'Μετακίνηση κάτω';

  @override
  String get openLink => 'Άνοιγμα συνδέσμου';

  @override
  String get searchWeb => 'Αναζήτηση στο διαδίκτυο';

  @override
  String get linkOpenFailed => 'Δεν ήταν δυνατό το άνοιγμα του συνδέσμου';

  @override
  String get ctxCut => 'Αποκοπή';

  @override
  String get ctxPaste => 'Επικόλληση';

  @override
  String get readOnly => 'Μόνο ανάγνωση';

  @override
  String get creator => 'Δημιουργός';

  @override
  String get toolsUsed => 'Εργαλεία που χρησιμοποιήθηκαν';

  @override
  String get aiNotice =>
      'Αυτή η εφαρμογή αναπτύχθηκε με τη βοήθεια τεχνητής νοημοσύνης (Claude Code). Μέρος του κώδικα και των κειμένων δημιουργήθηκε από ΤΝ και ελέγχθηκε από τον δημιουργό.';

  @override
  String get feedback => 'Σχόλια και ερωτήσεις';

  @override
  String get supportDevelopment => 'Υποστήριξη ανάπτυξης';

  @override
  String get supportDevelopmentText =>
      'Το Notizblock είναι δωρεάν και χωρίς διαφημίσεις. Αν σας αρέσει η εφαρμογή, μπορείτε να υποστηρίξετε την περαιτέρω ανάπτυξή της με ένα προαιρετικό ποσό. Δεν ξεκλειδώνεται τίποτα – είναι απλώς ένα ευχαριστώ.';

  @override
  String get supportThanks => 'Σας ευχαριστούμε πολύ για την υποστήριξη!';

  @override
  String get supportPending =>
      'Η πληρωμή βρίσκεται ακόμη σε επεξεργασία. Ευχαριστούμε!';

  @override
  String get supportUnavailable =>
      'Η υποστήριξη δεν είναι δυνατή αυτή τη στιγμή. Δοκιμάστε ξανά αργότερα.';

  @override
  String get supportFailed => 'Η πληρωμή δεν ολοκληρώθηκε.';

  @override
  String get close => 'Κλείσιμο';

  @override
  String get bibleVerse1Ref => 'Προς Κολοσσαείς 3:17';

  @override
  String get bibleVerse1Text =>
      'Και παν ό,τι εάν πράττητε εν λόγω ή εν έργω, πάντα πράττετε εν ονόματι του Κυρίου Ιησού, ευχαριστούντες τω Θεώ και Πατρί δι’ αυτού.';

  @override
  String get bibleVerse2Ref => 'Ιωάννης 14:6';

  @override
  String get bibleVerse2Text =>
      'Λέγει προς αυτόν ο Ιησούς· Εγώ είμαι η οδός και η αλήθεια και η ζωή· ουδείς έρχεται προς τον Πατέρα ειμή δι’ εμού.';

  @override
  String get printExport => 'Εκτύπωση';

  @override
  String get printExportTitle => 'Εκτύπωση και εξαγωγή';

  @override
  String get printSystem => 'Εκτύπωση';

  @override
  String get printSystemSubtitle => 'Παράθυρο συστήματος (εκτυπωτής/PDF)';

  @override
  String get exportPdf => 'Αποθήκευση ως PDF';

  @override
  String get exportTxt => 'Αποθήκευση ως αρχείο κειμένου';

  @override
  String get exportWord => 'Αποθήκευση ως έγγραφο Word';

  @override
  String exportSaved(String file) {
    return 'Αποθηκεύτηκε: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Η εξαγωγή απέτυχε: $error';
  }

  @override
  String get shareImportTitle => 'Λήψη κειμένου';

  @override
  String get shareImportNewNote => 'Σε νέα σημείωση';

  @override
  String get shareImportNewNoteSubtitle =>
      'Δημιουργεί νέα σημείωση με το κείμενο';

  @override
  String get shareImportExisting => 'Σε υπάρχουσα σημείωση';

  @override
  String get shareImportExistingSubtitle =>
      'Εισαγωγή του κειμένου σε υπάρχουσα σημείωση';

  @override
  String get shareImportChooseNote => 'Επιλογή σημείωσης';

  @override
  String get shareInsertPositionTitle => 'Πού να γίνει η εισαγωγή;';

  @override
  String get shareInsertTop => 'Εισαγωγή επάνω';

  @override
  String get shareInsertBottom => 'Εισαγωγή κάτω';

  @override
  String shareInsertedSnack(String title) {
    return 'Το κείμενο εισήχθη στο «$title»';
  }

  @override
  String get selectNotes => 'Επιλογή';

  @override
  String selectedCount(int count) {
    return 'Επιλέχθηκαν: $count';
  }

  @override
  String get selectAllNotes => 'Επιλογή όλων';

  @override
  String deleteNotesConfirm(int count) {
    return 'Διαγραφή των επιλεγμένων σημειώσεων ($count);';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Μετακινήθηκαν σημειώσεις: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Αρχειοθετήθηκαν σημειώσεις: $count';
  }

  @override
  String get versionHistory => 'Προηγούμενες εκδόσεις';

  @override
  String get versionHistoryHint =>
      'Εκδόσεις από το ιστορικό του Google Drive (οι 30 πιο πρόσφατες ανά σημείωση)';

  @override
  String get versionHistoryEmpty => 'Δεν υπάρχουν ακόμη προηγούμενες εκδόσεις';

  @override
  String get versionHistoryFailed => 'Δεν ήταν δυνατή η φόρτωση του ιστορικού';

  @override
  String get versionDeletedMarker => 'διαγράφηκε';

  @override
  String get versionCurrent => 'Εμφανίζεται τώρα';

  @override
  String get versionDiverged => 'Έκδοση που αποκλίνει';

  @override
  String get versionCommon => 'Τελευταία κοινή έκδοση';

  @override
  String get versionOnlyHere => 'Μόνο σε αυτή την έκδοση';

  @override
  String get versionOnlyCurrent => 'Μόνο στην τρέχουσα σημείωση';

  @override
  String get versionSameText => 'Ίδιο κείμενο με την τρέχουσα σημείωση';

  @override
  String get versionRestore => 'Επαναφορά';

  @override
  String versionRestoreConfirm(String date) {
    return 'Επαναφορά της έκδοσης της $date; Η τρέχουσα έκδοση παραμένει στο ιστορικό.';
  }

  @override
  String versionRestored(String date) {
    return 'Η έκδοση της $date επαναφέρθηκε';
  }

  @override
  String conflictDetected(String title) {
    return 'Διένεξη: η «$title» άλλαξε σε δύο συσκευές. Ελέγξτε την προηγούμενη έκδοση.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Διένεξη: σημειώσεις που άλλαξαν σε δύο συσκευές: $count. Ελέγξτε τις προηγούμενες εκδόσεις.';
  }

  @override
  String get yesterday => 'Χθες';

  @override
  String get pinned => 'Καρφιτσωμένες';

  @override
  String get languageSystem => 'Γλώσσα συσκευής';

  @override
  String get openAsStickyNote => 'Άνοιγμα ως αυτοκόλλητο σημείωμα';

  @override
  String get openAsStickyNoteSubtitle => 'Ανοίγει σε δικό του παράθυρο';

  @override
  String get syncBusyOtherWindow => 'Ήδη γίνεται συγχρονισμός σε άλλο παράθυρο';

  @override
  String get syncFolderFailed =>
      'Δεν ήταν δυνατή η δημιουργία του φακέλου στο Google Drive';

  @override
  String get syncSignInExpired =>
      'Η σύνδεση έληξε – συνδεθείτε ξανά από τις ρυθμίσεις';

  @override
  String get desktopSection => 'Υπολογιστής';

  @override
  String get textFormatting => 'Μορφοποίηση κειμένου';

  @override
  String get textFormattingSubtitle =>
      'Έντονα, πλάγια, υπογράμμιση, χρώμα και μέγεθος για το επιλεγμένο κείμενο. Η προεπισκόπηση στη λίστα, η εκτύπωση και παλαιότερες εκδόσεις της εφαρμογής δείχνουν μόνο απλό κείμενο.';

  @override
  String get spellCheck => 'Έλεγχος ορθογραφίας';

  @override
  String get spellCheckSubtitle =>
      'Υπογραμμίζει τα τυπογραφικά λάθη με κόκκινη κυματιστή γραμμή· οι προτάσεις βρίσκονται στο μενού περιβάλλοντος της λέξης. Ο έλεγχος γίνεται στη γλώσσα της εφαρμογής.';

  @override
  String get spellAddToDictionary => 'Προσθήκη στο λεξικό';

  @override
  String get spellIgnore => 'Παράβλεψη';

  @override
  String get spellNoSuggestions => 'Δεν υπάρχουν προτάσεις';

  @override
  String get spellDeleteRepeated => 'Διαγραφή επαναλαμβανόμενης λέξης';

  @override
  String get spellOwnWords => 'Δικές σας λέξεις';

  @override
  String get spellOwnWordsSubtitle =>
      'Προβολή και αφαίρεση λέξεων που προστέθηκαν στο λεξικό';

  @override
  String get spellOwnWordsEmpty => 'Δεν υπάρχουν ακόμη δικές σας λέξεις';

  @override
  String get spellOwnWordsSynced =>
      'Συγχρονίζεται με τις άλλες συσκευές σας μέσω Google Drive.';

  @override
  String get formatBold => 'Έντονα';

  @override
  String get formatItalic => 'Πλάγια';

  @override
  String get formatUnderline => 'Υπογράμμιση';

  @override
  String get formatColor => 'Χρώμα κειμένου';

  @override
  String get formatColorAuto => 'Αυτόματο';

  @override
  String get formatSizeSmall => 'Μικρό';

  @override
  String get formatSizeNormal => 'Κανονικό';

  @override
  String get formatSizeLarge => 'Μεγάλο';

  @override
  String get formatSizeHuge => 'Πολύ μεγάλο';

  @override
  String get formatClear => 'Απαλοιφή μορφοποίησης';

  @override
  String get tabMode => 'Λειτουργία καρτελών';

  @override
  String get tabModeSubtitle =>
      'Οι σημειώσεις ανοίγουν η μία δίπλα στην άλλη ως καρτέλες στο κύριο παράθυρο. Οι ανοιχτές καρτέλες επαναφέρονται στην επόμενη εκκίνηση.';

  @override
  String get closeTab => 'Κλείσιμο καρτέλας';

  @override
  String get closeOtherTabs => 'Κλείσιμο των άλλων καρτελών';

  @override
  String get newOrOpenNote => 'Νέα σημείωση ή άνοιγμα υπάρχουσας';

  @override
  String get tabMenuNew => 'Νέο';

  @override
  String get tabMenuOpen => 'Άνοιγμα';

  @override
  String get fileBackupSection => 'Αντίγραφο ασφαλείας χωρίς Google Drive';

  @override
  String get fileBackupCreate => 'Αποθήκευση σε αρχείο';

  @override
  String get fileBackupCreateSubtitle =>
      'Όλες οι σημειώσεις με αρχειοθήκη και φακέλους σε ένα αρχείο, προαιρετικά με κωδικό';

  @override
  String get fileBackupRestore => 'Επαναφορά από αρχείο';

  @override
  String get fileBackupRestoreConfirm =>
      'Όσες σημειώσεις λείπουν προστίθενται, οι παλαιότερες αντικαθίστανται από την έκδοση του αρχείου. Οι νεότερες παραμένουν, τίποτα δεν διαγράφεται.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Προστέθηκαν: $added, ενημερώθηκαν: $updated, αμετάβλητες: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Αυτό το αρχείο δεν είναι αντίγραφο ασφαλείας του Notizblock ή είναι κατεστραμμένο';

  @override
  String get fileBackupEncrypt => 'Κρυπτογράφηση με κωδικό';

  @override
  String get fileBackupPassword => 'Κωδικός πρόσβασης';

  @override
  String get fileBackupPasswordRepeat => 'Επανάληψη κωδικού';

  @override
  String get fileBackupPasswordMismatch => 'Οι κωδικοί δεν ταιριάζουν';

  @override
  String get fileBackupPasswordWarning =>
      'Χωρίς αυτόν τον κωδικό το αντίγραφο ασφαλείας δεν ανοίγει. Δεν μπορεί να γίνει επαναφορά του κωδικού.';

  @override
  String get fileBackupPasswordWrong => 'Λάθος κωδικός ή κατεστραμμένο αρχείο';
}
