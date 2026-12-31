// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Albanian (`sq`).
class AppLocalizationsSq extends AppLocalizations {
  AppLocalizationsSq([String locale = 'sq']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Shënim i ri';

  @override
  String get settings => 'Cilësimet';

  @override
  String get search => 'Kërko';

  @override
  String get searchHint => 'Kërko në shënime...';

  @override
  String get findPrevious => 'Rezultati i mëparshëm';

  @override
  String get findNext => 'Rezultati tjetër';

  @override
  String get delete => 'Fshi';

  @override
  String get deleteNote => 'Fshi shënimin';

  @override
  String get deleteNoteConfirm => 'Do ta fshish vërtet këtë shënim?';

  @override
  String get save => 'Ruaj';

  @override
  String get cancel => 'Anulo';

  @override
  String get noNotes => 'Asnjë shënim';

  @override
  String get noNotesHint => 'Prek + për të krijuar një shënim të ri';

  @override
  String get noSearchResults => 'Asnjë rezultat';

  @override
  String get emptyNote => 'Shënim bosh';

  @override
  String get pin => 'Fiksoje';

  @override
  String get unpin => 'Hiqe fiksimin';

  @override
  String get color => 'Ngjyra';

  @override
  String get archive => 'Arkivo';

  @override
  String get titleHint => 'Titulli';

  @override
  String get contentHint => 'Shkruaj një shënim...';

  @override
  String createdAt(String date) {
    return 'Krijuar: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Ndryshuar: $date';
  }

  @override
  String get language => 'Gjuha';

  @override
  String get theme => 'Pamja';

  @override
  String get themeSystem => 'Sistemi';

  @override
  String get themeLight => 'E çelët';

  @override
  String get themeDark => 'E errët';

  @override
  String get defaultColor => 'Ngjyra e parazgjedhur';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Hyr';

  @override
  String get signOut => 'Dil';

  @override
  String signedInAs(String email) {
    return 'Ke hyrë si $email';
  }

  @override
  String get sync => 'Sinkronizo';

  @override
  String get autoSync => 'Sinkronizim automatik';

  @override
  String lastSync(String date) {
    return 'Sinkronizimi i fundit: $date';
  }

  @override
  String get neverSynced => 'Ende i pasinkronizuar';

  @override
  String get syncSuccess => 'Sinkronizimi u krye me sukses';

  @override
  String get syncFailed => 'Sinkronizimi dështoi';

  @override
  String uploaded(int count) {
    return 'Të ngarkuara: $count';
  }

  @override
  String downloaded(int count) {
    return 'Të shkarkuara: $count';
  }

  @override
  String get createBackup => 'Krijo kopje rezervë';

  @override
  String get restoreBackup => 'Rikthe kopjen rezervë';

  @override
  String get restore => 'Rikthe';

  @override
  String get restoreConfirm =>
      'Të gjitha shënimet lokale do të mbishkruhen. Të vazhdohet?';

  @override
  String get backupSuccess => 'Kopja rezervë u krijua me sukses';

  @override
  String get backupFailed => 'Kopja rezervë dështoi';

  @override
  String get restoreSuccess => 'Kopja rezervë u rikthye me sukses';

  @override
  String get restoreFailed => 'Rikthimi dështoi';

  @override
  String get about => 'Rreth';

  @override
  String get version => 'Versioni';

  @override
  String get openInWindow => 'Hape në dritare të re';

  @override
  String get pinAsWidget => 'Fiksoje si widget';

  @override
  String get unpinWidget => 'Hiqe widgetin';

  @override
  String get stickyClosesWindow => 'Mbyll këtë dritare';

  @override
  String get openMainMenu => 'Hap menynë kryesore';

  @override
  String get moreOptions => 'Më shumë opsione';

  @override
  String get noteNotFound => 'Shënimi nuk u gjet';

  @override
  String get stickyNoFoldersYet =>
      'Ende nuk ka dosje. Dosje të reja krijon në dritaren kryesore.';

  @override
  String movedToFolderSnack(String folder) {
    return 'U zhvendos te «$folder»';
  }

  @override
  String get chooseColor => 'Zgjidh ngjyrën';

  @override
  String get syncNow => 'Sinkronizo tani';

  @override
  String get autostart => 'Nis automatikisht';

  @override
  String get autostartSubtitle =>
      'Hap widgetet automatikisht kur niset sistemi';

  @override
  String get showMainWindow => 'Hap dritaren kryesore në nisje';

  @override
  String get showMainWindowSubtitle =>
      'Si parazgjedhje hapen vetëm widgetet e fiksuara';

  @override
  String get fontSize => 'Madhësia e shkronjave';

  @override
  String get fontSizeSample => 'Tekst shembull';

  @override
  String get undo => 'Zhbëj';

  @override
  String get redo => 'Ribëj';

  @override
  String get notSignedIn => 'Nuk ke hyrë në Google Drive';

  @override
  String get archiveAndRestore => 'Arkivi dhe rikthimi';

  @override
  String get archivedTab => 'Të arkivuara';

  @override
  String get deletedTab => 'Të fshira';

  @override
  String get noArchivedNotes => 'Asnjë shënim i arkivuar';

  @override
  String get noDeletedNotes => 'Asnjë shënim i fshirë';

  @override
  String get deletedSignInHint =>
      'Hyr në Google Drive për të parë shënimet e fshira';

  @override
  String get deletedLoadFailed => 'Shënimet e fshira nuk u ngarkuan';

  @override
  String get noteRestored => 'Shënimi u rikthye';

  @override
  String deletedOn(String date) {
    return 'Fshirë: $date';
  }

  @override
  String get deletePermanently => 'Fshi përgjithmonë';

  @override
  String get deletePermanentlyConfirm =>
      'Ta fshish përgjithmonë këtë shënim? Kjo nuk mund të zhbëhet.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Çfarë do të krijosh?';

  @override
  String get noteTypeNote => 'Shënim';

  @override
  String get noteTypeNoteSubtitle => 'Shënim i thjeshtë me tekst';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabelë (lista e pajisjeve)';

  @override
  String get noteTypeShoppingSubtitle => 'Shëno artikujt, numëro sasitë';

  @override
  String get shoppingList => 'Lista e blerjeve';

  @override
  String get shoppingItemHint => 'Artikull';

  @override
  String get shoppingAddItem => 'Shto artikull';

  @override
  String shoppingCompleted(int count) {
    return 'Kryer ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Fshi artikullin';

  @override
  String get shoppingSortAZ => 'Rendit sipas alfabetit (A–Z)';

  @override
  String get shoppingSortZA => 'Rendit sipas alfabetit (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total të mbetura';
  }

  @override
  String get allNotes => 'Të gjitha shënimet';

  @override
  String get folders => 'Dosjet';

  @override
  String get newFolder => 'Dosje e re';

  @override
  String get folderName => 'Emri i dosjes';

  @override
  String get renameFolder => 'Riemërto dosjen';

  @override
  String get deleteFolder => 'Fshi dosjen';

  @override
  String deleteFolderConfirm(String name) {
    return 'Ta fshish dosjen «$name»? Shënimet brenda saj ruhen dhe nuk do të jenë më në asnjë dosje.';
  }

  @override
  String get moveToFolder => 'Zhvendos në dosje';

  @override
  String get noFolder => 'Pa dosje';

  @override
  String get addExistingNote => 'Shto një shënim ekzistues';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Shto shënime te «$folder»';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'U shtua te «$folder»';
  }

  @override
  String get removedFromFolderSnack => 'U hoq nga dosja';

  @override
  String get noNotesToAdd => 'Nuk ka më shënime për të shtuar';

  @override
  String get add => 'Shto';

  @override
  String get autopoolColName => 'Emërtimi';

  @override
  String get autopoolColOfficeVersion => 'Njësia & versioni';

  @override
  String get autopoolColLocation => 'Vendi';

  @override
  String get autopoolColInventory => 'Nr. inventari';

  @override
  String get autopoolColSerial => 'Numri serial';

  @override
  String get autopoolColDate => 'Data';

  @override
  String get autopoolAddRow => 'Shto rresht';

  @override
  String get autopoolAddRowFull => 'Rresht i plotë (6 fusha)';

  @override
  String get autopoolAddRow4 => 'Rresht i shkurtër (4 fusha)';

  @override
  String get autopoolAddRow2 => 'Rresht i shkurtër (2 fusha)';

  @override
  String get autopoolMoveRow => 'Zhvendos';

  @override
  String get autopoolDuplicateRow => 'Dyfisho rreshtin';

  @override
  String get autopoolDeleteRow => 'Fshi rreshtin';

  @override
  String get autopoolMarkRow => 'Shëno / hiq shënimin';

  @override
  String get autopoolRowColor => 'Ngjyra e rreshtit';

  @override
  String get autopoolNoColor => 'Pa ngjyrë';

  @override
  String get autopoolRenameColumn => 'Riemërto kolonën';

  @override
  String get autopoolResetColumn => 'Rikthe parazgjedhjen';

  @override
  String get autopoolColumnLabel => 'Emri i kolonës';

  @override
  String get autopoolScan => 'Skano';

  @override
  String get autopoolScanTitle => 'Skano pajisjen';

  @override
  String autopoolScanAim(String field) {
    return 'Mbaje barkodin për «$field» brenda kornizës';
  }

  @override
  String get autopoolScanComplete =>
      'Të dy numrat u lexuan – shtyp «Merr» për t’i shtuar';

  @override
  String get autopoolScanApply => 'Merr';

  @override
  String get autopoolScanTorch => 'Elektrik dore';

  @override
  String get autopoolScanNoPermission =>
      'Nuk ka qasje në kamerë. Lejoje për Notizblock AW te cilësimet e Android-it.';

  @override
  String get autopoolScanCameraError => 'Kamera nuk mund të nisej.';

  @override
  String get autopoolScanPhoto => 'Foto';

  @override
  String get autopoolScanGallery => 'Galeria';

  @override
  String get autopoolScanSmallHint =>
      'Kod i vogël? Zmadho me dy gishta ose prek «Foto»';

  @override
  String get autopoolScanSearching => 'Po kërkohen kode …';

  @override
  String get autopoolScanNothing =>
      'Nuk u gjet asnjë kod. Afrohu, shto dritë ose mbaje telefonin më drejt.';

  @override
  String get autopoolScanUnreadable => 'Imazhi nuk mund të lexohej.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplikacioni i kamerës nuk mund të hapej.';

  @override
  String autopoolScanChoose(String field) {
    return 'Çfarë të shkojë te «$field»?';
  }

  @override
  String get autopoolScanWhole => 'e gjithë përmbajtja';

  @override
  String get moveUp => 'Lart';

  @override
  String get moveDown => 'Poshtë';

  @override
  String get openLink => 'Hap lidhjen';

  @override
  String get searchWeb => 'Kërko në internet';

  @override
  String get linkOpenFailed => 'Lidhja nuk mund të hapej';

  @override
  String get ctxCut => 'Prit';

  @override
  String get ctxPaste => 'Ngjit';

  @override
  String get readOnly => 'Vetëm për lexim';

  @override
  String get creator => 'Krijuesi';

  @override
  String get toolsUsed => 'Mjetet e përdorura';

  @override
  String get aiNotice =>
      'Ky aplikacion u zhvillua me ndihmën e inteligjencës artificiale (Claude Code). Kodi dhe tekstet janë pjesërisht të krijuara nga IA dhe janë kontrolluar nga krijuesi.';

  @override
  String get feedback => 'Komente dhe pyetje';

  @override
  String get supportDevelopment => 'Mbështet zhvillimin';

  @override
  String get supportDevelopmentText =>
      'Notizblock është falas dhe pa reklama. Nëse të pëlqen aplikacioni, mund ta mbështetësh zhvillimin e mëtejshëm me një shumë vullnetare. Nuk zhbllokohet asgjë – është thjesht një falënderim.';

  @override
  String get supportThanks => 'Shumë faleminderit për mbështetjen!';

  @override
  String get supportPending => 'Pagesa ende po përpunohet. Faleminderit!';

  @override
  String get supportUnavailable =>
      'Mbështetja nuk është e mundur tani. Provo përsëri më vonë.';

  @override
  String get supportFailed => 'Pagesa nuk u krye.';

  @override
  String get close => 'Mbyll';

  @override
  String get bibleVerse1Ref => 'Kolosianëve 3:17';

  @override
  String get bibleVerse1Text =>
      'Dhe çfarëdo që të bëni me fjalë a me vepër, bëjini të gjitha në emër të Zotit Jezus, duke falënderuar Perëndinë dhe Atin nëpërmjet tij.';

  @override
  String get bibleVerse2Ref => 'Gjoni 14:6';

  @override
  String get bibleVerse2Text =>
      'Jezusi i tha: «Unë jam udha, e vërteta dhe jeta; askush nuk vjen tek Ati përveçse nëpërmjet meje».';

  @override
  String get printExport => 'Printo';

  @override
  String get printExportTitle => 'Printo dhe eksporto';

  @override
  String get printSystem => 'Printo';

  @override
  String get printSystemSubtitle => 'Dialogu i sistemit (printeri/PDF)';

  @override
  String get exportPdf => 'Ruaje si PDF';

  @override
  String get exportTxt => 'Ruaje si skedar teksti';

  @override
  String get exportWord => 'Ruaje si dokument Word';

  @override
  String exportSaved(String file) {
    return 'U ruajt: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Eksportimi dështoi: $error';
  }

  @override
  String get shareImportTitle => 'Merr tekstin';

  @override
  String get shareImportNewNote => 'Në një shënim të ri';

  @override
  String get shareImportNewNoteSubtitle => 'Krijon një shënim të ri me tekstin';

  @override
  String get shareImportExisting => 'Në një shënim ekzistues';

  @override
  String get shareImportExistingSubtitle =>
      'Fut tekstin në një shënim ekzistues';

  @override
  String get shareImportChooseNote => 'Zgjidh shënimin';

  @override
  String get shareInsertPositionTitle => 'Ku të futet?';

  @override
  String get shareInsertTop => 'Fut sipër';

  @override
  String get shareInsertBottom => 'Fut poshtë';

  @override
  String shareInsertedSnack(String title) {
    return 'Teksti u fut te «$title»';
  }

  @override
  String get selectNotes => 'Përzgjidh';

  @override
  String selectedCount(int count) {
    return 'Të përzgjedhura: $count';
  }

  @override
  String get selectAllNotes => 'Përzgjidhi të gjitha';

  @override
  String deleteNotesConfirm(int count) {
    return 'Të fshihen vërtet shënimet e përzgjedhura ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Shënime të zhvendosura: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Shënime të arkivuara: $count';
  }

  @override
  String get versionHistory => 'Versionet e mëparshme';

  @override
  String get versionHistoryHint =>
      'Versione nga historiku i Google Drive (30 më të fundit për çdo shënim)';

  @override
  String get versionHistoryEmpty => 'Ende nuk ka versione të mëparshme';

  @override
  String get versionHistoryFailed => 'Historiku nuk u ngarkua';

  @override
  String get versionDeletedMarker => 'fshirë';

  @override
  String get versionCurrent => 'Shfaqet tani';

  @override
  String get versionDiverged => 'Version i ndryshëm';

  @override
  String get versionCommon => 'Versioni i fundit i përbashkët';

  @override
  String get versionOnlyHere => 'Vetëm në këtë version';

  @override
  String get versionOnlyCurrent => 'Vetëm në shënimin aktual';

  @override
  String get versionSameText => 'I njëjti tekst si në shënimin aktual';

  @override
  String get versionRestore => 'Rikthe';

  @override
  String versionRestoreConfirm(String date) {
    return 'Të rikthehet versioni i $date? Versioni aktual mbetet në historik.';
  }

  @override
  String versionRestored(String date) {
    return 'Versioni i $date u rikthye';
  }

  @override
  String conflictDetected(String title) {
    return 'Konflikt: «$title» u ndryshua në dy pajisje. Kontrollo versionin e mëparshëm.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Konflikt: shënime të ndryshuara në dy pajisje: $count. Kontrollo versionet e mëparshme.';
  }

  @override
  String get yesterday => 'Dje';

  @override
  String get pinned => 'Të fiksuara';

  @override
  String get languageSystem => 'Gjuha e pajisjes';

  @override
  String get openAsStickyNote => 'Hape si shënim ngjitës';

  @override
  String get openAsStickyNoteSubtitle => 'Hapet në dritaren e vet';

  @override
  String get syncBusyOtherWindow =>
      'Një sinkronizim po kryhet tashmë në një dritare tjetër';

  @override
  String get syncFolderFailed => 'Dosja në Google Drive nuk mund të krijohej';

  @override
  String get syncSignInExpired => 'Hyrja ka skaduar – hyr përsëri te cilësimet';

  @override
  String get desktopSection => 'Kompjuteri';

  @override
  String get textFormatting => 'Formatimi i tekstit';

  @override
  String get textFormattingSubtitle =>
      'Të trasha, të pjerrëta, të nënvizuara, ngjyrë dhe madhësi për tekstin e përzgjedhur. Pamja paraprake në listë, printimi dhe versionet e vjetra të aplikacionit shfaqin vetëm tekst të thjeshtë.';

  @override
  String get spellCheck => 'Kontrollo drejtshkrimin';

  @override
  String get spellCheckSubtitle =>
      'Nënvizon gabimet e shtypjes me një vijë të valëzuar të kuqe; sugjerimet janë në menynë e kontekstit të fjalës. Kontrollohet në gjuhën e aplikacionit.';

  @override
  String get spellAddToDictionary => 'Shto në fjalor';

  @override
  String get spellIgnore => 'Shpërfill';

  @override
  String get spellNoSuggestions => 'Nuk ka sugjerime';

  @override
  String get spellDeleteRepeated => 'Fshi fjalën e përsëritur';

  @override
  String get spellOwnWords => 'Fjalët e tua';

  @override
  String get spellOwnWordsSubtitle =>
      'Shiko dhe hiq fjalët e shtuara në fjalor';

  @override
  String get spellOwnWordsEmpty => 'Ende nuk ka fjalë të shtuara';

  @override
  String get spellOwnWordsSynced =>
      'Sinkronizohet me pajisjet e tjera përmes Google Drive.';

  @override
  String get formatBold => 'Të trasha';

  @override
  String get formatItalic => 'Të pjerrëta';

  @override
  String get formatUnderline => 'Të nënvizuara';

  @override
  String get formatColor => 'Ngjyra e tekstit';

  @override
  String get formatColorAuto => 'Automatike';

  @override
  String get formatSizeSmall => 'E vogël';

  @override
  String get formatSizeNormal => 'Normale';

  @override
  String get formatSizeLarge => 'E madhe';

  @override
  String get formatSizeHuge => 'Shumë e madhe';

  @override
  String get formatClear => 'Hiq formatimin';

  @override
  String get tabMode => 'Mënyra me skeda';

  @override
  String get tabModeSubtitle =>
      'Shënimet hapen krah njëri-tjetrit si skeda në dritaren kryesore. Skedat e hapura rikthehen në nisjen e ardhshme.';

  @override
  String get closeTab => 'Mbyll skedën';

  @override
  String get closeOtherTabs => 'Mbyll skedat e tjera';

  @override
  String get newOrOpenNote => 'Shënim i ri ose hap një ekzistues';

  @override
  String get tabMenuNew => 'I ri';

  @override
  String get tabMenuOpen => 'Hap';

  @override
  String get fileBackupSection => 'Kopje rezervë pa Google Drive';

  @override
  String get fileBackupCreate => 'Ruaj kopjen në skedar';

  @override
  String get fileBackupCreateSubtitle =>
      'Të gjitha shënimet me arkivin dhe dosjet në një skedar, me fjalëkalim nëse dëshiron';

  @override
  String get fileBackupRestore => 'Rikthe nga skedari';

  @override
  String get fileBackupRestoreConfirm =>
      'Shënimet që mungojnë shtohen, më të vjetrat zëvendësohen me versionin e skedarit. Shënimet më të reja mbeten, asgjë nuk fshihet.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Shtuar: $added, përditësuar: $updated, pa ndryshim: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ky skedar nuk është kopje rezervë e Notizblock ose është i dëmtuar';

  @override
  String get fileBackupEncrypt => 'Kripto me fjalëkalim';

  @override
  String get fileBackupPassword => 'Fjalëkalimi';

  @override
  String get fileBackupPasswordRepeat => 'Përsërit fjalëkalimin';

  @override
  String get fileBackupPasswordMismatch => 'Fjalëkalimet nuk përputhen';

  @override
  String get fileBackupPasswordWarning =>
      'Pa këtë fjalëkalim kopja rezervë nuk mund të hapet. Ai nuk mund të rivendoset.';

  @override
  String get fileBackupPasswordWrong =>
      'Fjalëkalim i gabuar ose skedar i dëmtuar';
}
