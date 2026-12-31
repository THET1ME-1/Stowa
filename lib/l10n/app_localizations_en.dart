// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Stowa';

  @override
  String get composerHint => 'Drop anything or search';

  @override
  String get homeRecent => 'Just now';

  @override
  String get homeFolders => 'Folders';

  @override
  String get homeEmpty =>
      'Nothing here yet. Drop the first thing into the line below.';

  @override
  String get homeNext => 'Up next';

  @override
  String homeMoreToday(Object count) {
    return '$count more';
  }

  @override
  String get homeReminderDone => 'Done';

  @override
  String get homeAll => 'All';

  @override
  String get folderNone => 'No folder';

  @override
  String get itemSorting => 'sorting';

  @override
  String get folderNew => 'new';

  @override
  String remindToday(Object time) {
    return 'today at $time';
  }

  @override
  String remindTomorrow(Object time) {
    return 'tomorrow at $time';
  }

  @override
  String remindOn(Object date, Object time) {
    return '$date at $time';
  }

  @override
  String get composerStow => 'Stow';

  @override
  String composerRemind(Object when) {
    return 'Remind $when';
  }

  @override
  String get composerRemoveReminder => 'No reminder';

  @override
  String get composerAttach => 'Attach';

  @override
  String get composerAddTag => 'Tag';

  @override
  String get composerGoesTo => 'It goes';

  @override
  String get attachGallery => 'Photos and videos';

  @override
  String get attachCamera => 'Take a photo';

  @override
  String get attachFile => 'Files';

  @override
  String get savedToast => 'Stowed';

  @override
  String savedWithReminder(Object when) {
    return 'Stowed, reminder $when';
  }

  @override
  String get undo => 'Undo';

  @override
  String get saveFailed => 'Couldn\'t save, the text is back in the line';

  @override
  String get removeAttachment => 'Remove';

  @override
  String get attachGalleryHint => 'Several at once';

  @override
  String get attachVideo => 'Record a video';

  @override
  String get attachFileHint => 'Any format: documents, text, archives';

  @override
  String get attachFailed => 'Couldn\'t open it. Try again';

  @override
  String get panelTags => 'Tags';

  @override
  String get panelFolders => 'Folders';

  @override
  String get panelCommands => 'Commands';

  @override
  String panelFound(int count) {
    return 'Found $count';
  }

  @override
  String get panelNothing => 'Nothing found';

  @override
  String get panelSimilar => 'Something similar is here';

  @override
  String get panelFresh => 'Nothing like it yet, this is new';

  @override
  String get filterAll => 'All';

  @override
  String get kindsNote => 'Notes';

  @override
  String get kindsLink => 'Links';

  @override
  String get kindsVideo => 'Videos';

  @override
  String get kindsImage => 'Photos';

  @override
  String get kindsFile => 'Files';

  @override
  String get kindsVoice => 'Voice';

  @override
  String get kindNote => 'note';

  @override
  String get kindLink => 'link';

  @override
  String get kindVideo => 'video';

  @override
  String get kindImage => 'photo';

  @override
  String get kindFile => 'file';

  @override
  String get kindVoice => 'voice note';

  @override
  String get foundInTranscript => 'in the transcript';

  @override
  String get foundOnImage => 'on the picture';

  @override
  String get foundInDescription => 'in the description';

  @override
  String get dateToday => 'today';

  @override
  String get dateYesterday => 'yesterday';

  @override
  String get saveWhatNote => 'Stow it';

  @override
  String get saveWhatLink => 'Link';

  @override
  String get saveWhatVideo => 'Video';

  @override
  String saveWhatPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String saveWhatFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get saveWhatTask => 'Task';

  @override
  String saveWhatList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-item list',
      one: '$count-item list',
    );
    return '$_temp0';
  }

  @override
  String saveInto(String what, String folder) {
    return '$what to “$folder”';
  }

  @override
  String saveNoFolder(String what) {
    return '$what, I’ll pick a folder';
  }

  @override
  String saveRemind(String when) {
    return 'Remind $when';
  }

  @override
  String get saveRemindBare => 'Remind';

  @override
  String get saveAsIs => 'No folder, as is';

  @override
  String saveRemindAt(String when) {
    return 'remind $when';
  }

  @override
  String get saveRemindWhen => 'when? add “tomorrow at 10”';

  @override
  String get savePhotosHint => 'you can add a caption and tags later';

  @override
  String get reasonChosen => 'you picked the folder';

  @override
  String reasonTag(String tag) {
    return 'by tag #$tag, offline';
  }

  @override
  String reasonWord(String word) {
    return 'by the word “$word”, offline';
  }

  @override
  String reasonDomain(String domain) {
    return 'by a link to $domain, offline';
  }

  @override
  String get reasonKind => 'by note type, offline';

  @override
  String get reasonNone => 'no folder yet, I\'ll sort it later';

  @override
  String get reasonAsIs => 'unsorted, as asked';

  @override
  String get actionStow => 'Stow';

  @override
  String get actionRemind => 'Remind';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionInsert => 'Insert';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionAppend => 'Append';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return '$_temp0';
  }

  @override
  String tagCreate(String name) {
    return 'Create #$name';
  }

  @override
  String get tagCreateHint => 'pick an icon later';

  @override
  String get cmdRemind => 'remind';

  @override
  String get cmdTask => 'task';

  @override
  String get cmdList => 'list';

  @override
  String get cmdFind => 'find';

  @override
  String get cmdInbox => 'inbox';

  @override
  String get cmdRemindHint => 'Say when: “tomorrow at 10”, “on fri”';

  @override
  String get cmdTaskHint => 'Saved with a checkbox';

  @override
  String get cmdListHint => 'Every line or comma becomes an item';

  @override
  String get cmdFindHint => 'Only search, save nothing';

  @override
  String get cmdInboxHint => 'Keep as is, unsorted';

  @override
  String savedInto(String folder) {
    return 'Went to “$folder”';
  }

  @override
  String savedIntoRemind(String folder, String when) {
    return 'Went to “$folder”, will remind $when';
  }

  @override
  String appendedTo(String title) {
    return 'Added to “$title”';
  }

  @override
  String get voiceSaved => 'Voice note saved';

  @override
  String get voiceTitle => 'Voice note';

  @override
  String get voiceCancel => 'Cancel recording';

  @override
  String get voiceFold => 'Minimize recording';

  @override
  String get voiceUnfold => 'Expand recording';

  @override
  String get voiceDenied => 'No microphone access';

  @override
  String get voiceRecord => 'Record a voice note';

  @override
  String get suggestClip => 'Link from clipboard';

  @override
  String get suggestShot => 'Screenshot';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String get justNow => 'just now';

  @override
  String get trayGallery => 'Gallery';

  @override
  String get trayCamera => 'Camera';

  @override
  String get trayFile => 'File';

  @override
  String get trayLink => 'Link';

  @override
  String get trayVideo => 'Video';

  @override
  String get trayAccess => 'Allow photo access to pick right here';

  @override
  String get trayAllow => 'Allow';

  @override
  String get tabsSection => 'Tabs';

  @override
  String get tabCloseTitle => 'Close button on a tab';

  @override
  String get tabCloseLeft => 'On the left';

  @override
  String get tabCloseRight => 'On the right';

  @override
  String get tabsHint => 'Double-click a tab to close it.';

  @override
  String get trayPhotos => 'Photos and videos';

  @override
  String get trayPickHint => 'Pick photos and videos from your gallery';

  @override
  String get trayPickHintDesk =>
      'Pick files, photos and videos, or drag them into the window';

  @override
  String get trayPick => 'Choose';

  @override
  String get trayEmpty => 'The gallery is empty';

  @override
  String get trayNoLink => 'No link in the clipboard';

  @override
  String get fullHint => 'Write in Markdown, attach files with plus';

  @override
  String get fullPickFolder => 'I’ll pick a folder';

  @override
  String get fullExpand => 'Full screen';

  @override
  String get fullCollapse => 'Collapse';

  @override
  String get folderPickTitle => 'Where to put it';

  @override
  String get mdHeading => 'Heading';

  @override
  String get mdBold => 'Bold';

  @override
  String get mdItalic => 'Italic';

  @override
  String get mdStrike => 'Strikethrough';

  @override
  String get mdBullets => 'Bullets';

  @override
  String get mdChecklist => 'Checklist';

  @override
  String get mdQuote => 'Quote';

  @override
  String get mdCode => 'Code';

  @override
  String get mdUndo => 'Undo';

  @override
  String get mdRedo => 'Redo';

  @override
  String get removeChip => 'Remove';

  @override
  String get pinTag => 'Add tag';

  @override
  String get itemCopy => 'Copy text';

  @override
  String get itemCopied => 'Copied';

  @override
  String get itemDelete => 'Delete';

  @override
  String get itemDeleted => 'Deleted';

  @override
  String get itemTranscript => 'Transcript';

  @override
  String get itemDescription => 'What is in the picture';

  @override
  String get itemFiles => 'Files';

  @override
  String itemMoved(String folder) {
    return 'Moved to “$folder”';
  }

  @override
  String get itemSortingBadge => 'sorting';

  @override
  String reasonName(String name) {
    return 'by the name “$name”, offline';
  }

  @override
  String reasonSimilar(String words) {
    return 'by the words “$words”, offline';
  }

  @override
  String folderCreate(String name) {
    return 'Create folder “$name”';
  }

  @override
  String get folderCreateHint => 'change the icon and shape later';

  @override
  String get folderBoard => 'Board';

  @override
  String get folderList => 'List';

  @override
  String get folderSearch => 'Search in folder';

  @override
  String get folderMore => 'More';

  @override
  String get folderRename => 'Rename';

  @override
  String get folderLook => 'Color and icon';

  @override
  String get folderDelete => 'Delete folder';

  @override
  String get folderNameLabel => 'Folder name';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String folderDeleteAsk(String name) {
    return 'Delete “$name”? Its notes stay without a folder.';
  }

  @override
  String get folderDeleted => 'Folder deleted';

  @override
  String get restoreAction => 'Restore';

  @override
  String get folderEmpty =>
      'Nothing here yet. Drop something into the line below and it lands here.';

  @override
  String get dropHere => 'Drop it here';

  @override
  String get lookIcon => 'Icon';

  @override
  String get lookShape => 'Shape';

  @override
  String get voiceNoTranscript => 'No transcript';

  @override
  String get voiceTranscribed => 'Voice note, transcribed';

  @override
  String get voicePlay => 'Play';

  @override
  String get voicePause => 'Pause';

  @override
  String get reminderChannel => 'Reminders';

  @override
  String get shareSaved => 'Saved';

  @override
  String shareInFolder(String folder) {
    return 'in “$folder”';
  }

  @override
  String get shareNoFolder => 'no folder yet';

  @override
  String get shareOther => 'Or somewhere else';

  @override
  String get shareNewFolder => 'New';

  @override
  String get shareAddWords => 'Add a few words';

  @override
  String get shareDone => 'Done';

  @override
  String get tagsTitle => 'Tags and folders';

  @override
  String get tagsTab => 'Tags';

  @override
  String get foldersTab => 'Folders';

  @override
  String get tagsPinned => 'On the home screen';

  @override
  String get tagsPinnedHint => 'Hold and drag to reorder';

  @override
  String get tagsAll => 'All tags';

  @override
  String get tagsNone =>
      'No tags yet. Type #tag in the line or create one here.';

  @override
  String get rulesTitle => 'Rules';

  @override
  String get rulesNone =>
      'No rules yet: the line sorts by words already in your folders.';

  @override
  String get ruleNew => 'New rule';

  @override
  String get ruleStays => 'stays where it is';

  @override
  String get tagNew => 'New tag';

  @override
  String get tagEdit => 'Tag';

  @override
  String get tagNameHint => 'tag name';

  @override
  String get iconSymbols => 'Icons';

  @override
  String get iconEmoji => 'Emoji';

  @override
  String get iconImage => 'Own picture';

  @override
  String get iconPickImage => 'Pick a picture';

  @override
  String get emojiHint => 'One emoji';

  @override
  String get tagToFolder => 'Put into folder';

  @override
  String get tagPin => 'Pin to home';

  @override
  String get tagCreateButton => 'Create tag';

  @override
  String get tagDelete => 'Delete tag';

  @override
  String tagDeleteAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return 'Remove #$name from $_temp0? The notes stay.';
  }

  @override
  String tagDeleted(String name) {
    return 'Tag #$name deleted';
  }

  @override
  String get ruleSheetTitle => 'Rule';

  @override
  String get ruleIf => 'If';

  @override
  String get ruleThen => 'Then';

  @override
  String get ruleIfTag => 'has tag';

  @override
  String get ruleIfDomain => 'link to site';

  @override
  String get ruleIfWord => 'has word';

  @override
  String get ruleIfKind => 'note type';

  @override
  String get ruleThenFolder => 'into folder';

  @override
  String get ruleThenTag => 'add tag';

  @override
  String get ruleValueTag => 'tag without #';

  @override
  String get ruleValueDomain => 'tiktok.com';

  @override
  String get ruleValueWord => 'word';

  @override
  String get ruleEnabled => 'On';

  @override
  String get ruleDelete => 'Delete rule';

  @override
  String get settingsTooltip => 'Tags, folders and rules';

  @override
  String get tagAdd => 'Add tag';

  @override
  String get sortMode => 'Sort';

  @override
  String get sortSkip => 'Skip';

  @override
  String sortLeft(int count) {
    return '$count left';
  }

  @override
  String get sortDone => 'All sorted';

  @override
  String get sortHint =>
      'Tap a folder to put it there. Down to skip, up to delete';

  @override
  String get iconSearch => 'Find an icon: car, home, food';

  @override
  String get itemMove => 'Move to folder';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortByName => 'By name';

  @override
  String get sortTooltip => 'Order';

  @override
  String get reminderDoneAction => 'Done';

  @override
  String get reminderSnoozeAction => 'In an hour';

  @override
  String get folderPickNew => 'New folder';

  @override
  String get reminderCleared => 'Reminder cleared';

  @override
  String untitledPhoto(String date) {
    return 'Photo, $date';
  }

  @override
  String untitledScreenshot(String date) {
    return 'Screenshot, $date';
  }

  @override
  String untitledVideo(String date) {
    return 'Video, $date';
  }

  @override
  String untitledAudio(String date) {
    return 'Recording, $date';
  }

  @override
  String untitledFile(String date) {
    return 'File, $date';
  }

  @override
  String get shareFailed => 'Couldn\'t save: the app didn\'t give access';

  @override
  String get ruleDeleted => 'Rule deleted';

  @override
  String get itemEdit => 'Edit';

  @override
  String get itemEditDone => 'Done';

  @override
  String get itemTitleHint => 'Title';

  @override
  String get itemBodyHint => 'Text, lists, - [ ] tasks';

  @override
  String get itemRemind => 'Remind';

  @override
  String get itemReminderChange => 'Change time';

  @override
  String get itemReminderRemove => 'Remove reminder';

  @override
  String get itemSaved => 'Saved';

  @override
  String get itemMore => 'More';

  @override
  String get itemAppend => 'Add more';

  @override
  String get itemShare => 'Share';

  @override
  String get itemAutosave => 'Saves as you type';

  @override
  String itemPhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String get tagAddShort => 'Tag';

  @override
  String get itemOpenLink => 'Open';

  @override
  String get itemWatch => 'Watch';

  @override
  String get fileOpenFailed => 'No app can open this file';

  @override
  String get linkOpenFailed => 'Couldn\'t open the link';

  @override
  String photoCounter(Object count, Object index) {
    return '$index of $count';
  }

  @override
  String get photoToGallery => 'To gallery';

  @override
  String get photoSaved => 'Saved to gallery';

  @override
  String get photoSaveFailed => 'Couldn\'t save: no access to the gallery';

  @override
  String get photoClose => 'Close';

  @override
  String get voiceSpeed => 'Speed';

  @override
  String autoSorted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count similar notes sorted',
      one: '$count similar note sorted',
    );
    return '$_temp0';
  }

  @override
  String get relatedTitle => 'Related';

  @override
  String relatedWords(Object words) {
    return 'in common: $words';
  }

  @override
  String relatedSite(Object site) {
    return 'same site, $site';
  }

  @override
  String get relatedHide => 'Not related';

  @override
  String get relatedHidden => 'Won\'t show them together again';

  @override
  String aiSortedInto(String folder) {
    return 'Put in “$folder”';
  }

  @override
  String get aiOtherFolder => 'Other';

  @override
  String get aiPausedAuth => 'Sorting paused: key rejected';

  @override
  String get aiPausedPayment => 'Sorting paused: the key is out of credit';

  @override
  String get aiPausedAction => 'Check key';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAi => 'AI sorting';

  @override
  String get aiStateOff => 'Off';

  @override
  String get aiStateOffHint =>
      'Add your own key and notes without a folder sort themselves.';

  @override
  String get aiStateOn => 'On';

  @override
  String aiStateWait(String time) {
    return 'The provider asks to wait until $time';
  }

  @override
  String aiQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes waiting',
      one: '$count note waiting',
    );
    return '$_temp0';
  }

  @override
  String get aiSortNow => 'Sort now';

  @override
  String get aiKey => 'Key';

  @override
  String get aiKeyNone => 'Not set';

  @override
  String get aiKeySet => 'Set';

  @override
  String get aiKeyPaste => 'Paste';

  @override
  String get aiKeySave => 'Save and check';

  @override
  String get aiKeyRemove => 'Remove key';

  @override
  String get aiKeyWhere =>
      'Paste a key from any provider: Stowa recognizes it by how the key starts.';

  @override
  String get aiCheckOk => 'The key works';

  @override
  String get aiCheckAuth => 'The provider rejected the key';

  @override
  String get aiCheckPayment => 'The key has no credit';

  @override
  String get aiCheckRate => 'The provider asks to wait';

  @override
  String get aiCheckNetwork => 'Can’t reach the provider';

  @override
  String get aiCheckServer => 'The provider returned an error';

  @override
  String get aiProvider => 'Provider';

  @override
  String get aiProviderHint =>
      'An OpenAI-compatible API address, empty means OpenRouter.';

  @override
  String get aiSortModel => 'Sorting model';

  @override
  String get aiSpeechModel => 'Voice transcription';

  @override
  String get aiSpeechOff => 'Off';

  @override
  String get aiModelsSearch => 'Find a model';

  @override
  String get aiModelFree => 'free';

  @override
  String get aiModelVision => 'sees photos';

  @override
  String get aiModelsNeedKey => 'The model list opens once a key is set';

  @override
  String get aiModelsFailed => 'The model list didn’t load';

  @override
  String aiModelOwn(String name) {
    return 'Custom: “$name”';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String settingsVersion(String version) {
    return 'Stowa $version';
  }

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get trashHint =>
      'Deleted notes stay here for 30 days, then they are erased with their files.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
    );
    return '$_temp0';
  }

  @override
  String trashFrom(String folder) {
    return 'from “$folder”';
  }

  @override
  String get trashPurge => 'Erase forever';

  @override
  String get trashPurgeAll => 'Empty trash';

  @override
  String trashPurgeAllAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes will be erased forever. This can’t be undone.',
      one: '$count note will be erased forever. This can’t be undone.',
    );
    return '$_temp0';
  }

  @override
  String trashRestored(String title) {
    return 'Restored “$title”';
  }

  @override
  String get trashPurged => 'Erased forever';

  @override
  String get settingsData => 'Data';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupSaveHint =>
      'All your notes, folders and files in one file, without the AI key.';

  @override
  String get backupRestore => 'Restore from backup';

  @override
  String backupRestoreAsk(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes from the $date backup will replace everything you have now.',
      one:
          '$count note from the $date backup will replace everything you have now.',
    );
    return '$_temp0';
  }

  @override
  String get backupReplace => 'Replace';

  @override
  String get backupRestored => 'Restored from backup';

  @override
  String get backupNotStowa => 'This is not a Stowa backup';

  @override
  String get backupTooNew =>
      'A newer Stowa made this backup. Update the app first';

  @override
  String get backupFailed => 'The backup failed';

  @override
  String get folderNewBadge => 'new';

  @override
  String get aiSortingNow => 'Sorting…';

  @override
  String get aiLog => 'Request log';

  @override
  String get aiLogEmpty => 'No requests to the provider yet';

  @override
  String get aiLogCluster => 'New folders from “No folder”';

  @override
  String get aiCheckTimeout => 'The model didn’t answer in time';

  @override
  String get tgTitle => 'Your Telegram bot';

  @override
  String get tgNone => 'Not connected';

  @override
  String get tgHowTo =>
      '1. Open @BotFather in Telegram and send /⁠newbot.\n2. Name your bot and BotFather will send a token.\n3. Paste the token here.\n4. Write anything to your bot: from then on it listens only to you, and whatever you forward to it lands in Stowa.';

  @override
  String get tgConnect => 'Connect';

  @override
  String tgOwner(String name) {
    return 'Listens only to $name';
  }

  @override
  String get tgWaitingOwner => 'Write anything to the bot so it remembers you';

  @override
  String get tgOpenBot => 'Open the bot';

  @override
  String get tgDisconnect => 'Disconnect the bot';

  @override
  String get tgBadToken => 'Telegram rejected the token';

  @override
  String get tgOffline => 'Can’t reach Telegram';

  @override
  String tgPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages picked up',
      one: '$count message picked up',
    );
    return '$_temp0';
  }

  @override
  String get settingsOutside => 'From outside';

  @override
  String selCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get selClear => 'Clear selection';

  @override
  String get selAll => 'Select all';

  @override
  String get selMove => 'Move';

  @override
  String get selTag => 'Tag';

  @override
  String get selUntag => 'Untag';

  @override
  String get selDelete => 'Delete';

  @override
  String selMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes moved to “$folder”',
      one: '$count note moved to “$folder”',
    );
    return '$_temp0';
  }

  @override
  String selDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes deleted',
      one: '$count note deleted',
    );
    return '$_temp0';
  }

  @override
  String selTagged(String tag) {
    return 'Tagged #$tag';
  }

  @override
  String selUntagged(String tag) {
    return 'Removed #$tag';
  }

  @override
  String get tagPickTitle => 'Which tag';

  @override
  String get folderCanvas => 'Canvas';

  @override
  String get canvasFit => 'Fit everything';

  @override
  String get canvasNote => 'Note';

  @override
  String get canvasNoteHint => 'What to write on the canvas';

  @override
  String get graphTitle => 'Link graph';

  @override
  String get graphEmpty =>
      'No links yet. They appear when notes start sharing words or the AI links them.';

  @override
  String get graphFailed => 'The graph didn’t build';

  @override
  String copyPartlyFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files weren’t saved: the app didn’t give access',
      one: '$count file wasn’t saved: the app didn’t give access',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Map';

  @override
  String get mapEmpty =>
      'Nothing has a place yet. New notes remember where you saved them and show up here.';

  @override
  String get mapWhereAmI => 'Where am I';

  @override
  String get mapPlaceUnnamed => 'Unnamed place';

  @override
  String get placeSetting => 'Remember where it was saved';

  @override
  String get placeSettingHint =>
      'The place shows on the note and the map, and only a street-name lookup leaves the phone.';

  @override
  String panelLooking(Object what) {
    return 'Looking for: $what';
  }

  @override
  String get foundAtPlace => 'by place';

  @override
  String fileSaving(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files are being saved',
      one: '$count file is being saved',
    );
    return '$_temp0';
  }

  @override
  String get fileSavingHint =>
      'You can close the app, and delete the original once the bar is gone.';

  @override
  String get foundInFile => 'in the file';

  @override
  String get foundOnPage => 'on the page';

  @override
  String get foundInPhotoInfo => 'in photo details';

  @override
  String documentSheet(Object name) {
    return 'sheet “$name”';
  }

  @override
  String documentSlide(Object number) {
    return 'slide $number';
  }

  @override
  String documentChapter(Object number) {
    return 'chapter $number';
  }

  @override
  String get factCall => 'Call';

  @override
  String get factWrite => 'Write';

  @override
  String get factCopy => 'Copy';

  @override
  String photoTaken(Object date) {
    return 'Taken $date';
  }

  @override
  String foundInSubtitles(Object time) {
    return 'in subtitles · $time';
  }

  @override
  String foundInChapters(Object time) {
    return 'in chapters · $time';
  }

  @override
  String get foundInIngredients => 'in ingredients';

  @override
  String get foundAtAddress => 'by address';

  @override
  String get foundInHashtags => 'in hashtags';

  @override
  String get watchFromHere => 'Watch from here';

  @override
  String get pageRecipe => 'recipe';

  @override
  String get pageProduct => 'product';

  @override
  String get pageEvent => 'event';

  @override
  String get pagePlace => 'place';

  @override
  String get pageMovie => 'movie';

  @override
  String get pageBook => 'book';

  @override
  String get pageVideo => 'video';

  @override
  String get pageArticle => 'article';

  @override
  String minutesShort(Object count) {
    return '$count min';
  }

  @override
  String servings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '$count serving',
    );
    return '$_temp0';
  }

  @override
  String readingMinutes(Object count) {
    return '$count min read';
  }

  @override
  String get inStock => 'In stock';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get toShoppingList => 'To shopping list';

  @override
  String shoppingFor(Object name) {
    return 'Buy: $name';
  }

  @override
  String get shoppingReady => 'Shopping list is ready';

  @override
  String get chaptersTitle => 'Chapters';

  @override
  String get authorTags => 'Author’s tags';

  @override
  String get pageSeries => 'series';

  @override
  String get pageComic => 'comic';

  @override
  String get adultSetting => 'Show 18+';

  @override
  String get adultSettingHint =>
      'While this is off, covers and descriptions of 18+ pages stay hidden.';

  @override
  String get adultHidden =>
      'Description hidden: 18+. You can turn it on in settings.';

  @override
  String get vaultSetupTitle => 'Where to keep your notes';

  @override
  String get vaultSetupHint =>
      'Not sure what to pick? Tap “Create”: it\'s a regular folder on your phone.';

  @override
  String get vaultCreate => 'Create a vault';

  @override
  String get vaultCreateHint =>
      'A new folder in phone storage: your notes stay even if you uninstall the app.';

  @override
  String get vaultCreateButton => 'Create';

  @override
  String get vaultOpen => 'Open folder as vault';

  @override
  String get vaultOpenHint =>
      'Your old Stowa vault after a reinstall, or an Obsidian vault.';

  @override
  String get vaultOpenButton => 'Open';

  @override
  String get vaultInApp => 'Keep inside the app';

  @override
  String get vaultInAppHint =>
      'No permissions, but uninstalling the app deletes your notes.';

  @override
  String get vaultInAppButton => 'Choose';

  @override
  String get vaultInAppWarning =>
      'Your notes will live inside the app and disappear if you uninstall it. You can move them to a regular folder later in settings.';

  @override
  String get vaultInAppConfirm => 'Keep inside';

  @override
  String get vaultName => 'Vault name';

  @override
  String get vaultPlace => 'Location';

  @override
  String get vaultAccessTitle => 'File access needed';

  @override
  String get vaultAccessHint =>
      'To keep notes in a regular folder Android asks for “All files access”, but Stowa only touches its own folder.';

  @override
  String get vaultAccessGrant => 'Open settings';

  @override
  String get vaultAccessDenied =>
      'Without file access a vault in phone storage can’t work';

  @override
  String vaultMoving(int done, int total) {
    return 'Moving: $done of $total';
  }

  @override
  String vaultBuilding(int done, int total) {
    return 'Building the index: $done of $total';
  }

  @override
  String vaultMoveFailed(int count) {
    return 'Not everything moved, missing: $count. Your notes stayed where they were.';
  }

  @override
  String get vaultMissingTitle => 'Vault not found';

  @override
  String vaultMissingHint(String path) {
    return 'The folder $path is gone or Stowa lost file access. The notes in the app are safe.';
  }

  @override
  String get vaultGrantAccess => 'Grant access';

  @override
  String get vaultChooseAgain => 'Choose a folder';

  @override
  String get vaultSection => 'Vault';

  @override
  String get vaultFolder => 'Folder';

  @override
  String get vaultInsideApp => 'Inside the app';

  @override
  String get vaultMoveTo => 'Move to another folder';

  @override
  String get vaultRebuild => 'Rebuild the index';

  @override
  String get vaultSettingHint =>
      'Notes are plain .md files that Obsidian can open too.';

  @override
  String get vaultMoved => 'Vault moved';

  @override
  String get vaultRebuilt => 'Index rebuilt';

  @override
  String vaultSyncing(int done, int total) {
    return 'Syncing notes $done of $total';
  }

  @override
  String repeatIn(String folder, String date) {
    return 'Same one is in the “$folder” folder since $date';
  }

  @override
  String repeatNoFolder(String date) {
    return 'Same one is unfiled since $date';
  }

  @override
  String get settingsImport => 'Import';

  @override
  String get importTelegram => 'From Telegram';

  @override
  String get importTelegramHint =>
      'Pick the Saved Messages export folder from Telegram Desktop.';

  @override
  String importProgress(int done, int total) {
    return 'Importing $done of $total';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes imported',
      one: '$count note imported',
    );
    return '$_temp0';
  }

  @override
  String importRepeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count were already here',
      one: '$count was already here',
    );
    return '$_temp0';
  }

  @override
  String get importNotTelegram =>
      'No Telegram export in this folder: messages.html or result.json is needed';

  @override
  String importMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were left out of the export',
      one: '$count file was left out of the export',
    );
    return '$_temp0 — turn files on in the export settings and import again';
  }

  @override
  String importFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count earlier notes got their files',
      one: '$count earlier note got its files',
    );
    return '$_temp0';
  }

  @override
  String get returnChannel => 'Coming back';

  @override
  String get returnWatchTitle => 'Watch later';

  @override
  String returnVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '$count video',
    );
    return '$_temp0';
  }

  @override
  String returnArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0';
  }

  @override
  String returnMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String returnAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String returnWatchBody(String what, String minutes) {
    return '$what — $minutes';
  }

  @override
  String returnYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: 'A year ago',
    );
    return '$_temp0';
  }

  @override
  String get returnMonthAgo => 'A month ago';

  @override
  String get returnWeekAgo => 'A week ago';

  @override
  String returnDayOne(String title) {
    return '“$title”';
  }

  @override
  String returnDayMore(String title, int count) {
    return '“$title” and $count more';
  }

  @override
  String get returnOnThisDay => 'On this day';

  @override
  String get returnWeekTitle => 'Your week in Stowa';

  @override
  String returnWeekSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes this week',
      one: '$count note this week',
    );
    return '$_temp0';
  }

  @override
  String returnWeekUnopened(int count) {
    return '$count unopened';
  }

  @override
  String returnWeekUnsorted(int count) {
    return '$count without a folder';
  }

  @override
  String get returnWeekUnopenedTitle => 'Not opened yet';

  @override
  String get returnWeekUnsortedTitle => 'Without a folder';

  @override
  String returnShopTitle(String shop) {
    return 'At $shop';
  }

  @override
  String returnShopMore(String items, int count) {
    return '$items and $count more';
  }

  @override
  String get returnShopping => 'To buy';

  @override
  String get settingsReturns => 'Notifications';

  @override
  String get returnWeekSetting => 'Weekly summary';

  @override
  String get returnShoppingSetting => 'Shopping near a store';

  @override
  String get returnEveningRow => 'In the evening at';

  @override
  String get returnQuietRow => 'Quiet hours';

  @override
  String get returnWeekDayRow => 'Summary day';

  @override
  String get returnSettingsHint => 'At most one silent notification a day.';

  @override
  String returnRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get returnQuietFrom => 'Quiet from';

  @override
  String get returnQuietTo => 'Quiet until';

  @override
  String get returnWatchEmpty =>
      'The queue is empty: you’ve seen everything recent.';

  @override
  String get returnDayEmpty => 'Nothing was saved on this day before.';

  @override
  String get returnWeekEmpty => 'Nothing saved this week.';

  @override
  String get returnShoppingEmpty =>
      'Nothing to buy: every list is checked off.';

  @override
  String returnMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get returnsAskTitle => 'Bring saved notes back?';

  @override
  String get returnsAskBody =>
      'One silent notification in the evening reminds you of what you saved.';

  @override
  String get returnsAskOn => 'Turn on';

  @override
  String get returnsAskLater => 'Not now';

  @override
  String get placeRemindHome => 'Remind at home';

  @override
  String get placeRemindWork => 'Remind at work';

  @override
  String get placeRemindHere => 'Remind me here';

  @override
  String get placeRemindShop => 'Remind at a store';

  @override
  String placeRemindAt(String place) {
    return 'Remind at $place';
  }

  @override
  String get composerRemovePlace => 'No place reminder';

  @override
  String get placesTitle => 'Places';

  @override
  String get placesHome => 'Home';

  @override
  String get placesWork => 'Work';

  @override
  String get placesShops => 'Stores';

  @override
  String get placesNotSet => 'Not set';

  @override
  String placesWifi(String name) {
    return 'Wi-Fi: $name';
  }

  @override
  String get placesImHome => 'I’m home now';

  @override
  String get placesImWork => 'I’m at work now';

  @override
  String get placesImShop => 'I’m at a store — save it';

  @override
  String placesGuessHome(String name) {
    return 'Looks like home is $name';
  }

  @override
  String placesGuessWork(String name) {
    return 'Looks like work is $name';
  }

  @override
  String get placesRemove => 'Remove';

  @override
  String get placesShopName => 'Store name';

  @override
  String get placesSave => 'Save';

  @override
  String get placesNoFix =>
      'Couldn’t find where you are. Check that location is on and allowed for Stowa.';

  @override
  String get placesPermissionTitle => 'Location “all the time” is needed';

  @override
  String get placesPermissionBody =>
      'To remind you at a place, Stowa uses your location in the background, even when the app is closed: allow location “all the time” for this.';

  @override
  String get placesPermissionAllow => 'Allow';

  @override
  String get placesHint =>
      'Write “remind me at the pharmacy” and Stowa will remind you there.';

  @override
  String placesShopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '$count store',
    );
    return '$_temp0';
  }

  @override
  String get itemRemindTime => 'At a time';

  @override
  String get itemPlaceChange => 'Another place';

  @override
  String get placesMissingHome =>
      'Home isn’t set yet: Stowa will remind you once you set it in Places';

  @override
  String get placesMissingWork =>
      'Work isn’t set yet: Stowa will remind you once you set it in Places';

  @override
  String get placesMissingShop => 'No stores yet: save at least one in Places';

  @override
  String get placeChannel => 'Place reminders';

  @override
  String get remindPlaceNeedsAlways =>
      'To remind you at a place, Stowa uses your location in the background, even when the app is closed';

  @override
  String get lookColor => 'Color';

  @override
  String homeFoldersMore(Object count) {
    return '$count more';
  }

  @override
  String homeChecksMore(Object count) {
    return '$count more';
  }

  @override
  String get catalogTitle => 'Catalog';

  @override
  String get catalogExpand => 'Expand all';

  @override
  String get catalogCollapse => 'Collapse all';

  @override
  String get catalogOpenFolder => 'Open folder';

  @override
  String foldersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '$count folder',
    );
    return '$_temp0';
  }

  @override
  String readerOpen(Object count) {
    return 'Read · $count min';
  }

  @override
  String get readerOriginal => 'Original';

  @override
  String get readerQuote => 'Quote';

  @override
  String get readerCopy => 'Copy';

  @override
  String get readerNote => 'Note';

  @override
  String get readerNoteHint => 'Note for this quote';

  @override
  String get readerRemove => 'Remove';

  @override
  String get readerRemoved => 'Quote removed';

  @override
  String get readerGone => 'Original removed · copy saved';

  @override
  String get readerNoCopy =>
      'The article text wasn\'t saved. You can open it on the site.';

  @override
  String get readerImageOff => 'Image not saved';

  @override
  String get highlightsTitle => 'Quotes';

  @override
  String get linkGone => 'Link no longer opens';

  @override
  String get deadLinksTitle => 'Broken links';

  @override
  String get deadLinksAbout =>
      'Once a week Stowa checks your links and lists pages the site removed here.';

  @override
  String get deadLinksEmpty => 'All links open';

  @override
  String get deadLinksCheck => 'Check now';

  @override
  String get deadLinksChecking => 'Checking links…';

  @override
  String get deadLinksKeep => 'Keep';

  @override
  String get deadLinksDelete => 'Delete';

  @override
  String get deadLinksDeleted => 'Note moved to trash';

  @override
  String deadLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count don\'t open',
      one: '$count doesn\'t open',
    );
    return '$_temp0';
  }

  @override
  String get articleImages => 'Article images';

  @override
  String get articleImagesAbout =>
      'Download on Wi-Fi to read articles with images offline';

  @override
  String get foundInArticle => 'in the article';

  @override
  String get foundInQuote => 'in a quote';

  @override
  String get startOpen => 'Open on launch';

  @override
  String get startHome => 'Home';

  @override
  String get startLast => 'Last note';

  @override
  String get startRandom => 'Random note';

  @override
  String get startHint =>
      'The last note picks up where you left off, a random one brings back something you saved.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Same as system';

  @override
  String get themeByTime => 'By time of day';

  @override
  String themeByTimeHint(String from, String until) {
    return 'Dark from $from to $until';
  }

  @override
  String get appearanceColor => 'Color';

  @override
  String get colorGraphite => 'Graphite';

  @override
  String get colorCustom => 'Custom color';

  @override
  String get colorFromWallpaper => 'From wallpaper';

  @override
  String get colorIntensity => 'Intensity';

  @override
  String get intensityVibrant => 'Vivid';

  @override
  String get intensityFaithful => 'Exact';

  @override
  String get intensityHint =>
      'Vivid tints the background too, Exact keeps it gray.';

  @override
  String get wallpaperColors => 'Wallpaper colors';

  @override
  String get wallpaperColorsHint => 'The theme follows your phone wallpaper';

  @override
  String get amoledTitle => 'Black background';

  @override
  String get amoledHint => 'Pure black for AMOLED screens, saves battery';

  @override
  String get pickerApply => 'Done';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorAmber => 'Amber';

  @override
  String get colorLime => 'Lime';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorViolet => 'Violet';

  @override
  String get colorRose => 'Rose';

  @override
  String get folderNewInside => 'New folder inside';

  @override
  String get folderMoveTo => 'Move to…';

  @override
  String get folderMoveTop => 'To the top';

  @override
  String get folderMoveNone =>
      'Nowhere to move: folders nest up to three levels';

  @override
  String get historyTitle => 'History';

  @override
  String get historyNow => 'Now';

  @override
  String get historyHint =>
      'The earlier text is kept when you edit a note after a break.';

  @override
  String get historyNoChanges => 'Same text';

  @override
  String get historyText => 'Text';

  @override
  String get historyDiff => 'Vs. now';

  @override
  String get historyDiffHint =>
      'Struck through: in this version. Highlighted: added since';

  @override
  String get historyRestore => 'Restore this version';

  @override
  String get historyRestored => 'Version restored';

  @override
  String get sortByColor => 'By color';

  @override
  String qrWifi(String network) {
    return 'Wi-Fi “$network”';
  }

  @override
  String get qrCopyPassword => 'Copy Wi-Fi password';

  @override
  String get qrPasswordCopied => 'Password copied';

  @override
  String get qrOpenLink => 'Open the link from the QR code';

  @override
  String get qrCopyText => 'Copy the QR code text';

  @override
  String get foundInQr => 'in a QR code';

  @override
  String documentPage(String number) {
    return 'page $number';
  }

  @override
  String get titleDateSetting => 'Photo and video names';

  @override
  String get titleDateShot => 'By date taken';

  @override
  String get titleDateSaved => 'By date saved';

  @override
  String get titleDateHint =>
      'Photos and videos without a caption get a date in their name.';

  @override
  String get factPassword => 'Password ••••••';

  @override
  String factPasswordFor(String network) {
    return 'Wi-Fi “$network” ••••••';
  }

  @override
  String get factCopyPassword => 'Copy password';

  @override
  String factCard(String last) {
    return 'Card ••$last';
  }

  @override
  String get factCopyCard => 'Copy card number';

  @override
  String factPromo(String code) {
    return 'Promo code $code';
  }

  @override
  String get factCopyPromo => 'Copy promo code';

  @override
  String get factTrack => 'Track parcel';

  @override
  String get factOnMap => 'Open in maps';

  @override
  String get workEndRow => 'Work ends at';

  @override
  String get toChecklist => 'Make a shopping list';

  @override
  String get toChecklistHint => 'Turn items into checkboxes';

  @override
  String get toChecklistDone => 'Shopping list ready';

  @override
  String folderTotal(String sum) {
    return 'Total $sum';
  }

  @override
  String get smartSave => 'Smart folder';

  @override
  String smartSaved(String name) {
    return 'Smart folder “$name” is on the home screen';
  }

  @override
  String get smartEmpty => 'Nothing matches this search yet';

  @override
  String get smartDelete => 'Delete smart folder';

  @override
  String smartDeleted(String name) {
    return 'Smart folder “$name” deleted, notes are untouched';
  }

  @override
  String suggestSite(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '$count link',
    );
    return '$_temp0 from $site without a folder';
  }

  @override
  String suggestScreenshots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count screenshots',
      one: '$count screenshot',
    );
    return '$_temp0 without a folder';
  }

  @override
  String suggestVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '$count video',
    );
    return '$_temp0 without a folder';
  }

  @override
  String suggestFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0 without a folder';
  }

  @override
  String suggestVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voice notes',
      one: '$count voice note',
    );
    return '$_temp0 without a folder';
  }

  @override
  String suggestSiteBody(String name) {
    return 'Make a folder “$name”? New links from this site will go there on their own.';
  }

  @override
  String suggestBody(String name) {
    return 'Make a folder “$name” and move them there?';
  }

  @override
  String get suggestYes => 'Make it';

  @override
  String get suggestNo => 'No thanks';

  @override
  String suggestDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return 'Folder “$name”: $_temp0';
  }

  @override
  String get suggestScreenshotsName => 'Screenshots';

  @override
  String get suggestVideosName => 'Videos';

  @override
  String get suggestFilesName => 'Files';

  @override
  String get suggestVoicesName => 'Voice notes';

  @override
  String get ruleIfPage => 'page is a';

  @override
  String get ruleIfPriceAbove => 'price over';

  @override
  String get ruleIfPriceBelow => 'price under';

  @override
  String get ruleValuePrice => 'Amount, e.g. 1000';

  @override
  String rulePriceAboveValue(String value) {
    return 'over $value';
  }

  @override
  String rulePriceBelowValue(String value) {
    return 'under $value';
  }

  @override
  String get ruleThenRemind => 'remind';

  @override
  String get remindHourBefore => 'an hour before';

  @override
  String get remindDayBefore => 'a day before';

  @override
  String get remindWeekBefore => 'a week before';

  @override
  String codeWait(Object seconds) {
    return 'Wait $seconds s';
  }

  @override
  String get codeFingerprint => 'Fingerprint';

  @override
  String get codeErase => 'Erase';

  @override
  String get codeDone => 'Done';

  @override
  String get codeWrong => 'Wrong code';

  @override
  String get codeCreateTitle => 'Create a code';

  @override
  String get codeRepeatTitle => 'Repeat the code';

  @override
  String get codeCreateHint =>
      '6 to 12 digits: if you forget the code, hidden notes are gone for good.';

  @override
  String get codeMismatch => 'Codes don\'t match. Create it again';

  @override
  String get hiddenOpenReason => 'Open hidden folders';

  @override
  String get hiddenOpenTitle => 'Code for hidden folders';

  @override
  String get codeForgot => 'Forgot the code';

  @override
  String get codeOldTitle => 'Current code';

  @override
  String get codeNewTitle => 'New code';

  @override
  String get codeChanged => 'Code changed';

  @override
  String get codeForgetTitle => 'Remove the code?';

  @override
  String get codeForgetText =>
      'The lock turns off and hidden folders are erased together with their notes. They can\'t be brought back.';

  @override
  String get codeForgetAction => 'Remove code and erase hidden';

  @override
  String folderHidden(Object name) {
    return 'Folder “$name” is hidden';
  }

  @override
  String folderUnhidden(Object name) {
    return 'Folder “$name” is visible again';
  }

  @override
  String get lockReason => 'Unlock Stowa';

  @override
  String get lockTitle => 'Enter the code';

  @override
  String get codeEnterTitle => 'Enter the code';

  @override
  String get closeAfterNow => 'Right away';

  @override
  String get closeAfterMinute => 'After 1 minute';

  @override
  String closeAfterMinutes(Object minutes) {
    return 'After $minutes minutes';
  }

  @override
  String get privacySection => 'Privacy';

  @override
  String get codeCreateRow => 'Create a code';

  @override
  String get appLockRow => 'Code on launch';

  @override
  String get fingerprintRow => 'Fingerprint';

  @override
  String get closeAfterRow => 'Lock again';

  @override
  String get hiddenCloseRow => 'Close hidden folders';

  @override
  String get hiddenOpenRow => 'Open hidden folders';

  @override
  String get codeChangeRow => 'Change code';

  @override
  String get privacyHint =>
      'Hidden folders are encrypted and can\'t be read without the code.';

  @override
  String get markdownExport => 'Export to Markdown';

  @override
  String get markdownNoVault => 'Choose a vault folder first';

  @override
  String get markdownHiddenAsk => 'Export hidden folders too?';

  @override
  String get markdownHiddenHint =>
      'Hidden notes will become plain files. Anyone with this folder can read them.';

  @override
  String get markdownWithoutHidden => 'Without hidden';

  @override
  String get markdownWithHidden => 'With hidden';

  @override
  String markdownDone(Object path) {
    return 'Exported to $path';
  }

  @override
  String get markdownFailed => 'Couldn\'t write to this folder';

  @override
  String get folderUnhide => 'Unhide';

  @override
  String get folderHide => 'Hide folder';

  @override
  String get folderHiddenMark => 'hidden';

  @override
  String get hiddenFolders => 'Hidden folders';

  @override
  String get hiddenReminder => 'Reminder from a hidden folder';

  @override
  String get aiFirst => 'AI goes first';

  @override
  String get aiFirstHint => 'The model also checks what was sorted without it.';

  @override
  String get composerHintNoSearch => 'Drop anything';

  @override
  String get returnsOff => 'Off';

  @override
  String get crashSetting => 'Error reports';

  @override
  String get crashSettingHint =>
      'The developer gets the error and your phone model, never your notes or file names.';

  @override
  String get vaultInFiles => 'Files → Stowa';

  @override
  String get vaultFilesHint =>
      'Notes are plain .md files that you can see in the Files app.';

  @override
  String get itemDateChange => 'Change date';

  @override
  String get itemDateNow => 'Now';

  @override
  String get itemDatePick => 'Pick a day and time';

  @override
  String get itemDateChanged => 'Date changed';

  @override
  String get propertiesTitle => 'Properties';

  @override
  String propertiesMore(Object count) {
    return '$count more';
  }

  @override
  String get propertiesLess => 'Show less';

  @override
  String get propertyAdd => 'Add property';

  @override
  String get propertyNew => 'New property';

  @override
  String get propertyEdit => 'Property';

  @override
  String get propertyNameHint => 'Name';

  @override
  String get propertyValueHint => 'Value';

  @override
  String get propertyListHint => 'One item per line';

  @override
  String get propertyKindText => 'Text';

  @override
  String get propertyKindList => 'List';

  @override
  String get propertyKindNumber => 'Number';

  @override
  String get propertyKindCheckbox => 'Checkbox';

  @override
  String get propertyKindDate => 'Date';

  @override
  String get propertyNameTaken => 'This property already exists';

  @override
  String get propertyNumberWrong => 'Enter a number';

  @override
  String get propertyDatePick => 'Pick a day';

  @override
  String get propertyDelete => 'Delete property';

  @override
  String get propertyRemoved => 'Property deleted';

  @override
  String get propertyOtherHint => 'This value can be changed in the note file.';

  @override
  String get propertyYes => 'Yes';

  @override
  String get propertyNo => 'No';

  @override
  String get lookSuggested => 'Match the name';

  @override
  String get lookPopular => 'Popular';

  @override
  String get lookAll => 'All icons';

  @override
  String get iconsNone => 'No such icon, try another word.';

  @override
  String get placeKindHome => 'Home';

  @override
  String get placeKindWork => 'Work';

  @override
  String get placeKindStudy => 'Study';

  @override
  String get placeKindShop => 'Store';

  @override
  String get placeKindPharmacy => 'Pharmacy';

  @override
  String get placeKindFood => 'Cafés and restaurants';

  @override
  String get placeKindSport => 'Sport';

  @override
  String get placeKindGuests => 'Friends and family';

  @override
  String get placeKindOther => 'Other';

  @override
  String get placeRemindStudy => 'Remind at school';

  @override
  String get placeRemindPharmacy => 'Remind at a pharmacy';

  @override
  String get placeRemindFood => 'Remind at a café';

  @override
  String get placeRemindSport => 'Remind at the gym';

  @override
  String get placeRemindGuests => 'Remind when visiting';

  @override
  String get placeRemindOther => 'Remind at a place';

  @override
  String placeRemindDay(String place, String day) {
    return '$place · $day';
  }

  @override
  String get dayToday => 'today';

  @override
  String get dayTomorrow => 'tomorrow';

  @override
  String get placesMissingKind =>
      'No such place yet: I’ll remind you once you add it in Places';

  @override
  String get placesAdd => 'Add a place';

  @override
  String get placesEmpty =>
      'No places yet: add home, work, a favourite café or a friend.';

  @override
  String get placeNewTitle => 'New place';

  @override
  String get placeEditTitle => 'Place';

  @override
  String get placeNameHint => 'Name it: Uni, Sasha, Andy’s';

  @override
  String get placeKindTitle => 'What is it';

  @override
  String get placeWhereTitle => 'Where';

  @override
  String get placeHereNow => 'I’m here now';

  @override
  String get placeMapHint =>
      'Move the map: the place is where the centre dot is.';

  @override
  String get placeKindMore => 'Find or create';

  @override
  String get placeKindSearchHint => 'Find a type or name your own';

  @override
  String placeKindCreate(String name) {
    return 'Create “$name”';
  }

  @override
  String get placeIcon => 'Icon';

  @override
  String get lineLanguageHint =>
      'I can\'t read times in words in this language — write digits: 14:30';

  @override
  String get lineLanguageHide => 'Hide';

  @override
  String get placeSearchHint => 'Find an address or place';

  @override
  String get placeSearchNone => 'Nothing found';

  @override
  String get placeMapEmpty =>
      'Find an address or press and hold the map to drop a pin';

  @override
  String get placeMapMove => 'Press and hold the map to move the pin';

  @override
  String get placePointMoved => 'Pin moved';

  @override
  String get placeNoPoint => 'No pin yet';

  @override
  String get placeKindOwn => 'Custom type';

  @override
  String placeRadiusValue(int meters) {
    return '$meters m';
  }

  @override
  String get placeRadiusTitle => 'Reminder radius';

  @override
  String get relatedInText => 'linked in the text';

  @override
  String get relatedBacklink => 'links here';

  @override
  String get relatedManual => 'linked by you';

  @override
  String relatedAi(String reason) {
    return 'AI: $reason';
  }

  @override
  String get relatedAiPlain => 'linked by AI';

  @override
  String get relatedUnlink => 'Remove link';

  @override
  String get relatedUnlinked => 'Link removed';

  @override
  String get linkAdd => 'Link a note';

  @override
  String get linkAddShort => 'Link';

  @override
  String get linkSearchHint => 'Find a note by words';

  @override
  String get linkNone => 'No such note';

  @override
  String linkAdded(String title) {
    return 'Linked with “$title”';
  }

  @override
  String linkMissing(String title) {
    return 'There\'s no note “$title”';
  }

  @override
  String get settingsCatalog => 'Storage';

  @override
  String get settingsLook => 'Look';

  @override
  String get settingsHelpers => 'Sorting and notifications';

  @override
  String get settingsCopies => 'Backups';

  @override
  String get vaultsSection => 'Vaults';

  @override
  String get vaultOpenNow => 'Open';

  @override
  String get vaultAdd => 'Add a vault';

  @override
  String get vaultAddNew => 'Create new';

  @override
  String get vaultAddNewHint => 'An empty folder for new notes';

  @override
  String get vaultAddOpen => 'Open a folder';

  @override
  String get vaultAddOpenHint => 'An earlier Stowa vault or an Obsidian vault';

  @override
  String get vaultsHint =>
      'Tap another vault to open it; reminders come only from the open one.';

  @override
  String get vaultFolderGone => 'Folder not found';

  @override
  String get vaultForget => 'Remove from the list';

  @override
  String get vaultForgetHint => 'The files stay in the folder';

  @override
  String get vaultForgotten =>
      'Vault removed from the list; the files are still there';

  @override
  String get vaultOpenIt => 'Open';

  @override
  String get vaultAlreadyOpen => 'This vault is already open';

  @override
  String vaultForeignAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '“$name” has $_temp0 and no notes among them';
  }

  @override
  String vaultForeignMany(String name, int count) {
    return '“$name” has more than $count files and no notes among them';
  }

  @override
  String get vaultForeignOpen => 'Make it a vault anyway';

  @override
  String get vaultForeignOpenHint => 'Every file becomes a separate file note';

  @override
  String get vaultHasNotes => 'This folder already has notes';

  @override
  String get vaultOpenSeparately => 'Open as a separate vault';

  @override
  String get vaultOpenSeparatelyHint => 'The current one stays in the list';

  @override
  String get vaultMergeHere => 'Move here and merge';

  @override
  String get vaultMergeHereHint => 'Notes from both end up in one folder';

  @override
  String vaultSwitching(String name) {
    return 'Opening “$name”';
  }

  @override
  String get vaultChangeFolder => 'Change folder';

  @override
  String vaultAllCount(int count) {
    return 'All vaults · $count';
  }

  @override
  String get syncTitle => 'Stowa Sync';

  @override
  String get syncPaid => 'Paid';

  @override
  String get syncSoon => 'Coming soon';

  @override
  String get syncAbout =>
      'Your notes will stay the same on your phone, tablet and computer by themselves.';

  @override
  String get syncLater =>
      'The subscription will arrive in one of the next updates.';

  @override
  String get syncOk => 'Got it';

  @override
  String get itemPin => 'Pin';

  @override
  String get itemUnpin => 'Unpin';

  @override
  String get itemPinned => 'Pinned to the top of Home';

  @override
  String get itemUnpinned => 'Unpinned';

  @override
  String get homePinned => 'Pinned';

  @override
  String homePinnedMore(Object count) {
    return '$count more';
  }

  @override
  String get homePinnedLess => 'Show less';

  @override
  String get catalogReorderHint =>
      'Hold a folder and drag it: Home shows folders in the same order.';

  @override
  String linkCreate(Object title) {
    return 'Create note “$title”';
  }

  @override
  String get linkCreateAction => 'Create';

  @override
  String homeMoreLines(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more lines',
      one: '$count more line',
    );
    return '$_temp0';
  }

  @override
  String get edgeTitle => 'At hand';

  @override
  String get edgeSwitch => 'Spines at the edge';

  @override
  String get edgeSwitchHint =>
      'Pinned notes wait at the screen edge, and a tap opens them over any app.';

  @override
  String get edgePlace => 'Where';

  @override
  String get edgeLook => 'Look and place';

  @override
  String get edgeDragHint => 'Drag the spines on the phone up or down.';

  @override
  String get edgeLeft => 'Left';

  @override
  String get edgeRight => 'Right';

  @override
  String get edgeHeight => 'Height on screen';

  @override
  String get edgeHigher => 'higher';

  @override
  String get edgeMiddle => 'middle';

  @override
  String get edgeLower => 'lower';

  @override
  String get edgeSize => 'Size';

  @override
  String get edgeThin => 'thin';

  @override
  String get edgeNormal => 'regular';

  @override
  String get edgeLarge => 'large';

  @override
  String get edgeAlpha => 'Visibility';

  @override
  String get edgeHideVideo => 'Hide in full-screen video';

  @override
  String get edgeHideVideoHint =>
      'While a video or game is full screen, the spines stay out of the way.';

  @override
  String get edgeOff => 'Off';

  @override
  String get edgeRecent => 'Recent';

  @override
  String get edgeOpenApp => 'Open Stowa';

  @override
  String get edgeStick => 'Pin as a sticker';

  @override
  String get edgeSpinesSetup => 'Set up the spines';

  @override
  String get edgeUnstick => 'Remove sticker';

  @override
  String get edgeNearby => 'Nearby';

  @override
  String get suggestPaste => 'Paste from clipboard';

  @override
  String get edgeGestures => 'Gestures';

  @override
  String get edgeGestureSwipe => 'Swipe down to type';

  @override
  String get edgeGestureSwipeHint => 'The line opens with the keyboard ready.';

  @override
  String get edgeGestureHold => 'Hold for a voice note';

  @override
  String get edgeGestureHoldHint =>
      'Recording keeps going without your finger until you tap Save.';

  @override
  String get edgeGestureDouble => 'Double tap for the last note';

  @override
  String get edgeGestureDoubleHint =>
      'A single tap then reacts a little later.';

  @override
  String get edgeVoiceChannel => 'Voice recording';

  @override
  String get edgeVoiceNow => 'Recording a voice note';

  @override
  String get importSummary =>
      'Telegram, Google Keep, bookmarks, Obsidian, mymind';

  @override
  String get importKeep => 'From Google Keep';

  @override
  String get importBookmarks => 'Browser bookmarks';

  @override
  String get importObsidian => 'From Obsidian';

  @override
  String get importMymind => 'From mymind';

  @override
  String get importScreenHint =>
      'Unzip the export on your phone and pick its folder; for bookmarks, pick the .html file.';

  @override
  String get importNotKeep =>
      'No Google Keep notes in this folder: pick the Keep folder from Google Takeout';

  @override
  String get importNotBookmarks =>
      'This isn\'t a bookmarks file: export bookmarks from your browser as .html';

  @override
  String get importNotObsidian => 'No .md notes in this folder';

  @override
  String get importNotMymind => 'No cards.csv from mymind in this folder';

  @override
  String importFilesNotFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files not found',
      one: '$count file not found',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsHelp => 'Help';

  @override
  String get feedbackRow => 'Report a problem';

  @override
  String get feedbackRowHint => 'A bug, an idea or a question, right from here';

  @override
  String get supportRow => 'Email support';

  @override
  String get feedbackKindBug => 'Bug';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindQuestion => 'Question';

  @override
  String get feedbackField => 'What happened and what you did just before';

  @override
  String get feedbackAttach => 'Attach app version and phone model';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackHint =>
      'Your message comes to us. Leave an email if you want a reply.';

  @override
  String get feedbackEmail => 'Email for a reply, if you want one';

  @override
  String get feedbackSentTitle => 'Sent, thank you';

  @override
  String feedbackSentReply(String email) {
    return 'We\'ll reply to $email.';
  }

  @override
  String get feedbackSentQuiet =>
      'You didn\'t leave an email, so we can\'t reply, but we\'ll read it.';

  @override
  String get feedbackAgain => 'Write another';

  @override
  String get feedbackFailed =>
      'Didn\'t send. Check your connection and tap again.';

  @override
  String get feedbackTooMany =>
      'Too many messages from this phone today. Try tomorrow or use the email in Settings.';

  @override
  String get feedbackBadEmail => 'The email looks wrong, check the address.';

  @override
  String get kindsCanvas => 'Canvases';

  @override
  String get kindsBase => 'Bases';

  @override
  String get kindCanvas => 'Canvas';

  @override
  String get kindBase => 'Base';

  @override
  String get canvasNew => 'New canvas';

  @override
  String get baseNew => 'New base';

  @override
  String get canvasDefaultName => 'Untitled';

  @override
  String get baseDefaultName => 'Untitled';

  @override
  String canvasCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '$count card',
      zero: 'no cards',
    );
    return '$_temp0';
  }

  @override
  String baseViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count views',
      one: '$count view',
    );
    return '$_temp0';
  }

  @override
  String get canvasAdd => 'Add';

  @override
  String get canvasAddText => 'Text';

  @override
  String get canvasAddNote => 'Note';

  @override
  String get canvasAddLink => 'Link';

  @override
  String get canvasAddGroup => 'Group';

  @override
  String get canvasEdit => 'Edit';

  @override
  String get canvasConnect => 'Connect';

  @override
  String get canvasColor => 'Color';

  @override
  String get canvasDelete => 'Delete';

  @override
  String get canvasDeleted => 'Card deleted';

  @override
  String get canvasEdgeDeleted => 'Arrow deleted';

  @override
  String get canvasEdgeLabel => 'Label';

  @override
  String get canvasConnectHint => 'Tap the card to draw an arrow to';

  @override
  String get canvasEmpty => 'Empty canvas. Double-tap to add a card.';

  @override
  String get canvasBroken =>
      'The canvas file is damaged, so Stowa leaves it alone. Open it in Obsidian.';

  @override
  String get canvasTextHint => 'Card text';

  @override
  String get canvasLinkHint => 'Link address';

  @override
  String get canvasGroupHint => 'Group label';

  @override
  String canvasMissingFile(String name) {
    return 'File not found: $name';
  }

  @override
  String get canvasNoColor => 'No color';

  @override
  String get canvasDone => 'Done';

  @override
  String get canvasPickNote => 'Which note to put on the canvas';

  @override
  String get baseUnsupported =>
      'Stowa didn\'t understand some conditions and skipped them.';

  @override
  String get baseBroken => 'The base file is damaged. Open it in Obsidian.';

  @override
  String get baseEmpty => 'No notes match.';

  @override
  String get baseMapAsList => 'The map view is shown as a list.';

  @override
  String get baseColName => 'Name';

  @override
  String get baseColCreated => 'Created';

  @override
  String get baseColModified => 'Modified';

  @override
  String get baseColFolder => 'Folder';

  @override
  String get baseColTags => 'Tags';

  @override
  String get baseColPath => 'Path';

  @override
  String get baseColLinks => 'Links';

  @override
  String baseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return '$_temp0';
  }

  @override
  String get baseNoGroup => 'No value';

  @override
  String get documentNew => 'Canvas or base';

  @override
  String get kindDrawing => 'Drawing';

  @override
  String get kindsDrawing => 'Drawings';

  @override
  String get drawingTexts => 'Text in drawing';

  @override
  String get drawingTextCopied => 'Text copied';

  @override
  String get drawingEditInObsidian => 'You can edit this drawing in Obsidian';

  @override
  String get drawingUnreadable =>
      'Couldn\'t read this drawing, open it in Obsidian';

  @override
  String drawingTextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '$count label',
    );
    return '$_temp0';
  }

  @override
  String get cmdCanvas => 'canvas';

  @override
  String get cmdBase => 'base';

  @override
  String get cmdCanvasHint => 'A new canvas with this name, opens right away';

  @override
  String get cmdBaseHint =>
      'A new base with the folder’s notes, opens right away';

  @override
  String get baseSort => 'Sort';

  @override
  String get baseGroup => 'Group';

  @override
  String get baseFilter => 'Filter';

  @override
  String get baseProperties => 'Properties';

  @override
  String get baseSearch => 'Search';

  @override
  String get baseSearchHint => 'Search this base';

  @override
  String get baseCreate => 'New';

  @override
  String baseShown(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get baseSortAdd => 'Add sort';

  @override
  String get baseAscending => 'Ascending';

  @override
  String get baseDescending => 'Descending';

  @override
  String get baseGroupNone => 'No grouping';

  @override
  String get baseFilterAll => 'All views';

  @override
  String get baseFilterThis => 'This view';

  @override
  String get baseFilterEmpty => 'No conditions, every note is shown.';

  @override
  String get baseJoinAll => 'All of the following';

  @override
  String get baseJoinAny => 'Any of the following';

  @override
  String get baseJoinNone => 'None of the following';

  @override
  String get baseFilterAdd => 'Add condition';

  @override
  String get baseFilterAddGroup => 'Add group';

  @override
  String get baseMoveToAll => 'Move to all views';

  @override
  String get baseMoveToThis => 'Move to this view';

  @override
  String get baseExpression => 'Expression';

  @override
  String get baseValue => 'Value';

  @override
  String get baseOpIs => 'is';

  @override
  String get baseOpIsNot => 'is not';

  @override
  String get baseOpContains => 'contains';

  @override
  String get baseOpNotContains => 'does not contain';

  @override
  String get baseOpStarts => 'starts with';

  @override
  String get baseOpEnds => 'ends with';

  @override
  String get baseOpEmpty => 'is empty';

  @override
  String get baseOpNotEmpty => 'is not empty';

  @override
  String get baseOpGreater => 'is greater than';

  @override
  String get baseOpAtLeast => 'is at least';

  @override
  String get baseOpLess => 'is less than';

  @override
  String get baseOpAtMost => 'is at most';

  @override
  String get baseOpHasTag => 'has tag';

  @override
  String get baseOpNotHasTag => 'does not have tag';

  @override
  String get baseOpInFolder => 'is in folder';

  @override
  String get baseOpNotInFolder => 'is not in folder';

  @override
  String get baseOpHasLink => 'links to';

  @override
  String get baseFormulaAdd => 'Add formula';

  @override
  String get baseFormulaName => 'Name';

  @override
  String baseFormulaError(String what) {
    return 'Not understood: $what';
  }

  @override
  String get baseFormulaEdit => 'Edit formula';

  @override
  String get baseFormulaDelete => 'Delete formula';

  @override
  String get baseRename => 'Rename';

  @override
  String get baseRemove => 'Remove';

  @override
  String get baseColumnHide => 'Hide column';

  @override
  String get baseShownProps => 'Shown';

  @override
  String get baseOtherProps => 'Other properties';

  @override
  String get baseSummary => 'Summary';

  @override
  String get baseSummaryNone => 'No summary';

  @override
  String get baseSumAverage => 'Average';

  @override
  String get baseSumMedian => 'Median';

  @override
  String get baseSumMin => 'Min';

  @override
  String get baseSumMax => 'Max';

  @override
  String get baseSumSum => 'Sum';

  @override
  String get baseSumRange => 'Range';

  @override
  String get baseSumStddev => 'Std. deviation';

  @override
  String get baseSumEarliest => 'Earliest';

  @override
  String get baseSumLatest => 'Latest';

  @override
  String get baseSumChecked => 'Checked';

  @override
  String get baseSumUnchecked => 'Unchecked';

  @override
  String get baseSumEmpty => 'Empty';

  @override
  String get baseSumFilled => 'Filled';

  @override
  String get baseSumUnique => 'Unique';

  @override
  String get baseViewAdd => 'Add view';

  @override
  String get baseViewLayout => 'Layout';

  @override
  String get baseViewCopy => 'Duplicate';

  @override
  String get baseViewDelete => 'Delete view';

  @override
  String get baseViewSettings => 'View settings';

  @override
  String get baseLayoutTable => 'Table';

  @override
  String get baseLayoutCards => 'Cards';

  @override
  String get baseLayoutList => 'List';

  @override
  String get baseLayoutKanban => 'Board';

  @override
  String get baseLayoutMap => 'Map';

  @override
  String get baseLimit => 'Result limit';

  @override
  String get baseLimitNone => 'No limit';

  @override
  String get baseImage => 'Image property';

  @override
  String get baseImageNone => 'No image';

  @override
  String get baseCardSize => 'Card size';

  @override
  String get baseImageRatio => 'Image aspect ratio';

  @override
  String get baseImageFitCover => 'Crop to fill';

  @override
  String get baseImageFitContain => 'Fit whole';

  @override
  String get baseKanbanNeedsGroup =>
      'Pick a property under Group to build the columns.';

  @override
  String get baseUntitled => 'Untitled';

  @override
  String get baseColExt => 'File type';

  @override
  String get baseSectionNotes => 'Note properties';

  @override
  String get baseSectionFile => 'File';

  @override
  String get folderCreateInside => 'Create inside';

  @override
  String get folderTileFolder => 'Folder';

  @override
  String get folderTileCanvas => 'Canvas';

  @override
  String get folderTileBase => 'Base';

  @override
  String get folderEdit => 'Name and look';

  @override
  String get startStow => 'Type anything and tap “Stow”.';

  @override
  String get startSearch =>
      'The same line searches: type a word from your note.';

  @override
  String get startRemind => 'A time in the text is already a reminder.';

  @override
  String get startFolder =>
      'The @ sign puts a note into a folder, new or existing.';

  @override
  String get startTag =>
      'The # sign adds a tag that makes the note easy to find.';

  @override
  String get startCommands => 'The / sign opens commands: list, task, canvas.';

  @override
  String get startTry => 'Try it';

  @override
  String get startSkip => 'Skip';

  @override
  String get startRemindExample => 'Call mom tomorrow at 10';

  @override
  String get startFolderExample => '@Shopping ';

  @override
  String get startTagExample => '#idea ';

  @override
  String get lineExplainTag => 'Type a word: #idea, #work';

  @override
  String get lineExplainFolder =>
      'Type a name: I\'ll pick it if it exists, or create it';

  @override
  String get tipNoteBar => 'Below: remind, tag, another folder and share.';

  @override
  String get tipLongPress =>
      'Press and hold a note or folder to select several and delete them at once.';

  @override
  String get tipCatalog => 'Press and drag a folder to change the order.';

  @override
  String get tipFolderMenu =>
      'The three dots on top: a folder inside, canvas, base, name and color.';

  @override
  String get tipSort =>
      '“Sort” shows notes one by one, and you put each into a folder.';

  @override
  String get tipCanvas => 'Double-tap an empty spot to add a card.';

  @override
  String get tipBase => 'Icons on top: sort, group, filter, columns, search.';

  @override
  String get tipAiKey =>
      'You get a key from an AI provider, openrouter.ai has free models.';

  @override
  String get tipEdge =>
      'Spines are thin tabs at the screen edge, pull them inward.';

  @override
  String get tipClose => 'Got it';

  @override
  String get hintsToggle => 'Tips';

  @override
  String get hintsRestart => 'Restart the tour';

  @override
  String get hintsRestarted => 'The tour will start on the home screen';

  @override
  String get attachmentsSection => 'Attachments';

  @override
  String get attachmentsShared => 'In a shared folder';

  @override
  String get attachmentsNear => 'Next to the note';

  @override
  String get attachmentsSub => 'In a subfolder next to the note';

  @override
  String get attachmentsRoot => 'In the vault root';

  @override
  String get attachmentsHint =>
      'Applies to new photos and files, old ones stay where they are.';

  @override
  String get attachmentsWithObsidian => 'The same setting as in Obsidian';

  @override
  String get attachmentsNameLabel => 'Folder name';

  @override
  String get attachmentsNameBad =>
      'This name won\'t work: no dot at the start and no “..”.';

  @override
  String get attachmentsObsidianBroken =>
      'Obsidian settings can\'t be read, the choice wasn\'t saved.';

  @override
  String get codeCopy => 'Copy code';

  @override
  String get codeCopied => 'Copied';

  @override
  String codeShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show all · $count lines',
      one: 'Show all · $count line',
    );
    return '$_temp0';
  }

  @override
  String get codeCollapse => 'Collapse';

  @override
  String get mdMath => 'Formula';

  @override
  String get mdMathNext => 'Next formula field';

  @override
  String get enterKeyTitle => 'Enter key';

  @override
  String get enterNewLine => 'New line';

  @override
  String get enterStow => 'Save the note';

  @override
  String get enterHint =>
      'In the full-screen input field, Enter always starts a new line.';

  @override
  String get noticePin => 'Pin to notifications';

  @override
  String get noticeUnpin => 'Remove from notifications';

  @override
  String get noticePinned => 'Note pinned to notifications';

  @override
  String get noticeUnpinned => 'Note removed from notifications';

  @override
  String get noticeChannel => 'Pinned notes';

  @override
  String get noticeRemove => 'Remove';

  @override
  String get noticeHiddenTitle => 'Pinned note';

  @override
  String get syncOff => 'Off';

  @override
  String get syncIntro =>
      'Your notes stay the same on your phone and on the web, and are encrypted before they leave the device.';

  @override
  String get syncEmail => 'Email';

  @override
  String get syncGetCode => 'Get code';

  @override
  String syncCodeSent(String email) {
    return 'We sent a code to $email';
  }

  @override
  String get syncCode => 'Code from the email';

  @override
  String get syncSignIn => 'Sign in';

  @override
  String syncResendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get syncResend => 'Send the code again';

  @override
  String get syncOtherEmail => 'Different email';

  @override
  String get syncWrongCode => 'The code is wrong or expired';

  @override
  String get syncMailFailed =>
      'The email didn\'t go out. Check your connection and try again';

  @override
  String get syncNoServer => 'Can\'t reach the server';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String syncLast(String time) {
    return 'Synced at $time';
  }

  @override
  String get syncInactive => 'Sync isn\'t turned on for this account';

  @override
  String get syncMassDelete =>
      'Many files disappeared at once, so they weren\'t deleted on your other devices';

  @override
  String get syncVaultUnreadable => 'Couldn\'t read the vault folder';

  @override
  String get syncOffline =>
      'The server is unreachable. Sync will resume on its own';

  @override
  String get syncOtherVault => 'Another vault is being synced';

  @override
  String get syncNoVault => 'Choose a vault folder first';

  @override
  String get syncSignOut => 'Sign out';

  @override
  String get syncSignOutHint => 'Your notes stay on this device.';

  @override
  String get syncStepFolder => 'Folder';

  @override
  String get syncStepReceive => 'Receive';

  @override
  String get syncStepSend => 'Send';

  @override
  String get syncStepPlace => 'Notes';

  @override
  String get syncDoingFolder => 'Checking the folder';

  @override
  String get syncDoingReceive => 'Receiving from the server';

  @override
  String get syncDoingSend => 'Checking and sending';

  @override
  String get syncDoingPlace => 'Putting notes in place';

  @override
  String syncOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String syncOfMb(String done, String total) {
    return '$done of $total MB';
  }

  @override
  String syncOfGb(String done, String total) {
    return '$done of $total GB';
  }

  @override
  String syncPassReceived(int count) {
    return 'Received: $count';
  }

  @override
  String syncPassSent(int count) {
    return 'Sent: $count';
  }

  @override
  String syncPassBoth(int received, int sent) {
    return 'Received: $received, sent: $sent';
  }

  @override
  String get wsSections => 'Sections';

  @override
  String get wsHome => 'Home';

  @override
  String get wsFind => 'Find or write';

  @override
  String get wsSplitRight => 'Split right';

  @override
  String get wsSplitDown => 'Split down';

  @override
  String get wsCloseTab => 'Close tab';

  @override
  String get wsLeftDock => 'Left panel';

  @override
  String get wsRightDock => 'Right panel';

  @override
  String get wsYearAgo => 'A year ago';

  @override
  String get wsKeys => 'Keyboard shortcuts';

  @override
  String get wsTheme => 'Switch theme';

  @override
  String get wsInBrowser => 'In this browser';

  @override
  String get wsSynced => 'Synced';

  @override
  String get wsSyncOff => 'Sync is off';

  @override
  String get wsGroupNav => 'Search and navigation';

  @override
  String get wsGroupNotes => 'Notes and folders';

  @override
  String get wsGroupTabs => 'Tabs and panes';

  @override
  String get wsGroupDocks => 'Panels and layouts';

  @override
  String get wsCmdPalette => 'All commands';

  @override
  String get wsCmdSwitch => 'Open note by title';

  @override
  String get wsCmdHome => 'Go home';

  @override
  String get wsCmdNew => 'New note';

  @override
  String get wsCmdTrash => 'Move to trash';

  @override
  String get wsCmdPin => 'Pin note';

  @override
  String get wsCmdMove => 'Move to folder';

  @override
  String get wsCmdEdit => 'Edit or view note';

  @override
  String get wsCmdReopen => 'Reopen closed tab';

  @override
  String get wsCmdNext => 'Next tab';

  @override
  String get wsCmdPrev => 'Previous tab';

  @override
  String get wsCmdNextPane => 'Next pane';

  @override
  String get wsCmdPrevPane => 'Previous pane';

  @override
  String get wsCmdClosePane => 'Close pane';

  @override
  String get wsCmdTheme => 'Light or dark theme';

  @override
  String get wsThen => 'then';

  @override
  String get wsKeysHint =>
      'A single key without Ctrl or Alt works when the cursor is not in a text field, and keys are matched by their place on the keyboard in any layout.';

  @override
  String get wsKeysResetAll => 'Reset all';

  @override
  String get wsKeysAdd => 'Add shortcut';

  @override
  String get wsKeysPress => 'Press a shortcut · Esc to cancel';

  @override
  String wsKeysTaken(String name) {
    return 'Shortcut removed from “$name”';
  }

  @override
  String get wsKeysBrowser => 'The browser keeps this shortcut for itself';

  @override
  String get wsKeysReset => 'Reset';

  @override
  String get wsKeysRemove => 'Remove';

  @override
  String get wsChanged => 'changed';

  @override
  String get wsPaletteHint => 'Command or note title';

  @override
  String get wsOpenNoteFirst => 'Open a note first';

  @override
  String get wsAddPanel => 'Panel';

  @override
  String get wsToRight => 'Move to the right panel';

  @override
  String get wsToLeft => 'Move to the left panel';

  @override
  String get wsHidePanel => 'Remove panel';

  @override
  String get wsPanelEmpty => 'Nothing here yet';

  @override
  String get canvasDropHint => 'Drop to put the files on the canvas';

  @override
  String get tabBusyTitle => 'Stowa is already open in another tab';

  @override
  String get tabBusyHint =>
      'Two tabs at once would damage your notes, so only one works.';

  @override
  String get tabBusyOpenHere => 'Open here';

  @override
  String get tabBusyWaiting => 'The other tab is closing your notes…';

  @override
  String backupMergeAsk(String date) {
    return 'Add the notes from the copy made on $date? Your current notes stay, files with the same name are replaced.';
  }

  @override
  String get backupAdd => 'Add';

  @override
  String get copyNudgeFirst =>
      'Your notes live only in this browser: save a copy so you don\'t lose them.';

  @override
  String get copyNudgeStale =>
      'Your copy of the notes is out of date: save a fresh one.';

  @override
  String get copyNudgeLater => 'Later';

  @override
  String get storageWeak =>
      'The browser gave no reliable storage: your notes may be gone once the tab is closed.';

  @override
  String get vaultBrowserHint =>
      'Your notes live in this browser\'s storage and do not show up as files on the disk.';

  @override
  String vaultBuildingFiles(int done, int total) {
    return 'Checking files: $done of $total';
  }

  @override
  String vaultBuildingExtras(int done, int total) {
    return 'Finishing the index: $done of $total';
  }

  @override
  String get wsEmptyTitle => 'Your notes will live here';

  @override
  String get wsEmptyBody =>
      'Drop a thought, link or file into the line below, and Stowa sorts it into folders.';

  @override
  String get wsEmptyWrite => 'Write the first note';

  @override
  String get wsEmptyFolder => 'Make a folder';

  @override
  String get wsEmptyRestore => 'Restore a backup';

  @override
  String get itemPropFolder => 'Folder';

  @override
  String get itemPropTags => 'Tags';

  @override
  String get itemPropRemind => 'Remind';

  @override
  String get itemPropPlace => 'Place';

  @override
  String get itemPropCreated => 'Created';

  @override
  String get itemPropTaken => 'Taken';

  @override
  String get itemPropLinks => 'Links';

  @override
  String get itemWriteMore => 'Add some text…';

  @override
  String get graphLoading => 'Laying out the links…';

  @override
  String folderSubAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '$count folder',
    );
    return 'All $_temp0';
  }

  @override
  String get folderSubLess => 'Show less';

  @override
  String get itemPlaceAdd => 'Add place';

  @override
  String get itemPlaceAddShort => 'Place';

  @override
  String get itemPlaceTitle => 'Note place';

  @override
  String get itemPlaceShowMap => 'Show on map';

  @override
  String get itemPlacePickMap => 'Pick on map';

  @override
  String get itemPlaceRemove => 'Remove place';

  @override
  String get itemPlaceRemoved => 'Place removed';

  @override
  String get itemPlaceSetHere => 'Put it here';

  @override
  String get itemPlaceMapHint => 'Move the map, the pin marks the place';

  @override
  String get placesNoFixBrowser =>
      'Couldn\'t tell where you are. Check that the browser lets Stowa use your location.';

  @override
  String get rulesTab => 'Rules';

  @override
  String get tagsIntro =>
      'A label across folders: type #word in the line and find those notes from any folder.';

  @override
  String get rulesIntro =>
      'A rule sorts new notes for you: it spots a tag, site or word and files the note or adds a tag.';

  @override
  String get rulesWhenWorks =>
      'Rules apply to new notes and leave alone what you filed yourself.';

  @override
  String get rulesEmpty => 'No rules yet: start with an example below.';

  @override
  String get rulesExamples => 'Examples';

  @override
  String ruleWhenTag(String tag) {
    return 'Has tag #$tag';
  }

  @override
  String ruleWhenSite(String site) {
    return 'Link from $site';
  }

  @override
  String ruleWhenWord(String word) {
    return 'Text contains “$word”';
  }

  @override
  String ruleWhenKind(String kind) {
    return 'Note type: $kind';
  }

  @override
  String ruleWhenPage(String page) {
    return 'Page: $page';
  }

  @override
  String ruleWhenPriceAbove(String value) {
    return 'Price over $value';
  }

  @override
  String ruleWhenPriceBelow(String value) {
    return 'Price under $value';
  }

  @override
  String ruleDoFolder(String folder) {
    return 'to folder “$folder”';
  }

  @override
  String ruleDoTag(String tag) {
    return 'add tag #$tag';
  }

  @override
  String ruleDoRemind(String when) {
    return 'remind $when';
  }

  @override
  String get ruleCondTag => 'Has a tag';

  @override
  String get ruleCondTagHint => 'You added a #tag while writing';

  @override
  String get ruleCondSite => 'Link from a site';

  @override
  String get ruleCondSiteHint => 'For example, videos from youtube.com';

  @override
  String get ruleCondWord => 'Word in the text';

  @override
  String get ruleCondWordHint => 'For example, “buy” or “recipe”';

  @override
  String get ruleCondKind => 'Note type';

  @override
  String get ruleCondKindHint => 'Photo, video, voice, file or link';

  @override
  String get ruleCondPage => 'Page type';

  @override
  String get ruleCondPageHint => 'A link to a recipe, product, event or film';

  @override
  String get ruleCondPriceAbove => 'Price over';

  @override
  String get ruleCondPriceAboveHint => 'The note has a higher amount';

  @override
  String get ruleCondPriceBelow => 'Price under';

  @override
  String get ruleCondPriceBelowHint => 'The note has a lower amount';

  @override
  String get ruleActFolder => 'Put in a folder';

  @override
  String get ruleActFolderHint => 'The note goes straight into that folder';

  @override
  String get ruleActTag => 'Add a tag';

  @override
  String get ruleActTagHint => 'The note gets a tag';

  @override
  String get ruleActRemind => 'Remind in advance';

  @override
  String get ruleActRemindHint => 'Events only: before they start';

  @override
  String get ruleStepWhen => 'When';

  @override
  String get ruleStepDo => 'Then';

  @override
  String get ruleFolderPick => 'Choose folder';

  @override
  String get ruleSaveButton => 'Save rule';

  @override
  String get ruleValueTagHint => 'for example, work';

  @override
  String get ruleValueWordHint => 'for example, buy';

  @override
  String get ruleValueSiteHint => 'for example, youtube.com';

  @override
  String get ruleExampleVideoTag => 'video';

  @override
  String get ruleExampleBuyWord => 'buy';

  @override
  String get ruleExampleShoppingTag => 'shopping';

  @override
  String get tagFolderRow => 'File into folder';

  @override
  String get tagFolderNone => 'Don\'t file';

  @override
  String get tagFolderHint =>
      'This is a rule: see or turn it off in the Rules tab.';

  @override
  String get tagPinHint => 'The tag appears in the row at the top of Home';

  @override
  String numberPadRange(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String get numberPadOpen => 'Type a number';

  @override
  String tagShowNotes(String tag) {
    return 'Notes with #$tag';
  }

  @override
  String get panelHint => 'Notes and search go through your open Stowa tab.';

  @override
  String get panelEmpty =>
      'Write a thought or look up a note: the line does both.';

  @override
  String get panelLocked =>
      'Search is locked by the app code; you can still write.';

  @override
  String get panelOpened => 'Opened in the Stowa tab';

  @override
  String get panelSaved => 'Just saved';

  @override
  String get panelWaiting => 'Waiting for the Stowa tab…';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSignInHint => 'If you were given a subscription';

  @override
  String get accountTitle => 'Account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInIntro =>
      'We\'ll email you a code. No password needed, and your account is created the first time you sign in.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String accountDeleteAsk(String email) {
    return 'Delete the account $email?';
  }

  @override
  String get accountDeleteHint =>
      'Notes on this device stay. Their copies and your subscription are erased from the server.';

  @override
  String get accountDeleteStorePlay =>
      'A Google Play subscription won\'t stop by itself: cancel it in Google Play.';

  @override
  String get accountDeleteStoreApple =>
      'An App Store subscription won\'t stop by itself: cancel it in your Apple ID settings.';

  @override
  String get accountDeleteStoreAny =>
      'A Google Play or App Store subscription won\'t stop by itself: cancel it in the store.';

  @override
  String get accountDeleteLive =>
      'Cancel the subscription renewal first, otherwise you\'ll keep being charged.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get subBuy => 'Get a subscription';

  @override
  String get subBuyHint => 'Sync, cloud for files and version history';

  @override
  String subActiveUntil(String date) {
    return 'Stowa Sync until $date';
  }

  @override
  String get paywallLead =>
      'Your notes and files on every device. Stowa on a single device stays free.';

  @override
  String get featureSync => 'Encrypted sync';

  @override
  String get featureSyncHint =>
      'Phone, website and computer see the same thing. Your device encrypts everything, and with your own encryption password nobody but you can read your notes.';

  @override
  String get featureFiles => 'Cloud for files';

  @override
  String get featureFilesHint =>
      'Photos, videos and PDFs reach all your devices.';

  @override
  String get featurePanel => 'Browser side panel';

  @override
  String get featurePanelHint => 'Save and find without leaving the page.';

  @override
  String get featureHistory => 'Version history';

  @override
  String get featureHistoryHint =>
      'Edits from all your devices are kept on the server: every edit for a month, then the last one of each day for a year. See what changed and bring back any version or deleted file.';

  @override
  String get featureLinks => 'Notes and folders by link';

  @override
  String get featureLinksHint =>
      'Show a note or a folder to anyone, no Stowa needed.';

  @override
  String get soon => 'Soon';

  @override
  String get planMonth => 'Month';

  @override
  String get planQuarter => '3 months';

  @override
  String get planYear => 'Year';

  @override
  String planPerMonth(String price) {
    return '$price per month';
  }

  @override
  String planSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String get paywallContinue => 'Continue';

  @override
  String get paywallWaiting => 'Waiting for payment';

  @override
  String get paywallWaitingHint =>
      'The payment page opened in your browser. As soon as the payment goes through, the subscription turns on by itself.';

  @override
  String get paywallOpenAgain => 'Open payment again';

  @override
  String get paywallDone => 'Stowa Sync is on';

  @override
  String paywallDoneUntil(String date) {
    return 'Until $date. Sync has already started.';
  }

  @override
  String get paywallDoneButton => 'Done';

  @override
  String get paywallFailed =>
      'The payment didn\'t go through. Please try again.';

  @override
  String get paywallUnavailable =>
      'Payment isn\'t available right now. Check your connection and try later.';

  @override
  String get paywallOwned =>
      'This purchase belongs to another Stowa account. Sign in to it to use the subscription.';

  @override
  String get paywallRestore => 'Restore purchase';

  @override
  String get paywallRestoreNothing => 'No purchases to restore';

  @override
  String get paywallTerms => 'Terms';

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallRenewDirect =>
      'The subscription renews automatically at the end of each period. You can cancel the renewal anytime in Stowa settings and keep access until the paid period ends.';

  @override
  String get paywallRenewPlay =>
      'The subscription renews automatically at the end of each period and is billed through Google Play. You can cancel anytime in Google Play under Payments & subscriptions.';

  @override
  String get paywallRenewApple =>
      'Payment is charged to your Apple ID when you confirm the purchase. The subscription renews automatically unless auto-renew is turned off at least 24 hours before the end of the period. Manage it in your Apple ID settings.';

  @override
  String get subTitle => 'Subscription';

  @override
  String get subPlan => 'Plan';

  @override
  String get subUntil => 'Active until';

  @override
  String subRenewOn(String date) {
    return 'Renews $date';
  }

  @override
  String subRenewOff(String date) {
    return 'Renewal cancelled, access until $date';
  }

  @override
  String get subSourceGrant => 'Given by the Stowa team';

  @override
  String get subSourceCard => 'Paid by card';

  @override
  String get subSourcePlay => 'Google Play';

  @override
  String get subSourceApple => 'App Store';

  @override
  String get subTest => 'Test purchase';

  @override
  String get subCancel => 'Cancel renewal';

  @override
  String subCancelAsk(String date) {
    return 'Cancel renewal? Stowa Sync will keep working until $date.';
  }

  @override
  String get subKeep => 'Keep';

  @override
  String get subCancelled => 'Renewal cancelled';

  @override
  String get subManagePlay => 'Manage in Google Play';

  @override
  String get subManageApple => 'Manage in App Store';

  @override
  String get syncOffer => 'Sync is part of Stowa Sync';

  @override
  String get syncOfferHint =>
      'Get a subscription and your notes will match on every device.';

  @override
  String get syncHaveSub => 'Already subscribed? Sign in';

  @override
  String get panelSubLocked => 'The side panel is part of Stowa Sync';

  @override
  String get panelSubLockedHint => 'Get a subscription and the panel opens.';

  @override
  String get panelSubOpen => 'Get Stowa Sync';

  @override
  String get syncPasswordAsk =>
      'Your notes are locked with your encryption password. Enter it to open them on this device.';

  @override
  String get syncPassword => 'Encryption password';

  @override
  String get syncUnlock => 'Open';

  @override
  String get syncPasswordWrong => 'That password doesn\'t fit';

  @override
  String get syncOwnPassword => 'Own encryption password';

  @override
  String get syncOwnPasswordOn => 'On: only you can read your notes';

  @override
  String get syncOwnPasswordOff => 'Off: signing in is enough on a new device';

  @override
  String get syncOwnPasswordIntro =>
      'The key to your notes gets locked with your password, and our copy of the key is erased. Nobody but you can read your notes, not even us.';

  @override
  String get syncOwnPasswordWarn =>
      'Forget the password and the copy on the server can\'t be opened at all. Notes on your devices stay.';

  @override
  String get syncPasswordRepeat => 'Password again';

  @override
  String get syncPasswordShort => 'At least 8 characters';

  @override
  String get syncPasswordMismatch => 'The passwords don\'t match';

  @override
  String get syncPasswordTurnOn => 'Turn on';

  @override
  String get syncPasswordChange => 'Change password';

  @override
  String get syncPasswordTurnOff => 'Turn off own password';

  @override
  String get syncPasswordOffAsk =>
      'Turn off your own password? We\'ll keep a copy of the key again, and signing in will be enough on a new device.';

  @override
  String get syncPasswordDone => 'Own password is on';

  @override
  String get syncPasswordOffDone => 'Own password is off';

  @override
  String get photoDownload => 'Download';

  @override
  String get photoSaveAs => 'Save as…';

  @override
  String get photoPrevious => 'Previous photo';

  @override
  String get photoNext => 'Next photo';

  @override
  String get photoFileFailed => 'Couldn\'t save the photo';

  @override
  String get canvasSnap => 'Snap to grid';

  @override
  String get canvasSnapAlt => 'Snap to grid. Hold Alt to move freely';

  @override
  String get pdfPages => 'Pages';

  @override
  String get pdfZoomIn => 'Zoom in';

  @override
  String get pdfZoomOut => 'Zoom out';

  @override
  String pdfPageOf(Object count) {
    return 'of $count';
  }

  @override
  String get pdfPage => 'Page';

  @override
  String get pdfFullScreen => 'Full screen';

  @override
  String get pdfOpenApp => 'Open in app';

  @override
  String get pdfOpenBrowser => 'Open in browser';

  @override
  String get pdfFailed => 'Couldn\'t open the PDF';

  @override
  String get historyLocalOnly => 'Only on this device';

  @override
  String historyEdits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count edits',
      one: '$count edit',
    );
    return '$_temp0';
  }

  @override
  String get historyChanges => 'Changes';

  @override
  String get historyChangesHint =>
      'Struck through: removed by this edit. Highlighted: added by it';

  @override
  String get historyCopy => 'Copy text';

  @override
  String get historyCopied => 'Version text copied';

  @override
  String get historyOffline =>
      'Can\'t reach the server: only this device\'s snapshots are shown';

  @override
  String get historyPromoTitle => 'Every edit from every device';

  @override
  String get historyPromoHint =>
      'With Stowa Sync, history lives on the server and deleted files come back.';

  @override
  String get historyEarlier => 'Show earlier';

  @override
  String historyMoved(String path) {
    return 'Was at: $path';
  }

  @override
  String get historyCloudHint =>
      'Edits from all devices are kept on the server: every edit for a month, then the last one of each day for a year.';

  @override
  String get historyLoadFailed => 'The version didn\'t load';

  @override
  String get historySessionOpen => 'Show edits';

  @override
  String get historySessionClose => 'Hide edits';

  @override
  String get trashCloudTitle => 'In the cloud';

  @override
  String get trashCloudHint =>
      'Anything deleted on any device or emptied from the trash is kept for a year. It comes back to where it was.';

  @override
  String trashCloudDeleted(String date) {
    return 'Deleted $date';
  }

  @override
  String trashCloudAttachments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '$count attachment',
    );
    return '$_temp0';
  }

  @override
  String trashCloudPurgeAsk(String name) {
    return 'Erase “$name” forever? The file and all its history will leave the server, and you won\'t be able to restore it.';
  }

  @override
  String get trashCloudPurge => 'Erase forever';

  @override
  String get trashCloudPurged => 'Erased forever';

  @override
  String get trashCloudFailed => 'That didn\'t work: the server didn\'t answer';

  @override
  String get trashCloudOffline =>
      'Can\'t reach the server: deleted files in the cloud aren\'t shown';

  @override
  String get syncLogTitle => 'Edit log';

  @override
  String get syncLogValue => 'What changed, when and where';

  @override
  String get syncLogHint =>
      'Edits from all devices. Tap to open a note\'s history.';

  @override
  String get syncLogDeleted => 'deleted';

  @override
  String get syncLogEmpty => 'No edits yet';

  @override
  String get syncLogGone =>
      'The file is gone: deleted files come back from the trash';

  @override
  String syncCopyUntil(String date) {
    return 'Your cloud copy is kept until $date. After that the server erases it along with version history; everything stays on your devices. Renew to keep the copy.';
  }

  @override
  String subCopyUntil(String date) {
    return 'Your cloud copy is kept until $date. Renew so it isn\'t erased.';
  }

  @override
  String get syncCopyWarnTitle => 'Your cloud copy will be erased soon';

  @override
  String syncCopyWarnBody(String date) {
    return 'On $date the server will erase your Stowa Sync copy and version history. Everything stays on your devices. Renew to keep them.';
  }

  @override
  String get subOwnedTitle => 'Subscription active';

  @override
  String subOwnedGrant(String date) {
    return 'Granted by the Stowa team, until $date';
  }

  @override
  String aiKeyProvider(String name) {
    return 'Provider: $name';
  }

  @override
  String get aiProviderCustom => 'Custom address';

  @override
  String get aiProviderCustomHint => 'Any OpenAI-compatible API';

  @override
  String get aiSpeechUnavailable => 'Not offered by this provider';

  @override
  String get folderLooksHint =>
      'Tap a folder to change its name, color, shape and icon.';

  @override
  String get aiStatePaused => 'Paused';

  @override
  String get aiDisabledHint => 'Your key is kept, notes are sorted without AI.';

  @override
  String get aiPauseReasonPayment => 'The key is out of credit';

  @override
  String get aiPauseReasonAuth => 'The provider rejected the key';

  @override
  String get aiPauseAdvicePayment => 'Top up your provider account and retry.';

  @override
  String get aiPauseAdviceAuth => 'Check the key or paste a new one.';

  @override
  String get aiPauseRetry => 'Retry';

  @override
  String get aiPauseChangeKey => 'Change key';

  @override
  String get placeSettingHintBrowser =>
      'The place shows on the note and the map, and only a street-name lookup leaves the browser.';

  @override
  String get crashSettingHintBrowser =>
      'The developer gets the error and your browser name, never your notes or file names.';

  @override
  String importReading(int done, int total) {
    return 'Reading the export: $done of $total';
  }

  @override
  String get importReadFailed =>
      'Couldn\'t read the export: the browser is out of space.';

  @override
  String get importScreenHintBrowser =>
      'Unzip the export on your computer and pick its folder; for bookmarks, pick the .html file.';

  @override
  String get shareByLink => 'Share by link';

  @override
  String get shareLinkNoteHint =>
      'Anyone with the link can see the note, and your edits show up there on their own.';

  @override
  String get shareLinkFolderHint =>
      'Anyone with the link can see the folder, and new notes show up there on their own.';

  @override
  String get shareLinkCreating => 'Creating the link…';

  @override
  String get shareLinkCopy => 'Copy';

  @override
  String get shareLinkSend => 'Send';

  @override
  String get shareLinkCopied => 'Link copied';

  @override
  String get shareLinkRemove => 'Remove link';

  @override
  String get shareLinkRemoved => 'Link removed';

  @override
  String shareLinkViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opened $count times',
      one: 'Opened once',
      zero: 'Not opened yet',
    );
    return '$_temp0';
  }

  @override
  String shareLinkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files were left out: they are over 8 MB or the link went past 30 MB',
      one: '1 file was left out: it is over 8 MB or the link went past 30 MB',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkSignIn =>
      'Links work through Stowa Sync: sign in to it on this device.';

  @override
  String get shareLinkOpenSync => 'Open Stowa Sync';

  @override
  String get shareLinkOtherVault =>
      'You can share from the vault that Stowa Sync keeps in sync.';

  @override
  String get shareLinkNeedSubscription =>
      'Sharing by link comes with a Stowa Sync subscription.';

  @override
  String get shareLinkHidden => 'Hidden notes can\'t be shared by link.';

  @override
  String get shareLinkDocument =>
      'Canvases, bases and drawings can\'t be opened by link yet.';

  @override
  String get shareLinkGone => 'This is no longer in the vault.';

  @override
  String get shareLinkOffline =>
      'Can\'t reach the server, check your internet.';

  @override
  String get shareLinkTooLarge =>
      'Too much for one link: up to 2 MB of text and 30 MB of files.';

  @override
  String get shareLinkLimit =>
      'You already have 10 links: remove one in Stowa Sync → Links.';

  @override
  String get shareLinkFailed => 'The server failed, try again.';

  @override
  String get shareLinkRetry => 'Try again';

  @override
  String get shareLinkQr => 'Link QR code';

  @override
  String get shareLinks => 'Links';

  @override
  String shareLinksValue(int count, int max) {
    return '$count of $max';
  }

  @override
  String get shareLinksHint =>
      'Links from all your devices are here, and a removed one stops opening right away.';

  @override
  String get shareLinksEmpty =>
      'No links yet: make one from a note or folder menu.';

  @override
  String get shareLinkAbsent => 'Not on this device';

  @override
  String shareLinkDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkTerm => 'The link will work for';

  @override
  String get shareLinkCreate => 'Create link';

  @override
  String shareLinkUntil(String date) {
    return 'until $date';
  }

  @override
  String get shareLinkExtend => 'Extend by';

  @override
  String get appsTitle => 'Stowa apps';

  @override
  String get appsDesktop => 'For your computer';

  @override
  String get appsPhone => 'For your phone';

  @override
  String get appsSoon => 'Soon';

  @override
  String get appsDownload => 'Download';

  @override
  String get appsPage => 'Download page';

  @override
  String get appsRowHint => 'Computer and phone';

  @override
  String get vaultSetupHintComputer =>
      'Not sure what to pick? Click “Create”: it\'s a regular folder in Documents.';

  @override
  String get vaultCreateHintComputer =>
      'A new folder on your computer: your notes stay even if you uninstall the app.';

  @override
  String get vaultInAppHintComputer =>
      'In the app\'s own hidden folder: Obsidian and other apps won\'t see it.';

  @override
  String get crashSettingHintComputer =>
      'The developer gets the error and your system name, never your notes or file names.';

  @override
  String get feedbackAttachComputer => 'Attach app version and computer system';

  @override
  String get feedbackTooManyComputer =>
      'Too many messages from this computer today. Try tomorrow or use the email in Settings.';

  @override
  String voiceNeedsTools(String tools) {
    return 'To record voice notes, install $tools';
  }

  @override
  String get placesNoFixComputer =>
      'Couldn\'t find where you are. Check that location services are on in your system settings.';

  @override
  String backupSavedTo(String name) {
    return 'Backup saved: $name';
  }

  @override
  String get syncKeyStoreFailed =>
      'Code accepted, but the phone wouldn\'t save the sign-in to secure storage. Try again with a new code.';

  @override
  String get syncKeyStoreFailedComputer =>
      'Code accepted, but the sign-in wasn\'t saved: the system keyring is missing or locked. Unlock it and request a new code.';

  @override
  String get reminderNeedsExact =>
      'To get reminders right on the minute, allow Stowa to set alarms';

  @override
  String get exactCardTitle => 'Reminders may run late';

  @override
  String get exactCardBody =>
      'Without permission to set alarms, the phone shifts a reminder by a few minutes.';

  @override
  String aiConsentTitle(String name) {
    return 'Send notes to $name?';
  }

  @override
  String aiConsentWhere(String host) {
    return 'Sorting runs on $host with your own key.';
  }

  @override
  String get aiConsentWhat => 'What gets sent';

  @override
  String get aiConsentNotes => 'Note text and voice note transcripts';

  @override
  String get aiConsentLinks => 'Text of pages you link to';

  @override
  String get aiConsentImages => 'Images, if the model can see them';

  @override
  String get aiConsentKeep =>
      'Stowa never receives your key or notes: requests go from this device straight to the provider.';

  @override
  String get aiConsentAllow => 'Allow';

  @override
  String get aiConsentLater => 'Not now';

  @override
  String get aiStateNeedsConsent => 'Waiting for permission';

  @override
  String get itemAllActions => 'All actions';

  @override
  String get wsNoRoomToSplit => 'Not enough room for another window';

  @override
  String get aiProviderUrlInvalid =>
      'Enter a server address, for example https://api.example.com/v1';

  @override
  String get syncDevices => 'Devices';

  @override
  String get syncDevicesHint =>
      'See where you\'re signed in to Stowa Sync and sign out where you no longer need it.';

  @override
  String get syncDeviceThis => 'This device';

  @override
  String syncDeviceSeen(Object date) {
    return 'Last active $date';
  }

  @override
  String get syncDeviceUnnamed => 'Unnamed device';

  @override
  String get syncDeviceSignOut => 'Sign out on this device';

  @override
  String get syncDevicesSignOutOthers => 'Sign out everywhere else';

  @override
  String get syncDevicesRelogin =>
      'You\'ll need an email code to sign in there again';

  @override
  String get duoPaneEmpty => 'Your note opens here';

  @override
  String get settingsNotes => 'Notes';

  @override
  String get noteOpenTitle => 'Open notes';

  @override
  String get noteOpenEmpty => 'Empty ones for editing';

  @override
  String get noteOpenEdit => 'Always for editing';

  @override
  String get noteOpenRead => 'Always for reading';

  @override
  String get noteOpenHint =>
      'An empty note is ready for typing, a full one is easy to read.';

  @override
  String get mdParagraph => 'Normal text';

  @override
  String mdHeadingLevel(int level) {
    return 'Heading $level';
  }

  @override
  String get mdNumbered => 'Numbered list';

  @override
  String get mdTextColor => 'Text color';

  @override
  String get mdHighlight => 'Highlight';

  @override
  String get colorNone => 'No color';

  @override
  String get highlightNone => 'No highlight';

  @override
  String get colorHint =>
      'The color adapts to the theme so the text stays readable.';

  @override
  String get mdAlign => 'Alignment';

  @override
  String get alignLeft => 'Left';

  @override
  String get alignCenter => 'Center';

  @override
  String get alignRight => 'Right';

  @override
  String get alignHint =>
      'While editing the line stays on the left; alignment shows when reading and in PDF.';

  @override
  String get itemExportPdf => 'Export to PDF';

  @override
  String get pdfSaved => 'PDF saved';

  @override
  String get pdfExportFailed => 'Couldn\'t make the PDF';

  @override
  String get pdfNeedsWebkit =>
      'PDF needs WebKitGTK: sudo apt install libwebkit2gtk-4.1-0';

  @override
  String get wsCmdExportPdf => 'Export note to PDF';

  @override
  String get homeLayoutTitle => 'Home layout';

  @override
  String get homeLayoutStickers => 'Stickers';

  @override
  String get homeLayoutStickersAbout =>
      'Two columns of different heights, like on the web';

  @override
  String get homeLayoutChat => 'Chat with yourself';

  @override
  String get homeLayoutChatAbout =>
      'Newest at the bottom by the input, like a chat';

  @override
  String get homeLayoutTimeline => 'Day timeline';

  @override
  String get homeLayoutTimelineAbout => 'One column with folder dots on a line';

  @override
  String chatFiledRule(String folder) {
    return 'Filed in “$folder” by a rule';
  }

  @override
  String chatFiledSimilar(String folder) {
    return 'Filed in “$folder”: looks like earlier notes';
  }

  @override
  String chatFiledAi(String folder) {
    return 'AI filed it in “$folder”';
  }

  @override
  String chatRemind(String when) {
    return 'I\'ll remind you $when';
  }

  @override
  String chatPinnedCount(int index, int total) {
    return '$index of $total';
  }

  @override
  String get lineClear => 'Clear all';

  @override
  String get lineCleared => 'Text cleared';

  @override
  String get wsCalendar => 'Calendar';

  @override
  String get wsMoveBlock => 'Drag to move';

  @override
  String get chatPinnedAll => 'All pinned';

  @override
  String trayAddCount(int count) {
    return 'Add · $count';
  }

  @override
  String get themeDarkFrom => 'Dark from';

  @override
  String get themeLightFrom => 'Light from';

  @override
  String get noteSwipeTitle => 'Swiping between notes';

  @override
  String get noteSwipeOlder => 'Right to left — previous';

  @override
  String get noteSwipeOlderAbout => 'Left to right opens the next note.';

  @override
  String get noteSwipeNewer => 'Right to left — next';

  @override
  String get noteSwipeNewerAbout => 'Left to right opens the previous note.';

  @override
  String get backdropSection => 'Background';

  @override
  String get backdropTitleNone => 'No photo';

  @override
  String get backdropTitleOwn => 'Your photo';

  @override
  String get backdropHint =>
      'The photo goes behind home and folders, notes have their own.';

  @override
  String get backdropPick => 'Choose photo';

  @override
  String get backdropChange => 'Another photo';

  @override
  String get backdropRemove => 'Remove';

  @override
  String get backdropDim => 'Dimming';

  @override
  String get backdropBlur => 'Blur';

  @override
  String get backdropFailed => 'This photo didn\'t open, choose another one';

  @override
  String get noteBackdropTitle => 'Note background';

  @override
  String get noteBackdropHint => 'The photo goes behind this note only.';

  @override
  String get edgeKeepTitle => 'Keep the spines around';

  @override
  String get edgeKeepHint =>
      'When Stowa is closed, the system brings the spines back and needs these permissions.';

  @override
  String get edgeKeepAutostart => 'Autostart';

  @override
  String get edgeKeepAlarms => 'Exact alarms';

  @override
  String get edgeKeepBattery => 'No battery restrictions';

  @override
  String get edgeKeepOn => 'On';

  @override
  String get edgeKeepOff => 'Turn on';

  @override
  String get edgeKeepCheck => 'Check';

  @override
  String get cmdAsk => 'ask';

  @override
  String get cmdAskHint => 'AI writes finished notes from your request';

  @override
  String get actionAsk => 'Do it';

  @override
  String get askRowTitle => 'Do it with AI';

  @override
  String get askRowOffer => 'Writes new notes or edits yours';

  @override
  String get askRowEmpty => 'Write what to do';

  @override
  String get askChip => 'Ask AI';

  @override
  String get askHint => 'Make a grocery list';

  @override
  String askWorking(String request) {
    return 'Working on “$request”';
  }

  @override
  String askDoneOne(String title) {
    return 'Done: “$title”';
  }

  @override
  String askDoneMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done: $count notes',
      one: 'Done: $count note',
    );
    return '$_temp0';
  }

  @override
  String get askSourceReason => 'Source';

  @override
  String get askFailOff => 'AI is off: turn it on in settings';

  @override
  String get askFailNetwork => 'Can’t reach the AI provider';

  @override
  String get askFailAuth => 'The provider rejected the AI key';

  @override
  String get askFailPayment => 'The AI key is out of credit';

  @override
  String get askFailRateLimit => 'The AI provider asks to wait a minute';

  @override
  String get askFailTimeout => 'The model took too long, try again';

  @override
  String get askFailServer => 'The AI provider didn’t answer, try again';

  @override
  String get askFailEmpty => 'The model did nothing, try rephrasing';

  @override
  String askFailNothing(String query) {
    return 'Found no notes about “$query”';
  }

  @override
  String get askVoiceFailed => 'Couldn’t make out the voice';

  @override
  String get aiConsentAsks =>
      'Your AI requests, the files attached to them and the notes found for them';

  @override
  String get chartOfWeight => 'Weight';

  @override
  String get chartOfSleep => 'Sleep';

  @override
  String get chartOfSteps => 'Steps';

  @override
  String get chartOfWater => 'Water';

  @override
  String get chartOfPulse => 'Pulse';

  @override
  String get chartOfWorkout => 'Workouts';

  @override
  String get chartOfMoney => 'Spending';

  @override
  String get chartOfIncome => 'Income';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitH => 'h';

  @override
  String get unitMin => 'min';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String get unitL => 'l';

  @override
  String get unitP => 'pages';

  @override
  String get unitKcal => 'kcal';

  @override
  String get unitX => 'times';

  @override
  String get chartPartFood => 'Food';

  @override
  String get chartPartCafe => 'Cafés';

  @override
  String get chartPartHome => 'Home';

  @override
  String get chartPartTransport => 'Transport';

  @override
  String get chartPartHealth => 'Health';

  @override
  String get chartPartClothes => 'Clothes';

  @override
  String get chartPartFun => 'Fun';

  @override
  String get chartPartOther => 'Other';

  @override
  String get chartPartRun => 'Running';

  @override
  String get chartPartGym => 'Gym';

  @override
  String get chartPartYoga => 'Yoga';

  @override
  String get chartPartSwim => 'Swimming';

  @override
  String get chartPartBike => 'Cycling';

  @override
  String get chartPartWalk => 'Walks';

  @override
  String get chartGoalWord => 'Goal';

  @override
  String get chartTopWord => 'Highest';

  @override
  String get chartAverageWord => 'Average';

  @override
  String chartToGoal(String value) {
    return '$value to goal';
  }

  @override
  String get chartGoalReached => 'Goal reached';

  @override
  String chartAbove(String month, String value) {
    return '$month: $value above average';
  }

  @override
  String chartBelow(String month, String value) {
    return '$month: $value below average';
  }

  @override
  String chartBelowYet(String month, String value) {
    return '$month so far: $value below average';
  }

  @override
  String chartMadeOf(String month) {
    return 'What made up $month';
  }

  @override
  String get chartPeriodMonth => 'Month';

  @override
  String get chartPeriodQuarter => '3 months';

  @override
  String get chartPeriodYear => 'Year';

  @override
  String get chartPeriodAll => 'All';

  @override
  String get chartTotalWord => 'total';

  @override
  String chartWorkoutDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'workouts in 16 weeks',
      one: 'workout in 16 weeks',
    );
    return '$_temp0, $week this week';
  }

  @override
  String chartRecordDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in 16 weeks',
      one: 'day in 16 weeks',
    );
    return '$_temp0, $week this week';
  }

  @override
  String chartDayEmpty(String day) {
    return '$day: nothing';
  }

  @override
  String get chartLatest => 'Latest entries';

  @override
  String chartEmpty(String example) {
    return 'Type “$example” in the line to add the first point';
  }

  @override
  String get chartEmptyMonth => 'No entries for this period';

  @override
  String get chartExampleWeight => 'weight 84.1';

  @override
  String get chartExampleMoney => 'taxi 120';

  @override
  String get chartExampleWorkout => 'run 40';

  @override
  String get chartExampleSleep => 'sleep 7 h';

  @override
  String get chartExampleSteps => 'steps 8000';

  @override
  String get chartExampleWater => 'water 1.5 l';

  @override
  String get chartExampleIncome => 'salary 1500';

  @override
  String get chartMenu => 'Chart settings';

  @override
  String get chartKindLine => 'Line to goal';

  @override
  String get chartKindRing => 'Ring';

  @override
  String get chartKindBars => 'Monthly bars';

  @override
  String get chartKindDays => 'Day calendar';

  @override
  String get chartNoGoal => 'Remove goal';

  @override
  String chartCreate(String title) {
    return 'Create chart: $title';
  }

  @override
  String get chartCreateHint => 'Gathers entries and keeps itself up to date';

  @override
  String get startGuide => 'What’s where';

  @override
  String get guideAttach => 'Photo, camera, file, or link.';

  @override
  String get guideVoice => 'A voice note, when the line is empty.';

  @override
  String get guideCatalog => 'Catalog: every folder and note as a tree.';

  @override
  String get guideMap => 'Map: where notes were written.';

  @override
  String get guideSettings => 'Settings: look, input line, AI, code.';

  @override
  String askChangedOne(Object title) {
    return 'Changed: “$title”';
  }

  @override
  String askChangedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Changed $count notes',
      one: 'Changed $count note',
    );
    return '$_temp0';
  }

  @override
  String askDeletedOne(Object title) {
    return 'Deleted: “$title”';
  }

  @override
  String askDeletedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count notes',
      one: 'Deleted $count note',
    );
    return '$_temp0';
  }

  @override
  String askMissed(Object count) {
    return 'Skipped: $count';
  }

  @override
  String get askChangesTitle => 'What changed';

  @override
  String get askChangeCreated => 'New note';

  @override
  String get askChangeDeleted => 'Now in the trash';

  @override
  String askDeleteAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count notes?',
      one: 'Delete $count note?',
    );
    return '$_temp0';
  }

  @override
  String get askDeleteYes => 'Delete';

  @override
  String get askFailMissed => 'Found nothing to change';

  @override
  String get askFailBlind =>
      'This model can’t see images, pick another one in AI settings';

  @override
  String askFailUnreadable(String name) {
    return 'Couldn’t read “$name”';
  }

  @override
  String get askFailNoKey => 'Can’t read the AI key, paste it again';

  @override
  String get aiPausedLost => 'Sorting is paused: paste the key again';

  @override
  String get aiPauseReasonLost => 'The key is gone from this device';

  @override
  String get aiPauseAdviceLost =>
      'Paste it again, the provider and model are still set.';

  @override
  String get aiPauseInsertKey => 'Paste key';

  @override
  String get aiKeyNotSaved => 'The device didn’t save the key, try again';

  @override
  String get askFailTooLong => 'That’s too much at once, ask for it in parts';

  @override
  String get chartOfCalories => 'Calories';

  @override
  String get chartOfProtein => 'Protein';

  @override
  String get chartOfFat => 'Fat';

  @override
  String get chartOfCarbs => 'Carbs';

  @override
  String get unitG => 'g';

  @override
  String get chartExampleCalories => 'breakfast 450 kcal';

  @override
  String get foodTitle => 'Calories in the photo';

  @override
  String get foodPer100 => 'per 100 g';

  @override
  String foodPack(String grams) {
    return '$grams g pack';
  }

  @override
  String foodMacros(String protein, String fat, String carbs) {
    return 'Protein $protein, fat $fat, carbs $carbs per 100 g';
  }

  @override
  String get foodAte => 'I ate this';

  @override
  String get foodAteTitle => 'What and how much';

  @override
  String foodAteSave(String kcal) {
    return 'Save · $kcal kcal';
  }

  @override
  String get foodGrams => 'How many grams';

  @override
  String get chartOfPressure => 'Blood pressure';

  @override
  String get chartOfPressureLow => 'Blood pressure, lower';

  @override
  String get photoNumbersTitle => 'Numbers in the photo';

  @override
  String get photoNumbersSave => 'Save to note';

  @override
  String get photoNumbersPick => 'Check the numbers';

  @override
  String get photoNumbersSaved => 'Saved to the note';

  @override
  String get photoRead => 'Read the photo';

  @override
  String get photoReading => 'Reading the photo…';

  @override
  String get photoNothing => 'No food or numbers in the photo';

  @override
  String get tallyAllTime => 'all time';

  @override
  String tallyPerDay(String value) {
    return '$value a day on average';
  }

  @override
  String tallyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String get answerShow => 'Show';

  @override
  String get answerNoRecords => 'There are no records of this';

  @override
  String get answerCheck => 'These numbers are not in your notes, check them';

  @override
  String get answerKeep => 'Save as note';

  @override
  String get askRowQuestion => 'Ask AI';

  @override
  String get askRowQuestionHint => 'Answers from your notes';

  @override
  String get diaryTitle => 'Food diary';

  @override
  String get diaryTotal => 'Total';

  @override
  String get eatenSave => 'Log';

  @override
  String eatenRowHint(String kcal) {
    return '$kcal · to the food diary';
  }

  @override
  String get chartOfMileage => 'Mileage';

  @override
  String get chartOfFuel => 'Fuel';

  @override
  String get chartOfConsumption => 'Fuel consumption';

  @override
  String insightBelowMore(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'On days with $cause under $value: $effect $diff higher on average';
  }

  @override
  String insightBelowLess(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'On days with $cause under $value: $effect $diff lower on average';
  }

  @override
  String insightWithMore(String cause, String effect, String diff) {
    return 'On days with $cause: $effect $diff higher on average';
  }

  @override
  String insightWithLess(String cause, String effect, String diff) {
    return 'On days with $cause: $effect $diff lower on average';
  }

  @override
  String get chartLowWord => 'Lowest';

  @override
  String get chartNowWord => 'Now';

  @override
  String get chartKindPath => 'Path to goal';

  @override
  String get chartKindLevels => 'Three levels';

  @override
  String get chartChanges => 'Change each month';

  @override
  String chartDaysTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get chartPartEarlier => 'Earlier';

  @override
  String get chartOfNote => 'Numbers in this note';

  @override
  String get chartExampleNote => 'Rent: 300';

  @override
  String chartEmptyNote(Object example) {
    return 'Write “$example” in this note and the first part appears';
  }

  @override
  String get chartNeedDates =>
      'The calendar needs dates: start a line with “2026-12-01”';

  @override
  String get chartChangesRows => 'Change from the previous line';

  @override
  String get chartFromNote => 'Chart from numbers';

  @override
  String get reminderSeenAction => 'Got it';

  @override
  String get leadOnTime => 'on time';

  @override
  String leadMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes before',
      one: '$count minute before',
    );
    return '$_temp0';
  }

  @override
  String leadHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours before',
      one: '$count hour before',
    );
    return '$_temp0';
  }

  @override
  String leadDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '$count day before',
    );
    return '$_temp0';
  }

  @override
  String leadWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks before',
      one: '$count week before',
    );
    return '$_temp0';
  }

  @override
  String get leadTitle => 'When to remind';

  @override
  String get leadCustom => 'Custom time';

  @override
  String get leadUnitMinutes => 'Minutes';

  @override
  String get leadUnitHours => 'Hours';

  @override
  String get leadUnitDays => 'Days';

  @override
  String get leadUnitWeeks => 'Weeks';

  @override
  String get leadSetting => 'For events';

  @override
  String get leadSettingHint =>
      'When to remind you if a note has a time, like “haircut at 12”.';

  @override
  String get chatRepliesTitle => 'Captions under notes';

  @override
  String get chatRepliesHint => 'Show in the chat where Stowa put each note.';

  @override
  String get actionToastsTitle => 'Action messages';

  @override
  String get actionToastsHint =>
      'Pop up at the bottom after every action: saved, moved, pinned.';

  @override
  String get trashKeepTitle => 'Keep deleted notes for 30 days';

  @override
  String get trashKeepHint =>
      'A deleted note stays in the trash, where you can restore it.';

  @override
  String get trashOffHint =>
      'The trash is off: a deleted note is erased at once, for good.';

  @override
  String get homeTopFold => 'Collapse the top';

  @override
  String get homeTopUnfold => 'Expand the top';

  @override
  String get feedToNewest => 'To the newest notes';

  @override
  String get settingsSearch => 'Search settings';

  @override
  String get settingsSearchEmpty => 'No such setting';

  @override
  String get settingsSearchEmptyHint => 'Try another word for it.';

  @override
  String get edgeLockedTitle => 'Notes are locked';

  @override
  String get edgeLockedHint =>
      'You can add a new one right here; open the rest in Stowa.';

  @override
  String get edgeHiddenTitle => 'Hidden folders are open';

  @override
  String get edgeHiddenHint =>
      'Close them in Stowa and your notes will show up here again.';

  @override
  String selFoldersAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count folders? Their notes stay without a folder.',
      one: 'Delete $count folder? Its notes stay without a folder.',
    );
    return '$_temp0';
  }

  @override
  String selNotesToTrash(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes go to the trash.',
      one: '$count note goes to the trash.',
    );
    return '$_temp0';
  }

  @override
  String selFoldersDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders deleted',
      one: '$count folder deleted',
    );
    return '$_temp0';
  }

  @override
  String get repeatTitle => 'Repeat';

  @override
  String get repeatNever => 'Don’t repeat';

  @override
  String get repeatCustom => 'Custom period';

  @override
  String repeatHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count hours',
    );
    return '$_temp0';
  }

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count days',
    );
    return '$_temp0';
  }

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count weeks',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count months',
    );
    return '$_temp0';
  }

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count years',
    );
    return '$_temp0';
  }

  @override
  String repeatOnDay(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'every Monday',
      'd2': 'every Tuesday',
      'd3': 'every Wednesday',
      'd4': 'every Thursday',
      'd5': 'every Friday',
      'd6': 'every Saturday',
      'other': 'every Sunday',
    });
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'on weekdays';

  @override
  String get repeatWeekends => 'on weekends';

  @override
  String repeatMonthDay(Object days) {
    return 'every month on day $days';
  }

  @override
  String get repeatMonthEnd => 'on the last day of the month';

  @override
  String get repeatUnitMonths => 'Months';

  @override
  String get repeatUnitYears => 'Years';

  @override
  String get plansTitle => 'Plans';

  @override
  String get plansOverdue => 'Overdue';

  @override
  String get plansEarlier => 'Over a week ago';

  @override
  String get plansToday => 'Today';

  @override
  String get plansTomorrow => 'Tomorrow';

  @override
  String get plansByPlace => 'By place';

  @override
  String get plansEmpty =>
      'Write “every Monday take out the trash” and the reminder will show up here.';

  @override
  String get plansClear => 'Clear all';

  @override
  String plansCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders cleared',
      one: '$count reminder cleared',
    );
    return '$_temp0';
  }

  @override
  String get plansMove => 'Move';

  @override
  String get plansMoveOnce => 'Move only this time';

  @override
  String get plansInHour => 'In an hour';

  @override
  String get plansTonight => 'This evening';

  @override
  String get plansMorning => 'Tomorrow morning';

  @override
  String get plansNextWeek => 'In a week';

  @override
  String get plansPick => 'Pick a day and time';

  @override
  String get repeatEachHour => 'every hour';

  @override
  String get repeatEachDay => 'every day';

  @override
  String get repeatEachWeek => 'every week';

  @override
  String get repeatEachYear => 'every year';
}
