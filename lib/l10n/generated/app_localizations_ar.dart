// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'ملاحظة جديدة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get search => 'بحث';

  @override
  String get searchHint => 'البحث في الملاحظات...';

  @override
  String get findPrevious => 'النتيجة السابقة';

  @override
  String get findNext => 'النتيجة التالية';

  @override
  String get delete => 'حذف';

  @override
  String get deleteNote => 'حذف الملاحظة';

  @override
  String get deleteNoteConfirm => 'هل تريد حقًا حذف هذه الملاحظة؟';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get noNotes => 'لا توجد ملاحظات';

  @override
  String get noNotesHint => 'اضغط على + لإنشاء ملاحظة جديدة';

  @override
  String get noSearchResults => 'لا توجد نتائج';

  @override
  String get emptyNote => 'ملاحظة فارغة';

  @override
  String get pin => 'تثبيت';

  @override
  String get unpin => 'إلغاء التثبيت';

  @override
  String get color => 'اللون';

  @override
  String get archive => 'أرشفة';

  @override
  String get titleHint => 'العنوان';

  @override
  String get contentHint => 'اكتب ملاحظة...';

  @override
  String createdAt(String date) {
    return 'أُنشئت: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'عُدّلت: $date';
  }

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get defaultColor => 'اللون الافتراضي';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String signedInAs(String email) {
    return 'تم تسجيل الدخول باسم $email';
  }

  @override
  String get sync => 'مزامنة';

  @override
  String get autoSync => 'مزامنة تلقائية';

  @override
  String lastSync(String date) {
    return 'آخر مزامنة: $date';
  }

  @override
  String get neverSynced => 'لم تتم المزامنة بعد';

  @override
  String get syncSuccess => 'تمت المزامنة بنجاح';

  @override
  String get syncFailed => 'فشلت المزامنة';

  @override
  String uploaded(int count) {
    return 'تم الرفع: $count';
  }

  @override
  String downloaded(int count) {
    return 'تم التنزيل: $count';
  }

  @override
  String get createBackup => 'إنشاء نسخة احتياطية';

  @override
  String get restoreBackup => 'استعادة النسخة الاحتياطية';

  @override
  String get restore => 'استعادة';

  @override
  String get restoreConfirm =>
      'سيتم استبدال جميع الملاحظات المحلية. هل تريد المتابعة؟';

  @override
  String get backupSuccess => 'تم إنشاء النسخة الاحتياطية بنجاح';

  @override
  String get backupFailed => 'فشل إنشاء النسخة الاحتياطية';

  @override
  String get restoreSuccess => 'تمت استعادة النسخة الاحتياطية بنجاح';

  @override
  String get restoreFailed => 'فشلت الاستعادة';

  @override
  String get about => 'حول';

  @override
  String get version => 'الإصدار';

  @override
  String get openInWindow => 'فتح في نافذة جديدة';

  @override
  String get pinAsWidget => 'تثبيت كأداة';

  @override
  String get unpinWidget => 'إلغاء تثبيت الأداة';

  @override
  String get stickyClosesWindow => 'يغلق هذه النافذة';

  @override
  String get openMainMenu => 'فتح القائمة الرئيسية';

  @override
  String get moreOptions => 'مزيد من الخيارات';

  @override
  String get noteNotFound => 'لم يتم العثور على الملاحظة';

  @override
  String get stickyNoFoldersYet =>
      'لا توجد مجلدات بعد. يمكنك إنشاء مجلدات جديدة في النافذة الرئيسية.';

  @override
  String movedToFolderSnack(String folder) {
    return 'نُقلت إلى «$folder»';
  }

  @override
  String get chooseColor => 'اختيار اللون';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get autostart => 'تشغيل تلقائي';

  @override
  String get autostartSubtitle => 'فتح الأدوات تلقائيًا عند بدء تشغيل النظام';

  @override
  String get showMainWindow => 'فتح النافذة الرئيسية عند البدء';

  @override
  String get showMainWindowSubtitle => 'افتراضيًا تُفتح الأدوات المثبتة فقط';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get fontSizeSample => 'نص تجريبي';

  @override
  String get undo => 'تراجع';

  @override
  String get redo => 'إعادة';

  @override
  String get notSignedIn => 'لم يتم تسجيل الدخول إلى Google Drive';

  @override
  String get archiveAndRestore => 'الأرشيف والاستعادة';

  @override
  String get archivedTab => 'المؤرشفة';

  @override
  String get deletedTab => 'المحذوفة';

  @override
  String get noArchivedNotes => 'لا توجد ملاحظات مؤرشفة';

  @override
  String get noDeletedNotes => 'لا توجد ملاحظات محذوفة';

  @override
  String get deletedSignInHint =>
      'سجّل الدخول إلى Google Drive لعرض الملاحظات المحذوفة';

  @override
  String get deletedLoadFailed => 'تعذّر تحميل الملاحظات المحذوفة';

  @override
  String get noteRestored => 'تمت استعادة الملاحظة';

  @override
  String deletedOn(String date) {
    return 'حُذفت: $date';
  }

  @override
  String get deletePermanently => 'حذف نهائي';

  @override
  String get deletePermanentlyConfirm =>
      'هل تريد حذف هذه الملاحظة نهائيًا؟ لا يمكن التراجع عن ذلك.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'ماذا تريد أن تنشئ؟';

  @override
  String get noteTypeNote => 'ملاحظة';

  @override
  String get noteTypeNoteSubtitle => 'ملاحظة نصية بسيطة';

  @override
  String get noteTypeAutopoolSubtitle => 'جدول (قائمة الأجهزة)';

  @override
  String get noteTypeShoppingSubtitle => 'تأشير العناصر وعدّ الكميات';

  @override
  String get shoppingList => 'قائمة التسوق';

  @override
  String get shoppingItemHint => 'عنصر';

  @override
  String get shoppingAddItem => 'إضافة عنصر';

  @override
  String shoppingCompleted(int count) {
    return 'مكتمل ($count)';
  }

  @override
  String get shoppingDeleteItem => 'حذف العنصر';

  @override
  String get shoppingSortAZ => 'ترتيب أبجدي (أ–ي)';

  @override
  String get shoppingSortZA => 'ترتيب أبجدي (ي–أ)';

  @override
  String shoppingOpenCount(int open, int total) {
    return 'المتبقي $open/$total';
  }

  @override
  String get allNotes => 'كل الملاحظات';

  @override
  String get folders => 'المجلدات';

  @override
  String get newFolder => 'مجلد جديد';

  @override
  String get folderName => 'اسم المجلد';

  @override
  String get renameFolder => 'إعادة تسمية المجلد';

  @override
  String get deleteFolder => 'حذف المجلد';

  @override
  String deleteFolderConfirm(String name) {
    return 'هل تريد حذف المجلد «$name»؟ تبقى الملاحظات التي بداخله محفوظة ولن تكون بعدها في أي مجلد.';
  }

  @override
  String get moveToFolder => 'نقل إلى مجلد';

  @override
  String get noFolder => 'بلا مجلد';

  @override
  String get addExistingNote => 'إضافة ملاحظة موجودة';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'إضافة ملاحظات إلى «$folder»';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'أُضيفت إلى «$folder»';
  }

  @override
  String get removedFromFolderSnack => 'أُزيلت من المجلد';

  @override
  String get noNotesToAdd => 'لا توجد ملاحظات أخرى لإضافتها';

  @override
  String get add => 'إضافة';

  @override
  String get autopoolColName => 'التسمية';

  @override
  String get autopoolColOfficeVersion => 'القسم والإصدار';

  @override
  String get autopoolColLocation => 'المكان';

  @override
  String get autopoolColInventory => 'رقم الجرد';

  @override
  String get autopoolColSerial => 'الرقم التسلسلي';

  @override
  String get autopoolColDate => 'التاريخ';

  @override
  String get autopoolAddRow => 'إضافة صف';

  @override
  String get autopoolAddRowFull => 'صف كامل (6 حقول)';

  @override
  String get autopoolAddRow4 => 'صف قصير (4 حقول)';

  @override
  String get autopoolAddRow2 => 'صف قصير (حقلان)';

  @override
  String get autopoolMoveRow => 'نقل';

  @override
  String get autopoolDuplicateRow => 'تكرار الصف';

  @override
  String get autopoolDeleteRow => 'حذف الصف';

  @override
  String get autopoolMarkRow => 'تمييز / إلغاء التمييز';

  @override
  String get autopoolRowColor => 'لون الصف';

  @override
  String get autopoolNoColor => 'بلا لون';

  @override
  String get autopoolRenameColumn => 'إعادة تسمية العمود';

  @override
  String get autopoolResetColumn => 'إعادة إلى الافتراضي';

  @override
  String get autopoolColumnLabel => 'اسم العمود';

  @override
  String get autopoolScan => 'مسح';

  @override
  String get autopoolScanTitle => 'مسح جهاز';

  @override
  String autopoolScanAim(String field) {
    return 'ضع الرمز الشريطي لـ «$field» داخل الإطار';
  }

  @override
  String get autopoolScanComplete =>
      'تمت قراءة الرقمين – اضغط «اعتماد» لإدخالهما';

  @override
  String get autopoolScanApply => 'اعتماد';

  @override
  String get autopoolScanTorch => 'المصباح';

  @override
  String get autopoolScanNoPermission =>
      'لا يوجد إذن بالوصول إلى الكاميرا. يرجى السماح به لتطبيق Notizblock AW في إعدادات Android.';

  @override
  String get autopoolScanCameraError => 'تعذّر تشغيل الكاميرا.';

  @override
  String get autopoolScanPhoto => 'صورة';

  @override
  String get autopoolScanGallery => 'المعرض';

  @override
  String get autopoolScanSmallHint => 'رمز صغير؟ كبّر بإصبعين أو اضغط «صورة»';

  @override
  String get autopoolScanSearching => 'جارٍ البحث عن رموز …';

  @override
  String get autopoolScanNothing =>
      'لم يُعثر على رمز. اقترب أكثر أو زِد الإضاءة أو أمسك الهاتف بشكل أكثر استقامة.';

  @override
  String get autopoolScanUnreadable => 'تعذّرت قراءة الصورة.';

  @override
  String get autopoolScanPhotoFailed => 'تعذّر فتح تطبيق الكاميرا.';

  @override
  String autopoolScanChoose(String field) {
    return 'ما الذي يوضع في «$field»؟';
  }

  @override
  String get autopoolScanWhole => 'المحتوى بالكامل';

  @override
  String get moveUp => 'نقل لأعلى';

  @override
  String get moveDown => 'نقل لأسفل';

  @override
  String get openLink => 'فتح الرابط';

  @override
  String get searchWeb => 'البحث في الويب';

  @override
  String get linkOpenFailed => 'تعذّر فتح الرابط';

  @override
  String get ctxCut => 'قص';

  @override
  String get ctxPaste => 'لصق';

  @override
  String get readOnly => 'للقراءة فقط';

  @override
  String get creator => 'المطوّر';

  @override
  String get toolsUsed => 'الأدوات المستخدمة';

  @override
  String get aiNotice =>
      'طُوّر هذا التطبيق بمساعدة الذكاء الاصطناعي (Claude Code). أجزاء من الشيفرة والنصوص من إنتاج الذكاء الاصطناعي وقد راجعها المطوّر.';

  @override
  String get feedback => 'الملاحظات والأسئلة';

  @override
  String get supportDevelopment => 'دعم التطوير';

  @override
  String get supportDevelopmentText =>
      'Notizblock مجاني وخالٍ من الإعلانات. إذا أعجبك التطبيق، يمكنك دعم تطويره بمبلغ طوعي. لا يتم فتح أي ميزة – إنه مجرد شكر.';

  @override
  String get supportThanks => 'شكرًا جزيلًا على دعمك!';

  @override
  String get supportPending => 'لا تزال الدفعة قيد المعالجة. شكرًا لك!';

  @override
  String get supportUnavailable =>
      'الدعم غير ممكن حاليًا. يرجى المحاولة لاحقًا.';

  @override
  String get supportFailed => 'لم تتم عملية الدفع.';

  @override
  String get close => 'إغلاق';

  @override
  String get bibleVerse1Ref => 'كولوسي 3: 17';

  @override
  String get bibleVerse1Text =>
      'وكل ما عملتم بقول أو فعل، فاعملوا الكل باسم الرب يسوع، شاكرين الله والآب به.';

  @override
  String get bibleVerse2Ref => 'يوحنا 14: 6';

  @override
  String get bibleVerse2Text =>
      'قال له يسوع: «أنا هو الطريق والحق والحياة. ليس أحد يأتي إلى الآب إلا بي».';

  @override
  String get printExport => 'طباعة';

  @override
  String get printExportTitle => 'الطباعة والتصدير';

  @override
  String get printSystem => 'طباعة';

  @override
  String get printSystemSubtitle => 'مربع حوار النظام (طابعة/PDF)';

  @override
  String get exportPdf => 'حفظ كملف PDF';

  @override
  String get exportTxt => 'حفظ كملف نصي';

  @override
  String get exportWord => 'حفظ كمستند Word';

  @override
  String exportSaved(String file) {
    return 'تم الحفظ: $file';
  }

  @override
  String exportFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String get shareImportTitle => 'استلام النص';

  @override
  String get shareImportNewNote => 'في ملاحظة جديدة';

  @override
  String get shareImportNewNoteSubtitle => 'ينشئ ملاحظة جديدة بالنص';

  @override
  String get shareImportExisting => 'في ملاحظة موجودة';

  @override
  String get shareImportExistingSubtitle => 'إدراج النص في ملاحظة موجودة';

  @override
  String get shareImportChooseNote => 'اختيار ملاحظة';

  @override
  String get shareInsertPositionTitle => 'أين يُدرج؟';

  @override
  String get shareInsertTop => 'إدراج في الأعلى';

  @override
  String get shareInsertBottom => 'إدراج في الأسفل';

  @override
  String shareInsertedSnack(String title) {
    return 'أُدرج النص في «$title»';
  }

  @override
  String get selectNotes => 'تحديد';

  @override
  String selectedCount(int count) {
    return 'المحدد: $count';
  }

  @override
  String get selectAllNotes => 'تحديد الكل';

  @override
  String deleteNotesConfirm(int count) {
    return 'هل تريد حقًا حذف الملاحظات المحددة ($count)؟';
  }

  @override
  String notesMovedSnack(int count) {
    return 'الملاحظات المنقولة: $count';
  }

  @override
  String notesArchivedSnack(int count) {
    return 'الملاحظات المؤرشفة: $count';
  }

  @override
  String get versionHistory => 'الإصدارات السابقة';

  @override
  String get versionHistoryHint =>
      'إصدارات من سجل Google Drive (أحدث 30 لكل ملاحظة)';

  @override
  String get versionHistoryEmpty => 'لا توجد إصدارات سابقة بعد';

  @override
  String get versionHistoryFailed => 'تعذّر تحميل السجل';

  @override
  String get versionDeletedMarker => 'محذوفة';

  @override
  String get versionCurrent => 'المعروض حاليًا';

  @override
  String get versionDiverged => 'إصدار مختلف';

  @override
  String get versionCommon => 'آخر إصدار مشترك';

  @override
  String get versionOnlyHere => 'في هذا الإصدار فقط';

  @override
  String get versionOnlyCurrent => 'في الملاحظة الحالية فقط';

  @override
  String get versionSameText => 'النص نفسه كما في الملاحظة الحالية';

  @override
  String get versionRestore => 'استعادة';

  @override
  String versionRestoreConfirm(String date) {
    return 'هل تريد استعادة الإصدار من $date؟ يبقى الإصدار الحالي في السجل.';
  }

  @override
  String versionRestored(String date) {
    return 'تمت استعادة الإصدار من $date';
  }

  @override
  String conflictDetected(String title) {
    return 'تعارض: عُدّلت «$title» على جهازين. يرجى التحقق من الإصدار السابق.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'تعارض: ملاحظات عُدّلت على جهازين: $count. يرجى التحقق من الإصدارات السابقة.';
  }

  @override
  String get yesterday => 'أمس';

  @override
  String get pinned => 'المثبتة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get openAsStickyNote => 'فتح كملاحظة لاصقة';

  @override
  String get openAsStickyNoteSubtitle => 'تُفتح في نافذة مستقلة';

  @override
  String get syncBusyOtherWindow => 'تجري مزامنة بالفعل في نافذة أخرى';

  @override
  String get syncFolderFailed => 'تعذّر إنشاء المجلد في Google Drive';

  @override
  String get syncSignInExpired =>
      'انتهت صلاحية تسجيل الدخول – يرجى تسجيل الدخول مجددًا من الإعدادات';

  @override
  String get desktopSection => 'الحاسوب';

  @override
  String get textFormatting => 'تنسيق النص';

  @override
  String get textFormattingSubtitle =>
      'غامق ومائل وتسطير ولون وحجم للنص المحدد. المعاينة في القائمة والطباعة والإصدارات الأقدم من التطبيق تعرض النص العادي فقط.';

  @override
  String get spellCheck => 'التدقيق الإملائي';

  @override
  String get spellCheckSubtitle =>
      'يضع خطًا أحمر متموجًا تحت الأخطاء الإملائية، والاقتراحات في قائمة السياق الخاصة بالكلمة. يتم التدقيق بلغة التطبيق.';

  @override
  String get spellAddToDictionary => 'إضافة إلى القاموس';

  @override
  String get spellIgnore => 'تجاهل';

  @override
  String get spellNoSuggestions => 'لا توجد اقتراحات';

  @override
  String get spellDeleteRepeated => 'حذف الكلمة المكررة';

  @override
  String get spellOwnWords => 'كلماتك';

  @override
  String get spellOwnWordsSubtitle =>
      'عرض الكلمات المضافة إلى القاموس وإزالتها';

  @override
  String get spellOwnWordsEmpty => 'لا توجد كلمات مضافة بعد';

  @override
  String get spellOwnWordsSynced =>
      'تتم المزامنة مع أجهزتك الأخرى عبر Google Drive.';

  @override
  String get formatBold => 'غامق';

  @override
  String get formatItalic => 'مائل';

  @override
  String get formatUnderline => 'تسطير';

  @override
  String get formatColor => 'لون النص';

  @override
  String get formatColorAuto => 'تلقائي';

  @override
  String get formatSizeSmall => 'صغير';

  @override
  String get formatSizeNormal => 'عادي';

  @override
  String get formatSizeLarge => 'كبير';

  @override
  String get formatSizeHuge => 'كبير جدًا';

  @override
  String get formatClear => 'مسح التنسيق';

  @override
  String get tabMode => 'وضع علامات التبويب';

  @override
  String get tabModeSubtitle =>
      'تُفتح الملاحظات جنبًا إلى جنب كعلامات تبويب في النافذة الرئيسية. تُستعاد علامات التبويب المفتوحة عند التشغيل التالي.';

  @override
  String get closeTab => 'إغلاق علامة التبويب';

  @override
  String get closeOtherTabs => 'إغلاق علامات التبويب الأخرى';

  @override
  String get newOrOpenNote => 'ملاحظة جديدة أو فتح ملاحظة موجودة';

  @override
  String get tabMenuNew => 'جديد';

  @override
  String get tabMenuOpen => 'فتح';

  @override
  String get fileBackupSection => 'نسخة احتياطية بدون Google Drive';

  @override
  String get fileBackupCreate => 'نسخ احتياطي إلى ملف';

  @override
  String get fileBackupCreateSubtitle =>
      'جميع الملاحظات مع الأرشيف والمجلدات في ملف واحد، مع كلمة مرور إن أردت';

  @override
  String get fileBackupRestore => 'استعادة من ملف';

  @override
  String get fileBackupRestoreConfirm =>
      'تُضاف الملاحظات الناقصة وتُستبدل الأقدم بنسخة الملف. تبقى الملاحظات الأحدث ولا يُحذف شيء.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'أُضيفت: $added، حُدّثت: $updated، دون تغيير: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'هذا الملف ليس نسخة احتياطية من Notizblock أو أنه تالف';

  @override
  String get fileBackupEncrypt => 'التشفير بكلمة مرور';

  @override
  String get fileBackupPassword => 'كلمة المرور';

  @override
  String get fileBackupPasswordRepeat => 'تكرار كلمة المرور';

  @override
  String get fileBackupPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get fileBackupPasswordWarning =>
      'لا يمكن فتح النسخة الاحتياطية بدون كلمة المرور هذه، ولا يمكن إعادة تعيينها.';

  @override
  String get fileBackupPasswordWrong => 'كلمة مرور خاطئة أو ملف تالف';
}
