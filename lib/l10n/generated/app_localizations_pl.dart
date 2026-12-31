// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Nowa notatka';

  @override
  String get settings => 'Ustawienia';

  @override
  String get search => 'Szukaj';

  @override
  String get searchHint => 'Szukaj notatek...';

  @override
  String get findPrevious => 'Poprzedni wynik';

  @override
  String get findNext => 'Następny wynik';

  @override
  String get delete => 'Usuń';

  @override
  String get deleteNote => 'Usuń notatkę';

  @override
  String get deleteNoteConfirm => 'Czy na pewno usunąć tę notatkę?';

  @override
  String get save => 'Zapisz';

  @override
  String get cancel => 'Anuluj';

  @override
  String get noNotes => 'Brak notatek';

  @override
  String get noNotesHint => 'Dotknij +, aby utworzyć notatkę';

  @override
  String get noSearchResults => 'Brak wyników';

  @override
  String get emptyNote => 'Pusta notatka';

  @override
  String get pin => 'Przypnij';

  @override
  String get unpin => 'Odepnij';

  @override
  String get color => 'Kolor';

  @override
  String get archive => 'Archiwizuj';

  @override
  String get titleHint => 'Tytuł';

  @override
  String get contentHint => 'Napisz notatkę...';

  @override
  String createdAt(String date) {
    return 'Utworzono: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Zmieniono: $date';
  }

  @override
  String get language => 'Język';

  @override
  String get theme => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get defaultColor => 'Kolor domyślny';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Zaloguj się';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String signedInAs(String email) {
    return 'Zalogowano jako $email';
  }

  @override
  String get sync => 'Synchronizuj';

  @override
  String get autoSync => 'Synchronizacja automatyczna';

  @override
  String lastSync(String date) {
    return 'Ostatnia synchronizacja: $date';
  }

  @override
  String get neverSynced => 'Nigdy nie synchronizowano';

  @override
  String get syncSuccess => 'Synchronizacja zakończona';

  @override
  String get syncFailed => 'Synchronizacja nie powiodła się';

  @override
  String uploaded(int count) {
    return 'Wysłano: $count';
  }

  @override
  String downloaded(int count) {
    return 'Pobrano: $count';
  }

  @override
  String get createBackup => 'Utwórz kopię zapasową';

  @override
  String get restoreBackup => 'Przywróć kopię zapasową';

  @override
  String get restore => 'Przywróć';

  @override
  String get restoreConfirm =>
      'Wszystkie notatki lokalne zostaną nadpisane. Kontynuować?';

  @override
  String get backupSuccess => 'Kopia zapasowa utworzona';

  @override
  String get backupFailed => 'Nie udało się utworzyć kopii zapasowej';

  @override
  String get restoreSuccess => 'Kopia zapasowa przywrócona';

  @override
  String get restoreFailed => 'Przywracanie nie powiodło się';

  @override
  String get about => 'O aplikacji';

  @override
  String get version => 'Wersja';

  @override
  String get openInWindow => 'Otwórz w nowym oknie';

  @override
  String get pinAsWidget => 'Przypnij jako widżet';

  @override
  String get unpinWidget => 'Odepnij widżet';

  @override
  String get stickyClosesWindow => 'Zamyka to okno';

  @override
  String get openMainMenu => 'Otwórz menu główne';

  @override
  String get moreOptions => 'Więcej opcji';

  @override
  String get noteNotFound => 'Nie znaleziono notatki';

  @override
  String get stickyNoFoldersYet =>
      'Brak folderów. Nowe foldery możesz utworzyć w oknie głównym.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Przeniesiono do „$folder”';
  }

  @override
  String get chooseColor => 'Wybierz kolor';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get autostart => 'Uruchamiaj automatycznie';

  @override
  String get autostartSubtitle => 'Otwieraj widżety przy starcie systemu';

  @override
  String get showMainWindow => 'Otwieraj okno główne przy starcie';

  @override
  String get showMainWindowSubtitle =>
      'Domyślnie otwierają się tylko przypięte widżety';

  @override
  String get fontSize => 'Rozmiar czcionki';

  @override
  String get fontSizeSample => 'Tekst przykładowy';

  @override
  String get undo => 'Cofnij';

  @override
  String get redo => 'Ponów';

  @override
  String get notSignedIn => 'Brak połączenia z Google Drive';

  @override
  String get archiveAndRestore => 'Archiwum i przywracanie';

  @override
  String get archivedTab => 'Zarchiwizowane';

  @override
  String get deletedTab => 'Usunięte';

  @override
  String get noArchivedNotes => 'Brak zarchiwizowanych notatek';

  @override
  String get noDeletedNotes => 'Brak usuniętych notatek';

  @override
  String get deletedSignInHint =>
      'Zaloguj się do Google Drive, aby zobaczyć usunięte notatki';

  @override
  String get deletedLoadFailed => 'Nie udało się wczytać usuniętych notatek';

  @override
  String get noteRestored => 'Notatka przywrócona';

  @override
  String deletedOn(String date) {
    return 'Usunięto: $date';
  }

  @override
  String get deletePermanently => 'Usuń trwale';

  @override
  String get deletePermanentlyConfirm =>
      'Usunąć tę notatkę trwale? Tej operacji nie można cofnąć.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Co chcesz utworzyć?';

  @override
  String get noteTypeNote => 'Notatka';

  @override
  String get noteTypeNoteSubtitle => 'Zwykła notatka tekstowa';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabela (lista urządzeń)';

  @override
  String get noteTypeShoppingSubtitle => 'Odhaczaj pozycje, licz ilości';

  @override
  String get shoppingList => 'Lista zakupów';

  @override
  String get shoppingItemHint => 'Pozycja';

  @override
  String get shoppingAddItem => 'Dodaj pozycję';

  @override
  String shoppingCompleted(int count) {
    return 'Zrobione ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Usuń pozycję';

  @override
  String get shoppingSortAZ => 'Sortuj alfabetycznie (A–Z)';

  @override
  String get shoppingSortZA => 'Sortuj alfabetycznie (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total do zrobienia';
  }

  @override
  String get allNotes => 'Wszystkie notatki';

  @override
  String get folders => 'Foldery';

  @override
  String get newFolder => 'Nowy folder';

  @override
  String get folderName => 'Nazwa folderu';

  @override
  String get renameFolder => 'Zmień nazwę folderu';

  @override
  String get deleteFolder => 'Usuń folder';

  @override
  String deleteFolderConfirm(String name) {
    return 'Usunąć folder „$name”? Notatki zostaną zachowane i nie będą już w żadnym folderze.';
  }

  @override
  String get moveToFolder => 'Przenieś do folderu';

  @override
  String get noFolder => 'Bez folderu';

  @override
  String get addExistingNote => 'Dodaj istniejącą notatkę';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Dodaj notatki do „$folder”';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Dodano do „$folder”';
  }

  @override
  String get removedFromFolderSnack => 'Usunięto z folderu';

  @override
  String get noNotesToAdd => 'Brak innych notatek do dodania';

  @override
  String get add => 'Dodaj';

  @override
  String get autopoolColName => 'Nazwa';

  @override
  String get autopoolColOfficeVersion => 'Dział i wersja';

  @override
  String get autopoolColLocation => 'Miejsce';

  @override
  String get autopoolColInventory => 'Nr inwentarzowy';

  @override
  String get autopoolColSerial => 'Numer seryjny';

  @override
  String get autopoolColDate => 'Data';

  @override
  String get autopoolAddRow => 'Dodaj wiersz';

  @override
  String get autopoolAddRowFull => 'Pełny wiersz (6 pól)';

  @override
  String get autopoolAddRow4 => 'Krótki wiersz (4 pola)';

  @override
  String get autopoolAddRow2 => 'Krótki wiersz (2 pola)';

  @override
  String get autopoolMoveRow => 'Przenieś';

  @override
  String get autopoolDuplicateRow => 'Duplikuj wiersz';

  @override
  String get autopoolDeleteRow => 'Usuń wiersz';

  @override
  String get autopoolMarkRow => 'Zaznacz / usuń zaznaczenie';

  @override
  String get autopoolRowColor => 'Kolor wiersza';

  @override
  String get autopoolNoColor => 'Bez koloru';

  @override
  String get autopoolRenameColumn => 'Zmień nazwę kolumny';

  @override
  String get autopoolResetColumn => 'Przywróć domyślną';

  @override
  String get autopoolColumnLabel => 'Nazwa kolumny';

  @override
  String get autopoolScan => 'Skanuj';

  @override
  String get autopoolScanTitle => 'Skanuj urządzenie';

  @override
  String autopoolScanAim(String field) {
    return 'Umieść kod kreskowy „$field” w ramce';
  }

  @override
  String get autopoolScanComplete =>
      'Oba numery odczytane – dotknij „Zastosuj”, aby je dodać';

  @override
  String get autopoolScanApply => 'Zastosuj';

  @override
  String get autopoolScanTorch => 'Latarka';

  @override
  String get autopoolScanNoPermission =>
      'Brak dostępu do aparatu. Zezwól na to dla Notizblock AW w ustawieniach Androida.';

  @override
  String get autopoolScanCameraError => 'Nie udało się uruchomić aparatu.';

  @override
  String get autopoolScanPhoto => 'Zdjęcie';

  @override
  String get autopoolScanGallery => 'Galeria';

  @override
  String get autopoolScanSmallHint =>
      'Mały kod? Powiększ dwoma palcami lub dotknij „Zdjęcie”';

  @override
  String get autopoolScanSearching => 'Szukanie kodów…';

  @override
  String get autopoolScanNothing =>
      'Nie znaleziono kodu. Podejdź bliżej, dodaj światła lub trzymaj telefon prościej.';

  @override
  String get autopoolScanUnreadable => 'Nie udało się odczytać obrazu.';

  @override
  String get autopoolScanPhotoFailed =>
      'Nie udało się otworzyć aplikacji aparatu.';

  @override
  String autopoolScanChoose(String field) {
    return 'Co ma trafić do „$field”?';
  }

  @override
  String get autopoolScanWhole => 'cała zawartość';

  @override
  String get moveUp => 'W górę';

  @override
  String get moveDown => 'W dół';

  @override
  String get openLink => 'Otwórz link';

  @override
  String get searchWeb => 'Szukaj w sieci';

  @override
  String get linkOpenFailed => 'Nie udało się otworzyć linku';

  @override
  String get ctxCut => 'Wytnij';

  @override
  String get ctxPaste => 'Wklej';

  @override
  String get readOnly => 'Tylko do odczytu';

  @override
  String get creator => 'Autor';

  @override
  String get toolsUsed => 'Użyte narzędzia';

  @override
  String get aiNotice =>
      'Ta aplikacja powstała przy wsparciu sztucznej inteligencji (Claude Code). Część kodu i tekstów została wygenerowana przez SI i sprawdzona przez autora.';

  @override
  String get feedback => 'Opinie i pytania';

  @override
  String get supportDevelopment => 'Wesprzyj rozwój';

  @override
  String get supportDevelopmentText =>
      'Notizblock jest darmowy i bez reklam. Jeśli aplikacja ci się podoba, możesz wesprzeć jej dalszy rozwój dobrowolną kwotą. Nic nie zostaje odblokowane – to po prostu podziękowanie.';

  @override
  String get supportThanks => 'Bardzo dziękuję za wsparcie!';

  @override
  String get supportPending =>
      'Płatność jest jeszcze przetwarzana. Bardzo dziękuję!';

  @override
  String get supportUnavailable =>
      'Wsparcie nie jest teraz możliwe. Spróbuj ponownie później.';

  @override
  String get supportFailed => 'Płatność się nie powiodła.';

  @override
  String get close => 'Zamknij';

  @override
  String get bibleVerse1Ref => 'Kolosan 3:17';

  @override
  String get bibleVerse1Text =>
      'A wszystko, cokolwiek czynicie w słowie albo w uczynku, wszystko czyńcie w imieniu Pana Jezusa, dziękując Bogu Ojcu przez niego.';

  @override
  String get bibleVerse2Ref => 'Jana 14:6';

  @override
  String get bibleVerse2Text =>
      'Rzekł mu Jezus: Jam jest droga i prawda, i żywot; nikt nie przychodzi do Ojca, tylko przeze mnie.';

  @override
  String get printExport => 'Drukuj';

  @override
  String get printExportTitle => 'Drukowanie i eksport';

  @override
  String get printSystem => 'Drukuj';

  @override
  String get printSystemSubtitle => 'Okno systemowe (drukarka/PDF)';

  @override
  String get exportPdf => 'Zapisz jako PDF';

  @override
  String get exportTxt => 'Zapisz jako plik tekstowy';

  @override
  String get exportWord => 'Zapisz jako dokument Word';

  @override
  String exportSaved(String file) {
    return 'Zapisano: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Eksport nie powiódł się: $error';
  }

  @override
  String get shareImportTitle => 'Dodaj udostępniony tekst';

  @override
  String get shareImportNewNote => 'Do nowej notatki';

  @override
  String get shareImportNewNoteSubtitle => 'Tworzy nową notatkę z tym tekstem';

  @override
  String get shareImportExisting => 'Do istniejącej notatki';

  @override
  String get shareImportExistingSubtitle =>
      'Wstaw tekst do istniejącej notatki';

  @override
  String get shareImportChooseNote => 'Wybierz notatkę';

  @override
  String get shareInsertPositionTitle => 'Gdzie wstawić?';

  @override
  String get shareInsertTop => 'Wstaw powyżej';

  @override
  String get shareInsertBottom => 'Wstaw poniżej';

  @override
  String shareInsertedSnack(String title) {
    return 'Wstawiono tekst do „$title”';
  }

  @override
  String get selectNotes => 'Zaznacz';

  @override
  String selectedCount(int count) {
    return 'Zaznaczono: $count';
  }

  @override
  String get selectAllNotes => 'Zaznacz wszystko';

  @override
  String deleteNotesConfirm(int count) {
    return 'Usunąć notatki w liczbie $count?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Przeniesiono notatki: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Zarchiwizowano notatki: $count';
  }

  @override
  String get versionHistory => 'Wcześniejsze wersje';

  @override
  String get versionHistoryHint =>
      'Wersje z historii Google Drive (30 najnowszych na notatkę)';

  @override
  String get versionHistoryEmpty => 'Brak wcześniejszych wersji';

  @override
  String get versionHistoryFailed => 'Nie udało się wczytać historii';

  @override
  String get versionDeletedMarker => 'usunięta';

  @override
  String get versionCurrent => 'Obecnie wyświetlana';

  @override
  String get versionDiverged => 'Wersja rozbieżna';

  @override
  String get versionCommon => 'Ostatnia wspólna wersja';

  @override
  String get versionOnlyHere => 'Tylko w tej wersji';

  @override
  String get versionOnlyCurrent => 'Tylko w bieżącej notatce';

  @override
  String get versionSameText => 'Ten sam tekst co w bieżącej notatce';

  @override
  String get versionRestore => 'Przywróć';

  @override
  String versionRestoreConfirm(String date) {
    return 'Przywrócić wersję z $date? Obecna wersja pozostanie w historii.';
  }

  @override
  String versionRestored(String date) {
    return 'Przywrócono wersję z $date';
  }

  @override
  String conflictDetected(String title) {
    return 'Konflikt: notatka „$title” została zmieniona na dwóch urządzeniach. Sprawdź wcześniejszą wersję.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Konflikt: liczba notatek zmienionych na dwóch urządzeniach: $count. Sprawdź wcześniejsze wersje.';
  }

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get pinned => 'Przypięta';

  @override
  String get languageSystem => 'Język urządzenia';

  @override
  String get openAsStickyNote => 'Otwórz jako karteczkę';

  @override
  String get openAsStickyNoteSubtitle => 'Otwiera się w osobnym oknie';

  @override
  String get syncBusyOtherWindow => 'Synchronizacja trwa już w innym oknie';

  @override
  String get syncFolderFailed =>
      'Nie udało się utworzyć folderu na Google Drive';

  @override
  String get syncSignInExpired =>
      'Logowanie wygasło – zaloguj się ponownie w ustawieniach';

  @override
  String get desktopSection => 'Komputer';

  @override
  String get textFormatting => 'Formatowanie tekstu';

  @override
  String get textFormattingSubtitle =>
      'Pogrubienie, kursywa, podkreślenie, kolor i rozmiar zaznaczonego tekstu. Podgląd na liście, drukowanie i starsze wersje aplikacji pokazują tylko zwykły tekst.';

  @override
  String get spellCheck => 'Sprawdzaj pisownię';

  @override
  String get spellCheckSubtitle =>
      'Podkreśla literówki czerwoną falistą linią, propozycje są w menu kontekstowym słowa. Sprawdzanie odbywa się w języku aplikacji.';

  @override
  String get spellAddToDictionary => 'Dodaj do słownika';

  @override
  String get spellIgnore => 'Ignoruj';

  @override
  String get spellNoSuggestions => 'Brak propozycji';

  @override
  String get spellDeleteRepeated => 'Usuń powtórzone słowo';

  @override
  String get spellOwnWords => 'Własne słowa';

  @override
  String get spellOwnWordsSubtitle =>
      'Przeglądaj i usuwaj słowa dodane do słownika';

  @override
  String get spellOwnWordsEmpty => 'Brak własnych słów';

  @override
  String get spellOwnWordsSynced =>
      'Synchronizowane z innymi urządzeniami przez Google Drive.';

  @override
  String get formatBold => 'Pogrubienie';

  @override
  String get formatItalic => 'Kursywa';

  @override
  String get formatUnderline => 'Podkreślenie';

  @override
  String get formatColor => 'Kolor tekstu';

  @override
  String get formatColorAuto => 'Automatyczny';

  @override
  String get formatSizeSmall => 'Mały';

  @override
  String get formatSizeNormal => 'Normalny';

  @override
  String get formatSizeLarge => 'Duży';

  @override
  String get formatSizeHuge => 'Bardzo duży';

  @override
  String get formatClear => 'Wyczyść formatowanie';

  @override
  String get tabMode => 'Tryb kart';

  @override
  String get tabModeSubtitle =>
      'Notatki otwierają się obok siebie jako karty w oknie głównym. Otwarte karty zostaną przywrócone przy następnym uruchomieniu.';

  @override
  String get closeTab => 'Zamknij kartę';

  @override
  String get closeOtherTabs => 'Zamknij pozostałe karty';

  @override
  String get newOrOpenNote => 'Nowa notatka lub otwórz istniejącą';

  @override
  String get tabMenuNew => 'Nowa';

  @override
  String get tabMenuOpen => 'Otwórz';

  @override
  String get fileBackupSection => 'Kopia zapasowa bez Dysku Google';

  @override
  String get fileBackupCreate => 'Zapisz kopię do pliku';

  @override
  String get fileBackupCreateSubtitle =>
      'Wszystkie notatki z archiwum i folderami w jednym pliku, opcjonalnie z hasłem';

  @override
  String get fileBackupRestore => 'Przywróć z pliku';

  @override
  String get fileBackupRestoreConfirm =>
      'Brakujące notatki zostaną dodane, starsze zastąpione wersją z pliku. Nowsze notatki pozostaną, nic nie zostanie usunięte.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Dodano: $added, zaktualizowano: $updated, bez zmian: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ten plik nie jest kopią zapasową aplikacji Notizblock lub jest uszkodzony';

  @override
  String get fileBackupEncrypt => 'Zaszyfruj hasłem';

  @override
  String get fileBackupPassword => 'Hasło';

  @override
  String get fileBackupPasswordRepeat => 'Powtórz hasło';

  @override
  String get fileBackupPasswordMismatch => 'Hasła nie są zgodne';

  @override
  String get fileBackupPasswordWarning =>
      'Bez tego hasła nie można otworzyć kopii zapasowej. Hasła nie da się zresetować.';

  @override
  String get fileBackupPasswordWrong =>
      'Nieprawidłowe hasło lub uszkodzony plik';
}
