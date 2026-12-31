// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Notizblock AW';

  @override
  String get newNote => 'New Note';

  @override
  String get settings => 'Settings';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search notes...';

  @override
  String get findPrevious => 'Previous match';

  @override
  String get findNext => 'Next match';

  @override
  String get delete => 'Delete';

  @override
  String get deleteNote => 'Delete Note';

  @override
  String get deleteNoteConfirm => 'Do you really want to delete this note?';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get noNotes => 'No notes';

  @override
  String get noNotesHint => 'Tap + to create a new note';

  @override
  String get noSearchResults => 'No results';

  @override
  String get emptyNote => 'Empty note';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get color => 'Color';

  @override
  String get archive => 'Archive';

  @override
  String get titleHint => 'Title';

  @override
  String get contentHint => 'Write a note...';

  @override
  String createdAt(String date) {
    return 'Created: $date';
  }

  @override
  String modifiedAt(String date) {
    return 'Modified: $date';
  }

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get defaultColor => 'Default color';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get sync => 'Sync';

  @override
  String get autoSync => 'Auto sync';

  @override
  String lastSync(String date) {
    return 'Last sync: $date';
  }

  @override
  String get neverSynced => 'Never synced';

  @override
  String get syncSuccess => 'Sync successful';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String uploaded(int count) {
    return '$count uploaded';
  }

  @override
  String downloaded(int count) {
    return '$count downloaded';
  }

  @override
  String get createBackup => 'Create backup';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get restore => 'Restore';

  @override
  String get restoreConfirm => 'All local notes will be overwritten. Continue?';

  @override
  String get backupSuccess => 'Backup created successfully';

  @override
  String get backupFailed => 'Backup failed';

  @override
  String get restoreSuccess => 'Backup restored successfully';

  @override
  String get restoreFailed => 'Restore failed';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get openInWindow => 'Open in new window';

  @override
  String get pinAsWidget => 'Pin as widget';

  @override
  String get unpinWidget => 'Unpin widget';

  @override
  String get stickyClosesWindow => 'Closes this window';

  @override
  String get openMainMenu => 'Open main menu';

  @override
  String get moreOptions => 'More options';

  @override
  String get noteNotFound => 'Note not found';

  @override
  String get stickyNoFoldersYet =>
      'No folders yet. You can create new folders in the main window.';

  @override
  String movedToFolderSnack(String folder) {
    return 'Moved to “$folder”';
  }

  @override
  String get chooseColor => 'Choose color';

  @override
  String get syncNow => 'Sync now';

  @override
  String get autostart => 'Start automatically';

  @override
  String get autostartSubtitle =>
      'Open widgets automatically at system startup';

  @override
  String get showMainWindow => 'Open main window on startup';

  @override
  String get showMainWindowSubtitle =>
      'By default only the pinned widgets open';

  @override
  String get fontSize => 'Font size';

  @override
  String get fontSizeSample => 'Sample text';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get notSignedIn => 'Not signed in to Google Drive';

  @override
  String get archiveAndRestore => 'Archive & Restore';

  @override
  String get archivedTab => 'Archived';

  @override
  String get deletedTab => 'Deleted';

  @override
  String get noArchivedNotes => 'No archived notes';

  @override
  String get noDeletedNotes => 'No deleted notes';

  @override
  String get deletedSignInHint =>
      'Sign in to Google Drive to view deleted notes';

  @override
  String get deletedLoadFailed => 'Could not load deleted notes';

  @override
  String get noteRestored => 'Note restored';

  @override
  String deletedOn(String date) {
    return 'Deleted: $date';
  }

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deletePermanentlyConfirm =>
      'Permanently delete this note? This cannot be undone.';

  @override
  String get autopool => 'Autopool';

  @override
  String get createNoteTitle => 'What would you like to create?';

  @override
  String get noteTypeNote => 'Note';

  @override
  String get noteTypeNoteSubtitle => 'Simple text note';

  @override
  String get noteTypeAutopoolSubtitle => 'Table (device list)';

  @override
  String get noteTypeShoppingSubtitle => 'Check off items, count quantities';

  @override
  String get shoppingList => 'Shopping list';

  @override
  String get shoppingItemHint => 'Item';

  @override
  String get shoppingAddItem => 'Add item';

  @override
  String shoppingCompleted(int count) {
    return 'Completed ($count)';
  }

  @override
  String get shoppingDeleteItem => 'Delete item';

  @override
  String get shoppingSortAZ => 'Sort alphabetically (A–Z)';

  @override
  String get shoppingSortZA => 'Sort alphabetically (Z–A)';

  @override
  String shoppingOpenCount(int open, int total) {
    return '$open/$total open';
  }

  @override
  String get allNotes => 'All notes';

  @override
  String get folders => 'Folders';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get renameFolder => 'Rename folder';

  @override
  String get deleteFolder => 'Delete folder';

  @override
  String deleteFolderConfirm(String name) {
    return 'Delete folder “$name”? The notes inside are kept and will no longer be in any folder.';
  }

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get noFolder => 'No folder';

  @override
  String get addExistingNote => 'Add existing note';

  @override
  String addNotesToFolderTitle(String folder) {
    return 'Add notes to “$folder”';
  }

  @override
  String addedToFolderSnack(String folder) {
    return 'Added to “$folder”';
  }

  @override
  String get removedFromFolderSnack => 'Removed from folder';

  @override
  String get noNotesToAdd => 'No other notes to add';

  @override
  String get add => 'Add';

  @override
  String get autopoolColName => 'Name';

  @override
  String get autopoolColOfficeVersion => 'Dept & ver.';

  @override
  String get autopoolColLocation => 'Location';

  @override
  String get autopoolColInventory => 'Inventory no.';

  @override
  String get autopoolColSerial => 'Serial number';

  @override
  String get autopoolColDate => 'Date';

  @override
  String get autopoolAddRow => 'Add row';

  @override
  String get autopoolAddRowFull => 'Full row (6 fields)';

  @override
  String get autopoolAddRow4 => 'Short row (4 fields)';

  @override
  String get autopoolAddRow2 => 'Short row (2 fields)';

  @override
  String get autopoolMoveRow => 'Move row';

  @override
  String get autopoolDuplicateRow => 'Duplicate row';

  @override
  String get autopoolDeleteRow => 'Delete row';

  @override
  String get autopoolMarkRow => 'Mark / unmark row';

  @override
  String get autopoolRowColor => 'Row color';

  @override
  String get autopoolNoColor => 'No color';

  @override
  String get autopoolRenameColumn => 'Rename column';

  @override
  String get autopoolResetColumn => 'Reset to default';

  @override
  String get autopoolColumnLabel => 'Column name';

  @override
  String get autopoolScan => 'Scan';

  @override
  String get autopoolScanTitle => 'Scan device';

  @override
  String autopoolScanAim(String field) {
    return 'Hold the barcode for “$field” inside the frame';
  }

  @override
  String get autopoolScanComplete =>
      'Both numbers captured – tap “Apply” to add them';

  @override
  String get autopoolScanApply => 'Apply';

  @override
  String get autopoolScanTorch => 'Flashlight';

  @override
  String get autopoolScanNoPermission =>
      'No access to the camera. Please allow it for Notizblock AW in the Android settings.';

  @override
  String get autopoolScanCameraError => 'The camera could not be started.';

  @override
  String get autopoolScanPhoto => 'Photo';

  @override
  String get autopoolScanGallery => 'Gallery';

  @override
  String get autopoolScanSmallHint =>
      'Small code? Pinch to zoom or tap “Photo”';

  @override
  String get autopoolScanSearching => 'Looking for codes …';

  @override
  String get autopoolScanNothing =>
      'No code found. Move closer, add light or hold the phone straighter.';

  @override
  String get autopoolScanUnreadable => 'The image could not be read.';

  @override
  String get autopoolScanPhotoFailed => 'The camera app could not be opened.';

  @override
  String autopoolScanChoose(String field) {
    return 'What goes into “$field”?';
  }

  @override
  String get autopoolScanWhole => 'whole content';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get openLink => 'Open link';

  @override
  String get searchWeb => 'Search the web';

  @override
  String get linkOpenFailed => 'Could not open link';

  @override
  String get ctxCut => 'Cut';

  @override
  String get ctxPaste => 'Paste';

  @override
  String get readOnly => 'Read only';

  @override
  String get creator => 'Creator';

  @override
  String get toolsUsed => 'Tools used';

  @override
  String get aiNotice =>
      'This app was developed with the help of artificial intelligence (Claude Code). Parts of the code and the texts are AI-generated and were reviewed by the creator.';

  @override
  String get feedback => 'Feedback & questions';

  @override
  String get supportDevelopment => 'Support development';

  @override
  String get supportDevelopmentText =>
      'Notizblock is free and ad-free. If you like the app, you can support its further development with a voluntary amount. Nothing gets unlocked – it’s simply a thank-you.';

  @override
  String get supportThanks => 'Thank you very much for your support!';

  @override
  String get supportPending =>
      'The payment is still being processed. Thank you!';

  @override
  String get supportUnavailable =>
      'Supporting is not possible right now. Please try again later.';

  @override
  String get supportFailed => 'The payment did not go through.';

  @override
  String get close => 'Close';

  @override
  String get bibleVerse1Ref => 'Colossians 3:17';

  @override
  String get bibleVerse1Text =>
      'And whatever you do, in word or deed, do everything in the name of the Lord Jesus, giving thanks to God the Father through him.';

  @override
  String get bibleVerse2Ref => 'John 14:6';

  @override
  String get bibleVerse2Text =>
      'Jesus said to him: I am the way, and the truth, and the life. No one comes to the Father except through me.';

  @override
  String get printExport => 'Print';

  @override
  String get printExportTitle => 'Print & export';

  @override
  String get printSystem => 'Print';

  @override
  String get printSystemSubtitle => 'System dialog (printer/PDF)';

  @override
  String get exportPdf => 'Save as PDF';

  @override
  String get exportTxt => 'Save as text file';

  @override
  String get exportWord => 'Save as Word document';

  @override
  String exportSaved(String file) {
    return 'Saved: $file';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get shareImportTitle => 'Add shared text';

  @override
  String get shareImportNewNote => 'To a new note';

  @override
  String get shareImportNewNoteSubtitle => 'Creates a new note with the text';

  @override
  String get shareImportExisting => 'To an existing note';

  @override
  String get shareImportExistingSubtitle =>
      'Insert the text into an existing note';

  @override
  String get shareImportChooseNote => 'Choose note';

  @override
  String get shareInsertPositionTitle => 'Insert where?';

  @override
  String get shareInsertTop => 'Insert above';

  @override
  String get shareInsertBottom => 'Insert below';

  @override
  String shareInsertedSnack(String title) {
    return 'Text inserted into “$title”';
  }

  @override
  String get selectNotes => 'Select';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAllNotes => 'Select all';

  @override
  String deleteNotesConfirm(int count) {
    return 'Delete $count notes?';
  }

  @override
  String notesMovedSnack(int count) {
    return '$count notes moved';
  }

  @override
  String notesArchivedSnack(int count) {
    return '$count notes archived';
  }

  @override
  String get versionHistory => 'Earlier versions';

  @override
  String get versionHistoryHint =>
      'Versions from the Google Drive history (the latest 30 per note)';

  @override
  String get versionHistoryEmpty => 'No earlier versions yet';

  @override
  String get versionHistoryFailed => 'Could not load the history';

  @override
  String get versionDeletedMarker => 'deleted';

  @override
  String get versionCurrent => 'Currently shown';

  @override
  String get versionDiverged => 'Diverging version';

  @override
  String get versionCommon => 'Last common version';

  @override
  String get versionOnlyHere => 'Only in this version';

  @override
  String get versionOnlyCurrent => 'Only in the current note';

  @override
  String get versionSameText => 'Same text as the current note';

  @override
  String get versionRestore => 'Restore';

  @override
  String versionRestoreConfirm(String date) {
    return 'Restore the version from $date? The current version stays in the history.';
  }

  @override
  String versionRestored(String date) {
    return 'Restored the version from $date';
  }

  @override
  String conflictDetected(String title) {
    return 'Conflict: “$title” was changed on two devices. Please check the earlier version.';
  }

  @override
  String conflictDetectedMulti(int count) {
    return 'Conflict: $count notes were changed on two devices. Please check the earlier versions.';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get pinned => 'Pinned';

  @override
  String get languageSystem => 'Device language';

  @override
  String get openAsStickyNote => 'Open as sticky note';

  @override
  String get openAsStickyNoteSubtitle => 'Opens in its own window';

  @override
  String get syncBusyOtherWindow =>
      'A sync is already running in another window';

  @override
  String get syncFolderFailed => 'Could not create the folder in Google Drive';

  @override
  String get syncSignInExpired =>
      'Sign-in expired – please sign in again in the settings';

  @override
  String get desktopSection => 'Desktop';

  @override
  String get textFormatting => 'Text formatting';

  @override
  String get textFormattingSubtitle =>
      'Bold, italic, underline, color and size for selected text. The list preview, printing and older app versions show plain text only.';

  @override
  String get spellCheck => 'Check spelling';

  @override
  String get spellCheckSubtitle =>
      'Underlines typos with a red wavy line; suggestions are in the word’s context menu. Checks in the app language.';

  @override
  String get spellAddToDictionary => 'Add to dictionary';

  @override
  String get spellIgnore => 'Ignore';

  @override
  String get spellNoSuggestions => 'No suggestions';

  @override
  String get spellDeleteRepeated => 'Delete repeated word';

  @override
  String get spellOwnWords => 'Your words';

  @override
  String get spellOwnWordsSubtitle =>
      'View and remove words you added to the dictionary';

  @override
  String get spellOwnWordsEmpty => 'No words added yet';

  @override
  String get spellOwnWordsSynced =>
      'Synced with your other devices via Google Drive.';

  @override
  String get formatBold => 'Bold';

  @override
  String get formatItalic => 'Italic';

  @override
  String get formatUnderline => 'Underline';

  @override
  String get formatColor => 'Text color';

  @override
  String get formatColorAuto => 'Automatic';

  @override
  String get formatSizeSmall => 'Small';

  @override
  String get formatSizeNormal => 'Normal';

  @override
  String get formatSizeLarge => 'Large';

  @override
  String get formatSizeHuge => 'Extra large';

  @override
  String get formatClear => 'Clear formatting';

  @override
  String get tabMode => 'Tab mode';

  @override
  String get tabModeSubtitle =>
      'Notes open side by side as tabs in the main window. Open tabs are restored the next time you start the app.';

  @override
  String get closeTab => 'Close tab';

  @override
  String get closeOtherTabs => 'Close other tabs';

  @override
  String get newOrOpenNote => 'New note or open an existing one';

  @override
  String get tabMenuNew => 'New';

  @override
  String get tabMenuOpen => 'Open';

  @override
  String get fileBackupSection => 'Backup without Google Drive';

  @override
  String get fileBackupCreate => 'Back up to file';

  @override
  String get fileBackupCreateSubtitle =>
      'All notes including archive and folders in one file, with a password if you like';

  @override
  String get fileBackupRestore => 'Restore from file';

  @override
  String get fileBackupRestoreConfirm =>
      'Missing notes are added, older ones are replaced by the version in the file. Newer notes are kept, nothing is deleted.';

  @override
  String fileBackupRestored(int added, int updated, int unchanged) {
    return 'Added: $added, updated: $updated, unchanged: $unchanged';
  }

  @override
  String get fileBackupInvalid =>
      'This file is not a Notizblock backup or is damaged';

  @override
  String get fileBackupEncrypt => 'Encrypt with password';

  @override
  String get fileBackupPassword => 'Password';

  @override
  String get fileBackupPasswordRepeat => 'Repeat password';

  @override
  String get fileBackupPasswordMismatch => 'The passwords do not match';

  @override
  String get fileBackupPasswordWarning =>
      'The backup cannot be opened without this password. It cannot be reset.';

  @override
  String get fileBackupPasswordWrong => 'Wrong password or damaged file';
}
