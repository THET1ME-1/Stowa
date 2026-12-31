// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class LRo extends L {
  LRo([String locale = 'ro']) : super(locale);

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
  String get savePhotosHint =>
      'poți adăuga descrierea și etichetele mai târziu';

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
  String get reasonNone => 'fără dosar deocamdată, sortez mai târziu';

  @override
  String get reasonAsIs => 'unsorted, as asked';

  @override
  String get actionStow => 'Pune';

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
  String get cmdRemind => 'amintește';

  @override
  String get cmdTask => 'sarcină';

  @override
  String get cmdList => 'listă';

  @override
  String get cmdFind => 'caută';

  @override
  String get cmdInbox => 'primite';

  @override
  String get cmdRemindHint => 'Spune când: „mâine la 10”, „vineri”';

  @override
  String get cmdTaskHint => 'Se salvează cu o bifă';

  @override
  String get cmdListHint => 'Fiecare rând sau virgulă devine un punct';

  @override
  String get cmdFindHint => 'Doar caută, nu salva nimic';

  @override
  String get cmdInboxHint => 'Păstrează așa cum e, nesortat';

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
  String get voiceSaved => 'Mesajul vocal a fost salvat';

  @override
  String get voiceTitle => 'Voice note';

  @override
  String get voiceCancel => 'Cancel recording';

  @override
  String get voiceFold => 'Minimizează înregistrarea';

  @override
  String get voiceUnfold => 'Deschide înregistrarea';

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
  String get tabsSection => 'File';

  @override
  String get tabCloseTitle => 'Butonul de închidere al filei';

  @override
  String get tabCloseLeft => 'În stânga';

  @override
  String get tabCloseRight => 'În dreapta';

  @override
  String get tabsHint => 'Un dublu clic pe o filă o închide și el.';

  @override
  String get trayPhotos => 'Poze și clipuri';

  @override
  String get trayPickHint => 'Alege poze și clipuri din galerie';

  @override
  String get trayPickHintDesk =>
      'Alege fișiere, poze și clipuri sau trage-le în fereastră';

  @override
  String get trayPick => 'Alege';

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
  String get voiceNoTranscript => 'Fără transcriere';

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
  String get foldersTab => 'Dosare';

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
  String get itemMore => 'Mai mult';

  @override
  String get itemAppend => 'Adaugă';

  @override
  String get itemShare => 'Distribuie';

  @override
  String get itemAutosave => 'Se salvează singur';

  @override
  String itemPhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fotografii',
      few: '$count fotografii',
      one: '$count fotografie',
    );
    return '$_temp0';
  }

  @override
  String get tagAddShort => 'Etichetă';

  @override
  String get itemOpenLink => 'Deschide';

  @override
  String get itemWatch => 'Vizionează';

  @override
  String get fileOpenFailed => 'Nicio aplicație nu poate deschide fișierul';

  @override
  String get linkOpenFailed => 'Linkul nu s-a deschis';

  @override
  String photoCounter(Object count, Object index) {
    return '$index din $count';
  }

  @override
  String get photoToGallery => 'În galerie';

  @override
  String get photoSaved => 'Salvat în galerie';

  @override
  String get photoSaveFailed => 'Nu s-a salvat: fără acces la galerie';

  @override
  String get photoClose => 'Închide';

  @override
  String get voiceSpeed => 'Viteză';

  @override
  String autoSorted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe similare sortate',
      few: '$count notițe similare sortate',
      one: '$count notiță similară sortată',
    );
    return '$_temp0';
  }

  @override
  String get relatedTitle => 'Legate';

  @override
  String relatedWords(Object words) {
    return 'în comun: $words';
  }

  @override
  String relatedSite(Object site) {
    return 'același site, $site';
  }

  @override
  String get relatedHide => 'Nu sunt legate';

  @override
  String get relatedHidden => 'Nu le mai arăt împreună';

  @override
  String aiSortedInto(String folder) {
    return 'Pus în „$folder”';
  }

  @override
  String get aiOtherFolder => 'Alta';

  @override
  String get aiPausedAuth => 'Sortare oprită: cheia a fost respinsă';

  @override
  String get aiPausedPayment => 'Sortare oprită: cheia nu mai are credit';

  @override
  String get aiPausedAction => 'Verifică cheia';

  @override
  String get settingsTitle => 'Setări';

  @override
  String get settingsAi => 'Sortare AI';

  @override
  String get aiStateOff => 'Oprită';

  @override
  String get aiStateOffHint =>
      'Adaugă cheia ta și notițele fără dosar se sortează singure.';

  @override
  String get aiStateOn => 'Pornită';

  @override
  String aiStateWait(String time) {
    return 'Furnizorul cere să aștepți până la $time';
  }

  @override
  String aiQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe așteaptă',
      few: '$count notițe așteaptă',
      one: '$count notiță așteaptă',
    );
    return '$_temp0';
  }

  @override
  String get aiSortNow => 'Sortează acum';

  @override
  String get aiKey => 'Cheie';

  @override
  String get aiKeyNone => 'Nesetată';

  @override
  String get aiKeySet => 'Setată';

  @override
  String get aiKeyPaste => 'Lipește';

  @override
  String get aiKeySave => 'Salvează și verifică';

  @override
  String get aiKeyRemove => 'Șterge cheia';

  @override
  String get aiKeyWhere =>
      'Lipește cheia oricărui furnizor: Stowa îl recunoaște după începutul cheii.';

  @override
  String get aiCheckOk => 'Cheia funcționează';

  @override
  String get aiCheckAuth => 'Furnizorul a respins cheia';

  @override
  String get aiCheckPayment => 'Cheia nu are credit';

  @override
  String get aiCheckRate => 'Furnizorul cere să aștepți';

  @override
  String get aiCheckNetwork => 'Furnizorul nu răspunde';

  @override
  String get aiCheckServer => 'Furnizorul a răspuns cu o eroare';

  @override
  String get aiProvider => 'Furnizor';

  @override
  String get aiProviderHint =>
      'Adresa unui API compatibil OpenAI, gol înseamnă OpenRouter.';

  @override
  String get aiSortModel => 'Model de sortare';

  @override
  String get aiSpeechModel => 'Transcriere vocală';

  @override
  String get aiSpeechOff => 'Oprită';

  @override
  String get aiModelsSearch => 'Caută un model';

  @override
  String get aiModelFree => 'gratuit';

  @override
  String get aiModelVision => 'vede poze';

  @override
  String get aiModelsNeedKey => 'Lista de modele apare după cheie';

  @override
  String get aiModelsFailed => 'Lista de modele nu s-a încărcat';

  @override
  String aiModelOwn(String name) {
    return 'Proprie: „$name”';
  }

  @override
  String get settingsLanguage => 'Limbă';

  @override
  String get languageSystem => 'Ca în sistem';

  @override
  String settingsVersion(String version) {
    return 'Stowa $version';
  }

  @override
  String get trashTitle => 'Coș';

  @override
  String get trashEmpty => 'Coșul e gol';

  @override
  String get trashHint =>
      'Ce ștergi stă aici 30 de zile, apoi se șterge cu tot cu fișiere.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile rămase',
      few: '$count zile rămase',
      one: '$count zi rămasă',
    );
    return '$_temp0';
  }

  @override
  String trashFrom(String folder) {
    return 'din „$folder”';
  }

  @override
  String get trashPurge => 'Șterge definitiv';

  @override
  String get trashPurgeAll => 'Golește coșul';

  @override
  String trashPurgeAllAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe se șterg definitiv. Nu se poate anula.',
      few: '$count notițe se șterg definitiv. Nu se poate anula.',
      one: '$count notiță se șterge definitiv. Nu se poate anula.',
    );
    return '$_temp0';
  }

  @override
  String trashRestored(String title) {
    return 'Am readus „$title”';
  }

  @override
  String get trashPurged => 'Șters definitiv';

  @override
  String get settingsData => 'Date';

  @override
  String get backupSave => 'Salvează o copie';

  @override
  String get backupSaveHint =>
      'Toate notițele, dosarele și fișierele într-un singur fișier, fără cheia AI.';

  @override
  String get backupRestore => 'Restaurează din copie';

  @override
  String backupRestoreAsk(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de notițe din copia de la $date înlocuiesc tot ce ai acum.',
      few: '$count notițe din copia de la $date înlocuiesc tot ce ai acum.',
      one: '$count notiță din copia de la $date înlocuiește tot ce ai acum.',
    );
    return '$_temp0';
  }

  @override
  String get backupReplace => 'Înlocuiește';

  @override
  String get backupRestored => 'Restaurat din copie';

  @override
  String get backupNotStowa => 'Nu e o copie Stowa';

  @override
  String get backupTooNew =>
      'Copia e făcută de un Stowa mai nou. Actualizează aplicația';

  @override
  String get backupFailed => 'Copia nu a reușit';

  @override
  String get folderNewBadge => 'nou';

  @override
  String get aiSortingNow => 'Sortez…';

  @override
  String get aiLog => 'Jurnal cereri';

  @override
  String get aiLogEmpty => 'Încă nu au fost cereri către furnizor';

  @override
  String get aiLogCluster => 'Dosare noi din „Fără dosar”';

  @override
  String get aiCheckTimeout => 'Modelul nu a răspuns la timp';

  @override
  String get tgTitle => 'Botul tău Telegram';

  @override
  String get tgNone => 'Neconectat';

  @override
  String get tgHowTo =>
      '1. Deschide @BotFather în Telegram și trimite /⁠newbot.\n2. Dă-i un nume, BotFather îți trimite un token.\n3. Lipește tokenul aici.\n4. Scrie-i botului orice: de atunci ascultă doar de tine, iar ce îi trimiți ajunge în Stowa.';

  @override
  String get tgConnect => 'Conectează';

  @override
  String tgOwner(String name) {
    return 'Ascultă doar de $name';
  }

  @override
  String get tgWaitingOwner => 'Scrie-i botului orice ca să te țină minte';

  @override
  String get tgOpenBot => 'Deschide botul';

  @override
  String get tgDisconnect => 'Deconectează botul';

  @override
  String get tgBadToken => 'Telegram a respins tokenul';

  @override
  String get tgOffline => 'Telegram nu răspunde';

  @override
  String tgPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de mesaje preluate',
      few: '$count mesaje preluate',
      one: '$count mesaj preluat',
    );
    return '$_temp0';
  }

  @override
  String get settingsOutside => 'Din afară';

  @override
  String selCount(int count) {
    return 'Selectate: $count';
  }

  @override
  String get selClear => 'Anulează selecția';

  @override
  String get selAll => 'Selectează tot';

  @override
  String get selMove => 'Mută';

  @override
  String get selTag => 'Etichetă';

  @override
  String get selUntag => 'Scoate eticheta';

  @override
  String get selDelete => 'Șterge';

  @override
  String selMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe mutate în „$folder”',
      few: '$count notițe mutate în „$folder”',
      one: '$count notiță mutată în „$folder”',
    );
    return '$_temp0';
  }

  @override
  String selDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe șterse',
      few: '$count notițe șterse',
      one: '$count notiță ștearsă',
    );
    return '$_temp0';
  }

  @override
  String selTagged(String tag) {
    return 'Etichetat #$tag';
  }

  @override
  String selUntagged(String tag) {
    return 'Scos #$tag';
  }

  @override
  String get tagPickTitle => 'Ce etichetă';

  @override
  String get folderCanvas => 'Pânză';

  @override
  String get canvasFit => 'Încadrează tot';

  @override
  String get canvasNote => 'Notiță';

  @override
  String get canvasNoteHint => 'Ce să scrii pe pânză';

  @override
  String get graphTitle => 'Graful legăturilor';

  @override
  String get graphEmpty =>
      'Încă nu sunt legături. Apar când notițele au cuvinte comune sau AI le leagă.';

  @override
  String get graphFailed => 'Graful nu s-a construit';

  @override
  String copyPartlyFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fișiere nu s-au salvat: aplicația nu a dat acces',
      few: '$count fișiere nu s-au salvat: aplicația nu a dat acces',
      one: '$count fișier nu s-a salvat: aplicația nu a dat acces',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Hartă';

  @override
  String get mapEmpty =>
      'Încă nimic nu are loc. Notițele noi țin minte unde le-ai salvat și apar aici.';

  @override
  String get mapWhereAmI => 'Unde sunt';

  @override
  String get mapPlaceUnnamed => 'Loc fără nume';

  @override
  String get placeSetting => 'Ține minte unde a fost salvat';

  @override
  String get placeSettingHint =>
      'Locul apare în notiță și pe hartă, din telefon pleacă doar cererea numelui străzii.';

  @override
  String panelLooking(Object what) {
    return 'Caut: $what';
  }

  @override
  String get foundAtPlace => 'după loc';

  @override
  String fileSaving(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fișiere se salvează',
      one: '$count fișier se salvează',
    );
    return '$_temp0';
  }

  @override
  String get fileSavingHint =>
      'Poți închide aplicația, iar originalul îl poți șterge când dispare bara.';

  @override
  String get foundInFile => 'în fișier';

  @override
  String get foundOnPage => 'pe pagină';

  @override
  String get foundInPhotoInfo => 'în datele fotografiei';

  @override
  String documentSheet(Object name) {
    return 'foaia „$name”';
  }

  @override
  String documentSlide(Object number) {
    return 'diapozitivul $number';
  }

  @override
  String documentChapter(Object number) {
    return 'capitolul $number';
  }

  @override
  String get factCall => 'Sună';

  @override
  String get factWrite => 'Scrie';

  @override
  String get factCopy => 'Copiază';

  @override
  String photoTaken(Object date) {
    return 'Făcută pe $date';
  }

  @override
  String foundInSubtitles(Object time) {
    return 'în subtitrări · $time';
  }

  @override
  String foundInChapters(Object time) {
    return 'în capitole · $time';
  }

  @override
  String get foundInIngredients => 'în ingrediente';

  @override
  String get foundAtAddress => 'după adresă';

  @override
  String get foundInHashtags => 'în hashtaguri';

  @override
  String get watchFromHere => 'Vezi de aici';

  @override
  String get pageRecipe => 'rețetă';

  @override
  String get pageProduct => 'produs';

  @override
  String get pageEvent => 'eveniment';

  @override
  String get pagePlace => 'loc';

  @override
  String get pageMovie => 'film';

  @override
  String get pageBook => 'carte';

  @override
  String get pageVideo => 'video';

  @override
  String get pageArticle => 'articol';

  @override
  String minutesShort(Object count) {
    return '$count min';
  }

  @override
  String servings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porții',
      one: '$count porție',
    );
    return '$_temp0';
  }

  @override
  String readingMinutes(Object count) {
    return '$count min de citit';
  }

  @override
  String get inStock => 'În stoc';

  @override
  String get outOfStock => 'Stoc epuizat';

  @override
  String get toShoppingList => 'În lista de cumpărături';

  @override
  String shoppingFor(Object name) {
    return 'De cumpărat: $name';
  }

  @override
  String get shoppingReady => 'Lista de cumpărături e gata';

  @override
  String get chaptersTitle => 'Capitole';

  @override
  String get authorTags => 'Etichetele autorului';

  @override
  String get pageSeries => 'serial';

  @override
  String get pageComic => 'bandă desenată';

  @override
  String get adultSetting => 'Arată 18+';

  @override
  String get adultSettingHint =>
      'Cât timp e dezactivat, copertele și descrierile paginilor 18+ sunt ascunse.';

  @override
  String get adultHidden =>
      'Descriere ascunsă: 18+. Se poate activa în setări.';

  @override
  String get vaultSetupTitle => 'Unde păstrezi notițele';

  @override
  String get vaultSetupHint =>
      'Nu știi ce să alegi? Apasă „Creează”: e un dosar obișnuit în telefon.';

  @override
  String get vaultCreate => 'Creează un seif';

  @override
  String get vaultCreateHint =>
      'Un dosar nou în memoria telefonului: notițele rămân chiar dacă ștergi aplicația.';

  @override
  String get vaultCreateButton => 'Creează';

  @override
  String get vaultOpen => 'Deschide un dosar ca seif';

  @override
  String get vaultOpenHint =>
      'Seiful Stowa de dinainte de reinstalare sau un seif Obsidian.';

  @override
  String get vaultOpenButton => 'Deschide';

  @override
  String get vaultInApp => 'Păstrează în aplicație';

  @override
  String get vaultInAppHint =>
      'Fără permisiuni, dar dacă ștergi aplicația, notițele dispar.';

  @override
  String get vaultInAppButton => 'Alege';

  @override
  String get vaultInAppWarning =>
      'Notițele vor sta în aplicație și dispar dacă o ștergi. Le poți muta mai târziu într-un dosar obișnuit, din setări.';

  @override
  String get vaultInAppConfirm => 'Păstrează în aplicație';

  @override
  String get vaultName => 'Numele seifului';

  @override
  String get vaultPlace => 'Unde';

  @override
  String get vaultAccessTitle => 'E nevoie de acces la fișiere';

  @override
  String get vaultAccessHint =>
      'Ca să păstrezi notițele într-un dosar obișnuit, Android cere „Acces la toate fișierele”, dar Stowa atinge doar dosarul ei.';

  @override
  String get vaultAccessGrant => 'Deschide setările';

  @override
  String get vaultAccessDenied =>
      'Fără acces la fișiere, seiful din memoria telefonului nu merge';

  @override
  String vaultMoving(int done, int total) {
    return 'Mut: $done din $total';
  }

  @override
  String vaultBuilding(int done, int total) {
    return 'Construiesc indexul: $done din $total';
  }

  @override
  String vaultMoveFailed(int count) {
    return 'Nu s-a mutat tot, lipsesc: $count. Notițele au rămas unde erau.';
  }

  @override
  String get vaultMissingTitle => 'Seiful nu a fost găsit';

  @override
  String vaultMissingHint(String path) {
    return 'Dosarul $path lipsește sau Stowa a pierdut accesul la fișiere. Notițele din aplicație sunt în siguranță.';
  }

  @override
  String get vaultGrantAccess => 'Dă acces';

  @override
  String get vaultChooseAgain => 'Alege un dosar';

  @override
  String get vaultSection => 'Seif';

  @override
  String get vaultFolder => 'Dosar';

  @override
  String get vaultInsideApp => 'În aplicație';

  @override
  String get vaultMoveTo => 'Mută în alt dosar';

  @override
  String get vaultRebuild => 'Reconstruiește indexul';

  @override
  String get vaultSettingHint =>
      'Notițele sunt fișiere .md obișnuite, le deschide și Obsidian.';

  @override
  String get vaultMoved => 'Seiful a fost mutat';

  @override
  String get vaultRebuilt => 'Indexul a fost refăcut';

  @override
  String vaultSyncing(int done, int total) {
    return 'Sincronizare notițe $done din $total';
  }

  @override
  String repeatIn(String folder, String date) {
    return 'Aceeași e în dosarul „$folder” din $date';
  }

  @override
  String repeatNoFolder(String date) {
    return 'Aceeași e fără dosar din $date';
  }

  @override
  String get settingsImport => 'Import';

  @override
  String get importTelegram => 'Din Telegram';

  @override
  String get importTelegramHint =>
      'Alege dosarul exportului „Mesaje salvate” din Telegram Desktop.';

  @override
  String importProgress(int done, int total) {
    return 'Import $done din $total';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe importate',
      few: '$count notițe importate',
      one: '$count notiță importată',
    );
    return '$_temp0';
  }

  @override
  String importRepeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count existau deja',
      one: '$count exista deja',
    );
    return '$_temp0';
  }

  @override
  String get importNotTelegram =>
      'Nu există export Telegram în acest dosar: e nevoie de messages.html sau result.json';

  @override
  String importMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fișiere lipsesc din export',
      few: '$count fișiere lipsesc din export',
      one: '$count fișier lipsește din export',
    );
    return '$_temp0 — activează fișierele în setările exportului și importă din nou';
  }

  @override
  String importFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe importate anterior au primit fișierele',
      few: '$count notițe importate anterior au primit fișierele',
      one: '$count notiță importată anterior a primit fișierele',
    );
    return '$_temp0';
  }

  @override
  String get returnChannel => 'Reveniri';

  @override
  String get returnWatchTitle => 'De văzut mai târziu';

  @override
  String returnVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de videoclipuri',
      few: '$count videoclipuri',
      one: '$count videoclip',
    );
    return '$_temp0';
  }

  @override
  String returnArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de articole',
      few: '$count articole',
      one: '$count articol',
    );
    return '$_temp0';
  }

  @override
  String returnMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de minute',
      few: '$count minute',
      one: '$count minut',
    );
    return '$_temp0';
  }

  @override
  String returnAnd(String first, String second) {
    return '$first și $second';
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
      other: 'Acum $count de ani',
      few: 'Acum $count ani',
      one: 'Acum un an',
    );
    return '$_temp0';
  }

  @override
  String get returnMonthAgo => 'Acum o lună';

  @override
  String get returnWeekAgo => 'Acum o săptămână';

  @override
  String returnDayOne(String title) {
    return '„$title”';
  }

  @override
  String returnDayMore(String title, int count) {
    return '„$title” și încă $count';
  }

  @override
  String get returnOnThisDay => 'În această zi';

  @override
  String get returnWeekTitle => 'Săptămâna în Stowa';

  @override
  String returnWeekSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe săptămâna aceasta',
      few: '$count notițe săptămâna aceasta',
      one: '$count notiță săptămâna aceasta',
    );
    return '$_temp0';
  }

  @override
  String returnWeekUnopened(int count) {
    return '$count nedeschise';
  }

  @override
  String returnWeekUnsorted(int count) {
    return '$count fără dosar';
  }

  @override
  String get returnWeekUnopenedTitle => 'Nedeschise';

  @override
  String get returnWeekUnsortedTitle => 'Fără dosar';

  @override
  String returnShopTitle(String shop) {
    return 'La $shop';
  }

  @override
  String returnShopMore(String items, int count) {
    return '$items și încă $count';
  }

  @override
  String get returnShopping => 'De cumpărat';

  @override
  String get settingsReturns => 'Notificări';

  @override
  String get returnWeekSetting => 'Rezumatul săptămânii';

  @override
  String get returnShoppingSetting => 'Cumpărături lângă magazin';

  @override
  String get returnEveningRow => 'Seara la';

  @override
  String get returnQuietRow => 'Ore de liniște';

  @override
  String get returnWeekDayRow => 'Ziua rezumatului';

  @override
  String get returnSettingsHint => 'Cel mult o notificare pe zi, fără sunet.';

  @override
  String returnRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get returnQuietFrom => 'Liniște de la';

  @override
  String get returnQuietTo => 'Liniște până la';

  @override
  String get returnWatchEmpty => 'Coada e goală: ai văzut tot ce e nou.';

  @override
  String get returnDayEmpty => 'În această zi nu ai salvat nimic înainte.';

  @override
  String get returnWeekEmpty => 'Nimic salvat săptămâna aceasta.';

  @override
  String get returnShoppingEmpty => 'Nimic de cumpărat: listele sunt bifate.';

  @override
  String returnMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get returnsAskTitle => 'Să-ți readuc aminte ce ai salvat?';

  @override
  String get returnsAskBody =>
      'O singură notificare fără sunet, seara, îți amintește ce ai salvat.';

  @override
  String get returnsAskOn => 'Activează';

  @override
  String get returnsAskLater => 'Nu acum';

  @override
  String get placeRemindHome => 'Amintește acasă';

  @override
  String get placeRemindWork => 'Amintește la serviciu';

  @override
  String get placeRemindHere => 'Amintește aici';

  @override
  String get placeRemindShop => 'Amintește la magazin';

  @override
  String placeRemindAt(String place) {
    return 'Amintește la $place';
  }

  @override
  String get composerRemovePlace => 'Fără memento după loc';

  @override
  String get placesTitle => 'Locuri';

  @override
  String get placesHome => 'Acasă';

  @override
  String get placesWork => 'Serviciu';

  @override
  String get placesShops => 'Magazine';

  @override
  String get placesNotSet => 'Nesetat';

  @override
  String placesWifi(String name) {
    return 'Wi-Fi: $name';
  }

  @override
  String get placesImHome => 'Sunt acasă acum';

  @override
  String get placesImWork => 'Sunt la serviciu acum';

  @override
  String get placesImShop => 'Sunt la magazin — salvează';

  @override
  String placesGuessHome(String name) {
    return 'Se pare că acasă e $name';
  }

  @override
  String placesGuessWork(String name) {
    return 'Se pare că serviciul e $name';
  }

  @override
  String get placesRemove => 'Elimină';

  @override
  String get placesShopName => 'Numele magazinului';

  @override
  String get placesSave => 'Salvează';

  @override
  String get placesNoFix =>
      'Nu am aflat unde ești. Verifică dacă localizarea e pornită și permisă pentru Stowa.';

  @override
  String get placesPermissionTitle => 'E nevoie de localizare „mereu”';

  @override
  String get placesPermissionBody =>
      'Ca să-ți amintească la un loc, Stowa folosește locația în fundal, chiar și când aplicația e închisă: pentru asta permite localizarea „mereu”.';

  @override
  String get placesPermissionAllow => 'Permite';

  @override
  String get placesHint =>
      'Scrie „amintește-mi la farmacie” și Stowa îți amintește acolo.';

  @override
  String placesShopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de magazine',
      few: '$count magazine',
      one: '$count magazin',
    );
    return '$_temp0';
  }

  @override
  String get itemRemindTime => 'La o oră';

  @override
  String get itemPlaceChange => 'Alt loc';

  @override
  String get placesMissingHome =>
      'Acasă nu e setat încă: Stowa îți va aminti după ce îl setezi în Locuri';

  @override
  String get placesMissingWork =>
      'Serviciul nu e setat încă: Stowa îți va aminti după ce îl setezi în Locuri';

  @override
  String get placesMissingShop =>
      'Încă nu ai magazine: salvează măcar unul în Locuri';

  @override
  String get placeChannel => 'Mementouri după loc';

  @override
  String get remindPlaceNeedsAlways =>
      'Ca să-ți amintească la un loc, Stowa folosește locația în fundal, chiar și când aplicația e închisă';

  @override
  String get lookColor => 'Culoare';

  @override
  String homeFoldersMore(Object count) {
    return 'Încă $count';
  }

  @override
  String homeChecksMore(Object count) {
    return 'încă $count';
  }

  @override
  String get catalogTitle => 'Catalog';

  @override
  String get catalogExpand => 'Extinde tot';

  @override
  String get catalogCollapse => 'Restrânge tot';

  @override
  String get catalogOpenFolder => 'Deschide dosarul';

  @override
  String foldersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de dosare',
      few: '$count dosare',
      one: '$count dosar',
    );
    return '$_temp0';
  }

  @override
  String readerOpen(Object count) {
    return 'Citește · $count min';
  }

  @override
  String get readerOriginal => 'Original';

  @override
  String get readerQuote => 'Citat';

  @override
  String get readerCopy => 'Copiază';

  @override
  String get readerNote => 'Notă';

  @override
  String get readerNoteHint => 'Notă la citat';

  @override
  String get readerRemove => 'Elimină';

  @override
  String get readerRemoved => 'Citat eliminat';

  @override
  String get readerGone => 'Originalul a fost șters · copia e salvată';

  @override
  String get readerNoCopy =>
      'Textul articolului nu s-a salvat. Îl poți deschide pe site.';

  @override
  String get readerImageOff => 'Imagine nesalvată';

  @override
  String get highlightsTitle => 'Citate';

  @override
  String get linkGone => 'Linkul nu se mai deschide';

  @override
  String get deadLinksTitle => 'Linkuri moarte';

  @override
  String get deadLinksAbout =>
      'O dată pe săptămână Stowa verifică linkurile și adună aici paginile șterse de site.';

  @override
  String get deadLinksEmpty => 'Toate linkurile se deschid';

  @override
  String get deadLinksCheck => 'Verifică acum';

  @override
  String get deadLinksChecking => 'Verific linkurile…';

  @override
  String get deadLinksKeep => 'Păstrează';

  @override
  String get deadLinksDelete => 'Șterge';

  @override
  String get deadLinksDeleted => 'Notița e în coș';

  @override
  String deadLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nu se deschid',
      few: '$count nu se deschid',
      one: '$count nu se deschide',
    );
    return '$_temp0';
  }

  @override
  String get articleImages => 'Imaginile articolelor';

  @override
  String get articleImagesAbout =>
      'Descarcă pe Wi-Fi ca să citești articolele cu imagini fără rețea';

  @override
  String get foundInArticle => 'în articol';

  @override
  String get foundInQuote => 'într-un citat';

  @override
  String get startOpen => 'La pornire deschide';

  @override
  String get startHome => 'Pagina principală';

  @override
  String get startLast => 'Ultima notiță';

  @override
  String get startRandom => 'O notiță la întâmplare';

  @override
  String get startHint =>
      'Ultima notiță te duce unde ai rămas, una la întâmplare îți amintește ceva salvat.';

  @override
  String get appearanceTitle => 'Aspect';

  @override
  String get appearanceTheme => 'Temă';

  @override
  String get themeLight => 'Luminoasă';

  @override
  String get themeDark => 'Întunecată';

  @override
  String get themeSystem => 'Ca în sistem';

  @override
  String get themeByTime => 'După ora zilei';

  @override
  String themeByTimeHint(String from, String until) {
    return 'Întunecată de la $from la $until';
  }

  @override
  String get appearanceColor => 'Culoare';

  @override
  String get colorGraphite => 'Grafit';

  @override
  String get colorCustom => 'Culoare proprie';

  @override
  String get colorFromWallpaper => 'Din fundal';

  @override
  String get colorIntensity => 'Intensitate';

  @override
  String get intensityVibrant => 'Viu';

  @override
  String get intensityFaithful => 'Exact';

  @override
  String get intensityHint =>
      '„Viu” nuanțează și fundalul, „Exact” îl lasă gri.';

  @override
  String get wallpaperColors => 'Culori din fundal';

  @override
  String get wallpaperColorsHint =>
      'Culoarea temei urmează fundalul telefonului';

  @override
  String get amoledTitle => 'Fundal negru';

  @override
  String get amoledHint =>
      'Negru pur pentru ecrane AMOLED, economisește bateria';

  @override
  String get pickerApply => 'Gata';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorAmber => 'Chihlimbar';

  @override
  String get colorLime => 'Lime';

  @override
  String get colorMint => 'Mentă';

  @override
  String get colorTeal => 'Turcoaz';

  @override
  String get colorBlue => 'Albastru';

  @override
  String get colorViolet => 'Violet';

  @override
  String get colorRose => 'Trandafir';

  @override
  String get folderNewInside => 'Dosar nou în interior';

  @override
  String get folderMoveTo => 'Mută în…';

  @override
  String get folderMoveTop => 'Sus, la nivelul de bază';

  @override
  String get folderMoveNone =>
      'Nu are unde fi mutat: dosarele se pot încadra pe cel mult trei niveluri';

  @override
  String get historyTitle => 'Istoric';

  @override
  String get historyNow => 'Acum';

  @override
  String get historyHint =>
      'Textul anterior se păstrează când editezi notița după o pauză.';

  @override
  String get historyNoChanges => 'Același text';

  @override
  String get historyText => 'Text';

  @override
  String get historyDiff => 'Față de acum';

  @override
  String get historyDiffHint =>
      'Tăiat: era în această versiune. Evidențiat: a apărut după';

  @override
  String get historyRestore => 'Restabilește această versiune';

  @override
  String get historyRestored => 'Versiune restabilită';

  @override
  String get sortByColor => 'După culoare';

  @override
  String qrWifi(String network) {
    return 'Wi-Fi „$network”';
  }

  @override
  String get qrCopyPassword => 'Copiază parola Wi-Fi';

  @override
  String get qrPasswordCopied => 'Parola a fost copiată';

  @override
  String get qrOpenLink => 'Deschide linkul din codul QR';

  @override
  String get qrCopyText => 'Copiază textul codului QR';

  @override
  String get foundInQr => 'în codul QR';

  @override
  String documentPage(String number) {
    return 'pag. $number';
  }

  @override
  String get titleDateSetting => 'Numele fotografiilor și videoclipurilor';

  @override
  String get titleDateShot => 'După data fotografierii';

  @override
  String get titleDateSaved => 'După data salvării';

  @override
  String get titleDateHint =>
      'Fotografiile și videoclipurile fără descriere primesc o dată în nume.';

  @override
  String get factPassword => 'Parolă ••••••';

  @override
  String factPasswordFor(String network) {
    return 'Wi-Fi „$network” ••••••';
  }

  @override
  String get factCopyPassword => 'Copiază parola';

  @override
  String factCard(String last) {
    return 'Card ••$last';
  }

  @override
  String get factCopyCard => 'Copiază numărul cardului';

  @override
  String factPromo(String code) {
    return 'Cod $code';
  }

  @override
  String get factCopyPromo => 'Copiază codul';

  @override
  String get factTrack => 'Urmărește coletul';

  @override
  String get factOnMap => 'Deschide pe hartă';

  @override
  String get workEndRow => 'Program până la';

  @override
  String get toChecklist => 'Ca listă de cumpărături';

  @override
  String get toChecklistHint => 'Transformă în bife';

  @override
  String get toChecklistDone => 'Lista de cumpărături e gata';

  @override
  String folderTotal(String sum) {
    return 'Total $sum';
  }

  @override
  String get smartSave => 'Dosar inteligent';

  @override
  String smartSaved(String name) {
    return 'Dosarul inteligent „$name” e pe ecranul principal';
  }

  @override
  String get smartEmpty => 'Încă nimic nu se potrivește';

  @override
  String get smartDelete => 'Șterge dosarul inteligent';

  @override
  String smartDeleted(String name) {
    return 'Dosarul „$name” a fost șters, notițele au rămas';
  }

  @override
  String suggestSite(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de linkuri',
      few: '$count linkuri',
      one: '$count link',
    );
    return '$_temp0 de pe $site fără dosar';
  }

  @override
  String suggestScreenshots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de capturi',
      few: '$count capturi',
      one: '$count captură',
    );
    return '$_temp0 fără dosar';
  }

  @override
  String suggestVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de videoclipuri',
      few: '$count videoclipuri',
      one: '$count videoclip',
    );
    return '$_temp0 fără dosar';
  }

  @override
  String suggestFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fișiere',
      few: '$count fișiere',
      one: '$count fișier',
    );
    return '$_temp0 fără dosar';
  }

  @override
  String suggestVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de mesaje vocale',
      few: '$count mesaje vocale',
      one: '$count mesaj vocal',
    );
    return '$_temp0 fără dosar';
  }

  @override
  String suggestSiteBody(String name) {
    return 'Faci dosarul „$name”? Linkurile noi de pe acest site vor ajunge acolo singure.';
  }

  @override
  String suggestBody(String name) {
    return 'Faci dosarul „$name” și le muți acolo?';
  }

  @override
  String get suggestYes => 'Fă-l';

  @override
  String get suggestNo => 'Nu, mersi';

  @override
  String suggestDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe',
      few: '$count notițe',
      one: '$count notiță',
    );
    return 'Dosarul „$name”: $_temp0';
  }

  @override
  String get suggestScreenshotsName => 'Capturi';

  @override
  String get suggestVideosName => 'Videoclipuri';

  @override
  String get suggestFilesName => 'Fișiere';

  @override
  String get suggestVoicesName => 'Mesaje vocale';

  @override
  String get ruleIfPage => 'pagina e';

  @override
  String get ruleIfPriceAbove => 'preț peste';

  @override
  String get ruleIfPriceBelow => 'preț sub';

  @override
  String get ruleValuePrice => 'Suma, de ex. 1000';

  @override
  String rulePriceAboveValue(String value) {
    return 'peste $value';
  }

  @override
  String rulePriceBelowValue(String value) {
    return 'sub $value';
  }

  @override
  String get ruleThenRemind => 'amintește';

  @override
  String get remindHourBefore => 'cu o oră înainte';

  @override
  String get remindDayBefore => 'cu o zi înainte';

  @override
  String get remindWeekBefore => 'cu o săptămână înainte';

  @override
  String codeWait(Object seconds) {
    return 'Așteptați $seconds s';
  }

  @override
  String get codeFingerprint => 'Amprentă';

  @override
  String get codeErase => 'Șterge';

  @override
  String get codeDone => 'Gata';

  @override
  String get codeWrong => 'Cod greșit';

  @override
  String get codeCreateTitle => 'Alegeți un cod';

  @override
  String get codeRepeatTitle => 'Repetați codul';

  @override
  String get codeCreateHint =>
      'Între 6 și 12 cifre: dacă uitați codul, notițele ascunse se pierd pentru totdeauna.';

  @override
  String get codeMismatch => 'Codurile nu se potrivesc, alegeți altul';

  @override
  String get hiddenOpenReason => 'Deschide dosarele ascunse';

  @override
  String get hiddenOpenTitle => 'Codul dosarelor ascunse';

  @override
  String get codeForgot => 'Am uitat codul';

  @override
  String get codeOldTitle => 'Codul actual';

  @override
  String get codeNewTitle => 'Codul nou';

  @override
  String get codeChanged => 'Codul a fost schimbat';

  @override
  String get codeForgetTitle => 'Scoateți codul?';

  @override
  String get codeForgetText =>
      'Lacătul se oprește, iar dosarele ascunse se șterg împreună cu notițele. Nu vor mai putea fi recuperate.';

  @override
  String get codeForgetAction => 'Scoate codul și șterge ce e ascuns';

  @override
  String folderHidden(Object name) {
    return 'Dosarul „$name” e ascuns';
  }

  @override
  String folderUnhidden(Object name) {
    return 'Dosarul „$name” se vede din nou';
  }

  @override
  String get lockReason => 'Deblochează Stowa';

  @override
  String get lockTitle => 'Introduceți codul';

  @override
  String get codeEnterTitle => 'Introduceți codul';

  @override
  String get closeAfterNow => 'Imediat';

  @override
  String get closeAfterMinute => 'După un minut';

  @override
  String closeAfterMinutes(Object minutes) {
    return 'După $minutes minute';
  }

  @override
  String get privacySection => 'Confidențialitate';

  @override
  String get codeCreateRow => 'Creează un cod';

  @override
  String get appLockRow => 'Cod la pornire';

  @override
  String get fingerprintRow => 'Amprentă';

  @override
  String get closeAfterRow => 'Blochează din nou';

  @override
  String get hiddenCloseRow => 'Închide dosarele ascunse';

  @override
  String get hiddenOpenRow => 'Deschide dosarele ascunse';

  @override
  String get codeChangeRow => 'Schimbă codul';

  @override
  String get privacyHint =>
      'Dosarele ascunse sunt criptate și nu pot fi citite fără cod.';

  @override
  String get markdownExport => 'Exportă în Markdown';

  @override
  String get markdownNoVault => 'Alegeți mai întâi dosarul seifului';

  @override
  String get markdownHiddenAsk => 'Exportați și dosarele ascunse?';

  @override
  String get markdownHiddenHint =>
      'Notițele ascunse vor deveni fișiere obișnuite, le poate citi oricine are acest dosar.';

  @override
  String get markdownWithoutHidden => 'Fără cele ascunse';

  @override
  String get markdownWithHidden => 'Cu cele ascunse';

  @override
  String markdownDone(Object path) {
    return 'Exportat în $path';
  }

  @override
  String get markdownFailed => 'Nu am putut scrie în acest dosar';

  @override
  String get folderUnhide => 'Nu mai ascunde';

  @override
  String get folderHide => 'Ascunde dosarul';

  @override
  String get folderHiddenMark => 'ascuns';

  @override
  String get hiddenFolders => 'Dosare ascunse';

  @override
  String get hiddenReminder => 'Memento dintr-un dosar ascuns';

  @override
  String get aiFirst => 'AI are prioritate';

  @override
  String get aiFirstHint => 'Modelul verifică și ce a fost sortat fără el.';

  @override
  String get composerHintNoSearch => 'Aruncă orice';

  @override
  String get returnsOff => 'Oprit';

  @override
  String get crashSetting => 'Rapoarte de erori';

  @override
  String get crashSettingHint =>
      'Dezvoltatorul primește eroarea și modelul telefonului, fără notițe și nume de fișiere.';

  @override
  String get vaultInFiles => 'Fișiere → Stowa';

  @override
  String get vaultFilesHint =>
      'Notițele sunt fișiere .md obișnuite, pe care le vezi în aplicația Fișiere.';

  @override
  String get itemDateChange => 'Schimbă data';

  @override
  String get itemDateNow => 'Acum';

  @override
  String get itemDatePick => 'Alege ziua și ora';

  @override
  String get itemDateChanged => 'Data a fost schimbată';

  @override
  String get propertiesTitle => 'Proprietăți';

  @override
  String propertiesMore(Object count) {
    return 'Încă $count';
  }

  @override
  String get propertiesLess => 'Restrânge';

  @override
  String get propertyAdd => 'Adaugă o proprietate';

  @override
  String get propertyNew => 'Proprietate nouă';

  @override
  String get propertyEdit => 'Proprietate';

  @override
  String get propertyNameHint => 'Nume';

  @override
  String get propertyValueHint => 'Valoare';

  @override
  String get propertyListHint => 'Câte un element pe rând';

  @override
  String get propertyKindText => 'Text';

  @override
  String get propertyKindList => 'Listă';

  @override
  String get propertyKindNumber => 'Număr';

  @override
  String get propertyKindCheckbox => 'Bifă';

  @override
  String get propertyKindDate => 'Dată';

  @override
  String get propertyNameTaken => 'Proprietatea există deja';

  @override
  String get propertyNumberWrong => 'Introdu un număr';

  @override
  String get propertyDatePick => 'Alege ziua';

  @override
  String get propertyDelete => 'Șterge proprietatea';

  @override
  String get propertyRemoved => 'Proprietate ștearsă';

  @override
  String get propertyOtherHint =>
      'Valoarea aceasta se schimbă în fișierul notiței.';

  @override
  String get propertyYes => 'Da';

  @override
  String get propertyNo => 'Nu';

  @override
  String get lookSuggested => 'Se potrivesc cu numele';

  @override
  String get lookPopular => 'Frecvente';

  @override
  String get lookAll => 'Toate pictogramele';

  @override
  String get iconsNone =>
      'Nu există o astfel de pictogramă, încearcă alt cuvânt.';

  @override
  String get placeKindHome => 'Acasă';

  @override
  String get placeKindWork => 'Serviciu';

  @override
  String get placeKindStudy => 'Studii';

  @override
  String get placeKindShop => 'Magazin';

  @override
  String get placeKindPharmacy => 'Farmacie';

  @override
  String get placeKindFood => 'Cafenele și restaurante';

  @override
  String get placeKindSport => 'Sport';

  @override
  String get placeKindGuests => 'Prieteni și rude';

  @override
  String get placeKindOther => 'Altceva';

  @override
  String get placeRemindStudy => 'Amintește la studii';

  @override
  String get placeRemindPharmacy => 'Amintește la farmacie';

  @override
  String get placeRemindFood => 'Amintește la cafenea';

  @override
  String get placeRemindSport => 'Amintește la sală';

  @override
  String get placeRemindGuests => 'Amintește în vizită';

  @override
  String get placeRemindOther => 'Amintește la loc';

  @override
  String placeRemindDay(String place, String day) {
    return '$place · $day';
  }

  @override
  String get dayToday => 'azi';

  @override
  String get dayTomorrow => 'mâine';

  @override
  String get placesMissingKind =>
      'Nu există încă un astfel de loc: îți amintesc după ce îl adaugi în Locuri';

  @override
  String get placesAdd => 'Adaugă un loc';

  @override
  String get placesEmpty =>
      'Încă nu ai locuri: adaugă casa, serviciul, o cafenea preferată sau un prieten.';

  @override
  String get placeNewTitle => 'Loc nou';

  @override
  String get placeEditTitle => 'Loc';

  @override
  String get placeNameHint => 'Cum îl numești: Facultate, Sașa, Andy’s';

  @override
  String get placeKindTitle => 'Ce este';

  @override
  String get placeWhereTitle => 'Unde';

  @override
  String get placeHereNow => 'Sunt aici acum';

  @override
  String get placeMapHint => 'Mută harta: locul e unde e punctul din centru.';

  @override
  String get placeKindMore => 'Caută sau creează';

  @override
  String get placeKindSearchHint => 'Caută un tip sau numește-l pe al tău';

  @override
  String placeKindCreate(String name) {
    return 'Creează „$name”';
  }

  @override
  String get placeIcon => 'Pictogramă';

  @override
  String get lineLanguageHint =>
      'Nu înțeleg ora în cuvinte în limba asta — scrie cu cifre: 14:30';

  @override
  String get lineLanguageHide => 'Ascunde';

  @override
  String get placeSearchHint => 'Caută o adresă sau un loc';

  @override
  String get placeSearchNone => 'Nu s-a găsit nimic';

  @override
  String get placeMapEmpty =>
      'Caută adresa sau ține apăsat pe hartă ca să pui punctul';

  @override
  String get placeMapMove => 'Ține apăsat pe hartă ca să muți punctul';

  @override
  String get placePointMoved => 'Punct mutat';

  @override
  String get placeNoPoint => 'Niciun punct ales';

  @override
  String get placeKindOwn => 'Tip propriu';

  @override
  String placeRadiusValue(int meters) {
    return '$meters m';
  }

  @override
  String get placeRadiusTitle => 'Raza mementoului';

  @override
  String get relatedInText => 'în textul notiței';

  @override
  String get relatedBacklink => 'trimite aici';

  @override
  String get relatedManual => 'legătură manuală';

  @override
  String relatedAi(String reason) {
    return 'IA: $reason';
  }

  @override
  String get relatedAiPlain => 'legătură de la IA';

  @override
  String get relatedUnlink => 'Elimină legătura';

  @override
  String get relatedUnlinked => 'Legătură eliminată';

  @override
  String get linkAdd => 'Leagă de o notiță';

  @override
  String get linkAddShort => 'Legătură';

  @override
  String get linkSearchHint => 'Caută o notiță după cuvinte';

  @override
  String get linkNone => 'Nu există o asemenea notiță';

  @override
  String linkAdded(String title) {
    return 'Legată de „$title”';
  }

  @override
  String linkMissing(String title) {
    return 'Nu există notița „$title”';
  }

  @override
  String get settingsCatalog => 'Stocare';

  @override
  String get settingsLook => 'Aspect';

  @override
  String get settingsHelpers => 'Sortare și notificări';

  @override
  String get settingsCopies => 'Copii';

  @override
  String get vaultsSection => 'Seifuri';

  @override
  String get vaultOpenNow => 'Deschis';

  @override
  String get vaultAdd => 'Adaugă un seif';

  @override
  String get vaultAddNew => 'Creează unul nou';

  @override
  String get vaultAddNewHint => 'Un dosar gol pentru notițe noi';

  @override
  String get vaultAddOpen => 'Deschide un dosar';

  @override
  String get vaultAddOpenHint => 'Un seif Stowa mai vechi sau unul Obsidian';

  @override
  String get vaultsHint =>
      'Atinge alt seif ca să-l deschizi; mementourile vin doar din cel deschis.';

  @override
  String get vaultFolderGone => 'Dosarul nu a fost găsit';

  @override
  String get vaultForget => 'Scoate din listă';

  @override
  String get vaultForgetHint => 'Fișierele rămân în dosar';

  @override
  String get vaultForgotten =>
      'Seiful a fost scos din listă, fișierele sunt la locul lor';

  @override
  String get vaultOpenIt => 'Deschide';

  @override
  String get vaultAlreadyOpen => 'Acest seif e deja deschis';

  @override
  String vaultForeignAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sunt $count de fișiere',
      few: 'sunt $count fișiere',
      one: 'este $count fișier',
    );
    return 'În „$name” $_temp0, niciunul nu e notiță';
  }

  @override
  String vaultForeignMany(String name, int count) {
    return 'În „$name” sunt peste $count de fișiere, niciunul nu e notiță';
  }

  @override
  String get vaultForeignOpen => 'Fă-l totuși seif';

  @override
  String get vaultForeignOpenHint =>
      'Fiecare fișier devine o notiță-fișier separată';

  @override
  String get vaultHasNotes => 'Dosarul are deja notițe';

  @override
  String get vaultOpenSeparately => 'Deschide ca seif separat';

  @override
  String get vaultOpenSeparatelyHint => 'Cel actual rămâne în listă';

  @override
  String get vaultMergeHere => 'Mută aici și unește';

  @override
  String get vaultMergeHereHint =>
      'Notițele ambelor ajung într-un singur dosar';

  @override
  String vaultSwitching(String name) {
    return 'Deschid „$name”';
  }

  @override
  String get vaultChangeFolder => 'Schimbă dosarul';

  @override
  String vaultAllCount(int count) {
    return 'Toate seifurile · $count';
  }

  @override
  String get syncTitle => 'Stowa Sync';

  @override
  String get syncPaid => 'Cu plată';

  @override
  String get syncSoon => 'În curând';

  @override
  String get syncAbout =>
      'Notițele se vor potrivi singure pe telefon, tabletă și calculator.';

  @override
  String get syncLater =>
      'Abonamentul va apărea într-una dintre actualizările următoare.';

  @override
  String get syncOk => 'Am înțeles';

  @override
  String get itemPin => 'Fixează';

  @override
  String get itemUnpin => 'Anulează fixarea';

  @override
  String get itemPinned => 'Fixată sus pe pagina principală';

  @override
  String get itemUnpinned => 'Nu mai e fixată';

  @override
  String get homePinned => 'Fixate';

  @override
  String homePinnedMore(Object count) {
    return 'Încă $count';
  }

  @override
  String get homePinnedLess => 'Restrânge';

  @override
  String get catalogReorderHint =>
      'Ține apăsat pe un dosar și trage-l: pe pagina principală dosarele stau în aceeași ordine.';

  @override
  String linkCreate(Object title) {
    return 'Creează notița „$title”';
  }

  @override
  String get linkCreateAction => 'Creează';

  @override
  String homeMoreLines(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'încă $count de rânduri',
      few: 'încă $count rânduri',
      one: 'încă $count rând',
    );
    return '$_temp0';
  }

  @override
  String get edgeTitle => 'La îndemână';

  @override
  String get edgeSwitch => 'Cotoare la margine';

  @override
  String get edgeSwitchHint =>
      'Notițele fixate așteaptă la marginea ecranului, o atingere le deschide peste orice aplicație.';

  @override
  String get edgePlace => 'Unde';

  @override
  String get edgeLook => 'Aspect și loc';

  @override
  String get edgeDragHint => 'Trage cotoarele pe telefon în sus sau în jos.';

  @override
  String get edgeLeft => 'Stânga';

  @override
  String get edgeRight => 'Dreapta';

  @override
  String get edgeHeight => 'Înălțimea pe ecran';

  @override
  String get edgeHigher => 'mai sus';

  @override
  String get edgeMiddle => 'la mijloc';

  @override
  String get edgeLower => 'mai jos';

  @override
  String get edgeSize => 'Mărime';

  @override
  String get edgeThin => 'subțiri';

  @override
  String get edgeNormal => 'obișnuite';

  @override
  String get edgeLarge => 'mari';

  @override
  String get edgeAlpha => 'Vizibilitate';

  @override
  String get edgeHideVideo => 'Ascunde în video pe tot ecranul';

  @override
  String get edgeHideVideoHint =>
      'Cât timp un video sau un joc e pe tot ecranul, cotoarele nu încurcă.';

  @override
  String get edgeOff => 'Oprit';

  @override
  String get edgeRecent => 'Recente';

  @override
  String get edgeOpenApp => 'Deschide Stowa';

  @override
  String get edgeStick => 'Fixează ca autocolant';

  @override
  String get edgeSpinesSetup => 'Configurează cotoarele';

  @override
  String get edgeUnstick => 'Elimină autocolantul';

  @override
  String get edgeNearby => 'În apropiere';

  @override
  String get suggestPaste => 'Lipește din clipboard';

  @override
  String get edgeGestures => 'Gesturi';

  @override
  String get edgeGestureSwipe => 'Glisează în jos ca să scrii';

  @override
  String get edgeGestureSwipeHint => 'Rândul se deschide direct cu tastatura.';

  @override
  String get edgeGestureHold => 'Ține apăsat pentru o notă vocală';

  @override
  String get edgeGestureHoldHint =>
      'Înregistrarea continuă și fără deget, până apeși Salvează.';

  @override
  String get edgeGestureDouble => 'Atinge de două ori pentru ultima notiță';

  @override
  String get edgeGestureDoubleHint =>
      'O singură atingere reacționează atunci puțin mai târziu.';

  @override
  String get edgeVoiceChannel => 'Înregistrare vocală';

  @override
  String get edgeVoiceNow => 'Se înregistrează o notă vocală';

  @override
  String get importSummary =>
      'Telegram, Google Keep, marcaje, Obsidian, mymind';

  @override
  String get importKeep => 'Din Google Keep';

  @override
  String get importBookmarks => 'Marcajele browserului';

  @override
  String get importObsidian => 'Din Obsidian';

  @override
  String get importMymind => 'Din mymind';

  @override
  String get importScreenHint =>
      'Dezarhivează exportul pe telefon și alege dosarul lui, iar pentru marcaje — fișierul .html.';

  @override
  String get importNotKeep =>
      'În acest dosar nu sunt notițe Google Keep: alege dosarul Keep din Google Takeout';

  @override
  String get importNotBookmarks =>
      'Nu e un fișier de marcaje: exportă marcajele din browser ca .html';

  @override
  String get importNotObsidian => 'În acest dosar nu sunt notițe .md';

  @override
  String get importNotMymind => 'În acest dosar nu există cards.csv din mymind';

  @override
  String importFilesNotFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fișiere nu au fost găsite',
      few: '$count fișiere nu au fost găsite',
      one: '$count fișier nu a fost găsit',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyPolicy => 'Politica de confidențialitate';

  @override
  String get settingsHelp => 'Ajutor';

  @override
  String get feedbackRow => 'Raportează o problemă';

  @override
  String get feedbackRowHint =>
      'O eroare, o idee sau o întrebare, direct de aici';

  @override
  String get supportRow => 'Scrie asistenței';

  @override
  String get feedbackKindBug => 'Eroare';

  @override
  String get feedbackKindIdea => 'Idee';

  @override
  String get feedbackKindQuestion => 'Întrebare';

  @override
  String get feedbackField => 'Ce s-a întâmplat și ce făceai chiar înainte';

  @override
  String get feedbackAttach => 'Atașează versiunea și modelul telefonului';

  @override
  String get feedbackSend => 'Trimite';

  @override
  String get feedbackHint =>
      'Mesajul ajunge la noi. Lasă un e-mail dacă vrei răspuns.';

  @override
  String get feedbackEmail => 'E-mail pentru răspuns, dacă vrei unul';

  @override
  String get feedbackSentTitle => 'Trimis, mulțumim';

  @override
  String feedbackSentReply(String email) {
    return 'Îți răspundem la $email.';
  }

  @override
  String get feedbackSentQuiet =>
      'Nu ai lăsat un e-mail, așa că nu putem răspunde, dar îl citim.';

  @override
  String get feedbackAgain => 'Scrie încă unul';

  @override
  String get feedbackFailed =>
      'Nu s-a trimis. Verifică internetul și apasă din nou.';

  @override
  String get feedbackTooMany =>
      'Prea multe mesaje de pe acest telefon azi. Încearcă mâine sau scrie la e-mailul din Setări.';

  @override
  String get feedbackBadEmail => 'E-mailul pare greșit, verifică adresa.';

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
  String get canvasDefaultName => 'Fără titlu';

  @override
  String get baseDefaultName => 'Fără titlu';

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
  String get documentNew => 'Canvas sau bază';

  @override
  String get kindDrawing => 'Desen';

  @override
  String get kindsDrawing => 'Desene';

  @override
  String get drawingTexts => 'Textul desenului';

  @override
  String get drawingTextCopied => 'Text copiat';

  @override
  String get drawingEditInObsidian => 'Desenul se poate edita în Obsidian';

  @override
  String get drawingUnreadable =>
      'Desenul nu s-a putut citi, deschide-l în Obsidian';

  @override
  String drawingTextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de texte',
      few: '$count texte',
      one: '$count text',
    );
    return '$_temp0';
  }

  @override
  String get cmdCanvas => 'pânză';

  @override
  String get cmdBase => 'bază';

  @override
  String get cmdCanvasHint => 'O pânză nouă cu acest nume, se deschide imediat';

  @override
  String get cmdBaseHint =>
      'O bază nouă cu notițele dosarului, se deschide imediat';

  @override
  String get baseSort => 'Sortare';

  @override
  String get baseGroup => 'Grupare';

  @override
  String get baseFilter => 'Filtru';

  @override
  String get baseProperties => 'Proprietăți';

  @override
  String get baseSearch => 'Căutare';

  @override
  String get baseSearchHint => 'Caută în bază';

  @override
  String get baseCreate => 'Nouă';

  @override
  String baseShown(int shown, int total) {
    return 'Se arată $shown din $total';
  }

  @override
  String get baseSortAdd => 'Adaugă sortare';

  @override
  String get baseAscending => 'Crescător';

  @override
  String get baseDescending => 'Descrescător';

  @override
  String get baseGroupNone => 'Fără grupare';

  @override
  String get baseFilterAll => 'Toate vederile';

  @override
  String get baseFilterThis => 'Această vedere';

  @override
  String get baseFilterEmpty => 'Nicio condiție, se văd toate notițele.';

  @override
  String get baseJoinAll => 'Toate condițiile';

  @override
  String get baseJoinAny => 'Oricare dintre condiții';

  @override
  String get baseJoinNone => 'Niciuna dintre condiții';

  @override
  String get baseFilterAdd => 'Adaugă condiție';

  @override
  String get baseFilterAddGroup => 'Adaugă grup';

  @override
  String get baseMoveToAll => 'Mută în toate vederile';

  @override
  String get baseMoveToThis => 'Mută în această vedere';

  @override
  String get baseExpression => 'Expresie';

  @override
  String get baseValue => 'Valoare';

  @override
  String get baseOpIs => 'este';

  @override
  String get baseOpIsNot => 'nu este';

  @override
  String get baseOpContains => 'conține';

  @override
  String get baseOpNotContains => 'nu conține';

  @override
  String get baseOpStarts => 'începe cu';

  @override
  String get baseOpEnds => 'se termină cu';

  @override
  String get baseOpEmpty => 'este gol';

  @override
  String get baseOpNotEmpty => 'nu este gol';

  @override
  String get baseOpGreater => 'mai mare decât';

  @override
  String get baseOpAtLeast => 'cel puțin';

  @override
  String get baseOpLess => 'mai mic decât';

  @override
  String get baseOpAtMost => 'cel mult';

  @override
  String get baseOpHasTag => 'are eticheta';

  @override
  String get baseOpNotHasTag => 'nu are eticheta';

  @override
  String get baseOpInFolder => 'e în dosarul';

  @override
  String get baseOpNotInFolder => 'nu e în dosarul';

  @override
  String get baseOpHasLink => 'trimite la';

  @override
  String get baseFormulaAdd => 'Adaugă formulă';

  @override
  String get baseFormulaName => 'Nume';

  @override
  String baseFormulaError(String what) {
    return 'Nu am înțeles: $what';
  }

  @override
  String get baseFormulaEdit => 'Modifică formula';

  @override
  String get baseFormulaDelete => 'Șterge formula';

  @override
  String get baseRename => 'Redenumește';

  @override
  String get baseRemove => 'Elimină';

  @override
  String get baseColumnHide => 'Ascunde coloana';

  @override
  String get baseShownProps => 'Afișate';

  @override
  String get baseOtherProps => 'Alte proprietăți';

  @override
  String get baseSummary => 'Total';

  @override
  String get baseSummaryNone => 'Fără total';

  @override
  String get baseSumAverage => 'Medie';

  @override
  String get baseSumMedian => 'Mediană';

  @override
  String get baseSumMin => 'Minim';

  @override
  String get baseSumMax => 'Maxim';

  @override
  String get baseSumSum => 'Sumă';

  @override
  String get baseSumRange => 'Interval';

  @override
  String get baseSumStddev => 'Abatere';

  @override
  String get baseSumEarliest => 'Cea mai veche';

  @override
  String get baseSumLatest => 'Cea mai nouă';

  @override
  String get baseSumChecked => 'Bifate';

  @override
  String get baseSumUnchecked => 'Nebifate';

  @override
  String get baseSumEmpty => 'Goale';

  @override
  String get baseSumFilled => 'Completate';

  @override
  String get baseSumUnique => 'Distincte';

  @override
  String get baseViewAdd => 'Adaugă vedere';

  @override
  String get baseViewLayout => 'Aspect';

  @override
  String get baseViewCopy => 'Copie a vederii';

  @override
  String get baseViewDelete => 'Șterge vederea';

  @override
  String get baseViewSettings => 'Setările vederii';

  @override
  String get baseLayoutTable => 'Tabel';

  @override
  String get baseLayoutCards => 'Carduri';

  @override
  String get baseLayoutList => 'Listă';

  @override
  String get baseLayoutKanban => 'Panou';

  @override
  String get baseLayoutMap => 'Hartă';

  @override
  String get baseLimit => 'Câte se arată';

  @override
  String get baseLimitNone => 'Toate';

  @override
  String get baseImage => 'Imagine din proprietate';

  @override
  String get baseImageNone => 'Fără imagine';

  @override
  String get baseCardSize => 'Mărimea cardului';

  @override
  String get baseImageRatio => 'Proporția imaginii';

  @override
  String get baseImageFitCover => 'Decupează în cadru';

  @override
  String get baseImageFitContain => 'Întreagă';

  @override
  String get baseKanbanNeedsGroup =>
      'Alege la „Grupare” proprietatea pentru coloane.';

  @override
  String get baseUntitled => 'Fără titlu';

  @override
  String get baseColExt => 'Tip fișier';

  @override
  String get baseSectionNotes => 'Proprietățile notițelor';

  @override
  String get baseSectionFile => 'Fișier';

  @override
  String get folderCreateInside => 'Creează în interior';

  @override
  String get folderTileFolder => 'Dosar';

  @override
  String get folderTileCanvas => 'Pânză';

  @override
  String get folderTileBase => 'Bază';

  @override
  String get folderEdit => 'Nume și aspect';

  @override
  String get startStow => 'Scrie orice și apasă „Pune”.';

  @override
  String get startSearch =>
      'Același rând caută: scrie un cuvânt din notița ta.';

  @override
  String get startRemind => 'O oră în text e deja o amintire.';

  @override
  String get startFolder =>
      'Semnul @ pune notița într-un dosar, nou sau existent.';

  @override
  String get startTag =>
      'Semnul # pune o etichetă după care notița se găsește ușor.';

  @override
  String get startCommands =>
      'Semnul / deschide comenzile: listă, sarcină, pânză.';

  @override
  String get startTry => 'Încearcă';

  @override
  String get startSkip => 'Sari peste';

  @override
  String get startRemindExample => 'Sună-o pe mama mâine la 10';

  @override
  String get startFolderExample => '@Cumpărături ';

  @override
  String get startTagExample => '#idee ';

  @override
  String get lineExplainTag => 'Scrie un cuvânt: #idee, #muncă';

  @override
  String get lineExplainFolder =>
      'Scrie un nume: dacă există îl aleg, dacă nu îl creez';

  @override
  String get tipNoteBar => 'Jos: amintește, etichetă, alt dosar și distribuie.';

  @override
  String get tipLongPress =>
      'Ține apăsat pe o notiță sau un dosar ca să alegi mai multe și să le ștergi deodată.';

  @override
  String get tipCatalog =>
      'Ține apăsat un dosar și trage-l ca să schimbi ordinea.';

  @override
  String get tipFolderMenu =>
      'Cele trei puncte de sus: dosar în interior, pânză, bază, nume și culoare.';

  @override
  String get tipSort =>
      '„Sortează” arată notițele pe rând, iar tu pui fiecare într-un dosar.';

  @override
  String get tipCanvas => 'Atinge de două ori un loc gol ca să adaugi o carte.';

  @override
  String get tipBase =>
      'Pictogramele de sus: sortare, grup, filtru, coloane, căutare.';

  @override
  String get tipAiKey =>
      'Cheia se ia de la un furnizor de IA, pe openrouter.ai sunt modele gratuite.';

  @override
  String get tipEdge =>
      'Cotoarele sunt etichete subțiri la marginea ecranului, trage-le spre interior.';

  @override
  String get tipClose => 'Am înțeles';

  @override
  String get hintsToggle => 'Sfaturi';

  @override
  String get hintsRestart => 'Reia turul';

  @override
  String get hintsRestarted => 'Turul va începe pe ecranul principal';

  @override
  String get attachmentsSection => 'Atașamente';

  @override
  String get attachmentsShared => 'Într-un dosar comun';

  @override
  String get attachmentsNear => 'Lângă notiță';

  @override
  String get attachmentsSub => 'Într-un subdosar lângă notiță';

  @override
  String get attachmentsRoot => 'În rădăcina stocării';

  @override
  String get attachmentsHint =>
      'Se aplică fotografiilor și fișierelor noi, cele vechi rămân pe loc.';

  @override
  String get attachmentsWithObsidian => 'Aceeași setare ca în Obsidian';

  @override
  String get attachmentsNameLabel => 'Numele dosarului';

  @override
  String get attachmentsNameBad =>
      'Numele nu merge: fără punct la început și fără „..”.';

  @override
  String get attachmentsObsidianBroken =>
      'Setările Obsidian nu pot fi citite, alegerea nu s-a salvat.';

  @override
  String get codeCopy => 'Copiază codul';

  @override
  String get codeCopied => 'Copiat';

  @override
  String codeShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arată tot · $count de rânduri',
      few: 'Arată tot · $count rânduri',
      one: 'Arată tot · $count rând',
    );
    return '$_temp0';
  }

  @override
  String get codeCollapse => 'Restrânge';

  @override
  String get mdMath => 'Formulă';

  @override
  String get mdMathNext => 'Câmpul următor al formulei';

  @override
  String get enterKeyTitle => 'Tasta Enter';

  @override
  String get enterNewLine => 'Rând nou';

  @override
  String get enterStow => 'Salvează notița';

  @override
  String get enterHint =>
      'În câmpul de scriere pe tot ecranul, Enter începe mereu un rând nou.';

  @override
  String get noticePin => 'Fixează în notificări';

  @override
  String get noticeUnpin => 'Scoate din notificări';

  @override
  String get noticePinned => 'Notița e fixată în notificări';

  @override
  String get noticeUnpinned => 'Notița a fost scoasă din notificări';

  @override
  String get noticeChannel => 'Notițe fixate';

  @override
  String get noticeRemove => 'Scoate';

  @override
  String get noticeHiddenTitle => 'Notiță fixată';

  @override
  String get syncOff => 'Oprită';

  @override
  String get syncIntro =>
      'Notițele rămân la fel pe telefon și pe site și sunt criptate înainte să plece de pe dispozitiv.';

  @override
  String get syncEmail => 'E-mail';

  @override
  String get syncGetCode => 'Primește codul';

  @override
  String syncCodeSent(String email) {
    return 'Am trimis un cod la $email';
  }

  @override
  String get syncCode => 'Codul din e-mail';

  @override
  String get syncSignIn => 'Intră';

  @override
  String syncResendIn(int seconds) {
    return 'Retrimite în $seconds s';
  }

  @override
  String get syncResend => 'Trimite codul din nou';

  @override
  String get syncOtherEmail => 'Alt e-mail';

  @override
  String get syncWrongCode => 'Codul e greșit sau a expirat';

  @override
  String get syncMailFailed =>
      'E-mailul nu a plecat. Verifică conexiunea și încearcă din nou';

  @override
  String get syncNoServer => 'Serverul nu răspunde';

  @override
  String get syncNow => 'Sincronizează acum';

  @override
  String get syncRunning => 'Se sincronizează…';

  @override
  String syncLast(String time) {
    return 'Sincronizat la $time';
  }

  @override
  String get syncInactive => 'Sincronizarea nu e activă pentru acest cont';

  @override
  String get syncMassDelete =>
      'Au dispărut multe fișiere deodată, așa că nu au fost șterse pe celelalte dispozitive';

  @override
  String get syncVaultUnreadable => 'Nu am putut citi dosarul seifului';

  @override
  String get syncOffline =>
      'Serverul nu e disponibil. Sincronizarea va continua singură';

  @override
  String get syncOtherVault => 'Se sincronizează alt seif';

  @override
  String get syncNoVault => 'Alege mai întâi dosarul seifului';

  @override
  String get syncSignOut => 'Ieși';

  @override
  String get syncSignOutHint => 'Notițele rămân pe acest dispozitiv.';

  @override
  String get syncStepFolder => 'Dosar';

  @override
  String get syncStepReceive => 'Primire';

  @override
  String get syncStepSend => 'Trimitere';

  @override
  String get syncStepPlace => 'Notițe';

  @override
  String get syncDoingFolder => 'Verific dosarul';

  @override
  String get syncDoingReceive => 'Primesc de pe server';

  @override
  String get syncDoingSend => 'Compar și trimit';

  @override
  String get syncDoingPlace => 'Aranjez notițele';

  @override
  String syncOf(String done, String total) {
    return '$done din $total';
  }

  @override
  String syncOfMb(String done, String total) {
    return '$done din $total MB';
  }

  @override
  String syncOfGb(String done, String total) {
    return '$done din $total GB';
  }

  @override
  String syncPassReceived(int count) {
    return 'Primite: $count';
  }

  @override
  String syncPassSent(int count) {
    return 'Trimise: $count';
  }

  @override
  String syncPassBoth(int received, int sent) {
    return 'Primite: $received, trimise: $sent';
  }

  @override
  String get wsSections => 'Secțiuni';

  @override
  String get wsHome => 'Acasă';

  @override
  String get wsFind => 'Caută sau scrie';

  @override
  String get wsSplitRight => 'Împarte la dreapta';

  @override
  String get wsSplitDown => 'Împarte în jos';

  @override
  String get wsCloseTab => 'Închide fila';

  @override
  String get wsLeftDock => 'Panoul stâng';

  @override
  String get wsRightDock => 'Panoul drept';

  @override
  String get wsYearAgo => 'Acum un an';

  @override
  String get wsKeys => 'Comenzi rapide';

  @override
  String get wsTheme => 'Schimbă tema';

  @override
  String get wsInBrowser => 'În acest browser';

  @override
  String get wsSynced => 'Sincronizat';

  @override
  String get wsSyncOff => 'Sincronizare oprită';

  @override
  String get wsGroupNav => 'Căutare și navigare';

  @override
  String get wsGroupNotes => 'Notițe și dosare';

  @override
  String get wsGroupTabs => 'File și ferestre';

  @override
  String get wsGroupDocks => 'Panouri și aranjări';

  @override
  String get wsCmdPalette => 'Toate comenzile';

  @override
  String get wsCmdSwitch => 'Deschide notița după titlu';

  @override
  String get wsCmdHome => 'Acasă';

  @override
  String get wsCmdNew => 'Notiță nouă';

  @override
  String get wsCmdTrash => 'Mută în coș';

  @override
  String get wsCmdPin => 'Fixează notița';

  @override
  String get wsCmdMove => 'Mută în dosar';

  @override
  String get wsCmdEdit => 'Editează sau vezi notița';

  @override
  String get wsCmdReopen => 'Redeschide fila închisă';

  @override
  String get wsCmdNext => 'Fila următoare';

  @override
  String get wsCmdPrev => 'Fila anterioară';

  @override
  String get wsCmdNextPane => 'Fereastra următoare';

  @override
  String get wsCmdPrevPane => 'Fereastra anterioară';

  @override
  String get wsCmdClosePane => 'Închide fereastra';

  @override
  String get wsCmdTheme => 'Temă luminoasă sau întunecată';

  @override
  String get wsThen => 'apoi';

  @override
  String get wsKeysHint =>
      'O singură tastă fără Ctrl și Alt funcționează în afara unui câmp de text, iar tastele contează după locul lor pe tastatură, în orice aranjare.';

  @override
  String get wsKeysResetAll => 'Revino la toate';

  @override
  String get wsKeysAdd => 'Adaugă o combinație';

  @override
  String get wsKeysPress => 'Apasă o combinație · Esc anulează';

  @override
  String wsKeysTaken(String name) {
    return 'Combinația a fost luată de la „$name”';
  }

  @override
  String get wsKeysBrowser =>
      'Browserul păstrează această combinație pentru el';

  @override
  String get wsKeysReset => 'Revino';

  @override
  String get wsKeysRemove => 'Elimină';

  @override
  String get wsChanged => 'modificat';

  @override
  String get wsPaletteHint => 'Comandă sau titlu de notiță';

  @override
  String get wsOpenNoteFirst => 'Deschide întâi o notiță';

  @override
  String get wsAddPanel => 'Panou';

  @override
  String get wsToRight => 'În panoul drept';

  @override
  String get wsToLeft => 'În panoul stâng';

  @override
  String get wsHidePanel => 'Elimină panoul';

  @override
  String get wsPanelEmpty => 'Încă gol';

  @override
  String get canvasDropHint => 'Eliberați — fișierele apar pe pânză';

  @override
  String get tabBusyTitle => 'Stowa este deja deschisă în altă filă';

  @override
  String get tabBusyHint =>
      'Două file deschise simultan ar strica notițele, de aceea funcționează doar una.';

  @override
  String get tabBusyOpenHere => 'Deschide aici';

  @override
  String get tabBusyWaiting => 'Cealaltă filă închide notițele…';

  @override
  String backupMergeAsk(String date) {
    return 'Adaugi notițele din copia din $date? Cele de acum rămân, iar fișierele cu același nume sunt înlocuite.';
  }

  @override
  String get backupAdd => 'Adaugă';

  @override
  String get copyNudgeFirst =>
      'Notițele sunt doar în acest browser: salvează o copie ca să nu le pierzi.';

  @override
  String get copyNudgeStale => 'Copia notițelor este veche: salvează una nouă.';

  @override
  String get copyNudgeLater => 'Mai târziu';

  @override
  String get storageWeak =>
      'Browserul nu a oferit o stocare sigură: notițele pot dispărea la închiderea filei.';

  @override
  String get vaultBrowserHint =>
      'Notițele sunt în stocarea acestui browser și nu apar ca fișiere pe disc.';

  @override
  String vaultBuildingFiles(int done, int total) {
    return 'Verific fișierele: $done din $total';
  }

  @override
  String vaultBuildingExtras(int done, int total) {
    return 'Termin indexul: $done din $total';
  }

  @override
  String get wsEmptyTitle => 'Aici vor sta notițele tale';

  @override
  String get wsEmptyBody =>
      'Aruncă în bara de jos un gând, un link sau un fișier, iar Stowa le pune singură în dosare.';

  @override
  String get wsEmptyWrite => 'Scrie prima notiță';

  @override
  String get wsEmptyFolder => 'Fă un dosar';

  @override
  String get wsEmptyRestore => 'Restaurează o copie';

  @override
  String get itemPropFolder => 'Dosar';

  @override
  String get itemPropTags => 'Etichete';

  @override
  String get itemPropRemind => 'Amintește';

  @override
  String get itemPropPlace => 'Loc';

  @override
  String get itemPropCreated => 'Creată';

  @override
  String get itemPropTaken => 'Fotografiată';

  @override
  String get itemPropLinks => 'Legături';

  @override
  String get itemWriteMore => 'Adaugă text…';

  @override
  String get graphLoading => 'Așez legăturile…';

  @override
  String folderSubAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de dosare',
      few: '$count dosare',
      one: '$count dosar',
    );
    return 'Toate $_temp0';
  }

  @override
  String get folderSubLess => 'Restrânge';

  @override
  String get itemPlaceAdd => 'Adaugă locul';

  @override
  String get itemPlaceAddShort => 'Loc';

  @override
  String get itemPlaceTitle => 'Locul notiței';

  @override
  String get itemPlaceShowMap => 'Arată pe hartă';

  @override
  String get itemPlacePickMap => 'Alege pe hartă';

  @override
  String get itemPlaceRemove => 'Elimină locul';

  @override
  String get itemPlaceRemoved => 'Locul a fost eliminat';

  @override
  String get itemPlaceSetHere => 'Pune aici';

  @override
  String get itemPlaceMapHint => 'Mută harta, acul marchează locul';

  @override
  String get placesNoFixBrowser =>
      'Nu am aflat unde ești. Verifică dacă browserul permite Stowa să vadă locația.';

  @override
  String get rulesTab => 'Reguli';

  @override
  String get tagsIntro =>
      'O etichetă peste foldere: scrie #cuvânt în rând și găsești notițele din orice folder.';

  @override
  String get rulesIntro =>
      'O regulă sortează singură notițele noi: vede o etichetă, un site sau un cuvânt și pune notița într-un folder sau adaugă o etichetă.';

  @override
  String get rulesWhenWorks =>
      'Regulile se aplică notițelor noi și nu ating ce ai pus tu.';

  @override
  String get rulesEmpty =>
      'Încă nu ai reguli: începe cu un exemplu de mai jos.';

  @override
  String get rulesExamples => 'Exemple';

  @override
  String ruleWhenTag(String tag) {
    return 'Are eticheta #$tag';
  }

  @override
  String ruleWhenSite(String site) {
    return 'Link de pe $site';
  }

  @override
  String ruleWhenWord(String word) {
    return 'Textul conține „$word”';
  }

  @override
  String ruleWhenKind(String kind) {
    return 'Tipul notiței: $kind';
  }

  @override
  String ruleWhenPage(String page) {
    return 'Pagină: $page';
  }

  @override
  String ruleWhenPriceAbove(String value) {
    return 'Preț peste $value';
  }

  @override
  String ruleWhenPriceBelow(String value) {
    return 'Preț sub $value';
  }

  @override
  String ruleDoFolder(String folder) {
    return 'în folderul „$folder”';
  }

  @override
  String ruleDoTag(String tag) {
    return 'adaugă eticheta #$tag';
  }

  @override
  String ruleDoRemind(String when) {
    return 'amintește $when';
  }

  @override
  String get ruleCondTag => 'Are o etichetă';

  @override
  String get ruleCondTagHint => 'Ai pus o #etichetă când ai scris';

  @override
  String get ruleCondSite => 'Link de pe un site';

  @override
  String get ruleCondSiteHint => 'De exemplu, clipuri de pe youtube.com';

  @override
  String get ruleCondWord => 'Cuvânt în text';

  @override
  String get ruleCondWordHint => 'De exemplu, „cumpără” sau „rețetă”';

  @override
  String get ruleCondKind => 'Tipul notiței';

  @override
  String get ruleCondKindHint => 'Foto, video, mesaj vocal, fișier sau link';

  @override
  String get ruleCondPage => 'Tipul paginii';

  @override
  String get ruleCondPageHint =>
      'Un link către o rețetă, un produs, un eveniment sau un film';

  @override
  String get ruleCondPriceAbove => 'Preț peste';

  @override
  String get ruleCondPriceAboveHint => 'Notița are o sumă mai mare';

  @override
  String get ruleCondPriceBelow => 'Preț sub';

  @override
  String get ruleCondPriceBelowHint => 'Notița are o sumă mai mică';

  @override
  String get ruleActFolder => 'Pune în folder';

  @override
  String get ruleActFolderHint => 'Notița ajunge direct în acel folder';

  @override
  String get ruleActTag => 'Adaugă o etichetă';

  @override
  String get ruleActTagHint => 'Notița primește o etichetă';

  @override
  String get ruleActRemind => 'Amintește din timp';

  @override
  String get ruleActRemindHint => 'Doar pentru evenimente: înainte de început';

  @override
  String get ruleStepWhen => 'Când';

  @override
  String get ruleStepDo => 'Ce să facă';

  @override
  String get ruleFolderPick => 'Alege folderul';

  @override
  String get ruleSaveButton => 'Salvează regula';

  @override
  String get ruleValueTagHint => 'de exemplu, muncă';

  @override
  String get ruleValueWordHint => 'de exemplu, cumpără';

  @override
  String get ruleValueSiteHint => 'de exemplu, youtube.com';

  @override
  String get ruleExampleVideoTag => 'video';

  @override
  String get ruleExampleBuyWord => 'cumpără';

  @override
  String get ruleExampleShoppingTag => 'cumpărături';

  @override
  String get tagFolderRow => 'Pune în folder';

  @override
  String get tagFolderNone => 'Nu pune';

  @override
  String get tagFolderHint =>
      'Aceasta e o regulă: o vezi și o poți opri în fila „Reguli”.';

  @override
  String get tagPinHint =>
      'Eticheta apare în rândul de sus de pe pagina principală';

  @override
  String numberPadRange(String min, String max) {
    return 'De la $min la $max';
  }

  @override
  String get numberPadOpen => 'Scrie un număr';

  @override
  String tagShowNotes(String tag) {
    return 'Notițe cu #$tag';
  }

  @override
  String get panelHint => 'Notițele și căutarea trec prin fila Stowa deschisă.';

  @override
  String get panelEmpty =>
      'Scrie un gând sau caută o notiță: rândul le face pe amândouă.';

  @override
  String get panelLocked =>
      'Căutarea e blocată de codul de intrare; poți scrie în continuare.';

  @override
  String get panelOpened => 'Deschisă în fila Stowa';

  @override
  String get panelSaved => 'Salvate acum';

  @override
  String get panelWaiting => 'Aștept fila Stowa…';

  @override
  String get accountSignIn => 'Conectează-te';

  @override
  String get accountSignInHint => 'Dacă ai primit un abonament';

  @override
  String get accountTitle => 'Cont';

  @override
  String get signInTitle => 'Conectare';

  @override
  String get signInIntro =>
      'Îți trimitem un cod pe e-mail. Nu ai nevoie de parolă, iar contul apare singur la prima conectare.';

  @override
  String get accountDelete => 'Șterge contul';

  @override
  String accountDeleteAsk(String email) {
    return 'Ștergi contul $email?';
  }

  @override
  String get accountDeleteHint =>
      'Notițele de pe acest dispozitiv rămân. Copiile lor și abonamentul se șterg de pe server.';

  @override
  String get accountDeleteStorePlay =>
      'Un abonament Google Play nu se oprește singur: anulează-l în Google Play.';

  @override
  String get accountDeleteStoreApple =>
      'Un abonament App Store nu se oprește singur: anulează-l în setările Apple ID.';

  @override
  String get accountDeleteStoreAny =>
      'Un abonament Google Play sau App Store nu se oprește singur: anulează-l în magazin.';

  @override
  String get accountDeleteLive =>
      'Anulează mai întâi reînnoirea abonamentului, altfel plățile continuă.';

  @override
  String get accountDeleted => 'Cont șters';

  @override
  String get subBuy => 'Cumpără abonament';

  @override
  String get subBuyHint =>
      'Sincronizare, cloud pentru fișiere și istoricul versiunilor';

  @override
  String subActiveUntil(String date) {
    return 'Stowa Sync până pe $date';
  }

  @override
  String get paywallLead =>
      'Notițele și fișierele tale pe toate dispozitivele. Pe un singur dispozitiv, Stowa rămâne gratuită.';

  @override
  String get featureSync => 'Sincronizare criptată';

  @override
  String get featureSyncHint =>
      'Telefonul, site-ul și calculatorul văd același lucru. Dispozitivul tău criptează totul, iar cu parola ta de criptare nimeni în afară de tine nu poate citi notițele.';

  @override
  String get featureFiles => 'Cloud pentru fișiere';

  @override
  String get featureFilesHint =>
      'Fotografiile, videoclipurile și PDF-urile ajung pe toate dispozitivele.';

  @override
  String get featurePanel => 'Panou lateral în browser';

  @override
  String get featurePanelHint => 'Notezi și cauți fără să părăsești pagina.';

  @override
  String get featureHistory => 'Istoricul versiunilor';

  @override
  String get featureHistoryHint =>
      'Modificările de pe toate dispozitivele rămân pe server: toate timp de o lună, apoi ultima din fiecare zi timp de un an. Vezi ce s-a schimbat și poți recupera orice versiune sau fișier șters.';

  @override
  String get featureLinks => 'Notițe și dosare prin link';

  @override
  String get featureLinksHint =>
      'Arată o notiță sau un dosar oricui, fără să aibă nevoie de Stowa.';

  @override
  String get soon => 'În curând';

  @override
  String get planMonth => 'Lună';

  @override
  String get planQuarter => '3 luni';

  @override
  String get planYear => 'An';

  @override
  String planPerMonth(String price) {
    return '$price pe lună';
  }

  @override
  String planSave(int percent) {
    return 'Economisești $percent%';
  }

  @override
  String get paywallContinue => 'Continuă';

  @override
  String get paywallWaiting => 'Așteptăm plata';

  @override
  String get paywallWaitingHint =>
      'Pagina de plată s-a deschis în browser. Imediat ce plata trece, abonamentul pornește singur.';

  @override
  String get paywallOpenAgain => 'Deschide din nou plata';

  @override
  String get paywallDone => 'Stowa Sync e activă';

  @override
  String paywallDoneUntil(String date) {
    return 'Până pe $date. Sincronizarea a început deja.';
  }

  @override
  String get paywallDoneButton => 'Gata';

  @override
  String get paywallFailed => 'Plata nu a trecut. Încearcă din nou.';

  @override
  String get paywallUnavailable =>
      'Plata nu e disponibilă acum. Verifică conexiunea și încearcă mai târziu.';

  @override
  String get paywallOwned =>
      'Această achiziție aparține altui cont Stowa. Conectează-te la el ca să folosești abonamentul.';

  @override
  String get paywallRestore => 'Restaurează achiziția';

  @override
  String get paywallRestoreNothing => 'Nu sunt achiziții de restaurat';

  @override
  String get paywallTerms => 'Condiții';

  @override
  String get paywallPrivacy => 'Confidențialitate';

  @override
  String get paywallRenewDirect =>
      'Abonamentul se reînnoiește singur la sfârșitul fiecărei perioade. Poți anula reînnoirea oricând din setările Stowa și păstrezi accesul până la sfârșitul perioadei plătite.';

  @override
  String get paywallRenewPlay =>
      'Abonamentul se reînnoiește singur la sfârșitul fiecărei perioade, iar plata trece prin Google Play. Îl poți anula oricând în Google Play, la „Plăți și abonamente”.';

  @override
  String get paywallRenewApple =>
      'Plata se încasează din Apple ID la confirmarea achiziției. Abonamentul se reînnoiește automat dacă reînnoirea nu e oprită cu cel puțin 24 de ore înainte de sfârșitul perioadei. Îl gestionezi din setările Apple ID.';

  @override
  String get subTitle => 'Abonament';

  @override
  String get subPlan => 'Plan';

  @override
  String get subUntil => 'Activ până pe';

  @override
  String subRenewOn(String date) {
    return 'Se reînnoiește pe $date';
  }

  @override
  String subRenewOff(String date) {
    return 'Reînnoire anulată, acces până pe $date';
  }

  @override
  String get subSourceGrant => 'Oferit de echipa Stowa';

  @override
  String get subSourceCard => 'Plătit cu cardul';

  @override
  String get subSourcePlay => 'Google Play';

  @override
  String get subSourceApple => 'App Store';

  @override
  String get subTest => 'Achiziție de test';

  @override
  String get subCancel => 'Anulează reînnoirea';

  @override
  String subCancelAsk(String date) {
    return 'Anulezi reînnoirea? Stowa Sync va funcționa până pe $date.';
  }

  @override
  String get subKeep => 'Păstrează';

  @override
  String get subCancelled => 'Reînnoire anulată';

  @override
  String get subManagePlay => 'Gestionează în Google Play';

  @override
  String get subManageApple => 'Gestionează în App Store';

  @override
  String get syncOffer => 'Sincronizarea face parte din Stowa Sync';

  @override
  String get syncOfferHint =>
      'Fă-ți abonament și notițele vor fi la fel pe toate dispozitivele.';

  @override
  String get syncHaveSub => 'Ai deja abonament? Conectează-te';

  @override
  String get panelSubLocked => 'Panoul lateral face parte din Stowa Sync';

  @override
  String get panelSubLockedHint => 'Fă-ți abonament și panoul se deschide.';

  @override
  String get panelSubOpen => 'Ia Stowa Sync';

  @override
  String get syncPasswordAsk =>
      'Notițele sunt închise cu parola ta de criptare. Scrie-o ca să le deschizi pe acest dispozitiv.';

  @override
  String get syncPassword => 'Parolă de criptare';

  @override
  String get syncUnlock => 'Deschide';

  @override
  String get syncPasswordWrong => 'Parola nu se potrivește';

  @override
  String get syncOwnPassword => 'Parolă de criptare proprie';

  @override
  String get syncOwnPasswordOn => 'Pornită: doar tu poți citi notițele';

  @override
  String get syncOwnPasswordOff =>
      'Oprită: pe un dispozitiv nou ajunge conectarea';

  @override
  String get syncOwnPasswordIntro =>
      'Cheia notițelor se închide cu parola ta, iar copia noastră a cheii se șterge. Nimeni în afară de tine nu poate citi notițele, nici măcar noi.';

  @override
  String get syncOwnPasswordWarn =>
      'Dacă uiți parola, copia de pe server nu se mai poate deschide. Notițele de pe dispozitivele tale rămân.';

  @override
  String get syncPasswordRepeat => 'Parola încă o dată';

  @override
  String get syncPasswordShort => 'Cel puțin 8 caractere';

  @override
  String get syncPasswordMismatch => 'Parolele nu se potrivesc';

  @override
  String get syncPasswordTurnOn => 'Pornește';

  @override
  String get syncPasswordChange => 'Schimbă parola';

  @override
  String get syncPasswordTurnOff => 'Oprește parola proprie';

  @override
  String get syncPasswordOffAsk =>
      'Oprești parola proprie? Vom păstra din nou o copie a cheii, iar pe un dispozitiv nou va ajunge conectarea.';

  @override
  String get syncPasswordDone => 'Parola proprie e pornită';

  @override
  String get syncPasswordOffDone => 'Parola proprie e oprită';

  @override
  String get photoDownload => 'Descarcă';

  @override
  String get photoSaveAs => 'Salvează ca…';

  @override
  String get photoPrevious => 'Fotografia anterioară';

  @override
  String get photoNext => 'Fotografia următoare';

  @override
  String get photoFileFailed => 'Fotografia nu a putut fi salvată';

  @override
  String get canvasSnap => 'Aliniere la grilă';

  @override
  String get canvasSnapAlt =>
      'Aliniere la grilă. Ține Alt pentru mișcare liberă';

  @override
  String get pdfPages => 'Pagini';

  @override
  String get pdfZoomIn => 'Mărește';

  @override
  String get pdfZoomOut => 'Micșorează';

  @override
  String pdfPageOf(Object count) {
    return 'din $count';
  }

  @override
  String get pdfPage => 'Pagina';

  @override
  String get pdfFullScreen => 'Ecran complet';

  @override
  String get pdfOpenApp => 'Deschide în aplicație';

  @override
  String get pdfOpenBrowser => 'Deschide în browser';

  @override
  String get pdfFailed => 'PDF-ul nu a putut fi deschis';

  @override
  String get historyLocalOnly => 'Doar pe acest dispozitiv';

  @override
  String historyEdits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modificări',
      few: '$count modificări',
      one: '$count modificare',
    );
    return '$_temp0';
  }

  @override
  String get historyChanges => 'Modificări';

  @override
  String get historyChangesHint =>
      'Tăiat: eliminat de această modificare. Evidențiat: adăugat de ea';

  @override
  String get historyCopy => 'Copiază textul';

  @override
  String get historyCopied => 'Textul versiunii a fost copiat';

  @override
  String get historyOffline =>
      'Serverul nu răspunde: sunt afișate doar instantaneele acestui dispozitiv';

  @override
  String get historyPromoTitle =>
      'Toate modificările de pe toate dispozitivele';

  @override
  String get historyPromoHint =>
      'Cu Stowa Sync, istoricul stă pe server, iar ce ai șters poate fi recuperat.';

  @override
  String get historyEarlier => 'Arată mai vechi';

  @override
  String historyMoved(String path) {
    return 'Era la: $path';
  }

  @override
  String get historyCloudHint =>
      'Modificările de pe toate dispozitivele rămân pe server: toate timp de o lună, apoi ultima din fiecare zi timp de un an.';

  @override
  String get historyLoadFailed => 'Versiunea nu s-a încărcat';

  @override
  String get historySessionOpen => 'Arată modificările';

  @override
  String get historySessionClose => 'Ascunde modificările';

  @override
  String get trashCloudTitle => 'În cloud';

  @override
  String get trashCloudHint =>
      'Ce ai șters pe orice dispozitiv sau ai golit din coș se păstrează un an. Revine unde era.';

  @override
  String trashCloudDeleted(String date) {
    return 'Șters $date';
  }

  @override
  String trashCloudAttachments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de atașamente',
      few: '$count atașamente',
      one: '$count atașament',
    );
    return '$_temp0';
  }

  @override
  String trashCloudPurgeAsk(String name) {
    return 'Ștergi definitiv „$name”? Fișierul și tot istoricul lui dispar de pe server și nu vor mai putea fi recuperate.';
  }

  @override
  String get trashCloudPurge => 'Șterge definitiv';

  @override
  String get trashCloudPurged => 'Șters definitiv';

  @override
  String get trashCloudFailed => 'N-a mers: serverul nu a răspuns';

  @override
  String get trashCloudOffline =>
      'Serverul nu răspunde: fișierele șterse din cloud nu se văd acum';

  @override
  String get syncLogTitle => 'Jurnalul modificărilor';

  @override
  String get syncLogValue => 'Ce s-a schimbat, când și de unde';

  @override
  String get syncLogHint =>
      'Modificări de pe toate dispozitivele. Atinge ca să deschizi istoricul notiței.';

  @override
  String get syncLogDeleted => 'șters';

  @override
  String get syncLogEmpty => 'Încă nu sunt modificări';

  @override
  String get syncLogGone =>
      'Fișierul nu mai există: ce ai șters revine din coș';

  @override
  String syncCopyUntil(String date) {
    return 'Copia din cloud se păstrează până pe $date. Apoi serverul o șterge împreună cu istoricul versiunilor, iar pe dispozitive rămâne totul. Reînnoiește abonamentul ca să păstrezi copia.';
  }

  @override
  String subCopyUntil(String date) {
    return 'Copia din cloud se păstrează până pe $date. Reînnoiește ca să nu fie ștearsă.';
  }

  @override
  String get syncCopyWarnTitle => 'Copia din cloud va fi ștearsă în curând';

  @override
  String syncCopyWarnBody(String date) {
    return 'Pe $date serverul va șterge copia Stowa Sync și istoricul versiunilor. Pe dispozitive rămâne totul. Reînnoiește ca să le păstrezi.';
  }

  @override
  String get subOwnedTitle => 'Abonamentul este deja cumpărat';

  @override
  String subOwnedGrant(String date) {
    return 'Oferit de echipa Stowa, până pe $date';
  }

  @override
  String aiKeyProvider(String name) {
    return 'Furnizor: $name';
  }

  @override
  String get aiProviderCustom => 'Adresă proprie';

  @override
  String get aiProviderCustomHint => 'Orice API compatibil cu OpenAI';

  @override
  String get aiSpeechUnavailable => 'Furnizorul nu o oferă';

  @override
  String get folderLooksHint =>
      'Atinge un dosar ca să-i schimbi numele, culoarea, forma și pictograma.';

  @override
  String get aiStatePaused => 'În pauză';

  @override
  String get aiDisabledHint =>
      'Cheia rămâne salvată, notițele se sortează fără AI.';

  @override
  String get aiPauseReasonPayment => 'Cheia nu mai are credit';

  @override
  String get aiPauseReasonAuth => 'Furnizorul a respins cheia';

  @override
  String get aiPauseAdvicePayment =>
      'Alimentează contul la furnizor și reîncearcă.';

  @override
  String get aiPauseAdviceAuth => 'Verifică cheia sau lipește una nouă.';

  @override
  String get aiPauseRetry => 'Reîncearcă';

  @override
  String get aiPauseChangeKey => 'Schimbă cheia';

  @override
  String get placeSettingHintBrowser =>
      'Locul apare în notiță și pe hartă, din browser pleacă doar cererea numelui străzii.';

  @override
  String get crashSettingHintBrowser =>
      'Dezvoltatorul primește eroarea și numele browserului, fără notițe și nume de fișiere.';

  @override
  String importReading(int done, int total) {
    return 'Citesc exportul: $done din $total';
  }

  @override
  String get importReadFailed =>
      'Nu am putut citi exportul: browserul nu mai are spațiu.';

  @override
  String get importScreenHintBrowser =>
      'Dezarhivează exportul pe computer și alege dosarul lui, iar pentru marcaje — fișierul .html.';

  @override
  String get shareByLink => 'Prin link';

  @override
  String get shareLinkNoteHint =>
      'Oricine are linkul vede notița, iar modificările apar acolo singure.';

  @override
  String get shareLinkFolderHint =>
      'Oricine are linkul vede dosarul, iar notițele noi apar acolo singure.';

  @override
  String get shareLinkCreating => 'Creez linkul…';

  @override
  String get shareLinkCopy => 'Copiază';

  @override
  String get shareLinkSend => 'Trimite';

  @override
  String get shareLinkCopied => 'Link copiat';

  @override
  String get shareLinkRemove => 'Elimină linkul';

  @override
  String get shareLinkRemoved => 'Link eliminat';

  @override
  String shareLinkViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deschis de $count de ori',
      few: 'Deschis de $count ori',
      one: 'Deschis o dată',
      zero: 'Încă nu a fost deschis',
    );
    return '$_temp0';
  }

  @override
  String shareLinkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fișiere au rămas pe dinafară: au peste 8 MB sau linkul a trecut de 30 MB',
      one: '1 fișier a rămas pe dinafară: are peste 8 MB sau linkul a trecut de 30 MB',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkSignIn =>
      'Linkurile merg prin Stowa Sync: conectează-te la el pe acest dispozitiv.';

  @override
  String get shareLinkOpenSync => 'Deschide Stowa Sync';

  @override
  String get shareLinkOtherVault =>
      'Poți partaja din seiful pe care îl sincronizează Stowa Sync.';

  @override
  String get shareLinkNeedSubscription =>
      'Partajarea prin link vine cu abonamentul Stowa Sync.';

  @override
  String get shareLinkHidden => 'Ce e ascuns nu se partajează prin link.';

  @override
  String get shareLinkDocument =>
      'Pânzele, bazele și desenele nu se deschid încă prin link.';

  @override
  String get shareLinkGone => 'Asta nu mai e în seif.';

  @override
  String get shareLinkOffline => 'Serverul nu răspunde, verifică internetul.';

  @override
  String get shareLinkTooLarge =>
      'Prea mult pentru un link: până la 2 MB de text și 30 MB de fișiere.';

  @override
  String get shareLinkLimit =>
      'Ai deja 10 linkuri: elimină unul în Stowa Sync → Linkuri.';

  @override
  String get shareLinkFailed => 'Serverul a dat greș, încearcă din nou.';

  @override
  String get shareLinkRetry => 'Reîncearcă';

  @override
  String get shareLinkQr => 'Codul QR al linkului';

  @override
  String get shareLinks => 'Linkuri';

  @override
  String shareLinksValue(int count, int max) {
    return '$count din $max';
  }

  @override
  String get shareLinksHint =>
      'Aici sunt linkurile de pe toate dispozitivele, iar unul eliminat nu se mai deschide imediat.';

  @override
  String get shareLinksEmpty =>
      'Încă nu ai linkuri: fă unul din meniul unei notițe sau al unui dosar.';

  @override
  String get shareLinkAbsent => 'Nu e pe acest dispozitiv';

  @override
  String shareLinkDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '1 zi',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkTerm => 'Linkul va funcționa';

  @override
  String get shareLinkCreate => 'Creează linkul';

  @override
  String shareLinkUntil(String date) {
    return 'până pe $date';
  }

  @override
  String get shareLinkExtend => 'Prelungește cu';

  @override
  String get appsTitle => 'Aplicațiile Stowa';

  @override
  String get appsDesktop => 'Pentru computer';

  @override
  String get appsPhone => 'Pentru telefon';

  @override
  String get appsSoon => 'În curând';

  @override
  String get appsDownload => 'Descarcă';

  @override
  String get appsPage => 'Pagina de descărcare';

  @override
  String get appsRowHint => 'Computer și telefon';

  @override
  String get vaultSetupHintComputer =>
      'Nu știi ce să alegi? Apasă „Creează”: e un dosar obișnuit în Documente.';

  @override
  String get vaultCreateHintComputer =>
      'Un dosar nou pe computer: notițele rămân chiar dacă ștergi aplicația.';

  @override
  String get vaultInAppHintComputer =>
      'În dosarul ascuns al aplicației: Obsidian și alte programe nu-l văd.';

  @override
  String get crashSettingHintComputer =>
      'Dezvoltatorul primește eroarea și numele sistemului, fără notițe și nume de fișiere.';

  @override
  String get feedbackAttachComputer =>
      'Atașează versiunea și sistemul computerului';

  @override
  String get feedbackTooManyComputer =>
      'Prea multe mesaje de pe acest computer azi. Încearcă mâine sau scrie la e-mailul din Setări.';

  @override
  String voiceNeedsTools(String tools) {
    return 'Pentru mesaje vocale, instalează $tools';
  }

  @override
  String get placesNoFixComputer =>
      'Nu am aflat unde ești. Verifică dacă serviciile de localizare sunt pornite în setările sistemului.';

  @override
  String backupSavedTo(String name) {
    return 'Copia a fost salvată: $name';
  }

  @override
  String get syncKeyStoreFailed =>
      'Codul a fost acceptat, dar telefonul nu a salvat autentificarea în spațiul securizat. Încearcă din nou cu un cod nou.';

  @override
  String get syncKeyStoreFailedComputer =>
      'Codul a fost acceptat, dar autentificarea nu s-a salvat: brelocul de chei al sistemului lipsește sau e blocat. Deblochează-l și cere un cod nou.';

  @override
  String get reminderNeedsExact =>
      'Ca mementoul să vină la minut, permite-i Stowa să seteze alarme';

  @override
  String get exactCardTitle => 'Mementourile pot întârzia';

  @override
  String get exactCardBody =>
      'Fără permisiunea pentru alarme, telefonul mută mementoul cu câteva minute.';

  @override
  String aiConsentTitle(String name) {
    return 'Trimiți notițele la $name?';
  }

  @override
  String aiConsentWhere(String host) {
    return 'Sortarea rulează pe $host cu cheia ta.';
  }

  @override
  String get aiConsentWhat => 'Ce se trimite';

  @override
  String get aiConsentNotes =>
      'Textul notițelor și transcrierea mesajelor vocale';

  @override
  String get aiConsentLinks => 'Textul paginilor din linkuri';

  @override
  String get aiConsentImages => 'Imaginile, dacă modelul le poate vedea';

  @override
  String get aiConsentKeep =>
      'Stowa nu primește nici cheia, nici notițele: cererile pleacă de pe acest dispozitiv direct la furnizor.';

  @override
  String get aiConsentAllow => 'Permite';

  @override
  String get aiConsentLater => 'Nu acum';

  @override
  String get aiStateNeedsConsent => 'Așteaptă permisiunea';

  @override
  String get itemAllActions => 'Toate acțiunile';

  @override
  String get wsNoRoomToSplit => 'Nu e loc pentru încă o fereastră';

  @override
  String get aiProviderUrlInvalid =>
      'Introdu adresa serverului, de exemplu https://api.example.com/v1';

  @override
  String get syncDevices => 'Dispozitive';

  @override
  String get syncDevicesHint =>
      'Aici vezi unde ești conectat la Stowa Sync și te poți deconecta unde nu mai ai nevoie.';

  @override
  String get syncDeviceThis => 'Acest dispozitiv';

  @override
  String syncDeviceSeen(Object date) {
    return 'Activ pe $date';
  }

  @override
  String get syncDeviceUnnamed => 'Dispozitiv fără nume';

  @override
  String get syncDeviceSignOut => 'Deconectează acest dispozitiv';

  @override
  String get syncDevicesSignOutOthers => 'Deconectează celelalte dispozitive';

  @override
  String get syncDevicesRelogin =>
      'Acolo va trebui să te conectezi din nou cu un cod pe e-mail';

  @override
  String get duoPaneEmpty => 'Notița se deschide aici';

  @override
  String get settingsNotes => 'Notițe';

  @override
  String get noteOpenTitle => 'Deschide notițele';

  @override
  String get noteOpenEmpty => 'Cele goale pentru editare';

  @override
  String get noteOpenEdit => 'Mereu pentru editare';

  @override
  String get noteOpenRead => 'Mereu pentru citire';

  @override
  String get noteOpenHint =>
      'O notiță goală așteaptă text, una plină se citește ușor.';

  @override
  String get mdParagraph => 'Text obișnuit';

  @override
  String mdHeadingLevel(int level) {
    return 'Titlu $level';
  }

  @override
  String get mdNumbered => 'Listă numerotată';

  @override
  String get mdTextColor => 'Culoarea textului';

  @override
  String get mdHighlight => 'Evidențiere';

  @override
  String get colorNone => 'Fără culoare';

  @override
  String get highlightNone => 'Fără evidențiere';

  @override
  String get colorHint =>
      'Culoarea se adaptează temei ca textul să rămână lizibil.';

  @override
  String get mdAlign => 'Aliniere';

  @override
  String get alignLeft => 'La stânga';

  @override
  String get alignCenter => 'Centrat';

  @override
  String get alignRight => 'La dreapta';

  @override
  String get alignHint =>
      'La editare rândul rămâne la stânga; alinierea se vede la citire și în PDF.';

  @override
  String get itemExportPdf => 'Exportă în PDF';

  @override
  String get pdfSaved => 'PDF salvat';

  @override
  String get pdfExportFailed => 'PDF-ul nu a putut fi creat';

  @override
  String get pdfNeedsWebkit =>
      'Pentru PDF e nevoie de WebKitGTK: sudo apt install libwebkit2gtk-4.1-0';

  @override
  String get wsCmdExportPdf => 'Exportă notița în PDF';

  @override
  String get homeLayoutTitle => 'Aspectul paginii principale';

  @override
  String get homeLayoutStickers => 'Autocolante';

  @override
  String get homeLayoutStickersAbout =>
      'Două coloane de înălțimi diferite, ca pe site';

  @override
  String get homeLayoutChat => 'Chat cu tine';

  @override
  String get homeLayoutChatAbout =>
      'Cele noi jos, lângă bară, ca o conversație';

  @override
  String get homeLayoutTimeline => 'Fir pe zile';

  @override
  String get homeLayoutTimelineAbout =>
      'O coloană, cu puncte de dosar pe o axă';

  @override
  String chatFiledRule(String folder) {
    return 'Pusă în „$folder” după o regulă';
  }

  @override
  String chatFiledSimilar(String folder) {
    return 'Pusă în „$folder”: seamănă cu cele de dinainte';
  }

  @override
  String chatFiledAi(String folder) {
    return 'AI a pus-o în „$folder”';
  }

  @override
  String chatRemind(String when) {
    return 'Îți amintesc $when';
  }

  @override
  String chatPinnedCount(int index, int total) {
    return '$index din $total';
  }

  @override
  String get lineClear => 'Șterge tot';

  @override
  String get lineCleared => 'Text șters';

  @override
  String get wsCalendar => 'Calendar';

  @override
  String get wsMoveBlock => 'Trage pentru a muta';

  @override
  String get chatPinnedAll => 'Toate fixate';

  @override
  String trayAddCount(int count) {
    return 'Adaugă · $count';
  }

  @override
  String get themeDarkFrom => 'Întunecată de la';

  @override
  String get themeLightFrom => 'Luminoasă de la';

  @override
  String get noteSwipeTitle => 'Răsfoirea notițelor';

  @override
  String get noteSwipeOlder => 'Dreapta–stânga — anterioara';

  @override
  String get noteSwipeOlderAbout => 'Stânga–dreapta deschide notița următoare.';

  @override
  String get noteSwipeNewer => 'Dreapta–stânga — următoarea';

  @override
  String get noteSwipeNewerAbout =>
      'Stânga–dreapta deschide notița anterioară.';

  @override
  String get backdropSection => 'Fundal';

  @override
  String get backdropTitleNone => 'Fără fotografie';

  @override
  String get backdropTitleOwn => 'Fotografia ta';

  @override
  String get backdropHint =>
      'Fotografia stă în spatele paginii principale și al dosarelor, notițele au fundalul lor.';

  @override
  String get backdropPick => 'Alege o fotografie';

  @override
  String get backdropChange => 'Altă fotografie';

  @override
  String get backdropRemove => 'Elimină';

  @override
  String get backdropDim => 'Întunecare';

  @override
  String get backdropBlur => 'Estompare';

  @override
  String get backdropFailed => 'Fotografia nu s-a deschis, alege alta';

  @override
  String get noteBackdropTitle => 'Fundalul notiței';

  @override
  String get noteBackdropHint =>
      'Fotografia stă doar în spatele acestei notițe.';

  @override
  String get edgeKeepTitle => 'Ca marginile să nu dispară';

  @override
  String get edgeKeepHint =>
      'Când Stowa e închisă, sistemul readuce marginile și are nevoie de aceste permisiuni.';

  @override
  String get edgeKeepAutostart => 'Pornire automată';

  @override
  String get edgeKeepAlarms => 'Alarme exacte';

  @override
  String get edgeKeepBattery => 'Baterie fără restricții';

  @override
  String get edgeKeepOn => 'Activat';

  @override
  String get edgeKeepOff => 'Activează';

  @override
  String get edgeKeepCheck => 'Verifică';

  @override
  String get cmdAsk => 'cere';

  @override
  String get cmdAskHint => 'AI scrie notițe gata făcute după cererea ta';

  @override
  String get actionAsk => 'Fă';

  @override
  String get askRowTitle => 'Fă cu AI';

  @override
  String get askRowOffer => 'Scrie notițe noi sau le modifică pe ale tale';

  @override
  String get askRowEmpty => 'Scrie ce să fac';

  @override
  String get askChip => 'Cere AI';

  @override
  String get askHint => 'Fă o listă de cumpărături';

  @override
  String askWorking(String request) {
    return 'Lucrez la „$request”';
  }

  @override
  String askDoneOne(String title) {
    return 'Gata: „$title”';
  }

  @override
  String askDoneMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gata: $count de notițe',
      few: 'Gata: $count notițe',
      one: 'Gata: $count notiță',
    );
    return '$_temp0';
  }

  @override
  String get askSourceReason => 'Sursă';

  @override
  String get askFailOff => 'AI e oprit: pornește-l în setări';

  @override
  String get askFailNetwork => 'Nu pot contacta furnizorul AI';

  @override
  String get askFailAuth => 'Furnizorul a respins cheia AI';

  @override
  String get askFailPayment => 'Cheia AI nu mai are credit';

  @override
  String get askFailRateLimit => 'Furnizorul AI cere să aștepți un minut';

  @override
  String get askFailTimeout => 'Modelul a durat prea mult, încearcă din nou';

  @override
  String get askFailServer => 'Furnizorul AI nu a răspuns, încearcă din nou';

  @override
  String get askFailEmpty => 'Modelul nu a făcut nimic, reformulează';

  @override
  String askFailNothing(String query) {
    return 'Nu am găsit notițe despre „$query”';
  }

  @override
  String get askVoiceFailed => 'Nu am putut înțelege vocea';

  @override
  String get aiConsentAsks =>
      'Cererile tale către AI, fișierele atașate și notițele găsite pentru ele';

  @override
  String get chartOfWeight => 'Greutate';

  @override
  String get chartOfSleep => 'Somn';

  @override
  String get chartOfSteps => 'Pași';

  @override
  String get chartOfWater => 'Apă';

  @override
  String get chartOfPulse => 'Puls';

  @override
  String get chartOfWorkout => 'Antrenamente';

  @override
  String get chartOfMoney => 'Cheltuieli';

  @override
  String get chartOfIncome => 'Venituri';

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
  String get unitP => 'pag.';

  @override
  String get unitKcal => 'kcal';

  @override
  String get unitX => 'ori';

  @override
  String get chartPartFood => 'Mâncare';

  @override
  String get chartPartCafe => 'Cafenele';

  @override
  String get chartPartHome => 'Casă';

  @override
  String get chartPartTransport => 'Transport';

  @override
  String get chartPartHealth => 'Sănătate';

  @override
  String get chartPartClothes => 'Haine';

  @override
  String get chartPartFun => 'Distracție';

  @override
  String get chartPartOther => 'Altele';

  @override
  String get chartPartRun => 'Alergare';

  @override
  String get chartPartGym => 'Sală';

  @override
  String get chartPartYoga => 'Yoga';

  @override
  String get chartPartSwim => 'Înot';

  @override
  String get chartPartBike => 'Bicicletă';

  @override
  String get chartPartWalk => 'Plimbări';

  @override
  String get chartGoalWord => 'Obiectiv';

  @override
  String get chartTopWord => 'Maxim';

  @override
  String get chartAverageWord => 'Medie';

  @override
  String chartToGoal(String value) {
    return '$value până la obiectiv';
  }

  @override
  String get chartGoalReached => 'Obiectiv atins';

  @override
  String chartAbove(String month, String value) {
    return '$month: cu $value peste medie';
  }

  @override
  String chartBelow(String month, String value) {
    return '$month: cu $value sub medie';
  }

  @override
  String chartBelowYet(String month, String value) {
    return '$month: deocamdată cu $value sub medie';
  }

  @override
  String chartMadeOf(String month) {
    return 'Din ce s-a format $month';
  }

  @override
  String get chartPeriodMonth => 'Lună';

  @override
  String get chartPeriodQuarter => '3 luni';

  @override
  String get chartPeriodYear => 'An';

  @override
  String get chartPeriodAll => 'Tot';

  @override
  String get chartTotalWord => 'total';

  @override
  String chartWorkoutDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'de antrenamente în 16 săptămâni',
      few: 'antrenamente în 16 săptămâni',
      one: 'antrenament în 16 săptămâni',
    );
    return '$_temp0, $week săptămâna aceasta';
  }

  @override
  String chartRecordDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'de zile în 16 săptămâni',
      few: 'zile în 16 săptămâni',
      one: 'zi în 16 săptămâni',
    );
    return '$_temp0, $week săptămâna aceasta';
  }

  @override
  String chartDayEmpty(String day) {
    return '$day: nimic';
  }

  @override
  String get chartLatest => 'Ultimele înregistrări';

  @override
  String chartEmpty(String example) {
    return 'Scrie „$example” în linie și apare primul punct';
  }

  @override
  String get chartEmptyMonth => 'Nicio înregistrare în această perioadă';

  @override
  String get chartExampleWeight => 'greutate 84,1';

  @override
  String get chartExampleMoney => 'taxi 120';

  @override
  String get chartExampleWorkout => 'alergare 40';

  @override
  String get chartExampleSleep => 'somn 7 h';

  @override
  String get chartExampleSteps => 'pași 8000';

  @override
  String get chartExampleWater => 'apă 1,5 l';

  @override
  String get chartExampleIncome => 'salariu 15000';

  @override
  String get chartMenu => 'Setări grafic';

  @override
  String get chartKindLine => 'Linie spre obiectiv';

  @override
  String get chartKindRing => 'Inel';

  @override
  String get chartKindBars => 'Coloane pe luni';

  @override
  String get chartKindDays => 'Calendar pe zile';

  @override
  String get chartNoGoal => 'Elimină obiectivul';

  @override
  String chartCreate(String title) {
    return 'Creează graficul: $title';
  }

  @override
  String get chartCreateHint =>
      'Adună înregistrările și se actualizează singur';

  @override
  String get startGuide => 'Ce și unde';

  @override
  String get guideAttach => 'Fotografie, cameră, fișier sau link.';

  @override
  String get guideVoice => 'Notiță vocală, când linia e goală.';

  @override
  String get guideCatalog => 'Catalog: toate dosarele și notițele ca arbore.';

  @override
  String get guideMap => 'Hartă: unde au fost scrise notițele.';

  @override
  String get guideSettings => 'Setări: aspect, câmp de text, AI, cod.';

  @override
  String askChangedOne(Object title) {
    return 'Modificat: „$title”';
  }

  @override
  String askChangedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe modificate',
      few: '$count notițe modificate',
      one: '$count notiță modificată',
    );
    return '$_temp0';
  }

  @override
  String askDeletedOne(Object title) {
    return 'Șters: „$title”';
  }

  @override
  String askDeletedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe șterse',
      few: '$count notițe șterse',
      one: '$count notiță ștearsă',
    );
    return '$_temp0';
  }

  @override
  String askMissed(Object count) {
    return 'Nereușite: $count';
  }

  @override
  String get askChangesTitle => 'Ce s-a schimbat';

  @override
  String get askChangeCreated => 'Notiță nouă';

  @override
  String get askChangeDeleted => 'Acum în coș';

  @override
  String askDeleteAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ștergi $count de notițe?',
      few: 'Ștergi $count notițe?',
      one: 'Ștergi $count notiță?',
    );
    return '$_temp0';
  }

  @override
  String get askDeleteYes => 'Șterge';

  @override
  String get askFailMissed => 'N-am găsit ce să modific';

  @override
  String get askFailBlind =>
      'Acest model nu vede imagini, alege altul în setările AI';

  @override
  String askFailUnreadable(String name) {
    return 'Nu am putut citi „$name”';
  }

  @override
  String get askFailNoKey => 'Cheia AI nu poate fi citită, lipește-o din nou';

  @override
  String get aiPausedLost => 'Sortarea e în pauză: lipește cheia din nou';

  @override
  String get aiPauseReasonLost => 'Cheia a dispărut de pe dispozitiv';

  @override
  String get aiPauseAdviceLost =>
      'Lipește-o din nou, furnizorul și modelul au rămas.';

  @override
  String get aiPauseInsertKey => 'Lipește cheia';

  @override
  String get aiKeyNotSaved =>
      'Dispozitivul nu a salvat cheia, încearcă din nou';

  @override
  String get askFailTooLong => 'E prea mult deodată, cere pe părți';

  @override
  String get chartOfCalories => 'Calorii';

  @override
  String get chartOfProtein => 'Proteine';

  @override
  String get chartOfFat => 'Grăsimi';

  @override
  String get chartOfCarbs => 'Carbohidrați';

  @override
  String get unitG => 'g';

  @override
  String get chartExampleCalories => 'prânz 450 kcal';

  @override
  String get foodTitle => 'Calorii în fotografie';

  @override
  String get foodPer100 => 'la 100 g';

  @override
  String foodPack(String grams) {
    return 'ambalaj $grams g';
  }

  @override
  String foodMacros(String protein, String fat, String carbs) {
    return 'Proteine $protein, grăsimi $fat, carbohidrați $carbs la 100 g';
  }

  @override
  String get foodAte => 'Am mâncat asta';

  @override
  String get foodAteTitle => 'Ce și cât ai mâncat';

  @override
  String foodAteSave(String kcal) {
    return 'Notează · $kcal kcal';
  }

  @override
  String get foodGrams => 'Câte grame';

  @override
  String get chartOfPressure => 'Tensiune';

  @override
  String get chartOfPressureLow => 'Tensiune, minimă';

  @override
  String get photoNumbersTitle => 'Numere în fotografie';

  @override
  String get photoNumbersSave => 'Notează în notiță';

  @override
  String get photoNumbersPick => 'Verifică numerele';

  @override
  String get photoNumbersSaved => 'Notat în notiță';

  @override
  String get photoRead => 'Citește fotografia';

  @override
  String get photoReading => 'Citesc fotografia…';

  @override
  String get photoNothing =>
      'Nu se văd nici mâncare, nici numere în fotografie';

  @override
  String get tallyAllTime => 'din toate timpurile';

  @override
  String tallyPerDay(String value) {
    return 'în medie $value pe zi';
  }

  @override
  String tallyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de înregistrări',
      few: '$count înregistrări',
      one: '$count înregistrare',
    );
    return '$_temp0';
  }

  @override
  String get answerShow => 'Arată';

  @override
  String get answerNoRecords => 'Nu există înregistrări despre asta';

  @override
  String get answerCheck =>
      'Numerele din răspuns nu sunt în notițe, verifică-le';

  @override
  String get answerKeep => 'În notiță';

  @override
  String get askRowQuestion => 'Întreabă AI';

  @override
  String get askRowQuestionHint => 'Răspunde din notițele tale';

  @override
  String get diaryTitle => 'Jurnal alimentar';

  @override
  String get diaryTotal => 'Total';

  @override
  String get eatenSave => 'Notează';

  @override
  String eatenRowHint(String kcal) {
    return '$kcal · în jurnalul alimentar';
  }

  @override
  String get chartOfMileage => 'Kilometraj';

  @override
  String get chartOfFuel => 'Carburant';

  @override
  String get chartOfConsumption => 'Consum de carburant';

  @override
  String insightBelowMore(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'În zilele cu $cause sub $value: $effect mai mult cu $diff în medie';
  }

  @override
  String insightBelowLess(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'În zilele cu $cause sub $value: $effect mai puțin cu $diff în medie';
  }

  @override
  String insightWithMore(String cause, String effect, String diff) {
    return 'În zilele cu $cause: $effect mai mult cu $diff în medie';
  }

  @override
  String insightWithLess(String cause, String effect, String diff) {
    return 'În zilele cu $cause: $effect mai puțin cu $diff în medie';
  }

  @override
  String get chartLowWord => 'Minim';

  @override
  String get chartNowWord => 'Acum';

  @override
  String get chartKindPath => 'Drumul spre obiectiv';

  @override
  String get chartKindLevels => 'Trei niveluri';

  @override
  String get chartChanges => 'Cât a crescut sau a scăzut pe lună';

  @override
  String chartDaysTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '$count zi',
    );
    return '$_temp0';
  }

  @override
  String get chartPartEarlier => 'Mai devreme';

  @override
  String get chartOfNote => 'Numerele notiței';

  @override
  String get chartExampleNote => 'Chirie: 300';

  @override
  String chartEmptyNote(Object example) {
    return 'Scrie „$example” în această notiță și apare prima parte';
  }

  @override
  String get chartNeedDates =>
      'Calendarul are nevoie de date: începe rândul cu „01.12.2026”';

  @override
  String get chartChangesRows => 'Diferența față de rândul anterior';

  @override
  String get chartFromNote => 'Grafic din numere';

  @override
  String get reminderSeenAction => 'Am înțeles';

  @override
  String get leadOnTime => 'la timp';

  @override
  String leadMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cu $count de minute înainte',
      few: 'cu $count minute înainte',
      one: 'cu $count minut înainte',
    );
    return '$_temp0';
  }

  @override
  String leadHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cu $count de ore înainte',
      few: 'cu $count ore înainte',
      one: 'cu $count oră înainte',
    );
    return '$_temp0';
  }

  @override
  String leadDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cu $count de zile înainte',
      few: 'cu $count zile înainte',
      one: 'cu $count zi înainte',
    );
    return '$_temp0';
  }

  @override
  String leadWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cu $count de săptămâni înainte',
      few: 'cu $count săptămâni înainte',
      one: 'cu $count săptămână înainte',
    );
    return '$_temp0';
  }

  @override
  String get leadTitle => 'Când să amintească';

  @override
  String get leadCustom => 'Alt interval';

  @override
  String get leadUnitMinutes => 'Minute';

  @override
  String get leadUnitHours => 'Ore';

  @override
  String get leadUnitDays => 'Zile';

  @override
  String get leadUnitWeeks => 'Săptămâni';

  @override
  String get leadSetting => 'Pentru evenimente';

  @override
  String get leadSettingHint =>
      'Când să-ți amintească dacă notița are o oră: „tuns la 12”.';

  @override
  String get chatRepliesTitle => 'Mesaje sub notițe';

  @override
  String get chatRepliesHint => 'Arată în chat unde a pus Stowa notița.';

  @override
  String get actionToastsTitle => 'Mesaje despre acțiuni';

  @override
  String get actionToastsHint =>
      'Apar jos după fiecare acțiune: salvat, mutat, fixat.';

  @override
  String get trashKeepTitle => 'Păstrează notițele șterse 30 de zile';

  @override
  String get trashKeepHint =>
      'Notița ștearsă stă în coș, de unde o poți restaura.';

  @override
  String get trashOffHint =>
      'Coșul este oprit: notița ștearsă dispare imediat și definitiv.';

  @override
  String get homeTopFold => 'Restrânge partea de sus';

  @override
  String get homeTopUnfold => 'Extinde partea de sus';

  @override
  String get feedToNewest => 'La notițele noi';

  @override
  String get settingsSearch => 'Caută în setări';

  @override
  String get settingsSearchEmpty => 'Nu există o astfel de setare';

  @override
  String get settingsSearchEmptyHint => 'Încearcă alt cuvânt.';

  @override
  String get edgeLockedTitle => 'Notițele sunt blocate cu cod';

  @override
  String get edgeLockedHint =>
      'Una nouă poți scrie chiar aici, restul se deschid în Stowa.';

  @override
  String get edgeHiddenTitle => 'Dosarele ascunse sunt deschise';

  @override
  String get edgeHiddenHint =>
      'Închide-le în Stowa și notițele vor apărea din nou aici.';

  @override
  String selFoldersAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ștergi $count de dosare? Notițele din ele rămân fără dosar.',
      few: 'Ștergi $count dosare? Notițele din ele rămân fără dosar.',
      one: 'Ștergi $count dosar? Notițele din el rămân fără dosar.',
    );
    return '$_temp0';
  }

  @override
  String selNotesToTrash(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de notițe ajung în coș.',
      few: '$count notițe ajung în coș.',
      one: '$count notiță ajunge în coș.',
    );
    return '$_temp0';
  }

  @override
  String selFoldersDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de dosare șterse',
      few: '$count dosare șterse',
      one: '$count dosar șters',
    );
    return '$_temp0';
  }

  @override
  String get repeatTitle => 'Repetare';

  @override
  String get repeatNever => 'Nu se repetă';

  @override
  String get repeatCustom => 'Altă perioadă';

  @override
  String repeatHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'la fiecare $count de ore',
      few: 'la fiecare $count ore',
    );
    return '$_temp0';
  }

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'la fiecare $count de zile',
      few: 'la fiecare $count zile',
    );
    return '$_temp0';
  }

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'la fiecare $count de săptămâni',
      few: 'la fiecare $count săptămâni',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'la fiecare $count de luni',
      few: 'la fiecare $count luni',
    );
    return '$_temp0';
  }

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'la fiecare $count de ani',
      few: 'la fiecare $count ani',
    );
    return '$_temp0';
  }

  @override
  String repeatOnDay(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'în fiecare luni',
      'd2': 'în fiecare marți',
      'd3': 'în fiecare miercuri',
      'd4': 'în fiecare joi',
      'd5': 'în fiecare vineri',
      'd6': 'în fiecare sâmbătă',
      'other': 'în fiecare duminică',
    });
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'în zilele lucrătoare';

  @override
  String get repeatWeekends => 'în weekend';

  @override
  String repeatMonthDay(Object days) {
    return 'lunar, pe $days';
  }

  @override
  String get repeatMonthEnd => 'în ultima zi a lunii';

  @override
  String get repeatUnitMonths => 'Luni';

  @override
  String get repeatUnitYears => 'Ani';

  @override
  String get plansTitle => 'Planuri';

  @override
  String get plansOverdue => 'Întârziate';

  @override
  String get plansEarlier => 'Acum peste o săptămână';

  @override
  String get plansToday => 'Astăzi';

  @override
  String get plansTomorrow => 'Mâine';

  @override
  String get plansByPlace => 'După loc';

  @override
  String get plansEmpty =>
      'Scrieți „în fiecare luni duc gunoiul” și mementoul va apărea aici.';

  @override
  String get plansClear => 'Elimină tot';

  @override
  String plansCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de mementouri eliminate',
      few: '$count mementouri eliminate',
      one: '$count memento eliminat',
    );
    return '$_temp0';
  }

  @override
  String get plansMove => 'Mută';

  @override
  String get plansMoveOnce => 'Mută doar de data aceasta';

  @override
  String get plansInHour => 'Peste o oră';

  @override
  String get plansTonight => 'Diseară';

  @override
  String get plansMorning => 'Mâine dimineață';

  @override
  String get plansNextWeek => 'Peste o săptămână';

  @override
  String get plansPick => 'Alege ziua și ora';

  @override
  String get repeatEachHour => 'în fiecare oră';

  @override
  String get repeatEachDay => 'în fiecare zi';

  @override
  String get repeatEachWeek => 'în fiecare săptămână';

  @override
  String get repeatEachYear => 'în fiecare an';
}
