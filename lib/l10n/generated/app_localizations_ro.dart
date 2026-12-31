// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Notiță nouă';

  @override
  String get settings => 'Setări';

  @override
  String get search => 'Căutare';

  @override
  String get searchHint => 'Caută în notițe...';

  @override
  String get findPrevious => 'Rezultatul anterior';

  @override
  String get findNext => 'Rezultatul următor';

  @override
  String get delete => 'Șterge';

  @override
  String get deleteNote => 'Șterge notița';

  @override
  String get deleteNoteConfirm => 'Sigur vrei să ștergi această notiță?';

  @override
  String get save => 'Salvează';

  @override
  String get cancel => 'Anulează';

  @override
  String get noNotes => 'Nicio notiță';

  @override
  String get noNotesHint => 'Atinge + pentru a crea o notiță nouă';

  @override
  String get noSearchResults => 'Niciun rezultat';

  @override
  String get emptyNote => 'Notiță goală';

  @override
  String get pin => 'Fixează';

  @override
  String get unpin => 'Anulează fixarea';

  @override
  String get color => 'Culoare';

  @override
  String get archive => 'Arhivează';

  @override
  String get titleHint => 'Titlu';

  @override
  String get contentHint => 'Scrie o notiță...';

  @override
  String createdAt(String date) {
    return 'Creată: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Modificată: $date';
  }

  @override
  String get language => 'Limbă';

  @override
  String get theme => 'Aspect';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Luminos';

  @override
  String get themeDark => 'Întunecat';

  @override
  String get defaultColor => 'Culoare implicită';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Conectare';

  @override
  String get signOut => 'Deconectare';

  @override
  String signedInAs(String email) {
    return 'Conectat ca $email';
  }

  @override
  String get sync => 'Sincronizează';

  @override
  String get autoSync => 'Sincronizare automată';

  @override
  String lastSync(String date) {
    return 'Ultima sincronizare: $date';
  }

  @override
  String get neverSynced => 'Nesincronizat încă';

  @override
  String get syncSuccess => 'Sincronizare reușită';

  @override
  String get syncFailed => 'Sincronizarea a eșuat';

  @override
  String uploaded(int count) {
    return 'Încărcate: $count';
  }

  @override
  String downloaded(int count) {
    return 'Descărcate: $count';
  }

  @override
  String get createBackup => 'Creează o copie de rezervă';

  @override
  String get restoreBackup => 'Restaurează copia de rezervă';

  @override
  String get restore => 'Restaurează';

  @override
  String get restoreConfirm =>
      'Toate notițele locale vor fi suprascrise. Continui?';

  @override
  String get backupSuccess => 'Copia de rezervă a fost creată';

  @override
  String get backupFailed => 'Copia de rezervă a eșuat';

  @override
  String get restoreSuccess => 'Copia de rezervă a fost restaurată';

  @override
  String get restoreFailed => 'Restaurarea a eșuat';

  @override
  String get about => 'Despre';

  @override
  String get version => 'Versiune';

  @override
  String get openInWindow => 'Deschide într-o fereastră nouă';

  @override
  String get pinAsWidget => 'Fixează ca widget';

  @override
  String get unpinWidget => 'Elimină widgetul';

  @override
  String get stickyClosesWindow => 'Închide această fereastră';

  @override
  String get openMainMenu => 'Deschide meniul principal';

  @override
  String get moreOptions => 'Mai multe opțiuni';

  @override
  String get noteNotFound => 'Notița nu a fost găsită';

  @override
  String get stickyNoFoldersYet =>
      'Încă nu există dosare. Dosarele noi le creezi în fereastra principală.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Mutată în „$folder”';
  }

  @override
  String get chooseColor => 'Alege culoarea';

  @override
  String get syncNow => 'Sincronizează acum';

  @override
  String get autostart => 'Pornire automată';

  @override
  String get autostartSubtitle =>
      'Deschide widgeturile automat la pornirea sistemului';

  @override
  String get showMainWindow => 'Deschide fereastra principală la pornire';

  @override
  String get showMainWindowSubtitle =>
      'Implicit se deschid doar widgeturile fixate';

  @override
  String get fontSize => 'Dimensiunea fontului';

  @override
  String get fontSizeSample => 'Text de exemplu';

  @override
  String get undo => 'Anulează';

  @override
  String get redo => 'Refă';

  @override
  String get notSignedIn => 'Nu ești conectat la Google Drive';

  @override
  String get archiveAndRestore => 'Arhivă și restaurare';

  @override
  String get archivedTab => 'Arhivate';

  @override
  String get deletedTab => 'Șterse';

  @override
  String get noArchivedNotes => 'Nicio notiță arhivată';

  @override
  String get noDeletedNotes => 'Nicio notiță ștearsă';

  @override
  String get deletedSignInHint =>
      'Conectează-te la Google Drive pentru a vedea notițele șterse';

  @override
  String get deletedLoadFailed => 'Notițele șterse nu au putut fi încărcate';

  @override
  String get noteRestored => 'Notiță restaurată';

  @override
  String deletedOn(String date) {
    return 'Ștearsă: $date';
  }

  @override
  String get deletePermanently => 'Șterge definitiv';

  @override
  String get deletePermanentlyConfirm =>
      'Ștergi definitiv această notiță? Acțiunea nu poate fi anulată.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Ce vrei să creezi?';

  @override
  String get noteTypeNote => 'Notiță';

  @override
  String get noteTypeNoteSubtitle => 'Notiță text simplă';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabel (listă de dispozitive)';

  @override
  String get noteTypeShoppingSubtitle => 'Bifează articole, numără cantități';

  @override
  String get shoppingList => 'Listă de cumpărături';

  @override
  String get shoppingItemHint => 'Articol';

  @override
  String get shoppingAddItem => 'Adaugă articol';

  @override
  String shoppingCompleted(int count) {
    return 'Gata ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Șterge articolul';

  @override
  String get shoppingSortAZ => 'Sortează alfabetic (A–Z)';

  @override
  String get shoppingSortZA => 'Sortează alfabetic (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total rămase';
  }

  @override
  String get allNotes => 'Toate notițele';

  @override
  String get folders => 'Dosare';

  @override
  String get newFolder => 'Dosar nou';

  @override
  String get folderName => 'Numele dosarului';

  @override
  String get renameFolder => 'Redenumește dosarul';

  @override
  String get deleteFolder => 'Șterge dosarul';

  @override
  String deleteFolderConfirm(String name) {
    return 'Ștergi dosarul „$name”? Notițele din el se păstrează și nu vor mai fi în niciun dosar.';
  }

  @override
  String get moveToFolder => 'Mută în dosar';

  @override
  String get noFolder => 'Fără dosar';

  @override
  String get addExistingNote => 'Adaugă o notiță existentă';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Adaugă notițe în „$folder”';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Adăugată în „$folder”';
  }

  @override
  String get removedFromFolderSnack => 'Eliminată din dosar';

  @override
  String get noNotesToAdd => 'Nu mai sunt notițe de adăugat';

  @override
  String get add => 'Adaugă';

  @override
  String get autopoolColName => 'Denumire';

  @override
  String get autopoolColOfficeVersion => 'Depart. și versiune';

  @override
  String get autopoolColLocation => 'Loc';

  @override
  String get autopoolColInventory => 'Număr de inventar';

  @override
  String get autopoolColSerial => 'Număr de serie';

  @override
  String get autopoolColDate => 'Dată';

  @override
  String get autopoolAddRow => 'Adaugă rând';

  @override
  String get autopoolAddRowFull => 'Rând complet (6 câmpuri)';

  @override
  String get autopoolAddRow4 => 'Rând scurt (4 câmpuri)';

  @override
  String get autopoolAddRow2 => 'Rând scurt (2 câmpuri)';

  @override
  String get autopoolMoveRow => 'Mută';

  @override
  String get autopoolDuplicateRow => 'Duplică rândul';

  @override
  String get autopoolDeleteRow => 'Șterge rândul';

  @override
  String get autopoolMarkRow => 'Marchează / elimină marcajul';

  @override
  String get autopoolRowColor => 'Culoarea rândului';

  @override
  String get autopoolNoColor => 'Fără culoare';

  @override
  String get autopoolRenameColumn => 'Redenumește coloana';

  @override
  String get autopoolResetColumn => 'Revino la implicit';

  @override
  String get autopoolColumnLabel => 'Numele coloanei';

  @override
  String get autopoolScan => 'Scanează';

  @override
  String get autopoolScanTitle => 'Scanează dispozitivul';

  @override
  String autopoolScanAim(String field) {
    return 'Ține codul de bare pentru „$field” în cadru';
  }

  @override
  String get autopoolScanComplete =>
      'Ambele numere au fost citite – apasă „Preia” pentru a le adăuga';

  @override
  String get autopoolScanApply => 'Preia';

  @override
  String get autopoolScanTorch => 'Lanternă';

  @override
  String get autopoolScanNoPermission =>
      'Nu există acces la cameră. Permite-l pentru Notizblock AW în setările Android.';

  @override
  String get autopoolScanCameraError => 'Camera nu a putut fi pornită.';

  @override
  String get autopoolScanPhoto => 'Foto';

  @override
  String get autopoolScanGallery => 'Galerie';

  @override
  String get autopoolScanSmallHint =>
      'Cod mic? Mărește cu două degete sau atinge „Foto”';

  @override
  String get autopoolScanSearching => 'Se caută coduri …';

  @override
  String get autopoolScanNothing =>
      'Niciun cod găsit. Apropie-te, adaugă lumină sau ține telefonul mai drept.';

  @override
  String get autopoolScanUnreadable => 'Imaginea nu a putut fi citită.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplicația camerei nu a putut fi deschisă.';

  @override
  String autopoolScanChoose(String field) {
    return 'Ce să intre în „$field”?';
  }

  @override
  String get autopoolScanWhole => 'tot conținutul';

  @override
  String get moveUp => 'Mută în sus';

  @override
  String get moveDown => 'Mută în jos';

  @override
  String get openLink => 'Deschide linkul';

  @override
  String get searchWeb => 'Caută pe web';

  @override
  String get linkOpenFailed => 'Linkul nu a putut fi deschis';

  @override
  String get ctxCut => 'Decupează';

  @override
  String get ctxPaste => 'Lipește';

  @override
  String get readOnly => 'Doar citire';

  @override
  String get creator => 'Autor';

  @override
  String get toolsUsed => 'Instrumente folosite';

  @override
  String get aiNotice =>
      'Această aplicație a fost dezvoltată cu ajutorul inteligenței artificiale (Claude Code). Codul și textele sunt parțial generate de IA și au fost verificate de autor.';

  @override
  String get feedback => 'Feedback și întrebări';

  @override
  String get supportDevelopment => 'Susține dezvoltarea';

  @override
  String get supportDevelopmentText =>
      'Notizblock este gratuită și fără reclame. Dacă îți place aplicația, poți susține dezvoltarea ei cu o sumă voluntară. Nu se deblochează nimic – este doar un mulțumesc.';

  @override
  String get supportThanks => 'Mulțumim mult pentru sprijin!';

  @override
  String get supportPending => 'Plata este încă în procesare. Mulțumim!';

  @override
  String get supportUnavailable =>
      'Susținerea nu este posibilă acum. Încearcă din nou mai târziu.';

  @override
  String get supportFailed => 'Plata nu a reușit.';

  @override
  String get close => 'Închide';

  @override
  String get bibleVerse1Ref => 'Coloseni 3:17';

  @override
  String get bibleVerse1Text =>
      'Și orice faceți, cu cuvântul sau cu fapta, să faceți totul în Numele Domnului Isus și mulțumiți, prin El, lui Dumnezeu Tatăl.';

  @override
  String get bibleVerse2Ref => 'Ioan 14:6';

  @override
  String get bibleVerse2Text =>
      'Isus i-a zis: „Eu sunt Calea, Adevărul și Viața. Nimeni nu vine la Tatăl decât prin Mine.”';

  @override
  String get printExport => 'Tipărire';

  @override
  String get printExportTitle => 'Tipărire și export';

  @override
  String get printSystem => 'Tipărește';

  @override
  String get printSystemSubtitle => 'Dialogul sistemului (imprimantă/PDF)';

  @override
  String get exportPdf => 'Salvează ca PDF';

  @override
  String get exportTxt => 'Salvează ca fișier text';

  @override
  String get exportWord => 'Salvează ca document Word';

  @override
  String exportSaved(String file) {
    return 'Salvat: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Exportul a eșuat: $error';
  }

  @override
  String get shareImportTitle => 'Preia textul';

  @override
  String get shareImportNewNote => 'Într-o notiță nouă';

  @override
  String get shareImportNewNoteSubtitle => 'Creează o notiță nouă cu textul';

  @override
  String get shareImportExisting => 'Într-o notiță existentă';

  @override
  String get shareImportExistingSubtitle =>
      'Inserează textul într-o notiță existentă';

  @override
  String get shareImportChooseNote => 'Alege notița';

  @override
  String get shareInsertPositionTitle => 'Unde să fie inserat?';

  @override
  String get shareInsertTop => 'Inserează deasupra';

  @override
  String get shareInsertBottom => 'Inserează dedesubt';

  @override
  String shareInsertedSnack(String title) {
    return 'Text inserat în „$title”';
  }

  @override
  String get selectNotes => 'Selectează';

  @override
  String selectedCount(int count) {
    return 'Selectate: $count';
  }

  @override
  String get selectAllNotes => 'Selectează tot';

  @override
  String deleteNotesConfirm(int count) {
    return 'Sigur ștergi notițele selectate ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Notițe mutate: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Notițe arhivate: $count';
  }

  @override
  String get versionHistory => 'Versiuni anterioare';

  @override
  String get versionHistoryHint =>
      'Versiuni din istoricul Google Drive (ultimele 30 pentru fiecare notiță)';

  @override
  String get versionHistoryEmpty => 'Încă nu există versiuni anterioare';

  @override
  String get versionHistoryFailed => 'Istoricul nu a putut fi încărcat';

  @override
  String get versionDeletedMarker => 'ștearsă';

  @override
  String get versionCurrent => 'Afișată acum';

  @override
  String get versionDiverged => 'Versiune divergentă';

  @override
  String get versionCommon => 'Ultima versiune comună';

  @override
  String get versionOnlyHere => 'Doar în această versiune';

  @override
  String get versionOnlyCurrent => 'Doar în notița actuală';

  @override
  String get versionSameText => 'Același text ca în notița actuală';

  @override
  String get versionRestore => 'Restaurează';

  @override
  String versionRestoreConfirm(String date) {
    return 'Restaurezi versiunea din $date? Versiunea actuală rămâne în istoric.';
  }

  @override
  String versionRestored(String date) {
    return 'Versiunea din $date a fost restaurată';
  }

  @override
  String conflictDetected(String title) {
    return 'Conflict: „$title” a fost modificată pe două dispozitive. Verifică versiunea anterioară.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Conflict: notițe modificate pe două dispozitive: $count. Verifică versiunile anterioare.';
  }

  @override
  String get yesterday => 'Ieri';

  @override
  String get pinned => 'Fixate';

  @override
  String get languageSystem => 'Limba dispozitivului';

  @override
  String get openAsStickyNote => 'Deschide ca notiță adezivă';

  @override
  String get openAsStickyNoteSubtitle => 'Se deschide într-o fereastră proprie';

  @override
  String get syncBusyOtherWindow =>
      'O sincronizare rulează deja în altă fereastră';

  @override
  String get syncFolderFailed => 'Dosarul din Google Drive nu a putut fi creat';

  @override
  String get syncSignInExpired =>
      'Conectarea a expirat – conectează-te din nou din setări';

  @override
  String get desktopSection => 'Computer';

  @override
  String get textFormatting => 'Formatare text';

  @override
  String get textFormattingSubtitle =>
      'Aldin, cursiv, subliniat, culoare și mărime pentru textul selectat. Previzualizarea din listă, tipărirea și versiunile mai vechi ale aplicației afișează doar textul simplu.';

  @override
  String get spellCheck => 'Verifică ortografia';

  @override
  String get spellCheckSubtitle =>
      'Subliniază greșelile de tastare cu o linie ondulată roșie; sugestiile sunt în meniul contextual al cuvântului. Verificarea se face în limba aplicației.';

  @override
  String get spellAddToDictionary => 'Adaugă în dicționar';

  @override
  String get spellIgnore => 'Ignoră';

  @override
  String get spellNoSuggestions => 'Nicio sugestie';

  @override
  String get spellDeleteRepeated => 'Șterge cuvântul repetat';

  @override
  String get spellOwnWords => 'Cuvinte proprii';

  @override
  String get spellOwnWordsSubtitle =>
      'Vezi și elimină cuvintele adăugate în dicționar';

  @override
  String get spellOwnWordsEmpty => 'Încă nu există cuvinte proprii';

  @override
  String get spellOwnWordsSynced =>
      'Se sincronizează cu celelalte dispozitive prin Google Drive.';

  @override
  String get formatBold => 'Aldin';

  @override
  String get formatItalic => 'Cursiv';

  @override
  String get formatUnderline => 'Subliniat';

  @override
  String get formatColor => 'Culoarea textului';

  @override
  String get formatColorAuto => 'Automat';

  @override
  String get formatSizeSmall => 'Mic';

  @override
  String get formatSizeNormal => 'Normal';

  @override
  String get formatSizeLarge => 'Mare';

  @override
  String get formatSizeHuge => 'Foarte mare';

  @override
  String get formatClear => 'Șterge formatarea';

  @override
  String get tabMode => 'Mod file';

  @override
  String get tabModeSubtitle =>
      'Notițele se deschid una lângă alta ca file în fereastra principală. Filele deschise sunt restaurate la următoarea pornire.';

  @override
  String get closeTab => 'Închide fila';

  @override
  String get closeOtherTabs => 'Închide celelalte file';

  @override
  String get newOrOpenNote => 'Notiță nouă sau deschide una existentă';

  @override
  String get tabMenuNew => 'Nou';

  @override
  String get tabMenuOpen => 'Deschide';

  @override
  String get fileBackupSection => 'Copie de rezervă fără Google Drive';

  @override
  String get fileBackupCreate => 'Salvează copia într-un fișier';

  @override
  String get fileBackupCreateSubtitle =>
      'Toate notițele, cu arhivă și dosare, într-un singur fișier, opțional cu parolă';

  @override
  String get fileBackupRestore => 'Restaurează din fișier';

  @override
  String get fileBackupRestoreConfirm =>
      'Notițele lipsă sunt adăugate, cele mai vechi sunt înlocuite cu versiunea din fișier. Notițele mai noi rămân, nu se șterge nimic.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Adăugate: $added, actualizate: $updated, neschimbate: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Acest fișier nu este o copie de rezervă Notizblock sau este deteriorat';

  @override
  String get fileBackupEncrypt => 'Criptează cu parolă';

  @override
  String get fileBackupPassword => 'Parolă';

  @override
  String get fileBackupPasswordRepeat => 'Repetă parola';

  @override
  String get fileBackupPasswordMismatch => 'Parolele nu se potrivesc';

  @override
  String get fileBackupPasswordWarning =>
      'Fără această parolă, copia de rezervă nu poate fi deschisă. Parola nu poate fi resetată.';

  @override
  String get fileBackupPasswordWrong => 'Parolă greșită sau fișier deteriorat';
}
