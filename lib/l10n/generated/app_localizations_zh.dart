// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => '新建笔记';

  @override
  String get settings => '设置';

  @override
  String get search => '搜索';

  @override
  String get searchHint => '搜索笔记…';

  @override
  String get findPrevious => '上一个匹配项';

  @override
  String get findNext => '下一个匹配项';

  @override
  String get delete => '删除';

  @override
  String get deleteNote => '删除笔记';

  @override
  String get deleteNoteConfirm => '确定要删除这条笔记吗？';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get noNotes => '暂无笔记';

  @override
  String get noNotesHint => '点按 + 新建笔记';

  @override
  String get noSearchResults => '没有结果';

  @override
  String get emptyNote => '空笔记';

  @override
  String get pin => '置顶';

  @override
  String get unpin => '取消置顶';

  @override
  String get color => '颜色';

  @override
  String get archive => '归档';

  @override
  String get titleHint => '标题';

  @override
  String get contentHint => '写点什么…';

  @override
  String createdAt(String date) {
    return '创建时间：$date';
  }

  @override
  String modifiedAt(String date) {
    return '修改时间：$date';
  }

  @override
  String get language => '语言';

  @override
  String get theme => '主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get defaultColor => '默认颜色';

  @override
  String get googleDrive => 'Google 云端硬盘';

  @override
  String get signIn => '登录';

  @override
  String get signOut => '退出登录';

  @override
  String signedInAs(String email) {
    return '已登录：$email';
  }

  @override
  String get sync => '同步';

  @override
  String get autoSync => '自动同步';

  @override
  String lastSync(String date) {
    return '上次同步：$date';
  }

  @override
  String get neverSynced => '尚未同步';

  @override
  String get syncSuccess => '同步完成';

  @override
  String get syncFailed => '同步失败';

  @override
  String uploaded(int count) {
    return '已上传 $count 条';
  }

  @override
  String downloaded(int count) {
    return '已下载 $count 条';
  }

  @override
  String get createBackup => '创建备份';

  @override
  String get restoreBackup => '恢复备份';

  @override
  String get restore => '恢复';

  @override
  String get restoreConfirm => '本地所有笔记将被覆盖，要继续吗？';

  @override
  String get backupSuccess => '备份已创建';

  @override
  String get backupFailed => '备份失败';

  @override
  String get restoreSuccess => '备份已恢复';

  @override
  String get restoreFailed => '恢复失败';

  @override
  String get about => '关于';

  @override
  String get version => '版本';

  @override
  String get openInWindow => '在新窗口中打开';

  @override
  String get pinAsWidget => '固定为小组件';

  @override
  String get unpinWidget => '取消固定小组件';

  @override
  String get stickyClosesWindow => '关闭此窗口';

  @override
  String get openMainMenu => '打开主菜单';

  @override
  String get moreOptions => '更多选项';

  @override
  String get noteNotFound => '未找到笔记';

  @override
  String get stickyNoFoldersYet => '还没有文件夹。可以在主窗口中新建文件夹。';

  @override
  String movedToFolderSnack(String folder) {
    return '已移至“$folder”';
  }

  @override
  String get chooseColor => '选择颜色';

  @override
  String get syncNow => '立即同步';

  @override
  String get autostart => '自动启动';

  @override
  String get autostartSubtitle => '系统启动时打开小组件';

  @override
  String get showMainWindow => '启动时打开主窗口';

  @override
  String get showMainWindowSubtitle => '默认只打开已固定的小组件';

  @override
  String get fontSize => '字号';

  @override
  String get fontSizeSample => '示例文字';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get notSignedIn => '尚未登录 Google 云端硬盘';

  @override
  String get archiveAndRestore => '归档与恢复';

  @override
  String get archivedTab => '已归档';

  @override
  String get deletedTab => '已删除';

  @override
  String get noArchivedNotes => '没有已归档的笔记';

  @override
  String get noDeletedNotes => '没有已删除的笔记';

  @override
  String get deletedSignInHint => '登录 Google 云端硬盘后可查看已删除的笔记';

  @override
  String get deletedLoadFailed => '无法加载已删除的笔记';

  @override
  String get noteRestored => '笔记已恢复';

  @override
  String deletedOn(String date) {
    return '删除时间：$date';
  }

  @override
  String get deletePermanently => '永久删除';

  @override
  String get deletePermanentlyConfirm => '永久删除这条笔记？此操作无法撤销。';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => '要创建什么？';

  @override
  String get noteTypeNote => '笔记';

  @override
  String get noteTypeNoteSubtitle => '简单的文字笔记';

  @override
  String get noteTypeAutopoolSubtitle => '表格（设备清单）';

  @override
  String get noteTypeShoppingSubtitle => '勾选条目、计算数量';

  @override
  String get shoppingList => '购物清单';

  @override
  String get shoppingItemHint => '商品';

  @override
  String get shoppingAddItem => '添加商品';

  @override
  String shoppingCompleted(int count) {
    return '已完成（$count）';
  }

  @override
  String get shoppingDeleteItem => '删除商品';

  @override
  String get shoppingSortAZ => '按字母顺序排序（A–Z）';

  @override
  String get shoppingSortZA => '按字母顺序排序（Z–A）';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total 未完成';
  }

  @override
  String get allNotes => '全部笔记';

  @override
  String get folders => '文件夹';

  @override
  String get newFolder => '新建文件夹';

  @override
  String get folderName => '文件夹名称';

  @override
  String get renameFolder => '重命名文件夹';

  @override
  String get deleteFolder => '删除文件夹';

  @override
  String deleteFolderConfirm(String name) {
    return '删除文件夹“$name”？其中的笔记会保留，之后不属于任何文件夹。';
  }

  @override
  String get moveToFolder => '移动到文件夹';

  @override
  String get noFolder => '无文件夹';

  @override
  String get addExistingNote => '添加已有笔记';

  @override
  String addNotesToFolderTitle(String folder) {
    return '将笔记添加到“$folder”';
  }

  @override
  String addedToFolderSnack(String folder) {
    return '已添加到“$folder”';
  }

  @override
  String get removedFromFolderSnack => '已移出文件夹';

  @override
  String get noNotesToAdd => '没有其他可添加的笔记';

  @override
  String get add => '添加';

  @override
  String get autopoolColName => '名称';

  @override
  String get autopoolColOfficeVersion => '部门与版本';

  @override
  String get autopoolColLocation => '位置';

  @override
  String get autopoolColInventory => '资产编号';

  @override
  String get autopoolColSerial => '序列号';

  @override
  String get autopoolColDate => '日期';

  @override
  String get autopoolAddRow => '添加行';

  @override
  String get autopoolAddRowFull => '完整行（6 个字段）';

  @override
  String get autopoolAddRow4 => '短行（4 个字段）';

  @override
  String get autopoolAddRow2 => '短行（2 个字段）';

  @override
  String get autopoolMoveRow => '移动';

  @override
  String get autopoolDuplicateRow => '复制行';

  @override
  String get autopoolDeleteRow => '删除行';

  @override
  String get autopoolMarkRow => '标记 / 取消标记';

  @override
  String get autopoolRowColor => '行颜色';

  @override
  String get autopoolNoColor => '无颜色';

  @override
  String get autopoolRenameColumn => '重命名列';

  @override
  String get autopoolResetColumn => '恢复默认';

  @override
  String get autopoolColumnLabel => '列名称';

  @override
  String get autopoolScan => '扫描';

  @override
  String get autopoolScanTitle => '扫描设备';

  @override
  String autopoolScanAim(String field) {
    return '将“$field”的条形码对准框内';
  }

  @override
  String get autopoolScanComplete => '两个编号均已识别 – 点按“应用”即可添加';

  @override
  String get autopoolScanApply => '应用';

  @override
  String get autopoolScanTorch => '手电筒';

  @override
  String get autopoolScanNoPermission =>
      '无法访问相机。请在 Android 设置中允许 Notizblock AW 使用相机。';

  @override
  String get autopoolScanCameraError => '无法启动相机。';

  @override
  String get autopoolScanPhoto => '拍照';

  @override
  String get autopoolScanGallery => '相册';

  @override
  String get autopoolScanSmallHint => '代码太小？用两指放大或点按“拍照”';

  @override
  String get autopoolScanSearching => '正在查找代码…';

  @override
  String get autopoolScanNothing => '未找到代码。请靠近一些、增加光线或把手机拿正。';

  @override
  String get autopoolScanUnreadable => '无法读取图片。';

  @override
  String get autopoolScanPhotoFailed => '无法打开相机应用。';

  @override
  String autopoolScanChoose(String field) {
    return '“$field”中填入哪一项？';
  }

  @override
  String get autopoolScanWhole => '全部内容';

  @override
  String get moveUp => '上移';

  @override
  String get moveDown => '下移';

  @override
  String get openLink => '打开链接';

  @override
  String get searchWeb => '在网上搜索';

  @override
  String get linkOpenFailed => '无法打开链接';

  @override
  String get ctxCut => '剪切';

  @override
  String get ctxPaste => '粘贴';

  @override
  String get readOnly => '只读';

  @override
  String get creator => '开发者';

  @override
  String get toolsUsed => '使用的工具';

  @override
  String get aiNotice => '本应用在人工智能（Claude Code）的协助下开发。部分代码和文本由 AI 生成，并已由创建者审核。';

  @override
  String get feedback => '反馈与提问';

  @override
  String get supportDevelopment => '支持开发';

  @override
  String get supportDevelopmentText =>
      'Notizblock 免费且无广告。如果你喜欢这个应用，可以自愿支付任意金额来支持后续开发。不会解锁任何功能——这只是一份心意。';

  @override
  String get supportThanks => '非常感谢你的支持！';

  @override
  String get supportPending => '付款仍在处理中。非常感谢！';

  @override
  String get supportUnavailable => '目前无法进行支持。请稍后再试。';

  @override
  String get supportFailed => '付款未成功。';

  @override
  String get close => '关闭';

  @override
  String get bibleVerse1Ref => '歌罗西书 3:17';

  @override
  String get bibleVerse1Text => '无论作什么，或说话或行事，都要奉主耶稣的名，藉着他感谢父神。';

  @override
  String get bibleVerse2Ref => '约翰福音 14:6';

  @override
  String get bibleVerse2Text => '耶稣说：我就是道路、真理、生命；若不藉着我，没有人能到父那里去。';

  @override
  String get printExport => '打印';

  @override
  String get printExportTitle => '打印与导出';

  @override
  String get printSystem => '打印';

  @override
  String get printSystemSubtitle => '系统对话框（打印机/PDF）';

  @override
  String get exportPdf => '另存为 PDF';

  @override
  String get exportTxt => '另存为文本文件';

  @override
  String get exportWord => '另存为 Word 文档';

  @override
  String exportSaved(String file) {
    return '已保存：$file';
  }

  @override
  String exportFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String get shareImportTitle => '添加分享的文字';

  @override
  String get shareImportNewNote => '存入新笔记';

  @override
  String get shareImportNewNoteSubtitle => '用这段文字新建一条笔记';

  @override
  String get shareImportExisting => '存入已有笔记';

  @override
  String get shareImportExistingSubtitle => '把文字插入已有的笔记';

  @override
  String get shareImportChooseNote => '选择笔记';

  @override
  String get shareInsertPositionTitle => '插入到哪里？';

  @override
  String get shareInsertTop => '插入到上方';

  @override
  String get shareInsertBottom => '插入到下方';

  @override
  String shareInsertedSnack(String title) {
    return '文字已插入“$title”';
  }

  @override
  String get selectNotes => '选择';

  @override
  String selectedCount(int count) {
    return '已选择 $count 条';
  }

  @override
  String get selectAllNotes => '全选';

  @override
  String deleteNotesConfirm(int count) {
    return '删除 $count 条笔记？';
  }

  @override
  String notesMovedSnack(int count) {
    return '已移动 $count 条笔记';
  }

  @override
  String notesArchivedSnack(int count) {
    return '已归档 $count 条笔记';
  }

  @override
  String get versionHistory => '历史版本';

  @override
  String get versionHistoryHint => '来自 Google 云端硬盘的历史记录（每条笔记保留最新 30 个）';

  @override
  String get versionHistoryEmpty => '暂无历史版本';

  @override
  String get versionHistoryFailed => '无法加载历史记录';

  @override
  String get versionDeletedMarker => '已删除';

  @override
  String get versionCurrent => '当前显示';

  @override
  String get versionDiverged => '有分歧的版本';

  @override
  String get versionCommon => '最后的共同版本';

  @override
  String get versionOnlyHere => '仅在此版本中';

  @override
  String get versionOnlyCurrent => '仅在当前笔记中';

  @override
  String get versionSameText => '与当前笔记文字相同';

  @override
  String get versionRestore => '恢复';

  @override
  String versionRestoreConfirm(String date) {
    return '恢复 $date 的版本？当前版本会保留在历史记录中。';
  }

  @override
  String versionRestored(String date) {
    return '已恢复 $date 的版本';
  }

  @override
  String conflictDetected(String title) {
    return '冲突：“$title”在两台设备上都被修改过，请查看历史版本。';
  }

  @override
  String conflictDetectedMulti(int count) {
    return '冲突：有 $count 条笔记在两台设备上都被修改过，请查看历史版本。';
  }

  @override
  String get yesterday => '昨天';

  @override
  String get pinned => '已置顶';

  @override
  String get languageSystem => '设备语言';

  @override
  String get openAsStickyNote => '作为便笺打开';

  @override
  String get openAsStickyNoteSubtitle => '在单独的窗口中打开';

  @override
  String get syncBusyOtherWindow => '另一个窗口正在同步';

  @override
  String get syncFolderFailed => '无法在 Google 云端硬盘中创建文件夹';

  @override
  String get syncSignInExpired => '登录已过期，请在设置中重新登录';

  @override
  String get desktopSection => '电脑';

  @override
  String get textFormatting => '文本格式';

  @override
  String get textFormattingSubtitle =>
      '为选中的文本设置粗体、斜体、下划线、颜色和大小。列表预览、打印和旧版应用只显示纯文本。';

  @override
  String get spellCheck => '检查拼写';

  @override
  String get spellCheckSubtitle => '用红色波浪线标出拼写错误，建议显示在该词的上下文菜单中。按应用语言检查。';

  @override
  String get spellAddToDictionary => '添加到词典';

  @override
  String get spellIgnore => '忽略';

  @override
  String get spellNoSuggestions => '无建议';

  @override
  String get spellDeleteRepeated => '删除重复的词';

  @override
  String get spellOwnWords => '自定义词语';

  @override
  String get spellOwnWordsSubtitle => '查看并移除已添加到词典的词语';

  @override
  String get spellOwnWordsEmpty => '还没有自定义词语';

  @override
  String get spellOwnWordsSynced => '通过 Google 云端硬盘与你的其他设备同步。';

  @override
  String get formatBold => '粗体';

  @override
  String get formatItalic => '斜体';

  @override
  String get formatUnderline => '下划线';

  @override
  String get formatColor => '文字颜色';

  @override
  String get formatColorAuto => '自动';

  @override
  String get formatSizeSmall => '小';

  @override
  String get formatSizeNormal => '正常';

  @override
  String get formatSizeLarge => '大';

  @override
  String get formatSizeHuge => '特大';

  @override
  String get formatClear => '清除格式';

  @override
  String get tabMode => '标签页模式';

  @override
  String get tabModeSubtitle => '笔记以标签页形式在主窗口中并排打开。下次启动时会恢复已打开的标签页。';

  @override
  String get closeTab => '关闭标签页';

  @override
  String get closeOtherTabs => '关闭其他标签页';

  @override
  String get newOrOpenNote => '新建笔记或打开现有笔记';

  @override
  String get tabMenuNew => '新建';

  @override
  String get tabMenuOpen => '打开';

  @override
  String get fileBackupSection => '不使用 Google 云端硬盘备份';

  @override
  String get fileBackupCreate => '备份到文件';

  @override
  String get fileBackupCreateSubtitle => '所有笔记（含归档和文件夹）保存在一个文件中，可选择设置密码';

  @override
  String get fileBackupRestore => '从文件恢复';

  @override
  String get fileBackupRestoreConfirm =>
      '将添加缺少的笔记，较旧的笔记会替换为文件中的版本。较新的笔记会保留，不会删除任何内容。';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return '已添加：$added，已更新：$updated，未更改：$unchanged';
  }

  @override
  String get fileBackupInvalid => '此文件不是 Notizblock 备份或已损坏';

  @override
  String get fileBackupEncrypt => '使用密码加密';

  @override
  String get fileBackupPassword => '密码';

  @override
  String get fileBackupPasswordRepeat => '重复密码';

  @override
  String get fileBackupPasswordMismatch => '两次输入的密码不一致';

  @override
  String get fileBackupPasswordWarning => '没有此密码将无法打开备份，且密码无法重置。';

  @override
  String get fileBackupPasswordWrong => '密码错误或文件已损坏';
}
