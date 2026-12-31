// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Ny note';

  @override
  String get settings => 'Indstillinger';

  @override
  String get search => 'Søg';

  @override
  String get searchHint => 'Søg i noter...';

  @override
  String get findPrevious => 'Forrige resultat';

  @override
  String get findNext => 'Næste resultat';

  @override
  String get delete => 'Slet';

  @override
  String get deleteNote => 'Slet note';

  @override
  String get deleteNoteConfirm => 'Vil du virkelig slette denne note?';

  @override
  String get save => 'Gem';

  @override
  String get cancel => 'Annuller';

  @override
  String get noNotes => 'Ingen noter';

  @override
  String get noNotesHint => 'Tryk på + for at oprette en ny note';

  @override
  String get noSearchResults => 'Ingen resultater';

  @override
  String get emptyNote => 'Tom note';

  @override
  String get pin => 'Fastgør';

  @override
  String get unpin => 'Frigør';

  @override
  String get color => 'Farve';

  @override
  String get archive => 'Arkivér';

  @override
  String get titleHint => 'Titel';

  @override
  String get contentHint => 'Skriv en note...';

  @override
  String createdAt(String date) {
    return 'Oprettet: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Ændret: $date';
  }

  @override
  String get language => 'Sprog';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get defaultColor => 'Standardfarve';

  @override
  String get googleDrive => 'Google Drev';

  @override
  String get signIn => 'Log ind';

  @override
  String get signOut => 'Log ud';

  @override
  String signedInAs(String email) {
    return 'Logget ind som $email';
  }

  @override
  String get sync => 'Synkroniser';

  @override
  String get autoSync => 'Synkroniser automatisk';

  @override
  String lastSync(String date) {
    return 'Sidste synkronisering: $date';
  }

  @override
  String get neverSynced => 'Aldrig synkroniseret';

  @override
  String get syncSuccess => 'Synkronisering gennemført';

  @override
  String get syncFailed => 'Synkronisering mislykkedes';

  @override
  String uploaded(int count) {
    return '$count uploadet';
  }

  @override
  String downloaded(int count) {
    return '$count downloadet';
  }

  @override
  String get createBackup => 'Opret sikkerhedskopi';

  @override
  String get restoreBackup => 'Gendan sikkerhedskopi';

  @override
  String get restore => 'Gendan';

  @override
  String get restoreConfirm => 'Alle lokale noter bliver overskrevet. Fortsæt?';

  @override
  String get backupSuccess => 'Sikkerhedskopi oprettet';

  @override
  String get backupFailed => 'Sikkerhedskopiering mislykkedes';

  @override
  String get restoreSuccess => 'Sikkerhedskopi gendannet';

  @override
  String get restoreFailed => 'Gendannelse mislykkedes';

  @override
  String get about => 'Om';

  @override
  String get version => 'Version';

  @override
  String get openInWindow => 'Åbn i nyt vindue';

  @override
  String get pinAsWidget => 'Fastgør som widget';

  @override
  String get unpinWidget => 'Frigør widget';

  @override
  String get stickyClosesWindow => 'Lukker dette vindue';

  @override
  String get openMainMenu => 'Åbn hovedmenu';

  @override
  String get moreOptions => 'Flere valgmuligheder';

  @override
  String get noteNotFound => 'Noten blev ikke fundet';

  @override
  String get stickyNoFoldersYet =>
      'Ingen mapper endnu. Nye mapper opretter du i hovedvinduet.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Flyttet til »$folder«';
  }

  @override
  String get chooseColor => 'Vælg farve';

  @override
  String get syncNow => 'Synkroniser nu';

  @override
  String get autostart => 'Start automatisk';

  @override
  String get autostartSubtitle => 'Åbn widgets automatisk ved systemstart';

  @override
  String get showMainWindow => 'Åbn hovedvinduet ved start';

  @override
  String get showMainWindowSubtitle =>
      'Som standard åbner kun de fastgjorte widgets';

  @override
  String get fontSize => 'Skriftstørrelse';

  @override
  String get fontSizeSample => 'Eksempeltekst';

  @override
  String get undo => 'Fortryd';

  @override
  String get redo => 'Gentag';

  @override
  String get notSignedIn => 'Ikke logget ind på Google Drev';

  @override
  String get archiveAndRestore => 'Arkiv og gendannelse';

  @override
  String get archivedTab => 'Arkiveret';

  @override
  String get deletedTab => 'Slettet';

  @override
  String get noArchivedNotes => 'Ingen arkiverede noter';

  @override
  String get noDeletedNotes => 'Ingen slettede noter';

  @override
  String get deletedSignInHint =>
      'Log ind på Google Drev for at se slettede noter';

  @override
  String get deletedLoadFailed => 'Slettede noter kunne ikke indlæses';

  @override
  String get noteRestored => 'Note gendannet';

  @override
  String deletedOn(String date) {
    return 'Slettet: $date';
  }

  @override
  String get deletePermanently => 'Slet permanent';

  @override
  String get deletePermanentlyConfirm =>
      'Slet denne note permanent? Det kan ikke fortrydes.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Hvad vil du oprette?';

  @override
  String get noteTypeNote => 'Note';

  @override
  String get noteTypeNoteSubtitle => 'Enkel tekstnote';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabel (enhedsliste)';

  @override
  String get noteTypeShoppingSubtitle => 'Afkryds varer, tæl antal';

  @override
  String get shoppingList => 'Indkøbsliste';

  @override
  String get shoppingItemHint => 'Vare';

  @override
  String get shoppingAddItem => 'Tilføj vare';

  @override
  String shoppingCompleted(int count) {
    return 'Færdig ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Slet vare';

  @override
  String get shoppingSortAZ => 'Sortér alfabetisk (A–Å)';

  @override
  String get shoppingSortZA => 'Sortér alfabetisk (Å–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total tilbage';
  }

  @override
  String get allNotes => 'Alle noter';

  @override
  String get folders => 'Mapper';

  @override
  String get newFolder => 'Ny mappe';

  @override
  String get folderName => 'Mappenavn';

  @override
  String get renameFolder => 'Omdøb mappe';

  @override
  String get deleteFolder => 'Slet mappe';

  @override
  String deleteFolderConfirm(String name) {
    return 'Slet mappen »$name«? Noterne i den bevares og ligger derefter ikke i nogen mappe.';
  }

  @override
  String get moveToFolder => 'Flyt til mappe';

  @override
  String get noFolder => 'Ingen mappe';

  @override
  String get addExistingNote => 'Tilføj eksisterende note';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Tilføj noter til »$folder«';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Tilføjet til »$folder«';
  }

  @override
  String get removedFromFolderSnack => 'Fjernet fra mappe';

  @override
  String get noNotesToAdd => 'Ingen flere noter at tilføje';

  @override
  String get add => 'Tilføj';

  @override
  String get autopoolColName => 'Betegnelse';

  @override
  String get autopoolColOfficeVersion => 'Afd. & version';

  @override
  String get autopoolColLocation => 'Sted';

  @override
  String get autopoolColInventory => 'Inventarnummer';

  @override
  String get autopoolColSerial => 'Serienummer';

  @override
  String get autopoolColDate => 'Dato';

  @override
  String get autopoolAddRow => 'Tilføj række';

  @override
  String get autopoolAddRowFull => 'Hel række (6 felter)';

  @override
  String get autopoolAddRow4 => 'Kort række (4 felter)';

  @override
  String get autopoolAddRow2 => 'Kort række (2 felter)';

  @override
  String get autopoolMoveRow => 'Flyt';

  @override
  String get autopoolDuplicateRow => 'Dupliker række';

  @override
  String get autopoolDeleteRow => 'Slet række';

  @override
  String get autopoolMarkRow => 'Markér / fjern markering';

  @override
  String get autopoolRowColor => 'Rækkefarve';

  @override
  String get autopoolNoColor => 'Ingen farve';

  @override
  String get autopoolRenameColumn => 'Omdøb kolonne';

  @override
  String get autopoolResetColumn => 'Nulstil til standard';

  @override
  String get autopoolColumnLabel => 'Kolonnenavn';

  @override
  String get autopoolScan => 'Scan';

  @override
  String get autopoolScanTitle => 'Scan enhed';

  @override
  String autopoolScanAim(String field) {
    return 'Hold stregkoden til »$field« inden for rammen';
  }

  @override
  String get autopoolScanComplete =>
      'Begge numre registreret – tryk på »Overtag« for at indsætte dem';

  @override
  String get autopoolScanApply => 'Overtag';

  @override
  String get autopoolScanTorch => 'Lommelygte';

  @override
  String get autopoolScanNoPermission =>
      'Ingen adgang til kameraet. Tillad det for Notizblock AW i Android-indstillingerne.';

  @override
  String get autopoolScanCameraError => 'Kameraet kunne ikke startes.';

  @override
  String get autopoolScanPhoto => 'Foto';

  @override
  String get autopoolScanGallery => 'Galleri';

  @override
  String get autopoolScanSmallHint =>
      'Lille kode? Zoom med to fingre eller tryk på »Foto«';

  @override
  String get autopoolScanSearching => 'Leder efter koder …';

  @override
  String get autopoolScanNothing =>
      'Ingen kode fundet. Gå tættere på, giv mere lys eller hold telefonen mere lige.';

  @override
  String get autopoolScanUnreadable => 'Billedet kunne ikke læses.';

  @override
  String get autopoolScanPhotoFailed => 'Kamera-appen kunne ikke åbnes.';

  @override
  String autopoolScanChoose(String field) {
    return 'Hvad skal stå i »$field«?';
  }

  @override
  String get autopoolScanWhole => 'hele indholdet';

  @override
  String get moveUp => 'Flyt op';

  @override
  String get moveDown => 'Flyt ned';

  @override
  String get openLink => 'Åbn link';

  @override
  String get searchWeb => 'Søg på nettet';

  @override
  String get linkOpenFailed => 'Linket kunne ikke åbnes';

  @override
  String get ctxCut => 'Klip';

  @override
  String get ctxPaste => 'Indsæt';

  @override
  String get readOnly => 'Skrivebeskyttet';

  @override
  String get creator => 'Udvikler';

  @override
  String get toolsUsed => 'Anvendte værktøjer';

  @override
  String get aiNotice =>
      'Denne app er udviklet med hjælp fra kunstig intelligens (Claude Code). Kode og tekster er delvist AI-genereret og er gennemgået af udvikleren.';

  @override
  String get feedback => 'Feedback og spørgsmål';

  @override
  String get supportDevelopment => 'Støt udviklingen';

  @override
  String get supportDevelopmentText =>
      'Notizblock er gratis og uden reklamer. Hvis du kan lide appen, kan du støtte den videre udvikling med et frivilligt beløb. Intet bliver låst op – det er blot et tak.';

  @override
  String get supportThanks => 'Mange tak for din støtte!';

  @override
  String get supportPending => 'Betalingen behandles stadig. Mange tak!';

  @override
  String get supportUnavailable =>
      'Det er ikke muligt at støtte lige nu. Prøv igen senere.';

  @override
  String get supportFailed => 'Betalingen gik ikke igennem.';

  @override
  String get close => 'Luk';

  @override
  String get bibleVerse1Ref => 'Kolossenserne 3,17';

  @override
  String get bibleVerse1Text =>
      'Og alt, hvad I gøre i Ord eller i Gerning, gører alt i den Herres Jesu Navn, takkende Gud og Fader ved ham.';

  @override
  String get bibleVerse2Ref => 'Johannes 14,6';

  @override
  String get bibleVerse2Text =>
      'Jesus siger til ham: Jeg er Vejen og Sandheden og Livet; ingen kommer til Faderen uden ved mig.';

  @override
  String get printExport => 'Udskriv';

  @override
  String get printExportTitle => 'Udskriv og eksportér';

  @override
  String get printSystem => 'Udskriv';

  @override
  String get printSystemSubtitle => 'Systemdialog (printer/PDF)';

  @override
  String get exportPdf => 'Gem som PDF';

  @override
  String get exportTxt => 'Gem som tekstfil';

  @override
  String get exportWord => 'Gem som Word-dokument';

  @override
  String exportSaved(String file) {
    return 'Gemt: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Eksport mislykkedes: $error';
  }

  @override
  String get shareImportTitle => 'Overtag tekst';

  @override
  String get shareImportNewNote => 'I en ny note';

  @override
  String get shareImportNewNoteSubtitle => 'Opretter en ny note med teksten';

  @override
  String get shareImportExisting => 'I en eksisterende note';

  @override
  String get shareImportExistingSubtitle =>
      'Indsæt teksten i en eksisterende note';

  @override
  String get shareImportChooseNote => 'Vælg note';

  @override
  String get shareInsertPositionTitle => 'Hvor skal den indsættes?';

  @override
  String get shareInsertTop => 'Indsæt øverst';

  @override
  String get shareInsertBottom => 'Indsæt nederst';

  @override
  String shareInsertedSnack(String title) {
    return 'Tekst indsat i »$title«';
  }

  @override
  String get selectNotes => 'Vælg';

  @override
  String selectedCount(int count) {
    return '$count valgt';
  }

  @override
  String get selectAllNotes => 'Vælg alle';

  @override
  String deleteNotesConfirm(int count) {
    return 'Vil du virkelig slette $count noter?';
  }

  @override
  String notesMovedSnack(int count) {
    return '$count noter flyttet';
  }

  @override
  String notesArchivedSnack(int count) {
    return '$count noter arkiveret';
  }

  @override
  String get versionHistory => 'Tidligere versioner';

  @override
  String get versionHistoryHint =>
      'Versioner fra Google Drev-historikken (de seneste 30 pr. note)';

  @override
  String get versionHistoryEmpty => 'Ingen tidligere versioner endnu';

  @override
  String get versionHistoryFailed => 'Historikken kunne ikke indlæses';

  @override
  String get versionDeletedMarker => 'slettet';

  @override
  String get versionCurrent => 'Vises nu';

  @override
  String get versionDiverged => 'Afvigende version';

  @override
  String get versionCommon => 'Seneste fælles version';

  @override
  String get versionOnlyHere => 'Kun i denne version';

  @override
  String get versionOnlyCurrent => 'Kun i den aktuelle note';

  @override
  String get versionSameText => 'Samme tekst som i den aktuelle note';

  @override
  String get versionRestore => 'Gendan';

  @override
  String versionRestoreConfirm(String date) {
    return 'Gendan versionen fra $date? Den nuværende version bevares i historikken.';
  }

  @override
  String versionRestored(String date) {
    return 'Versionen fra $date er gendannet';
  }

  @override
  String conflictDetected(String title) {
    return 'Konflikt: »$title« blev ændret på to enheder. Tjek venligst den tidligere version.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Konflikt: $count noter blev ændret på to enheder. Tjek venligst de tidligere versioner.';
  }

  @override
  String get yesterday => 'I går';

  @override
  String get pinned => 'Fastgjort';

  @override
  String get languageSystem => 'Enhedens sprog';

  @override
  String get openAsStickyNote => 'Åbn som huskeseddel';

  @override
  String get openAsStickyNoteSubtitle => 'Åbner i sit eget vindue';

  @override
  String get syncBusyOtherWindow =>
      'Der synkroniseres allerede i et andet vindue';

  @override
  String get syncFolderFailed => 'Mappen på Google Drev kunne ikke oprettes';

  @override
  String get syncSignInExpired =>
      'Login udløbet – log ind igen i indstillingerne';

  @override
  String get desktopSection => 'Computer';

  @override
  String get textFormatting => 'Tekstformatering';

  @override
  String get textFormattingSubtitle =>
      'Fed, kursiv, understreget, farve og størrelse for markeret tekst. Forhåndsvisningen i listen, udskrivning og ældre appversioner viser kun ren tekst.';

  @override
  String get spellCheck => 'Kontrollér stavning';

  @override
  String get spellCheckSubtitle =>
      'Understreger slåfejl med en rød bølgelinje; forslag står i ordets genvejsmenu. Der kontrolleres på appens sprog.';

  @override
  String get spellAddToDictionary => 'Føj til ordbog';

  @override
  String get spellIgnore => 'Ignorer';

  @override
  String get spellNoSuggestions => 'Ingen forslag';

  @override
  String get spellDeleteRepeated => 'Slet gentaget ord';

  @override
  String get spellOwnWords => 'Egne ord';

  @override
  String get spellOwnWordsSubtitle =>
      'Se og fjern ord, du har føjet til ordbogen';

  @override
  String get spellOwnWordsEmpty => 'Ingen egne ord endnu';

  @override
  String get spellOwnWordsSynced =>
      'Synkroniseres med dine andre enheder via Google Drive.';

  @override
  String get formatBold => 'Fed';

  @override
  String get formatItalic => 'Kursiv';

  @override
  String get formatUnderline => 'Understreget';

  @override
  String get formatColor => 'Tekstfarve';

  @override
  String get formatColorAuto => 'Automatisk';

  @override
  String get formatSizeSmall => 'Lille';

  @override
  String get formatSizeNormal => 'Normal';

  @override
  String get formatSizeLarge => 'Stor';

  @override
  String get formatSizeHuge => 'Meget stor';

  @override
  String get formatClear => 'Fjern formatering';

  @override
  String get tabMode => 'Fanetilstand';

  @override
  String get tabModeSubtitle =>
      'Noter åbnes side om side som faner i hovedvinduet. Åbne faner gendannes ved næste start.';

  @override
  String get closeTab => 'Luk fane';

  @override
  String get closeOtherTabs => 'Luk andre faner';

  @override
  String get newOrOpenNote => 'Ny note eller åbn en eksisterende';

  @override
  String get tabMenuNew => 'Ny';

  @override
  String get tabMenuOpen => 'Åbn';

  @override
  String get fileBackupSection => 'Sikkerhedskopi uden Google Drev';

  @override
  String get fileBackupCreate => 'Sikkerhedskopiér til fil';

  @override
  String get fileBackupCreateSubtitle =>
      'Alle noter inklusive arkiv og mapper i én fil, med adgangskode hvis du ønsker det';

  @override
  String get fileBackupRestore => 'Gendan fra fil';

  @override
  String get fileBackupRestoreConfirm =>
      'Manglende noter tilføjes, ældre erstattes af versionen i filen. Nyere noter beholdes, intet slettes.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Tilføjet: $added, opdateret: $updated, uændret: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Filen er ikke en Notizblock-sikkerhedskopi eller er beskadiget';

  @override
  String get fileBackupEncrypt => 'Kryptér med adgangskode';

  @override
  String get fileBackupPassword => 'Adgangskode';

  @override
  String get fileBackupPasswordRepeat => 'Gentag adgangskode';

  @override
  String get fileBackupPasswordMismatch => 'Adgangskoderne er ikke ens';

  @override
  String get fileBackupPasswordWarning =>
      'Sikkerhedskopien kan ikke åbnes uden denne adgangskode. Den kan ikke nulstilles.';

  @override
  String get fileBackupPasswordWrong =>
      'Forkert adgangskode eller beskadiget fil';
}
