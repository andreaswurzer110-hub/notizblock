// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Нова бележка';

  @override
  String get settings => 'Настройки';

  @override
  String get search => 'Търсене';

  @override
  String get searchHint => 'Търсене в бележките...';

  @override
  String get findPrevious => 'Предишен резултат';

  @override
  String get findNext => 'Следващ резултат';

  @override
  String get delete => 'Изтриване';

  @override
  String get deleteNote => 'Изтриване на бележката';

  @override
  String get deleteNoteConfirm =>
      'Наистина ли искате да изтриете тази бележка?';

  @override
  String get save => 'Запазване';

  @override
  String get cancel => 'Отказ';

  @override
  String get noNotes => 'Няма бележки';

  @override
  String get noNotesHint => 'Докоснете + за нова бележка';

  @override
  String get noSearchResults => 'Няма резултати';

  @override
  String get emptyNote => 'Празна бележка';

  @override
  String get pin => 'Закачане';

  @override
  String get unpin => 'Откачане';

  @override
  String get color => 'Цвят';

  @override
  String get archive => 'Архивиране';

  @override
  String get titleHint => 'Заглавие';

  @override
  String get contentHint => 'Напишете бележка...';

  @override
  String createdAt(String date) {
    return 'Създадена: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Променена: $date';
  }

  @override
  String get language => 'Език';

  @override
  String get theme => 'Облик';

  @override
  String get themeSystem => 'Системен';

  @override
  String get themeLight => 'Светъл';

  @override
  String get themeDark => 'Тъмен';

  @override
  String get defaultColor => 'Цвят по подразбиране';

  @override
  String get googleDrive => 'Google Диск';

  @override
  String get signIn => 'Вход';

  @override
  String get signOut => 'Изход';

  @override
  String signedInAs(String email) {
    return 'Влезли сте като $email';
  }

  @override
  String get sync => 'Синхронизиране';

  @override
  String get autoSync => 'Автоматично синхронизиране';

  @override
  String lastSync(String date) {
    return 'Последно синхронизиране: $date';
  }

  @override
  String get neverSynced => 'Все още не е синхронизирано';

  @override
  String get syncSuccess => 'Синхронизирането е успешно';

  @override
  String get syncFailed => 'Синхронизирането не бе успешно';

  @override
  String uploaded(int count) {
    return 'Качени: $count';
  }

  @override
  String downloaded(int count) {
    return 'Изтеглени: $count';
  }

  @override
  String get createBackup => 'Създаване на резервно копие';

  @override
  String get restoreBackup => 'Възстановяване на резервно копие';

  @override
  String get restore => 'Възстановяване';

  @override
  String get restoreConfirm =>
      'Всички локални бележки ще бъдат презаписани. Продължаване?';

  @override
  String get backupSuccess => 'Резервното копие е създадено';

  @override
  String get backupFailed => 'Създаването на резервно копие не бе успешно';

  @override
  String get restoreSuccess => 'Резервното копие е възстановено';

  @override
  String get restoreFailed => 'Възстановяването не бе успешно';

  @override
  String get about => 'Информация';

  @override
  String get version => 'Версия';

  @override
  String get openInWindow => 'Отваряне в нов прозорец';

  @override
  String get pinAsWidget => 'Закачане като уиджет';

  @override
  String get unpinWidget => 'Откачане на уиджета';

  @override
  String get stickyClosesWindow => 'Затваря този прозорец';

  @override
  String get openMainMenu => 'Отваряне на главното меню';

  @override
  String get moreOptions => 'Още опции';

  @override
  String get noteNotFound => 'Бележката не е намерена';

  @override
  String get stickyNoFoldersYet =>
      'Все още няма папки. Нови папки създавате в главния прозорец.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Преместено в „$folder“';
  }

  @override
  String get chooseColor => 'Избор на цвят';

  @override
  String get syncNow => 'Синхронизиране сега';

  @override
  String get autostart => 'Автоматично стартиране';

  @override
  String get autostartSubtitle =>
      'Автоматично отваряне на уиджетите при стартиране на системата';

  @override
  String get showMainWindow => 'Отваряне на главния прозорец при стартиране';

  @override
  String get showMainWindowSubtitle =>
      'По подразбиране се отварят само закачените уиджети';

  @override
  String get fontSize => 'Размер на шрифта';

  @override
  String get fontSizeSample => 'Примерен текст';

  @override
  String get undo => 'Отмяна';

  @override
  String get redo => 'Повторение';

  @override
  String get notSignedIn => 'Не сте влезли в Google Диск';

  @override
  String get archiveAndRestore => 'Архив и възстановяване';

  @override
  String get archivedTab => 'Архивирани';

  @override
  String get deletedTab => 'Изтрити';

  @override
  String get noArchivedNotes => 'Няма архивирани бележки';

  @override
  String get noDeletedNotes => 'Няма изтрити бележки';

  @override
  String get deletedSignInHint =>
      'Влезте в Google Диск, за да видите изтритите бележки';

  @override
  String get deletedLoadFailed => 'Изтритите бележки не можаха да се заредят';

  @override
  String get noteRestored => 'Бележката е възстановена';

  @override
  String deletedOn(String date) {
    return 'Изтрита: $date';
  }

  @override
  String get deletePermanently => 'Окончателно изтриване';

  @override
  String get deletePermanentlyConfirm =>
      'Окончателно изтриване на тази бележка? Това не може да се отмени.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Какво искате да създадете?';

  @override
  String get noteTypeNote => 'Бележка';

  @override
  String get noteTypeNoteSubtitle => 'Обикновена текстова бележка';

  @override
  String get noteTypeAutopoolSubtitle => 'Таблица (списък с устройства)';

  @override
  String get noteTypeShoppingSubtitle =>
      'Отмятане на артикули, броене на количества';

  @override
  String get shoppingList => 'Списък за пазаруване';

  @override
  String get shoppingItemHint => 'Артикул';

  @override
  String get shoppingAddItem => 'Добавяне на артикул';

  @override
  String shoppingCompleted(int count) {
    return 'Готово ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Изтриване на артикула';

  @override
  String get shoppingSortAZ => 'Сортиране по азбучен ред (А–Я)';

  @override
  String get shoppingSortZA => 'Сортиране по азбучен ред (Я–А)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'Остават $open/$total';
  }

  @override
  String get allNotes => 'Всички бележки';

  @override
  String get folders => 'Папки';

  @override
  String get newFolder => 'Нова папка';

  @override
  String get folderName => 'Име на папката';

  @override
  String get renameFolder => 'Преименуване на папката';

  @override
  String get deleteFolder => 'Изтриване на папката';

  @override
  String deleteFolderConfirm(String name) {
    return 'Изтриване на папката „$name“? Бележките в нея се запазват и вече няма да са в папка.';
  }

  @override
  String get moveToFolder => 'Преместване в папка';

  @override
  String get noFolder => 'Без папка';

  @override
  String get addExistingNote => 'Добавяне на съществуваща бележка';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Добавяне на бележки в „$folder“';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Добавено в „$folder“';
  }

  @override
  String get removedFromFolderSnack => 'Премахнато от папката';

  @override
  String get noNotesToAdd => 'Няма други бележки за добавяне';

  @override
  String get add => 'Добавяне';

  @override
  String get autopoolColName => 'Наименование';

  @override
  String get autopoolColOfficeVersion => 'Отдел и версия';

  @override
  String get autopoolColLocation => 'Място';

  @override
  String get autopoolColInventory => 'Инвентарен номер';

  @override
  String get autopoolColSerial => 'Сериен номер';

  @override
  String get autopoolColDate => 'Дата';

  @override
  String get autopoolAddRow => 'Добавяне на ред';

  @override
  String get autopoolAddRowFull => 'Пълен ред (6 полета)';

  @override
  String get autopoolAddRow4 => 'Кратък ред (4 полета)';

  @override
  String get autopoolAddRow2 => 'Кратък ред (2 полета)';

  @override
  String get autopoolMoveRow => 'Преместване';

  @override
  String get autopoolDuplicateRow => 'Дублиране на реда';

  @override
  String get autopoolDeleteRow => 'Изтриване на реда';

  @override
  String get autopoolMarkRow => 'Маркиране / премахване на маркировката';

  @override
  String get autopoolRowColor => 'Цвят на реда';

  @override
  String get autopoolNoColor => 'Без цвят';

  @override
  String get autopoolRenameColumn => 'Преименуване на колоната';

  @override
  String get autopoolResetColumn => 'Връщане по подразбиране';

  @override
  String get autopoolColumnLabel => 'Име на колоната';

  @override
  String get autopoolScan => 'Сканиране';

  @override
  String get autopoolScanTitle => 'Сканиране на устройство';

  @override
  String autopoolScanAim(String field) {
    return 'Задръжте баркода за „$field“ в рамката';
  }

  @override
  String get autopoolScanComplete =>
      'Двата номера са отчетени – натиснете „Приемане“, за да ги въведете';

  @override
  String get autopoolScanApply => 'Приемане';

  @override
  String get autopoolScanTorch => 'Фенерче';

  @override
  String get autopoolScanNoPermission =>
      'Няма достъп до камерата. Разрешете го за Notizblock AW в настройките на Android.';

  @override
  String get autopoolScanCameraError => 'Камерата не можа да се стартира.';

  @override
  String get autopoolScanPhoto => 'Снимка';

  @override
  String get autopoolScanGallery => 'Галерия';

  @override
  String get autopoolScanSmallHint =>
      'Малък код? Увеличете с два пръста или докоснете „Снимка“';

  @override
  String get autopoolScanSearching => 'Търсене на кодове …';

  @override
  String get autopoolScanNothing =>
      'Не е намерен код. Приближете се, добавете светлина или дръжте телефона по-изправено.';

  @override
  String get autopoolScanUnreadable => 'Изображението не можа да се прочете.';

  @override
  String get autopoolScanPhotoFailed =>
      'Приложението за камера не можа да се отвори.';

  @override
  String autopoolScanChoose(String field) {
    return 'Какво да има в „$field“?';
  }

  @override
  String get autopoolScanWhole => 'цялото съдържание';

  @override
  String get moveUp => 'Нагоре';

  @override
  String get moveDown => 'Надолу';

  @override
  String get openLink => 'Отваряне на връзката';

  @override
  String get searchWeb => 'Търсене в мрежата';

  @override
  String get linkOpenFailed => 'Връзката не можа да се отвори';

  @override
  String get ctxCut => 'Изрязване';

  @override
  String get ctxPaste => 'Поставяне';

  @override
  String get readOnly => 'Само за четене';

  @override
  String get creator => 'Автор';

  @override
  String get toolsUsed => 'Използвани инструменти';

  @override
  String get aiNotice =>
      'Това приложение е разработено с помощта на изкуствен интелект (Claude Code). Програмният код и текстовете са частично генерирани от ИИ и са проверени от автора.';

  @override
  String get feedback => 'Обратна връзка и въпроси';

  @override
  String get supportDevelopment => 'Подкрепа за разработката';

  @override
  String get supportDevelopmentText =>
      'Notizblock е безплатно и без реклами. Ако приложението ви харесва, можете да подкрепите по-нататъшната му разработка с доброволна сума. Нищо не се отключва – това е просто благодарност.';

  @override
  String get supportThanks => 'Благодарим ви много за подкрепата!';

  @override
  String get supportPending => 'Плащането все още се обработва. Благодарим!';

  @override
  String get supportUnavailable =>
      'В момента подкрепата не е възможна. Опитайте отново по-късно.';

  @override
  String get supportFailed => 'Плащането не бе успешно.';

  @override
  String get close => 'Затваряне';

  @override
  String get bibleVerse1Ref => 'Колосяни 3:17';

  @override
  String get bibleVerse1Text =>
      'И всичко, каквото и да вършите, с дума или с дело, вършете всичко в името на Господа Исуса, като благодарите чрез Него на Бога Отца.';

  @override
  String get bibleVerse2Ref => 'Йоан 14:6';

  @override
  String get bibleVerse2Text =>
      'Исус му каза: Аз съм пътят, истината и животът; никой не идва при Отца освен чрез Мене.';

  @override
  String get printExport => 'Печат';

  @override
  String get printExportTitle => 'Печат и експорт';

  @override
  String get printSystem => 'Печат';

  @override
  String get printSystemSubtitle => 'Системен диалог (принтер/PDF)';

  @override
  String get exportPdf => 'Запазване като PDF';

  @override
  String get exportTxt => 'Запазване като текстов файл';

  @override
  String get exportWord => 'Запазване като документ на Word';

  @override
  String exportSaved(String file) {
    return 'Запазено: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Експортът не бе успешен: $error';
  }

  @override
  String get shareImportTitle => 'Приемане на текст';

  @override
  String get shareImportNewNote => 'В нова бележка';

  @override
  String get shareImportNewNoteSubtitle => 'Създава нова бележка с текста';

  @override
  String get shareImportExisting => 'В съществуваща бележка';

  @override
  String get shareImportExistingSubtitle =>
      'Вмъкване на текста в съществуваща бележка';

  @override
  String get shareImportChooseNote => 'Избор на бележка';

  @override
  String get shareInsertPositionTitle => 'Къде да се вмъкне?';

  @override
  String get shareInsertTop => 'Вмъкване отгоре';

  @override
  String get shareInsertBottom => 'Вмъкване отдолу';

  @override
  String shareInsertedSnack(String title) {
    return 'Текстът е вмъкнат в „$title“';
  }

  @override
  String get selectNotes => 'Избиране';

  @override
  String selectedCount(int count) {
    return 'Избрани: $count';
  }

  @override
  String get selectAllNotes => 'Избиране на всички';

  @override
  String deleteNotesConfirm(int count) {
    return 'Наистина ли да се изтрият избраните бележки ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Преместени бележки: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Архивирани бележки: $count';
  }

  @override
  String get versionHistory => 'Предишни версии';

  @override
  String get versionHistoryHint =>
      'Версии от историята в Google Диск (последните 30 за всяка бележка)';

  @override
  String get versionHistoryEmpty => 'Все още няма предишни версии';

  @override
  String get versionHistoryFailed => 'Историята не можа да се зареди';

  @override
  String get versionDeletedMarker => 'изтрита';

  @override
  String get versionCurrent => 'Показва се сега';

  @override
  String get versionDiverged => 'Различаваща се версия';

  @override
  String get versionCommon => 'Последна обща версия';

  @override
  String get versionOnlyHere => 'Само в тази версия';

  @override
  String get versionOnlyCurrent => 'Само в текущата бележка';

  @override
  String get versionSameText => 'Същият текст като в текущата бележка';

  @override
  String get versionRestore => 'Възстановяване';

  @override
  String versionRestoreConfirm(String date) {
    return 'Възстановяване на версията от $date? Текущата версия остава в историята.';
  }

  @override
  String versionRestored(String date) {
    return 'Версията от $date е възстановена';
  }

  @override
  String conflictDetected(String title) {
    return 'Конфликт: „$title“ е променена на две устройства. Проверете предишната версия.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Конфликт: бележки, променени на две устройства: $count. Проверете предишните версии.';
  }

  @override
  String get yesterday => 'Вчера';

  @override
  String get pinned => 'Закачени';

  @override
  String get languageSystem => 'Език на устройството';

  @override
  String get openAsStickyNote => 'Отваряне като лепяща бележка';

  @override
  String get openAsStickyNoteSubtitle => 'Отваря се в собствен прозорец';

  @override
  String get syncBusyOtherWindow => 'В друг прозорец вече тече синхронизиране';

  @override
  String get syncFolderFailed =>
      'Папката в Google Диск не можа да бъде създадена';

  @override
  String get syncSignInExpired =>
      'Входът е изтекъл – влезте отново от настройките';

  @override
  String get desktopSection => 'Компютър';

  @override
  String get textFormatting => 'Форматиране на текста';

  @override
  String get textFormattingSubtitle =>
      'Удебелен, курсив, подчертан, цвят и размер за маркирания текст. Прегледът в списъка, печатът и по-старите версии на приложението показват само обикновен текст.';

  @override
  String get spellCheck => 'Проверка на правописа';

  @override
  String get spellCheckSubtitle =>
      'Подчертава печатните грешки с червена вълнообразна линия; предложенията са в контекстното меню на думата. Проверката е на езика на приложението.';

  @override
  String get spellAddToDictionary => 'Добавяне в речника';

  @override
  String get spellIgnore => 'Пренебрегване';

  @override
  String get spellNoSuggestions => 'Няма предложения';

  @override
  String get spellDeleteRepeated => 'Изтриване на повтарящата се дума';

  @override
  String get spellOwnWords => 'Собствени думи';

  @override
  String get spellOwnWordsSubtitle =>
      'Преглед и премахване на думи, добавени в речника';

  @override
  String get spellOwnWordsEmpty => 'Все още няма собствени думи';

  @override
  String get spellOwnWordsSynced =>
      'Синхронизира се с другите ви устройства чрез Google Drive.';

  @override
  String get formatBold => 'Удебелен';

  @override
  String get formatItalic => 'Курсив';

  @override
  String get formatUnderline => 'Подчертан';

  @override
  String get formatColor => 'Цвят на текста';

  @override
  String get formatColorAuto => 'Автоматично';

  @override
  String get formatSizeSmall => 'Малък';

  @override
  String get formatSizeNormal => 'Нормален';

  @override
  String get formatSizeLarge => 'Голям';

  @override
  String get formatSizeHuge => 'Много голям';

  @override
  String get formatClear => 'Изчисти форматирането';

  @override
  String get tabMode => 'Режим с раздели';

  @override
  String get tabModeSubtitle =>
      'Бележките се отварят една до друга като раздели в главния прозорец. Отворените раздели се възстановяват при следващото стартиране.';

  @override
  String get closeTab => 'Затваряне на раздела';

  @override
  String get closeOtherTabs => 'Затваряне на другите раздели';

  @override
  String get newOrOpenNote => 'Нова бележка или отваряне на съществуваща';

  @override
  String get tabMenuNew => 'Ново';

  @override
  String get tabMenuOpen => 'Отваряне';

  @override
  String get fileBackupSection => 'Резервно копие без Google Диск';

  @override
  String get fileBackupCreate => 'Запазване във файл';

  @override
  String get fileBackupCreateSubtitle =>
      'Всички бележки с архива и папките в един файл, по желание с парола';

  @override
  String get fileBackupRestore => 'Възстановяване от файл';

  @override
  String get fileBackupRestoreConfirm =>
      'Липсващите бележки се добавят, по-старите се заменят с версията от файла. По-новите бележки остават, нищо не се изтрива.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Добавени: $added, обновени: $updated, без промяна: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Този файл не е резервно копие на Notizblock или е повреден';

  @override
  String get fileBackupEncrypt => 'Шифроване с парола';

  @override
  String get fileBackupPassword => 'Парола';

  @override
  String get fileBackupPasswordRepeat => 'Повторете паролата';

  @override
  String get fileBackupPasswordMismatch => 'Паролите не съвпадат';

  @override
  String get fileBackupPasswordWarning =>
      'Без тази парола резервното копие не може да се отвори. Тя не може да бъде възстановена.';

  @override
  String get fileBackupPasswordWrong => 'Грешна парола или повреден файл';
}
