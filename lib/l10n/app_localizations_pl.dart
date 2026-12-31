// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class LPl extends L {
  LPl([String locale = 'pl']) : super(locale);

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
  String get savePhotosHint => 'podpis i tagi możesz dodać później';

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
  String get reasonNone => 'bez folderu, uporządkuję później';

  @override
  String get reasonAsIs => 'unsorted, as asked';

  @override
  String get actionStow => 'Wrzuć';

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
  String get cmdRemind => 'przypomnij';

  @override
  String get cmdTask => 'zadanie';

  @override
  String get cmdList => 'lista';

  @override
  String get cmdFind => 'znajdź';

  @override
  String get cmdInbox => 'skrzynka';

  @override
  String get cmdRemindHint => 'Powiedz kiedy: „jutro o 10”, „w pt”';

  @override
  String get cmdTaskHint => 'Zapisze się z polem wyboru';

  @override
  String get cmdListHint => 'Każdy wiersz lub przecinek to osobny punkt';

  @override
  String get cmdFindHint => 'Tylko szukaj, nic nie zapisuj';

  @override
  String get cmdInboxHint => 'Zostaw jak jest, bez sortowania';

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
  String get voiceSaved => 'Notatka głosowa zapisana';

  @override
  String get voiceTitle => 'Voice note';

  @override
  String get voiceCancel => 'Cancel recording';

  @override
  String get voiceFold => 'Zwiń nagrywanie';

  @override
  String get voiceUnfold => 'Rozwiń nagrywanie';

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
  String get tabsSection => 'Karty';

  @override
  String get tabCloseTitle => 'Przycisk zamykania karty';

  @override
  String get tabCloseLeft => 'Po lewej';

  @override
  String get tabCloseRight => 'Po prawej';

  @override
  String get tabsHint => 'Dwukrotne kliknięcie karty też ją zamyka.';

  @override
  String get trayPhotos => 'Zdjęcia i filmy';

  @override
  String get trayPickHint => 'Wybierz zdjęcia i filmy z galerii';

  @override
  String get trayPickHintDesk =>
      'Wybierz pliki, zdjęcia i filmy albo przeciągnij je do okna';

  @override
  String get trayPick => 'Wybierz';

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
  String get voiceNoTranscript => 'Bez transkrypcji';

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
  String get foldersTab => 'Foldery';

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
  String get itemMore => 'Więcej';

  @override
  String get itemAppend => 'Dopisz';

  @override
  String get itemShare => 'Udostępnij';

  @override
  String get itemAutosave => 'Zapisuje się samo';

  @override
  String itemPhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia',
      many: '$count zdjęć',
      few: '$count zdjęcia',
      one: '$count zdjęcie',
    );
    return '$_temp0';
  }

  @override
  String get tagAddShort => 'Tag';

  @override
  String get itemOpenLink => 'Otwórz';

  @override
  String get itemWatch => 'Oglądaj';

  @override
  String get fileOpenFailed => 'Brak aplikacji do otwarcia pliku';

  @override
  String get linkOpenFailed => 'Nie udało się otworzyć linku';

  @override
  String photoCounter(Object count, Object index) {
    return '$index z $count';
  }

  @override
  String get photoToGallery => 'Do galerii';

  @override
  String get photoSaved => 'Zapisano w galerii';

  @override
  String get photoSaveFailed => 'Nie zapisano: brak dostępu do galerii';

  @override
  String get photoClose => 'Zamknij';

  @override
  String get voiceSpeed => 'Prędkość';

  @override
  String autoSorted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count podobnej notatki posortowanej',
      many: '$count podobnych notatek posortowanych',
      few: '$count podobne notatki posortowane',
      one: '$count podobna notatka posortowana',
    );
    return '$_temp0';
  }

  @override
  String get relatedTitle => 'Powiązane';

  @override
  String relatedWords(Object words) {
    return 'wspólne: $words';
  }

  @override
  String relatedSite(Object site) {
    return 'ta sama strona, $site';
  }

  @override
  String get relatedHide => 'Nie łącz';

  @override
  String get relatedHidden => 'Nie pokażę ich już razem';

  @override
  String aiSortedInto(String folder) {
    return 'Włożone do „$folder”';
  }

  @override
  String get aiOtherFolder => 'Inny';

  @override
  String get aiPausedAuth => 'Sortowanie wstrzymane: klucz odrzucony';

  @override
  String get aiPausedPayment =>
      'Sortowanie wstrzymane: na kluczu skończyły się środki';

  @override
  String get aiPausedAction => 'Sprawdź klucz';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsAi => 'Sortowanie AI';

  @override
  String get aiStateOff => 'Wyłączone';

  @override
  String get aiStateOffHint =>
      'Dodaj własny klucz, a notatki bez folderu posortują się same.';

  @override
  String get aiStateOn => 'Działa';

  @override
  String aiStateWait(String time) {
    return 'Dostawca prosi o czekanie do $time';
  }

  @override
  String aiQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki czeka',
      many: '$count notatek czeka',
      few: '$count notatki czekają',
      one: '$count notatka czeka',
    );
    return '$_temp0';
  }

  @override
  String get aiSortNow => 'Posortuj teraz';

  @override
  String get aiKey => 'Klucz';

  @override
  String get aiKeyNone => 'Brak';

  @override
  String get aiKeySet => 'Ustawiony';

  @override
  String get aiKeyPaste => 'Wklej';

  @override
  String get aiKeySave => 'Zapisz i sprawdź';

  @override
  String get aiKeyRemove => 'Usuń klucz';

  @override
  String get aiKeyWhere =>
      'Wklej klucz dowolnego dostawcy: Stowa rozpozna go po początku klucza.';

  @override
  String get aiCheckOk => 'Klucz działa';

  @override
  String get aiCheckAuth => 'Dostawca odrzucił klucz';

  @override
  String get aiCheckPayment => 'Na kluczu brak środków';

  @override
  String get aiCheckRate => 'Dostawca prosi o chwilę';

  @override
  String get aiCheckNetwork => 'Brak połączenia z dostawcą';

  @override
  String get aiCheckServer => 'Dostawca zwrócił błąd';

  @override
  String get aiProvider => 'Dostawca';

  @override
  String get aiProviderHint =>
      'Adres API zgodnego z OpenAI, puste to OpenRouter.';

  @override
  String get aiSortModel => 'Model sortowania';

  @override
  String get aiSpeechModel => 'Transkrypcja głosówek';

  @override
  String get aiSpeechOff => 'Wyłączona';

  @override
  String get aiModelsSearch => 'Znajdź model';

  @override
  String get aiModelFree => 'darmowy';

  @override
  String get aiModelVision => 'widzi zdjęcia';

  @override
  String get aiModelsNeedKey => 'Lista modeli pojawi się po dodaniu klucza';

  @override
  String get aiModelsFailed => 'Lista modeli się nie wczytała';

  @override
  String aiModelOwn(String name) {
    return 'Własny: „$name”';
  }

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystem => 'Jak w systemie';

  @override
  String settingsVersion(String version) {
    return 'Stowa $version';
  }

  @override
  String get trashTitle => 'Kosz';

  @override
  String get trashEmpty => 'Kosz jest pusty';

  @override
  String get trashHint =>
      'Usunięte leży tu 30 dni, potem znika razem z plikami.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia do usunięcia',
      many: '$count dni do usunięcia',
      few: '$count dni do usunięcia',
      one: '$count dzień do usunięcia',
    );
    return '$_temp0';
  }

  @override
  String trashFrom(String folder) {
    return 'z „$folder”';
  }

  @override
  String get trashPurge => 'Usuń na zawsze';

  @override
  String get trashPurgeAll => 'Opróżnij kosz';

  @override
  String trashPurgeAllAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki zniknie na zawsze. Nie da się tego cofnąć.',
      many: '$count notatek zniknie na zawsze. Nie da się tego cofnąć.',
      few: '$count notatki znikną na zawsze. Nie da się tego cofnąć.',
      one: '$count notatka zniknie na zawsze. Nie da się tego cofnąć.',
    );
    return '$_temp0';
  }

  @override
  String trashRestored(String title) {
    return 'Przywrócono „$title”';
  }

  @override
  String get trashPurged => 'Usunięto na zawsze';

  @override
  String get settingsData => 'Dane';

  @override
  String get backupSave => 'Zapisz kopię';

  @override
  String get backupSaveHint =>
      'Wszystkie notatki, foldery i pliki w jednym pliku, bez klucza AI.';

  @override
  String get backupRestore => 'Przywróć z kopii';

  @override
  String backupRestoreAsk(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki z kopii z $date zastąpi wszystko, co masz teraz.',
      many: '$count notatek z kopii z $date zastąpi wszystko, co masz teraz.',
      few: '$count notatki z kopii z $date zastąpią wszystko, co masz teraz.',
      one: '$count notatka z kopii z $date zastąpi wszystko, co masz teraz.',
    );
    return '$_temp0';
  }

  @override
  String get backupReplace => 'Zastąp';

  @override
  String get backupRestored => 'Przywrócono z kopii';

  @override
  String get backupNotStowa => 'To nie jest kopia Stowa';

  @override
  String get backupTooNew =>
      'Kopię zrobiła nowsza Stowa, zaktualizuj aplikację';

  @override
  String get backupFailed => 'Kopia się nie udała';

  @override
  String get folderNewBadge => 'nowy';

  @override
  String get aiSortingNow => 'Sortuję…';

  @override
  String get aiLog => 'Dziennik zapytań';

  @override
  String get aiLogEmpty => 'Nie było jeszcze zapytań do dostawcy';

  @override
  String get aiLogCluster => 'Nowe foldery z „Bez folderu”';

  @override
  String get aiCheckTimeout => 'Model nie odpowiedział na czas';

  @override
  String get tgTitle => 'Twój bot Telegram';

  @override
  String get tgNone => 'Niepodłączony';

  @override
  String get tgHowTo =>
      '1. Otwórz @BotFather w Telegramie i wyślij /⁠newbot.\n2. Nazwij bota, BotFather przyśle token.\n3. Wklej token tutaj.\n4. Napisz cokolwiek do swojego bota: od tej chwili słucha tylko ciebie, a wszystko, co mu przekażesz, trafia do Stowa.';

  @override
  String get tgConnect => 'Połącz';

  @override
  String tgOwner(String name) {
    return 'Słucha tylko: $name';
  }

  @override
  String get tgWaitingOwner => 'Napisz cokolwiek do bota, żeby cię zapamiętał';

  @override
  String get tgOpenBot => 'Otwórz bota';

  @override
  String get tgDisconnect => 'Odłącz bota';

  @override
  String get tgBadToken => 'Telegram odrzucił token';

  @override
  String get tgOffline => 'Brak połączenia z Telegramem';

  @override
  String tgPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wiadomości odebranej',
      many: '$count wiadomości odebranych',
      few: '$count wiadomości odebrane',
      one: '$count wiadomość odebrana',
    );
    return '$_temp0';
  }

  @override
  String get settingsOutside => 'Z zewnątrz';

  @override
  String selCount(int count) {
    return 'Zaznaczono: $count';
  }

  @override
  String get selClear => 'Odznacz';

  @override
  String get selAll => 'Zaznacz wszystko';

  @override
  String get selMove => 'Przenieś';

  @override
  String get selTag => 'Tag';

  @override
  String get selUntag => 'Usuń tag';

  @override
  String get selDelete => 'Usuń';

  @override
  String selMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki przeniesionej do „$folder”',
      many: '$count notatek przeniesionych do „$folder”',
      few: '$count notatki przeniesione do „$folder”',
      one: '$count notatka przeniesiona do „$folder”',
    );
    return '$_temp0';
  }

  @override
  String selDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki usuniętej',
      many: '$count notatek usuniętych',
      few: '$count notatki usunięte',
      one: '$count notatka usunięta',
    );
    return '$_temp0';
  }

  @override
  String selTagged(String tag) {
    return 'Dodano #$tag';
  }

  @override
  String selUntagged(String tag) {
    return 'Usunięto #$tag';
  }

  @override
  String get tagPickTitle => 'Jaki tag';

  @override
  String get folderCanvas => 'Płótno';

  @override
  String get canvasFit => 'Pokaż wszystko';

  @override
  String get canvasNote => 'Notatka';

  @override
  String get canvasNoteHint => 'Co napisać na płótnie';

  @override
  String get graphTitle => 'Graf powiązań';

  @override
  String get graphEmpty =>
      'Nie ma jeszcze powiązań. Pojawią się, gdy notatki zaczną mieć wspólne słowa albo AI je połączy.';

  @override
  String get graphFailed => 'Graf się nie zbudował';

  @override
  String copyPartlyFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pliku się nie zapisało: aplikacja nie dała dostępu',
      many: '$count plików się nie zapisało: aplikacja nie dała dostępu',
      few: '$count pliki się nie zapisały: aplikacja nie dała dostępu',
      one: '$count plik się nie zapisał: aplikacja nie dała dostępu',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Mapa';

  @override
  String get mapEmpty =>
      'Nic jeszcze nie ma miejsca. Nowe notatki zapamiętają, gdzie je zapisano, i pojawią się tutaj.';

  @override
  String get mapWhereAmI => 'Gdzie jestem';

  @override
  String get mapPlaceUnnamed => 'Miejsce bez nazwy';

  @override
  String get placeSetting => 'Zapamiętuj, gdzie zapisano';

  @override
  String get placeSettingHint =>
      'Miejsce widać w notatce i na mapie, na zewnątrz idzie tylko zapytanie o nazwę ulicy.';

  @override
  String panelLooking(Object what) {
    return 'Szukam: $what';
  }

  @override
  String get foundAtPlace => 'po miejscu';

  @override
  String fileSaving(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plików się zapisuje',
      few: '$count pliki się zapisują',
      one: '$count plik się zapisuje',
    );
    return '$_temp0';
  }

  @override
  String get fileSavingHint =>
      'Możesz zamknąć aplikację, a oryginał usunąć, gdy pasek zniknie.';

  @override
  String get foundInFile => 'w pliku';

  @override
  String get foundOnPage => 'na stronie';

  @override
  String get foundInPhotoInfo => 'w danych zdjęcia';

  @override
  String documentSheet(Object name) {
    return 'arkusz „$name”';
  }

  @override
  String documentSlide(Object number) {
    return 'slajd $number';
  }

  @override
  String documentChapter(Object number) {
    return 'rozdział $number';
  }

  @override
  String get factCall => 'Zadzwoń';

  @override
  String get factWrite => 'Napisz';

  @override
  String get factCopy => 'Kopiuj';

  @override
  String photoTaken(Object date) {
    return 'Zrobione $date';
  }

  @override
  String foundInSubtitles(Object time) {
    return 'w napisach · $time';
  }

  @override
  String foundInChapters(Object time) {
    return 'w rozdziałach · $time';
  }

  @override
  String get foundInIngredients => 'w składnikach';

  @override
  String get foundAtAddress => 'po adresie';

  @override
  String get foundInHashtags => 'w hashtagach';

  @override
  String get watchFromHere => 'Oglądaj od tego miejsca';

  @override
  String get pageRecipe => 'przepis';

  @override
  String get pageProduct => 'produkt';

  @override
  String get pageEvent => 'wydarzenie';

  @override
  String get pagePlace => 'miejsce';

  @override
  String get pageMovie => 'film';

  @override
  String get pageBook => 'książka';

  @override
  String get pageVideo => 'wideo';

  @override
  String get pageArticle => 'artykuł';

  @override
  String minutesShort(Object count) {
    return '$count min';
  }

  @override
  String servings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porcji',
      few: '$count porcje',
      one: '$count porcja',
    );
    return '$_temp0';
  }

  @override
  String readingMinutes(Object count) {
    return '$count min czytania';
  }

  @override
  String get inStock => 'Dostępny';

  @override
  String get outOfStock => 'Niedostępny';

  @override
  String get toShoppingList => 'Do listy zakupów';

  @override
  String shoppingFor(Object name) {
    return 'Kupić: $name';
  }

  @override
  String get shoppingReady => 'Lista zakupów gotowa';

  @override
  String get chaptersTitle => 'Rozdziały';

  @override
  String get authorTags => 'Tagi autora';

  @override
  String get pageSeries => 'serial';

  @override
  String get pageComic => 'komiks';

  @override
  String get adultSetting => 'Pokazuj 18+';

  @override
  String get adultSettingHint =>
      'Dopóki to wyłączone, okładki i opisy stron 18+ są ukryte.';

  @override
  String get adultHidden =>
      'Opis ukryty: 18+. Pokazywanie włączysz w ustawieniach.';

  @override
  String get vaultSetupTitle => 'Gdzie trzymać notatki';

  @override
  String get vaultSetupHint =>
      'Nie wiesz, co wybrać? Stuknij „Utwórz”: to zwykły folder w telefonie.';

  @override
  String get vaultCreate => 'Utwórz skarbiec';

  @override
  String get vaultCreateHint =>
      'Nowy folder w pamięci telefonu: notatki zostaną, nawet gdy usuniesz aplikację.';

  @override
  String get vaultCreateButton => 'Utwórz';

  @override
  String get vaultOpen => 'Otwórz folder jako skarbiec';

  @override
  String get vaultOpenHint =>
      'Dawny skarbiec Stowa po ponownej instalacji albo skarbiec Obsidian.';

  @override
  String get vaultOpenButton => 'Otwórz';

  @override
  String get vaultInApp => 'Trzymaj w aplikacji';

  @override
  String get vaultInAppHint =>
      'Bez uprawnień, ale usunięcie aplikacji usunie notatki.';

  @override
  String get vaultInAppButton => 'Wybierz';

  @override
  String get vaultInAppWarning =>
      'Notatki będą w aplikacji i znikną, gdy ją usuniesz. Później przeniesiesz je do zwykłego folderu w ustawieniach.';

  @override
  String get vaultInAppConfirm => 'Trzymaj w aplikacji';

  @override
  String get vaultName => 'Nazwa skarbca';

  @override
  String get vaultPlace => 'Gdzie utworzyć';

  @override
  String get vaultAccessTitle => 'Potrzebny dostęp do plików';

  @override
  String get vaultAccessHint =>
      'Żeby trzymać notatki w zwykłym folderze, Android prosi o „Dostęp do wszystkich plików”, ale Stowa rusza tylko swój folder.';

  @override
  String get vaultAccessGrant => 'Otwórz ustawienia';

  @override
  String get vaultAccessDenied =>
      'Bez dostępu do plików skarbiec w pamięci telefonu nie działa';

  @override
  String vaultMoving(int done, int total) {
    return 'Przenoszę: $done z $total';
  }

  @override
  String vaultBuilding(int done, int total) {
    return 'Buduję indeks: $done z $total';
  }

  @override
  String vaultMoveFailed(int count) {
    return 'Nie wszystko się przeniosło, brakuje: $count. Notatki zostały na starym miejscu.';
  }

  @override
  String get vaultMissingTitle => 'Nie znaleziono skarbca';

  @override
  String vaultMissingHint(String path) {
    return 'Folderu $path nie ma albo Stowa straciła dostęp do plików. Notatki w aplikacji są całe.';
  }

  @override
  String get vaultGrantAccess => 'Daj dostęp';

  @override
  String get vaultChooseAgain => 'Wybierz folder';

  @override
  String get vaultSection => 'Skarbiec';

  @override
  String get vaultFolder => 'Folder';

  @override
  String get vaultInsideApp => 'W aplikacji';

  @override
  String get vaultMoveTo => 'Przenieś do innego folderu';

  @override
  String get vaultRebuild => 'Odbuduj indeks';

  @override
  String get vaultSettingHint =>
      'Notatki to zwykłe pliki .md, otwiera je też Obsidian.';

  @override
  String get vaultMoved => 'Skarbiec przeniesiony';

  @override
  String get vaultRebuilt => 'Indeks odbudowany';

  @override
  String vaultSyncing(int done, int total) {
    return 'Synchronizacja notatek $done z $total';
  }

  @override
  String repeatIn(String folder, String date) {
    return 'Taka sama leży w folderze „$folder” od $date';
  }

  @override
  String repeatNoFolder(String date) {
    return 'Taka sama leży bez folderu od $date';
  }

  @override
  String get settingsImport => 'Import';

  @override
  String get importTelegram => 'Z Telegrama';

  @override
  String get importTelegramHint =>
      'Wybierz folder eksportu „Zapisanych” z Telegram Desktop.';

  @override
  String importProgress(int done, int total) {
    return 'Przenoszę $done z $total';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki przeniesione',
      many: '$count notatek przeniesionych',
      few: '$count notatki przeniesione',
      one: '$count notatka przeniesiona',
    );
    return '$_temp0';
  }

  @override
  String importRepeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count już były',
      many: '$count już były',
      few: '$count już były',
      one: '$count już była',
    );
    return '$_temp0';
  }

  @override
  String get importNotTelegram =>
      'W tym folderze nie ma eksportu Telegrama: potrzebny jest messages.html lub result.json';

  @override
  String importMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pliku pominiętego w eksporcie',
      many: '$count plików pominiętych w eksporcie',
      few: '$count pliki pominięte w eksporcie',
      one: '$count plik pominięty w eksporcie',
    );
    return '$_temp0 — włącz pliki w ustawieniach eksportu i przenieś ponownie';
  }

  @override
  String importFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wcześniejszej notatki dostało pliki',
      many: '$count wcześniejszych notatek dostało pliki',
      few: '$count wcześniejsze notatki dostały pliki',
      one: '$count wcześniejsza notatka dostała pliki',
    );
    return '$_temp0';
  }

  @override
  String get returnChannel => 'Powroty';

  @override
  String get returnWatchTitle => 'Do obejrzenia';

  @override
  String returnVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmu',
      many: '$count filmów',
      few: '$count filmy',
      one: '$count film',
    );
    return '$_temp0';
  }

  @override
  String returnArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artykułu',
      many: '$count artykułów',
      few: '$count artykuły',
      one: '$count artykuł',
    );
    return '$_temp0';
  }

  @override
  String returnMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty',
      many: '$count minut',
      few: '$count minuty',
      one: '$count minuta',
    );
    return '$_temp0';
  }

  @override
  String returnAnd(String first, String second) {
    return '$first i $second';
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
      other: '$count roku temu',
      many: '$count lat temu',
      few: '$count lata temu',
      one: 'Rok temu',
    );
    return '$_temp0';
  }

  @override
  String get returnMonthAgo => 'Miesiąc temu';

  @override
  String get returnWeekAgo => 'Tydzień temu';

  @override
  String returnDayOne(String title) {
    return '„$title”';
  }

  @override
  String returnDayMore(String title, int count) {
    return '„$title” i jeszcze $count';
  }

  @override
  String get returnOnThisDay => 'Tego dnia';

  @override
  String get returnWeekTitle => 'Tydzień w Stowa';

  @override
  String returnWeekSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki w tym tygodniu',
      many: '$count notatek w tym tygodniu',
      few: '$count notatki w tym tygodniu',
      one: '$count notatka w tym tygodniu',
    );
    return '$_temp0';
  }

  @override
  String returnWeekUnopened(int count) {
    return '$count nieotwarte';
  }

  @override
  String returnWeekUnsorted(int count) {
    return '$count bez folderu';
  }

  @override
  String get returnWeekUnopenedTitle => 'Nieotwarte';

  @override
  String get returnWeekUnsortedTitle => 'Bez folderu';

  @override
  String returnShopTitle(String shop) {
    return 'W sklepie $shop';
  }

  @override
  String returnShopMore(String items, int count) {
    return '$items i jeszcze $count';
  }

  @override
  String get returnShopping => 'Do kupienia';

  @override
  String get settingsReturns => 'Powiadomienia';

  @override
  String get returnWeekSetting => 'Podsumowanie tygodnia';

  @override
  String get returnShoppingSetting => 'Zakupy przy sklepie';

  @override
  String get returnEveningRow => 'Wieczorem o';

  @override
  String get returnQuietRow => 'Godziny ciszy';

  @override
  String get returnWeekDayRow => 'Dzień podsumowania';

  @override
  String get returnSettingsHint =>
      'Najwyżej jedno ciche powiadomienie dziennie.';

  @override
  String returnRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get returnQuietFrom => 'Cisza od';

  @override
  String get returnQuietTo => 'Cisza do';

  @override
  String get returnWatchEmpty =>
      'Kolejka jest pusta: wszystko świeże już obejrzane.';

  @override
  String get returnDayEmpty => 'Tego dnia wcześniej nic nie zapisano.';

  @override
  String get returnWeekEmpty => 'W tym tygodniu nic nie zapisano.';

  @override
  String get returnShoppingEmpty => 'Nic do kupienia: listy odhaczone.';

  @override
  String returnMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get returnsAskTitle => 'Przypominać zapisane?';

  @override
  String get returnsAskBody =>
      'Jedno ciche powiadomienie wieczorem przypomni o tym, co zapisałeś.';

  @override
  String get returnsAskOn => 'Włącz';

  @override
  String get returnsAskLater => 'Nie teraz';

  @override
  String get placeRemindHome => 'Przypomnij w domu';

  @override
  String get placeRemindWork => 'Przypomnij w pracy';

  @override
  String get placeRemindHere => 'Przypomnij tutaj';

  @override
  String get placeRemindShop => 'Przypomnij w sklepie';

  @override
  String placeRemindAt(String place) {
    return 'Przypomnij: $place';
  }

  @override
  String get composerRemovePlace => 'Bez przypomnienia o miejscu';

  @override
  String get placesTitle => 'Miejsca';

  @override
  String get placesHome => 'Dom';

  @override
  String get placesWork => 'Praca';

  @override
  String get placesShops => 'Sklepy';

  @override
  String get placesNotSet => 'Nie ustawiono';

  @override
  String placesWifi(String name) {
    return 'Wi-Fi: $name';
  }

  @override
  String get placesImHome => 'Jestem teraz w domu';

  @override
  String get placesImWork => 'Jestem teraz w pracy';

  @override
  String get placesImShop => 'Jestem w sklepie — zapamiętaj';

  @override
  String placesGuessHome(String name) {
    return 'Wygląda na to, że dom to $name';
  }

  @override
  String placesGuessWork(String name) {
    return 'Wygląda na to, że praca to $name';
  }

  @override
  String get placesRemove => 'Usuń';

  @override
  String get placesShopName => 'Nazwa sklepu';

  @override
  String get placesSave => 'Zapisz';

  @override
  String get placesNoFix =>
      'Nie udało się ustalić, gdzie jesteś. Sprawdź, czy lokalizacja jest włączona i dozwolona dla Stowa.';

  @override
  String get placesPermissionTitle => 'Potrzebna lokalizacja „zawsze”';

  @override
  String get placesPermissionBody =>
      'Aby przypomnieć w miejscu, Stowa używa lokalizacji w tle, nawet gdy aplikacja jest zamknięta: zezwól na lokalizację „zawsze”.';

  @override
  String get placesPermissionAllow => 'Zezwól';

  @override
  String get placesHint =>
      'Napisz „przypomnij mi w aptece”, a Stowa przypomni ci na miejscu.';

  @override
  String placesShopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sklepu',
      many: '$count sklepów',
      few: '$count sklepy',
      one: '$count sklep',
    );
    return '$_temp0';
  }

  @override
  String get itemRemindTime => 'O godzinie';

  @override
  String get itemPlaceChange => 'Inne miejsce';

  @override
  String get placesMissingHome =>
      'Dom nie jest jeszcze ustawiony: Stowa przypomni, gdy ustawisz go w Miejscach';

  @override
  String get placesMissingWork =>
      'Praca nie jest jeszcze ustawiona: Stowa przypomni, gdy ustawisz ją w Miejscach';

  @override
  String get placesMissingShop =>
      'Nie ma jeszcze sklepów: zapisz choć jeden w Miejscach';

  @override
  String get placeChannel => 'Przypomnienia o miejscu';

  @override
  String get remindPlaceNeedsAlways =>
      'Aby przypomnieć w miejscu, Stowa używa lokalizacji w tle, nawet gdy aplikacja jest zamknięta';

  @override
  String get lookColor => 'Kolor';

  @override
  String homeFoldersMore(Object count) {
    return 'Jeszcze $count';
  }

  @override
  String homeChecksMore(Object count) {
    return 'jeszcze $count';
  }

  @override
  String get catalogTitle => 'Katalog';

  @override
  String get catalogExpand => 'Rozwiń wszystko';

  @override
  String get catalogCollapse => 'Zwiń wszystko';

  @override
  String get catalogOpenFolder => 'Otwórz folder';

  @override
  String foldersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folderu',
      many: '$count folderów',
      few: '$count foldery',
      one: '$count folder',
    );
    return '$_temp0';
  }

  @override
  String readerOpen(Object count) {
    return 'Czytaj · $count min';
  }

  @override
  String get readerOriginal => 'Oryginał';

  @override
  String get readerQuote => 'Cytat';

  @override
  String get readerCopy => 'Kopiuj';

  @override
  String get readerNote => 'Notatka';

  @override
  String get readerNoteHint => 'Notatka do cytatu';

  @override
  String get readerRemove => 'Usuń';

  @override
  String get readerRemoved => 'Cytat usunięty';

  @override
  String get readerGone => 'Oryginał usunięty · kopia zapisana';

  @override
  String get readerNoCopy =>
      'Tekst artykułu się nie zapisał. Można go otworzyć na stronie.';

  @override
  String get readerImageOff => 'Obraz nie zapisany';

  @override
  String get highlightsTitle => 'Cytaty';

  @override
  String get linkGone => 'Link się nie otwiera';

  @override
  String get deadLinksTitle => 'Martwe linki';

  @override
  String get deadLinksAbout =>
      'Raz w tygodniu Stowa sprawdza linki i zbiera tu strony usunięte przez witrynę.';

  @override
  String get deadLinksEmpty => 'Wszystkie linki działają';

  @override
  String get deadLinksCheck => 'Sprawdź teraz';

  @override
  String get deadLinksChecking => 'Sprawdzam linki…';

  @override
  String get deadLinksKeep => 'Zostaw';

  @override
  String get deadLinksDelete => 'Usuń';

  @override
  String get deadLinksDeleted => 'Notatka w koszu';

  @override
  String deadLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nie działa',
      many: '$count nie działa',
      few: '$count nie działają',
      one: '$count nie działa',
    );
    return '$_temp0';
  }

  @override
  String get articleImages => 'Obrazy w artykułach';

  @override
  String get articleImagesAbout =>
      'Pobieraj przez Wi-Fi, żeby czytać artykuły z obrazami bez sieci';

  @override
  String get foundInArticle => 'w artykule';

  @override
  String get foundInQuote => 'w cytacie';

  @override
  String get startOpen => 'Przy starcie otwieraj';

  @override
  String get startHome => 'Ekran główny';

  @override
  String get startLast => 'Ostatnią notatkę';

  @override
  String get startRandom => 'Losową notatkę';

  @override
  String get startHint =>
      'Ostatnia notatka wraca tam, gdzie skończyłeś, losowa przypomina coś z zapisanych.';

  @override
  String get appearanceTitle => 'Wygląd';

  @override
  String get appearanceTheme => 'Motyw';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeSystem => 'Jak w systemie';

  @override
  String get themeByTime => 'Według pory dnia';

  @override
  String themeByTimeHint(String from, String until) {
    return 'Ciemny od $from do $until';
  }

  @override
  String get appearanceColor => 'Kolor';

  @override
  String get colorGraphite => 'Grafit';

  @override
  String get colorCustom => 'Własny kolor';

  @override
  String get colorFromWallpaper => 'Z tapety';

  @override
  String get colorIntensity => 'Nasycenie';

  @override
  String get intensityVibrant => 'Żywo';

  @override
  String get intensityFaithful => 'Dokładnie';

  @override
  String get intensityHint =>
      '„Żywo” barwi też tło, „Dokładnie” zostawia je szare.';

  @override
  String get wallpaperColors => 'Kolory z tapety';

  @override
  String get wallpaperColorsHint => 'Kolor motywu dopasowuje się do tapety';

  @override
  String get amoledTitle => 'Czarne tło';

  @override
  String get amoledHint => 'Czysta czerń dla ekranów AMOLED, oszczędza baterię';

  @override
  String get pickerApply => 'Gotowe';

  @override
  String get colorCoral => 'Koral';

  @override
  String get colorAmber => 'Bursztyn';

  @override
  String get colorLime => 'Limonka';

  @override
  String get colorMint => 'Mięta';

  @override
  String get colorTeal => 'Turkus';

  @override
  String get colorBlue => 'Niebieski';

  @override
  String get colorViolet => 'Fiolet';

  @override
  String get colorRose => 'Róża';

  @override
  String get folderNewInside => 'Nowy folder w środku';

  @override
  String get folderMoveTo => 'Przenieś do…';

  @override
  String get folderMoveTop => 'Na górę';

  @override
  String get folderMoveNone =>
      'Nie ma dokąd przenieść: foldery zagnieżdżają się do trzech poziomów';

  @override
  String get historyTitle => 'Historia';

  @override
  String get historyNow => 'Teraz';

  @override
  String get historyHint =>
      'Poprzedni tekst zostaje, gdy edytujesz notatkę po przerwie.';

  @override
  String get historyNoChanges => 'Ten sam tekst';

  @override
  String get historyText => 'Tekst';

  @override
  String get historyDiff => 'Z obecną';

  @override
  String get historyDiffHint =>
      'Przekreślone było w tej wersji, podświetlone pojawiło się później';

  @override
  String get historyRestore => 'Przywróć tę wersję';

  @override
  String get historyRestored => 'Wersja przywrócona';

  @override
  String get sortByColor => 'Według koloru';

  @override
  String qrWifi(String network) {
    return 'Wi-Fi „$network”';
  }

  @override
  String get qrCopyPassword => 'Kopiuj hasło Wi-Fi';

  @override
  String get qrPasswordCopied => 'Hasło skopiowane';

  @override
  String get qrOpenLink => 'Otwórz link z kodu QR';

  @override
  String get qrCopyText => 'Kopiuj tekst kodu QR';

  @override
  String get foundInQr => 'w kodzie QR';

  @override
  String documentPage(String number) {
    return 'str. $number';
  }

  @override
  String get titleDateSetting => 'Nazwy zdjęć i filmów';

  @override
  String get titleDateShot => 'Według daty zrobienia';

  @override
  String get titleDateSaved => 'Według daty zapisania';

  @override
  String get titleDateHint =>
      'Zdjęcia i filmy bez podpisu dostają datę w nazwie.';

  @override
  String get factPassword => 'Hasło ••••••';

  @override
  String factPasswordFor(String network) {
    return 'Wi-Fi „$network” ••••••';
  }

  @override
  String get factCopyPassword => 'Kopiuj hasło';

  @override
  String factCard(String last) {
    return 'Karta ••$last';
  }

  @override
  String get factCopyCard => 'Kopiuj numer karty';

  @override
  String factPromo(String code) {
    return 'Kod $code';
  }

  @override
  String get factCopyPromo => 'Kopiuj kod';

  @override
  String get factTrack => 'Śledź przesyłkę';

  @override
  String get factOnMap => 'Otwórz na mapie';

  @override
  String get workEndRow => 'Praca do';

  @override
  String get toChecklist => 'Jako lista zakupów';

  @override
  String get toChecklistHint => 'Zamień na pola wyboru';

  @override
  String get toChecklistDone => 'Lista zakupów gotowa';

  @override
  String folderTotal(String sum) {
    return 'Razem $sum';
  }

  @override
  String get smartSave => 'Inteligentny folder';

  @override
  String smartSaved(String name) {
    return 'Inteligentny folder „$name” jest na ekranie głównym';
  }

  @override
  String get smartEmpty => 'Na razie nic nie pasuje do tego wyszukiwania';

  @override
  String get smartDelete => 'Usuń inteligentny folder';

  @override
  String smartDeleted(String name) {
    return 'Usunięto folder „$name”, notatki zostały';
  }

  @override
  String suggestSite(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linku',
      many: '$count linków',
      few: '$count linki',
      one: '$count link',
    );
    return '$_temp0 z $site bez folderu';
  }

  @override
  String suggestScreenshots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zrzutu',
      many: '$count zrzutów',
      few: '$count zrzuty',
      one: '$count zrzut',
    );
    return '$_temp0 bez folderu';
  }

  @override
  String suggestVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmu',
      many: '$count filmów',
      few: '$count filmy',
      one: '$count film',
    );
    return '$_temp0 bez folderu';
  }

  @override
  String suggestFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pliku',
      many: '$count plików',
      few: '$count pliki',
      one: '$count plik',
    );
    return '$_temp0 bez folderu';
  }

  @override
  String suggestVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki głosowej',
      many: '$count notatek głosowych',
      few: '$count notatki głosowe',
      one: '$count notatka głosowa',
    );
    return '$_temp0 bez folderu';
  }

  @override
  String suggestSiteBody(String name) {
    return 'Utworzyć folder „$name”? Nowe linki z tej strony trafią tam same.';
  }

  @override
  String suggestBody(String name) {
    return 'Utworzyć folder „$name” i przenieść je tam?';
  }

  @override
  String get suggestYes => 'Utwórz';

  @override
  String get suggestNo => 'Nie trzeba';

  @override
  String suggestDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki',
      many: '$count notatek',
      few: '$count notatki',
      one: '$count notatka',
    );
    return 'Folder „$name”: $_temp0';
  }

  @override
  String get suggestScreenshotsName => 'Zrzuty ekranu';

  @override
  String get suggestVideosName => 'Filmy';

  @override
  String get suggestFilesName => 'Pliki';

  @override
  String get suggestVoicesName => 'Notatki głosowe';

  @override
  String get ruleIfPage => 'strona to';

  @override
  String get ruleIfPriceAbove => 'cena powyżej';

  @override
  String get ruleIfPriceBelow => 'cena poniżej';

  @override
  String get ruleValuePrice => 'Kwota, np. 1000';

  @override
  String rulePriceAboveValue(String value) {
    return 'powyżej $value';
  }

  @override
  String rulePriceBelowValue(String value) {
    return 'poniżej $value';
  }

  @override
  String get ruleThenRemind => 'przypomnij';

  @override
  String get remindHourBefore => 'godzinę przed';

  @override
  String get remindDayBefore => 'dzień przed';

  @override
  String get remindWeekBefore => 'tydzień przed';

  @override
  String codeWait(Object seconds) {
    return 'Poczekaj $seconds s';
  }

  @override
  String get codeFingerprint => 'Odcisk palca';

  @override
  String get codeErase => 'Usuń';

  @override
  String get codeDone => 'Gotowe';

  @override
  String get codeWrong => 'Zły kod';

  @override
  String get codeCreateTitle => 'Wymyśl kod';

  @override
  String get codeRepeatTitle => 'Powtórz kod';

  @override
  String get codeCreateHint =>
      'Od 6 do 12 cyfr: jeśli zapomnisz kodu, ukrytych notatek nie da się odzyskać.';

  @override
  String get codeMismatch => 'Kody się różnią, wymyśl jeszcze raz';

  @override
  String get hiddenOpenReason => 'Otwórz ukryte foldery';

  @override
  String get hiddenOpenTitle => 'Kod ukrytych folderów';

  @override
  String get codeForgot => 'Nie pamiętam kodu';

  @override
  String get codeOldTitle => 'Obecny kod';

  @override
  String get codeNewTitle => 'Nowy kod';

  @override
  String get codeChanged => 'Kod zmieniony';

  @override
  String get codeForgetTitle => 'Zdjąć kod?';

  @override
  String get codeForgetText =>
      'Blokada się wyłączy, a ukryte foldery zostaną usunięte razem z notatkami. Nie da się ich przywrócić.';

  @override
  String get codeForgetAction => 'Zdejmij kod i usuń ukryte';

  @override
  String folderHidden(Object name) {
    return 'Folder „$name” ukryty';
  }

  @override
  String folderUnhidden(Object name) {
    return 'Folder „$name” znów widoczny';
  }

  @override
  String get lockReason => 'Odblokuj Stowa';

  @override
  String get lockTitle => 'Wpisz kod';

  @override
  String get codeEnterTitle => 'Wpisz kod';

  @override
  String get closeAfterNow => 'Od razu';

  @override
  String get closeAfterMinute => 'Po minucie';

  @override
  String closeAfterMinutes(Object minutes) {
    return 'Po $minutes minutach';
  }

  @override
  String get privacySection => 'Prywatność';

  @override
  String get codeCreateRow => 'Ustaw kod';

  @override
  String get appLockRow => 'Kod przy wejściu';

  @override
  String get fingerprintRow => 'Odcisk palca';

  @override
  String get closeAfterRow => 'Blokuj ponownie';

  @override
  String get hiddenCloseRow => 'Zamknij ukryte foldery';

  @override
  String get hiddenOpenRow => 'Otwórz ukryte foldery';

  @override
  String get codeChangeRow => 'Zmień kod';

  @override
  String get privacyHint =>
      'Ukryte foldery są zaszyfrowane, bez kodu nikt ich nie przeczyta.';

  @override
  String get markdownExport => 'Eksportuj do Markdown';

  @override
  String get markdownNoVault => 'Najpierw wybierz folder skarbca';

  @override
  String get markdownHiddenAsk => 'Eksportować też ukryte foldery?';

  @override
  String get markdownHiddenHint =>
      'Ukryte notatki staną się zwykłymi plikami, przeczyta je każdy, kto ma ten folder.';

  @override
  String get markdownWithoutHidden => 'Bez ukrytych';

  @override
  String get markdownWithHidden => 'Razem z ukrytymi';

  @override
  String markdownDone(Object path) {
    return 'Wyeksportowano do $path';
  }

  @override
  String get markdownFailed => 'Nie udało się zapisać w tym folderze';

  @override
  String get folderUnhide => 'Nie ukrywaj';

  @override
  String get folderHide => 'Ukryj folder';

  @override
  String get folderHiddenMark => 'ukryty';

  @override
  String get hiddenFolders => 'Ukryte foldery';

  @override
  String get hiddenReminder => 'Przypomnienie z ukrytego folderu';

  @override
  String get aiFirst => 'AI ma pierwszeństwo';

  @override
  String get aiFirstHint =>
      'Model sprawdza też to, co uporządkowano bez niego.';

  @override
  String get composerHintNoSearch => 'Wrzuć cokolwiek';

  @override
  String get returnsOff => 'Wyłączone';

  @override
  String get crashSetting => 'Raporty o błędach';

  @override
  String get crashSettingHint =>
      'Twórca dostaje błąd i model telefonu, bez notatek i nazw plików.';

  @override
  String get vaultInFiles => 'Pliki → Stowa';

  @override
  String get vaultFilesHint =>
      'Notatki to zwykłe pliki .md, widać je w aplikacji Pliki.';

  @override
  String get itemDateChange => 'Zmień datę';

  @override
  String get itemDateNow => 'Teraz';

  @override
  String get itemDatePick => 'Wybierz dzień i godzinę';

  @override
  String get itemDateChanged => 'Data zmieniona';

  @override
  String get propertiesTitle => 'Właściwości';

  @override
  String propertiesMore(Object count) {
    return 'Jeszcze $count';
  }

  @override
  String get propertiesLess => 'Zwiń';

  @override
  String get propertyAdd => 'Dodaj właściwość';

  @override
  String get propertyNew => 'Nowa właściwość';

  @override
  String get propertyEdit => 'Właściwość';

  @override
  String get propertyNameHint => 'Nazwa';

  @override
  String get propertyValueHint => 'Wartość';

  @override
  String get propertyListHint => 'Każdy element w nowej linii';

  @override
  String get propertyKindText => 'Tekst';

  @override
  String get propertyKindList => 'Lista';

  @override
  String get propertyKindNumber => 'Liczba';

  @override
  String get propertyKindCheckbox => 'Pole wyboru';

  @override
  String get propertyKindDate => 'Data';

  @override
  String get propertyNameTaken => 'Taka właściwość już jest';

  @override
  String get propertyNumberWrong => 'Wpisz liczbę';

  @override
  String get propertyDatePick => 'Wybierz dzień';

  @override
  String get propertyDelete => 'Usuń właściwość';

  @override
  String get propertyRemoved => 'Właściwość usunięta';

  @override
  String get propertyOtherHint => 'Tę wartość zmienia się w pliku notatki.';

  @override
  String get propertyYes => 'Tak';

  @override
  String get propertyNo => 'Nie';

  @override
  String get lookSuggested => 'Pasują do nazwy';

  @override
  String get lookPopular => 'Częste';

  @override
  String get lookAll => 'Wszystkie ikony';

  @override
  String get iconsNone => 'Nie ma takiej ikony, spróbuj innego słowa.';

  @override
  String get placeKindHome => 'Dom';

  @override
  String get placeKindWork => 'Praca';

  @override
  String get placeKindStudy => 'Nauka';

  @override
  String get placeKindShop => 'Sklep';

  @override
  String get placeKindPharmacy => 'Apteka';

  @override
  String get placeKindFood => 'Kawiarnie i restauracje';

  @override
  String get placeKindSport => 'Sport';

  @override
  String get placeKindGuests => 'Goście';

  @override
  String get placeKindOther => 'Inne';

  @override
  String get placeRemindStudy => 'Przypomnij na uczelni';

  @override
  String get placeRemindPharmacy => 'Przypomnij przy aptece';

  @override
  String get placeRemindFood => 'Przypomnij w kawiarni';

  @override
  String get placeRemindSport => 'Przypomnij na siłowni';

  @override
  String get placeRemindGuests => 'Przypomnij w gościach';

  @override
  String get placeRemindOther => 'Przypomnij w miejscu';

  @override
  String placeRemindDay(String place, String day) {
    return '$place · $day';
  }

  @override
  String get dayToday => 'dziś';

  @override
  String get dayTomorrow => 'jutro';

  @override
  String get placesMissingKind =>
      'Takiego miejsca jeszcze nie ma: przypomnę, gdy dodasz je w Miejscach';

  @override
  String get placesAdd => 'Dodaj miejsce';

  @override
  String get placesEmpty =>
      'Nie ma jeszcze miejsc: dodaj dom, pracę, ulubioną kawiarnię albo przyjaciela.';

  @override
  String get placeNewTitle => 'Nowe miejsce';

  @override
  String get placeEditTitle => 'Miejsce';

  @override
  String get placeNameHint => 'Jak nazwać: Uczelnia, Sasza, Andy’s';

  @override
  String get placeKindTitle => 'Co to';

  @override
  String get placeWhereTitle => 'Gdzie';

  @override
  String get placeHereNow => 'Jestem tu teraz';

  @override
  String get placeMapHint =>
      'Przesuń mapę: miejsce jest tam, gdzie kropka na środku.';

  @override
  String get placeKindMore => 'Znajdź lub utwórz';

  @override
  String get placeKindSearchHint => 'Znajdź rodzaj lub nazwij własny';

  @override
  String placeKindCreate(String name) {
    return 'Utwórz „$name”';
  }

  @override
  String get placeIcon => 'Ikona';

  @override
  String get lineLanguageHint =>
      'W tym języku nie zrozumiem godziny słowami — pisz cyframi: 14:30';

  @override
  String get lineLanguageHide => 'Ukryj';

  @override
  String get placeSearchHint => 'Znajdź adres lub miejsce';

  @override
  String get placeSearchNone => 'Nic nie znaleziono';

  @override
  String get placeMapEmpty =>
      'Znajdź adres albo przytrzymaj mapę, żeby postawić punkt';

  @override
  String get placeMapMove => 'Przytrzymaj mapę, żeby przenieść punkt';

  @override
  String get placePointMoved => 'Punkt przeniesiony';

  @override
  String get placeNoPoint => 'Nie wybrano punktu';

  @override
  String get placeKindOwn => 'Własny rodzaj';

  @override
  String placeRadiusValue(int meters) {
    return '$meters m';
  }

  @override
  String get placeRadiusTitle => 'Promień przypomnienia';

  @override
  String get relatedInText => 'w tekście notatki';

  @override
  String get relatedBacklink => 'odsyła tutaj';

  @override
  String get relatedManual => 'połączone ręcznie';

  @override
  String relatedAi(String reason) {
    return 'SI: $reason';
  }

  @override
  String get relatedAiPlain => 'połączone przez SI';

  @override
  String get relatedUnlink => 'Usuń połączenie';

  @override
  String get relatedUnlinked => 'Połączenie usunięte';

  @override
  String get linkAdd => 'Połącz z notatką';

  @override
  String get linkAddShort => 'Połączenie';

  @override
  String get linkSearchHint => 'Znajdź notatkę po słowach';

  @override
  String get linkNone => 'Nie ma takiej notatki';

  @override
  String linkAdded(String title) {
    return 'Połączono z „$title”';
  }

  @override
  String linkMissing(String title) {
    return 'Nie ma notatki „$title”';
  }

  @override
  String get settingsCatalog => 'Magazyn';

  @override
  String get settingsLook => 'Wygląd';

  @override
  String get settingsHelpers => 'Porządkowanie i powiadomienia';

  @override
  String get settingsCopies => 'Kopie';

  @override
  String get vaultsSection => 'Magazyny';

  @override
  String get vaultOpenNow => 'Otwarty';

  @override
  String get vaultAdd => 'Dodaj magazyn';

  @override
  String get vaultAddNew => 'Utwórz nowy';

  @override
  String get vaultAddNewHint => 'Pusty folder na nowe notatki';

  @override
  String get vaultAddOpen => 'Otwórz folder';

  @override
  String get vaultAddOpenHint => 'Wcześniejszy magazyn Stowa albo Obsidian';

  @override
  String get vaultsHint =>
      'Dotknij innego magazynu, aby go otworzyć; przypomnienia przychodzą tylko z otwartego.';

  @override
  String get vaultFolderGone => 'Nie znaleziono folderu';

  @override
  String get vaultForget => 'Usuń z listy';

  @override
  String get vaultForgetHint => 'Pliki zostaną w folderze';

  @override
  String get vaultForgotten => 'Magazyn usunięty z listy, pliki zostały';

  @override
  String get vaultOpenIt => 'Otwórz';

  @override
  String get vaultAlreadyOpen => 'Ten magazyn jest już otwarty';

  @override
  String vaultForeignAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jest $count pliku',
      many: 'jest $count plików',
      few: 'są $count pliki',
      one: 'jest $count plik',
    );
    return 'W „$name” $_temp0, notatek wśród nich nie ma';
  }

  @override
  String vaultForeignMany(String name, int count) {
    return 'W „$name” jest ponad $count plików, notatek wśród nich nie ma';
  }

  @override
  String get vaultForeignOpen => 'Mimo to zrób z niego skarbiec';

  @override
  String get vaultForeignOpenHint =>
      'Każdy plik stanie się osobną notatką-plikiem';

  @override
  String get vaultHasNotes => 'W tym folderze są już notatki';

  @override
  String get vaultOpenSeparately => 'Otwórz jako osobny magazyn';

  @override
  String get vaultOpenSeparatelyHint => 'Obecny zostanie na liście';

  @override
  String get vaultMergeHere => 'Przenieś tutaj i połącz';

  @override
  String get vaultMergeHereHint => 'Notatki z obu trafią do jednego folderu';

  @override
  String vaultSwitching(String name) {
    return 'Otwieram „$name”';
  }

  @override
  String get vaultChangeFolder => 'Zmień folder';

  @override
  String vaultAllCount(int count) {
    return 'Wszystkie magazyny · $count';
  }

  @override
  String get syncTitle => 'Stowa Sync';

  @override
  String get syncPaid => 'Płatne';

  @override
  String get syncSoon => 'Wkrótce';

  @override
  String get syncAbout =>
      'Notatki same zgrają się na telefonie, tablecie i komputerze.';

  @override
  String get syncLater =>
      'Subskrypcja pojawi się w jednej z kolejnych aktualizacji.';

  @override
  String get syncOk => 'Rozumiem';

  @override
  String get itemPin => 'Przypnij';

  @override
  String get itemUnpin => 'Odepnij';

  @override
  String get itemPinned => 'Przypięto na górze ekranu głównego';

  @override
  String get itemUnpinned => 'Odpięto';

  @override
  String get homePinned => 'Przypięte';

  @override
  String homePinnedMore(Object count) {
    return 'Jeszcze $count';
  }

  @override
  String get homePinnedLess => 'Zwiń';

  @override
  String get catalogReorderHint =>
      'Przytrzymaj folder i przeciągnij: w tej kolejności foldery stoją też na ekranie głównym.';

  @override
  String linkCreate(Object title) {
    return 'Utwórz notatkę „$title”';
  }

  @override
  String get linkCreateAction => 'Utwórz';

  @override
  String homeMoreLines(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jeszcze $count linii',
      many: 'jeszcze $count linii',
      few: 'jeszcze $count linie',
      one: 'jeszcze $count linia',
    );
    return '$_temp0';
  }

  @override
  String get edgeTitle => 'Pod ręką';

  @override
  String get edgeSwitch => 'Grzbiety przy krawędzi';

  @override
  String get edgeSwitchHint =>
      'Przypięte notatki czekają przy krawędzi ekranu, dotknięcie otwiera je nad każdą aplikacją.';

  @override
  String get edgePlace => 'Gdzie';

  @override
  String get edgeLook => 'Wygląd i miejsce';

  @override
  String get edgeDragHint =>
      'Przeciągnij grzbiety na telefonie w górę lub w dół.';

  @override
  String get edgeLeft => 'Z lewej';

  @override
  String get edgeRight => 'Z prawej';

  @override
  String get edgeHeight => 'Wysokość na ekranie';

  @override
  String get edgeHigher => 'wyżej';

  @override
  String get edgeMiddle => 'pośrodku';

  @override
  String get edgeLower => 'niżej';

  @override
  String get edgeSize => 'Rozmiar';

  @override
  String get edgeThin => 'cienkie';

  @override
  String get edgeNormal => 'zwykłe';

  @override
  String get edgeLarge => 'duże';

  @override
  String get edgeAlpha => 'Widoczność';

  @override
  String get edgeHideVideo => 'Ukrywaj przy filmie na pełnym ekranie';

  @override
  String get edgeHideVideoHint =>
      'Gdy film lub gra są na pełnym ekranie, grzbiety nie przeszkadzają.';

  @override
  String get edgeOff => 'Wyłączone';

  @override
  String get edgeRecent => 'Ostatnie';

  @override
  String get edgeOpenApp => 'Otwórz Stowa';

  @override
  String get edgeStick => 'Przypnij jako naklejkę';

  @override
  String get edgeSpinesSetup => 'Ustaw grzbiety';

  @override
  String get edgeUnstick => 'Zdejmij naklejkę';

  @override
  String get edgeNearby => 'W pobliżu';

  @override
  String get suggestPaste => 'Wklej ze schowka';

  @override
  String get edgeGestures => 'Gesty';

  @override
  String get edgeGestureSwipe => 'Przesuń w dół, by pisać';

  @override
  String get edgeGestureSwipeHint => 'Wiersz otwiera się od razu z klawiaturą.';

  @override
  String get edgeGestureHold => 'Przytrzymaj, by nagrać głosówkę';

  @override
  String get edgeGestureHoldHint =>
      'Nagrywanie trwa też bez palca, dopóki nie dotkniesz Zapisz.';

  @override
  String get edgeGestureDouble =>
      'Dotknij dwa razy, by otworzyć ostatnią notatkę';

  @override
  String get edgeGestureDoubleHint =>
      'Jedno dotknięcie działa wtedy nieco później.';

  @override
  String get edgeVoiceChannel => 'Nagrywanie głosu';

  @override
  String get edgeVoiceNow => 'Trwa nagrywanie głosówki';

  @override
  String get importSummary =>
      'Telegram, Google Keep, zakładki, Obsidian, mymind';

  @override
  String get importKeep => 'Z Google Keep';

  @override
  String get importBookmarks => 'Zakładki przeglądarki';

  @override
  String get importObsidian => 'Z Obsidiana';

  @override
  String get importMymind => 'Z mymind';

  @override
  String get importScreenHint =>
      'Rozpakuj eksport na telefonie i wybierz jego folder, a dla zakładek plik .html.';

  @override
  String get importNotKeep =>
      'W tym folderze nie ma notatek Google Keep: wybierz folder Keep z Google Takeout';

  @override
  String get importNotBookmarks =>
      'To nie plik zakładek: wyeksportuj zakładki z przeglądarki do .html';

  @override
  String get importNotObsidian => 'W tym folderze nie ma notatek .md';

  @override
  String get importNotMymind => 'W tym folderze nie ma cards.csv z mymind';

  @override
  String importFilesNotFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pliku nie znaleziono',
      many: '$count plików nie znaleziono',
      few: '$count plików nie znaleziono',
      one: '$count pliku nie znaleziono',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyPolicy => 'Polityka prywatności';

  @override
  String get settingsHelp => 'Pomoc';

  @override
  String get feedbackRow => 'Zgłoś problem';

  @override
  String get feedbackRowHint => 'Błąd, pomysł lub pytanie prosto stąd';

  @override
  String get supportRow => 'Napisz do wsparcia';

  @override
  String get feedbackKindBug => 'Błąd';

  @override
  String get feedbackKindIdea => 'Pomysł';

  @override
  String get feedbackKindQuestion => 'Pytanie';

  @override
  String get feedbackField => 'Co się stało i co robiłeś tuż przedtem';

  @override
  String get feedbackAttach => 'Dołącz wersję i model telefonu';

  @override
  String get feedbackSend => 'Wyślij';

  @override
  String get feedbackHint =>
      'Zgłoszenie trafi do nas. Zostaw e-mail, jeśli czekasz na odpowiedź.';

  @override
  String get feedbackEmail => 'E-mail do odpowiedzi, jeśli jej chcesz';

  @override
  String get feedbackSentTitle => 'Wysłane, dziękujemy';

  @override
  String feedbackSentReply(String email) {
    return 'Odpowiemy na $email.';
  }

  @override
  String get feedbackSentQuiet =>
      'Nie zostawiłeś e-maila, więc nie odpowiemy, ale przeczytamy.';

  @override
  String get feedbackAgain => 'Napisz kolejne';

  @override
  String get feedbackFailed =>
      'Nie wysłano. Sprawdź internet i naciśnij ponownie.';

  @override
  String get feedbackTooMany =>
      'Za dużo zgłoszeń z tego telefonu na dziś. Spróbuj jutro lub napisz na e-mail z Ustawień.';

  @override
  String get feedbackBadEmail => 'Adres e-mail wygląda na błędny, sprawdź go.';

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
  String get canvasDefaultName => 'Bez tytułu';

  @override
  String get baseDefaultName => 'Bez tytułu';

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
  String get documentNew => 'Kanwa lub baza';

  @override
  String get kindDrawing => 'Rysunek';

  @override
  String get kindsDrawing => 'Rysunki';

  @override
  String get drawingTexts => 'Tekst rysunku';

  @override
  String get drawingTextCopied => 'Skopiowano tekst';

  @override
  String get drawingEditInObsidian => 'Rysunek można edytować w Obsidian';

  @override
  String get drawingUnreadable =>
      'Nie udało się odczytać rysunku, otwórz go w Obsidian';

  @override
  String drawingTextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count napisów',
      few: '$count napisy',
      one: '$count napis',
    );
    return '$_temp0';
  }

  @override
  String get cmdCanvas => 'kanwa';

  @override
  String get cmdBase => 'baza';

  @override
  String get cmdCanvasHint => 'Nowa kanwa o tej nazwie, otworzy się od razu';

  @override
  String get cmdBaseHint =>
      'Nowa baza z notatkami folderu, otworzy się od razu';

  @override
  String get baseSort => 'Sortowanie';

  @override
  String get baseGroup => 'Grupa';

  @override
  String get baseFilter => 'Filtr';

  @override
  String get baseProperties => 'Właściwości';

  @override
  String get baseSearch => 'Szukaj';

  @override
  String get baseSearchHint => 'Szukaj w bazie';

  @override
  String get baseCreate => 'Nowa';

  @override
  String baseShown(int shown, int total) {
    return 'Pokazano $shown z $total';
  }

  @override
  String get baseSortAdd => 'Dodaj sortowanie';

  @override
  String get baseAscending => 'Rosnąco';

  @override
  String get baseDescending => 'Malejąco';

  @override
  String get baseGroupNone => 'Bez grupowania';

  @override
  String get baseFilterAll => 'Wszystkie widoki';

  @override
  String get baseFilterThis => 'Ten widok';

  @override
  String get baseFilterEmpty => 'Brak warunków, widać wszystkie notatki.';

  @override
  String get baseJoinAll => 'Wszystkie warunki';

  @override
  String get baseJoinAny => 'Dowolny z warunków';

  @override
  String get baseJoinNone => 'Żaden z warunków';

  @override
  String get baseFilterAdd => 'Dodaj warunek';

  @override
  String get baseFilterAddGroup => 'Dodaj grupę';

  @override
  String get baseMoveToAll => 'Przenieś do wszystkich widoków';

  @override
  String get baseMoveToThis => 'Przenieś do tego widoku';

  @override
  String get baseExpression => 'Wyrażenie';

  @override
  String get baseValue => 'Wartość';

  @override
  String get baseOpIs => 'jest';

  @override
  String get baseOpIsNot => 'nie jest';

  @override
  String get baseOpContains => 'zawiera';

  @override
  String get baseOpNotContains => 'nie zawiera';

  @override
  String get baseOpStarts => 'zaczyna się od';

  @override
  String get baseOpEnds => 'kończy się na';

  @override
  String get baseOpEmpty => 'jest puste';

  @override
  String get baseOpNotEmpty => 'nie jest puste';

  @override
  String get baseOpGreater => 'większe niż';

  @override
  String get baseOpAtLeast => 'co najmniej';

  @override
  String get baseOpLess => 'mniejsze niż';

  @override
  String get baseOpAtMost => 'co najwyżej';

  @override
  String get baseOpHasTag => 'ma tag';

  @override
  String get baseOpNotHasTag => 'nie ma tagu';

  @override
  String get baseOpInFolder => 'jest w folderze';

  @override
  String get baseOpNotInFolder => 'nie jest w folderze';

  @override
  String get baseOpHasLink => 'linkuje do';

  @override
  String get baseFormulaAdd => 'Dodaj formułę';

  @override
  String get baseFormulaName => 'Nazwa';

  @override
  String baseFormulaError(String what) {
    return 'Nie rozumiem: $what';
  }

  @override
  String get baseFormulaEdit => 'Zmień formułę';

  @override
  String get baseFormulaDelete => 'Usuń formułę';

  @override
  String get baseRename => 'Zmień nazwę';

  @override
  String get baseRemove => 'Usuń';

  @override
  String get baseColumnHide => 'Ukryj kolumnę';

  @override
  String get baseShownProps => 'Pokazane';

  @override
  String get baseOtherProps => 'Inne właściwości';

  @override
  String get baseSummary => 'Podsumowanie';

  @override
  String get baseSummaryNone => 'Bez podsumowania';

  @override
  String get baseSumAverage => 'Średnia';

  @override
  String get baseSumMedian => 'Mediana';

  @override
  String get baseSumMin => 'Minimum';

  @override
  String get baseSumMax => 'Maksimum';

  @override
  String get baseSumSum => 'Suma';

  @override
  String get baseSumRange => 'Rozpiętość';

  @override
  String get baseSumStddev => 'Odchylenie';

  @override
  String get baseSumEarliest => 'Najwcześniejsza';

  @override
  String get baseSumLatest => 'Najpóźniejsza';

  @override
  String get baseSumChecked => 'Zaznaczone';

  @override
  String get baseSumUnchecked => 'Niezaznaczone';

  @override
  String get baseSumEmpty => 'Puste';

  @override
  String get baseSumFilled => 'Wypełnione';

  @override
  String get baseSumUnique => 'Różne';

  @override
  String get baseViewAdd => 'Dodaj widok';

  @override
  String get baseViewLayout => 'Układ';

  @override
  String get baseViewCopy => 'Kopia widoku';

  @override
  String get baseViewDelete => 'Usuń widok';

  @override
  String get baseViewSettings => 'Ustawienia widoku';

  @override
  String get baseLayoutTable => 'Tabela';

  @override
  String get baseLayoutCards => 'Karty';

  @override
  String get baseLayoutList => 'Lista';

  @override
  String get baseLayoutKanban => 'Tablica';

  @override
  String get baseLayoutMap => 'Mapa';

  @override
  String get baseLimit => 'Ile pokazywać';

  @override
  String get baseLimitNone => 'Wszystkie';

  @override
  String get baseImage => 'Obraz z właściwości';

  @override
  String get baseImageNone => 'Bez obrazu';

  @override
  String get baseCardSize => 'Rozmiar karty';

  @override
  String get baseImageRatio => 'Proporcje obrazu';

  @override
  String get baseImageFitCover => 'Przytnij do ramki';

  @override
  String get baseImageFitContain => 'W całości';

  @override
  String get baseKanbanNeedsGroup =>
      'Wybierz w „Grupie” właściwość dla kolumn.';

  @override
  String get baseUntitled => 'Bez tytułu';

  @override
  String get baseColExt => 'Typ pliku';

  @override
  String get baseSectionNotes => 'Właściwości notatek';

  @override
  String get baseSectionFile => 'Plik';

  @override
  String get folderCreateInside => 'Utwórz w środku';

  @override
  String get folderTileFolder => 'Folder';

  @override
  String get folderTileCanvas => 'Płótno';

  @override
  String get folderTileBase => 'Bazę';

  @override
  String get folderEdit => 'Nazwa i wygląd';

  @override
  String get startStow => 'Napisz cokolwiek i stuknij „Wrzuć”.';

  @override
  String get startSearch =>
      'Ta sama linia szuka: wpisz słowo ze swojej notatki.';

  @override
  String get startRemind => 'Godzina w tekście to już przypomnienie.';

  @override
  String get startFolder =>
      'Znak @ wkłada notatkę do folderu, nowego lub istniejącego.';

  @override
  String get startTag => 'Znak # dodaje tag, po którym łatwo znaleźć notatkę.';

  @override
  String get startCommands =>
      'Znak / otwiera polecenia: lista, zadanie, płótno.';

  @override
  String get startTry => 'Spróbuj';

  @override
  String get startSkip => 'Pomiń';

  @override
  String get startRemindExample => 'Zadzwonić do mamy jutro o 10';

  @override
  String get startFolderExample => '@Zakupy ';

  @override
  String get startTagExample => '#pomysł ';

  @override
  String get lineExplainTag => 'Wpisz słowo: #pomysł, #praca';

  @override
  String get lineExplainFolder =>
      'Wpisz nazwę: jeśli jest, wybiorę, jeśli nie, utworzę';

  @override
  String get tipNoteBar =>
      'Na dole: przypomnij, tag, inny folder i udostępnij.';

  @override
  String get tipLongPress =>
      'Przytrzymaj notatkę lub folder, aby zaznaczyć kilka i usunąć je naraz.';

  @override
  String get tipCatalog =>
      'Przytrzymaj folder i przeciągnij, aby zmienić kolejność.';

  @override
  String get tipFolderMenu =>
      'Trzy kropki u góry: folder w środku, płótno, baza, nazwa i kolor.';

  @override
  String get tipSort =>
      '„Uporządkuj” pokazuje notatki po jednej, a ty wkładasz każdą do folderu.';

  @override
  String get tipCanvas => 'Stuknij dwa razy w puste miejsce, aby dodać kartę.';

  @override
  String get tipBase =>
      'Ikony u góry: sortowanie, grupa, filtr, kolumny, szukanie.';

  @override
  String get tipAiKey =>
      'Klucz bierze się od dostawcy AI, na openrouter.ai są darmowe modele.';

  @override
  String get tipEdge =>
      'Grzbiety to cienkie zakładki przy krawędzi ekranu, ciągnij je do środka.';

  @override
  String get tipClose => 'Rozumiem';

  @override
  String get hintsToggle => 'Podpowiedzi';

  @override
  String get hintsRestart => 'Zacznij wprowadzenie od nowa';

  @override
  String get hintsRestarted => 'Wprowadzenie zacznie się na ekranie głównym';

  @override
  String get attachmentsSection => 'Załączniki';

  @override
  String get attachmentsShared => 'We wspólnym folderze';

  @override
  String get attachmentsNear => 'Obok notatki';

  @override
  String get attachmentsSub => 'W podfolderze obok notatki';

  @override
  String get attachmentsRoot => 'W katalogu głównym';

  @override
  String get attachmentsHint =>
      'Dotyczy nowych zdjęć i plików, stare zostają na miejscu.';

  @override
  String get attachmentsWithObsidian => 'To samo ustawienie co w Obsidian';

  @override
  String get attachmentsNameLabel => 'Nazwa folderu';

  @override
  String get attachmentsNameBad =>
      'Ta nazwa nie zadziała: bez kropki na początku i bez „..”.';

  @override
  String get attachmentsObsidianBroken =>
      'Nie da się odczytać ustawień Obsidian, wybór nie został zapisany.';

  @override
  String get codeCopy => 'Kopiuj kod';

  @override
  String get codeCopied => 'Skopiowano';

  @override
  String codeShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaż wszystko · $count wiersza',
      many: 'Pokaż wszystko · $count wierszy',
      few: 'Pokaż wszystko · $count wiersze',
      one: 'Pokaż wszystko · $count wiersz',
    );
    return '$_temp0';
  }

  @override
  String get codeCollapse => 'Zwiń';

  @override
  String get mdMath => 'Wzór';

  @override
  String get mdMathNext => 'Następne pole wzoru';

  @override
  String get enterKeyTitle => 'Klawisz Enter';

  @override
  String get enterNewLine => 'Nowy wiersz';

  @override
  String get enterStow => 'Zapisz notatkę';

  @override
  String get enterHint =>
      'W polu wpisywania na cały ekran Enter zawsze zaczyna nowy wiersz.';

  @override
  String get noticePin => 'Przypnij w powiadomieniach';

  @override
  String get noticeUnpin => 'Usuń z powiadomień';

  @override
  String get noticePinned => 'Notatka przypięta w powiadomieniach';

  @override
  String get noticeUnpinned => 'Notatka usunięta z powiadomień';

  @override
  String get noticeChannel => 'Przypięte notatki';

  @override
  String get noticeRemove => 'Usuń';

  @override
  String get noticeHiddenTitle => 'Przypięta notatka';

  @override
  String get syncOff => 'Wyłączona';

  @override
  String get syncIntro =>
      'Notatki są takie same na telefonie i na stronie, a szyfrowane jeszcze przed wysłaniem.';

  @override
  String get syncEmail => 'E-mail';

  @override
  String get syncGetCode => 'Wyślij kod';

  @override
  String syncCodeSent(String email) {
    return 'Kod wysłany na $email';
  }

  @override
  String get syncCode => 'Kod z e-maila';

  @override
  String get syncSignIn => 'Zaloguj';

  @override
  String syncResendIn(int seconds) {
    return 'Wyślij ponownie za $seconds s';
  }

  @override
  String get syncResend => 'Wyślij kod ponownie';

  @override
  String get syncOtherEmail => 'Inny e-mail';

  @override
  String get syncWrongCode => 'Kod jest błędny lub wygasł';

  @override
  String get syncMailFailed =>
      'E-mail nie wyszedł. Sprawdź internet i spróbuj ponownie';

  @override
  String get syncNoServer => 'Brak połączenia z serwerem';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncRunning => 'Synchronizacja…';

  @override
  String syncLast(String time) {
    return 'Zsynchronizowano o $time';
  }

  @override
  String get syncInactive => 'Synchronizacja nie jest włączona dla tego konta';

  @override
  String get syncMassDelete =>
      'Zniknęło naraz wiele plików, więc nie usunięto ich na innych urządzeniach';

  @override
  String get syncVaultUnreadable => 'Nie udało się odczytać folderu skarbca';

  @override
  String get syncOffline =>
      'Serwer jest niedostępny. Synchronizacja wznowi się sama';

  @override
  String get syncOtherVault => 'Synchronizowany jest inny skarbiec';

  @override
  String get syncNoVault => 'Najpierw wybierz folder skarbca';

  @override
  String get syncSignOut => 'Wyloguj';

  @override
  String get syncSignOutHint => 'Notatki zostaną na tym urządzeniu.';

  @override
  String get syncStepFolder => 'Folder';

  @override
  String get syncStepReceive => 'Odbiór';

  @override
  String get syncStepSend => 'Wysyłka';

  @override
  String get syncStepPlace => 'Notatki';

  @override
  String get syncDoingFolder => 'Sprawdzam folder';

  @override
  String get syncDoingReceive => 'Pobieram z serwera';

  @override
  String get syncDoingSend => 'Porównuję i wysyłam';

  @override
  String get syncDoingPlace => 'Układam notatki';

  @override
  String syncOf(String done, String total) {
    return '$done z $total';
  }

  @override
  String syncOfMb(String done, String total) {
    return '$done z $total MB';
  }

  @override
  String syncOfGb(String done, String total) {
    return '$done z $total GB';
  }

  @override
  String syncPassReceived(int count) {
    return 'Odebrano: $count';
  }

  @override
  String syncPassSent(int count) {
    return 'Wysłano: $count';
  }

  @override
  String syncPassBoth(int received, int sent) {
    return 'Odebrano: $received, wysłano: $sent';
  }

  @override
  String get wsSections => 'Sekcje';

  @override
  String get wsHome => 'Start';

  @override
  String get wsFind => 'Znajdź lub zapisz';

  @override
  String get wsSplitRight => 'Podziel w prawo';

  @override
  String get wsSplitDown => 'Podziel w dół';

  @override
  String get wsCloseTab => 'Zamknij kartę';

  @override
  String get wsLeftDock => 'Lewy panel';

  @override
  String get wsRightDock => 'Prawy panel';

  @override
  String get wsYearAgo => 'Rok temu';

  @override
  String get wsKeys => 'Skróty klawiszowe';

  @override
  String get wsTheme => 'Zmień motyw';

  @override
  String get wsInBrowser => 'W tej przeglądarce';

  @override
  String get wsSynced => 'Zsynchronizowano';

  @override
  String get wsSyncOff => 'Synchronizacja wyłączona';

  @override
  String get wsGroupNav => 'Wyszukiwanie i nawigacja';

  @override
  String get wsGroupNotes => 'Notatki i foldery';

  @override
  String get wsGroupTabs => 'Karty i okna';

  @override
  String get wsGroupDocks => 'Panele i układy';

  @override
  String get wsCmdPalette => 'Wszystkie polecenia';

  @override
  String get wsCmdSwitch => 'Otwórz notatkę po tytule';

  @override
  String get wsCmdHome => 'Na start';

  @override
  String get wsCmdNew => 'Nowa notatka';

  @override
  String get wsCmdTrash => 'Do kosza';

  @override
  String get wsCmdPin => 'Przypnij notatkę';

  @override
  String get wsCmdMove => 'Przenieś do folderu';

  @override
  String get wsCmdEdit => 'Edycja i podgląd notatki';

  @override
  String get wsCmdReopen => 'Przywróć zamkniętą kartę';

  @override
  String get wsCmdNext => 'Następna karta';

  @override
  String get wsCmdPrev => 'Poprzednia karta';

  @override
  String get wsCmdNextPane => 'Następne okno';

  @override
  String get wsCmdPrevPane => 'Poprzednie okno';

  @override
  String get wsCmdClosePane => 'Zamknij okno';

  @override
  String get wsCmdTheme => 'Jasny lub ciemny motyw';

  @override
  String get wsThen => 'potem';

  @override
  String get wsKeysHint =>
      'Pojedynczy klawisz bez Ctrl i Alt działa poza polem tekstowym, a klawisze liczą się według miejsca na klawiaturze, w każdym układzie.';

  @override
  String get wsKeysResetAll => 'Przywróć wszystko';

  @override
  String get wsKeysAdd => 'Dodaj skrót';

  @override
  String get wsKeysPress => 'Naciśnij skrót · Esc anuluje';

  @override
  String wsKeysTaken(String name) {
    return 'Skrót zdjęty z „$name”';
  }

  @override
  String get wsKeysBrowser => 'Ten skrót przeglądarka zostawia sobie';

  @override
  String get wsKeysReset => 'Przywróć';

  @override
  String get wsKeysRemove => 'Usuń';

  @override
  String get wsChanged => 'zmieniono';

  @override
  String get wsPaletteHint => 'Polecenie lub tytuł notatki';

  @override
  String get wsOpenNoteFirst => 'Najpierw otwórz notatkę';

  @override
  String get wsAddPanel => 'Panel';

  @override
  String get wsToRight => 'Do prawego panelu';

  @override
  String get wsToLeft => 'Do lewego panelu';

  @override
  String get wsHidePanel => 'Usuń panel';

  @override
  String get wsPanelEmpty => 'Na razie pusto';

  @override
  String get canvasDropHint => 'Upuść — pliki trafią na płótno';

  @override
  String get tabBusyTitle => 'Stowa jest już otwarta w innej karcie';

  @override
  String get tabBusyHint =>
      'Dwie karty naraz uszkodziłyby notatki, dlatego działa tylko jedna.';

  @override
  String get tabBusyOpenHere => 'Otwórz tutaj';

  @override
  String get tabBusyWaiting => 'Tamta karta zamyka notatki…';

  @override
  String backupMergeAsk(String date) {
    return 'Dodać notatki z kopii z $date? Obecne zostaną, a pliki o tej samej nazwie zostaną zastąpione.';
  }

  @override
  String get backupAdd => 'Dodaj';

  @override
  String get copyNudgeFirst =>
      'Notatki są tylko w tej przeglądarce: zapisz kopię, żeby ich nie stracić.';

  @override
  String get copyNudgeStale => 'Kopia notatek jest nieaktualna: zapisz nową.';

  @override
  String get copyNudgeLater => 'Później';

  @override
  String get storageWeak =>
      'Przeglądarka nie dała trwałego magazynu: notatki mogą zniknąć po zamknięciu karty.';

  @override
  String get vaultBrowserHint =>
      'Notatki są w pamięci tej przeglądarki i nie widać ich jako plików na dysku.';

  @override
  String vaultBuildingFiles(int done, int total) {
    return 'Sprawdzam pliki: $done z $total';
  }

  @override
  String vaultBuildingExtras(int done, int total) {
    return 'Kończę indeks: $done z $total';
  }

  @override
  String get wsEmptyTitle => 'Tu będą twoje notatki';

  @override
  String get wsEmptyBody =>
      'Wrzuć do paska na dole myśl, link albo plik, a Stowa sama rozłoży je po folderach.';

  @override
  String get wsEmptyWrite => 'Zapisz pierwszą notatkę';

  @override
  String get wsEmptyFolder => 'Załóż folder';

  @override
  String get wsEmptyRestore => 'Przywróć z kopii';

  @override
  String get itemPropFolder => 'Folder';

  @override
  String get itemPropTags => 'Tagi';

  @override
  String get itemPropRemind => 'Przypomnij';

  @override
  String get itemPropPlace => 'Miejsce';

  @override
  String get itemPropCreated => 'Utworzona';

  @override
  String get itemPropTaken => 'Zrobione';

  @override
  String get itemPropLinks => 'Powiązania';

  @override
  String get itemWriteMore => 'Dopisz tekst…';

  @override
  String get graphLoading => 'Układam powiązania…';

  @override
  String folderSubAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folderu',
      many: '$count folderów',
      few: '$count foldery',
      one: '$count folder',
    );
    return 'Wszystkie $_temp0';
  }

  @override
  String get folderSubLess => 'Zwiń';

  @override
  String get itemPlaceAdd => 'Dodaj miejsce';

  @override
  String get itemPlaceAddShort => 'Miejsce';

  @override
  String get itemPlaceTitle => 'Miejsce notatki';

  @override
  String get itemPlaceShowMap => 'Pokaż na mapie';

  @override
  String get itemPlacePickMap => 'Wybierz na mapie';

  @override
  String get itemPlaceRemove => 'Usuń miejsce';

  @override
  String get itemPlaceRemoved => 'Miejsce usunięte';

  @override
  String get itemPlaceSetHere => 'Postaw tutaj';

  @override
  String get itemPlaceMapHint => 'Przesuń mapę, pinezka zaznaczy miejsce';

  @override
  String get placesNoFixBrowser =>
      'Nie udało się ustalić, gdzie jesteś. Sprawdź, czy przeglądarka pozwala Stowa na lokalizację.';

  @override
  String get rulesTab => 'Reguły';

  @override
  String get tagsIntro =>
      'Etykieta ponad folderami: wpisz #słowo w linii, a notatki z nim znajdziesz w każdym folderze.';

  @override
  String get rulesIntro =>
      'Reguła sama porządkuje nowe notatki: widzi tag, stronę lub słowo i odkłada notatkę do folderu albo dodaje tag.';

  @override
  String get rulesWhenWorks =>
      'Reguły działają na nowych notatkach i nie ruszają tego, co odłożyłeś sam.';

  @override
  String get rulesEmpty =>
      'Nie ma jeszcze reguł: zacznij od przykładu poniżej.';

  @override
  String get rulesExamples => 'Przykłady';

  @override
  String ruleWhenTag(String tag) {
    return 'Ma tag #$tag';
  }

  @override
  String ruleWhenSite(String site) {
    return 'Link ze strony $site';
  }

  @override
  String ruleWhenWord(String word) {
    return 'W tekście jest „$word”';
  }

  @override
  String ruleWhenKind(String kind) {
    return 'Rodzaj notatki: $kind';
  }

  @override
  String ruleWhenPage(String page) {
    return 'Strona: $page';
  }

  @override
  String ruleWhenPriceAbove(String value) {
    return 'Cena powyżej $value';
  }

  @override
  String ruleWhenPriceBelow(String value) {
    return 'Cena poniżej $value';
  }

  @override
  String ruleDoFolder(String folder) {
    return 'do folderu „$folder”';
  }

  @override
  String ruleDoTag(String tag) {
    return 'dodaj tag #$tag';
  }

  @override
  String ruleDoRemind(String when) {
    return 'przypomnij $when';
  }

  @override
  String get ruleCondTag => 'Ma tag';

  @override
  String get ruleCondTagHint => 'Dodałeś #tag podczas pisania';

  @override
  String get ruleCondSite => 'Link ze strony';

  @override
  String get ruleCondSiteHint => 'Na przykład filmy z youtube.com';

  @override
  String get ruleCondWord => 'Słowo w tekście';

  @override
  String get ruleCondWordHint => 'Na przykład „kupić” albo „przepis”';

  @override
  String get ruleCondKind => 'Rodzaj notatki';

  @override
  String get ruleCondKindHint => 'Zdjęcie, wideo, głosówka, plik lub link';

  @override
  String get ruleCondPage => 'Typ strony';

  @override
  String get ruleCondPageHint =>
      'Link do przepisu, produktu, wydarzenia lub filmu';

  @override
  String get ruleCondPriceAbove => 'Cena powyżej';

  @override
  String get ruleCondPriceAboveHint => 'W notatce jest wyższa kwota';

  @override
  String get ruleCondPriceBelow => 'Cena poniżej';

  @override
  String get ruleCondPriceBelowHint => 'W notatce jest niższa kwota';

  @override
  String get ruleActFolder => 'Odłóż do folderu';

  @override
  String get ruleActFolderHint => 'Notatka od razu trafi do tego folderu';

  @override
  String get ruleActTag => 'Dodaj tag';

  @override
  String get ruleActTagHint => 'Notatka dostanie tag';

  @override
  String get ruleActRemind => 'Przypomnij wcześniej';

  @override
  String get ruleActRemindHint => 'Tylko wydarzenia: przed początkiem';

  @override
  String get ruleStepWhen => 'Kiedy';

  @override
  String get ruleStepDo => 'Co zrobić';

  @override
  String get ruleFolderPick => 'Wybierz folder';

  @override
  String get ruleSaveButton => 'Zapisz regułę';

  @override
  String get ruleValueTagHint => 'na przykład praca';

  @override
  String get ruleValueWordHint => 'na przykład kupić';

  @override
  String get ruleValueSiteHint => 'na przykład youtube.com';

  @override
  String get ruleExampleVideoTag => 'wideo';

  @override
  String get ruleExampleBuyWord => 'kupić';

  @override
  String get ruleExampleShoppingTag => 'zakupy';

  @override
  String get tagFolderRow => 'Odkładaj do folderu';

  @override
  String get tagFolderNone => 'Nie odkładaj';

  @override
  String get tagFolderHint =>
      'To reguła: zobaczysz ją i wyłączysz w karcie „Reguły”.';

  @override
  String get tagPinHint => 'Tag pojawi się w rzędzie na górze strony głównej';

  @override
  String numberPadRange(String min, String max) {
    return 'Od $min do $max';
  }

  @override
  String get numberPadOpen => 'Wpisz liczbę';

  @override
  String tagShowNotes(String tag) {
    return 'Notatki z #$tag';
  }

  @override
  String get panelHint =>
      'Notatki i wyszukiwanie idą przez otwartą kartę Stowa.';

  @override
  String get panelEmpty =>
      'Zapisz myśl albo szukaj notatki: linia robi jedno i drugie.';

  @override
  String get panelLocked => 'Wyszukiwanie blokuje kod wejścia, pisać można.';

  @override
  String get panelOpened => 'Otwarto w karcie Stowa';

  @override
  String get panelSaved => 'Zapisane przed chwilą';

  @override
  String get panelWaiting => 'Czekam na kartę Stowa…';

  @override
  String get accountSignIn => 'Zaloguj się';

  @override
  String get accountSignInHint => 'Jeśli dostałeś subskrypcję';

  @override
  String get accountTitle => 'Konto';

  @override
  String get signInTitle => 'Logowanie';

  @override
  String get signInIntro =>
      'Wyślemy kod e-mailem. Hasło nie jest potrzebne, a konto powstanie samo przy pierwszym logowaniu.';

  @override
  String get accountDelete => 'Usuń konto';

  @override
  String accountDeleteAsk(String email) {
    return 'Usunąć konto $email?';
  }

  @override
  String get accountDeleteHint =>
      'Notatki na tym urządzeniu zostaną. Z serwera znikną ich kopie i subskrypcja.';

  @override
  String get accountDeleteStorePlay =>
      'Subskrypcja Google Play sama się nie zatrzyma: anuluj ją w Google Play.';

  @override
  String get accountDeleteStoreApple =>
      'Subskrypcja App Store sama się nie zatrzyma: anuluj ją w ustawieniach Apple ID.';

  @override
  String get accountDeleteStoreAny =>
      'Subskrypcja Google Play lub App Store sama się nie zatrzyma: anuluj ją w sklepie.';

  @override
  String get accountDeleteLive =>
      'Najpierw anuluj odnawianie subskrypcji, inaczej płatności będą dalej pobierane.';

  @override
  String get accountDeleted => 'Konto usunięte';

  @override
  String get subBuy => 'Kup subskrypcję';

  @override
  String get subBuyHint => 'Synchronizacja, chmura na pliki i historia wersji';

  @override
  String subActiveUntil(String date) {
    return 'Stowa Sync do $date';
  }

  @override
  String get paywallLead =>
      'Notatki i pliki na wszystkich twoich urządzeniach. Na jednym urządzeniu Stowa zostaje darmowa.';

  @override
  String get featureSync => 'Synchronizacja z szyfrowaniem';

  @override
  String get featureSyncHint =>
      'Telefon, strona i komputer widzą to samo. Wszystko szyfruje twoje urządzenie, a z własnym hasłem szyfrowania nikt poza tobą nie przeczyta notatek.';

  @override
  String get featureFiles => 'Chmura na pliki';

  @override
  String get featureFilesHint =>
      'Zdjęcia, filmy i PDF-y docierają na wszystkie urządzenia.';

  @override
  String get featurePanel => 'Panel boczny w przeglądarce';

  @override
  String get featurePanelHint => 'Zapisuj i szukaj, nie wychodząc ze strony.';

  @override
  String get featureHistory => 'Historia wersji';

  @override
  String get featureHistoryHint =>
      'Zmiany ze wszystkich urządzeń są na serwerze: przez miesiąc wszystkie, potem do roku ostatnia z każdego dnia. Widać, co się zmieniło, i można przywrócić każdą wersję oraz usunięte pliki.';

  @override
  String get featureLinks => 'Notatki i foldery przez link';

  @override
  String get featureLinksHint =>
      'Pokaż notatkę lub folder komu chcesz, Stowa nie jest do tego potrzebna.';

  @override
  String get soon => 'Wkrótce';

  @override
  String get planMonth => 'Miesiąc';

  @override
  String get planQuarter => '3 miesiące';

  @override
  String get planYear => 'Rok';

  @override
  String planPerMonth(String price) {
    return '$price miesięcznie';
  }

  @override
  String planSave(int percent) {
    return 'Oszczędzasz $percent%';
  }

  @override
  String get paywallContinue => 'Dalej';

  @override
  String get paywallWaiting => 'Czekamy na płatność';

  @override
  String get paywallWaitingHint =>
      'Strona płatności otworzyła się w przeglądarce. Gdy tylko płatność przejdzie, subskrypcja włączy się sama.';

  @override
  String get paywallOpenAgain => 'Otwórz płatność ponownie';

  @override
  String get paywallDone => 'Stowa Sync włączona';

  @override
  String paywallDoneUntil(String date) {
    return 'Do $date. Synchronizacja już ruszyła.';
  }

  @override
  String get paywallDoneButton => 'Gotowe';

  @override
  String get paywallFailed => 'Płatność nie przeszła. Spróbuj ponownie.';

  @override
  String get paywallUnavailable =>
      'Płatność jest teraz niedostępna. Sprawdź internet i spróbuj później.';

  @override
  String get paywallOwned =>
      'Ten zakup należy do innego konta Stowa. Zaloguj się na nie, aby korzystać z subskrypcji.';

  @override
  String get paywallRestore => 'Przywróć zakup';

  @override
  String get paywallRestoreNothing => 'Brak zakupów do przywrócenia';

  @override
  String get paywallTerms => 'Warunki';

  @override
  String get paywallPrivacy => 'Prywatność';

  @override
  String get paywallRenewDirect =>
      'Subskrypcja odnawia się sama na koniec okresu. Odnawianie możesz anulować w każdej chwili w ustawieniach Stowa, a dostęp zostanie do końca opłaconego okresu.';

  @override
  String get paywallRenewPlay =>
      'Subskrypcja odnawia się sama na koniec okresu, opłata idzie przez Google Play. Anulować możesz w każdej chwili w Google Play, w sekcji „Płatności i subskrypcje”.';

  @override
  String get paywallRenewApple =>
      'Opłata zostanie pobrana z Apple ID po potwierdzeniu zakupu. Subskrypcja odnawia się automatycznie, jeśli nie wyłączysz odnawiania co najmniej 24 godziny przed końcem okresu. Zarządzasz nią w ustawieniach Apple ID.';

  @override
  String get subTitle => 'Subskrypcja';

  @override
  String get subPlan => 'Plan';

  @override
  String get subUntil => 'Ważna do';

  @override
  String subRenewOn(String date) {
    return 'Odnowi się $date';
  }

  @override
  String subRenewOff(String date) {
    return 'Odnawianie anulowane, dostęp do $date';
  }

  @override
  String get subSourceGrant => 'Przyznana przez zespół Stowa';

  @override
  String get subSourceCard => 'Opłacona kartą';

  @override
  String get subSourcePlay => 'Google Play';

  @override
  String get subSourceApple => 'App Store';

  @override
  String get subTest => 'Zakup testowy';

  @override
  String get subCancel => 'Anuluj odnawianie';

  @override
  String subCancelAsk(String date) {
    return 'Anulować odnawianie? Stowa Sync będzie działać do $date.';
  }

  @override
  String get subKeep => 'Zostaw';

  @override
  String get subCancelled => 'Odnawianie anulowane';

  @override
  String get subManagePlay => 'Zarządzaj w Google Play';

  @override
  String get subManageApple => 'Zarządzaj w App Store';

  @override
  String get syncOffer => 'Synchronizacja należy do Stowa Sync';

  @override
  String get syncOfferHint =>
      'Kup subskrypcję, a notatki będą takie same na wszystkich urządzeniach.';

  @override
  String get syncHaveSub => 'Masz już subskrypcję? Zaloguj się';

  @override
  String get panelSubLocked => 'Panel boczny należy do Stowa Sync';

  @override
  String get panelSubLockedHint => 'Kup subskrypcję, a panel się otworzy.';

  @override
  String get panelSubOpen => 'Kup Stowa Sync';

  @override
  String get syncPasswordAsk =>
      'Notatki są zamknięte twoim hasłem szyfrowania. Wpisz je, aby otworzyć je na tym urządzeniu.';

  @override
  String get syncPassword => 'Hasło szyfrowania';

  @override
  String get syncUnlock => 'Otwórz';

  @override
  String get syncPasswordWrong => 'Hasło nie pasuje';

  @override
  String get syncOwnPassword => 'Własne hasło szyfrowania';

  @override
  String get syncOwnPasswordOn => 'Włączone: notatki możesz czytać tylko ty';

  @override
  String get syncOwnPasswordOff =>
      'Wyłączone: na nowym urządzeniu wystarczy logowanie';

  @override
  String get syncOwnPasswordIntro =>
      'Klucz do notatek zostanie zamknięty twoim hasłem, a nasza kopia klucza zostanie usunięta. Nikt poza tobą nie przeczyta notatek, nawet my.';

  @override
  String get syncOwnPasswordWarn =>
      'Jeśli zapomnisz hasła, kopii na serwerze nie da się otworzyć. Notatki na twoich urządzeniach zostaną.';

  @override
  String get syncPasswordRepeat => 'Powtórz hasło';

  @override
  String get syncPasswordShort => 'Co najmniej 8 znaków';

  @override
  String get syncPasswordMismatch => 'Hasła się różnią';

  @override
  String get syncPasswordTurnOn => 'Włącz';

  @override
  String get syncPasswordChange => 'Zmień hasło';

  @override
  String get syncPasswordTurnOff => 'Wyłącz własne hasło';

  @override
  String get syncPasswordOffAsk =>
      'Wyłączyć własne hasło? Znów będziemy przechowywać kopię klucza, a na nowym urządzeniu wystarczy logowanie.';

  @override
  String get syncPasswordDone => 'Własne hasło włączone';

  @override
  String get syncPasswordOffDone => 'Własne hasło wyłączone';

  @override
  String get photoDownload => 'Pobierz';

  @override
  String get photoSaveAs => 'Zapisz jako…';

  @override
  String get photoPrevious => 'Poprzednie zdjęcie';

  @override
  String get photoNext => 'Następne zdjęcie';

  @override
  String get photoFileFailed => 'Nie udało się zapisać zdjęcia';

  @override
  String get canvasSnap => 'Przyciąganie do siatki';

  @override
  String get canvasSnapAlt => 'Przyciąganie do siatki. Z Alt — swobodnie';

  @override
  String get pdfPages => 'Strony';

  @override
  String get pdfZoomIn => 'Powiększ';

  @override
  String get pdfZoomOut => 'Pomniejsz';

  @override
  String pdfPageOf(Object count) {
    return 'z $count';
  }

  @override
  String get pdfPage => 'Strona';

  @override
  String get pdfFullScreen => 'Pełny ekran';

  @override
  String get pdfOpenApp => 'Otwórz w aplikacji';

  @override
  String get pdfOpenBrowser => 'Otwórz w przeglądarce';

  @override
  String get pdfFailed => 'Nie udało się otworzyć PDF';

  @override
  String get historyLocalOnly => 'Tylko na tym urządzeniu';

  @override
  String historyEdits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany',
      many: '$count zmian',
      few: '$count zmiany',
      one: '$count zmiana',
    );
    return '$_temp0';
  }

  @override
  String get historyChanges => 'Zmiany';

  @override
  String get historyChangesHint =>
      'Przekreślone usunęła ta zmiana, podświetlone dodała';

  @override
  String get historyCopy => 'Kopiuj tekst';

  @override
  String get historyCopied => 'Skopiowano tekst wersji';

  @override
  String get historyOffline =>
      'Brak połączenia z serwerem: widać tylko kopie z tego urządzenia';

  @override
  String get historyPromoTitle => 'Każda zmiana z każdego urządzenia';

  @override
  String get historyPromoHint =>
      'Ze Stowa Sync historia jest na serwerze, a usunięte da się przywrócić.';

  @override
  String get historyEarlier => 'Pokaż wcześniejsze';

  @override
  String historyMoved(String path) {
    return 'Wtedy w: $path';
  }

  @override
  String get historyCloudHint =>
      'Zmiany ze wszystkich urządzeń są na serwerze: przez miesiąc wszystkie, potem do roku ostatnia z każdego dnia.';

  @override
  String get historyLoadFailed => 'Nie udało się wczytać wersji';

  @override
  String get historySessionOpen => 'Pokaż zmiany';

  @override
  String get historySessionClose => 'Ukryj zmiany';

  @override
  String get trashCloudTitle => 'W chmurze';

  @override
  String get trashCloudHint =>
      'Usunięte na dowolnym urządzeniu i wyczyszczone z kosza jest przechowywane rok. Wraca na swoje miejsce.';

  @override
  String trashCloudDeleted(String date) {
    return 'Usunięto $date';
  }

  @override
  String trashCloudAttachments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count załącznika',
      many: '$count załączników',
      few: '$count załączniki',
      one: '$count załącznik',
    );
    return '$_temp0';
  }

  @override
  String trashCloudPurgeAsk(String name) {
    return 'Usunąć „$name” na zawsze? Plik i cała jego historia znikną z serwera i nie da się ich przywrócić.';
  }

  @override
  String get trashCloudPurge => 'Usuń na zawsze';

  @override
  String get trashCloudPurged => 'Usunięto na zawsze';

  @override
  String get trashCloudFailed => 'Nie udało się: serwer nie odpowiedział';

  @override
  String get trashCloudOffline =>
      'Brak połączenia z serwerem: usuniętych plików w chmurze teraz nie widać';

  @override
  String get syncLogTitle => 'Dziennik zmian';

  @override
  String get syncLogValue => 'Co, kiedy i skąd się zmieniło';

  @override
  String get syncLogHint =>
      'Zmiany ze wszystkich urządzeń. Dotknij, by otworzyć historię notatki.';

  @override
  String get syncLogDeleted => 'usunięto';

  @override
  String get syncLogEmpty => 'Na razie brak zmian';

  @override
  String get syncLogGone => 'Pliku już nie ma: usunięte wraca z kosza';

  @override
  String syncCopyUntil(String date) {
    return 'Kopia w chmurze jest przechowywana do $date. Potem serwer usunie ją razem z historią wersji, a na urządzeniach wszystko zostanie. Odnów subskrypcję, a kopia zostanie.';
  }

  @override
  String subCopyUntil(String date) {
    return 'Kopia w chmurze jest do $date. Odnów, żeby jej nie usunięto.';
  }

  @override
  String get syncCopyWarnTitle => 'Kopia w chmurze wkrótce zostanie usunięta';

  @override
  String syncCopyWarnBody(String date) {
    return '$date serwer usunie kopię Stowa Sync i historię wersji. Na urządzeniach wszystko zostanie. Odnów subskrypcję, aby je zachować.';
  }

  @override
  String get subOwnedTitle => 'Subskrypcja już kupiona';

  @override
  String subOwnedGrant(String date) {
    return 'Przyznana przez zespół Stowa, do $date';
  }

  @override
  String aiKeyProvider(String name) {
    return 'Dostawca: $name';
  }

  @override
  String get aiProviderCustom => 'Własny adres';

  @override
  String get aiProviderCustomHint => 'Dowolne API zgodne z OpenAI';

  @override
  String get aiSpeechUnavailable => 'Ten dostawca jej nie ma';

  @override
  String get folderLooksHint =>
      'Dotknij folderu, aby zmienić jego nazwę, kolor, kształt i ikonę.';

  @override
  String get aiStatePaused => 'Wstrzymany';

  @override
  String get aiDisabledHint =>
      'Klucz zostaje zapisany, notatki są układane bez AI.';

  @override
  String get aiPauseReasonPayment => 'Na kluczu skończyły się środki';

  @override
  String get aiPauseReasonAuth => 'Dostawca odrzucił klucz';

  @override
  String get aiPauseAdvicePayment => 'Doładuj konto u dostawcy i ponów.';

  @override
  String get aiPauseAdviceAuth => 'Sprawdź klucz albo wklej nowy.';

  @override
  String get aiPauseRetry => 'Ponów';

  @override
  String get aiPauseChangeKey => 'Zmień klucz';

  @override
  String get placeSettingHintBrowser =>
      'Miejsce widać w notatce i na mapie, na zewnątrz idzie tylko zapytanie o nazwę ulicy.';

  @override
  String get crashSettingHintBrowser =>
      'Twórca dostaje błąd i nazwę przeglądarki, bez notatek i nazw plików.';

  @override
  String importReading(int done, int total) {
    return 'Czytam eksport: $done z $total';
  }

  @override
  String get importReadFailed =>
      'Nie udało się odczytać eksportu: w przeglądarce brakuje miejsca.';

  @override
  String get importScreenHintBrowser =>
      'Rozpakuj eksport na komputerze i wybierz jego folder, a dla zakładek plik .html.';

  @override
  String get shareByLink => 'Przez link';

  @override
  String get shareLinkNoteHint =>
      'Notatkę zobaczy każdy, kto ma link, a zmiany pojawią się tam same.';

  @override
  String get shareLinkFolderHint =>
      'Folder zobaczy każdy, kto ma link, a nowe notatki pojawią się w nim same.';

  @override
  String get shareLinkCreating => 'Tworzę link…';

  @override
  String get shareLinkCopy => 'Kopiuj';

  @override
  String get shareLinkSend => 'Wyślij';

  @override
  String get shareLinkCopied => 'Link skopiowany';

  @override
  String get shareLinkRemove => 'Usuń link';

  @override
  String get shareLinkRemoved => 'Link usunięty';

  @override
  String shareLinkViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Otwarto $count razy',
      many: 'Otwarto $count razy',
      few: 'Otwarto $count razy',
      one: 'Otwarto 1 raz',
      zero: 'Jeszcze nie otwierano',
    );
    return '$_temp0';
  }

  @override
  String shareLinkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pliku się nie zmieściło: mają ponad 8 MB albo link przekroczył 30 MB',
      many:
          '$count plików się nie zmieściło: mają ponad 8 MB albo link przekroczył 30 MB',
      few:
          '$count pliki się nie zmieściły: mają ponad 8 MB albo link przekroczył 30 MB',
      one: '1 plik się nie zmieścił: ma ponad 8 MB albo link przekroczył 30 MB',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkSignIn =>
      'Linki działają przez Stowa Sync: zaloguj się do niego na tym urządzeniu.';

  @override
  String get shareLinkOpenSync => 'Otwórz Stowa Sync';

  @override
  String get shareLinkOtherVault =>
      'Udostępniać można z sejfu, który synchronizuje Stowa Sync.';

  @override
  String get shareLinkNeedSubscription =>
      'Udostępnianie przez link jest w subskrypcji Stowa Sync.';

  @override
  String get shareLinkHidden =>
      'Ukrytych notatek nie udostępnia się przez link.';

  @override
  String get shareLinkDocument =>
      'Płótna, bazy i rysunku nie da się jeszcze otworzyć przez link.';

  @override
  String get shareLinkGone => 'Tego już nie ma w sejfie.';

  @override
  String get shareLinkOffline =>
      'Brak połączenia z serwerem, sprawdź internet.';

  @override
  String get shareLinkTooLarge =>
      'Za dużo na jeden link: do 2 MB tekstu i 30 MB plików.';

  @override
  String get shareLinkLimit =>
      'Masz już 10 linków: usuń zbędny w Stowa Sync → Linki.';

  @override
  String get shareLinkFailed => 'Serwer zawiódł, spróbuj jeszcze raz.';

  @override
  String get shareLinkRetry => 'Ponów';

  @override
  String get shareLinkQr => 'Kod QR linku';

  @override
  String get shareLinks => 'Linki';

  @override
  String shareLinksValue(int count, int max) {
    return '$count z $max';
  }

  @override
  String get shareLinksHint =>
      'Tu są linki ze wszystkich twoich urządzeń, a usunięty od razu przestaje działać.';

  @override
  String get shareLinksEmpty =>
      'Nie ma jeszcze linków: utwórz go w menu notatki lub folderu.';

  @override
  String get shareLinkAbsent => 'Nie ma na tym urządzeniu';

  @override
  String shareLinkDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkTerm => 'Link będzie działać przez';

  @override
  String get shareLinkCreate => 'Utwórz link';

  @override
  String shareLinkUntil(String date) {
    return 'do $date';
  }

  @override
  String get shareLinkExtend => 'Przedłuż o';

  @override
  String get appsTitle => 'Aplikacje Stowa';

  @override
  String get appsDesktop => 'Na komputer';

  @override
  String get appsPhone => 'Na telefon';

  @override
  String get appsSoon => 'Wkrótce';

  @override
  String get appsDownload => 'Pobierz';

  @override
  String get appsPage => 'Strona pobierania';

  @override
  String get appsRowHint => 'Komputer i telefon';

  @override
  String get vaultSetupHintComputer =>
      'Nie wiesz, co wybrać? Kliknij „Utwórz”: to zwykły folder w Dokumentach.';

  @override
  String get vaultCreateHintComputer =>
      'Nowy folder na komputerze: notatki zostaną, nawet gdy usuniesz aplikację.';

  @override
  String get vaultInAppHintComputer =>
      'W ukrytym folderze aplikacji: Obsidian i inne programy go nie zobaczą.';

  @override
  String get crashSettingHintComputer =>
      'Twórca dostaje błąd i nazwę systemu, bez notatek i nazw plików.';

  @override
  String get feedbackAttachComputer => 'Dołącz wersję i system komputera';

  @override
  String get feedbackTooManyComputer =>
      'Za dużo zgłoszeń z tego komputera na dziś. Spróbuj jutro lub napisz na e-mail z Ustawień.';

  @override
  String voiceNeedsTools(String tools) {
    return 'Do nagrań głosowych zainstaluj $tools';
  }

  @override
  String get placesNoFixComputer =>
      'Nie udało się ustalić, gdzie jesteś. Sprawdź, czy usługi lokalizacji są włączone w ustawieniach systemu.';

  @override
  String backupSavedTo(String name) {
    return 'Kopia zapisana: $name';
  }

  @override
  String get syncKeyStoreFailed =>
      'Kod przyjęty, ale telefon nie zapisał logowania w bezpiecznym magazynie. Spróbuj ponownie z nowym kodem.';

  @override
  String get syncKeyStoreFailedComputer =>
      'Kod przyjęty, ale logowanie nie zostało zapisane: pęk kluczy systemu jest niedostępny lub zablokowany. Odblokuj go i poproś o nowy kod.';

  @override
  String get reminderNeedsExact =>
      'Aby przypomnienie przyszło co do minuty, pozwól Stowa ustawiać alarmy';

  @override
  String get exactCardTitle => 'Przypomnienia mogą się spóźniać';

  @override
  String get exactCardBody =>
      'Bez zgody na alarmy telefon przesuwa przypomnienie o kilka minut.';

  @override
  String aiConsentTitle(String name) {
    return 'Wysyłać notatki do $name?';
  }

  @override
  String aiConsentWhere(String host) {
    return 'Porządkowanie działa na $host z twoim kluczem.';
  }

  @override
  String get aiConsentWhat => 'Co zostanie wysłane';

  @override
  String get aiConsentNotes => 'Tekst notatek i transkrypcje notatek głosowych';

  @override
  String get aiConsentLinks => 'Tekst stron z linków';

  @override
  String get aiConsentImages => 'Obrazy, jeśli model je widzi';

  @override
  String get aiConsentKeep =>
      'Stowa nie dostaje ani klucza, ani notatek: zapytania idą z tego urządzenia prosto do dostawcy.';

  @override
  String get aiConsentAllow => 'Zezwól';

  @override
  String get aiConsentLater => 'Nie teraz';

  @override
  String get aiStateNeedsConsent => 'Czeka na zgodę';

  @override
  String get itemAllActions => 'Wszystkie działania';

  @override
  String get wsNoRoomToSplit => 'Za mało miejsca na kolejne okno';

  @override
  String get aiProviderUrlInvalid =>
      'Podaj adres serwera, na przykład https://api.example.com/v1';

  @override
  String get syncDevices => 'Urządzenia';

  @override
  String get syncDevicesHint =>
      'Tu widać, gdzie jesteś zalogowany w Stowa Sync, i możesz wylogować się tam, gdzie już nie trzeba.';

  @override
  String get syncDeviceThis => 'To urządzenie';

  @override
  String syncDeviceSeen(Object date) {
    return 'Aktywne $date';
  }

  @override
  String get syncDeviceUnnamed => 'Urządzenie bez nazwy';

  @override
  String get syncDeviceSignOut => 'Wyloguj to urządzenie';

  @override
  String get syncDevicesSignOutOthers => 'Wyloguj pozostałe urządzenia';

  @override
  String get syncDevicesRelogin =>
      'Tam trzeba będzie znów zalogować się kodem z e-maila';

  @override
  String get duoPaneEmpty => 'Notatka otworzy się tutaj';

  @override
  String get settingsNotes => 'Notatki';

  @override
  String get noteOpenTitle => 'Otwieraj notatki';

  @override
  String get noteOpenEmpty => 'Puste do edycji';

  @override
  String get noteOpenEdit => 'Zawsze do edycji';

  @override
  String get noteOpenRead => 'Zawsze do czytania';

  @override
  String get noteOpenHint =>
      'Pusta notatka od razu czeka na tekst, pełną wygodnie czytać.';

  @override
  String get mdParagraph => 'Zwykły tekst';

  @override
  String mdHeadingLevel(int level) {
    return 'Nagłówek $level';
  }

  @override
  String get mdNumbered => 'Lista numerowana';

  @override
  String get mdTextColor => 'Kolor tekstu';

  @override
  String get mdHighlight => 'Zakreślacz';

  @override
  String get colorNone => 'Bez koloru';

  @override
  String get highlightNone => 'Bez zakreślenia';

  @override
  String get colorHint =>
      'Kolor dopasowuje się do motywu, żeby tekst był czytelny.';

  @override
  String get mdAlign => 'Wyrównanie';

  @override
  String get alignLeft => 'Do lewej';

  @override
  String get alignCenter => 'Do środka';

  @override
  String get alignRight => 'Do prawej';

  @override
  String get alignHint =>
      'Podczas edycji wiersz jest przy lewej krawędzi, wyrównanie widać przy czytaniu i w PDF.';

  @override
  String get itemExportPdf => 'Eksportuj do PDF';

  @override
  String get pdfSaved => 'PDF zapisany';

  @override
  String get pdfExportFailed => 'Nie udało się utworzyć PDF';

  @override
  String get pdfNeedsWebkit =>
      'PDF wymaga WebKitGTK: sudo apt install libwebkit2gtk-4.1-0';

  @override
  String get wsCmdExportPdf => 'Eksportuj notatkę do PDF';

  @override
  String get homeLayoutTitle => 'Układ strony głównej';

  @override
  String get homeLayoutStickers => 'Karteczki';

  @override
  String get homeLayoutStickersAbout =>
      'Dwie kolumny różnej wysokości, jak na stronie';

  @override
  String get homeLayoutChat => 'Czat ze sobą';

  @override
  String get homeLayoutChatAbout => 'Nowe na dole przy pasku, jak w czacie';

  @override
  String get homeLayoutTimeline => 'Oś dni';

  @override
  String get homeLayoutTimelineAbout => 'Jedna kolumna, kropki folderów na osi';

  @override
  String chatFiledRule(String folder) {
    return 'Odłożone do „$folder” według reguły';
  }

  @override
  String chatFiledSimilar(String folder) {
    return 'Odłożone do „$folder”: podobne do wcześniejszych';
  }

  @override
  String chatFiledAi(String folder) {
    return 'AI odłożyła do „$folder”';
  }

  @override
  String chatRemind(String when) {
    return 'Przypomnę $when';
  }

  @override
  String chatPinnedCount(int index, int total) {
    return '$index z $total';
  }

  @override
  String get lineClear => 'Wyczyść wszystko';

  @override
  String get lineCleared => 'Tekst usunięty';

  @override
  String get wsCalendar => 'Kalendarz';

  @override
  String get wsMoveBlock => 'Przeciągnij';

  @override
  String get chatPinnedAll => 'Wszystkie przypięte';

  @override
  String trayAddCount(int count) {
    return 'Dodaj · $count';
  }

  @override
  String get themeDarkFrom => 'Ciemny od';

  @override
  String get themeLightFrom => 'Jasny od';

  @override
  String get noteSwipeTitle => 'Przewijanie notatek';

  @override
  String get noteSwipeOlder => 'Z prawej w lewo — poprzednia';

  @override
  String get noteSwipeOlderAbout => 'Z lewej w prawo — następna notatka.';

  @override
  String get noteSwipeNewer => 'Z prawej w lewo — następna';

  @override
  String get noteSwipeNewerAbout => 'Z lewej w prawo — poprzednia notatka.';

  @override
  String get backdropSection => 'Tło';

  @override
  String get backdropTitleNone => 'Bez zdjęcia';

  @override
  String get backdropTitleOwn => 'Twoje zdjęcie';

  @override
  String get backdropHint =>
      'Zdjęcie będzie pod ekranem głównym i folderami, notatki mają własne tło.';

  @override
  String get backdropPick => 'Wybierz zdjęcie';

  @override
  String get backdropChange => 'Inne zdjęcie';

  @override
  String get backdropRemove => 'Usuń';

  @override
  String get backdropDim => 'Przyciemnienie';

  @override
  String get backdropBlur => 'Rozmycie';

  @override
  String get backdropFailed => 'Nie udało się otworzyć zdjęcia, wybierz inne';

  @override
  String get noteBackdropTitle => 'Tło notatki';

  @override
  String get noteBackdropHint => 'Zdjęcie będzie tylko pod tą notatką.';

  @override
  String get edgeKeepTitle => 'Żeby grzbiety nie znikały';

  @override
  String get edgeKeepHint =>
      'Gdy Stowa jest zamknięta, grzbiety przywraca system i potrzebuje tych uprawnień.';

  @override
  String get edgeKeepAutostart => 'Autostart';

  @override
  String get edgeKeepAlarms => 'Dokładne alarmy';

  @override
  String get edgeKeepBattery => 'Bateria bez ograniczeń';

  @override
  String get edgeKeepOn => 'Włączone';

  @override
  String get edgeKeepOff => 'Włącz';

  @override
  String get edgeKeepCheck => 'Sprawdź';

  @override
  String get cmdAsk => 'poproś';

  @override
  String get cmdAskHint => 'AI napisze gotowe notatki według prośby';

  @override
  String get actionAsk => 'Zrób';

  @override
  String get askRowTitle => 'Zrób przez AI';

  @override
  String get askRowOffer => 'Napisze nowe albo poprawi gotowe';

  @override
  String get askRowEmpty => 'Napisz, co zrobić';

  @override
  String get askChip => 'Poproś AI';

  @override
  String get askHint => 'Zrób listę zakupów';

  @override
  String askWorking(String request) {
    return 'Robię: „$request”';
  }

  @override
  String askDoneOne(String title) {
    return 'Gotowe: „$title”';
  }

  @override
  String askDoneMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gotowe: $count notatki',
      many: 'Gotowe: $count notatek',
      few: 'Gotowe: $count notatki',
      one: 'Gotowe: $count notatka',
    );
    return '$_temp0';
  }

  @override
  String get askSourceReason => 'Źródło';

  @override
  String get askFailOff => 'AI jest wyłączone: włącz je w ustawieniach';

  @override
  String get askFailNetwork => 'Brak połączenia z dostawcą AI';

  @override
  String get askFailAuth => 'Dostawca odrzucił klucz AI';

  @override
  String get askFailPayment => 'Na kluczu AI skończyły się środki';

  @override
  String get askFailRateLimit => 'Dostawca AI prosi o minutę przerwy';

  @override
  String get askFailTimeout => 'Model myślał za długo, spróbuj jeszcze raz';

  @override
  String get askFailServer =>
      'Dostawca AI nie odpowiedział, spróbuj jeszcze raz';

  @override
  String get askFailEmpty => 'Model nic nie zrobił, powiedz to inaczej';

  @override
  String askFailNothing(String query) {
    return 'Nie znalazłem notatek o „$query”';
  }

  @override
  String get askVoiceFailed => 'Nie udało się rozpoznać głosu';

  @override
  String get aiConsentAsks =>
      'Twoje prośby do AI, dołączone pliki i notatki znalezione do nich';

  @override
  String get chartOfWeight => 'Waga';

  @override
  String get chartOfSleep => 'Sen';

  @override
  String get chartOfSteps => 'Kroki';

  @override
  String get chartOfWater => 'Woda';

  @override
  String get chartOfPulse => 'Tętno';

  @override
  String get chartOfWorkout => 'Treningi';

  @override
  String get chartOfMoney => 'Wydatki';

  @override
  String get chartOfIncome => 'Przychody';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitH => 'godz.';

  @override
  String get unitMin => 'min';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String get unitL => 'l';

  @override
  String get unitP => 'str.';

  @override
  String get unitKcal => 'kcal';

  @override
  String get unitX => 'razy';

  @override
  String get chartPartFood => 'Jedzenie';

  @override
  String get chartPartCafe => 'Kawiarnie';

  @override
  String get chartPartHome => 'Dom';

  @override
  String get chartPartTransport => 'Transport';

  @override
  String get chartPartHealth => 'Zdrowie';

  @override
  String get chartPartClothes => 'Ubrania';

  @override
  String get chartPartFun => 'Rozrywka';

  @override
  String get chartPartOther => 'Inne';

  @override
  String get chartPartRun => 'Bieganie';

  @override
  String get chartPartGym => 'Siłownia';

  @override
  String get chartPartYoga => 'Joga';

  @override
  String get chartPartSwim => 'Pływanie';

  @override
  String get chartPartBike => 'Rower';

  @override
  String get chartPartWalk => 'Spacery';

  @override
  String get chartGoalWord => 'Cel';

  @override
  String get chartTopWord => 'Maksimum';

  @override
  String get chartAverageWord => 'Średnio';

  @override
  String chartToGoal(String value) {
    return 'Do celu $value';
  }

  @override
  String get chartGoalReached => 'Cel osiągnięty';

  @override
  String chartAbove(String month, String value) {
    return '$month: o $value powyżej średniej';
  }

  @override
  String chartBelow(String month, String value) {
    return '$month: o $value poniżej średniej';
  }

  @override
  String chartBelowYet(String month, String value) {
    return '$month: na razie o $value poniżej średniej';
  }

  @override
  String chartMadeOf(String month) {
    return 'Z czego złożył się $month';
  }

  @override
  String get chartPeriodMonth => 'Miesiąc';

  @override
  String get chartPeriodQuarter => '3 miesiące';

  @override
  String get chartPeriodYear => 'Rok';

  @override
  String get chartPeriodAll => 'Całość';

  @override
  String get chartTotalWord => 'razem';

  @override
  String chartWorkoutDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'treningu w 16 tygodni',
      many: 'treningów w 16 tygodni',
      few: 'treningi w 16 tygodni',
      one: 'trening w 16 tygodni',
    );
    return '$_temp0, w tym tygodniu $week';
  }

  @override
  String chartRecordDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dnia w 16 tygodni',
      many: 'dni w 16 tygodni',
      few: 'dni w 16 tygodni',
      one: 'dzień w 16 tygodni',
    );
    return '$_temp0, w tym tygodniu $week';
  }

  @override
  String chartDayEmpty(String day) {
    return '$day: nic';
  }

  @override
  String get chartLatest => 'Ostatnie wpisy';

  @override
  String chartEmpty(String example) {
    return 'Wpisz „$example” w linii, a pojawi się pierwszy punkt';
  }

  @override
  String get chartEmptyMonth => 'Brak wpisów w tym okresie';

  @override
  String get chartExampleWeight => 'waga 84,1';

  @override
  String get chartExampleMoney => 'taxi 120';

  @override
  String get chartExampleWorkout => 'bieganie 40';

  @override
  String get chartExampleSleep => 'sen 7 h';

  @override
  String get chartExampleSteps => 'kroki 8000';

  @override
  String get chartExampleWater => 'woda 1,5 l';

  @override
  String get chartExampleIncome => 'wypłata 5000';

  @override
  String get chartMenu => 'Ustawienia wykresu';

  @override
  String get chartKindLine => 'Linia do celu';

  @override
  String get chartKindRing => 'Pierścień';

  @override
  String get chartKindBars => 'Słupki miesięczne';

  @override
  String get chartKindDays => 'Kalendarz dni';

  @override
  String get chartNoGoal => 'Usuń cel';

  @override
  String chartCreate(String title) {
    return 'Utwórz wykres: $title';
  }

  @override
  String get chartCreateHint => 'Zbierze wpisy i sam się odświeży';

  @override
  String get startGuide => 'Co gdzie';

  @override
  String get guideAttach => 'Zdjęcie, aparat, plik lub link.';

  @override
  String get guideVoice => 'Notatka głosowa, gdy linia jest pusta.';

  @override
  String get guideCatalog =>
      'Katalog: wszystkie foldery i notatki jako drzewo.';

  @override
  String get guideMap => 'Mapa: gdzie zapisano notatki.';

  @override
  String get guideSettings => 'Ustawienia: wygląd, pole tekstu, AI, kod.';

  @override
  String askChangedOne(Object title) {
    return 'Zmieniono: „$title”';
  }

  @override
  String askChangedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zmieniono $count notatki',
      many: 'Zmieniono $count notatek',
      few: 'Zmieniono $count notatki',
      one: 'Zmieniono $count notatkę',
    );
    return '$_temp0';
  }

  @override
  String askDeletedOne(Object title) {
    return 'Usunięto: „$title”';
  }

  @override
  String askDeletedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count notatki',
      many: 'Usunięto $count notatek',
      few: 'Usunięto $count notatki',
      one: 'Usunięto $count notatkę',
    );
    return '$_temp0';
  }

  @override
  String askMissed(Object count) {
    return 'Nie udało się: $count';
  }

  @override
  String get askChangesTitle => 'Co się zmieniło';

  @override
  String get askChangeCreated => 'Nowa notatka';

  @override
  String get askChangeDeleted => 'Teraz w koszu';

  @override
  String askDeleteAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count notatki?',
      many: 'Usunąć $count notatek?',
      few: 'Usunąć $count notatki?',
      one: 'Usunąć $count notatkę?',
    );
    return '$_temp0';
  }

  @override
  String get askDeleteYes => 'Usuń';

  @override
  String get askFailMissed => 'Nie znaleziono nic do zmiany';

  @override
  String get askFailBlind =>
      'Ten model nie widzi obrazów, wybierz inny w ustawieniach AI';

  @override
  String askFailUnreadable(String name) {
    return 'Nie udało się odczytać „$name”';
  }

  @override
  String get askFailNoKey => 'Nie można odczytać klucza AI, wklej go ponownie';

  @override
  String get aiPausedLost => 'Sortowanie wstrzymane: wklej klucz ponownie';

  @override
  String get aiPauseReasonLost => 'Klucz zniknął z urządzenia';

  @override
  String get aiPauseAdviceLost =>
      'Wklej go jeszcze raz, dostawca i model zostały.';

  @override
  String get aiPauseInsertKey => 'Wklej klucz';

  @override
  String get aiKeyNotSaved =>
      'Urządzenie nie zapisało klucza, spróbuj ponownie';

  @override
  String get askFailTooLong => 'Za dużo naraz, poproś o to w częściach';

  @override
  String get chartOfCalories => 'Kalorie';

  @override
  String get chartOfProtein => 'Białko';

  @override
  String get chartOfFat => 'Tłuszcze';

  @override
  String get chartOfCarbs => 'Węglowodany';

  @override
  String get unitG => 'g';

  @override
  String get chartExampleCalories => 'śniadanie 450 kcal';

  @override
  String get foodTitle => 'Kalorie na zdjęciu';

  @override
  String get foodPer100 => 'na 100 g';

  @override
  String foodPack(String grams) {
    return 'opakowanie $grams g';
  }

  @override
  String foodMacros(String protein, String fat, String carbs) {
    return 'Białko $protein, tłuszcze $fat, węglowodany $carbs na 100 g';
  }

  @override
  String get foodAte => 'Zjadłem to';

  @override
  String get foodAteTitle => 'Co i ile zjedzone';

  @override
  String foodAteSave(String kcal) {
    return 'Zapisz · $kcal kcal';
  }

  @override
  String get foodGrams => 'Ile gramów';

  @override
  String get chartOfPressure => 'Ciśnienie';

  @override
  String get chartOfPressureLow => 'Ciśnienie, dolne';

  @override
  String get photoNumbersTitle => 'Liczby na zdjęciu';

  @override
  String get photoNumbersSave => 'Zapisz w notatce';

  @override
  String get photoNumbersPick => 'Sprawdź liczby';

  @override
  String get photoNumbersSaved => 'Zapisano w notatce';

  @override
  String get photoRead => 'Odczytaj zdjęcie';

  @override
  String get photoReading => 'Odczytuję zdjęcie…';

  @override
  String get photoNothing => 'Na zdjęciu nie widać ani jedzenia, ani liczb';

  @override
  String get tallyAllTime => 'cały czas';

  @override
  String tallyPerDay(String value) {
    return 'średnio $value dziennie';
  }

  @override
  String tallyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapisu',
      many: '$count zapisów',
      few: '$count zapisy',
      one: '$count zapis',
    );
    return '$_temp0';
  }

  @override
  String get answerShow => 'Pokaż';

  @override
  String get answerNoRecords => 'Nie ma o tym zapisów';

  @override
  String get answerCheck => 'Tych liczb nie ma w notatkach, sprawdź je';

  @override
  String get answerKeep => 'Do notatki';

  @override
  String get askRowQuestion => 'Zapytaj AI';

  @override
  String get askRowQuestionHint => 'Odpowie z twoich notatek';

  @override
  String get diaryTitle => 'Dziennik żywienia';

  @override
  String get diaryTotal => 'Razem';

  @override
  String get eatenSave => 'Zapisz';

  @override
  String eatenRowHint(String kcal) {
    return '$kcal · do dziennika żywienia';
  }

  @override
  String get chartOfMileage => 'Przebieg';

  @override
  String get chartOfFuel => 'Paliwo';

  @override
  String get chartOfConsumption => 'Zużycie paliwa';

  @override
  String insightBelowMore(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'W dni, gdy $cause poniżej $value: $effect średnio więcej o $diff';
  }

  @override
  String insightBelowLess(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'W dni, gdy $cause poniżej $value: $effect średnio mniej o $diff';
  }

  @override
  String insightWithMore(String cause, String effect, String diff) {
    return 'W dni, gdy są $cause: $effect średnio więcej o $diff';
  }

  @override
  String insightWithLess(String cause, String effect, String diff) {
    return 'W dni, gdy są $cause: $effect średnio mniej o $diff';
  }

  @override
  String get chartLowWord => 'Minimum';

  @override
  String get chartNowWord => 'Teraz';

  @override
  String get chartKindPath => 'Droga do celu';

  @override
  String get chartKindLevels => 'Trzy poziomy';

  @override
  String get chartChanges => 'Zmiana w każdym miesiącu';

  @override
  String chartDaysTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String get chartPartEarlier => 'Wcześniej';

  @override
  String get chartOfNote => 'Liczby z notatki';

  @override
  String get chartExampleNote => 'Czynsz: 300';

  @override
  String chartEmptyNote(Object example) {
    return 'Napisz w tej notatce „$example”, a pojawi się pierwsza część';
  }

  @override
  String get chartNeedDates =>
      'Kalendarz potrzebuje dat: zacznij wiersz od „01.12.2026”';

  @override
  String get chartChangesRows => 'Zmiana względem poprzedniego wiersza';

  @override
  String get chartFromNote => 'Wykres z liczb';

  @override
  String get reminderSeenAction => 'Rozumiem';

  @override
  String get leadOnTime => 'o czasie';

  @override
  String leadMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty przed',
      many: '$count minut przed',
      few: '$count minuty przed',
      one: '$count minutę przed',
    );
    return '$_temp0';
  }

  @override
  String leadHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny przed',
      many: '$count godzin przed',
      few: '$count godziny przed',
      one: '$count godzinę przed',
    );
    return '$_temp0';
  }

  @override
  String leadDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia przed',
      many: '$count dni przed',
      few: '$count dni przed',
      one: '$count dzień przed',
    );
    return '$_temp0';
  }

  @override
  String leadWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tygodnia przed',
      many: '$count tygodni przed',
      few: '$count tygodnie przed',
      one: '$count tydzień przed',
    );
    return '$_temp0';
  }

  @override
  String get leadTitle => 'Kiedy przypomnieć';

  @override
  String get leadCustom => 'Własny czas';

  @override
  String get leadUnitMinutes => 'Minuty';

  @override
  String get leadUnitHours => 'Godziny';

  @override
  String get leadUnitDays => 'Dni';

  @override
  String get leadUnitWeeks => 'Tygodnie';

  @override
  String get leadSetting => 'O wydarzeniach';

  @override
  String get leadSettingHint =>
      'Kiedy przypomnieć, gdy w notatce jest godzina: „fryzjer o 12”.';

  @override
  String get chatRepliesTitle => 'Podpisy pod notatkami';

  @override
  String get chatRepliesHint =>
      'Pokazuj w czacie, gdzie Stowa odłożyła notatkę.';

  @override
  String get actionToastsTitle => 'Komunikaty o działaniach';

  @override
  String get actionToastsHint =>
      'Pojawiają się na dole po każdym działaniu: zapisano, przeniesiono, przypięto.';

  @override
  String get trashKeepTitle => 'Przechowuj usunięte przez 30 dni';

  @override
  String get trashKeepHint =>
      'Usunięta notatka leży w koszu, skąd można ją przywrócić.';

  @override
  String get trashOffHint =>
      'Kosz jest wyłączony: usunięta notatka znika od razu i na zawsze.';

  @override
  String get homeTopFold => 'Zwiń górę';

  @override
  String get homeTopUnfold => 'Rozwiń górę';

  @override
  String get feedToNewest => 'Do nowych notatek';

  @override
  String get settingsSearch => 'Szukaj w ustawieniach';

  @override
  String get settingsSearchEmpty => 'Nie ma takiego ustawienia';

  @override
  String get settingsSearchEmptyHint => 'Spróbuj innego słowa.';

  @override
  String get edgeLockedTitle => 'Notatki są zablokowane kodem';

  @override
  String get edgeLockedHint =>
      'Nową zapiszesz tutaj, resztę otworzysz w Stowa.';

  @override
  String get edgeHiddenTitle => 'Ukryte foldery są otwarte';

  @override
  String get edgeHiddenHint =>
      'Zamknij je w Stowa, a notatki znów się tu pojawią.';

  @override
  String selFoldersAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count folderu? Notatki z nich zostaną bez folderu.',
      many: 'Usunąć $count folderów? Notatki z nich zostaną bez folderu.',
      few: 'Usunąć $count foldery? Notatki z nich zostaną bez folderu.',
      one: 'Usunąć $count folder? Notatki z niego zostaną bez folderu.',
    );
    return '$_temp0';
  }

  @override
  String selNotesToTrash(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki trafi do kosza.',
      many: '$count notatek trafi do kosza.',
      few: '$count notatki trafią do kosza.',
      one: '$count notatka trafi do kosza.',
    );
    return '$_temp0';
  }

  @override
  String selFoldersDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folderu usuniętego',
      many: '$count folderów usuniętych',
      few: '$count foldery usunięte',
      one: '$count folder usunięty',
    );
    return '$_temp0';
  }

  @override
  String get repeatTitle => 'Powtarzanie';

  @override
  String get repeatNever => 'Nie powtarzaj';

  @override
  String get repeatCustom => 'Własny okres';

  @override
  String repeatHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'co $count godziny',
      many: 'co $count godzin',
      few: 'co $count godziny',
    );
    return '$_temp0';
  }

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'co $count dnia',
      many: 'co $count dni',
      few: 'co $count dni',
    );
    return '$_temp0';
  }

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'co $count tygodnia',
      many: 'co $count tygodni',
      few: 'co $count tygodnie',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'co $count miesiąca',
      many: 'co $count miesięcy',
      few: 'co $count miesiące',
    );
    return '$_temp0';
  }

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'co $count roku',
      many: 'co $count lat',
      few: 'co $count lata',
    );
    return '$_temp0';
  }

  @override
  String repeatOnDay(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'w każdy poniedziałek',
      'd2': 'w każdy wtorek',
      'd3': 'w każdą środę',
      'd4': 'w każdy czwartek',
      'd5': 'w każdy piątek',
      'd6': 'w każdą sobotę',
      'other': 'w każdą niedzielę',
    });
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'w dni robocze';

  @override
  String get repeatWeekends => 'w weekendy';

  @override
  String repeatMonthDay(Object days) {
    return 'co miesiąc, dzień $days';
  }

  @override
  String get repeatMonthEnd => 'w ostatni dzień miesiąca';

  @override
  String get repeatUnitMonths => 'Miesiące';

  @override
  String get repeatUnitYears => 'Lata';

  @override
  String get plansTitle => 'Plany';

  @override
  String get plansOverdue => 'Zaległe';

  @override
  String get plansEarlier => 'Ponad tydzień temu';

  @override
  String get plansToday => 'Dzisiaj';

  @override
  String get plansTomorrow => 'Jutro';

  @override
  String get plansByPlace => 'Według miejsca';

  @override
  String get plansEmpty =>
      'Napisz „w każdy poniedziałek wynieść śmieci”, a przypomnienie pojawi się tutaj.';

  @override
  String get plansClear => 'Usuń wszystkie';

  @override
  String plansCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count przypomnienia',
      many: 'Usunięto $count przypomnień',
      few: 'Usunięto $count przypomnienia',
      one: 'Usunięto $count przypomnienie',
    );
    return '$_temp0';
  }

  @override
  String get plansMove => 'Przenieś';

  @override
  String get plansMoveOnce => 'Przenieś tylko ten raz';

  @override
  String get plansInHour => 'Za godzinę';

  @override
  String get plansTonight => 'Dziś wieczorem';

  @override
  String get plansMorning => 'Jutro rano';

  @override
  String get plansNextWeek => 'Za tydzień';

  @override
  String get plansPick => 'Wybierz dzień i godzinę';

  @override
  String get repeatEachHour => 'co godzinę';

  @override
  String get repeatEachDay => 'codziennie';

  @override
  String get repeatEachWeek => 'co tydzień';

  @override
  String get repeatEachYear => 'co rok';
}
