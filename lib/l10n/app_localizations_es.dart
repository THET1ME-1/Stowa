// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class LEs extends L {
  LEs([String locale = 'es']) : super(locale);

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
  String get savePhotosHint => 'puedes añadir descripción y etiquetas luego';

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
  String get reasonNone => 'sin carpeta, la ordeno más tarde';

  @override
  String get reasonAsIs => 'unsorted, as asked';

  @override
  String get actionStow => 'Guardar';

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
  String get cmdRemind => 'recordar';

  @override
  String get cmdTask => 'tarea';

  @override
  String get cmdList => 'lista';

  @override
  String get cmdFind => 'buscar';

  @override
  String get cmdInbox => 'entrada';

  @override
  String get cmdRemindHint => 'Di cuándo: «mañana a las 10», «el vie»';

  @override
  String get cmdTaskHint => 'Se guarda con una casilla';

  @override
  String get cmdListHint => 'Cada línea o coma será un punto';

  @override
  String get cmdFindHint => 'Solo buscar, sin guardar';

  @override
  String get cmdInboxHint => 'Guardar tal cual, sin ordenar';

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
  String get voiceSaved => 'Nota de voz guardada';

  @override
  String get voiceTitle => 'Voice note';

  @override
  String get voiceCancel => 'Cancel recording';

  @override
  String get voiceFold => 'Minimizar grabación';

  @override
  String get voiceUnfold => 'Abrir grabación';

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
  String get tabsSection => 'Pestañas';

  @override
  String get tabCloseTitle => 'Botón de cerrar de la pestaña';

  @override
  String get tabCloseLeft => 'A la izquierda';

  @override
  String get tabCloseRight => 'A la derecha';

  @override
  String get tabsHint => 'Un doble clic en una pestaña también la cierra.';

  @override
  String get trayPhotos => 'Fotos y vídeos';

  @override
  String get trayPickHint => 'Elige fotos y vídeos de tu galería';

  @override
  String get trayPickHintDesk =>
      'Elige archivos, fotos y vídeos o arrástralos a la ventana';

  @override
  String get trayPick => 'Elegir';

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
  String get voiceNoTranscript => 'Sin transcripción';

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
  String get foldersTab => 'Carpetas';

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
  String get itemMore => 'Más';

  @override
  String get itemAppend => 'Añadir';

  @override
  String get itemShare => 'Compartir';

  @override
  String get itemAutosave => 'Se guarda solo';

  @override
  String itemPhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String get tagAddShort => 'Etiqueta';

  @override
  String get itemOpenLink => 'Abrir';

  @override
  String get itemWatch => 'Ver';

  @override
  String get fileOpenFailed => 'Ninguna app puede abrir este archivo';

  @override
  String get linkOpenFailed => 'No se pudo abrir el enlace';

  @override
  String photoCounter(Object count, Object index) {
    return '$index de $count';
  }

  @override
  String get photoToGallery => 'A la galería';

  @override
  String get photoSaved => 'Guardado en la galería';

  @override
  String get photoSaveFailed => 'No se guardó: sin acceso a la galería';

  @override
  String get photoClose => 'Cerrar';

  @override
  String get voiceSpeed => 'Velocidad';

  @override
  String autoSorted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas parecidas ordenadas',
      one: '$count nota parecida ordenada',
    );
    return '$_temp0';
  }

  @override
  String get relatedTitle => 'Relacionado';

  @override
  String relatedWords(Object words) {
    return 'en común: $words';
  }

  @override
  String relatedSite(Object site) {
    return 'mismo sitio, $site';
  }

  @override
  String get relatedHide => 'No relacionar';

  @override
  String get relatedHidden => 'No los mostraré juntos de nuevo';

  @override
  String aiSortedInto(String folder) {
    return 'Guardado en «$folder»';
  }

  @override
  String get aiOtherFolder => 'Otra';

  @override
  String get aiPausedAuth => 'Orden en pausa: clave rechazada';

  @override
  String get aiPausedPayment => 'Orden en pausa: la clave no tiene saldo';

  @override
  String get aiPausedAction => 'Revisar clave';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAi => 'Orden con IA';

  @override
  String get aiStateOff => 'Apagado';

  @override
  String get aiStateOffHint =>
      'Añade tu propia clave y las notas sin carpeta se ordenan solas.';

  @override
  String get aiStateOn => 'Activo';

  @override
  String aiStateWait(String time) {
    return 'El proveedor pide esperar hasta las $time';
  }

  @override
  String aiQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas en espera',
      one: '$count nota en espera',
    );
    return '$_temp0';
  }

  @override
  String get aiSortNow => 'Ordenar ahora';

  @override
  String get aiKey => 'Clave';

  @override
  String get aiKeyNone => 'Sin clave';

  @override
  String get aiKeySet => 'Guardada';

  @override
  String get aiKeyPaste => 'Pegar';

  @override
  String get aiKeySave => 'Guardar y comprobar';

  @override
  String get aiKeyRemove => 'Quitar clave';

  @override
  String get aiKeyWhere =>
      'Pega la clave de cualquier proveedor: Stowa lo reconoce por el inicio de la clave.';

  @override
  String get aiCheckOk => 'La clave funciona';

  @override
  String get aiCheckAuth => 'El proveedor rechazó la clave';

  @override
  String get aiCheckPayment => 'La clave no tiene saldo';

  @override
  String get aiCheckRate => 'El proveedor pide esperar';

  @override
  String get aiCheckNetwork => 'No hay conexión con el proveedor';

  @override
  String get aiCheckServer => 'El proveedor respondió con un error';

  @override
  String get aiProvider => 'Proveedor';

  @override
  String get aiProviderHint =>
      'Dirección de una API compatible con OpenAI, vacía es OpenRouter.';

  @override
  String get aiSortModel => 'Modelo para ordenar';

  @override
  String get aiSpeechModel => 'Transcribir notas de voz';

  @override
  String get aiSpeechOff => 'Apagada';

  @override
  String get aiModelsSearch => 'Buscar modelo';

  @override
  String get aiModelFree => 'gratis';

  @override
  String get aiModelVision => 've fotos';

  @override
  String get aiModelsNeedKey =>
      'La lista de modelos aparece tras añadir la clave';

  @override
  String get aiModelsFailed => 'La lista de modelos no cargó';

  @override
  String aiModelOwn(String name) {
    return 'Propio: «$name»';
  }

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Como el sistema';

  @override
  String settingsVersion(String version) {
    return 'Stowa $version';
  }

  @override
  String get trashTitle => 'Papelera';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get trashHint =>
      'Lo borrado se queda aquí 30 días y luego se elimina con sus archivos.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días restantes',
      one: '$count día restante',
    );
    return '$_temp0';
  }

  @override
  String trashFrom(String folder) {
    return 'de «$folder»';
  }

  @override
  String get trashPurge => 'Borrar para siempre';

  @override
  String get trashPurgeAll => 'Vaciar papelera';

  @override
  String trashPurgeAllAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas se borrarán para siempre. No se puede deshacer.',
      one: '$count nota se borrará para siempre. No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String trashRestored(String title) {
    return '«$title» restaurado';
  }

  @override
  String get trashPurged => 'Borrado para siempre';

  @override
  String get settingsData => 'Datos';

  @override
  String get backupSave => 'Guardar copia';

  @override
  String get backupSaveHint =>
      'Todas tus notas, carpetas y archivos en un solo archivo, sin la clave de IA.';

  @override
  String get backupRestore => 'Restaurar copia';

  @override
  String backupRestoreAsk(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notas de la copia del $date reemplazan todo lo que tienes ahora.',
      one:
          '$count nota de la copia del $date reemplaza todo lo que tienes ahora.',
    );
    return '$_temp0';
  }

  @override
  String get backupReplace => 'Reemplazar';

  @override
  String get backupRestored => 'Copia restaurada';

  @override
  String get backupNotStowa => 'No es una copia de Stowa';

  @override
  String get backupTooNew =>
      'Una Stowa más nueva hizo esta copia. Actualiza la app';

  @override
  String get backupFailed => 'La copia falló';

  @override
  String get folderNewBadge => 'nueva';

  @override
  String get aiSortingNow => 'Ordenando…';

  @override
  String get aiLog => 'Registro de peticiones';

  @override
  String get aiLogEmpty => 'Aún no hubo peticiones al proveedor';

  @override
  String get aiLogCluster => 'Carpetas nuevas de «Sin carpeta»';

  @override
  String get aiCheckTimeout => 'El modelo no respondió a tiempo';

  @override
  String get tgTitle => 'Tu bot de Telegram';

  @override
  String get tgNone => 'Sin conectar';

  @override
  String get tgHowTo =>
      '1. Abre @BotFather en Telegram y envía /⁠newbot.\n2. Ponle nombre al bot y BotFather te enviará un token.\n3. Pega el token aquí.\n4. Escribe lo que sea a tu bot: desde entonces solo te escucha a ti, y lo que le reenvíes llega a Stowa.';

  @override
  String get tgConnect => 'Conectar';

  @override
  String tgOwner(String name) {
    return 'Solo escucha a $name';
  }

  @override
  String get tgWaitingOwner => 'Escribe algo al bot para que te recuerde';

  @override
  String get tgOpenBot => 'Abrir el bot';

  @override
  String get tgDisconnect => 'Desconectar el bot';

  @override
  String get tgBadToken => 'Telegram rechazó el token';

  @override
  String get tgOffline => 'No hay conexión con Telegram';

  @override
  String tgPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes recogidos',
      one: '$count mensaje recogido',
    );
    return '$_temp0';
  }

  @override
  String get settingsOutside => 'Desde fuera';

  @override
  String selCount(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String get selClear => 'Quitar selección';

  @override
  String get selAll => 'Seleccionar todo';

  @override
  String get selMove => 'Mover';

  @override
  String get selTag => 'Etiqueta';

  @override
  String get selUntag => 'Quitar etiqueta';

  @override
  String get selDelete => 'Borrar';

  @override
  String selMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas movidas a «$folder»',
      one: '$count nota movida a «$folder»',
    );
    return '$_temp0';
  }

  @override
  String selDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas borradas',
      one: '$count nota borrada',
    );
    return '$_temp0';
  }

  @override
  String selTagged(String tag) {
    return 'Etiquetado #$tag';
  }

  @override
  String selUntagged(String tag) {
    return 'Quitado #$tag';
  }

  @override
  String get tagPickTitle => 'Qué etiqueta';

  @override
  String get folderCanvas => 'Lienzo';

  @override
  String get canvasFit => 'Encajar todo';

  @override
  String get canvasNote => 'Nota';

  @override
  String get canvasNoteHint => 'Qué escribir en el lienzo';

  @override
  String get graphTitle => 'Grafo de enlaces';

  @override
  String get graphEmpty =>
      'Aún no hay enlaces. Aparecen cuando las notas comparten palabras o la IA las une.';

  @override
  String get graphFailed => 'El grafo no se generó';

  @override
  String copyPartlyFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no se guardaron: la app no dio acceso',
      one: '$count archivo no se guardó: la app no dio acceso',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Mapa';

  @override
  String get mapEmpty =>
      'Aún nada tiene lugar. Las notas nuevas recuerdan dónde las guardaste y aparecen aquí.';

  @override
  String get mapWhereAmI => 'Dónde estoy';

  @override
  String get mapPlaceUnnamed => 'Lugar sin nombre';

  @override
  String get placeSetting => 'Recordar dónde se guardó';

  @override
  String get placeSettingHint =>
      'El lugar aparece en la nota y en el mapa, y del teléfono solo sale la consulta del nombre de la calle.';

  @override
  String panelLooking(Object what) {
    return 'Busco: $what';
  }

  @override
  String get foundAtPlace => 'por lugar';

  @override
  String fileSaving(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos se están guardando',
      one: '$count archivo se está guardando',
    );
    return '$_temp0';
  }

  @override
  String get fileSavingHint =>
      'Puedes cerrar la app y borrar el original cuando desaparezca la barra.';

  @override
  String get foundInFile => 'en el archivo';

  @override
  String get foundOnPage => 'en la página';

  @override
  String get foundInPhotoInfo => 'en los datos de la foto';

  @override
  String documentSheet(Object name) {
    return 'hoja «$name»';
  }

  @override
  String documentSlide(Object number) {
    return 'diapositiva $number';
  }

  @override
  String documentChapter(Object number) {
    return 'capítulo $number';
  }

  @override
  String get factCall => 'Llamar';

  @override
  String get factWrite => 'Escribir';

  @override
  String get factCopy => 'Copiar';

  @override
  String photoTaken(Object date) {
    return 'Tomada el $date';
  }

  @override
  String foundInSubtitles(Object time) {
    return 'en los subtítulos · $time';
  }

  @override
  String foundInChapters(Object time) {
    return 'en los capítulos · $time';
  }

  @override
  String get foundInIngredients => 'en los ingredientes';

  @override
  String get foundAtAddress => 'por dirección';

  @override
  String get foundInHashtags => 'en los hashtags';

  @override
  String get watchFromHere => 'Ver desde aquí';

  @override
  String get pageRecipe => 'receta';

  @override
  String get pageProduct => 'producto';

  @override
  String get pageEvent => 'evento';

  @override
  String get pagePlace => 'lugar';

  @override
  String get pageMovie => 'película';

  @override
  String get pageBook => 'libro';

  @override
  String get pageVideo => 'vídeo';

  @override
  String get pageArticle => 'artículo';

  @override
  String minutesShort(Object count) {
    return '$count min';
  }

  @override
  String servings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raciones',
      one: '$count ración',
    );
    return '$_temp0';
  }

  @override
  String readingMinutes(Object count) {
    return '$count min de lectura';
  }

  @override
  String get inStock => 'En stock';

  @override
  String get outOfStock => 'Agotado';

  @override
  String get toShoppingList => 'A la lista de la compra';

  @override
  String shoppingFor(Object name) {
    return 'Comprar: $name';
  }

  @override
  String get shoppingReady => 'La lista de la compra está lista';

  @override
  String get chaptersTitle => 'Capítulos';

  @override
  String get authorTags => 'Etiquetas del autor';

  @override
  String get pageSeries => 'serie';

  @override
  String get pageComic => 'cómic';

  @override
  String get adultSetting => 'Mostrar 18+';

  @override
  String get adultSettingHint =>
      'Mientras esté desactivado, las portadas y descripciones de páginas 18+ quedan ocultas.';

  @override
  String get adultHidden =>
      'Descripción oculta: 18+. Puedes activarla en los ajustes.';

  @override
  String get vaultSetupTitle => 'Dónde guardar tus notas';

  @override
  String get vaultSetupHint =>
      '¿No sabes qué elegir? Pulsa «Crear»: es una carpeta normal del teléfono.';

  @override
  String get vaultCreate => 'Crear una bóveda';

  @override
  String get vaultCreateHint =>
      'Una carpeta nueva en la memoria del teléfono: tus notas se quedan aunque borres la app.';

  @override
  String get vaultCreateButton => 'Crear';

  @override
  String get vaultOpen => 'Abrir carpeta como bóveda';

  @override
  String get vaultOpenHint =>
      'Tu bóveda de Stowa tras reinstalar o una bóveda de Obsidian.';

  @override
  String get vaultOpenButton => 'Abrir';

  @override
  String get vaultInApp => 'Guardar dentro de la app';

  @override
  String get vaultInAppHint =>
      'Sin permisos, pero si borras la app, se borran las notas.';

  @override
  String get vaultInAppButton => 'Elegir';

  @override
  String get vaultInAppWarning =>
      'Las notas estarán dentro de la app y desaparecerán si la borras. Puedes moverlas a una carpeta normal más tarde en los ajustes.';

  @override
  String get vaultInAppConfirm => 'Guardar dentro';

  @override
  String get vaultName => 'Nombre de la bóveda';

  @override
  String get vaultPlace => 'Ubicación';

  @override
  String get vaultAccessTitle => 'Hace falta acceso a archivos';

  @override
  String get vaultAccessHint =>
      'Para guardar notas en una carpeta normal, Android pide «Acceso a todos los archivos», pero Stowa solo toca su carpeta.';

  @override
  String get vaultAccessGrant => 'Abrir ajustes';

  @override
  String get vaultAccessDenied =>
      'Sin acceso a archivos, la bóveda en la memoria del teléfono no funciona';

  @override
  String vaultMoving(int done, int total) {
    return 'Moviendo: $done de $total';
  }

  @override
  String vaultBuilding(int done, int total) {
    return 'Creando el índice: $done de $total';
  }

  @override
  String vaultMoveFailed(int count) {
    return 'No se movió todo, faltan: $count. Las notas siguen donde estaban.';
  }

  @override
  String get vaultMissingTitle => 'No se encuentra la bóveda';

  @override
  String vaultMissingHint(String path) {
    return 'La carpeta $path no está o Stowa perdió el acceso a archivos. Las notas de la app están a salvo.';
  }

  @override
  String get vaultGrantAccess => 'Dar acceso';

  @override
  String get vaultChooseAgain => 'Elegir carpeta';

  @override
  String get vaultSection => 'Bóveda';

  @override
  String get vaultFolder => 'Carpeta';

  @override
  String get vaultInsideApp => 'Dentro de la app';

  @override
  String get vaultMoveTo => 'Mover a otra carpeta';

  @override
  String get vaultRebuild => 'Rehacer el índice';

  @override
  String get vaultSettingHint =>
      'Las notas son archivos .md normales que también abre Obsidian.';

  @override
  String get vaultMoved => 'Bóveda movida';

  @override
  String get vaultRebuilt => 'Índice rehecho';

  @override
  String vaultSyncing(int done, int total) {
    return 'Sincronizando notas $done de $total';
  }

  @override
  String repeatIn(String folder, String date) {
    return 'La misma está en la carpeta «$folder» desde el $date';
  }

  @override
  String repeatNoFolder(String date) {
    return 'La misma está sin carpeta desde el $date';
  }

  @override
  String get settingsImport => 'Importar';

  @override
  String get importTelegram => 'Desde Telegram';

  @override
  String get importTelegramHint =>
      'Elige la carpeta de exportación de «Mensajes guardados» de Telegram Desktop.';

  @override
  String importProgress(int done, int total) {
    return 'Importando $done de $total';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas importadas',
      one: '$count nota importada',
    );
    return '$_temp0';
  }

  @override
  String importRepeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ya estaban',
      one: '$count ya estaba',
    );
    return '$_temp0';
  }

  @override
  String get importNotTelegram =>
      'En esta carpeta no hay exportación de Telegram: falta messages.html o result.json';

  @override
  String importMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos quedaron fuera de la exportación',
      one: '$count archivo quedó fuera de la exportación',
    );
    return '$_temp0 — activa los archivos en los ajustes de exportación e importa de nuevo';
  }

  @override
  String importFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas anteriores recibieron sus archivos',
      one: '$count nota anterior recibió sus archivos',
    );
    return '$_temp0';
  }

  @override
  String get returnChannel => 'Volver a lo guardado';

  @override
  String get returnWatchTitle => 'Ver más tarde';

  @override
  String returnVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '$count vídeo',
    );
    return '$_temp0';
  }

  @override
  String returnArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '$count artículo',
    );
    return '$_temp0';
  }

  @override
  String returnMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String returnAnd(String first, String second) {
    return '$first y $second';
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
      other: 'Hace $count años',
      one: 'Hace un año',
    );
    return '$_temp0';
  }

  @override
  String get returnMonthAgo => 'Hace un mes';

  @override
  String get returnWeekAgo => 'Hace una semana';

  @override
  String returnDayOne(String title) {
    return '«$title»';
  }

  @override
  String returnDayMore(String title, int count) {
    return '«$title» y $count más';
  }

  @override
  String get returnOnThisDay => 'Tal día como hoy';

  @override
  String get returnWeekTitle => 'Tu semana en Stowa';

  @override
  String returnWeekSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas esta semana',
      one: '$count nota esta semana',
    );
    return '$_temp0';
  }

  @override
  String returnWeekUnopened(int count) {
    return '$count sin abrir';
  }

  @override
  String returnWeekUnsorted(int count) {
    return '$count sin carpeta';
  }

  @override
  String get returnWeekUnopenedTitle => 'Sin abrir';

  @override
  String get returnWeekUnsortedTitle => 'Sin carpeta';

  @override
  String returnShopTitle(String shop) {
    return 'En $shop';
  }

  @override
  String returnShopMore(String items, int count) {
    return '$items y $count más';
  }

  @override
  String get returnShopping => 'Por comprar';

  @override
  String get settingsReturns => 'Notificaciones';

  @override
  String get returnWeekSetting => 'Resumen semanal';

  @override
  String get returnShoppingSetting => 'Compras cerca de la tienda';

  @override
  String get returnEveningRow => 'Por la tarde a las';

  @override
  String get returnQuietRow => 'Horas de silencio';

  @override
  String get returnWeekDayRow => 'Día del resumen';

  @override
  String get returnSettingsHint =>
      'Como mucho una notificación silenciosa al día.';

  @override
  String returnRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get returnQuietFrom => 'Silencio desde';

  @override
  String get returnQuietTo => 'Silencio hasta';

  @override
  String get returnWatchEmpty =>
      'La cola está vacía: ya viste todo lo reciente.';

  @override
  String get returnDayEmpty => 'Ningún otro año guardaste nada este día.';

  @override
  String get returnWeekEmpty => 'Esta semana no guardaste nada.';

  @override
  String get returnShoppingEmpty =>
      'Nada que comprar: las listas están marcadas.';

  @override
  String returnMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get returnsAskTitle => '¿Te recuerdo lo guardado?';

  @override
  String get returnsAskBody =>
      'Una notificación silenciosa por la tarde te recuerda lo que guardaste.';

  @override
  String get returnsAskOn => 'Activar';

  @override
  String get returnsAskLater => 'Ahora no';

  @override
  String get placeRemindHome => 'Recordar en casa';

  @override
  String get placeRemindWork => 'Recordar en el trabajo';

  @override
  String get placeRemindHere => 'Recordar aquí';

  @override
  String get placeRemindShop => 'Recordar en la tienda';

  @override
  String placeRemindAt(String place) {
    return 'Recordar en $place';
  }

  @override
  String get composerRemovePlace => 'Sin recordatorio por lugar';

  @override
  String get placesTitle => 'Lugares';

  @override
  String get placesHome => 'Casa';

  @override
  String get placesWork => 'Trabajo';

  @override
  String get placesShops => 'Tiendas';

  @override
  String get placesNotSet => 'Sin definir';

  @override
  String placesWifi(String name) {
    return 'Wi-Fi: $name';
  }

  @override
  String get placesImHome => 'Ahora estoy en casa';

  @override
  String get placesImWork => 'Ahora estoy en el trabajo';

  @override
  String get placesImShop => 'Estoy en una tienda — guardarla';

  @override
  String placesGuessHome(String name) {
    return 'Parece que tu casa es $name';
  }

  @override
  String placesGuessWork(String name) {
    return 'Parece que tu trabajo es $name';
  }

  @override
  String get placesRemove => 'Quitar';

  @override
  String get placesShopName => 'Nombre de la tienda';

  @override
  String get placesSave => 'Guardar';

  @override
  String get placesNoFix =>
      'No pude saber dónde estás. Comprueba que la ubicación esté activada y permitida para Stowa.';

  @override
  String get placesPermissionTitle => 'Hace falta la ubicación «siempre»';

  @override
  String get placesPermissionBody =>
      'Para recordarte algo en un lugar, Stowa usa tu ubicación en segundo plano, incluso con la app cerrada: permite la ubicación «siempre».';

  @override
  String get placesPermissionAllow => 'Permitir';

  @override
  String get placesHint =>
      'Escribe «recuérdame en la farmacia» y Stowa te lo recordará allí.';

  @override
  String placesShopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tiendas',
      one: '$count tienda',
    );
    return '$_temp0';
  }

  @override
  String get itemRemindTime => 'A una hora';

  @override
  String get itemPlaceChange => 'Otro lugar';

  @override
  String get placesMissingHome =>
      'Tu casa aún no está definida: Stowa te avisará cuando la definas en Lugares';

  @override
  String get placesMissingWork =>
      'Tu trabajo aún no está definido: Stowa te avisará cuando lo definas en Lugares';

  @override
  String get placesMissingShop =>
      'Aún no hay tiendas: guarda al menos una en Lugares';

  @override
  String get placeChannel => 'Recordatorios por lugar';

  @override
  String get remindPlaceNeedsAlways =>
      'Para recordarte algo en un lugar, Stowa usa tu ubicación en segundo plano, incluso con la app cerrada';

  @override
  String get lookColor => 'Color';

  @override
  String homeFoldersMore(Object count) {
    return '$count más';
  }

  @override
  String homeChecksMore(Object count) {
    return '$count más';
  }

  @override
  String get catalogTitle => 'Catálogo';

  @override
  String get catalogExpand => 'Expandir todo';

  @override
  String get catalogCollapse => 'Contraer todo';

  @override
  String get catalogOpenFolder => 'Abrir carpeta';

  @override
  String foldersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '$count carpeta',
    );
    return '$_temp0';
  }

  @override
  String readerOpen(Object count) {
    return 'Leer · $count min';
  }

  @override
  String get readerOriginal => 'Original';

  @override
  String get readerQuote => 'Cita';

  @override
  String get readerCopy => 'Copiar';

  @override
  String get readerNote => 'Nota';

  @override
  String get readerNoteHint => 'Nota para la cita';

  @override
  String get readerRemove => 'Quitar';

  @override
  String get readerRemoved => 'Cita quitada';

  @override
  String get readerGone => 'Original eliminado · copia guardada';

  @override
  String get readerNoCopy =>
      'El texto del artículo no se guardó. Puedes abrirlo en el sitio.';

  @override
  String get readerImageOff => 'Imagen no guardada';

  @override
  String get highlightsTitle => 'Citas';

  @override
  String get linkGone => 'El enlace ya no abre';

  @override
  String get deadLinksTitle => 'Enlaces rotos';

  @override
  String get deadLinksAbout =>
      'Una vez a la semana Stowa revisa tus enlaces y reúne aquí las páginas que el sitio borró.';

  @override
  String get deadLinksEmpty => 'Todos los enlaces abren';

  @override
  String get deadLinksCheck => 'Comprobar ahora';

  @override
  String get deadLinksChecking => 'Comprobando enlaces…';

  @override
  String get deadLinksKeep => 'Conservar';

  @override
  String get deadLinksDelete => 'Eliminar';

  @override
  String get deadLinksDeleted => 'Nota en la papelera';

  @override
  String deadLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no abren',
      one: '$count no abre',
    );
    return '$_temp0';
  }

  @override
  String get articleImages => 'Imágenes de artículos';

  @override
  String get articleImagesAbout =>
      'Descargar con Wi-Fi para leer artículos con imágenes sin conexión';

  @override
  String get foundInArticle => 'en el artículo';

  @override
  String get foundInQuote => 'en una cita';

  @override
  String get startOpen => 'Abrir al iniciar';

  @override
  String get startHome => 'Inicio';

  @override
  String get startLast => 'La última nota';

  @override
  String get startRandom => 'Una nota al azar';

  @override
  String get startHint =>
      'La última nota sigue donde lo dejaste, una al azar te recuerda algo guardado.';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get appearanceTheme => 'Tema';

  @override
  String get themeLight => 'Clara';

  @override
  String get themeDark => 'Oscura';

  @override
  String get themeSystem => 'Como el sistema';

  @override
  String get themeByTime => 'Según la hora';

  @override
  String themeByTimeHint(String from, String until) {
    return 'Oscura de $from a $until';
  }

  @override
  String get appearanceColor => 'Color';

  @override
  String get colorGraphite => 'Grafito';

  @override
  String get colorCustom => 'Color propio';

  @override
  String get colorFromWallpaper => 'Del fondo';

  @override
  String get colorIntensity => 'Intensidad';

  @override
  String get intensityVibrant => 'Vivo';

  @override
  String get intensityFaithful => 'Exacto';

  @override
  String get intensityHint =>
      '«Vivo» tiñe también el fondo, «Exacto» lo deja gris.';

  @override
  String get wallpaperColors => 'Colores del fondo';

  @override
  String get wallpaperColorsHint => 'El color sigue el fondo del teléfono';

  @override
  String get amoledTitle => 'Fondo negro';

  @override
  String get amoledHint => 'Negro puro para pantallas AMOLED, ahorra batería';

  @override
  String get pickerApply => 'Listo';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorAmber => 'Ámbar';

  @override
  String get colorLime => 'Lima';

  @override
  String get colorMint => 'Menta';

  @override
  String get colorTeal => 'Turquesa';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorViolet => 'Violeta';

  @override
  String get colorRose => 'Rosa';

  @override
  String get folderNewInside => 'Nueva carpeta dentro';

  @override
  String get folderMoveTo => 'Mover a…';

  @override
  String get folderMoveTop => 'Arriba del todo';

  @override
  String get folderMoveNone =>
      'No hay a dónde moverla: las carpetas se anidan hasta tres niveles';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyNow => 'Ahora';

  @override
  String get historyHint =>
      'El texto anterior se guarda cuando editas la nota tras una pausa.';

  @override
  String get historyNoChanges => 'Mismo texto';

  @override
  String get historyText => 'Texto';

  @override
  String get historyDiff => 'Con la actual';

  @override
  String get historyDiffHint =>
      'Tachado: estaba en esta versión. Resaltado: apareció después';

  @override
  String get historyRestore => 'Restaurar esta versión';

  @override
  String get historyRestored => 'Versión restaurada';

  @override
  String get sortByColor => 'Por color';

  @override
  String qrWifi(String network) {
    return 'Wi-Fi «$network»';
  }

  @override
  String get qrCopyPassword => 'Copiar la contraseña del Wi-Fi';

  @override
  String get qrPasswordCopied => 'Contraseña copiada';

  @override
  String get qrOpenLink => 'Abrir el enlace del código QR';

  @override
  String get qrCopyText => 'Copiar el texto del código QR';

  @override
  String get foundInQr => 'en un código QR';

  @override
  String documentPage(String number) {
    return 'pág. $number';
  }

  @override
  String get titleDateSetting => 'Nombre de fotos y vídeos';

  @override
  String get titleDateShot => 'Por fecha de captura';

  @override
  String get titleDateSaved => 'Por fecha de guardado';

  @override
  String get titleDateHint =>
      'Las fotos y vídeos sin descripción llevan una fecha en el nombre.';

  @override
  String get factPassword => 'Contraseña ••••••';

  @override
  String factPasswordFor(String network) {
    return 'Wi-Fi «$network» ••••••';
  }

  @override
  String get factCopyPassword => 'Copiar contraseña';

  @override
  String factCard(String last) {
    return 'Tarjeta ••$last';
  }

  @override
  String get factCopyCard => 'Copiar número de tarjeta';

  @override
  String factPromo(String code) {
    return 'Código $code';
  }

  @override
  String get factCopyPromo => 'Copiar código';

  @override
  String get factTrack => 'Seguir el paquete';

  @override
  String get factOnMap => 'Abrir en el mapa';

  @override
  String get workEndRow => 'Trabajo hasta';

  @override
  String get toChecklist => 'Como lista de la compra';

  @override
  String get toChecklistHint => 'Convertir en casillas';

  @override
  String get toChecklistDone => 'Lista de la compra lista';

  @override
  String folderTotal(String sum) {
    return 'Total $sum';
  }

  @override
  String get smartSave => 'Carpeta inteligente';

  @override
  String smartSaved(String name) {
    return 'Carpeta inteligente «$name» en la pantalla principal';
  }

  @override
  String get smartEmpty => 'Todavía nada coincide con esta búsqueda';

  @override
  String get smartDelete => 'Eliminar carpeta inteligente';

  @override
  String smartDeleted(String name) {
    return 'Carpeta «$name» eliminada, las notas siguen';
  }

  @override
  String suggestSite(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enlaces',
      one: '$count enlace',
    );
    return '$_temp0 de $site sin carpeta';
  }

  @override
  String suggestScreenshots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capturas',
      one: '$count captura',
    );
    return '$_temp0 sin carpeta';
  }

  @override
  String suggestVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '$count vídeo',
    );
    return '$_temp0 sin carpeta';
  }

  @override
  String suggestFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivo',
    );
    return '$_temp0 sin carpeta';
  }

  @override
  String suggestVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas de voz',
      one: '$count nota de voz',
    );
    return '$_temp0 sin carpeta';
  }

  @override
  String suggestSiteBody(String name) {
    return '¿Crear la carpeta «$name»? Los enlaces nuevos de este sitio irán allí solos.';
  }

  @override
  String suggestBody(String name) {
    return '¿Crear la carpeta «$name» y moverlos allí?';
  }

  @override
  String get suggestYes => 'Crear';

  @override
  String get suggestNo => 'No, gracias';

  @override
  String suggestDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '$count nota',
    );
    return 'Carpeta «$name»: $_temp0';
  }

  @override
  String get suggestScreenshotsName => 'Capturas';

  @override
  String get suggestVideosName => 'Vídeos';

  @override
  String get suggestFilesName => 'Archivos';

  @override
  String get suggestVoicesName => 'Notas de voz';

  @override
  String get ruleIfPage => 'la página es';

  @override
  String get ruleIfPriceAbove => 'precio mayor';

  @override
  String get ruleIfPriceBelow => 'precio menor';

  @override
  String get ruleValuePrice => 'Importe, p. ej. 1000';

  @override
  String rulePriceAboveValue(String value) {
    return 'más de $value';
  }

  @override
  String rulePriceBelowValue(String value) {
    return 'menos de $value';
  }

  @override
  String get ruleThenRemind => 'recordar';

  @override
  String get remindHourBefore => 'una hora antes';

  @override
  String get remindDayBefore => 'un día antes';

  @override
  String get remindWeekBefore => 'una semana antes';

  @override
  String codeWait(Object seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get codeFingerprint => 'Huella';

  @override
  String get codeErase => 'Borrar';

  @override
  String get codeDone => 'Listo';

  @override
  String get codeWrong => 'Código incorrecto';

  @override
  String get codeCreateTitle => 'Crea un código';

  @override
  String get codeRepeatTitle => 'Repite el código';

  @override
  String get codeCreateHint =>
      'De 6 a 12 cifras: si olvidas el código, las notas ocultas se pierden para siempre.';

  @override
  String get codeMismatch => 'Los códigos no coinciden, créalo de nuevo';

  @override
  String get hiddenOpenReason => 'Abrir carpetas ocultas';

  @override
  String get hiddenOpenTitle => 'Código de las carpetas ocultas';

  @override
  String get codeForgot => 'Olvidé el código';

  @override
  String get codeOldTitle => 'Código actual';

  @override
  String get codeNewTitle => 'Código nuevo';

  @override
  String get codeChanged => 'Código cambiado';

  @override
  String get codeForgetTitle => '¿Quitar el código?';

  @override
  String get codeForgetText =>
      'El bloqueo se apaga y las carpetas ocultas se borran con sus notas. No se podrán recuperar.';

  @override
  String get codeForgetAction => 'Quitar el código y borrar lo oculto';

  @override
  String folderHidden(Object name) {
    return 'La carpeta «$name» está oculta';
  }

  @override
  String folderUnhidden(Object name) {
    return 'La carpeta «$name» vuelve a verse';
  }

  @override
  String get lockReason => 'Desbloquear Stowa';

  @override
  String get lockTitle => 'Introduce el código';

  @override
  String get codeEnterTitle => 'Introduce el código';

  @override
  String get closeAfterNow => 'Al instante';

  @override
  String get closeAfterMinute => 'Tras 1 minuto';

  @override
  String closeAfterMinutes(Object minutes) {
    return 'Tras $minutes minutos';
  }

  @override
  String get privacySection => 'Privacidad';

  @override
  String get codeCreateRow => 'Crear código';

  @override
  String get appLockRow => 'Código al abrir';

  @override
  String get fingerprintRow => 'Huella dactilar';

  @override
  String get closeAfterRow => 'Volver a bloquear';

  @override
  String get hiddenCloseRow => 'Cerrar carpetas ocultas';

  @override
  String get hiddenOpenRow => 'Abrir carpetas ocultas';

  @override
  String get codeChangeRow => 'Cambiar código';

  @override
  String get privacyHint =>
      'Las carpetas ocultas están cifradas y no se pueden leer sin el código.';

  @override
  String get markdownExport => 'Exportar a Markdown';

  @override
  String get markdownNoVault => 'Primero elige la carpeta de la bóveda';

  @override
  String get markdownHiddenAsk => '¿Exportar también las carpetas ocultas?';

  @override
  String get markdownHiddenHint =>
      'Las notas ocultas quedarán como archivos normales y cualquiera que tenga esta carpeta podrá leerlas.';

  @override
  String get markdownWithoutHidden => 'Sin las ocultas';

  @override
  String get markdownWithHidden => 'Con las ocultas';

  @override
  String markdownDone(Object path) {
    return 'Exportado a $path';
  }

  @override
  String get markdownFailed => 'No se pudo escribir en esta carpeta';

  @override
  String get folderUnhide => 'Dejar de ocultar';

  @override
  String get folderHide => 'Ocultar carpeta';

  @override
  String get folderHiddenMark => 'oculta';

  @override
  String get hiddenFolders => 'Carpetas ocultas';

  @override
  String get hiddenReminder => 'Recordatorio de una carpeta oculta';

  @override
  String get aiFirst => 'La IA manda';

  @override
  String get aiFirstHint => 'El modelo también revisa lo que se ordenó sin él.';

  @override
  String get composerHintNoSearch => 'Suelta lo que sea';

  @override
  String get returnsOff => 'Desactivado';

  @override
  String get crashSetting => 'Informes de errores';

  @override
  String get crashSettingHint =>
      'El desarrollador recibe el error y el modelo del teléfono, sin notas ni nombres de archivos.';

  @override
  String get vaultInFiles => 'Archivos → Stowa';

  @override
  String get vaultFilesHint =>
      'Las notas son archivos .md normales que ves en la app Archivos.';

  @override
  String get itemDateChange => 'Cambiar fecha';

  @override
  String get itemDateNow => 'Ahora';

  @override
  String get itemDatePick => 'Elegir día y hora';

  @override
  String get itemDateChanged => 'Fecha cambiada';

  @override
  String get propertiesTitle => 'Propiedades';

  @override
  String propertiesMore(Object count) {
    return '$count más';
  }

  @override
  String get propertiesLess => 'Contraer';

  @override
  String get propertyAdd => 'Añadir propiedad';

  @override
  String get propertyNew => 'Nueva propiedad';

  @override
  String get propertyEdit => 'Propiedad';

  @override
  String get propertyNameHint => 'Nombre';

  @override
  String get propertyValueHint => 'Valor';

  @override
  String get propertyListHint => 'Un elemento por línea';

  @override
  String get propertyKindText => 'Texto';

  @override
  String get propertyKindList => 'Lista';

  @override
  String get propertyKindNumber => 'Número';

  @override
  String get propertyKindCheckbox => 'Casilla';

  @override
  String get propertyKindDate => 'Fecha';

  @override
  String get propertyNameTaken => 'Esta propiedad ya existe';

  @override
  String get propertyNumberWrong => 'Escribe un número';

  @override
  String get propertyDatePick => 'Elegir día';

  @override
  String get propertyDelete => 'Eliminar propiedad';

  @override
  String get propertyRemoved => 'Propiedad eliminada';

  @override
  String get propertyOtherHint =>
      'Este valor se cambia en el archivo de la nota.';

  @override
  String get propertyYes => 'Sí';

  @override
  String get propertyNo => 'No';

  @override
  String get lookSuggested => 'Encajan con el nombre';

  @override
  String get lookPopular => 'Frecuentes';

  @override
  String get lookAll => 'Todos los iconos';

  @override
  String get iconsNone => 'No hay ese icono, prueba otra palabra.';

  @override
  String get placeKindHome => 'Casa';

  @override
  String get placeKindWork => 'Trabajo';

  @override
  String get placeKindStudy => 'Estudios';

  @override
  String get placeKindShop => 'Tienda';

  @override
  String get placeKindPharmacy => 'Farmacia';

  @override
  String get placeKindFood => 'Cafés y restaurantes';

  @override
  String get placeKindSport => 'Deporte';

  @override
  String get placeKindGuests => 'Amigos y familia';

  @override
  String get placeKindOther => 'Otro';

  @override
  String get placeRemindStudy => 'Recordar en clase';

  @override
  String get placeRemindPharmacy => 'Recordar en la farmacia';

  @override
  String get placeRemindFood => 'Recordar en el café';

  @override
  String get placeRemindSport => 'Recordar en el gimnasio';

  @override
  String get placeRemindGuests => 'Recordar de visita';

  @override
  String get placeRemindOther => 'Recordar en el lugar';

  @override
  String placeRemindDay(String place, String day) {
    return '$place · $day';
  }

  @override
  String get dayToday => 'hoy';

  @override
  String get dayTomorrow => 'mañana';

  @override
  String get placesMissingKind =>
      'Aún no hay ese lugar: te lo recordaré cuando lo añadas en Lugares';

  @override
  String get placesAdd => 'Añadir lugar';

  @override
  String get placesEmpty =>
      'Aún no hay lugares: añade casa, trabajo, tu café favorito o un amigo.';

  @override
  String get placeNewTitle => 'Nuevo lugar';

  @override
  String get placeEditTitle => 'Lugar';

  @override
  String get placeNameHint => 'Nombre: Uni, Sasha, Andy’s';

  @override
  String get placeKindTitle => 'Qué es';

  @override
  String get placeWhereTitle => 'Dónde';

  @override
  String get placeHereNow => 'Estoy aquí ahora';

  @override
  String get placeMapHint =>
      'Mueve el mapa: el lugar está donde el punto del centro.';

  @override
  String get placeKindMore => 'Buscar o crear';

  @override
  String get placeKindSearchHint => 'Busca un tipo o pon el tuyo';

  @override
  String placeKindCreate(String name) {
    return 'Crear «$name»';
  }

  @override
  String get placeIcon => 'Icono';

  @override
  String get lineLanguageHint =>
      'En este idioma no entiendo la hora en palabras — escríbela en cifras: 14:30';

  @override
  String get lineLanguageHide => 'Ocultar';

  @override
  String get placeSearchHint => 'Buscar una dirección o lugar';

  @override
  String get placeSearchNone => 'No se encontró nada';

  @override
  String get placeMapEmpty =>
      'Busca la dirección o mantén pulsado el mapa para poner el punto';

  @override
  String get placeMapMove => 'Mantén pulsado el mapa para mover el punto';

  @override
  String get placePointMoved => 'Punto movido';

  @override
  String get placeNoPoint => 'Sin punto todavía';

  @override
  String get placeKindOwn => 'Tipo propio';

  @override
  String placeRadiusValue(int meters) {
    return '$meters m';
  }

  @override
  String get placeRadiusTitle => 'Radio del recordatorio';

  @override
  String get relatedInText => 'en el texto de la nota';

  @override
  String get relatedBacklink => 'enlaza aquí';

  @override
  String get relatedManual => 'enlazada a mano';

  @override
  String relatedAi(String reason) {
    return 'IA: $reason';
  }

  @override
  String get relatedAiPlain => 'enlazada por la IA';

  @override
  String get relatedUnlink => 'Quitar enlace';

  @override
  String get relatedUnlinked => 'Enlace quitado';

  @override
  String get linkAdd => 'Enlazar con una nota';

  @override
  String get linkAddShort => 'Enlace';

  @override
  String get linkSearchHint => 'Buscar una nota por palabras';

  @override
  String get linkNone => 'No hay una nota así';

  @override
  String linkAdded(String title) {
    return 'Enlazada con «$title»';
  }

  @override
  String linkMissing(String title) {
    return 'No hay una nota «$title»';
  }

  @override
  String get settingsCatalog => 'Almacenamiento';

  @override
  String get settingsLook => 'Aspecto';

  @override
  String get settingsHelpers => 'Orden y avisos';

  @override
  String get settingsCopies => 'Copias';

  @override
  String get vaultsSection => 'Bóvedas';

  @override
  String get vaultOpenNow => 'Abierta';

  @override
  String get vaultAdd => 'Añadir bóveda';

  @override
  String get vaultAddNew => 'Crear nueva';

  @override
  String get vaultAddNewHint => 'Una carpeta vacía para notas nuevas';

  @override
  String get vaultAddOpen => 'Abrir una carpeta';

  @override
  String get vaultAddOpenHint => 'Una bóveda anterior de Stowa u Obsidian';

  @override
  String get vaultsHint =>
      'Toca otra bóveda para abrirla; los recordatorios llegan solo de la abierta.';

  @override
  String get vaultFolderGone => 'No se encuentra la carpeta';

  @override
  String get vaultForget => 'Quitar de la lista';

  @override
  String get vaultForgetHint => 'Los archivos se quedan en la carpeta';

  @override
  String get vaultForgotten =>
      'Bóveda quitada de la lista; los archivos siguen ahí';

  @override
  String get vaultOpenIt => 'Abrir';

  @override
  String get vaultAlreadyOpen => 'Esta bóveda ya está abierta';

  @override
  String vaultForeignAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivo',
    );
    return 'En «$name» hay $_temp0 y ninguna nota entre ellos';
  }

  @override
  String vaultForeignMany(String name, int count) {
    return 'En «$name» hay más de $count archivos y ninguna nota entre ellos';
  }

  @override
  String get vaultForeignOpen => 'Convertirla en bóveda igualmente';

  @override
  String get vaultForeignOpenHint =>
      'Cada archivo será una nota de archivo aparte';

  @override
  String get vaultHasNotes => 'Esta carpeta ya tiene notas';

  @override
  String get vaultOpenSeparately => 'Abrir como bóveda aparte';

  @override
  String get vaultOpenSeparatelyHint => 'La actual se queda en la lista';

  @override
  String get vaultMergeHere => 'Mover aquí y unir';

  @override
  String get vaultMergeHereHint => 'Las notas de ambas quedan en una carpeta';

  @override
  String vaultSwitching(String name) {
    return 'Abriendo «$name»';
  }

  @override
  String get vaultChangeFolder => 'Cambiar carpeta';

  @override
  String vaultAllCount(int count) {
    return 'Todas las bóvedas · $count';
  }

  @override
  String get syncTitle => 'Stowa Sync';

  @override
  String get syncPaid => 'De pago';

  @override
  String get syncSoon => 'Próximamente';

  @override
  String get syncAbout =>
      'Las notas se mantendrán iguales en el móvil, la tableta y el ordenador.';

  @override
  String get syncLater =>
      'La suscripción llegará en una de las próximas actualizaciones.';

  @override
  String get syncOk => 'Entendido';

  @override
  String get itemPin => 'Fijar';

  @override
  String get itemUnpin => 'Desfijar';

  @override
  String get itemPinned => 'Fijada arriba en el inicio';

  @override
  String get itemUnpinned => 'Desfijada';

  @override
  String get homePinned => 'Fijadas';

  @override
  String homePinnedMore(Object count) {
    return '$count más';
  }

  @override
  String get homePinnedLess => 'Mostrar menos';

  @override
  String get catalogReorderHint =>
      'Mantén pulsada una carpeta y arrástrala: en este orden aparecen también en el inicio.';

  @override
  String linkCreate(Object title) {
    return 'Crear nota «$title»';
  }

  @override
  String get linkCreateAction => 'Crear';

  @override
  String homeMoreLines(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas más',
      one: '$count línea más',
    );
    return '$_temp0';
  }

  @override
  String get edgeTitle => 'A mano';

  @override
  String get edgeSwitch => 'Lomos en el borde';

  @override
  String get edgeSwitchHint =>
      'Las notas fijadas esperan en el borde de la pantalla y un toque las abre sobre cualquier app.';

  @override
  String get edgePlace => 'Dónde';

  @override
  String get edgeLook => 'Aspecto y lugar';

  @override
  String get edgeDragHint =>
      'Arrastra los lomos en el teléfono hacia arriba o abajo.';

  @override
  String get edgeLeft => 'Izquierda';

  @override
  String get edgeRight => 'Derecha';

  @override
  String get edgeHeight => 'Altura en la pantalla';

  @override
  String get edgeHigher => 'más arriba';

  @override
  String get edgeMiddle => 'en el medio';

  @override
  String get edgeLower => 'más abajo';

  @override
  String get edgeSize => 'Tamaño';

  @override
  String get edgeThin => 'finos';

  @override
  String get edgeNormal => 'normales';

  @override
  String get edgeLarge => 'grandes';

  @override
  String get edgeAlpha => 'Visibilidad';

  @override
  String get edgeHideVideo => 'Ocultar en vídeo a pantalla completa';

  @override
  String get edgeHideVideoHint =>
      'Mientras un vídeo o juego está a pantalla completa, los lomos no estorban.';

  @override
  String get edgeOff => 'Desactivado';

  @override
  String get edgeRecent => 'Recientes';

  @override
  String get edgeOpenApp => 'Abrir Stowa';

  @override
  String get edgeStick => 'Fijar como pegatina';

  @override
  String get edgeSpinesSetup => 'Ajustar los lomos';

  @override
  String get edgeUnstick => 'Quitar pegatina';

  @override
  String get edgeNearby => 'Cerca';

  @override
  String get suggestPaste => 'Pegar del portapapeles';

  @override
  String get edgeGestures => 'Gestos';

  @override
  String get edgeGestureSwipe => 'Desliza hacia abajo para escribir';

  @override
  String get edgeGestureSwipeHint => 'La línea se abre con el teclado listo.';

  @override
  String get edgeGestureHold => 'Mantén pulsado para una nota de voz';

  @override
  String get edgeGestureHoldHint =>
      'La grabación sigue sin el dedo hasta que toques Guardar.';

  @override
  String get edgeGestureDouble => 'Toca dos veces para la última nota';

  @override
  String get edgeGestureDoubleHint =>
      'Un solo toque reacciona entonces un poco más tarde.';

  @override
  String get edgeVoiceChannel => 'Grabación de voz';

  @override
  String get edgeVoiceNow => 'Grabando una nota de voz';

  @override
  String get importSummary =>
      'Telegram, Google Keep, marcadores, Obsidian, mymind';

  @override
  String get importKeep => 'Desde Google Keep';

  @override
  String get importBookmarks => 'Marcadores del navegador';

  @override
  String get importObsidian => 'Desde Obsidian';

  @override
  String get importMymind => 'Desde mymind';

  @override
  String get importScreenHint =>
      'Descomprime la exportación en el teléfono y elige su carpeta; para marcadores, el archivo .html.';

  @override
  String get importNotKeep =>
      'No hay notas de Google Keep en esta carpeta: elige la carpeta Keep de Google Takeout';

  @override
  String get importNotBookmarks =>
      'No es un archivo de marcadores: exporta los marcadores del navegador como .html';

  @override
  String get importNotObsidian => 'No hay notas .md en esta carpeta';

  @override
  String get importNotMymind => 'No hay cards.csv de mymind en esta carpeta';

  @override
  String importFilesNotFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no encontrados',
      one: '$count archivo no encontrado',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyPolicy => 'Política de privacidad';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String get feedbackRow => 'Informar de un problema';

  @override
  String get feedbackRowHint => 'Un error, una idea o una pregunta, desde aquí';

  @override
  String get supportRow => 'Escribir a soporte';

  @override
  String get feedbackKindBug => 'Error';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindQuestion => 'Pregunta';

  @override
  String get feedbackField => 'Qué pasó y qué hacías justo antes';

  @override
  String get feedbackAttach => 'Adjuntar versión y modelo del teléfono';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackHint =>
      'El mensaje nos llega a nosotros. Deja tu correo si esperas respuesta.';

  @override
  String get feedbackEmail => 'Correo para responderte, si lo quieres';

  @override
  String get feedbackSentTitle => 'Enviado, gracias';

  @override
  String feedbackSentReply(String email) {
    return 'Te responderemos a $email.';
  }

  @override
  String get feedbackSentQuiet =>
      'No dejaste correo, así que no podremos responder, pero lo leeremos.';

  @override
  String get feedbackAgain => 'Escribir otro';

  @override
  String get feedbackFailed =>
      'No se envió. Revisa tu conexión y toca otra vez.';

  @override
  String get feedbackTooMany =>
      'Demasiados mensajes desde este teléfono hoy. Prueba mañana o escribe al correo de Ajustes.';

  @override
  String get feedbackBadEmail =>
      'El correo parece incorrecto, revisa la dirección.';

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
  String get canvasDefaultName => 'Sin título';

  @override
  String get baseDefaultName => 'Sin título';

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
  String get documentNew => 'Lienzo o base';

  @override
  String get kindDrawing => 'Dibujo';

  @override
  String get kindsDrawing => 'Dibujos';

  @override
  String get drawingTexts => 'Texto del dibujo';

  @override
  String get drawingTextCopied => 'Texto copiado';

  @override
  String get drawingEditInObsidian => 'El dibujo se edita en Obsidian';

  @override
  String get drawingUnreadable =>
      'No se pudo leer el dibujo, ábrelo en Obsidian';

  @override
  String drawingTextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count textos',
      one: '$count texto',
    );
    return '$_temp0';
  }

  @override
  String get cmdCanvas => 'lienzo';

  @override
  String get cmdBase => 'base';

  @override
  String get cmdCanvasHint =>
      'Un lienzo nuevo con este nombre, se abre al momento';

  @override
  String get cmdBaseHint =>
      'Una base nueva con las notas de la carpeta, se abre al momento';

  @override
  String get baseSort => 'Ordenar';

  @override
  String get baseGroup => 'Agrupar';

  @override
  String get baseFilter => 'Filtro';

  @override
  String get baseProperties => 'Propiedades';

  @override
  String get baseSearch => 'Buscar';

  @override
  String get baseSearchHint => 'Buscar en la base';

  @override
  String get baseCreate => 'Nueva';

  @override
  String baseShown(int shown, int total) {
    return 'Mostrando $shown de $total';
  }

  @override
  String get baseSortAdd => 'Añadir orden';

  @override
  String get baseAscending => 'Ascendente';

  @override
  String get baseDescending => 'Descendente';

  @override
  String get baseGroupNone => 'Sin agrupar';

  @override
  String get baseFilterAll => 'Todas las vistas';

  @override
  String get baseFilterThis => 'Esta vista';

  @override
  String get baseFilterEmpty => 'Sin condiciones, se ven todas las notas.';

  @override
  String get baseJoinAll => 'Todas las condiciones';

  @override
  String get baseJoinAny => 'Cualquiera de las condiciones';

  @override
  String get baseJoinNone => 'Ninguna de las condiciones';

  @override
  String get baseFilterAdd => 'Añadir condición';

  @override
  String get baseFilterAddGroup => 'Añadir grupo';

  @override
  String get baseMoveToAll => 'Pasar a todas las vistas';

  @override
  String get baseMoveToThis => 'Pasar a esta vista';

  @override
  String get baseExpression => 'Expresión';

  @override
  String get baseValue => 'Valor';

  @override
  String get baseOpIs => 'es';

  @override
  String get baseOpIsNot => 'no es';

  @override
  String get baseOpContains => 'contiene';

  @override
  String get baseOpNotContains => 'no contiene';

  @override
  String get baseOpStarts => 'empieza por';

  @override
  String get baseOpEnds => 'termina en';

  @override
  String get baseOpEmpty => 'está vacío';

  @override
  String get baseOpNotEmpty => 'no está vacío';

  @override
  String get baseOpGreater => 'mayor que';

  @override
  String get baseOpAtLeast => 'al menos';

  @override
  String get baseOpLess => 'menor que';

  @override
  String get baseOpAtMost => 'como mucho';

  @override
  String get baseOpHasTag => 'tiene la etiqueta';

  @override
  String get baseOpNotHasTag => 'no tiene la etiqueta';

  @override
  String get baseOpInFolder => 'está en la carpeta';

  @override
  String get baseOpNotInFolder => 'no está en la carpeta';

  @override
  String get baseOpHasLink => 'enlaza a';

  @override
  String get baseFormulaAdd => 'Añadir fórmula';

  @override
  String get baseFormulaName => 'Nombre';

  @override
  String baseFormulaError(String what) {
    return 'No se entiende: $what';
  }

  @override
  String get baseFormulaEdit => 'Editar fórmula';

  @override
  String get baseFormulaDelete => 'Borrar fórmula';

  @override
  String get baseRename => 'Renombrar';

  @override
  String get baseRemove => 'Quitar';

  @override
  String get baseColumnHide => 'Ocultar columna';

  @override
  String get baseShownProps => 'Mostradas';

  @override
  String get baseOtherProps => 'Otras propiedades';

  @override
  String get baseSummary => 'Resumen';

  @override
  String get baseSummaryNone => 'Sin resumen';

  @override
  String get baseSumAverage => 'Media';

  @override
  String get baseSumMedian => 'Mediana';

  @override
  String get baseSumMin => 'Mínimo';

  @override
  String get baseSumMax => 'Máximo';

  @override
  String get baseSumSum => 'Suma';

  @override
  String get baseSumRange => 'Rango';

  @override
  String get baseSumStddev => 'Desviación';

  @override
  String get baseSumEarliest => 'La más antigua';

  @override
  String get baseSumLatest => 'La más reciente';

  @override
  String get baseSumChecked => 'Marcadas';

  @override
  String get baseSumUnchecked => 'Sin marcar';

  @override
  String get baseSumEmpty => 'Vacías';

  @override
  String get baseSumFilled => 'Rellenas';

  @override
  String get baseSumUnique => 'Distintas';

  @override
  String get baseViewAdd => 'Añadir vista';

  @override
  String get baseViewLayout => 'Diseño';

  @override
  String get baseViewCopy => 'Duplicar vista';

  @override
  String get baseViewDelete => 'Borrar vista';

  @override
  String get baseViewSettings => 'Ajustes de la vista';

  @override
  String get baseLayoutTable => 'Tabla';

  @override
  String get baseLayoutCards => 'Tarjetas';

  @override
  String get baseLayoutList => 'Lista';

  @override
  String get baseLayoutKanban => 'Tablero';

  @override
  String get baseLayoutMap => 'Mapa';

  @override
  String get baseLimit => 'Cuántas mostrar';

  @override
  String get baseLimitNone => 'Todas';

  @override
  String get baseImage => 'Imagen de la propiedad';

  @override
  String get baseImageNone => 'Sin imagen';

  @override
  String get baseCardSize => 'Tamaño de tarjeta';

  @override
  String get baseImageRatio => 'Proporción de imagen';

  @override
  String get baseImageFitCover => 'Recortar al marco';

  @override
  String get baseImageFitContain => 'Entera';

  @override
  String get baseKanbanNeedsGroup =>
      'Elige en «Agrupar» la propiedad para las columnas.';

  @override
  String get baseUntitled => 'Sin título';

  @override
  String get baseColExt => 'Tipo de archivo';

  @override
  String get baseSectionNotes => 'Propiedades de las notas';

  @override
  String get baseSectionFile => 'Archivo';

  @override
  String get folderCreateInside => 'Crear dentro';

  @override
  String get folderTileFolder => 'Carpeta';

  @override
  String get folderTileCanvas => 'Lienzo';

  @override
  String get folderTileBase => 'Base';

  @override
  String get folderEdit => 'Nombre y aspecto';

  @override
  String get startStow => 'Escribe lo que quieras y pulsa «Guardar».';

  @override
  String get startSearch =>
      'La misma línea busca: escribe una palabra de tu nota.';

  @override
  String get startRemind => 'Una hora en el texto ya es un recordatorio.';

  @override
  String get startFolder =>
      'El signo @ guarda la nota en una carpeta, nueva o existente.';

  @override
  String get startTag =>
      'El signo # añade una etiqueta para encontrar la nota fácilmente.';

  @override
  String get startCommands => 'El signo / abre comandos: lista, tarea, lienzo.';

  @override
  String get startTry => 'Probar';

  @override
  String get startSkip => 'Omitir';

  @override
  String get startRemindExample => 'Llamar a mamá mañana a las 10';

  @override
  String get startFolderExample => '@Compras ';

  @override
  String get startTagExample => '#idea ';

  @override
  String get lineExplainTag => 'Escribe una palabra: #idea, #trabajo';

  @override
  String get lineExplainFolder =>
      'Escribe un nombre: si existe lo elijo, si no lo creo';

  @override
  String get tipNoteBar =>
      'Abajo: recordar, etiqueta, otra carpeta y compartir.';

  @override
  String get tipLongPress =>
      'Mantén pulsada una nota o carpeta para elegir varias y borrarlas a la vez.';

  @override
  String get tipCatalog =>
      'Mantén pulsada una carpeta y arrástrala para cambiar el orden.';

  @override
  String get tipFolderMenu =>
      'Los tres puntos de arriba: carpeta dentro, lienzo, base, nombre y color.';

  @override
  String get tipSort =>
      '«Ordenar» muestra las notas de una en una y tú pones cada una en una carpeta.';

  @override
  String get tipCanvas =>
      'Toca dos veces un espacio vacío para añadir una tarjeta.';

  @override
  String get tipBase =>
      'Iconos de arriba: ordenar, grupo, filtro, columnas, buscar.';

  @override
  String get tipAiKey =>
      'La clave se obtiene de un proveedor de IA, openrouter.ai tiene modelos gratuitos.';

  @override
  String get tipEdge =>
      'Los lomos son pestañas finas en el borde de la pantalla, tira de ellas hacia dentro.';

  @override
  String get tipClose => 'Entendido';

  @override
  String get hintsToggle => 'Consejos';

  @override
  String get hintsRestart => 'Repetir el recorrido';

  @override
  String get hintsRestarted => 'El recorrido empezará en la pantalla principal';

  @override
  String get attachmentsSection => 'Adjuntos';

  @override
  String get attachmentsShared => 'En una carpeta común';

  @override
  String get attachmentsNear => 'Junto a la nota';

  @override
  String get attachmentsSub => 'En una subcarpeta junto a la nota';

  @override
  String get attachmentsRoot => 'En la raíz del almacenamiento';

  @override
  String get attachmentsHint =>
      'Se aplica a fotos y archivos nuevos, los antiguos se quedan donde están.';

  @override
  String get attachmentsWithObsidian => 'El mismo ajuste que en Obsidian';

  @override
  String get attachmentsNameLabel => 'Nombre de la carpeta';

  @override
  String get attachmentsNameBad =>
      'Ese nombre no sirve: sin punto al principio y sin «..».';

  @override
  String get attachmentsObsidianBroken =>
      'No se pueden leer los ajustes de Obsidian, la elección no se guardó.';

  @override
  String get codeCopy => 'Copiar código';

  @override
  String get codeCopied => 'Copiado';

  @override
  String codeShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar todo · $count líneas',
      one: 'Mostrar todo · $count línea',
    );
    return '$_temp0';
  }

  @override
  String get codeCollapse => 'Contraer';

  @override
  String get mdMath => 'Fórmula';

  @override
  String get mdMathNext => 'Siguiente campo de la fórmula';

  @override
  String get enterKeyTitle => 'Tecla Intro';

  @override
  String get enterNewLine => 'Nueva línea';

  @override
  String get enterStow => 'Guardar la nota';

  @override
  String get enterHint =>
      'En el campo de escritura a pantalla completa, Intro siempre empieza una línea nueva.';

  @override
  String get noticePin => 'Fijar en notificaciones';

  @override
  String get noticeUnpin => 'Quitar de notificaciones';

  @override
  String get noticePinned => 'Nota fijada en notificaciones';

  @override
  String get noticeUnpinned => 'Nota quitada de notificaciones';

  @override
  String get noticeChannel => 'Notas fijadas';

  @override
  String get noticeRemove => 'Quitar';

  @override
  String get noticeHiddenTitle => 'Nota fijada';

  @override
  String get syncOff => 'Desactivada';

  @override
  String get syncIntro =>
      'Tus notas son iguales en el teléfono y en la web, y se cifran antes de salir del dispositivo.';

  @override
  String get syncEmail => 'Correo';

  @override
  String get syncGetCode => 'Recibir código';

  @override
  String syncCodeSent(String email) {
    return 'Enviamos un código a $email';
  }

  @override
  String get syncCode => 'Código del correo';

  @override
  String get syncSignIn => 'Entrar';

  @override
  String syncResendIn(int seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get syncResend => 'Enviar el código otra vez';

  @override
  String get syncOtherEmail => 'Otro correo';

  @override
  String get syncWrongCode => 'El código es incorrecto o caducó';

  @override
  String get syncMailFailed =>
      'El correo no salió. Revisa la conexión e inténtalo de nuevo';

  @override
  String get syncNoServer => 'No hay conexión con el servidor';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncRunning => 'Sincronizando…';

  @override
  String syncLast(String time) {
    return 'Sincronizado a las $time';
  }

  @override
  String get syncInactive => 'La sincronización no está activa en esta cuenta';

  @override
  String get syncMassDelete =>
      'Desaparecieron muchos archivos a la vez, así que no se borraron en tus otros dispositivos';

  @override
  String get syncVaultUnreadable => 'No se pudo leer la carpeta de la bóveda';

  @override
  String get syncOffline =>
      'El servidor no responde. La sincronización seguirá sola';

  @override
  String get syncOtherVault => 'Se sincroniza otra bóveda';

  @override
  String get syncNoVault => 'Primero elige la carpeta de la bóveda';

  @override
  String get syncSignOut => 'Cerrar sesión';

  @override
  String get syncSignOutHint => 'Tus notas se quedan en este dispositivo.';

  @override
  String get syncStepFolder => 'Carpeta';

  @override
  String get syncStepReceive => 'Recibir';

  @override
  String get syncStepSend => 'Enviar';

  @override
  String get syncStepPlace => 'Notas';

  @override
  String get syncDoingFolder => 'Revisando la carpeta';

  @override
  String get syncDoingReceive => 'Recibiendo del servidor';

  @override
  String get syncDoingSend => 'Comparando y enviando';

  @override
  String get syncDoingPlace => 'Colocando las notas';

  @override
  String syncOf(String done, String total) {
    return '$done de $total';
  }

  @override
  String syncOfMb(String done, String total) {
    return '$done de $total MB';
  }

  @override
  String syncOfGb(String done, String total) {
    return '$done de $total GB';
  }

  @override
  String syncPassReceived(int count) {
    return 'Recibido: $count';
  }

  @override
  String syncPassSent(int count) {
    return 'Enviado: $count';
  }

  @override
  String syncPassBoth(int received, int sent) {
    return 'Recibido: $received, enviado: $sent';
  }

  @override
  String get wsSections => 'Secciones';

  @override
  String get wsHome => 'Inicio';

  @override
  String get wsFind => 'Buscar o escribir';

  @override
  String get wsSplitRight => 'Dividir a la derecha';

  @override
  String get wsSplitDown => 'Dividir hacia abajo';

  @override
  String get wsCloseTab => 'Cerrar pestaña';

  @override
  String get wsLeftDock => 'Panel izquierdo';

  @override
  String get wsRightDock => 'Panel derecho';

  @override
  String get wsYearAgo => 'Hace un año';

  @override
  String get wsKeys => 'Atajos de teclado';

  @override
  String get wsTheme => 'Cambiar tema';

  @override
  String get wsInBrowser => 'En este navegador';

  @override
  String get wsSynced => 'Sincronizado';

  @override
  String get wsSyncOff => 'Sincronización desactivada';

  @override
  String get wsGroupNav => 'Búsqueda y navegación';

  @override
  String get wsGroupNotes => 'Notas y carpetas';

  @override
  String get wsGroupTabs => 'Pestañas y ventanas';

  @override
  String get wsGroupDocks => 'Paneles y diseños';

  @override
  String get wsCmdPalette => 'Todos los comandos';

  @override
  String get wsCmdSwitch => 'Abrir nota por título';

  @override
  String get wsCmdHome => 'Ir al inicio';

  @override
  String get wsCmdNew => 'Nota nueva';

  @override
  String get wsCmdTrash => 'Mover a la papelera';

  @override
  String get wsCmdPin => 'Fijar nota';

  @override
  String get wsCmdMove => 'Mover a carpeta';

  @override
  String get wsCmdEdit => 'Editar o ver la nota';

  @override
  String get wsCmdReopen => 'Reabrir pestaña cerrada';

  @override
  String get wsCmdNext => 'Pestaña siguiente';

  @override
  String get wsCmdPrev => 'Pestaña anterior';

  @override
  String get wsCmdNextPane => 'Ventana siguiente';

  @override
  String get wsCmdPrevPane => 'Ventana anterior';

  @override
  String get wsCmdClosePane => 'Cerrar ventana';

  @override
  String get wsCmdTheme => 'Tema claro u oscuro';

  @override
  String get wsThen => 'luego';

  @override
  String get wsKeysHint =>
      'Una sola tecla sin Ctrl ni Alt funciona fuera de un campo de texto, y las teclas cuentan por su lugar en el teclado, en cualquier distribución.';

  @override
  String get wsKeysResetAll => 'Restablecer todo';

  @override
  String get wsKeysAdd => 'Añadir atajo';

  @override
  String get wsKeysPress => 'Pulsa un atajo · Esc para cancelar';

  @override
  String wsKeysTaken(String name) {
    return 'Atajo quitado de «$name»';
  }

  @override
  String get wsKeysBrowser => 'El navegador se reserva este atajo';

  @override
  String get wsKeysReset => 'Restablecer';

  @override
  String get wsKeysRemove => 'Quitar';

  @override
  String get wsChanged => 'cambiado';

  @override
  String get wsPaletteHint => 'Comando o título de nota';

  @override
  String get wsOpenNoteFirst => 'Primero abre una nota';

  @override
  String get wsAddPanel => 'Panel';

  @override
  String get wsToRight => 'Al panel derecho';

  @override
  String get wsToLeft => 'Al panel izquierdo';

  @override
  String get wsHidePanel => 'Quitar panel';

  @override
  String get wsPanelEmpty => 'Aún vacío';

  @override
  String get canvasDropHint => 'Suelta — los archivos irán al lienzo';

  @override
  String get tabBusyTitle => 'Stowa ya está abierta en otra pestaña';

  @override
  String get tabBusyHint =>
      'Dos pestañas a la vez dañarían tus notas, por eso solo funciona una.';

  @override
  String get tabBusyOpenHere => 'Abrir aquí';

  @override
  String get tabBusyWaiting => 'La otra pestaña está cerrando tus notas…';

  @override
  String backupMergeAsk(String date) {
    return '¿Añadir las notas de la copia del $date? Las actuales se quedan y los archivos con el mismo nombre se reemplazan.';
  }

  @override
  String get backupAdd => 'Añadir';

  @override
  String get copyNudgeFirst =>
      'Tus notas están solo en este navegador: guarda una copia para no perderlas.';

  @override
  String get copyNudgeStale =>
      'La copia de tus notas está desactualizada: guarda una nueva.';

  @override
  String get copyNudgeLater => 'Más tarde';

  @override
  String get storageWeak =>
      'El navegador no dio un almacenamiento fiable: tus notas pueden perderse al cerrar la pestaña.';

  @override
  String get vaultBrowserHint =>
      'Tus notas están en el almacenamiento de este navegador y no aparecen como archivos en el disco.';

  @override
  String vaultBuildingFiles(int done, int total) {
    return 'Revisando archivos: $done de $total';
  }

  @override
  String vaultBuildingExtras(int done, int total) {
    return 'Terminando el índice: $done de $total';
  }

  @override
  String get wsEmptyTitle => 'Aquí vivirán tus notas';

  @override
  String get wsEmptyBody =>
      'Suelta en la barra de abajo una idea, un enlace o un archivo, y Stowa lo ordena en carpetas.';

  @override
  String get wsEmptyWrite => 'Escribir la primera nota';

  @override
  String get wsEmptyFolder => 'Crear una carpeta';

  @override
  String get wsEmptyRestore => 'Restaurar una copia';

  @override
  String get itemPropFolder => 'Carpeta';

  @override
  String get itemPropTags => 'Etiquetas';

  @override
  String get itemPropRemind => 'Recordar';

  @override
  String get itemPropPlace => 'Lugar';

  @override
  String get itemPropCreated => 'Creada';

  @override
  String get itemPropTaken => 'Tomada';

  @override
  String get itemPropLinks => 'Enlaces';

  @override
  String get itemWriteMore => 'Añadir texto…';

  @override
  String get graphLoading => 'Colocando los enlaces…';

  @override
  String folderSubAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '$count carpeta',
    );
    return 'Las $_temp0';
  }

  @override
  String get folderSubLess => 'Mostrar menos';

  @override
  String get itemPlaceAdd => 'Añadir lugar';

  @override
  String get itemPlaceAddShort => 'Lugar';

  @override
  String get itemPlaceTitle => 'Lugar de la nota';

  @override
  String get itemPlaceShowMap => 'Ver en el mapa';

  @override
  String get itemPlacePickMap => 'Elegir en el mapa';

  @override
  String get itemPlaceRemove => 'Quitar lugar';

  @override
  String get itemPlaceRemoved => 'Lugar quitado';

  @override
  String get itemPlaceSetHere => 'Ponerlo aquí';

  @override
  String get itemPlaceMapHint => 'Mueve el mapa, el alfiler marca el lugar';

  @override
  String get placesNoFixBrowser =>
      'No se pudo saber dónde estás. Comprueba que el navegador permite a Stowa usar la ubicación.';

  @override
  String get rulesTab => 'Reglas';

  @override
  String get tagsIntro =>
      'Una etiqueta por encima de las carpetas: escribe #palabra en la línea y encontrarás esas notas desde cualquier carpeta.';

  @override
  String get rulesIntro =>
      'Una regla ordena sola las notas nuevas: detecta una etiqueta, un sitio o una palabra y guarda la nota en una carpeta o le pone una etiqueta.';

  @override
  String get rulesWhenWorks =>
      'Las reglas se aplican a notas nuevas y no tocan lo que ordenaste tú.';

  @override
  String get rulesEmpty =>
      'Aún no hay reglas: empieza con un ejemplo de abajo.';

  @override
  String get rulesExamples => 'Ejemplos';

  @override
  String ruleWhenTag(String tag) {
    return 'Tiene la etiqueta #$tag';
  }

  @override
  String ruleWhenSite(String site) {
    return 'Enlace de $site';
  }

  @override
  String ruleWhenWord(String word) {
    return 'El texto contiene «$word»';
  }

  @override
  String ruleWhenKind(String kind) {
    return 'Tipo de nota: $kind';
  }

  @override
  String ruleWhenPage(String page) {
    return 'Página: $page';
  }

  @override
  String ruleWhenPriceAbove(String value) {
    return 'Precio mayor de $value';
  }

  @override
  String ruleWhenPriceBelow(String value) {
    return 'Precio menor de $value';
  }

  @override
  String ruleDoFolder(String folder) {
    return 'a la carpeta «$folder»';
  }

  @override
  String ruleDoTag(String tag) {
    return 'poner la etiqueta #$tag';
  }

  @override
  String ruleDoRemind(String when) {
    return 'recordar $when';
  }

  @override
  String get ruleCondTag => 'Tiene una etiqueta';

  @override
  String get ruleCondTagHint => 'Pusiste una #etiqueta al escribir';

  @override
  String get ruleCondSite => 'Enlace de un sitio';

  @override
  String get ruleCondSiteHint => 'Por ejemplo, vídeos de youtube.com';

  @override
  String get ruleCondWord => 'Palabra en el texto';

  @override
  String get ruleCondWordHint => 'Por ejemplo, «comprar» o «receta»';

  @override
  String get ruleCondKind => 'Tipo de nota';

  @override
  String get ruleCondKindHint => 'Foto, vídeo, nota de voz, archivo o enlace';

  @override
  String get ruleCondPage => 'Tipo de página';

  @override
  String get ruleCondPageHint =>
      'Un enlace a una receta, producto, evento o película';

  @override
  String get ruleCondPriceAbove => 'Precio mayor';

  @override
  String get ruleCondPriceAboveHint => 'La nota tiene un importe mayor';

  @override
  String get ruleCondPriceBelow => 'Precio menor';

  @override
  String get ruleCondPriceBelowHint => 'La nota tiene un importe menor';

  @override
  String get ruleActFolder => 'Guardar en carpeta';

  @override
  String get ruleActFolderHint => 'La nota va directa a esa carpeta';

  @override
  String get ruleActTag => 'Poner etiqueta';

  @override
  String get ruleActTagHint => 'La nota recibe una etiqueta';

  @override
  String get ruleActRemind => 'Recordar antes';

  @override
  String get ruleActRemindHint => 'Solo eventos: antes de que empiecen';

  @override
  String get ruleStepWhen => 'Cuando';

  @override
  String get ruleStepDo => 'Qué hacer';

  @override
  String get ruleFolderPick => 'Elegir carpeta';

  @override
  String get ruleSaveButton => 'Guardar regla';

  @override
  String get ruleValueTagHint => 'por ejemplo, trabajo';

  @override
  String get ruleValueWordHint => 'por ejemplo, comprar';

  @override
  String get ruleValueSiteHint => 'por ejemplo, youtube.com';

  @override
  String get ruleExampleVideoTag => 'video';

  @override
  String get ruleExampleBuyWord => 'comprar';

  @override
  String get ruleExampleShoppingTag => 'compras';

  @override
  String get tagFolderRow => 'Guardar en carpeta';

  @override
  String get tagFolderNone => 'No guardar';

  @override
  String get tagFolderHint =>
      'Es una regla: puedes verla y apagarla en la pestaña «Reglas».';

  @override
  String get tagPinHint =>
      'La etiqueta aparece en la fila de arriba del inicio';

  @override
  String numberPadRange(String min, String max) {
    return 'De $min a $max';
  }

  @override
  String get numberPadOpen => 'Escribir un número';

  @override
  String tagShowNotes(String tag) {
    return 'Notas con #$tag';
  }

  @override
  String get panelHint =>
      'Las notas y la búsqueda pasan por la pestaña de Stowa abierta.';

  @override
  String get panelEmpty =>
      'Escribe una idea o busca una nota: la línea hace las dos cosas.';

  @override
  String get panelLocked =>
      'La búsqueda está bloqueada por el código de entrada; puedes seguir escribiendo.';

  @override
  String get panelOpened => 'Abierta en la pestaña de Stowa';

  @override
  String get panelSaved => 'Guardado ahora';

  @override
  String get panelWaiting => 'Esperando la pestaña de Stowa…';

  @override
  String get accountSignIn => 'Iniciar sesión';

  @override
  String get accountSignInHint => 'Si te regalaron una suscripción';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get signInTitle => 'Iniciar sesión';

  @override
  String get signInIntro =>
      'Te enviaremos un código por correo. No hace falta contraseña, y la cuenta se crea sola la primera vez que entras.';

  @override
  String get accountDelete => 'Eliminar cuenta';

  @override
  String accountDeleteAsk(String email) {
    return '¿Eliminar la cuenta $email?';
  }

  @override
  String get accountDeleteHint =>
      'Las notas de este dispositivo se quedan. Sus copias y tu suscripción se borran del servidor.';

  @override
  String get accountDeleteStorePlay =>
      'Una suscripción de Google Play no se detiene sola: cancélala en Google Play.';

  @override
  String get accountDeleteStoreApple =>
      'Una suscripción del App Store no se detiene sola: cancélala en los ajustes de tu Apple ID.';

  @override
  String get accountDeleteStoreAny =>
      'Una suscripción de Google Play o del App Store no se detiene sola: cancélala en la tienda.';

  @override
  String get accountDeleteLive =>
      'Primero cancela la renovación de la suscripción; si no, se te seguirá cobrando.';

  @override
  String get accountDeleted => 'Cuenta eliminada';

  @override
  String get subBuy => 'Suscribirme';

  @override
  String get subBuyHint =>
      'Sincronización, nube para archivos e historial de versiones';

  @override
  String subActiveUntil(String date) {
    return 'Stowa Sync hasta el $date';
  }

  @override
  String get paywallLead =>
      'Tus notas y archivos en todos tus dispositivos. En un solo dispositivo, Stowa sigue siendo gratis.';

  @override
  String get featureSync => 'Sincronización cifrada';

  @override
  String get featureSyncHint =>
      'El teléfono, la web y el ordenador ven lo mismo. Tu dispositivo lo cifra todo y, con tu propia contraseña de cifrado, nadie más que tú puede leer tus notas.';

  @override
  String get featureFiles => 'Nube para archivos';

  @override
  String get featureFilesHint =>
      'Las fotos, los vídeos y los PDF llegan a todos tus dispositivos.';

  @override
  String get featurePanel => 'Panel lateral en el navegador';

  @override
  String get featurePanelHint => 'Apunta y busca sin salir de la página.';

  @override
  String get featureHistory => 'Historial de versiones';

  @override
  String get featureHistoryHint =>
      'Los cambios de todos tus dispositivos se guardan en el servidor: todos durante un mes y luego el último de cada día durante un año. Ves qué cambió y recuperas cualquier versión o archivo borrado.';

  @override
  String get featureLinks => 'Notas y carpetas por enlace';

  @override
  String get featureLinksHint =>
      'Enseña una nota o una carpeta a quien quieras, sin necesidad de Stowa.';

  @override
  String get soon => 'Pronto';

  @override
  String get planMonth => 'Mes';

  @override
  String get planQuarter => '3 meses';

  @override
  String get planYear => 'Año';

  @override
  String planPerMonth(String price) {
    return '$price al mes';
  }

  @override
  String planSave(int percent) {
    return 'Ahorra un $percent %';
  }

  @override
  String get paywallContinue => 'Continuar';

  @override
  String get paywallWaiting => 'Esperando el pago';

  @override
  String get paywallWaitingHint =>
      'La página de pago se abrió en el navegador. En cuanto se complete el pago, la suscripción se activará sola.';

  @override
  String get paywallOpenAgain => 'Abrir el pago otra vez';

  @override
  String get paywallDone => 'Stowa Sync está activa';

  @override
  String paywallDoneUntil(String date) {
    return 'Hasta el $date. La sincronización ya empezó.';
  }

  @override
  String get paywallDoneButton => 'Listo';

  @override
  String get paywallFailed => 'El pago no se completó. Inténtalo de nuevo.';

  @override
  String get paywallUnavailable =>
      'Ahora no se puede pagar. Revisa la conexión e inténtalo más tarde.';

  @override
  String get paywallOwned =>
      'Esta compra pertenece a otra cuenta de Stowa. Inicia sesión en ella para usar la suscripción.';

  @override
  String get paywallRestore => 'Restaurar compra';

  @override
  String get paywallRestoreNothing => 'No hay compras que restaurar';

  @override
  String get paywallTerms => 'Condiciones';

  @override
  String get paywallPrivacy => 'Privacidad';

  @override
  String get paywallRenewDirect =>
      'La suscripción se renueva sola al final de cada periodo. Puedes cancelar la renovación cuando quieras en los ajustes de Stowa y conservas el acceso hasta el final del periodo pagado.';

  @override
  String get paywallRenewPlay =>
      'La suscripción se renueva sola al final de cada periodo y se cobra a través de Google Play. Puedes cancelarla cuando quieras en Google Play, en «Pagos y suscripciones».';

  @override
  String get paywallRenewApple =>
      'El pago se carga a tu Apple ID al confirmar la compra. La suscripción se renueva automáticamente salvo que desactives la renovación al menos 24 horas antes del final del periodo. Gestiónala en los ajustes de tu Apple ID.';

  @override
  String get subTitle => 'Suscripción';

  @override
  String get subPlan => 'Plan';

  @override
  String get subUntil => 'Activa hasta';

  @override
  String subRenewOn(String date) {
    return 'Se renueva el $date';
  }

  @override
  String subRenewOff(String date) {
    return 'Renovación cancelada, acceso hasta el $date';
  }

  @override
  String get subSourceGrant => 'Regalada por el equipo de Stowa';

  @override
  String get subSourceCard => 'Pagada con tarjeta';

  @override
  String get subSourcePlay => 'Google Play';

  @override
  String get subSourceApple => 'App Store';

  @override
  String get subTest => 'Compra de prueba';

  @override
  String get subCancel => 'Cancelar renovación';

  @override
  String subCancelAsk(String date) {
    return '¿Cancelar la renovación? Stowa Sync seguirá funcionando hasta el $date.';
  }

  @override
  String get subKeep => 'Mantener';

  @override
  String get subCancelled => 'Renovación cancelada';

  @override
  String get subManagePlay => 'Gestionar en Google Play';

  @override
  String get subManageApple => 'Gestionar en el App Store';

  @override
  String get syncOffer => 'La sincronización forma parte de Stowa Sync';

  @override
  String get syncOfferHint =>
      'Suscríbete y tus notas coincidirán en todos tus dispositivos.';

  @override
  String get syncHaveSub => '¿Ya tienes suscripción? Inicia sesión';

  @override
  String get panelSubLocked => 'El panel lateral forma parte de Stowa Sync';

  @override
  String get panelSubLockedHint => 'Suscríbete y el panel se abrirá.';

  @override
  String get panelSubOpen => 'Conseguir Stowa Sync';

  @override
  String get syncPasswordAsk =>
      'Tus notas están cerradas con tu contraseña de cifrado. Escríbela para abrirlas en este dispositivo.';

  @override
  String get syncPassword => 'Contraseña de cifrado';

  @override
  String get syncUnlock => 'Abrir';

  @override
  String get syncPasswordWrong => 'La contraseña no es correcta';

  @override
  String get syncOwnPassword => 'Contraseña de cifrado propia';

  @override
  String get syncOwnPasswordOn => 'Activada: solo tú puedes leer tus notas';

  @override
  String get syncOwnPasswordOff =>
      'Desactivada: en un dispositivo nuevo basta con iniciar sesión';

  @override
  String get syncOwnPasswordIntro =>
      'La llave de tus notas se cerrará con tu contraseña y nuestra copia de la llave se borrará. Nadie más que tú podrá leer tus notas, ni siquiera nosotros.';

  @override
  String get syncOwnPasswordWarn =>
      'Si olvidas la contraseña, la copia del servidor no se podrá abrir de ninguna forma. Las notas de tus dispositivos se quedan.';

  @override
  String get syncPasswordRepeat => 'Repite la contraseña';

  @override
  String get syncPasswordShort => 'Al menos 8 caracteres';

  @override
  String get syncPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get syncPasswordTurnOn => 'Activar';

  @override
  String get syncPasswordChange => 'Cambiar contraseña';

  @override
  String get syncPasswordTurnOff => 'Desactivar contraseña propia';

  @override
  String get syncPasswordOffAsk =>
      '¿Desactivar tu contraseña propia? Volveremos a guardar una copia de la llave y en un dispositivo nuevo bastará con iniciar sesión.';

  @override
  String get syncPasswordDone => 'Contraseña propia activada';

  @override
  String get syncPasswordOffDone => 'Contraseña propia desactivada';

  @override
  String get photoDownload => 'Descargar';

  @override
  String get photoSaveAs => 'Guardar como…';

  @override
  String get photoPrevious => 'Foto anterior';

  @override
  String get photoNext => 'Foto siguiente';

  @override
  String get photoFileFailed => 'No se pudo guardar la foto';

  @override
  String get canvasSnap => 'Ajustar a la cuadrícula';

  @override
  String get canvasSnapAlt => 'Ajustar a la cuadrícula. Con Alt, libre';

  @override
  String get pdfPages => 'Páginas';

  @override
  String get pdfZoomIn => 'Ampliar';

  @override
  String get pdfZoomOut => 'Reducir';

  @override
  String pdfPageOf(Object count) {
    return 'de $count';
  }

  @override
  String get pdfPage => 'Página';

  @override
  String get pdfFullScreen => 'Pantalla completa';

  @override
  String get pdfOpenApp => 'Abrir en la app';

  @override
  String get pdfOpenBrowser => 'Abrir en el navegador';

  @override
  String get pdfFailed => 'No se pudo abrir el PDF';

  @override
  String get historyLocalOnly => 'Solo en este dispositivo';

  @override
  String historyEdits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios',
      one: '$count cambio',
    );
    return '$_temp0';
  }

  @override
  String get historyChanges => 'Cambios';

  @override
  String get historyChangesHint =>
      'Tachado: lo quitó este cambio. Resaltado: lo añadió';

  @override
  String get historyCopy => 'Copiar texto';

  @override
  String get historyCopied => 'Texto de la versión copiado';

  @override
  String get historyOffline =>
      'Sin conexión con el servidor: solo se ven las copias de este dispositivo';

  @override
  String get historyPromoTitle =>
      'Todos los cambios desde todos los dispositivos';

  @override
  String get historyPromoHint =>
      'Con Stowa Sync, el historial se guarda en el servidor y lo borrado se puede recuperar.';

  @override
  String get historyEarlier => 'Mostrar anteriores';

  @override
  String historyMoved(String path) {
    return 'Estaba en: $path';
  }

  @override
  String get historyCloudHint =>
      'Los cambios de todos los dispositivos se guardan en el servidor: todos durante un mes y luego el último de cada día durante un año.';

  @override
  String get historyLoadFailed => 'No se pudo cargar la versión';

  @override
  String get historySessionOpen => 'Mostrar cambios';

  @override
  String get historySessionClose => 'Ocultar cambios';

  @override
  String get trashCloudTitle => 'En la nube';

  @override
  String get trashCloudHint =>
      'Lo borrado en cualquier dispositivo o vaciado de la papelera se guarda un año. Vuelve a su sitio.';

  @override
  String trashCloudDeleted(String date) {
    return 'Borrado $date';
  }

  @override
  String trashCloudAttachments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adjuntos',
      one: '$count adjunto',
    );
    return '$_temp0';
  }

  @override
  String trashCloudPurgeAsk(String name) {
    return '¿Borrar «$name» para siempre? El archivo y todo su historial se irán del servidor y no se podrá recuperar.';
  }

  @override
  String get trashCloudPurge => 'Borrar para siempre';

  @override
  String get trashCloudPurged => 'Borrado para siempre';

  @override
  String get trashCloudFailed => 'No funcionó: el servidor no respondió';

  @override
  String get trashCloudOffline =>
      'Sin conexión con el servidor: ahora no se ve lo borrado en la nube';

  @override
  String get syncLogTitle => 'Registro de cambios';

  @override
  String get syncLogValue => 'Qué cambió, cuándo y desde dónde';

  @override
  String get syncLogHint =>
      'Cambios de todos los dispositivos. Toca para abrir el historial de la nota.';

  @override
  String get syncLogDeleted => 'borrado';

  @override
  String get syncLogEmpty => 'Todavía no hay cambios';

  @override
  String get syncLogGone =>
      'El archivo ya no está: lo borrado vuelve desde la papelera';

  @override
  String syncCopyUntil(String date) {
    return 'La copia en la nube se guarda hasta el $date. Después el servidor la borra junto con el historial de versiones; en tus dispositivos queda todo. Renueva la suscripción y la copia se conservará.';
  }

  @override
  String subCopyUntil(String date) {
    return 'La copia en la nube se guarda hasta el $date. Renueva para que no se borre.';
  }

  @override
  String get syncCopyWarnTitle => 'Tu copia en la nube se borrará pronto';

  @override
  String syncCopyWarnBody(String date) {
    return 'El $date el servidor borrará tu copia de Stowa Sync y el historial de versiones. En tus dispositivos queda todo. Renueva para conservarlos.';
  }

  @override
  String get subOwnedTitle => 'Suscripción ya comprada';

  @override
  String subOwnedGrant(String date) {
    return 'Otorgada por el equipo de Stowa, hasta el $date';
  }

  @override
  String aiKeyProvider(String name) {
    return 'Proveedor: $name';
  }

  @override
  String get aiProviderCustom => 'Dirección propia';

  @override
  String get aiProviderCustomHint => 'Cualquier API compatible con OpenAI';

  @override
  String get aiSpeechUnavailable => 'Este proveedor no la ofrece';

  @override
  String get folderLooksHint =>
      'Toca una carpeta para cambiar su nombre, color, forma e icono.';

  @override
  String get aiStatePaused => 'En pausa';

  @override
  String get aiDisabledHint =>
      'La clave sigue guardada, las notas se ordenan sin IA.';

  @override
  String get aiPauseReasonPayment => 'La clave no tiene saldo';

  @override
  String get aiPauseReasonAuth => 'El proveedor rechazó la clave';

  @override
  String get aiPauseAdvicePayment =>
      'Recarga tu cuenta con el proveedor y reintenta.';

  @override
  String get aiPauseAdviceAuth => 'Revisa la clave o pega una nueva.';

  @override
  String get aiPauseRetry => 'Reintentar';

  @override
  String get aiPauseChangeKey => 'Cambiar clave';

  @override
  String get placeSettingHintBrowser =>
      'El lugar aparece en la nota y en el mapa, y del navegador solo sale la consulta del nombre de la calle.';

  @override
  String get crashSettingHintBrowser =>
      'El desarrollador recibe el error y el nombre del navegador, sin notas ni nombres de archivos.';

  @override
  String importReading(int done, int total) {
    return 'Leyendo la exportación: $done de $total';
  }

  @override
  String get importReadFailed =>
      'No se pudo leer la exportación: el navegador no tiene espacio.';

  @override
  String get importScreenHintBrowser =>
      'Descomprime la exportación en el ordenador y elige su carpeta; para marcadores, el archivo .html.';

  @override
  String get shareByLink => 'Compartir enlace';

  @override
  String get shareLinkNoteHint =>
      'Cualquiera con el enlace verá la nota, y tus cambios aparecerán solos.';

  @override
  String get shareLinkFolderHint =>
      'Cualquiera con el enlace verá la carpeta, y las notas nuevas aparecerán solas.';

  @override
  String get shareLinkCreating => 'Creando el enlace…';

  @override
  String get shareLinkCopy => 'Copiar';

  @override
  String get shareLinkSend => 'Enviar';

  @override
  String get shareLinkCopied => 'Enlace copiado';

  @override
  String get shareLinkRemove => 'Quitar enlace';

  @override
  String get shareLinkRemoved => 'Enlace quitado';

  @override
  String shareLinkViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abierto $count veces',
      one: 'Abierto 1 vez',
      zero: 'Aún sin abrir',
    );
    return '$_temp0';
  }

  @override
  String shareLinkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count archivos quedaron fuera: pesan más de 8 MB o el enlace superó los 30 MB',
      one: '1 archivo quedó fuera: pesa más de 8 MB o el enlace superó los 30 MB',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkSignIn =>
      'Los enlaces funcionan con Stowa Sync: inicia sesión en este dispositivo.';

  @override
  String get shareLinkOpenSync => 'Abrir Stowa Sync';

  @override
  String get shareLinkOtherVault =>
      'Puedes compartir desde la bóveda que sincroniza Stowa Sync.';

  @override
  String get shareLinkNeedSubscription =>
      'Compartir por enlace viene con la suscripción a Stowa Sync.';

  @override
  String get shareLinkHidden => 'Lo oculto no se comparte por enlace.';

  @override
  String get shareLinkDocument =>
      'Los lienzos, bases y dibujos aún no se abren por enlace.';

  @override
  String get shareLinkGone => 'Esto ya no está en la bóveda.';

  @override
  String get shareLinkOffline =>
      'Sin conexión con el servidor, revisa internet.';

  @override
  String get shareLinkTooLarge =>
      'Demasiado para un enlace: hasta 2 MB de texto y 30 MB de archivos.';

  @override
  String get shareLinkLimit =>
      'Ya tienes 10 enlaces: quita uno en Stowa Sync → Enlaces.';

  @override
  String get shareLinkFailed => 'El servidor falló, inténtalo de nuevo.';

  @override
  String get shareLinkRetry => 'Reintentar';

  @override
  String get shareLinkQr => 'Código QR del enlace';

  @override
  String get shareLinks => 'Enlaces';

  @override
  String shareLinksValue(int count, int max) {
    return '$count de $max';
  }

  @override
  String get shareLinksHint =>
      'Aquí están los enlaces de todos tus dispositivos, y uno quitado deja de abrirse al momento.';

  @override
  String get shareLinksEmpty =>
      'Aún no hay enlaces: crea uno desde el menú de una nota o carpeta.';

  @override
  String get shareLinkAbsent => 'No está en este dispositivo';

  @override
  String shareLinkDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkTerm => 'El enlace funcionará';

  @override
  String get shareLinkCreate => 'Crear enlace';

  @override
  String shareLinkUntil(String date) {
    return 'hasta el $date';
  }

  @override
  String get shareLinkExtend => 'Extender';

  @override
  String get appsTitle => 'Apps de Stowa';

  @override
  String get appsDesktop => 'Para el ordenador';

  @override
  String get appsPhone => 'Para el móvil';

  @override
  String get appsSoon => 'Pronto';

  @override
  String get appsDownload => 'Descargar';

  @override
  String get appsPage => 'Página de descarga';

  @override
  String get appsRowHint => 'Ordenador y móvil';

  @override
  String get vaultSetupHintComputer =>
      '¿No sabes qué elegir? Pulsa «Crear»: es una carpeta normal en Documentos.';

  @override
  String get vaultCreateHintComputer =>
      'Una carpeta nueva en el ordenador: tus notas se quedan aunque borres la app.';

  @override
  String get vaultInAppHintComputer =>
      'En la carpeta oculta de la app: Obsidian y otros programas no la verán.';

  @override
  String get crashSettingHintComputer =>
      'El desarrollador recibe el error y el nombre del sistema, sin notas ni nombres de archivos.';

  @override
  String get feedbackAttachComputer =>
      'Adjuntar versión y sistema del ordenador';

  @override
  String get feedbackTooManyComputer =>
      'Demasiados mensajes desde este ordenador hoy. Prueba mañana o escribe al correo de Ajustes.';

  @override
  String voiceNeedsTools(String tools) {
    return 'Para grabar notas de voz, instala $tools';
  }

  @override
  String get placesNoFixComputer =>
      'No se pudo saber dónde estás. Comprueba que los servicios de ubicación estén activados en los ajustes del sistema.';

  @override
  String backupSavedTo(String name) {
    return 'Copia guardada: $name';
  }

  @override
  String get syncKeyStoreFailed =>
      'Código aceptado, pero el teléfono no guardó el inicio de sesión en el almacén seguro. Prueba de nuevo con un código nuevo.';

  @override
  String get syncKeyStoreFailedComputer =>
      'Código aceptado, pero el inicio de sesión no se guardó: el llavero del sistema no está o está bloqueado. Desbloquéalo y pide un código nuevo.';

  @override
  String get reminderNeedsExact =>
      'Para que el recordatorio llegue al minuto, permite a Stowa poner alarmas';

  @override
  String get exactCardTitle => 'Los recordatorios pueden llegar tarde';

  @override
  String get exactCardBody =>
      'Sin permiso para alarmas, el teléfono retrasa el recordatorio unos minutos.';

  @override
  String aiConsentTitle(String name) {
    return '¿Enviar notas a $name?';
  }

  @override
  String aiConsentWhere(String host) {
    return 'La organización se hace en $host con tu propia clave.';
  }

  @override
  String get aiConsentWhat => 'Qué se envía';

  @override
  String get aiConsentNotes =>
      'Texto de las notas y transcripción de notas de voz';

  @override
  String get aiConsentLinks => 'Texto de las páginas enlazadas';

  @override
  String get aiConsentImages => 'Imágenes, si el modelo puede verlas';

  @override
  String get aiConsentKeep =>
      'Stowa no recibe ni tu clave ni tus notas: las solicitudes van desde este dispositivo directamente al proveedor.';

  @override
  String get aiConsentAllow => 'Permitir';

  @override
  String get aiConsentLater => 'Ahora no';

  @override
  String get aiStateNeedsConsent => 'Esperando permiso';

  @override
  String get itemAllActions => 'Todas las acciones';

  @override
  String get wsNoRoomToSplit => 'No hay sitio para otra ventana';

  @override
  String get aiProviderUrlInvalid =>
      'Escribe la dirección del servidor, por ejemplo https://api.example.com/v1';

  @override
  String get syncDevices => 'Dispositivos';

  @override
  String get syncDevicesHint =>
      'Aquí ves dónde tienes la sesión de Stowa Sync abierta y puedes cerrarla donde ya no la necesites.';

  @override
  String get syncDeviceThis => 'Este dispositivo';

  @override
  String syncDeviceSeen(Object date) {
    return 'Activo el $date';
  }

  @override
  String get syncDeviceUnnamed => 'Dispositivo sin nombre';

  @override
  String get syncDeviceSignOut => 'Cerrar sesión en este dispositivo';

  @override
  String get syncDevicesSignOutOthers => 'Cerrar sesión en los demás';

  @override
  String get syncDevicesRelogin =>
      'Allí tendrás que volver a entrar con un código del correo';

  @override
  String get duoPaneEmpty => 'La nota se abre aquí';

  @override
  String get settingsNotes => 'Notas';

  @override
  String get noteOpenTitle => 'Abrir notas';

  @override
  String get noteOpenEmpty => 'Las vacías para editar';

  @override
  String get noteOpenEdit => 'Siempre para editar';

  @override
  String get noteOpenRead => 'Siempre para leer';

  @override
  String get noteOpenHint =>
      'Una nota vacía espera texto; una llena se lee cómodamente.';

  @override
  String get mdParagraph => 'Texto normal';

  @override
  String mdHeadingLevel(int level) {
    return 'Título $level';
  }

  @override
  String get mdNumbered => 'Lista numerada';

  @override
  String get mdTextColor => 'Color del texto';

  @override
  String get mdHighlight => 'Resaltado';

  @override
  String get colorNone => 'Sin color';

  @override
  String get highlightNone => 'Sin resaltado';

  @override
  String get colorHint =>
      'El color se adapta al tema para que el texto se lea bien.';

  @override
  String get mdAlign => 'Alineación';

  @override
  String get alignLeft => 'A la izquierda';

  @override
  String get alignCenter => 'Centrado';

  @override
  String get alignRight => 'A la derecha';

  @override
  String get alignHint =>
      'Al editar la línea queda a la izquierda; la alineación se ve al leer y en el PDF.';

  @override
  String get itemExportPdf => 'Exportar a PDF';

  @override
  String get pdfSaved => 'PDF guardado';

  @override
  String get pdfExportFailed => 'No se pudo crear el PDF';

  @override
  String get pdfNeedsWebkit =>
      'Para el PDF hace falta WebKitGTK: sudo apt install libwebkit2gtk-4.1-0';

  @override
  String get wsCmdExportPdf => 'Exportar nota a PDF';

  @override
  String get homeLayoutTitle => 'Vista de inicio';

  @override
  String get homeLayoutStickers => 'Notas adhesivas';

  @override
  String get homeLayoutStickersAbout =>
      'Dos columnas de distinta altura, como en la web';

  @override
  String get homeLayoutChat => 'Chat contigo';

  @override
  String get homeLayoutChatAbout =>
      'Lo nuevo abajo, junto a la barra, como un chat';

  @override
  String get homeLayoutTimeline => 'Línea por días';

  @override
  String get homeLayoutTimelineAbout =>
      'Una columna con puntos de carpeta en una línea';

  @override
  String chatFiledRule(String folder) {
    return 'Guardada en «$folder» por una regla';
  }

  @override
  String chatFiledSimilar(String folder) {
    return 'Guardada en «$folder»: se parece a las anteriores';
  }

  @override
  String chatFiledAi(String folder) {
    return 'La IA la guardó en «$folder»';
  }

  @override
  String chatRemind(String when) {
    return 'Te lo recordaré $when';
  }

  @override
  String chatPinnedCount(int index, int total) {
    return '$index de $total';
  }

  @override
  String get lineClear => 'Borrar todo';

  @override
  String get lineCleared => 'Texto borrado';

  @override
  String get wsCalendar => 'Calendario';

  @override
  String get wsMoveBlock => 'Arrastrar para mover';

  @override
  String get chatPinnedAll => 'Todas las fijadas';

  @override
  String trayAddCount(int count) {
    return 'Añadir · $count';
  }

  @override
  String get themeDarkFrom => 'Oscura desde';

  @override
  String get themeLightFrom => 'Clara desde';

  @override
  String get noteSwipeTitle => 'Pasar notas';

  @override
  String get noteSwipeOlder => 'De derecha a izquierda — anterior';

  @override
  String get noteSwipeOlderAbout =>
      'De izquierda a derecha abre la siguiente nota.';

  @override
  String get noteSwipeNewer => 'De derecha a izquierda — siguiente';

  @override
  String get noteSwipeNewerAbout =>
      'De izquierda a derecha abre la nota anterior.';

  @override
  String get backdropSection => 'Fondo';

  @override
  String get backdropTitleNone => 'Sin foto';

  @override
  String get backdropTitleOwn => 'Tu foto';

  @override
  String get backdropHint =>
      'La foto queda detrás de la portada y las carpetas, las notas tienen su propio fondo.';

  @override
  String get backdropPick => 'Elegir foto';

  @override
  String get backdropChange => 'Otra foto';

  @override
  String get backdropRemove => 'Quitar';

  @override
  String get backdropDim => 'Oscurecer';

  @override
  String get backdropBlur => 'Desenfoque';

  @override
  String get backdropFailed => 'No se pudo abrir la foto, elige otra';

  @override
  String get noteBackdropTitle => 'Fondo de la nota';

  @override
  String get noteBackdropHint => 'La foto queda solo detrás de esta nota.';

  @override
  String get edgeKeepTitle => 'Para que los lomos no desaparezcan';

  @override
  String get edgeKeepHint =>
      'Con Stowa cerrada, el sistema trae de vuelta los lomos y necesita estos permisos.';

  @override
  String get edgeKeepAutostart => 'Inicio automático';

  @override
  String get edgeKeepAlarms => 'Alarmas exactas';

  @override
  String get edgeKeepBattery => 'Batería sin restricciones';

  @override
  String get edgeKeepOn => 'Activado';

  @override
  String get edgeKeepOff => 'Activar';

  @override
  String get edgeKeepCheck => 'Comprobar';

  @override
  String get cmdAsk => 'pide';

  @override
  String get cmdAskHint => 'La IA escribe notas listas según tu encargo';

  @override
  String get actionAsk => 'Hacer';

  @override
  String get askRowTitle => 'Hacer con IA';

  @override
  String get askRowOffer => 'Escribe notas nuevas o cambia las tuyas';

  @override
  String get askRowEmpty => 'Escribe qué hacer';

  @override
  String get askChip => 'Pedir a la IA';

  @override
  String get askHint => 'Haz la lista de la compra';

  @override
  String askWorking(String request) {
    return 'Haciendo: «$request»';
  }

  @override
  String askDoneOne(String title) {
    return 'Listo: «$title»';
  }

  @override
  String askDoneMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listo: $count notas',
      one: 'Listo: $count nota',
    );
    return '$_temp0';
  }

  @override
  String get askSourceReason => 'Fuente';

  @override
  String get askFailOff => 'La IA está apagada: actívala en ajustes';

  @override
  String get askFailNetwork => 'Sin conexión con el proveedor de IA';

  @override
  String get askFailAuth => 'El proveedor rechazó la clave de IA';

  @override
  String get askFailPayment => 'La clave de IA se quedó sin saldo';

  @override
  String get askFailRateLimit => 'El proveedor de IA pide esperar un minuto';

  @override
  String get askFailTimeout => 'El modelo tardó demasiado, inténtalo de nuevo';

  @override
  String get askFailServer =>
      'El proveedor de IA no respondió, inténtalo de nuevo';

  @override
  String get askFailEmpty => 'El modelo no hizo nada, dilo de otra forma';

  @override
  String askFailNothing(String query) {
    return 'No encontré notas sobre «$query»';
  }

  @override
  String get askVoiceFailed => 'No pude entender la voz';

  @override
  String get aiConsentAsks =>
      'Tus encargos a la IA, los archivos adjuntos y las notas encontradas para ellos';

  @override
  String get chartOfWeight => 'Peso';

  @override
  String get chartOfSleep => 'Sueño';

  @override
  String get chartOfSteps => 'Pasos';

  @override
  String get chartOfWater => 'Agua';

  @override
  String get chartOfPulse => 'Pulso';

  @override
  String get chartOfWorkout => 'Entrenamientos';

  @override
  String get chartOfMoney => 'Gastos';

  @override
  String get chartOfIncome => 'Ingresos';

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
  String get unitP => 'pág.';

  @override
  String get unitKcal => 'kcal';

  @override
  String get unitX => 'veces';

  @override
  String get chartPartFood => 'Comida';

  @override
  String get chartPartCafe => 'Cafés';

  @override
  String get chartPartHome => 'Hogar';

  @override
  String get chartPartTransport => 'Transporte';

  @override
  String get chartPartHealth => 'Salud';

  @override
  String get chartPartClothes => 'Ropa';

  @override
  String get chartPartFun => 'Ocio';

  @override
  String get chartPartOther => 'Otros';

  @override
  String get chartPartRun => 'Correr';

  @override
  String get chartPartGym => 'Gimnasio';

  @override
  String get chartPartYoga => 'Yoga';

  @override
  String get chartPartSwim => 'Natación';

  @override
  String get chartPartBike => 'Bicicleta';

  @override
  String get chartPartWalk => 'Paseos';

  @override
  String get chartGoalWord => 'Meta';

  @override
  String get chartTopWord => 'Máximo';

  @override
  String get chartAverageWord => 'Media';

  @override
  String chartToGoal(String value) {
    return '$value para la meta';
  }

  @override
  String get chartGoalReached => 'Meta alcanzada';

  @override
  String chartAbove(String month, String value) {
    return '$month: $value sobre la media';
  }

  @override
  String chartBelow(String month, String value) {
    return '$month: $value bajo la media';
  }

  @override
  String chartBelowYet(String month, String value) {
    return '$month: de momento $value bajo la media';
  }

  @override
  String chartMadeOf(String month) {
    return 'De qué se compuso $month';
  }

  @override
  String get chartPeriodMonth => 'Mes';

  @override
  String get chartPeriodQuarter => '3 meses';

  @override
  String get chartPeriodYear => 'Año';

  @override
  String get chartPeriodAll => 'Todo';

  @override
  String get chartTotalWord => 'en total';

  @override
  String chartWorkoutDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'entrenamientos en 16 semanas',
      one: 'entrenamiento en 16 semanas',
    );
    return '$_temp0, $week esta semana';
  }

  @override
  String chartRecordDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días en 16 semanas',
      one: 'día en 16 semanas',
    );
    return '$_temp0, $week esta semana';
  }

  @override
  String chartDayEmpty(String day) {
    return '$day: nada';
  }

  @override
  String get chartLatest => 'Últimos registros';

  @override
  String chartEmpty(String example) {
    return 'Escribe «$example» en la línea y aparecerá el primer punto';
  }

  @override
  String get chartEmptyMonth => 'Sin registros en este periodo';

  @override
  String get chartExampleWeight => 'peso 84,1';

  @override
  String get chartExampleMoney => 'taxi 120';

  @override
  String get chartExampleWorkout => 'correr 40';

  @override
  String get chartExampleSleep => 'sueño 7 h';

  @override
  String get chartExampleSteps => 'pasos 8000';

  @override
  String get chartExampleWater => 'agua 1,5 l';

  @override
  String get chartExampleIncome => 'sueldo 1500';

  @override
  String get chartMenu => 'Ajustes del gráfico';

  @override
  String get chartKindLine => 'Línea hacia la meta';

  @override
  String get chartKindRing => 'Anillo';

  @override
  String get chartKindBars => 'Barras por mes';

  @override
  String get chartKindDays => 'Calendario de días';

  @override
  String get chartNoGoal => 'Quitar meta';

  @override
  String chartCreate(String title) {
    return 'Crear gráfico: $title';
  }

  @override
  String get chartCreateHint => 'Reúne registros y se actualiza solo';

  @override
  String get startGuide => 'Qué hay dónde';

  @override
  String get guideAttach => 'Foto, cámara, archivo o enlace.';

  @override
  String get guideVoice => 'Nota de voz, cuando la línea está vacía.';

  @override
  String get guideCatalog => 'Catálogo: todas las carpetas y notas en árbol.';

  @override
  String get guideMap => 'Mapa: dónde se escribieron las notas.';

  @override
  String get guideSettings => 'Ajustes: aspecto, línea de texto, IA, código.';

  @override
  String askChangedOne(Object title) {
    return 'Cambiado: «$title»';
  }

  @override
  String askChangedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas cambiadas',
      one: '$count nota cambiada',
    );
    return '$_temp0';
  }

  @override
  String askDeletedOne(Object title) {
    return 'Eliminado: «$title»';
  }

  @override
  String askDeletedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas eliminadas',
      one: '$count nota eliminada',
    );
    return '$_temp0';
  }

  @override
  String askMissed(Object count) {
    return 'No se pudo: $count';
  }

  @override
  String get askChangesTitle => 'Qué cambió';

  @override
  String get askChangeCreated => 'Nota nueva';

  @override
  String get askChangeDeleted => 'Ahora en la papelera';

  @override
  String askDeleteAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count notas?',
      one: '¿Eliminar $count nota?',
    );
    return '$_temp0';
  }

  @override
  String get askDeleteYes => 'Eliminar';

  @override
  String get askFailMissed => 'No encontré nada que cambiar';

  @override
  String get askFailBlind =>
      'Este modelo no ve imágenes, elige otro en los ajustes de IA';

  @override
  String askFailUnreadable(String name) {
    return 'No se pudo leer «$name»';
  }

  @override
  String get askFailNoKey => 'No se puede leer la clave de IA, pégala de nuevo';

  @override
  String get aiPausedLost => 'Clasificación en pausa: pega la clave de nuevo';

  @override
  String get aiPauseReasonLost => 'La clave desapareció del dispositivo';

  @override
  String get aiPauseAdviceLost =>
      'Pégala otra vez, el proveedor y el modelo siguen ahí.';

  @override
  String get aiPauseInsertKey => 'Pegar la clave';

  @override
  String get aiKeyNotSaved =>
      'El dispositivo no guardó la clave, inténtalo de nuevo';

  @override
  String get askFailTooLong => 'Es demasiado de una vez, pídelo por partes';

  @override
  String get chartOfCalories => 'Calorías';

  @override
  String get chartOfProtein => 'Proteínas';

  @override
  String get chartOfFat => 'Grasas';

  @override
  String get chartOfCarbs => 'Carbohidratos';

  @override
  String get unitG => 'g';

  @override
  String get chartExampleCalories => 'desayuno 450 kcal';

  @override
  String get foodTitle => 'Calorías en la foto';

  @override
  String get foodPer100 => 'por 100 g';

  @override
  String foodPack(String grams) {
    return 'envase $grams g';
  }

  @override
  String foodMacros(String protein, String fat, String carbs) {
    return 'Proteínas $protein, grasas $fat, carbohidratos $carbs por 100 g';
  }

  @override
  String get foodAte => 'Me lo comí';

  @override
  String get foodAteTitle => 'Qué y cuánto comiste';

  @override
  String foodAteSave(String kcal) {
    return 'Anotar · $kcal kcal';
  }

  @override
  String get foodGrams => 'Cuántos gramos';

  @override
  String get chartOfPressure => 'Presión';

  @override
  String get chartOfPressureLow => 'Presión, mínima';

  @override
  String get photoNumbersTitle => 'Números en la foto';

  @override
  String get photoNumbersSave => 'Anotar en la nota';

  @override
  String get photoNumbersPick => 'Revisa los números';

  @override
  String get photoNumbersSaved => 'Anotado en la nota';

  @override
  String get photoRead => 'Leer la foto';

  @override
  String get photoReading => 'Leyendo la foto…';

  @override
  String get photoNothing => 'No se ven ni comida ni números en la foto';

  @override
  String get tallyAllTime => 'todo el tiempo';

  @override
  String tallyPerDay(String value) {
    return '$value al día de media';
  }

  @override
  String tallyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '$count registro',
    );
    return '$_temp0';
  }

  @override
  String get answerShow => 'Mostrar';

  @override
  String get answerNoRecords => 'No hay registros de esto';

  @override
  String get answerCheck => 'Estos números no están en tus notas, compruébalos';

  @override
  String get answerKeep => 'A una nota';

  @override
  String get askRowQuestion => 'Preguntar a la IA';

  @override
  String get askRowQuestionHint => 'Responde con tus notas';

  @override
  String get diaryTitle => 'Diario de comidas';

  @override
  String get diaryTotal => 'Total';

  @override
  String get eatenSave => 'Anotar';

  @override
  String eatenRowHint(String kcal) {
    return '$kcal · al diario de comidas';
  }

  @override
  String get chartOfMileage => 'Kilometraje';

  @override
  String get chartOfFuel => 'Gasolina';

  @override
  String get chartOfConsumption => 'Consumo de gasolina';

  @override
  String insightBelowMore(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'Los días con $cause por debajo de $value: $effect $diff más de media';
  }

  @override
  String insightBelowLess(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'Los días con $cause por debajo de $value: $effect $diff menos de media';
  }

  @override
  String insightWithMore(String cause, String effect, String diff) {
    return 'Los días con $cause: $effect $diff más de media';
  }

  @override
  String insightWithLess(String cause, String effect, String diff) {
    return 'Los días con $cause: $effect $diff menos de media';
  }

  @override
  String get chartLowWord => 'Mínimo';

  @override
  String get chartNowWord => 'Ahora';

  @override
  String get chartKindPath => 'Camino a la meta';

  @override
  String get chartKindLevels => 'Tres niveles';

  @override
  String get chartChanges => 'Cambio de cada mes';

  @override
  String chartDaysTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get chartPartEarlier => 'Antes';

  @override
  String get chartOfNote => 'Números de la nota';

  @override
  String get chartExampleNote => 'Alquiler: 300';

  @override
  String chartEmptyNote(Object example) {
    return 'Escribe «$example» en esta nota y aparecerá la primera parte';
  }

  @override
  String get chartNeedDates =>
      'El calendario necesita fechas: empieza la línea con «01.12.2026»';

  @override
  String get chartChangesRows => 'Cambio respecto a la línea anterior';

  @override
  String get chartFromNote => 'Gráfico con los números';

  @override
  String get reminderSeenAction => 'Entendido';

  @override
  String get leadOnTime => 'a la hora';

  @override
  String leadMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos antes',
      one: '$count minuto antes',
    );
    return '$_temp0';
  }

  @override
  String leadHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas antes',
      one: '$count hora antes',
    );
    return '$_temp0';
  }

  @override
  String leadDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días antes',
      one: '$count día antes',
    );
    return '$_temp0';
  }

  @override
  String leadWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas antes',
      one: '$count semana antes',
    );
    return '$_temp0';
  }

  @override
  String get leadTitle => 'Cuándo recordar';

  @override
  String get leadCustom => 'Otro tiempo';

  @override
  String get leadUnitMinutes => 'Minutos';

  @override
  String get leadUnitHours => 'Horas';

  @override
  String get leadUnitDays => 'Días';

  @override
  String get leadUnitWeeks => 'Semanas';

  @override
  String get leadSetting => 'Para eventos';

  @override
  String get leadSettingHint =>
      'Cuándo recordarte si la nota tiene hora: «corte de pelo a las 12».';

  @override
  String get chatRepliesTitle => 'Textos bajo las notas';

  @override
  String get chatRepliesHint =>
      'Mostrar en el chat dónde ha guardado Stowa cada nota.';

  @override
  String get actionToastsTitle => 'Mensajes de acciones';

  @override
  String get actionToastsHint =>
      'Aparecen abajo tras cada acción: guardado, movido, fijado.';

  @override
  String get trashKeepTitle => 'Guardar lo eliminado 30 días';

  @override
  String get trashKeepHint =>
      'La nota eliminada queda en la papelera y se puede recuperar.';

  @override
  String get trashOffHint =>
      'La papelera está desactivada: la nota eliminada se borra al momento y para siempre.';

  @override
  String get homeTopFold => 'Contraer la parte superior';

  @override
  String get homeTopUnfold => 'Expandir la parte superior';

  @override
  String get feedToNewest => 'A las notas nuevas';

  @override
  String get settingsSearch => 'Buscar en los ajustes';

  @override
  String get settingsSearchEmpty => 'No existe ese ajuste';

  @override
  String get settingsSearchEmptyHint => 'Prueba con otra palabra.';

  @override
  String get edgeLockedTitle => 'Las notas están bloqueadas con código';

  @override
  String get edgeLockedHint =>
      'Puedes escribir una nueva aquí; las demás se abren en Stowa.';

  @override
  String get edgeHiddenTitle => 'Las carpetas ocultas están abiertas';

  @override
  String get edgeHiddenHint =>
      'Ciérralas en Stowa y las notas volverán a aparecer aquí.';

  @override
  String selFoldersAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Borrar $count carpetas? Sus notas quedarán sin carpeta.',
      one: '¿Borrar $count carpeta? Sus notas quedarán sin carpeta.',
    );
    return '$_temp0';
  }

  @override
  String selNotesToTrash(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas irán a la papelera.',
      one: '$count nota irá a la papelera.',
    );
    return '$_temp0';
  }

  @override
  String selFoldersDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas borradas',
      one: '$count carpeta borrada',
    );
    return '$_temp0';
  }

  @override
  String get repeatTitle => 'Repetir';

  @override
  String get repeatNever => 'No repetir';

  @override
  String get repeatCustom => 'Otro intervalo';

  @override
  String repeatHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cada $count horas',
    );
    return '$_temp0';
  }

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cada $count días',
    );
    return '$_temp0';
  }

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cada $count semanas',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cada $count meses',
    );
    return '$_temp0';
  }

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cada $count años',
    );
    return '$_temp0';
  }

  @override
  String repeatOnDay(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'cada lunes',
      'd2': 'cada martes',
      'd3': 'cada miércoles',
      'd4': 'cada jueves',
      'd5': 'cada viernes',
      'd6': 'cada sábado',
      'other': 'cada domingo',
    });
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'entre semana';

  @override
  String get repeatWeekends => 'los fines de semana';

  @override
  String repeatMonthDay(Object days) {
    return 'cada mes, el día $days';
  }

  @override
  String get repeatMonthEnd => 'el último día del mes';

  @override
  String get repeatUnitMonths => 'Meses';

  @override
  String get repeatUnitYears => 'Años';

  @override
  String get plansTitle => 'Planes';

  @override
  String get plansOverdue => 'Atrasados';

  @override
  String get plansEarlier => 'Hace más de una semana';

  @override
  String get plansToday => 'Hoy';

  @override
  String get plansTomorrow => 'Mañana';

  @override
  String get plansByPlace => 'Por lugar';

  @override
  String get plansEmpty =>
      'Escribe «cada lunes sacar la basura» y el recordatorio aparecerá aquí.';

  @override
  String get plansClear => 'Quitar todos';

  @override
  String plansCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordatorios quitados',
      one: '$count recordatorio quitado',
    );
    return '$_temp0';
  }

  @override
  String get plansMove => 'Mover';

  @override
  String get plansMoveOnce => 'Mover solo esta vez';

  @override
  String get plansInHour => 'En una hora';

  @override
  String get plansTonight => 'Esta tarde';

  @override
  String get plansMorning => 'Mañana por la mañana';

  @override
  String get plansNextWeek => 'En una semana';

  @override
  String get plansPick => 'Elegir día y hora';

  @override
  String get repeatEachHour => 'cada hora';

  @override
  String get repeatEachDay => 'cada día';

  @override
  String get repeatEachWeek => 'cada semana';

  @override
  String get repeatEachYear => 'cada año';
}
