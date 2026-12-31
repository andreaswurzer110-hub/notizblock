// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Нова белешка';

  @override
  String get settings => 'Подешавања';

  @override
  String get search => 'Претрага';

  @override
  String get searchHint => 'Претражи белешке...';

  @override
  String get findPrevious => 'Претходни резултат';

  @override
  String get findNext => 'Следећи резултат';

  @override
  String get delete => 'Избриши';

  @override
  String get deleteNote => 'Избриши белешку';

  @override
  String get deleteNoteConfirm =>
      'Да ли заиста желите да избришете ову белешку?';

  @override
  String get save => 'Сачувај';

  @override
  String get cancel => 'Откажи';

  @override
  String get noNotes => 'Нема белешки';

  @override
  String get noNotesHint => 'Додирните + за нову белешку';

  @override
  String get noSearchResults => 'Нема резултата';

  @override
  String get emptyNote => 'Празна белешка';

  @override
  String get pin => 'Закачи';

  @override
  String get unpin => 'Откачи';

  @override
  String get color => 'Боја';

  @override
  String get archive => 'Архивирај';

  @override
  String get titleHint => 'Наслов';

  @override
  String get contentHint => 'Напишите белешку...';

  @override
  String createdAt(String date) {
    return 'Направљено: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Измењено: $date';
  }

  @override
  String get language => 'Језик';

  @override
  String get theme => 'Изглед';

  @override
  String get themeSystem => 'Систем';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeDark => 'Тамна';

  @override
  String get defaultColor => 'Подразумевана боја';

  @override
  String get googleDrive => 'Google диск';

  @override
  String get signIn => 'Пријави се';

  @override
  String get signOut => 'Одјави се';

  @override
  String signedInAs(String email) {
    return 'Пријављени сте као $email';
  }

  @override
  String get sync => 'Синхронизуј';

  @override
  String get autoSync => 'Аутоматска синхронизација';

  @override
  String lastSync(String date) {
    return 'Последња синхронизација: $date';
  }

  @override
  String get neverSynced => 'Још није синхронизовано';

  @override
  String get syncSuccess => 'Синхронизација је успела';

  @override
  String get syncFailed => 'Синхронизација није успела';

  @override
  String uploaded(int count) {
    return 'Отпремљено: $count';
  }

  @override
  String downloaded(int count) {
    return 'Преузето: $count';
  }

  @override
  String get createBackup => 'Направи резервну копију';

  @override
  String get restoreBackup => 'Врати резервну копију';

  @override
  String get restore => 'Врати';

  @override
  String get restoreConfirm => 'Све локалне белешке биће преписане. Наставити?';

  @override
  String get backupSuccess => 'Резервна копија је направљена';

  @override
  String get backupFailed => 'Прављење резервне копије није успело';

  @override
  String get restoreSuccess => 'Резервна копија је враћена';

  @override
  String get restoreFailed => 'Враћање није успело';

  @override
  String get about => 'О апликацији';

  @override
  String get version => 'Верзија';

  @override
  String get openInWindow => 'Отвори у новом прозору';

  @override
  String get pinAsWidget => 'Закачи као виџет';

  @override
  String get unpinWidget => 'Откачи виџет';

  @override
  String get stickyClosesWindow => 'Затвара овај прозор';

  @override
  String get openMainMenu => 'Отвори главни мени';

  @override
  String get moreOptions => 'Још опција';

  @override
  String get noteNotFound => 'Белешка није пронађена';

  @override
  String get stickyNoFoldersYet =>
      'Још нема фасцикли. Нове фасцикле правите у главном прозору.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Премештено у „$folder“';
  }

  @override
  String get chooseColor => 'Изабери боју';

  @override
  String get syncNow => 'Синхронизуј сада';

  @override
  String get autostart => 'Покрени аутоматски';

  @override
  String get autostartSubtitle =>
      'Аутоматски отвори виџете при покретању система';

  @override
  String get showMainWindow => 'Отвори главни прозор при покретању';

  @override
  String get showMainWindowSubtitle =>
      'Подразумевано се отварају само закачени виџети';

  @override
  String get fontSize => 'Величина слова';

  @override
  String get fontSizeSample => 'Пример текста';

  @override
  String get undo => 'Опозови';

  @override
  String get redo => 'Понови';

  @override
  String get notSignedIn => 'Нисте пријављени на Google диск';

  @override
  String get archiveAndRestore => 'Архива и враћање';

  @override
  String get archivedTab => 'Архивирано';

  @override
  String get deletedTab => 'Избрисано';

  @override
  String get noArchivedNotes => 'Нема архивираних белешки';

  @override
  String get noDeletedNotes => 'Нема избрисаних белешки';

  @override
  String get deletedSignInHint =>
      'Пријавите се на Google диск да бисте видели избрисане белешке';

  @override
  String get deletedLoadFailed => 'Избрисане белешке није могуће учитати';

  @override
  String get noteRestored => 'Белешка је враћена';

  @override
  String deletedOn(String date) {
    return 'Избрисано: $date';
  }

  @override
  String get deletePermanently => 'Трајно избриши';

  @override
  String get deletePermanentlyConfirm =>
      'Трајно избрисати ову белешку? То се не може опозвати.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Шта желите да направите?';

  @override
  String get noteTypeNote => 'Белешка';

  @override
  String get noteTypeNoteSubtitle => 'Једноставна текстуална белешка';

  @override
  String get noteTypeAutopoolSubtitle => 'Табела (списак уређаја)';

  @override
  String get noteTypeShoppingSubtitle =>
      'Штиклирање артикала, бројање количина';

  @override
  String get shoppingList => 'Списак за куповину';

  @override
  String get shoppingItemHint => 'Артикал';

  @override
  String get shoppingAddItem => 'Додај артикал';

  @override
  String shoppingCompleted(int count) {
    return 'Готово ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Избриши артикал';

  @override
  String get shoppingSortAZ => 'Поређај по азбуци (А–Ш)';

  @override
  String get shoppingSortZA => 'Поређај по азбуци (Ш–А)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'Преостало $open/$total';
  }

  @override
  String get allNotes => 'Све белешке';

  @override
  String get folders => 'Фасцикле';

  @override
  String get newFolder => 'Нова фасцикла';

  @override
  String get folderName => 'Назив фасцикле';

  @override
  String get renameFolder => 'Преименуј фасциклу';

  @override
  String get deleteFolder => 'Избриши фасциклу';

  @override
  String deleteFolderConfirm(String name) {
    return 'Избрисати фасциклу „$name“? Белешке у њој остају сачуване и више неће бити ни у једној фасцикли.';
  }

  @override
  String get moveToFolder => 'Премести у фасциклу';

  @override
  String get noFolder => 'Без фасцикле';

  @override
  String get addExistingNote => 'Додај постојећу белешку';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Додај белешке у „$folder“';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Додато у „$folder“';
  }

  @override
  String get removedFromFolderSnack => 'Уклоњено из фасцикле';

  @override
  String get noNotesToAdd => 'Нема других белешки за додавање';

  @override
  String get add => 'Додај';

  @override
  String get autopoolColName => 'Назив';

  @override
  String get autopoolColOfficeVersion => 'Одељење и верзија';

  @override
  String get autopoolColLocation => 'Место';

  @override
  String get autopoolColInventory => 'Инвентарски број';

  @override
  String get autopoolColSerial => 'Серијски број';

  @override
  String get autopoolColDate => 'Датум';

  @override
  String get autopoolAddRow => 'Додај ред';

  @override
  String get autopoolAddRowFull => 'Цео ред (6 поља)';

  @override
  String get autopoolAddRow4 => 'Кратак ред (4 поља)';

  @override
  String get autopoolAddRow2 => 'Кратак ред (2 поља)';

  @override
  String get autopoolMoveRow => 'Премести';

  @override
  String get autopoolDuplicateRow => 'Дуплирај ред';

  @override
  String get autopoolDeleteRow => 'Избриши ред';

  @override
  String get autopoolMarkRow => 'Означи / уклони ознаку';

  @override
  String get autopoolRowColor => 'Боја реда';

  @override
  String get autopoolNoColor => 'Без боје';

  @override
  String get autopoolRenameColumn => 'Преименуј колону';

  @override
  String get autopoolResetColumn => 'Врати на подразумевано';

  @override
  String get autopoolColumnLabel => 'Назив колоне';

  @override
  String get autopoolScan => 'Скенирај';

  @override
  String get autopoolScanTitle => 'Скенирај уређај';

  @override
  String autopoolScanAim(String field) {
    return 'Држите бар-код за „$field“ унутар оквира';
  }

  @override
  String get autopoolScanComplete =>
      'Оба броја су очитана – упишите их дугметом „Преузми“';

  @override
  String get autopoolScanApply => 'Преузми';

  @override
  String get autopoolScanTorch => 'Батеријска лампа';

  @override
  String get autopoolScanNoPermission =>
      'Нема приступа камери. Дозволите га за Notizblock AW у подешавањима Android-а.';

  @override
  String get autopoolScanCameraError => 'Камера није могла да се покрене.';

  @override
  String get autopoolScanPhoto => 'Фотографија';

  @override
  String get autopoolScanGallery => 'Галерија';

  @override
  String get autopoolScanSmallHint =>
      'Мали код? Зумирајте са два прста или додирните „Фотографија“';

  @override
  String get autopoolScanSearching => 'Тражење кодова …';

  @override
  String get autopoolScanNothing =>
      'Код није пронађен. Приђите ближе, додајте светла или држите телефон равније.';

  @override
  String get autopoolScanUnreadable => 'Слику није могуће прочитати.';

  @override
  String get autopoolScanPhotoFailed =>
      'Апликацију камере није могуће отворити.';

  @override
  String autopoolScanChoose(String field) {
    return 'Шта треба да буде у „$field“?';
  }

  @override
  String get autopoolScanWhole => 'цео садржај';

  @override
  String get moveUp => 'Помери нагоре';

  @override
  String get moveDown => 'Помери надоле';

  @override
  String get openLink => 'Отвори линк';

  @override
  String get searchWeb => 'Претражи веб';

  @override
  String get linkOpenFailed => 'Линк није могуће отворити';

  @override
  String get ctxCut => 'Исеци';

  @override
  String get ctxPaste => 'Налепи';

  @override
  String get readOnly => 'Само за читање';

  @override
  String get creator => 'Аутор';

  @override
  String get toolsUsed => 'Коришћени алати';

  @override
  String get aiNotice =>
      'Ова апликација је развијена уз помоћ вештачке интелигенције (Claude Code). Програмски код и текстови су делимично генерисани вештачком интелигенцијом и аутор их је проверио.';

  @override
  String get feedback => 'Повратне информације и питања';

  @override
  String get supportDevelopment => 'Подржи развој';

  @override
  String get supportDevelopmentText =>
      'Notizblock је бесплатан и без огласа. Ако вам се апликација допада, можете подржати даљи развој добровољним износом. Ништа се не откључава – то је само захвалност.';

  @override
  String get supportThanks => 'Хвала вам пуно на подршци!';

  @override
  String get supportPending => 'Плаћање се још обрађује. Хвала!';

  @override
  String get supportUnavailable =>
      'Подршка тренутно није могућа. Покушајте поново касније.';

  @override
  String get supportFailed => 'Плаћање није успело.';

  @override
  String get close => 'Затвори';

  @override
  String get bibleVerse1Ref => 'Колошанима 3,17';

  @override
  String get bibleVerse1Text =>
      'И све што год чините ријечју или дјелом, све чините у име Господа Исуса Христа, захваљујући Богу и Оцу кроз њега.';

  @override
  String get bibleVerse2Ref => 'Јован 14,6';

  @override
  String get bibleVerse2Text =>
      'Рече му Исус: ја сам пут и истина и живот; нико неће доћи к Оцу до кроза ме.';

  @override
  String get printExport => 'Штампај';

  @override
  String get printExportTitle => 'Штампање и извоз';

  @override
  String get printSystem => 'Штампај';

  @override
  String get printSystemSubtitle => 'Системски дијалог (штампач/PDF)';

  @override
  String get exportPdf => 'Сачувај као PDF';

  @override
  String get exportTxt => 'Сачувај као текстуалну датотеку';

  @override
  String get exportWord => 'Сачувај као Word документ';

  @override
  String exportSaved(String file) {
    return 'Сачувано: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Извоз није успео: $error';
  }

  @override
  String get shareImportTitle => 'Преузми текст';

  @override
  String get shareImportNewNote => 'У нову белешку';

  @override
  String get shareImportNewNoteSubtitle => 'Прави нову белешку са текстом';

  @override
  String get shareImportExisting => 'У постојећу белешку';

  @override
  String get shareImportExistingSubtitle => 'Уметни текст у постојећу белешку';

  @override
  String get shareImportChooseNote => 'Изабери белешку';

  @override
  String get shareInsertPositionTitle => 'Где уметнути?';

  @override
  String get shareInsertTop => 'Уметни изнад';

  @override
  String get shareInsertBottom => 'Уметни испод';

  @override
  String shareInsertedSnack(String title) {
    return 'Текст је уметнут у „$title“';
  }

  @override
  String get selectNotes => 'Изабери';

  @override
  String selectedCount(int count) {
    return 'Изабрано: $count';
  }

  @override
  String get selectAllNotes => 'Изабери све';

  @override
  String deleteNotesConfirm(int count) {
    return 'Заиста избрисати изабране белешке ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Премештено белешки: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Архивирано белешки: $count';
  }

  @override
  String get versionHistory => 'Раније верзије';

  @override
  String get versionHistoryHint =>
      'Верзије из историје Google диска (последњих 30 по белешци)';

  @override
  String get versionHistoryEmpty => 'Још нема ранијих верзија';

  @override
  String get versionHistoryFailed => 'Историју није могуће учитати';

  @override
  String get versionDeletedMarker => 'избрисано';

  @override
  String get versionCurrent => 'Тренутно приказано';

  @override
  String get versionDiverged => 'Верзија која одступа';

  @override
  String get versionCommon => 'Последња заједничка верзија';

  @override
  String get versionOnlyHere => 'Само у овој верзији';

  @override
  String get versionOnlyCurrent => 'Само у тренутној белешци';

  @override
  String get versionSameText => 'Исти текст као у тренутној белешци';

  @override
  String get versionRestore => 'Врати';

  @override
  String versionRestoreConfirm(String date) {
    return 'Вратити верзију од $date? Тренутна верзија остаје у историји.';
  }

  @override
  String versionRestored(String date) {
    return 'Верзија од $date је враћена';
  }

  @override
  String conflictDetected(String title) {
    return 'Сукоб: „$title“ је измењена на два уређаја. Проверите ранију верзију.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Сукоб: белешке измењене на два уређаја ($count). Проверите раније верзије.';
  }

  @override
  String get yesterday => 'Јуче';

  @override
  String get pinned => 'Закачено';

  @override
  String get languageSystem => 'Језик уређаја';

  @override
  String get openAsStickyNote => 'Отвори као лепљиву белешку';

  @override
  String get openAsStickyNoteSubtitle => 'Отвара се у засебном прозору';

  @override
  String get syncBusyOtherWindow =>
      'Синхронизација је већ у току у другом прозору';

  @override
  String get syncFolderFailed =>
      'Фасциклу на Google диску није могуће направити';

  @override
  String get syncSignInExpired =>
      'Пријава је истекла – пријавите се поново у подешавањима';

  @override
  String get desktopSection => 'Рачунар';

  @override
  String get textFormatting => 'Форматирање текста';

  @override
  String get textFormattingSubtitle =>
      'Подебљано, курзив, подвучено, боја и величина за означени текст. Преглед на листи, штампање и старије верзије апликације приказују само обичан текст.';

  @override
  String get spellCheck => 'Провери правопис';

  @override
  String get spellCheckSubtitle =>
      'Подвлачи грешке у куцању црвеном таласастом линијом, предлози су у контекстном менију речи. Провера се ради на језику апликације.';

  @override
  String get spellAddToDictionary => 'Додај у речник';

  @override
  String get spellIgnore => 'Занемари';

  @override
  String get spellNoSuggestions => 'Нема предлога';

  @override
  String get spellDeleteRepeated => 'Избриши поновљену реч';

  @override
  String get spellOwnWords => 'Сопствене речи';

  @override
  String get spellOwnWordsSubtitle =>
      'Преглед и уклањање речи додатих у речник';

  @override
  String get spellOwnWordsEmpty => 'Још нема сопствених речи';

  @override
  String get spellOwnWordsSynced =>
      'Синхронизује се са осталим уређајима преко Google Drive-а.';

  @override
  String get formatBold => 'Подебљано';

  @override
  String get formatItalic => 'Курзив';

  @override
  String get formatUnderline => 'Подвучено';

  @override
  String get formatColor => 'Боја текста';

  @override
  String get formatColorAuto => 'Аутоматски';

  @override
  String get formatSizeSmall => 'Мало';

  @override
  String get formatSizeNormal => 'Нормално';

  @override
  String get formatSizeLarge => 'Велико';

  @override
  String get formatSizeHuge => 'Веома велико';

  @override
  String get formatClear => 'Уклони форматирање';

  @override
  String get tabMode => 'Режим картица';

  @override
  String get tabModeSubtitle =>
      'Белешке се отварају једна поред друге као картице у главном прозору. Отворене картице се враћају при следећем покретању.';

  @override
  String get closeTab => 'Затвори картицу';

  @override
  String get closeOtherTabs => 'Затвори остале картице';

  @override
  String get newOrOpenNote => 'Нова белешка или отвори постојећу';

  @override
  String get tabMenuNew => 'Ново';

  @override
  String get tabMenuOpen => 'Отвори';

  @override
  String get fileBackupSection => 'Резервна копија без Google диска';

  @override
  String get fileBackupCreate => 'Сачувај копију у датотеку';

  @override
  String get fileBackupCreateSubtitle =>
      'Све белешке са архивом и фасциклама у једној датотеци, по жељи са лозинком';

  @override
  String get fileBackupRestore => 'Врати из датотеке';

  @override
  String get fileBackupRestoreConfirm =>
      'Белешке које недостају се додају, старије се замењују верзијом из датотеке. Новије белешке остају, ништа се не брише.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Додато: $added, ажурирано: $updated, непромењено: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ова датотека није резервна копија апликације Notizblock или је оштећена';

  @override
  String get fileBackupEncrypt => 'Шифруј лозинком';

  @override
  String get fileBackupPassword => 'Лозинка';

  @override
  String get fileBackupPasswordRepeat => 'Понови лозинку';

  @override
  String get fileBackupPasswordMismatch => 'Лозинке се не поклапају';

  @override
  String get fileBackupPasswordWarning =>
      'Без ове лозинке резервна копија не може да се отвори. Лозинка не може да се врати.';

  @override
  String get fileBackupPasswordWrong =>
      'Погрешна лозинка или оштећена датотека';
}

/// The translations for Serbian, using the Latin script (`sr_Latn`).
class AppLocalizationsSrLatn extends AppLocalizationsSr {
  AppLocalizationsSrLatn() : super('sr_Latn');

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'Nova beleška';

  @override
  String get settings => 'Podešavanja';

  @override
  String get search => 'Pretraga';

  @override
  String get searchHint => 'Pretraži beleške...';

  @override
  String get findPrevious => 'Prethodni rezultat';

  @override
  String get findNext => 'Sledeći rezultat';

  @override
  String get delete => 'Izbriši';

  @override
  String get deleteNote => 'Izbriši belešku';

  @override
  String get deleteNoteConfirm =>
      'Da li zaista želite da izbrišete ovu belešku?';

  @override
  String get save => 'Sačuvaj';

  @override
  String get cancel => 'Otkaži';

  @override
  String get noNotes => 'Nema beleški';

  @override
  String get noNotesHint => 'Dodirnite + za novu belešku';

  @override
  String get noSearchResults => 'Nema rezultata';

  @override
  String get emptyNote => 'Prazna beleška';

  @override
  String get pin => 'Zakači';

  @override
  String get unpin => 'Otkači';

  @override
  String get color => 'Boja';

  @override
  String get archive => 'Arhiviraj';

  @override
  String get titleHint => 'Naslov';

  @override
  String get contentHint => 'Napišite belešku...';

  @override
  String createdAt(String date) {
    return 'Napravljeno: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Izmenjeno: $date';
  }

  @override
  String get language => 'Jezik';

  @override
  String get theme => 'Izgled';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Svetla';

  @override
  String get themeDark => 'Tamna';

  @override
  String get defaultColor => 'Podrazumevana boja';

  @override
  String get googleDrive => 'Google disk';

  @override
  String get signIn => 'Prijavi se';

  @override
  String get signOut => 'Odjavi se';

  @override
  String signedInAs(String email) {
    return 'Prijavljeni ste kao $email';
  }

  @override
  String get sync => 'Sinhronizuj';

  @override
  String get autoSync => 'Automatska sinhronizacija';

  @override
  String lastSync(String date) {
    return 'Poslednja sinhronizacija: $date';
  }

  @override
  String get neverSynced => 'Još nije sinhronizovano';

  @override
  String get syncSuccess => 'Sinhronizacija je uspela';

  @override
  String get syncFailed => 'Sinhronizacija nije uspela';

  @override
  String uploaded(int count) {
    return 'Otpremljeno: $count';
  }

  @override
  String downloaded(int count) {
    return 'Preuzeto: $count';
  }

  @override
  String get createBackup => 'Napravi rezervnu kopiju';

  @override
  String get restoreBackup => 'Vrati rezervnu kopiju';

  @override
  String get restore => 'Vrati';

  @override
  String get restoreConfirm => 'Sve lokalne beleške biće prepisane. Nastaviti?';

  @override
  String get backupSuccess => 'Rezervna kopija je napravljena';

  @override
  String get backupFailed => 'Pravljenje rezervne kopije nije uspelo';

  @override
  String get restoreSuccess => 'Rezervna kopija je vraćena';

  @override
  String get restoreFailed => 'Vraćanje nije uspelo';

  @override
  String get about => 'O aplikaciji';

  @override
  String get version => 'Verzija';

  @override
  String get openInWindow => 'Otvori u novom prozoru';

  @override
  String get pinAsWidget => 'Zakači kao vidžet';

  @override
  String get unpinWidget => 'Otkači vidžet';

  @override
  String get stickyClosesWindow => 'Zatvara ovaj prozor';

  @override
  String get openMainMenu => 'Otvori glavni meni';

  @override
  String get moreOptions => 'Još opcija';

  @override
  String get noteNotFound => 'Beleška nije pronađena';

  @override
  String get stickyNoFoldersYet =>
      'Još nema fascikli. Nove fascikle pravite u glavnom prozoru.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Premešteno u „$folder“';
  }

  @override
  String get chooseColor => 'Izaberi boju';

  @override
  String get syncNow => 'Sinhronizuj sada';

  @override
  String get autostart => 'Pokreni automatski';

  @override
  String get autostartSubtitle =>
      'Automatski otvori vidžete pri pokretanju sistema';

  @override
  String get showMainWindow => 'Otvori glavni prozor pri pokretanju';

  @override
  String get showMainWindowSubtitle =>
      'Podrazumevano se otvaraju samo zakačeni vidžeti';

  @override
  String get fontSize => 'Veličina slova';

  @override
  String get fontSizeSample => 'Primer teksta';

  @override
  String get undo => 'Opozovi';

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
  String get noArchivedNotes => 'Nema arhiviranih beleški';

  @override
  String get noDeletedNotes => 'Nema izbrisanih beleški';

  @override
  String get deletedSignInHint =>
      'Prijavite se na Google disk da biste videli izbrisane beleške';

  @override
  String get deletedLoadFailed => 'Izbrisane beleške nije moguće učitati';

  @override
  String get noteRestored => 'Beleška je vraćena';

  @override
  String deletedOn(String date) {
    return 'Izbrisano: $date';
  }

  @override
  String get deletePermanently => 'Trajno izbriši';

  @override
  String get deletePermanentlyConfirm =>
      'Trajno izbrisati ovu belešku? To se ne može opozvati.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'Šta želite da napravite?';

  @override
  String get noteTypeNote => 'Beleška';

  @override
  String get noteTypeNoteSubtitle => 'Jednostavna tekstualna beleška';

  @override
  String get noteTypeAutopoolSubtitle => 'Tabela (spisak uređaja)';

  @override
  String get noteTypeShoppingSubtitle =>
      'Štikliranje artikala, brojanje količina';

  @override
  String get shoppingList => 'Spisak za kupovinu';

  @override
  String get shoppingItemHint => 'Artikal';

  @override
  String get shoppingAddItem => 'Dodaj artikal';

  @override
  String shoppingCompleted(int count) {
    return 'Gotovo ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Izbriši artikal';

  @override
  String get shoppingSortAZ => 'Poređaj po abecedi (A–Ž)';

  @override
  String get shoppingSortZA => 'Poređaj po abecedi (Ž–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'Preostalo $open/$total';
  }

  @override
  String get allNotes => 'Sve beleške';

  @override
  String get folders => 'Fascikle';

  @override
  String get newFolder => 'Nova fascikla';

  @override
  String get folderName => 'Naziv fascikle';

  @override
  String get renameFolder => 'Preimenuj fasciklu';

  @override
  String get deleteFolder => 'Izbriši fasciklu';

  @override
  String deleteFolderConfirm(String name) {
    return 'Izbrisati fasciklu „$name“? Beleške u njoj ostaju sačuvane i više neće biti ni u jednoj fascikli.';
  }

  @override
  String get moveToFolder => 'Premesti u fasciklu';

  @override
  String get noFolder => 'Bez fascikle';

  @override
  String get addExistingNote => 'Dodaj postojeću belešku';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Dodaj beleške u „$folder“';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Dodato u „$folder“';
  }

  @override
  String get removedFromFolderSnack => 'Uklonjeno iz fascikle';

  @override
  String get noNotesToAdd => 'Nema drugih beleški za dodavanje';

  @override
  String get add => 'Dodaj';

  @override
  String get autopoolColName => 'Naziv';

  @override
  String get autopoolColOfficeVersion => 'Odeljenje i verzija';

  @override
  String get autopoolColLocation => 'Mesto';

  @override
  String get autopoolColInventory => 'Inventarski broj';

  @override
  String get autopoolColSerial => 'Serijski broj';

  @override
  String get autopoolColDate => 'Datum';

  @override
  String get autopoolAddRow => 'Dodaj red';

  @override
  String get autopoolAddRowFull => 'Ceo red (6 polja)';

  @override
  String get autopoolAddRow4 => 'Kratak red (4 polja)';

  @override
  String get autopoolAddRow2 => 'Kratak red (2 polja)';

  @override
  String get autopoolMoveRow => 'Premesti';

  @override
  String get autopoolDuplicateRow => 'Dupliraj red';

  @override
  String get autopoolDeleteRow => 'Izbriši red';

  @override
  String get autopoolMarkRow => 'Označi / ukloni oznaku';

  @override
  String get autopoolRowColor => 'Boja reda';

  @override
  String get autopoolNoColor => 'Bez boje';

  @override
  String get autopoolRenameColumn => 'Preimenuj kolonu';

  @override
  String get autopoolResetColumn => 'Vrati na podrazumevano';

  @override
  String get autopoolColumnLabel => 'Naziv kolone';

  @override
  String get autopoolScan => 'Skeniraj';

  @override
  String get autopoolScanTitle => 'Skeniraj uređaj';

  @override
  String autopoolScanAim(String field) {
    return 'Držite bar-kod za „$field“ unutar okvira';
  }

  @override
  String get autopoolScanComplete =>
      'Oba broja su očitana – upišite ih dugmetom „Preuzmi“';

  @override
  String get autopoolScanApply => 'Preuzmi';

  @override
  String get autopoolScanTorch => 'Baterijska lampa';

  @override
  String get autopoolScanNoPermission =>
      'Nema pristupa kameri. Dozvolite ga za Notizblock AW u podešavanjima Android-a.';

  @override
  String get autopoolScanCameraError => 'Kamera nije mogla da se pokrene.';

  @override
  String get autopoolScanPhoto => 'Fotografija';

  @override
  String get autopoolScanGallery => 'Galerija';

  @override
  String get autopoolScanSmallHint =>
      'Mali kod? Zumirajte sa dva prsta ili dodirnite „Fotografija“';

  @override
  String get autopoolScanSearching => 'Traženje kodova …';

  @override
  String get autopoolScanNothing =>
      'Kod nije pronađen. Priđite bliže, dodajte svetla ili držite telefon ravnije.';

  @override
  String get autopoolScanUnreadable => 'Sliku nije moguće pročitati.';

  @override
  String get autopoolScanPhotoFailed =>
      'Aplikaciju kamere nije moguće otvoriti.';

  @override
  String autopoolScanChoose(String field) {
    return 'Šta treba da bude u „$field“?';
  }

  @override
  String get autopoolScanWhole => 'ceo sadržaj';

  @override
  String get moveUp => 'Pomeri nagore';

  @override
  String get moveDown => 'Pomeri nadole';

  @override
  String get openLink => 'Otvori link';

  @override
  String get searchWeb => 'Pretraži veb';

  @override
  String get linkOpenFailed => 'Link nije moguće otvoriti';

  @override
  String get ctxCut => 'Iseci';

  @override
  String get ctxPaste => 'Nalepi';

  @override
  String get readOnly => 'Samo za čitanje';

  @override
  String get creator => 'Autor';

  @override
  String get toolsUsed => 'Korišćeni alati';

  @override
  String get aiNotice =>
      'Ova aplikacija je razvijena uz pomoć veštačke inteligencije (Claude Code). Programski kod i tekstovi su delimično generisani veštačkom inteligencijom i autor ih je proverio.';

  @override
  String get feedback => 'Povratne informacije i pitanja';

  @override
  String get supportDevelopment => 'Podrži razvoj';

  @override
  String get supportDevelopmentText =>
      'Notizblock je besplatan i bez oglasa. Ako vam se aplikacija dopada, možete podržati dalji razvoj dobrovoljnim iznosom. Ništa se ne otključava – to je samo zahvalnost.';

  @override
  String get supportThanks => 'Hvala vam puno na podršci!';

  @override
  String get supportPending => 'Plaćanje se još obrađuje. Hvala!';

  @override
  String get supportUnavailable =>
      'Podrška trenutno nije moguća. Pokušajte ponovo kasnije.';

  @override
  String get supportFailed => 'Plaćanje nije uspelo.';

  @override
  String get close => 'Zatvori';

  @override
  String get bibleVerse1Ref => 'Kološanima 3,17';

  @override
  String get bibleVerse1Text =>
      'I sve što god činite riječju ili djelom, sve činite u ime Gospoda Isusa Hrista, zahvaljujući Bogu i Ocu kroz njega.';

  @override
  String get bibleVerse2Ref => 'Jovan 14,6';

  @override
  String get bibleVerse2Text =>
      'Reče mu Isus: ja sam put i istina i život; niko neće doći k Ocu do kroza me.';

  @override
  String get printExport => 'Štampaj';

  @override
  String get printExportTitle => 'Štampanje i izvoz';

  @override
  String get printSystem => 'Štampaj';

  @override
  String get printSystemSubtitle => 'Sistemski dijalog (štampač/PDF)';

  @override
  String get exportPdf => 'Sačuvaj kao PDF';

  @override
  String get exportTxt => 'Sačuvaj kao tekstualnu datoteku';

  @override
  String get exportWord => 'Sačuvaj kao Word dokument';

  @override
  String exportSaved(String file) {
    return 'Sačuvano: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Izvoz nije uspeo: $error';
  }

  @override
  String get shareImportTitle => 'Preuzmi tekst';

  @override
  String get shareImportNewNote => 'U novu belešku';

  @override
  String get shareImportNewNoteSubtitle => 'Pravi novu belešku sa tekstom';

  @override
  String get shareImportExisting => 'U postojeću belešku';

  @override
  String get shareImportExistingSubtitle => 'Umetni tekst u postojeću belešku';

  @override
  String get shareImportChooseNote => 'Izaberi belešku';

  @override
  String get shareInsertPositionTitle => 'Gde umetnuti?';

  @override
  String get shareInsertTop => 'Umetni iznad';

  @override
  String get shareInsertBottom => 'Umetni ispod';

  @override
  String shareInsertedSnack(String title) {
    return 'Tekst je umetnut u „$title“';
  }

  @override
  String get selectNotes => 'Izaberi';

  @override
  String selectedCount(int count) {
    return 'Izabrano: $count';
  }

  @override
  String get selectAllNotes => 'Izaberi sve';

  @override
  String deleteNotesConfirm(int count) {
    return 'Zaista izbrisati izabrane beleške ($count)?';
  }

  @override
  String notesMovedSnack(int count) {
    return 'Premešteno beleški: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'Arhivirano beleški: $count';
  }

  @override
  String get versionHistory => 'Ranije verzije';

  @override
  String get versionHistoryHint =>
      'Verzije iz istorije Google diska (poslednjih 30 po belešci)';

  @override
  String get versionHistoryEmpty => 'Još nema ranijih verzija';

  @override
  String get versionHistoryFailed => 'Istoriju nije moguće učitati';

  @override
  String get versionDeletedMarker => 'izbrisano';

  @override
  String get versionCurrent => 'Trenutno prikazano';

  @override
  String get versionDiverged => 'Verzija koja odstupa';

  @override
  String get versionCommon => 'Poslednja zajednička verzija';

  @override
  String get versionOnlyHere => 'Samo u ovoj verziji';

  @override
  String get versionOnlyCurrent => 'Samo u trenutnoj belešci';

  @override
  String get versionSameText => 'Isti tekst kao u trenutnoj belešci';

  @override
  String get versionRestore => 'Vrati';

  @override
  String versionRestoreConfirm(String date) {
    return 'Vratiti verziju od $date? Trenutna verzija ostaje u istoriji.';
  }

  @override
  String versionRestored(String date) {
    return 'Verzija od $date je vraćena';
  }

  @override
  String conflictDetected(String title) {
    return 'Sukob: „$title“ je izmenjena na dva uređaja. Proverite raniju verziju.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Sukob: beleške izmenjene na dva uređaja ($count). Proverite ranije verzije.';
  }

  @override
  String get yesterday => 'Juče';

  @override
  String get pinned => 'Zakačeno';

  @override
  String get languageSystem => 'Jezik uređaja';

  @override
  String get openAsStickyNote => 'Otvori kao lepljivu belešku';

  @override
  String get openAsStickyNoteSubtitle => 'Otvara se u zasebnom prozoru';

  @override
  String get syncBusyOtherWindow =>
      'Sinhronizacija je već u toku u drugom prozoru';

  @override
  String get syncFolderFailed =>
      'Fasciklu na Google disku nije moguće napraviti';

  @override
  String get syncSignInExpired =>
      'Prijava je istekla – prijavite se ponovo u podešavanjima';

  @override
  String get desktopSection => 'Računar';

  @override
  String get textFormatting => 'Formatiranje teksta';

  @override
  String get textFormattingSubtitle =>
      'Podebljano, kurziv, podvučeno, boja i veličina za označeni tekst. Pregled na listi, štampanje i starije verzije aplikacije prikazuju samo običan tekst.';

  @override
  String get spellCheck => 'Proveri pravopis';

  @override
  String get spellCheckSubtitle =>
      'Podvlači greške u kucanju crvenom talasastom linijom, predlozi su u kontekstnom meniju reči. Provera se radi na jeziku aplikacije.';

  @override
  String get spellAddToDictionary => 'Dodaj u rečnik';

  @override
  String get spellIgnore => 'Zanemari';

  @override
  String get spellNoSuggestions => 'Nema predloga';

  @override
  String get spellDeleteRepeated => 'Izbriši ponovljenu reč';

  @override
  String get spellOwnWords => 'Sopstvene reči';

  @override
  String get spellOwnWordsSubtitle =>
      'Pregled i uklanjanje reči dodatih u rečnik';

  @override
  String get spellOwnWordsEmpty => 'Još nema sopstvenih reči';

  @override
  String get spellOwnWordsSynced =>
      'Sinhronizuje se sa ostalim uređajima preko Google Drive-a.';

  @override
  String get formatBold => 'Podebljano';

  @override
  String get formatItalic => 'Kurziv';

  @override
  String get formatUnderline => 'Podvučeno';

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
  String get formatSizeHuge => 'Veoma veliko';

  @override
  String get formatClear => 'Ukloni formatiranje';

  @override
  String get tabMode => 'Režim kartica';

  @override
  String get tabModeSubtitle =>
      'Beleške se otvaraju jedna pored druge kao kartice u glavnom prozoru. Otvorene kartice se vraćaju pri sledećem pokretanju.';

  @override
  String get closeTab => 'Zatvori karticu';

  @override
  String get closeOtherTabs => 'Zatvori ostale kartice';

  @override
  String get newOrOpenNote => 'Nova beleška ili otvori postojeću';

  @override
  String get tabMenuNew => 'Novo';

  @override
  String get tabMenuOpen => 'Otvori';

  @override
  String get fileBackupSection => 'Rezervna kopija bez Google diska';

  @override
  String get fileBackupCreate => 'Sačuvaj kopiju u datoteku';

  @override
  String get fileBackupCreateSubtitle =>
      'Sve beleške sa arhivom i fasciklama u jednoj datoteci, po želji sa lozinkom';

  @override
  String get fileBackupRestore => 'Vrati iz datoteke';

  @override
  String get fileBackupRestoreConfirm =>
      'Beleške koje nedostaju se dodaju, starije se zamenjuju verzijom iz datoteke. Novije beleške ostaju, ništa se ne briše.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Dodato: $added, ažurirano: $updated, nepromenjeno: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'Ova datoteka nije rezervna kopija aplikacije Notizblock ili je oštećena';

  @override
  String get fileBackupEncrypt => 'Šifruj lozinkom';

  @override
  String get fileBackupPassword => 'Lozinka';

  @override
  String get fileBackupPasswordRepeat => 'Ponovi lozinku';

  @override
  String get fileBackupPasswordMismatch => 'Lozinke se ne poklapaju';

  @override
  String get fileBackupPasswordWarning =>
      'Bez ove lozinke rezervna kopija ne može da se otvori. Lozinka ne može da se vrati.';

  @override
  String get fileBackupPasswordWrong =>
      'Pogrešna lozinka ili oštećena datoteka';
}
