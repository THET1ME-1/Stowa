// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LRu extends L {
  LRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Stowa';

  @override
  String get composerHint => 'Закинь что угодно или найди';

  @override
  String get homeRecent => 'Только что';

  @override
  String get homeFolders => 'Папки';

  @override
  String get homeEmpty => 'Пока пусто. Закинь первую заметку в строку снизу.';

  @override
  String get homeNext => 'Ближайшее';

  @override
  String homeMoreToday(Object count) {
    return 'ещё $count';
  }

  @override
  String get homeReminderDone => 'Готово';

  @override
  String get homeAll => 'Все';

  @override
  String get folderNone => 'Без папки';

  @override
  String get itemSorting => 'разбираю';

  @override
  String get folderNew => 'новая';

  @override
  String remindToday(Object time) {
    return 'сегодня в $time';
  }

  @override
  String remindTomorrow(Object time) {
    return 'завтра в $time';
  }

  @override
  String remindOn(Object date, Object time) {
    return '$date в $time';
  }

  @override
  String get composerStow => 'Закинуть';

  @override
  String composerRemind(Object when) {
    return 'Напомню $when';
  }

  @override
  String get composerRemoveReminder => 'Не напоминать';

  @override
  String get composerAttach => 'Прикрепить';

  @override
  String get composerAddTag => 'Тег';

  @override
  String get composerGoesTo => 'Ляжет так';

  @override
  String get attachGallery => 'Фото и видео';

  @override
  String get attachCamera => 'Снять фото';

  @override
  String get attachFile => 'Файлы';

  @override
  String get savedToast => 'Закинул';

  @override
  String savedWithReminder(Object when) {
    return 'Закинул, напомню $when';
  }

  @override
  String get undo => 'Отменить';

  @override
  String get saveFailed => 'Не сохранилось, текст вернул в строку';

  @override
  String get removeAttachment => 'Убрать';

  @override
  String get attachGalleryHint => 'Сразу несколько';

  @override
  String get attachVideo => 'Снять видео';

  @override
  String get attachFileHint => 'Любой формат: документы, текст, архивы';

  @override
  String get attachFailed => 'Не открылось. Попробуй ещё раз';

  @override
  String get panelTags => 'Теги';

  @override
  String get panelFolders => 'Папки';

  @override
  String get panelCommands => 'Команды';

  @override
  String panelFound(int count) {
    return 'Нашлось $count';
  }

  @override
  String get panelNothing => 'Ничего не нашлось';

  @override
  String get panelSimilar => 'Уже лежит похожее';

  @override
  String get panelFresh => 'Похожего нет, это новое';

  @override
  String get filterAll => 'Всё';

  @override
  String get kindsNote => 'Заметки';

  @override
  String get kindsLink => 'Ссылки';

  @override
  String get kindsVideo => 'Видео';

  @override
  String get kindsImage => 'Фото';

  @override
  String get kindsFile => 'Файлы';

  @override
  String get kindsVoice => 'Голос';

  @override
  String get kindNote => 'заметка';

  @override
  String get kindLink => 'ссылка';

  @override
  String get kindVideo => 'видео';

  @override
  String get kindImage => 'фото';

  @override
  String get kindFile => 'файл';

  @override
  String get kindVoice => 'голосовое';

  @override
  String get foundInTranscript => 'в расшифровке';

  @override
  String get foundOnImage => 'на картинке';

  @override
  String get foundInDescription => 'в описании';

  @override
  String get dateToday => 'сегодня';

  @override
  String get dateYesterday => 'вчера';

  @override
  String get saveWhatNote => 'Закинуть';

  @override
  String get saveWhatLink => 'Ссылку';

  @override
  String get saveWhatVideo => 'Видео';

  @override
  String saveWhatPhotos(int count) {
    return '$count фото';
  }

  @override
  String saveWhatFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get saveWhatTask => 'Задача';

  @override
  String saveWhatList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Список, $count пункта',
      many: 'Список, $count пунктов',
      few: 'Список, $count пункта',
      one: 'Список, $count пункт',
    );
    return '$_temp0';
  }

  @override
  String saveInto(String what, String folder) {
    return '$what в «$folder»';
  }

  @override
  String saveNoFolder(String what) {
    return '$what, папку подберу';
  }

  @override
  String saveRemind(String when) {
    return 'Напомнить $when';
  }

  @override
  String get saveRemindBare => 'Напомнить';

  @override
  String get saveAsIs => 'Без папки, как есть';

  @override
  String saveRemindAt(String when) {
    return 'напомню $when';
  }

  @override
  String get saveRemindWhen => 'когда? допиши «завтра в 10»';

  @override
  String get savePhotosHint => 'подпись и теги можно дописать потом';

  @override
  String get reasonChosen => 'ты выбрал папку сам';

  @override
  String reasonTag(String tag) {
    return 'по тегу #$tag, без сети';
  }

  @override
  String reasonWord(String word) {
    return 'по слову «$word», без сети';
  }

  @override
  String reasonDomain(String domain) {
    return 'по ссылке на $domain, без сети';
  }

  @override
  String get reasonKind => 'по виду заметки, без сети';

  @override
  String get reasonNone => 'без папки, разложу позже';

  @override
  String get reasonAsIs => 'без разбора, как просил';

  @override
  String get actionStow => 'Закинуть';

  @override
  String get actionRemind => 'Напомнить';

  @override
  String get actionOpen => 'Открыть';

  @override
  String get actionInsert => 'Вставить';

  @override
  String get actionCreate => 'Создать';

  @override
  String get actionAppend => 'Дописать';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки',
      many: '$count заметок',
      few: '$count заметки',
      one: '$count заметка',
    );
    return '$_temp0';
  }

  @override
  String tagCreate(String name) {
    return 'Создать #$name';
  }

  @override
  String get tagCreateHint => 'иконку выберешь потом';

  @override
  String get cmdRemind => 'напомнить';

  @override
  String get cmdTask => 'задача';

  @override
  String get cmdList => 'список';

  @override
  String get cmdFind => 'найти';

  @override
  String get cmdInbox => 'входящие';

  @override
  String get cmdRemindHint => 'Скажи когда: «завтра в 10», «в пт»';

  @override
  String get cmdTaskHint => 'Ляжет с галочкой';

  @override
  String get cmdListHint => 'Каждая строка или запятая станет пунктом';

  @override
  String get cmdFindHint => 'Только искать, ничего не сохранять';

  @override
  String get cmdInboxHint => 'Положить как есть, без разбора';

  @override
  String savedInto(String folder) {
    return 'Легло в «$folder»';
  }

  @override
  String savedIntoRemind(String folder, String when) {
    return 'Легло в «$folder», напомню $when';
  }

  @override
  String appendedTo(String title) {
    return 'Дописал в «$title»';
  }

  @override
  String get voiceSaved => 'Голосовое легло';

  @override
  String get voiceTitle => 'Голосовое';

  @override
  String get voiceCancel => 'Отменить запись';

  @override
  String get voiceFold => 'Свернуть запись';

  @override
  String get voiceUnfold => 'Развернуть запись';

  @override
  String get voiceDenied => 'Нет доступа к микрофону';

  @override
  String get voiceRecord => 'Записать голосовое';

  @override
  String get suggestClip => 'Ссылка из буфера';

  @override
  String get suggestShot => 'Скриншот';

  @override
  String minutesAgo(int count) {
    return '$count мин назад';
  }

  @override
  String get justNow => 'только что';

  @override
  String get trayGallery => 'Галерея';

  @override
  String get trayCamera => 'Камера';

  @override
  String get trayFile => 'Файл';

  @override
  String get trayLink => 'Ссылка';

  @override
  String get trayVideo => 'Видео';

  @override
  String get trayAccess => 'Дай доступ к фото, и выбирать можно прямо здесь';

  @override
  String get trayAllow => 'Разрешить';

  @override
  String get tabsSection => 'Вкладки';

  @override
  String get tabCloseTitle => 'Крестик закрытия вкладки';

  @override
  String get tabCloseLeft => 'Слева';

  @override
  String get tabCloseRight => 'Справа';

  @override
  String get tabsHint => 'Двойной щелчок по вкладке тоже закрывает её.';

  @override
  String get trayPhotos => 'Фото и видео';

  @override
  String get trayPickHint => 'Выбери фото и видео из галереи';

  @override
  String get trayPickHintDesk =>
      'Выбери файлы, фото и видео или перетащи их в окно';

  @override
  String get trayPick => 'Выбрать';

  @override
  String get trayEmpty => 'В галерее пусто';

  @override
  String get trayNoLink => 'В буфере нет ссылки';

  @override
  String get fullHint => 'Пиши в Markdown, файлы прикрепляй плюсом';

  @override
  String get fullPickFolder => 'Папку подберу';

  @override
  String get fullExpand => 'На весь экран';

  @override
  String get fullCollapse => 'Свернуть';

  @override
  String get folderPickTitle => 'Куда положить';

  @override
  String get mdHeading => 'Заголовок';

  @override
  String get mdBold => 'Жирный';

  @override
  String get mdItalic => 'Курсив';

  @override
  String get mdStrike => 'Зачеркнуть';

  @override
  String get mdBullets => 'Список';

  @override
  String get mdChecklist => 'Чек-лист';

  @override
  String get mdQuote => 'Цитата';

  @override
  String get mdCode => 'Код';

  @override
  String get mdUndo => 'Отменить';

  @override
  String get mdRedo => 'Вернуть';

  @override
  String get removeChip => 'Убрать';

  @override
  String get pinTag => 'Поставить тег';

  @override
  String get itemCopy => 'Скопировать текст';

  @override
  String get itemCopied => 'Скопировал';

  @override
  String get itemDelete => 'Удалить';

  @override
  String get itemDeleted => 'Удалил';

  @override
  String get itemTranscript => 'Расшифровка';

  @override
  String get itemDescription => 'Что на картинке';

  @override
  String get itemFiles => 'Файлы';

  @override
  String itemMoved(String folder) {
    return 'Переложил в «$folder»';
  }

  @override
  String get itemSortingBadge => 'разбираю';

  @override
  String reasonName(String name) {
    return 'по имени «$name», без сети';
  }

  @override
  String reasonSimilar(String words) {
    return 'по словам «$words», без сети';
  }

  @override
  String folderCreate(String name) {
    return 'Создать папку «$name»';
  }

  @override
  String get folderCreateHint => 'иконку и форму поменяешь потом';

  @override
  String get folderBoard => 'Доска';

  @override
  String get folderList => 'Список';

  @override
  String get folderSearch => 'Искать в папке';

  @override
  String get folderMore => 'Ещё';

  @override
  String get folderRename => 'Переименовать';

  @override
  String get folderLook => 'Цвет и значок';

  @override
  String get folderDelete => 'Удалить папку';

  @override
  String get folderNameLabel => 'Имя папки';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String folderDeleteAsk(String name) {
    return 'Удалить «$name»? Заметки из неё останутся без папки.';
  }

  @override
  String get folderDeleted => 'Папка удалена';

  @override
  String get restoreAction => 'Вернуть';

  @override
  String get folderEmpty =>
      'Здесь пока пусто. Закинь что-нибудь в строку снизу — ляжет сюда.';

  @override
  String get dropHere => 'Закинуть сюда';

  @override
  String get lookIcon => 'Иконка';

  @override
  String get lookShape => 'Форма';

  @override
  String get voiceNoTranscript => 'Без расшифровки';

  @override
  String get voiceTranscribed => 'Голосовое, расшифровано';

  @override
  String get voicePlay => 'Слушать';

  @override
  String get voicePause => 'Пауза';

  @override
  String get reminderChannel => 'Напоминания';

  @override
  String get shareSaved => 'Сохранено';

  @override
  String shareInFolder(String folder) {
    return 'в папке «$folder»';
  }

  @override
  String get shareNoFolder => 'пока без папки';

  @override
  String get shareOther => 'Или в другую';

  @override
  String get shareNewFolder => 'Новая';

  @override
  String get shareAddWords => 'Добавить пару слов';

  @override
  String get shareDone => 'Готово';

  @override
  String get tagsTitle => 'Теги и папки';

  @override
  String get tagsTab => 'Теги';

  @override
  String get foldersTab => 'Папки';

  @override
  String get tagsPinned => 'На главной';

  @override
  String get tagsPinnedHint => 'Зажми и перетащи, чтобы поменять порядок';

  @override
  String get tagsAll => 'Все теги';

  @override
  String get tagsNone =>
      'Тегов пока нет. Напиши #тег в строке или создай здесь.';

  @override
  String get rulesTitle => 'Правила';

  @override
  String get rulesNone =>
      'Правил пока нет: строка раскладывает по словам, которые уже лежат в папках.';

  @override
  String get ruleNew => 'Новое правило';

  @override
  String get ruleStays => 'остаётся, где лежит';

  @override
  String get tagNew => 'Новый тег';

  @override
  String get tagEdit => 'Тег';

  @override
  String get tagNameHint => 'имя тега';

  @override
  String get iconSymbols => 'Иконки';

  @override
  String get iconEmoji => 'Эмодзи';

  @override
  String get iconImage => 'Своя картинка';

  @override
  String get iconPickImage => 'Выбрать картинку';

  @override
  String get emojiHint => 'Одно эмодзи';

  @override
  String get tagToFolder => 'Класть в папку';

  @override
  String get tagPin => 'Закрепить на главной';

  @override
  String get tagCreateButton => 'Создать тег';

  @override
  String get tagDelete => 'Удалить тег';

  @override
  String tagDeleteAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки',
      many: '$count заметок',
      few: '$count заметок',
      one: '$count заметки',
    );
    return 'Убрать тег #$name у $_temp0? Сами заметки останутся.';
  }

  @override
  String tagDeleted(String name) {
    return 'Тег #$name удалён';
  }

  @override
  String get ruleSheetTitle => 'Правило';

  @override
  String get ruleIf => 'Если';

  @override
  String get ruleThen => 'То';

  @override
  String get ruleIfTag => 'есть тег';

  @override
  String get ruleIfDomain => 'ссылка на сайт';

  @override
  String get ruleIfWord => 'есть слово';

  @override
  String get ruleIfKind => 'вид заметки';

  @override
  String get ruleThenFolder => 'в папку';

  @override
  String get ruleThenTag => 'поставить тег';

  @override
  String get ruleValueTag => 'тег без решётки';

  @override
  String get ruleValueDomain => 'tiktok.com';

  @override
  String get ruleValueWord => 'слово';

  @override
  String get ruleEnabled => 'Включено';

  @override
  String get ruleDelete => 'Удалить правило';

  @override
  String get settingsTooltip => 'Теги, папки и правила';

  @override
  String get tagAdd => 'Добавить тег';

  @override
  String get sortMode => 'Разобрать';

  @override
  String get sortSkip => 'Пропустить';

  @override
  String sortLeft(int count) {
    return 'Осталось $count';
  }

  @override
  String get sortDone => 'Всё разобрано';

  @override
  String get sortHint =>
      'Касание папки кладёт туда. Вниз — пропустить, вверх — в корзину';

  @override
  String get iconSearch => 'Найти иконку: машина, кофе, дом';

  @override
  String get itemMove => 'Переложить в папку';

  @override
  String get sortNewest => 'Сначала новые';

  @override
  String get sortOldest => 'Сначала старые';

  @override
  String get sortByName => 'По имени';

  @override
  String get sortTooltip => 'Порядок';

  @override
  String get reminderDoneAction => 'Готово';

  @override
  String get reminderSnoozeAction => 'Через час';

  @override
  String get folderPickNew => 'Новая папка';

  @override
  String get reminderCleared => 'Напоминание снято';

  @override
  String untitledPhoto(String date) {
    return 'Фото от $date';
  }

  @override
  String untitledScreenshot(String date) {
    return 'Скриншот от $date';
  }

  @override
  String untitledVideo(String date) {
    return 'Видео от $date';
  }

  @override
  String untitledAudio(String date) {
    return 'Запись от $date';
  }

  @override
  String untitledFile(String date) {
    return 'Файл от $date';
  }

  @override
  String get shareFailed =>
      'Не получилось сохранить: приложение не дало доступ';

  @override
  String get ruleDeleted => 'Правило удалено';

  @override
  String get itemEdit => 'Править';

  @override
  String get itemEditDone => 'Готово';

  @override
  String get itemTitleHint => 'Заголовок';

  @override
  String get itemBodyHint => 'Текст, списки, - [ ] дела';

  @override
  String get itemRemind => 'Напомнить';

  @override
  String get itemReminderChange => 'Другое время';

  @override
  String get itemReminderRemove => 'Убрать напоминание';

  @override
  String get itemSaved => 'Сохранено';

  @override
  String get itemMore => 'Ещё';

  @override
  String get itemAppend => 'Дописать';

  @override
  String get itemShare => 'Поделиться';

  @override
  String get itemAutosave => 'Сохраняется само';

  @override
  String itemPhotos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
    );
    return '$_temp0';
  }

  @override
  String get tagAddShort => 'Тег';

  @override
  String get itemOpenLink => 'Открыть';

  @override
  String get itemWatch => 'Смотреть';

  @override
  String get fileOpenFailed => 'Нечем открыть такой файл';

  @override
  String get linkOpenFailed => 'Не получилось открыть ссылку';

  @override
  String photoCounter(Object count, Object index) {
    return '$index из $count';
  }

  @override
  String get photoToGallery => 'В галерею';

  @override
  String get photoSaved => 'Сохранил в галерею';

  @override
  String get photoSaveFailed =>
      'Не получилось сохранить: нет доступа к галерее';

  @override
  String get photoClose => 'Закрыть';

  @override
  String get voiceSpeed => 'Скорость';

  @override
  String autoSorted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Разложил $count похожих заметки',
      many: 'Разложил $count похожих заметок',
      few: 'Разложил $count похожие заметки',
      one: 'Разложил $count похожую заметку',
    );
    return '$_temp0';
  }

  @override
  String get relatedTitle => 'Связано';

  @override
  String relatedWords(Object words) {
    return 'общее: $words';
  }

  @override
  String relatedSite(Object site) {
    return 'тот же сайт, $site';
  }

  @override
  String get relatedHide => 'Не связывать';

  @override
  String get relatedHidden => 'Больше не покажу их рядом';

  @override
  String aiSortedInto(String folder) {
    return 'Положил в «$folder»';
  }

  @override
  String get aiOtherFolder => 'Другая';

  @override
  String get aiPausedAuth => 'Разбор на паузе: ключ не принят';

  @override
  String get aiPausedPayment => 'Разбор на паузе: на ключе кончились деньги';

  @override
  String get aiPausedAction => 'Проверить ключ';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsAi => 'Разбор ИИ';

  @override
  String get aiStateOff => 'Выключен';

  @override
  String get aiStateOffHint =>
      'Вставь свой ключ, и заметки без папки разложатся сами.';

  @override
  String get aiStateOn => 'Работает';

  @override
  String aiStateWait(String time) {
    return 'Поставщик просит подождать до $time';
  }

  @override
  String aiQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки ждут разбора',
      many: '$count заметок ждут разбора',
      few: '$count заметки ждут разбора',
      one: '$count заметка ждёт разбора',
    );
    return '$_temp0';
  }

  @override
  String get aiSortNow => 'Разобрать сейчас';

  @override
  String get aiKey => 'Ключ';

  @override
  String get aiKeyNone => 'Не задан';

  @override
  String get aiKeySet => 'Задан';

  @override
  String get aiKeyPaste => 'Вставить';

  @override
  String get aiKeySave => 'Сохранить и проверить';

  @override
  String get aiKeyRemove => 'Удалить ключ';

  @override
  String get aiKeyWhere =>
      'Вставь ключ любого поставщика: Stowa узнает его по началу ключа.';

  @override
  String get aiCheckOk => 'Ключ работает';

  @override
  String get aiCheckAuth => 'Поставщик не принял ключ';

  @override
  String get aiCheckPayment => 'На ключе нет денег';

  @override
  String get aiCheckRate => 'Поставщик просит подождать';

  @override
  String get aiCheckNetwork => 'Нет связи с поставщиком';

  @override
  String get aiCheckServer => 'Поставщик ответил ошибкой';

  @override
  String get aiProvider => 'Поставщик';

  @override
  String get aiProviderHint =>
      'Адрес API, совместимого с OpenAI, а без него — OpenRouter.';

  @override
  String get aiSortModel => 'Модель разбора';

  @override
  String get aiSpeechModel => 'Расшифровка голосовых';

  @override
  String get aiSpeechOff => 'Выключена';

  @override
  String get aiModelsSearch => 'Найти модель';

  @override
  String get aiModelFree => 'бесплатная';

  @override
  String get aiModelVision => 'видит фото';

  @override
  String get aiModelsNeedKey => 'Список моделей откроется после ключа';

  @override
  String get aiModelsFailed => 'Список моделей не загрузился';

  @override
  String aiModelOwn(String name) {
    return 'Своя: «$name»';
  }

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String settingsVersion(String version) {
    return 'Stowa $version';
  }

  @override
  String get trashTitle => 'Корзина';

  @override
  String get trashEmpty => 'Корзина пуста';

  @override
  String get trashHint =>
      'Удалённое лежит здесь 30 дней, потом стирается вместе с файлами.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'сотрётся через $count дня',
      many: 'сотрётся через $count дней',
      few: 'сотрётся через $count дня',
      one: 'сотрётся через $count день',
    );
    return '$_temp0';
  }

  @override
  String trashFrom(String folder) {
    return 'из «$folder»';
  }

  @override
  String get trashPurge => 'Стереть насовсем';

  @override
  String get trashPurgeAll => 'Очистить корзину';

  @override
  String trashPurgeAllAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Стереть $count заметки насовсем? Вернуть их будет нельзя.',
      many: 'Стереть $count заметок насовсем? Вернуть их будет нельзя.',
      few: 'Стереть $count заметки насовсем? Вернуть их будет нельзя.',
      one: 'Стереть $count заметку насовсем? Вернуть её будет нельзя.',
    );
    return '$_temp0';
  }

  @override
  String trashRestored(String title) {
    return 'Вернул «$title»';
  }

  @override
  String get trashPurged => 'Стёрто насовсем';

  @override
  String get settingsData => 'Данные';

  @override
  String get backupSave => 'Сохранить копию';

  @override
  String get backupSaveHint =>
      'Все заметки, папки и файлы одним файлом, без ключа ИИ.';

  @override
  String get backupRestore => 'Восстановить из копии';

  @override
  String backupRestoreAsk(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Заменить всё копией от $date? В ней $count заметки, нынешние пропадут.',
      many:
          'Заменить всё копией от $date? В ней $count заметок, нынешние пропадут.',
      few:
          'Заменить всё копией от $date? В ней $count заметки, нынешние пропадут.',
      one:
          'Заменить всё копией от $date? В ней $count заметка, нынешние пропадут.',
    );
    return '$_temp0';
  }

  @override
  String get backupReplace => 'Заменить';

  @override
  String get backupRestored => 'Восстановлено из копии';

  @override
  String get backupNotStowa => 'Это не копия Stowa';

  @override
  String get backupTooNew =>
      'Копию сделала более новая Stowa, обнови приложение';

  @override
  String get backupFailed => 'Копия не получилась';

  @override
  String get folderNewBadge => 'новая';

  @override
  String get aiSortingNow => 'Разбираю…';

  @override
  String get aiLog => 'Журнал запросов';

  @override
  String get aiLogEmpty => 'Запросов к поставщику ещё не было';

  @override
  String get aiLogCluster => 'Новые папки из «Без папки»';

  @override
  String get aiCheckTimeout => 'Модель не ответила вовремя';

  @override
  String get tgTitle => 'Свой бот Telegram';

  @override
  String get tgNone => 'Не подключён';

  @override
  String get tgHowTo =>
      '1. Открой @BotFather в Telegram и отправь /⁠newbot.\n2. Придумай боту имя, BotFather пришлёт токен.\n3. Вставь токен сюда.\n4. Напиши своему боту что угодно: с этого момента он слушает только тебя, а всё пересланное ему ложится в Stowa.';

  @override
  String get tgConnect => 'Подключить';

  @override
  String tgOwner(String name) {
    return 'Слушает только $name';
  }

  @override
  String get tgWaitingOwner => 'Напиши боту что угодно, чтобы он запомнил тебя';

  @override
  String get tgOpenBot => 'Открыть бота';

  @override
  String get tgDisconnect => 'Отключить бота';

  @override
  String get tgBadToken => 'Telegram не принял токен';

  @override
  String get tgOffline => 'Нет связи с Telegram';

  @override
  String tgPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Забрал $count сообщения',
      many: 'Забрал $count сообщений',
      few: 'Забрал $count сообщения',
      one: 'Забрал $count сообщение',
    );
    return '$_temp0';
  }

  @override
  String get settingsOutside => 'Снаружи';

  @override
  String selCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get selClear => 'Снять выбор';

  @override
  String get selAll => 'Выбрать все';

  @override
  String get selMove => 'В папку';

  @override
  String get selTag => 'Тег';

  @override
  String get selUntag => 'Снять тег';

  @override
  String get selDelete => 'Удалить';

  @override
  String selMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Переложил $count заметки в «$folder»',
      many: 'Переложил $count заметок в «$folder»',
      few: 'Переложил $count заметки в «$folder»',
      one: 'Переложил $count заметку в «$folder»',
    );
    return '$_temp0';
  }

  @override
  String selDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалил $count заметки',
      many: 'Удалил $count заметок',
      few: 'Удалил $count заметки',
      one: 'Удалил $count заметку',
    );
    return '$_temp0';
  }

  @override
  String selTagged(String tag) {
    return 'Поставил #$tag';
  }

  @override
  String selUntagged(String tag) {
    return 'Снял #$tag';
  }

  @override
  String get tagPickTitle => 'Какой тег';

  @override
  String get folderCanvas => 'Холст';

  @override
  String get canvasFit => 'Уместить всё';

  @override
  String get canvasNote => 'Записка';

  @override
  String get canvasNoteHint => 'Что написать на холсте';

  @override
  String get graphTitle => 'Граф связей';

  @override
  String get graphEmpty =>
      'Связей пока нет. Они появятся, когда заметки начнут перекликаться словами или ИИ свяжет их сам.';

  @override
  String get graphFailed => 'Граф не построился';

  @override
  String copyPartlyFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла не сохранились: приложение не дало доступ',
      many: '$count файлов не сохранились: приложение не дало доступ',
      few: '$count файла не сохранились: приложение не дало доступ',
      one: '$count файл не сохранился: приложение не дало доступ',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Карта';

  @override
  String get mapEmpty =>
      'Пока нет заметок с местом. Новые заметки запомнят, где их сохранили, и встанут сюда.';

  @override
  String get mapWhereAmI => 'Где я';

  @override
  String get mapPlaceUnnamed => 'Место без названия';

  @override
  String get placeSetting => 'Запоминать, где сохранено';

  @override
  String get placeSettingHint =>
      'Место видно в заметке и на карте, наружу уходит только запрос названия улицы.';

  @override
  String panelLooking(Object what) {
    return 'Ищу: $what';
  }

  @override
  String get foundAtPlace => 'по месту';

  @override
  String fileSaving(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохраняю $count файлов',
      few: 'Сохраняю $count файла',
      one: 'Сохраняю файл',
    );
    return '$_temp0';
  }

  @override
  String get fileSavingHint =>
      'Приложение можно закрыть, а оригинал удалить, когда полоска пропадёт.';

  @override
  String get foundInFile => 'в файле';

  @override
  String get foundOnPage => 'на странице';

  @override
  String get foundInPhotoInfo => 'в данных фото';

  @override
  String documentSheet(Object name) {
    return 'лист «$name»';
  }

  @override
  String documentSlide(Object number) {
    return 'слайд $number';
  }

  @override
  String documentChapter(Object number) {
    return 'глава $number';
  }

  @override
  String get factCall => 'Позвонить';

  @override
  String get factWrite => 'Написать';

  @override
  String get factCopy => 'Скопировать';

  @override
  String photoTaken(Object date) {
    return 'Снято $date';
  }

  @override
  String foundInSubtitles(Object time) {
    return 'в субтитрах · $time';
  }

  @override
  String foundInChapters(Object time) {
    return 'в главах · $time';
  }

  @override
  String get foundInIngredients => 'в ингредиентах';

  @override
  String get foundAtAddress => 'по адресу';

  @override
  String get foundInHashtags => 'в хэштегах';

  @override
  String get watchFromHere => 'Смотреть с этого места';

  @override
  String get pageRecipe => 'рецепт';

  @override
  String get pageProduct => 'товар';

  @override
  String get pageEvent => 'событие';

  @override
  String get pagePlace => 'место';

  @override
  String get pageMovie => 'фильм';

  @override
  String get pageBook => 'книга';

  @override
  String get pageVideo => 'видео';

  @override
  String get pageArticle => 'статья';

  @override
  String minutesShort(Object count) {
    return '$count мин';
  }

  @override
  String servings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порций',
      few: '$count порции',
      one: '$count порция',
    );
    return '$_temp0';
  }

  @override
  String readingMinutes(Object count) {
    return '$count мин чтения';
  }

  @override
  String get inStock => 'В наличии';

  @override
  String get outOfStock => 'Нет в наличии';

  @override
  String get toShoppingList => 'В список покупок';

  @override
  String shoppingFor(Object name) {
    return 'Купить: $name';
  }

  @override
  String get shoppingReady => 'Список покупок готов';

  @override
  String get chaptersTitle => 'Главы';

  @override
  String get authorTags => 'Теги автора';

  @override
  String get pageSeries => 'сериал';

  @override
  String get pageComic => 'манга';

  @override
  String get adultSetting => 'Показывать 18+';

  @override
  String get adultSettingHint =>
      'Пока выключено, обложки и описания страниц 18+ скрыты.';

  @override
  String get adultHidden =>
      'Описание скрыто: 18+. Показ включается в настройках.';

  @override
  String get vaultSetupTitle => 'Где хранить заметки';

  @override
  String get vaultSetupHint =>
      'Не знаешь, что выбрать, — жми «Создать»: это обычная папка в телефоне.';

  @override
  String get vaultCreate => 'Создать хранилище';

  @override
  String get vaultCreateHint =>
      'Новая папка в памяти телефона: заметки останутся, даже если удалить приложение.';

  @override
  String get vaultCreateButton => 'Создать';

  @override
  String get vaultOpen => 'Открыть папку как хранилище';

  @override
  String get vaultOpenHint =>
      'Прежнее хранилище Stowa после переустановки или хранилище Obsidian.';

  @override
  String get vaultOpenButton => 'Открыть';

  @override
  String get vaultInApp => 'Хранить внутри приложения';

  @override
  String get vaultInAppHint =>
      'Без разрешений, но при удалении приложения заметки пропадут.';

  @override
  String get vaultInAppButton => 'Выбрать';

  @override
  String get vaultInAppWarning =>
      'Заметки будут лежать внутри приложения и пропадут, если его удалить. Перенести их в обычную папку можно потом в настройках.';

  @override
  String get vaultInAppConfirm => 'Хранить внутри';

  @override
  String get vaultName => 'Имя хранилища';

  @override
  String get vaultPlace => 'Где создать';

  @override
  String get vaultAccessTitle => 'Нужен доступ к файлам';

  @override
  String get vaultAccessHint =>
      'Чтобы хранить заметки в обычной папке, Android просит «Доступ ко всем файлам», но Stowa трогает только свою папку.';

  @override
  String get vaultAccessGrant => 'Открыть настройки';

  @override
  String get vaultAccessDenied =>
      'Без доступа к файлам хранилище в памяти телефона не работает';

  @override
  String vaultMoving(int done, int total) {
    return 'Переношу: $done из $total';
  }

  @override
  String vaultBuilding(int done, int total) {
    return 'Собираю указатель: $done из $total';
  }

  @override
  String vaultMoveFailed(int count) {
    return 'Перенеслось не всё, не хватает: $count. Заметки остались на прежнем месте.';
  }

  @override
  String get vaultMissingTitle => 'Хранилище не найдено';

  @override
  String vaultMissingHint(String path) {
    return 'Папки $path нет или у Stowa забрали доступ к файлам. Заметки в приложении целы.';
  }

  @override
  String get vaultGrantAccess => 'Дать доступ';

  @override
  String get vaultChooseAgain => 'Выбрать папку';

  @override
  String get vaultSection => 'Хранилище';

  @override
  String get vaultFolder => 'Папка';

  @override
  String get vaultInsideApp => 'Внутри приложения';

  @override
  String get vaultMoveTo => 'Перенести в другую папку';

  @override
  String get vaultRebuild => 'Пересобрать указатель';

  @override
  String get vaultSettingHint =>
      'Заметки лежат обычными файлами .md, их открывает и Obsidian.';

  @override
  String get vaultMoved => 'Хранилище перенесено';

  @override
  String get vaultRebuilt => 'Указатель собран';

  @override
  String vaultSyncing(int done, int total) {
    return 'Синхронизация заметок $done из $total';
  }

  @override
  String repeatIn(String folder, String date) {
    return 'Такая же лежит в папке «$folder» с $date';
  }

  @override
  String repeatNoFolder(String date) {
    return 'Такая же лежит без папки с $date';
  }

  @override
  String get settingsImport => 'Перенос';

  @override
  String get importTelegram => 'Из Telegram';

  @override
  String get importTelegramHint =>
      'Выбери папку выгрузки «Избранного» из Telegram Desktop.';

  @override
  String importProgress(int done, int total) {
    return 'Переношу $done из $total';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Перенёс $count заметки',
      many: 'Перенёс $count заметок',
      few: 'Перенёс $count заметки',
      one: 'Перенёс $count заметку',
    );
    return '$_temp0';
  }

  @override
  String importRepeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уже были',
      many: '$count уже были',
      few: '$count уже были',
      one: '$count уже была',
    );
    return '$_temp0';
  }

  @override
  String get importNotTelegram =>
      'В этой папке нет выгрузки Telegram: нужен messages.html или result.json';

  @override
  String importMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла Telegram не выгрузил',
      many: '$count файлов Telegram не выгрузил',
      few: '$count файла Telegram не выгрузил',
      one: '$count файл Telegram не выгрузил',
    );
    return '$_temp0 — включи файлы в настройках выгрузки и перенеси ещё раз';
  }

  @override
  String importFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count перенесённой раньше получили файлы',
      many: '$count перенесённых раньше получили файлы',
      few: '$count перенесённые раньше получили файлы',
      one: '$count перенесённая раньше получила файлы',
    );
    return '$_temp0';
  }

  @override
  String get returnChannel => 'Возвращение';

  @override
  String get returnWatchTitle => 'Посмотреть потом';

  @override
  String returnVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ролика',
      many: '$count роликов',
      few: '$count ролика',
      one: '$count ролик',
    );
    return '$_temp0';
  }

  @override
  String returnArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count статьи',
      many: '$count статей',
      few: '$count статьи',
      one: '$count статья',
    );
    return '$_temp0';
  }

  @override
  String returnMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String returnAnd(String first, String second) {
    return '$first и $second';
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
      other: '$count года назад',
      many: '$count лет назад',
      few: '$count года назад',
      one: 'Год назад',
    );
    return '$_temp0';
  }

  @override
  String get returnMonthAgo => 'Месяц назад';

  @override
  String get returnWeekAgo => 'Неделю назад';

  @override
  String returnDayOne(String title) {
    return '«$title»';
  }

  @override
  String returnDayMore(String title, int count) {
    return '«$title» и ещё $count';
  }

  @override
  String get returnOnThisDay => 'В этот день';

  @override
  String get returnWeekTitle => 'Неделя в Stowa';

  @override
  String returnWeekSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'За неделю $count заметки',
      many: 'За неделю $count заметок',
      few: 'За неделю $count заметки',
      one: 'За неделю $count заметка',
    );
    return '$_temp0';
  }

  @override
  String returnWeekUnopened(int count) {
    return '$count не открыты';
  }

  @override
  String returnWeekUnsorted(int count) {
    return '$count без папки';
  }

  @override
  String get returnWeekUnopenedTitle => 'Не открыты';

  @override
  String get returnWeekUnsortedTitle => 'Без папки';

  @override
  String returnShopTitle(String shop) {
    return 'В магазине «$shop»';
  }

  @override
  String returnShopMore(String items, int count) {
    return '$items и ещё $count';
  }

  @override
  String get returnShopping => 'Купить';

  @override
  String get settingsReturns => 'Уведомления';

  @override
  String get returnWeekSetting => 'Сводка недели';

  @override
  String get returnShoppingSetting => 'Покупки у магазина';

  @override
  String get returnEveningRow => 'Вечером в';

  @override
  String get returnQuietRow => 'Тихие часы';

  @override
  String get returnWeekDayRow => 'День сводки';

  @override
  String get returnSettingsHint =>
      'Не больше одного тихого уведомления в день.';

  @override
  String returnRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get returnQuietFrom => 'Тихо с';

  @override
  String get returnQuietTo => 'Тихо до';

  @override
  String get returnWatchEmpty => 'Очередь пуста: всё свежее уже посмотрено.';

  @override
  String get returnDayEmpty => 'В этот день раньше ничего не сохраняли.';

  @override
  String get returnWeekEmpty => 'За неделю ничего не сохранено.';

  @override
  String get returnShoppingEmpty => 'Покупать нечего: списки отмечены.';

  @override
  String returnMinutesShort(int count) {
    return '$count мин';
  }

  @override
  String get returnsAskTitle => 'Возвращать сохранённое?';

  @override
  String get returnsAskBody =>
      'Одно тихое уведомление вечером напомнит о сохранённом.';

  @override
  String get returnsAskOn => 'Включить';

  @override
  String get returnsAskLater => 'Не сейчас';

  @override
  String get placeRemindHome => 'Напомнить дома';

  @override
  String get placeRemindWork => 'Напомнить на работе';

  @override
  String get placeRemindHere => 'Напомнить здесь';

  @override
  String get placeRemindShop => 'Напомнить в магазине';

  @override
  String placeRemindAt(String place) {
    return 'Напомнить: $place';
  }

  @override
  String get composerRemovePlace => 'Без напоминания по месту';

  @override
  String get placesTitle => 'Места';

  @override
  String get placesHome => 'Дом';

  @override
  String get placesWork => 'Работа';

  @override
  String get placesShops => 'Магазины';

  @override
  String get placesNotSet => 'Не задано';

  @override
  String placesWifi(String name) {
    return 'Wi-Fi: $name';
  }

  @override
  String get placesImHome => 'Я сейчас дома';

  @override
  String get placesImWork => 'Я сейчас на работе';

  @override
  String get placesImShop => 'Я в магазине — запомнить';

  @override
  String placesGuessHome(String name) {
    return 'Похоже, дом — $name';
  }

  @override
  String placesGuessWork(String name) {
    return 'Похоже, работа — $name';
  }

  @override
  String get placesRemove => 'Убрать';

  @override
  String get placesShopName => 'Как назвать магазин';

  @override
  String get placesSave => 'Сохранить';

  @override
  String get placesNoFix =>
      'Не вышло узнать, где ты. Проверь, что место на телефоне включено и разрешено Stowa.';

  @override
  String get placesPermissionTitle => 'Нужно место «всегда»';

  @override
  String get placesPermissionBody =>
      'Чтобы напомнить у места, Stowa берёт местоположение в фоне, даже когда приложение закрыто: для этого разрешите место «всегда».';

  @override
  String get placesPermissionAllow => 'Разрешить';

  @override
  String get placesHint =>
      'Напишешь «буду проходить мимо аптеки» или «зайду к Саше» — Stowa напомнит у этого места.';

  @override
  String placesShopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count магазина',
      many: '$count магазинов',
      few: '$count магазина',
      one: '$count магазин',
    );
    return '$_temp0';
  }

  @override
  String get itemRemindTime => 'По времени';

  @override
  String get itemPlaceChange => 'Другое место';

  @override
  String get placesMissingHome =>
      'Дом ещё не отмечен: Stowa напомнит, когда отметишь его в «Местах»';

  @override
  String get placesMissingWork =>
      'Работа ещё не отмечена: Stowa напомнит, когда отметишь её в «Местах»';

  @override
  String get placesMissingShop =>
      'Магазинов ещё нет: отметь хотя бы один в «Местах»';

  @override
  String get placeChannel => 'Напоминания по месту';

  @override
  String get remindPlaceNeedsAlways =>
      'Чтобы напомнить у места, Stowa берёт местоположение в фоне, даже когда приложение закрыто';

  @override
  String get lookColor => 'Цвет';

  @override
  String homeFoldersMore(Object count) {
    return 'Ещё $count';
  }

  @override
  String homeChecksMore(Object count) {
    return 'ещё $count';
  }

  @override
  String get catalogTitle => 'Каталог';

  @override
  String get catalogExpand => 'Раскрыть всё';

  @override
  String get catalogCollapse => 'Свернуть всё';

  @override
  String get catalogOpenFolder => 'Открыть папку';

  @override
  String foldersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папки',
      many: '$count папок',
      few: '$count папки',
      one: '$count папка',
    );
    return '$_temp0';
  }

  @override
  String readerOpen(Object count) {
    return 'Читать · $count мин';
  }

  @override
  String get readerOriginal => 'Оригинал';

  @override
  String get readerQuote => 'Цитата';

  @override
  String get readerCopy => 'Копировать';

  @override
  String get readerNote => 'Пометка';

  @override
  String get readerNoteHint => 'Пометка к цитате';

  @override
  String get readerRemove => 'Убрать';

  @override
  String get readerRemoved => 'Цитата убрана';

  @override
  String get readerGone => 'Оригинал удалён · копия сохранена';

  @override
  String get readerNoCopy =>
      'Текст статьи не сохранился. Его можно открыть на сайте.';

  @override
  String get readerImageOff => 'Картинка не сохранена';

  @override
  String get highlightsTitle => 'Цитаты';

  @override
  String get linkGone => 'Ссылка не открывается';

  @override
  String get deadLinksTitle => 'Битые ссылки';

  @override
  String get deadLinksAbout =>
      'Раз в неделю Stowa проверяет ссылки и собирает сюда страницы, которые сайт удалил.';

  @override
  String get deadLinksEmpty => 'Все ссылки открываются';

  @override
  String get deadLinksCheck => 'Проверить сейчас';

  @override
  String get deadLinksChecking => 'Проверяю ссылки…';

  @override
  String get deadLinksKeep => 'Оставить';

  @override
  String get deadLinksDelete => 'Удалить';

  @override
  String get deadLinksDeleted => 'Заметка в корзине';

  @override
  String deadLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count не открываются',
      many: '$count не открываются',
      few: '$count не открываются',
      one: '$count не открывается',
    );
    return '$_temp0';
  }

  @override
  String get articleImages => 'Картинки статей';

  @override
  String get articleImagesAbout =>
      'Скачивать по Wi-Fi, чтобы читать статьи с картинками без сети';

  @override
  String get foundInArticle => 'в статье';

  @override
  String get foundInQuote => 'в цитате';

  @override
  String get startOpen => 'При запуске открывать';

  @override
  String get startHome => 'Главную';

  @override
  String get startLast => 'Последнюю заметку';

  @override
  String get startRandom => 'Случайную заметку';

  @override
  String get startHint =>
      'Последняя заметка вернёт туда, где остановились, случайная напомнит о сохранённом.';

  @override
  String get appearanceTitle => 'Оформление';

  @override
  String get appearanceTheme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeByTime => 'По времени суток';

  @override
  String themeByTimeHint(String from, String until) {
    return 'Тёмная с $from до $until';
  }

  @override
  String get appearanceColor => 'Цвет';

  @override
  String get colorGraphite => 'Графит';

  @override
  String get colorCustom => 'Свой цвет';

  @override
  String get colorFromWallpaper => 'Из обоев';

  @override
  String get colorIntensity => 'Насыщенность';

  @override
  String get intensityVibrant => 'Сочно';

  @override
  String get intensityFaithful => 'Точь-в-точь';

  @override
  String get intensityHint =>
      '«Сочно» подкрашивает и фон, «Точь-в-точь» оставляет его серым.';

  @override
  String get wallpaperColors => 'Цвета из обоев';

  @override
  String get wallpaperColorsHint =>
      'Цвет темы подстраивается под обои телефона';

  @override
  String get amoledTitle => 'Чёрный фон';

  @override
  String get amoledHint => 'Чистый чёрный для экранов AMOLED, бережёт заряд';

  @override
  String get pickerApply => 'Готово';

  @override
  String get colorCoral => 'Коралл';

  @override
  String get colorAmber => 'Янтарь';

  @override
  String get colorLime => 'Лайм';

  @override
  String get colorMint => 'Мята';

  @override
  String get colorTeal => 'Бирюза';

  @override
  String get colorBlue => 'Синий';

  @override
  String get colorViolet => 'Фиалка';

  @override
  String get colorRose => 'Роза';

  @override
  String get folderNewInside => 'Новая папка внутри';

  @override
  String get folderMoveTo => 'Переложить в…';

  @override
  String get folderMoveTop => 'Наверх';

  @override
  String get folderMoveNone =>
      'Переложить некуда: глубже трёх уровней папки не вкладываются';

  @override
  String get historyTitle => 'История';

  @override
  String get historyNow => 'Сейчас';

  @override
  String get historyHint =>
      'Прежний текст сохраняется, когда заметку правят после перерыва.';

  @override
  String get historyNoChanges => 'Текст тот же';

  @override
  String get historyText => 'Текст';

  @override
  String get historyDiff => 'С нынешней';

  @override
  String get historyDiffHint =>
      'Зачёркнуто — было в этой версии, подсвечено — появилось после';

  @override
  String get historyRestore => 'Вернуть эту версию';

  @override
  String get historyRestored => 'Версия возвращена';

  @override
  String get sortByColor => 'По цвету';

  @override
  String qrWifi(String network) {
    return 'Wi-Fi «$network»';
  }

  @override
  String get qrCopyPassword => 'Скопировать пароль Wi-Fi';

  @override
  String get qrPasswordCopied => 'Пароль скопирован';

  @override
  String get qrOpenLink => 'Открыть ссылку из QR-кода';

  @override
  String get qrCopyText => 'Скопировать текст QR-кода';

  @override
  String get foundInQr => 'в QR-коде';

  @override
  String documentPage(String number) {
    return 'стр. $number';
  }

  @override
  String get titleDateSetting => 'Название фото и видео';

  @override
  String get titleDateShot => 'По дню съёмки';

  @override
  String get titleDateSaved => 'По дню сохранения';

  @override
  String get titleDateHint =>
      'Фото и видео без подписи получают дату в названии.';

  @override
  String get factPassword => 'Пароль ••••••';

  @override
  String factPasswordFor(String network) {
    return 'Wi-Fi «$network» ••••••';
  }

  @override
  String get factCopyPassword => 'Скопировать пароль';

  @override
  String factCard(String last) {
    return 'Карта ••$last';
  }

  @override
  String get factCopyCard => 'Скопировать номер карты';

  @override
  String factPromo(String code) {
    return 'Промокод $code';
  }

  @override
  String get factCopyPromo => 'Скопировать промокод';

  @override
  String get factTrack => 'Отследить посылку';

  @override
  String get factOnMap => 'Открыть на карте';

  @override
  String get workEndRow => 'Работа до';

  @override
  String get toChecklist => 'Списком покупок';

  @override
  String get toChecklistHint => 'Сделать пункты галочками';

  @override
  String get toChecklistDone => 'Список покупок готов';

  @override
  String folderTotal(String sum) {
    return 'Всего $sum';
  }

  @override
  String get smartSave => 'Умная папка';

  @override
  String smartSaved(String name) {
    return 'Умная папка «$name» — на главной';
  }

  @override
  String get smartEmpty => 'Пока ничего не подходит под этот запрос';

  @override
  String get smartDelete => 'Удалить умную папку';

  @override
  String smartDeleted(String name) {
    return 'Умная папка «$name» удалена, заметки на месте';
  }

  @override
  String suggestSite(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ссылки',
      many: '$count ссылок',
      few: '$count ссылки',
      one: '$count ссылка',
    );
    return '$_temp0 с $site без папки';
  }

  @override
  String suggestScreenshots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скриншота',
      many: '$count скриншотов',
      few: '$count скриншота',
      one: '$count скриншот',
    );
    return '$_temp0 без папки';
  }

  @override
  String suggestVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ролика',
      many: '$count роликов',
      few: '$count ролика',
      one: '$count ролик',
    );
    return '$_temp0 без папки';
  }

  @override
  String suggestFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0 без папки';
  }

  @override
  String suggestVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голосового',
      many: '$count голосовых',
      few: '$count голосовых',
      one: '$count голосовое',
    );
    return '$_temp0 без папки';
  }

  @override
  String suggestSiteBody(String name) {
    return 'Сделать папку «$name»? Новые ссылки с этого сайта будут ложиться туда сами.';
  }

  @override
  String suggestBody(String name) {
    return 'Сделать папку «$name» и переложить их туда?';
  }

  @override
  String get suggestYes => 'Сделать';

  @override
  String get suggestNo => 'Не надо';

  @override
  String suggestDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки',
      many: '$count заметок',
      few: '$count заметки',
      one: '$count заметка',
    );
    return 'Папка «$name»: $_temp0';
  }

  @override
  String get suggestScreenshotsName => 'Скриншоты';

  @override
  String get suggestVideosName => 'Ролики';

  @override
  String get suggestFilesName => 'Файлы';

  @override
  String get suggestVoicesName => 'Голосовые';

  @override
  String get ruleIfPage => 'это страница';

  @override
  String get ruleIfPriceAbove => 'цена больше';

  @override
  String get ruleIfPriceBelow => 'цена меньше';

  @override
  String get ruleValuePrice => 'Сумма, например 1000';

  @override
  String rulePriceAboveValue(String value) {
    return 'дороже $value';
  }

  @override
  String rulePriceBelowValue(String value) {
    return 'дешевле $value';
  }

  @override
  String get ruleThenRemind => 'напомнить';

  @override
  String get remindHourBefore => 'за час';

  @override
  String get remindDayBefore => 'за день';

  @override
  String get remindWeekBefore => 'за неделю';

  @override
  String codeWait(Object seconds) {
    return 'Подождите $seconds с';
  }

  @override
  String get codeFingerprint => 'Отпечаток';

  @override
  String get codeErase => 'Стереть';

  @override
  String get codeDone => 'Готово';

  @override
  String get codeWrong => 'Неверный код';

  @override
  String get codeCreateTitle => 'Придумайте код';

  @override
  String get codeRepeatTitle => 'Повторите код';

  @override
  String get codeCreateHint =>
      'От 6 до 12 цифр: забудете код — скрытые заметки не вернуть.';

  @override
  String get codeMismatch => 'Коды не совпали, придумайте заново';

  @override
  String get hiddenOpenReason => 'Открыть скрытые папки';

  @override
  String get hiddenOpenTitle => 'Код скрытых папок';

  @override
  String get codeForgot => 'Забыл код';

  @override
  String get codeOldTitle => 'Нынешний код';

  @override
  String get codeNewTitle => 'Новый код';

  @override
  String get codeChanged => 'Код сменён';

  @override
  String get codeForgetTitle => 'Снять код?';

  @override
  String get codeForgetText =>
      'Замок выключится, скрытые папки сотрутся вместе с заметками. Вернуть их не получится.';

  @override
  String get codeForgetAction => 'Снять код и стереть скрытое';

  @override
  String folderHidden(Object name) {
    return 'Папка «$name» скрыта';
  }

  @override
  String folderUnhidden(Object name) {
    return 'Папка «$name» снова видна';
  }

  @override
  String get lockReason => 'Открыть Stowa';

  @override
  String get lockTitle => 'Введите код';

  @override
  String get codeEnterTitle => 'Введите код';

  @override
  String get closeAfterNow => 'Сразу';

  @override
  String get closeAfterMinute => 'Через минуту';

  @override
  String closeAfterMinutes(Object minutes) {
    return 'Через $minutes минут';
  }

  @override
  String get privacySection => 'Приватность';

  @override
  String get codeCreateRow => 'Завести код';

  @override
  String get appLockRow => 'Код на вход';

  @override
  String get fingerprintRow => 'Отпечаток пальца';

  @override
  String get closeAfterRow => 'Запирать снова';

  @override
  String get hiddenCloseRow => 'Закрыть скрытые папки';

  @override
  String get hiddenOpenRow => 'Открыть скрытые папки';

  @override
  String get codeChangeRow => 'Сменить код';

  @override
  String get privacyHint =>
      'Скрытые папки зашифрованы, без кода их не прочитать.';

  @override
  String get markdownExport => 'Выгрузить в Markdown';

  @override
  String get markdownNoVault => 'Сначала выберите папку хранилища';

  @override
  String get markdownHiddenAsk => 'Выгрузить и скрытые папки?';

  @override
  String get markdownHiddenHint =>
      'Скрытые заметки лягут обычными файлами, их прочитает любой, у кого окажется эта папка.';

  @override
  String get markdownWithoutHidden => 'Без скрытых';

  @override
  String get markdownWithHidden => 'Вместе со скрытыми';

  @override
  String markdownDone(Object path) {
    return 'Выгрузил в $path';
  }

  @override
  String get markdownFailed => 'Не получилось записать в эту папку';

  @override
  String get folderUnhide => 'Не скрывать';

  @override
  String get folderHide => 'Скрыть папку';

  @override
  String get folderHiddenMark => 'скрыта';

  @override
  String get hiddenFolders => 'Скрытые папки';

  @override
  String get hiddenReminder => 'Напоминание из скрытой папки';

  @override
  String get aiFirst => 'ИИ в приоритете';

  @override
  String get aiFirstHint => 'Модель проверяет и то, что разложено без неё.';

  @override
  String get composerHintNoSearch => 'Закинь что угодно';

  @override
  String get returnsOff => 'Выключено';

  @override
  String get crashSetting => 'Отчёты об ошибках';

  @override
  String get crashSettingHint =>
      'Разработчик получает ошибку и модель телефона, без заметок и имён файлов.';

  @override
  String get vaultInFiles => '«Файлы» → Stowa';

  @override
  String get vaultFilesHint =>
      'Заметки лежат обычными файлами .md, их видно в приложении «Файлы».';

  @override
  String get itemDateChange => 'Изменить дату';

  @override
  String get itemDateNow => 'Сейчас';

  @override
  String get itemDatePick => 'Выбрать день и время';

  @override
  String get itemDateChanged => 'Дата изменена';

  @override
  String get propertiesTitle => 'Свойства';

  @override
  String propertiesMore(Object count) {
    return 'Ещё $count';
  }

  @override
  String get propertiesLess => 'Свернуть';

  @override
  String get propertyAdd => 'Добавить свойство';

  @override
  String get propertyNew => 'Новое свойство';

  @override
  String get propertyEdit => 'Свойство';

  @override
  String get propertyNameHint => 'Название';

  @override
  String get propertyValueHint => 'Значение';

  @override
  String get propertyListHint => 'Каждый пункт с новой строки';

  @override
  String get propertyKindText => 'Текст';

  @override
  String get propertyKindList => 'Список';

  @override
  String get propertyKindNumber => 'Число';

  @override
  String get propertyKindCheckbox => 'Галочка';

  @override
  String get propertyKindDate => 'Дата';

  @override
  String get propertyNameTaken => 'Такое свойство уже есть';

  @override
  String get propertyNumberWrong => 'Здесь нужно число';

  @override
  String get propertyDatePick => 'Выбрать день';

  @override
  String get propertyDelete => 'Удалить свойство';

  @override
  String get propertyRemoved => 'Свойство удалено';

  @override
  String get propertyOtherHint => 'Такое значение меняется в файле заметки.';

  @override
  String get propertyYes => 'Да';

  @override
  String get propertyNo => 'Нет';

  @override
  String get lookSuggested => 'Подходят к имени';

  @override
  String get lookPopular => 'Частые';

  @override
  String get lookAll => 'Все иконки';

  @override
  String get iconsNone =>
      'Такой иконки нет, попробуй другое слово или по-английски.';

  @override
  String get placeKindHome => 'Дом';

  @override
  String get placeKindWork => 'Работа';

  @override
  String get placeKindStudy => 'Учёба';

  @override
  String get placeKindShop => 'Магазин';

  @override
  String get placeKindPharmacy => 'Аптека';

  @override
  String get placeKindFood => 'Кафе и рестораны';

  @override
  String get placeKindSport => 'Спорт';

  @override
  String get placeKindGuests => 'Гости';

  @override
  String get placeKindOther => 'Другое';

  @override
  String get placeRemindStudy => 'Напомнить на учёбе';

  @override
  String get placeRemindPharmacy => 'Напомнить у аптеки';

  @override
  String get placeRemindFood => 'Напомнить в кафе';

  @override
  String get placeRemindSport => 'Напомнить в зале';

  @override
  String get placeRemindGuests => 'Напомнить в гостях';

  @override
  String get placeRemindOther => 'Напомнить у места';

  @override
  String placeRemindDay(String place, String day) {
    return '$place · $day';
  }

  @override
  String get dayToday => 'сегодня';

  @override
  String get dayTomorrow => 'завтра';

  @override
  String get placesMissingKind =>
      'Такого места ещё нет: напомню, когда отметишь его в «Местах»';

  @override
  String get placesAdd => 'Добавить место';

  @override
  String get placesEmpty =>
      'Мест пока нет: добавь дом, работу, любимое кафе или друга.';

  @override
  String get placeNewTitle => 'Новое место';

  @override
  String get placeEditTitle => 'Место';

  @override
  String get placeNameHint => 'Как назвать: Универ, Саша, Andy’s';

  @override
  String get placeKindTitle => 'Что это';

  @override
  String get placeWhereTitle => 'Где';

  @override
  String get placeHereNow => 'Я сейчас здесь';

  @override
  String get placeMapHint => 'Двигай карту: место там, где точка в центре.';

  @override
  String get placeKindMore => 'Найти или создать';

  @override
  String get placeKindSearchHint => 'Найти вид или назвать свой';

  @override
  String placeKindCreate(String name) {
    return 'Создать «$name»';
  }

  @override
  String get placeIcon => 'Значок';

  @override
  String get lineLanguageHint =>
      'Время словами на этом языке не пойму — пиши цифрами: 14:30';

  @override
  String get lineLanguageHide => 'Скрыть';

  @override
  String get placeSearchHint => 'Найти адрес или место';

  @override
  String get placeSearchNone => 'Ничего не нашлось';

  @override
  String get placeMapEmpty =>
      'Найди адрес или зажми карту, чтобы поставить точку';

  @override
  String get placeMapMove => 'Зажми карту, чтобы перенести точку';

  @override
  String get placePointMoved => 'Точка перенесена';

  @override
  String get placeNoPoint => 'Точка не выбрана';

  @override
  String get placeKindOwn => 'Свой вид';

  @override
  String placeRadiusValue(int meters) {
    return '$meters м';
  }

  @override
  String get placeRadiusTitle => 'Радиус напоминания';

  @override
  String get relatedInText => 'в тексте заметки';

  @override
  String get relatedBacklink => 'ссылается сюда';

  @override
  String get relatedManual => 'связь вручную';

  @override
  String relatedAi(String reason) {
    return 'ИИ: $reason';
  }

  @override
  String get relatedAiPlain => 'связь от ИИ';

  @override
  String get relatedUnlink => 'Убрать связь';

  @override
  String get relatedUnlinked => 'Связь убрана';

  @override
  String get linkAdd => 'Связать с заметкой';

  @override
  String get linkAddShort => 'Связь';

  @override
  String get linkSearchHint => 'Найти заметку по словам';

  @override
  String get linkNone => 'Такой заметки нет';

  @override
  String linkAdded(String title) {
    return 'Связано с «$title»';
  }

  @override
  String linkMissing(String title) {
    return 'Заметки «$title» нет';
  }

  @override
  String get settingsCatalog => 'Хранилище';

  @override
  String get settingsLook => 'Внешний вид';

  @override
  String get settingsHelpers => 'Разбор и уведомления';

  @override
  String get settingsCopies => 'Копии';

  @override
  String get vaultsSection => 'Хранилища';

  @override
  String get vaultOpenNow => 'Открыто';

  @override
  String get vaultAdd => 'Добавить хранилище';

  @override
  String get vaultAddNew => 'Создать новое';

  @override
  String get vaultAddNewHint => 'Пустая папка для новых заметок';

  @override
  String get vaultAddOpen => 'Открыть папку';

  @override
  String get vaultAddOpenHint => 'Прежнее хранилище Stowa или Obsidian';

  @override
  String get vaultsHint =>
      'Касание другого хранилища открывает его, напоминания приходят только из открытого.';

  @override
  String get vaultFolderGone => 'Папка не найдена';

  @override
  String get vaultForget => 'Убрать из списка';

  @override
  String get vaultForgetHint => 'Файлы останутся в папке';

  @override
  String get vaultForgotten => 'Хранилище убрано из списка, файлы на месте';

  @override
  String get vaultOpenIt => 'Открыть';

  @override
  String get vaultAlreadyOpen => 'Это хранилище уже открыто';

  @override
  String vaultForeignAsk(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return 'В «$name» $_temp0, заметок среди них нет';
  }

  @override
  String vaultForeignMany(String name, int count) {
    return 'В «$name» больше $count файлов, заметок среди них нет';
  }

  @override
  String get vaultForeignOpen => 'Всё равно сделать хранилищем';

  @override
  String get vaultForeignOpenHint =>
      'Каждый файл станет отдельной заметкой-файлом';

  @override
  String get vaultHasNotes => 'В этой папке уже есть заметки';

  @override
  String get vaultOpenSeparately => 'Открыть отдельным хранилищем';

  @override
  String get vaultOpenSeparatelyHint => 'Нынешнее останется в списке';

  @override
  String get vaultMergeHere => 'Перенести сюда и объединить';

  @override
  String get vaultMergeHereHint => 'Заметки обоих окажутся в одной папке';

  @override
  String vaultSwitching(String name) {
    return 'Открываю «$name»';
  }

  @override
  String get vaultChangeFolder => 'Сменить папку';

  @override
  String vaultAllCount(int count) {
    return 'Все хранилища · $count';
  }

  @override
  String get syncTitle => 'Stowa Sync';

  @override
  String get syncPaid => 'Платно';

  @override
  String get syncSoon => 'Скоро';

  @override
  String get syncAbout =>
      'Заметки сами сойдутся на телефоне, планшете и компьютере.';

  @override
  String get syncLater => 'Подписка появится в одном из следующих обновлений.';

  @override
  String get syncOk => 'Понятно';

  @override
  String get itemPin => 'Закрепить';

  @override
  String get itemUnpin => 'Открепить';

  @override
  String get itemPinned => 'Закрепил наверху главной';

  @override
  String get itemUnpinned => 'Открепил';

  @override
  String get homePinned => 'Закреплено';

  @override
  String homePinnedMore(Object count) {
    return 'Ещё $count';
  }

  @override
  String get homePinnedLess => 'Свернуть';

  @override
  String get catalogReorderHint =>
      'Зажми папку и перетащи: в этом порядке папки стоят и на главной.';

  @override
  String linkCreate(Object title) {
    return 'Создать заметку «$title»';
  }

  @override
  String get linkCreateAction => 'Создать';

  @override
  String homeMoreLines(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ещё $count строки',
      many: 'ещё $count строк',
      few: 'ещё $count строки',
      one: 'ещё $count строка',
    );
    return '$_temp0';
  }

  @override
  String get edgeTitle => 'Под рукой';

  @override
  String get edgeSwitch => 'Корешки у края';

  @override
  String get edgeSwitchHint =>
      'Закреплённые заметки ждут у края экрана, касание открывает их поверх любого приложения.';

  @override
  String get edgePlace => 'Где';

  @override
  String get edgeLook => 'Вид и место';

  @override
  String get edgeDragHint => 'Потяни корешки на телефоне вверх или вниз.';

  @override
  String get edgeLeft => 'Слева';

  @override
  String get edgeRight => 'Справа';

  @override
  String get edgeHeight => 'Где по высоте';

  @override
  String get edgeHigher => 'выше';

  @override
  String get edgeMiddle => 'посередине';

  @override
  String get edgeLower => 'ниже';

  @override
  String get edgeSize => 'Размер';

  @override
  String get edgeThin => 'тонкие';

  @override
  String get edgeNormal => 'обычные';

  @override
  String get edgeLarge => 'крупные';

  @override
  String get edgeAlpha => 'Заметность';

  @override
  String get edgeHideVideo => 'Прятать в полноэкранном видео';

  @override
  String get edgeHideVideoHint =>
      'Пока видео или игра на весь экран, корешки не мешают.';

  @override
  String get edgeOff => 'Выключено';

  @override
  String get edgeRecent => 'Недавние';

  @override
  String get edgeOpenApp => 'Открыть Stowa';

  @override
  String get edgeStick => 'Повесить стикером';

  @override
  String get edgeSpinesSetup => 'Настроить корешки';

  @override
  String get edgeUnstick => 'Снять стикер';

  @override
  String get edgeNearby => 'Рядом';

  @override
  String get suggestPaste => 'Вставить из буфера';

  @override
  String get edgeGestures => 'Жесты';

  @override
  String get edgeGestureSwipe => 'Свайп вниз — сразу писать';

  @override
  String get edgeGestureSwipeHint => 'Строка открывается сразу с клавиатурой.';

  @override
  String get edgeGestureHold => 'Удержание — голосовое';

  @override
  String get edgeGestureHoldHint =>
      'Запись идёт и без пальца, пока не нажмёшь «Сохранить».';

  @override
  String get edgeGestureDouble => 'Двойное касание — последняя заметка';

  @override
  String get edgeGestureDoubleHint =>
      'Одно касание тогда срабатывает чуть позже.';

  @override
  String get edgeVoiceChannel => 'Запись голоса';

  @override
  String get edgeVoiceNow => 'Идёт запись голосового';

  @override
  String get importSummary =>
      'Telegram, Google Keep, закладки, Obsidian, mymind';

  @override
  String get importKeep => 'Из Google Keep';

  @override
  String get importBookmarks => 'Закладки браузера';

  @override
  String get importObsidian => 'Из Obsidian';

  @override
  String get importMymind => 'Из mymind';

  @override
  String get importScreenHint =>
      'Распакуй выгрузку на телефон и выбери её папку, а для закладок — файл .html.';

  @override
  String get importNotKeep =>
      'В этой папке нет заметок Google Keep: нужна папка Keep из Google Takeout';

  @override
  String get importNotBookmarks =>
      'Это не файл закладок: выгрузи закладки из браузера в .html';

  @override
  String get importNotObsidian => 'В этой папке нет заметок .md';

  @override
  String get importNotMymind => 'В этой папке нет cards.csv из mymind';

  @override
  String importFilesNotFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла не нашлись',
      many: '$count файлов не нашлось',
      few: '$count файла не нашлись',
      one: '$count файл не нашёлся',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get settingsHelp => 'Помощь';

  @override
  String get feedbackRow => 'Сообщить о проблеме';

  @override
  String get feedbackRowHint => 'Ошибка, идея или вопрос прямо отсюда';

  @override
  String get supportRow => 'Написать в поддержку';

  @override
  String get feedbackKindBug => 'Ошибка';

  @override
  String get feedbackKindIdea => 'Идея';

  @override
  String get feedbackKindQuestion => 'Вопрос';

  @override
  String get feedbackField => 'Что случилось и что вы делали перед этим';

  @override
  String get feedbackAttach => 'Приложить версию и модель телефона';

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get feedbackHint =>
      'Обращение придёт нам. Оставьте почту, если ждёте ответа.';

  @override
  String get feedbackEmail => 'Почта для ответа, если он нужен';

  @override
  String get feedbackSentTitle => 'Отправлено, спасибо';

  @override
  String feedbackSentReply(String email) {
    return 'Ответим на $email.';
  }

  @override
  String get feedbackSentQuiet =>
      'Почту вы не оставили, поэтому ответить не сможем, но прочитаем всё.';

  @override
  String get feedbackAgain => 'Написать ещё';

  @override
  String get feedbackFailed =>
      'Не отправилось. Проверьте интернет и нажмите ещё раз.';

  @override
  String get feedbackTooMany =>
      'На сегодня обращений с этого телефона уже много. Напишите завтра или на почту в настройках.';

  @override
  String get feedbackBadEmail => 'В почте ошибка, проверьте адрес.';

  @override
  String get kindsCanvas => 'Холсты';

  @override
  String get kindsBase => 'Базы';

  @override
  String get kindCanvas => 'Холст';

  @override
  String get kindBase => 'База';

  @override
  String get canvasNew => 'Новый холст';

  @override
  String get baseNew => 'Новая база';

  @override
  String get canvasDefaultName => 'Без названия';

  @override
  String get baseDefaultName => 'Без названия';

  @override
  String canvasCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count карточки',
      many: '$count карточек',
      few: '$count карточки',
      one: '$count карточка',
      zero: 'пустой',
    );
    return '$_temp0';
  }

  @override
  String baseViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вида',
      many: '$count видов',
      few: '$count вида',
      one: '$count вид',
    );
    return '$_temp0';
  }

  @override
  String get canvasAdd => 'Добавить';

  @override
  String get canvasAddText => 'Текст';

  @override
  String get canvasAddNote => 'Заметка';

  @override
  String get canvasAddLink => 'Ссылка';

  @override
  String get canvasAddGroup => 'Группа';

  @override
  String get canvasEdit => 'Править';

  @override
  String get canvasConnect => 'Связать';

  @override
  String get canvasColor => 'Цвет';

  @override
  String get canvasDelete => 'Удалить';

  @override
  String get canvasDeleted => 'Карточка удалена';

  @override
  String get canvasEdgeDeleted => 'Стрелка удалена';

  @override
  String get canvasEdgeLabel => 'Подпись';

  @override
  String get canvasConnectHint =>
      'Коснитесь карточки, к которой провести стрелку';

  @override
  String get canvasEmpty =>
      'Пустой холст. Коснитесь дважды, чтобы добавить карточку.';

  @override
  String get canvasBroken =>
      'Файл холста повреждён, Stowa его не меняет. Откройте его в Obsidian.';

  @override
  String get canvasTextHint => 'Текст карточки';

  @override
  String get canvasLinkHint => 'Адрес ссылки';

  @override
  String get canvasGroupHint => 'Подпись группы';

  @override
  String canvasMissingFile(String name) {
    return 'Файла нет: $name';
  }

  @override
  String get canvasNoColor => 'Без цвета';

  @override
  String get canvasDone => 'Готово';

  @override
  String get canvasPickNote => 'Какую заметку положить на холст';

  @override
  String get baseUnsupported => 'Часть условий Stowa не поняла и пропустила.';

  @override
  String get baseBroken => 'Файл базы повреждён. Откройте его в Obsidian.';

  @override
  String get baseEmpty => 'Ни одна заметка не подходит.';

  @override
  String get baseMapAsList => 'Карта показана списком.';

  @override
  String get baseColName => 'Название';

  @override
  String get baseColCreated => 'Создана';

  @override
  String get baseColModified => 'Изменена';

  @override
  String get baseColFolder => 'Папка';

  @override
  String get baseColTags => 'Теги';

  @override
  String get baseColPath => 'Путь';

  @override
  String get baseColLinks => 'Ссылки';

  @override
  String baseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки',
      many: '$count заметок',
      few: '$count заметки',
      one: '$count заметка',
    );
    return '$_temp0';
  }

  @override
  String get baseNoGroup => 'Без значения';

  @override
  String get documentNew => 'Холст или база';

  @override
  String get kindDrawing => 'Рисунок';

  @override
  String get kindsDrawing => 'Рисунки';

  @override
  String get drawingTexts => 'Текст рисунка';

  @override
  String get drawingTextCopied => 'Подпись скопирована';

  @override
  String get drawingEditInObsidian => 'Изменить рисунок можно в Obsidian';

  @override
  String get drawingUnreadable =>
      'Рисунок не прочитался, открой его в Obsidian';

  @override
  String drawingTextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подписей',
      few: '$count подписи',
      one: '$count подпись',
    );
    return '$_temp0';
  }

  @override
  String get cmdCanvas => 'холст';

  @override
  String get cmdBase => 'база';

  @override
  String get cmdCanvasHint => 'Новый холст с этим именем, откроется сразу';

  @override
  String get cmdBaseHint => 'Новая база с заметками папки, откроется сразу';

  @override
  String get baseSort => 'Сортировка';

  @override
  String get baseGroup => 'Группа';

  @override
  String get baseFilter => 'Фильтр';

  @override
  String get baseProperties => 'Свойства';

  @override
  String get baseSearch => 'Поиск';

  @override
  String get baseSearchHint => 'Искать в базе';

  @override
  String get baseCreate => 'Создать';

  @override
  String baseShown(int shown, int total) {
    return 'Показано $shown из $total';
  }

  @override
  String get baseSortAdd => 'Добавить сортировку';

  @override
  String get baseAscending => 'По возрастанию';

  @override
  String get baseDescending => 'По убыванию';

  @override
  String get baseGroupNone => 'Без группы';

  @override
  String get baseFilterAll => 'Все виды';

  @override
  String get baseFilterThis => 'Этот вид';

  @override
  String get baseFilterEmpty => 'Условий нет, видны все заметки.';

  @override
  String get baseJoinAll => 'Все условия';

  @override
  String get baseJoinAny => 'Любое из условий';

  @override
  String get baseJoinNone => 'Ни одно из условий';

  @override
  String get baseFilterAdd => 'Добавить условие';

  @override
  String get baseFilterAddGroup => 'Добавить группу';

  @override
  String get baseMoveToAll => 'Перенести во все виды';

  @override
  String get baseMoveToThis => 'Перенести в этот вид';

  @override
  String get baseExpression => 'Выражение';

  @override
  String get baseValue => 'Значение';

  @override
  String get baseOpIs => 'равно';

  @override
  String get baseOpIsNot => 'не равно';

  @override
  String get baseOpContains => 'содержит';

  @override
  String get baseOpNotContains => 'не содержит';

  @override
  String get baseOpStarts => 'начинается с';

  @override
  String get baseOpEnds => 'заканчивается на';

  @override
  String get baseOpEmpty => 'пусто';

  @override
  String get baseOpNotEmpty => 'не пусто';

  @override
  String get baseOpGreater => 'больше';

  @override
  String get baseOpAtLeast => 'не меньше';

  @override
  String get baseOpLess => 'меньше';

  @override
  String get baseOpAtMost => 'не больше';

  @override
  String get baseOpHasTag => 'есть тег';

  @override
  String get baseOpNotHasTag => 'нет тега';

  @override
  String get baseOpInFolder => 'в папке';

  @override
  String get baseOpNotInFolder => 'не в папке';

  @override
  String get baseOpHasLink => 'ссылается на';

  @override
  String get baseFormulaAdd => 'Добавить формулу';

  @override
  String get baseFormulaName => 'Имя';

  @override
  String baseFormulaError(String what) {
    return 'Не понял: $what';
  }

  @override
  String get baseFormulaEdit => 'Изменить формулу';

  @override
  String get baseFormulaDelete => 'Удалить формулу';

  @override
  String get baseRename => 'Переименовать';

  @override
  String get baseRemove => 'Убрать';

  @override
  String get baseColumnHide => 'Скрыть колонку';

  @override
  String get baseShownProps => 'Показаны';

  @override
  String get baseOtherProps => 'Остальные свойства';

  @override
  String get baseSummary => 'Итог';

  @override
  String get baseSummaryNone => 'Без итога';

  @override
  String get baseSumAverage => 'Среднее';

  @override
  String get baseSumMedian => 'Медиана';

  @override
  String get baseSumMin => 'Наименьшее';

  @override
  String get baseSumMax => 'Наибольшее';

  @override
  String get baseSumSum => 'Сумма';

  @override
  String get baseSumRange => 'Разброс';

  @override
  String get baseSumStddev => 'Отклонение';

  @override
  String get baseSumEarliest => 'Самая ранняя';

  @override
  String get baseSumLatest => 'Самая поздняя';

  @override
  String get baseSumChecked => 'Отмечено';

  @override
  String get baseSumUnchecked => 'Не отмечено';

  @override
  String get baseSumEmpty => 'Пустых';

  @override
  String get baseSumFilled => 'Заполнено';

  @override
  String get baseSumUnique => 'Разных';

  @override
  String get baseViewAdd => 'Добавить вид';

  @override
  String get baseViewLayout => 'Раскладка';

  @override
  String get baseViewCopy => 'Копия вида';

  @override
  String get baseViewDelete => 'Удалить вид';

  @override
  String get baseViewSettings => 'Настройки вида';

  @override
  String get baseLayoutTable => 'Таблица';

  @override
  String get baseLayoutCards => 'Карточки';

  @override
  String get baseLayoutList => 'Список';

  @override
  String get baseLayoutKanban => 'Доска';

  @override
  String get baseLayoutMap => 'Карта';

  @override
  String get baseLimit => 'Сколько показывать';

  @override
  String get baseLimitNone => 'Все';

  @override
  String get baseImage => 'Картинка из свойства';

  @override
  String get baseImageNone => 'Без картинки';

  @override
  String get baseCardSize => 'Размер карточки';

  @override
  String get baseImageRatio => 'Пропорция картинки';

  @override
  String get baseImageFitCover => 'Обрезать по рамке';

  @override
  String get baseImageFitContain => 'Целиком';

  @override
  String get baseKanbanNeedsGroup =>
      'Выберите в «Группе» свойство для колонок.';

  @override
  String get baseUntitled => 'Без названия';

  @override
  String get baseColExt => 'Тип файла';

  @override
  String get baseSectionNotes => 'Свойства заметок';

  @override
  String get baseSectionFile => 'Файл';

  @override
  String get folderCreateInside => 'Создать внутри';

  @override
  String get folderTileFolder => 'Папку';

  @override
  String get folderTileCanvas => 'Холст';

  @override
  String get folderTileBase => 'Базу';

  @override
  String get folderEdit => 'Название и вид';

  @override
  String get startStow => 'Напиши что угодно и нажми «Закинуть».';

  @override
  String get startSearch =>
      'Эта же строка ищет: набери слово из своей заметки.';

  @override
  String get startRemind => 'Время в тексте — уже напоминание.';

  @override
  String get startFolder => 'Знак @ кладёт заметку в папку, новую или готовую.';

  @override
  String get startTag => 'Знак # ставит метку, по ней заметку легко найти.';

  @override
  String get startCommands =>
      'Знак / открывает команды: список, задача, холст.';

  @override
  String get startTry => 'Попробовать';

  @override
  String get startSkip => 'Пропустить';

  @override
  String get startRemindExample => 'Позвонить маме завтра в 10';

  @override
  String get startFolderExample => '@Покупки ';

  @override
  String get startTagExample => '#идея ';

  @override
  String get lineExplainTag => 'Набери слово: #идея, #работа';

  @override
  String get lineExplainFolder =>
      'Набери имя: есть такая — выберу, нет — создам';

  @override
  String get tipNoteBar =>
      'Внизу: напомнить, метка, другая папка и «поделиться».';

  @override
  String get tipLongPress =>
      'Зажми заметку или папку, чтобы выбрать несколько и удалить разом.';

  @override
  String get tipCatalog => 'Зажми папку и перетащи, чтобы поменять порядок.';

  @override
  String get tipFolderMenu =>
      'Три точки сверху: папка внутри, холст, база, название и цвет.';

  @override
  String get tipSort =>
      '«Разобрать» показывает заметки по одной, а ты кладёшь каждую в папку.';

  @override
  String get tipCanvas =>
      'Коснись пустого места дважды, чтобы добавить карточку.';

  @override
  String get tipBase =>
      'Значки сверху: сортировка, группа, фильтр, колонки, поиск.';

  @override
  String get tipAiKey =>
      'Ключ берут у поставщика ИИ, на openrouter.ai есть бесплатные модели.';

  @override
  String get tipEdge =>
      'Корешки — тонкие ярлыки у края экрана, тяни их внутрь.';

  @override
  String get tipClose => 'Понятно';

  @override
  String get hintsToggle => 'Подсказки';

  @override
  String get hintsRestart => 'Начать знакомство заново';

  @override
  String get hintsRestarted => 'Знакомство начнётся на главной';

  @override
  String get attachmentsSection => 'Вложения';

  @override
  String get attachmentsShared => 'В общей папке';

  @override
  String get attachmentsNear => 'Рядом с заметкой';

  @override
  String get attachmentsSub => 'В подпапке рядом с заметкой';

  @override
  String get attachmentsRoot => 'В корне хранилища';

  @override
  String get attachmentsHint =>
      'Касается новых фото и файлов, старые остаются на месте.';

  @override
  String get attachmentsWithObsidian => 'Та же настройка, что в Obsidian';

  @override
  String get attachmentsNameLabel => 'Имя папки';

  @override
  String get attachmentsNameBad =>
      'Такое имя не подойдёт: без точки в начале и без «..».';

  @override
  String get attachmentsObsidianBroken =>
      'Настройки Obsidian не читаются, выбор не сохранён.';

  @override
  String get codeCopy => 'Скопировать код';

  @override
  String get codeCopied => 'Скопировано';

  @override
  String codeShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать всё · $count строки',
      many: 'Показать всё · $count строк',
      few: 'Показать всё · $count строки',
      one: 'Показать всё · $count строка',
    );
    return '$_temp0';
  }

  @override
  String get codeCollapse => 'Свернуть';

  @override
  String get mdMath => 'Формула';

  @override
  String get mdMathNext => 'Следующее поле формулы';

  @override
  String get enterKeyTitle => 'Enter на клавиатуре';

  @override
  String get enterNewLine => 'Новая строка';

  @override
  String get enterStow => 'Закинуть заметку';

  @override
  String get enterHint =>
      'В поле ввода на весь экран Enter всегда начинает новую строку.';

  @override
  String get noticePin => 'Закрепить в уведомлениях';

  @override
  String get noticeUnpin => 'Убрать из уведомлений';

  @override
  String get noticePinned => 'Заметка закреплена в уведомлениях';

  @override
  String get noticeUnpinned => 'Заметка убрана из уведомлений';

  @override
  String get noticeChannel => 'Закреплённые заметки';

  @override
  String get noticeRemove => 'Убрать';

  @override
  String get noticeHiddenTitle => 'Закреплённая заметка';

  @override
  String get syncOff => 'Выключена';

  @override
  String get syncIntro =>
      'Заметки одинаковые на телефоне и на сайте, а шифруются ещё до отправки.';

  @override
  String get syncEmail => 'Почта';

  @override
  String get syncGetCode => 'Получить код';

  @override
  String syncCodeSent(String email) {
    return 'Код отправлен на $email';
  }

  @override
  String get syncCode => 'Код из письма';

  @override
  String get syncSignIn => 'Войти';

  @override
  String syncResendIn(int seconds) {
    return 'Прислать снова через $seconds с';
  }

  @override
  String get syncResend => 'Прислать код снова';

  @override
  String get syncOtherEmail => 'Другая почта';

  @override
  String get syncWrongCode => 'Код неверный или устарел';

  @override
  String get syncMailFailed =>
      'Письмо не ушло, проверьте интернет и попробуйте ещё раз';

  @override
  String get syncNoServer => 'Нет связи с сервером';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncRunning => 'Синхронизация…';

  @override
  String syncLast(String time) {
    return 'Синхронизировано в $time';
  }

  @override
  String get syncInactive => 'Синхронизация для этого аккаунта не включена';

  @override
  String get syncMassDelete =>
      'Пропало много файлов разом, поэтому на других устройствах они не удалены';

  @override
  String get syncVaultUnreadable => 'Не удалось прочитать папку хранилища';

  @override
  String get syncOffline => 'Сервер недоступен, синхронизация продолжится сама';

  @override
  String get syncOtherVault => 'Синхронизируется другое хранилище';

  @override
  String get syncNoVault => 'Сначала выберите папку хранилища';

  @override
  String get syncSignOut => 'Выйти';

  @override
  String get syncSignOutHint =>
      'Заметки на этом устройстве останутся на месте.';

  @override
  String get syncStepFolder => 'Папка';

  @override
  String get syncStepReceive => 'Приём';

  @override
  String get syncStepSend => 'Отправка';

  @override
  String get syncStepPlace => 'Заметки';

  @override
  String get syncDoingFolder => 'Проверяю папку';

  @override
  String get syncDoingReceive => 'Получаю с сервера';

  @override
  String get syncDoingSend => 'Сверяю и отправляю';

  @override
  String get syncDoingPlace => 'Раскладываю заметки';

  @override
  String syncOf(String done, String total) {
    return '$done из $total';
  }

  @override
  String syncOfMb(String done, String total) {
    return '$done из $total МБ';
  }

  @override
  String syncOfGb(String done, String total) {
    return '$done из $total ГБ';
  }

  @override
  String syncPassReceived(int count) {
    return 'Получено: $count';
  }

  @override
  String syncPassSent(int count) {
    return 'Отправлено: $count';
  }

  @override
  String syncPassBoth(int received, int sent) {
    return 'Получено: $received, отправлено: $sent';
  }

  @override
  String get wsSections => 'Разделы';

  @override
  String get wsHome => 'Главная';

  @override
  String get wsFind => 'Найти или записать';

  @override
  String get wsSplitRight => 'Разделить вправо';

  @override
  String get wsSplitDown => 'Разделить вниз';

  @override
  String get wsCloseTab => 'Закрыть вкладку';

  @override
  String get wsLeftDock => 'Левая панель';

  @override
  String get wsRightDock => 'Правая панель';

  @override
  String get wsYearAgo => 'Год назад';

  @override
  String get wsKeys => 'Сочетания клавиш';

  @override
  String get wsTheme => 'Сменить тему';

  @override
  String get wsInBrowser => 'В этом браузере';

  @override
  String get wsSynced => 'Синхронизировано';

  @override
  String get wsSyncOff => 'Синхронизация выключена';

  @override
  String get wsGroupNav => 'Поиск и переход';

  @override
  String get wsGroupNotes => 'Заметки и папки';

  @override
  String get wsGroupTabs => 'Вкладки и окна';

  @override
  String get wsGroupDocks => 'Доки и раскладки';

  @override
  String get wsCmdPalette => 'Все команды';

  @override
  String get wsCmdSwitch => 'Открыть заметку по названию';

  @override
  String get wsCmdHome => 'На главную';

  @override
  String get wsCmdNew => 'Новая заметка';

  @override
  String get wsCmdTrash => 'Удалить в корзину';

  @override
  String get wsCmdPin => 'Закрепить заметку';

  @override
  String get wsCmdMove => 'Переложить в папку';

  @override
  String get wsCmdEdit => 'Правка и просмотр заметки';

  @override
  String get wsCmdReopen => 'Вернуть закрытую вкладку';

  @override
  String get wsCmdNext => 'Следующая вкладка';

  @override
  String get wsCmdPrev => 'Предыдущая вкладка';

  @override
  String get wsCmdNextPane => 'Соседнее окно';

  @override
  String get wsCmdPrevPane => 'Предыдущее окно';

  @override
  String get wsCmdClosePane => 'Закрыть окно';

  @override
  String get wsCmdTheme => 'Светлая или тёмная тема';

  @override
  String get wsThen => 'затем';

  @override
  String get wsKeysHint =>
      'Одна клавиша без Ctrl и Alt срабатывает, когда курсор не в поле ввода, а клавиши ловятся по месту на клавиатуре в любой раскладке.';

  @override
  String get wsKeysResetAll => 'Вернуть все как было';

  @override
  String get wsKeysAdd => 'Добавить сочетание';

  @override
  String get wsKeysPress => 'Нажмите сочетание · Esc — отмена';

  @override
  String wsKeysTaken(String name) {
    return 'Сочетание снято с «$name»';
  }

  @override
  String get wsKeysBrowser => 'Это сочетание браузер оставляет себе';

  @override
  String get wsKeysReset => 'Вернуть как было';

  @override
  String get wsKeysRemove => 'Убрать';

  @override
  String get wsChanged => 'изменено';

  @override
  String get wsPaletteHint => 'Команда или название заметки';

  @override
  String get wsOpenNoteFirst => 'Сначала откройте заметку';

  @override
  String get wsAddPanel => 'Панель';

  @override
  String get wsToRight => 'В правый док';

  @override
  String get wsToLeft => 'В левый док';

  @override
  String get wsHidePanel => 'Убрать панель';

  @override
  String get wsPanelEmpty => 'Пока пусто';

  @override
  String get canvasDropHint => 'Отпустите — файлы встанут на холст';

  @override
  String get tabBusyTitle => 'Stowa уже открыта в другой вкладке';

  @override
  String get tabBusyHint =>
      'Две вкладки разом испортили бы заметки, поэтому работает одна.';

  @override
  String get tabBusyOpenHere => 'Открыть здесь';

  @override
  String get tabBusyWaiting => 'Та вкладка закрывает заметки…';

  @override
  String backupMergeAsk(String date) {
    return 'Добавить в хранилище заметки из копии от $date? Нынешние останутся, а одноимённые файлы заменятся.';
  }

  @override
  String get backupAdd => 'Добавить';

  @override
  String get copyNudgeFirst =>
      'Заметки лежат только в этом браузере: сохраните копию, чтобы их не потерять.';

  @override
  String get copyNudgeStale => 'Копия заметок устарела: сохраните свежую.';

  @override
  String get copyNudgeLater => 'Позже';

  @override
  String get storageWeak =>
      'Браузер не дал надёжного хранилища: заметки могут пропасть, когда вкладку закроют.';

  @override
  String get vaultBrowserHint =>
      'Заметки лежат в хранилище этого браузера, на диске их не видно.';

  @override
  String vaultBuildingFiles(int done, int total) {
    return 'Сверяю файлы: $done из $total';
  }

  @override
  String vaultBuildingExtras(int done, int total) {
    return 'Доделываю указатель: $done из $total';
  }

  @override
  String get wsEmptyTitle => 'Здесь будут твои заметки';

  @override
  String get wsEmptyBody =>
      'Закинь в строку снизу мысль, ссылку или файл, и Stowa сама разложит их по папкам.';

  @override
  String get wsEmptyWrite => 'Записать первую заметку';

  @override
  String get wsEmptyFolder => 'Завести папку';

  @override
  String get wsEmptyRestore => 'Вернуть из копии';

  @override
  String get itemPropFolder => 'Папка';

  @override
  String get itemPropTags => 'Теги';

  @override
  String get itemPropRemind => 'Напомнить';

  @override
  String get itemPropPlace => 'Место';

  @override
  String get itemPropCreated => 'Создана';

  @override
  String get itemPropTaken => 'Снято';

  @override
  String get itemPropLinks => 'Связи';

  @override
  String get itemWriteMore => 'Дописать текст…';

  @override
  String get graphLoading => 'Раскладываю связи…';

  @override
  String folderSubAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папки',
      many: '$count папок',
      few: '$count папки',
      one: '$count папка',
    );
    return 'Все $_temp0';
  }

  @override
  String get folderSubLess => 'Свернуть';

  @override
  String get itemPlaceAdd => 'Добавить место';

  @override
  String get itemPlaceAddShort => 'Место';

  @override
  String get itemPlaceTitle => 'Место заметки';

  @override
  String get itemPlaceShowMap => 'Показать на карте';

  @override
  String get itemPlacePickMap => 'Выбрать на карте';

  @override
  String get itemPlaceRemove => 'Убрать место';

  @override
  String get itemPlaceRemoved => 'Место убрано';

  @override
  String get itemPlaceSetHere => 'Поставить сюда';

  @override
  String get itemPlaceMapHint => 'Двигай карту, булавка отметит место';

  @override
  String get placesNoFixBrowser =>
      'Не вышло узнать, где ты. Проверь, что браузер разрешает Stowa место.';

  @override
  String get rulesTab => 'Правила';

  @override
  String get tagsIntro =>
      'Метка поверх папок: напиши #слово в строке, и заметки с ним найдутся из любой папки.';

  @override
  String get rulesIntro =>
      'Правило само разбирает новые заметки: видит тег, сайт или слово и кладёт заметку в папку или ставит тег.';

  @override
  String get rulesWhenWorks =>
      'Правила срабатывают на новых заметках и не трогают то, что ты разложил сам.';

  @override
  String get rulesEmpty => 'Правил пока нет: начни с примера ниже.';

  @override
  String get rulesExamples => 'Примеры';

  @override
  String ruleWhenTag(String tag) {
    return 'Есть тег #$tag';
  }

  @override
  String ruleWhenSite(String site) {
    return 'Ссылка с сайта $site';
  }

  @override
  String ruleWhenWord(String word) {
    return 'В тексте есть «$word»';
  }

  @override
  String ruleWhenKind(String kind) {
    return 'Вид заметки: $kind';
  }

  @override
  String ruleWhenPage(String page) {
    return 'Страница: $page';
  }

  @override
  String ruleWhenPriceAbove(String value) {
    return 'Цена больше $value';
  }

  @override
  String ruleWhenPriceBelow(String value) {
    return 'Цена меньше $value';
  }

  @override
  String ruleDoFolder(String folder) {
    return 'в папку «$folder»';
  }

  @override
  String ruleDoTag(String tag) {
    return 'поставить тег #$tag';
  }

  @override
  String ruleDoRemind(String when) {
    return 'напомнить $when';
  }

  @override
  String get ruleCondTag => 'Есть тег';

  @override
  String get ruleCondTagHint => 'Ты поставил #тег, когда записывал';

  @override
  String get ruleCondSite => 'Ссылка с сайта';

  @override
  String get ruleCondSiteHint => 'Например, ролики с youtube.com';

  @override
  String get ruleCondWord => 'Слово в тексте';

  @override
  String get ruleCondWordHint => 'Например, «купить» или «рецепт»';

  @override
  String get ruleCondKind => 'Вид заметки';

  @override
  String get ruleCondKindHint => 'Фото, видео, голосовое, файл или ссылка';

  @override
  String get ruleCondPage => 'Тип страницы';

  @override
  String get ruleCondPageHint => 'Ссылка на рецепт, товар, событие или фильм';

  @override
  String get ruleCondPriceAbove => 'Цена больше';

  @override
  String get ruleCondPriceAboveHint => 'В заметке есть сумма дороже';

  @override
  String get ruleCondPriceBelow => 'Цена меньше';

  @override
  String get ruleCondPriceBelowHint => 'В заметке есть сумма дешевле';

  @override
  String get ruleActFolder => 'Положить в папку';

  @override
  String get ruleActFolderHint => 'Заметка сразу ляжет в эту папку';

  @override
  String get ruleActTag => 'Поставить тег';

  @override
  String get ruleActTagHint => 'К заметке добавится тег';

  @override
  String get ruleActRemind => 'Напомнить заранее';

  @override
  String get ruleActRemindHint => 'Только для событий: до начала';

  @override
  String get ruleStepWhen => 'Когда';

  @override
  String get ruleStepDo => 'Что сделать';

  @override
  String get ruleFolderPick => 'Выбрать папку';

  @override
  String get ruleSaveButton => 'Сохранить правило';

  @override
  String get ruleValueTagHint => 'например, работа';

  @override
  String get ruleValueWordHint => 'например, купить';

  @override
  String get ruleValueSiteHint => 'например, youtube.com';

  @override
  String get ruleExampleVideoTag => 'видео';

  @override
  String get ruleExampleBuyWord => 'купить';

  @override
  String get ruleExampleShoppingTag => 'покупки';

  @override
  String get tagFolderRow => 'Класть в папку';

  @override
  String get tagFolderNone => 'Не класть';

  @override
  String get tagFolderHint =>
      'Это правило: его видно и можно выключить во вкладке «Правила».';

  @override
  String get tagPinHint => 'Тег встанет в ряд наверху главной';

  @override
  String numberPadRange(String min, String max) {
    return 'От $min до $max';
  }

  @override
  String get numberPadOpen => 'Вписать число';

  @override
  String tagShowNotes(String tag) {
    return 'Заметки с #$tag';
  }

  @override
  String get panelHint => 'Записи и поиск идут через открытую вкладку Stowa.';

  @override
  String get panelEmpty =>
      'Пиши мысль или ищи заметку: строка делает и то и другое.';

  @override
  String get panelLocked => 'Поиск закрыт кодом на вход, записывать можно.';

  @override
  String get panelOpened => 'Открыл во вкладке Stowa';

  @override
  String get panelSaved => 'Записано сейчас';

  @override
  String get panelWaiting => 'Жду вкладку Stowa…';

  @override
  String get accountSignIn => 'Войти';

  @override
  String get accountSignInHint => 'Если вам выдали подписку';

  @override
  String get accountTitle => 'Аккаунт';

  @override
  String get signInTitle => 'Вход';

  @override
  String get signInIntro =>
      'Пришлём код на почту. Пароль не нужен, а аккаунт появится сам при первом входе.';

  @override
  String get accountDelete => 'Удалить аккаунт';

  @override
  String accountDeleteAsk(String email) {
    return 'Удалить аккаунт $email?';
  }

  @override
  String get accountDeleteHint =>
      'Заметки на этом устройстве останутся. С сервера сотрутся их копии и подписка.';

  @override
  String get accountDeleteStorePlay =>
      'Подписка Google Play сама не остановится: отмените её в Google Play.';

  @override
  String get accountDeleteStoreApple =>
      'Подписка App Store сама не остановится: отмените её в настройках Apple ID.';

  @override
  String get accountDeleteStoreAny =>
      'Подписка Google Play или App Store сама не остановится: отмените её в магазине.';

  @override
  String get accountDeleteLive =>
      'Сначала отмените продление подписки, иначе оплата продолжит списываться.';

  @override
  String get accountDeleted => 'Аккаунт удалён';

  @override
  String get subBuy => 'Купить подписку';

  @override
  String get subBuyHint => 'Синхронизация, облако для файлов и история версий';

  @override
  String subActiveUntil(String date) {
    return 'Stowa Sync до $date';
  }

  @override
  String get paywallLead =>
      'Заметки и файлы на всех ваших устройствах. На одном устройстве Stowa остаётся бесплатной.';

  @override
  String get featureSync => 'Синхронизация с шифрованием';

  @override
  String get featureSyncHint =>
      'Телефон, сайт и компьютер видят одно и то же. Шифрует всё ваше устройство, а со своим паролем шифрования прочитать заметки не сможет никто, кроме вас.';

  @override
  String get featureFiles => 'Облако для файлов';

  @override
  String get featureFilesHint =>
      'Фото, видео и PDF доезжают до всех устройств.';

  @override
  String get featurePanel => 'Боковая панель в браузере';

  @override
  String get featurePanelHint => 'Записать и найти, не уходя со страницы.';

  @override
  String get featureHistory => 'История версий';

  @override
  String get featureHistoryHint =>
      'Правки со всех устройств хранятся на сервере: за месяц — все, до года — последняя за каждый день. Видно, что поменялось, можно вернуть любую версию и удалённое.';

  @override
  String get featureLinks => 'Заметки и папки по ссылке';

  @override
  String get featureLinksHint =>
      'Заметку или папку можно показать кому угодно, Stowa для этого не нужна.';

  @override
  String get soon => 'Скоро';

  @override
  String get planMonth => 'Месяц';

  @override
  String get planQuarter => '3 месяца';

  @override
  String get planYear => 'Год';

  @override
  String planPerMonth(String price) {
    return '$price в месяц';
  }

  @override
  String planSave(int percent) {
    return 'Выгода $percent%';
  }

  @override
  String get paywallContinue => 'Продолжить';

  @override
  String get paywallWaiting => 'Ждём оплату';

  @override
  String get paywallWaitingHint =>
      'Страница оплаты открылась в браузере. Как только оплата пройдёт, подписка включится сама.';

  @override
  String get paywallOpenAgain => 'Открыть оплату снова';

  @override
  String get paywallDone => 'Stowa Sync включена';

  @override
  String paywallDoneUntil(String date) {
    return 'До $date. Синхронизация уже началась.';
  }

  @override
  String get paywallDoneButton => 'Готово';

  @override
  String get paywallFailed => 'Оплата не прошла. Попробуйте ещё раз.';

  @override
  String get paywallUnavailable =>
      'Оплата сейчас недоступна. Проверьте интернет и попробуйте позже.';

  @override
  String get paywallOwned =>
      'Эта покупка привязана к другому аккаунту Stowa. Войдите в него, чтобы пользоваться подпиской.';

  @override
  String get paywallRestore => 'Восстановить покупку';

  @override
  String get paywallRestoreNothing => 'Покупок для восстановления нет';

  @override
  String get paywallTerms => 'Условия';

  @override
  String get paywallPrivacy => 'Конфиденциальность';

  @override
  String get paywallRenewDirect =>
      'Подписка продлевается сама в конце срока. Отменить продление можно в любой момент в настройках Stowa, доступ останется до конца оплаченного срока.';

  @override
  String get paywallRenewPlay =>
      'Подписка продлевается сама в конце срока, оплата идёт через Google Play. Отменить можно в любой момент в Google Play, в разделе «Платежи и подписки».';

  @override
  String get paywallRenewApple =>
      'Оплата спишется с Apple ID при подтверждении покупки. Подписка продлевается сама, если не отключить продление хотя бы за 24 часа до конца срока. Управлять подпиской можно в настройках Apple ID.';

  @override
  String get subTitle => 'Подписка';

  @override
  String get subPlan => 'Тариф';

  @override
  String get subUntil => 'Действует до';

  @override
  String subRenewOn(String date) {
    return 'Продлится $date';
  }

  @override
  String subRenewOff(String date) {
    return 'Продление отменено, доступ до $date';
  }

  @override
  String get subSourceGrant => 'Выдана командой Stowa';

  @override
  String get subSourceCard => 'Оплачена картой';

  @override
  String get subSourcePlay => 'Google Play';

  @override
  String get subSourceApple => 'App Store';

  @override
  String get subTest => 'Тестовая покупка';

  @override
  String get subCancel => 'Отменить продление';

  @override
  String subCancelAsk(String date) {
    return 'Отменить продление? Stowa Sync будет работать до $date.';
  }

  @override
  String get subKeep => 'Оставить';

  @override
  String get subCancelled => 'Продление отменено';

  @override
  String get subManagePlay => 'Управлять в Google Play';

  @override
  String get subManageApple => 'Управлять в App Store';

  @override
  String get syncOffer => 'Синхронизация входит в Stowa Sync';

  @override
  String get syncOfferHint =>
      'Оформите подписку, и заметки сойдутся на всех устройствах.';

  @override
  String get syncHaveSub => 'Уже есть подписка? Войдите';

  @override
  String get panelSubLocked => 'Боковая панель входит в Stowa Sync';

  @override
  String get panelSubLockedHint => 'Оформите подписку, и панель откроется.';

  @override
  String get panelSubOpen => 'Оформить Stowa Sync';

  @override
  String get syncPasswordAsk =>
      'Заметки закрыты вашим паролем шифрования. Введите его, чтобы открыть их на этом устройстве.';

  @override
  String get syncPassword => 'Пароль шифрования';

  @override
  String get syncUnlock => 'Открыть';

  @override
  String get syncPasswordWrong => 'Пароль не подходит';

  @override
  String get syncOwnPassword => 'Свой пароль шифрования';

  @override
  String get syncOwnPasswordOn => 'Включён: прочитать заметки можете только вы';

  @override
  String get syncOwnPasswordOff =>
      'Выключен: для нового устройства хватает входа';

  @override
  String get syncOwnPasswordIntro =>
      'Ключ к заметкам закроется вашим паролем, а наша копия ключа сотрётся. Прочитать заметки не сможет никто, кроме вас, даже мы.';

  @override
  String get syncOwnPasswordWarn =>
      'Забудете пароль — копию на сервере не открыть никак. Заметки на ваших устройствах останутся.';

  @override
  String get syncPasswordRepeat => 'Пароль ещё раз';

  @override
  String get syncPasswordShort => 'Не короче 8 знаков';

  @override
  String get syncPasswordMismatch => 'Пароли не совпадают';

  @override
  String get syncPasswordTurnOn => 'Включить';

  @override
  String get syncPasswordChange => 'Сменить пароль';

  @override
  String get syncPasswordTurnOff => 'Выключить свой пароль';

  @override
  String get syncPasswordOffAsk =>
      'Выключить свой пароль? Копия ключа снова будет храниться у нас, и для нового устройства хватит входа.';

  @override
  String get syncPasswordDone => 'Свой пароль включён';

  @override
  String get syncPasswordOffDone => 'Свой пароль выключен';

  @override
  String get photoDownload => 'Скачать';

  @override
  String get photoSaveAs => 'Сохранить как…';

  @override
  String get photoPrevious => 'Предыдущее фото';

  @override
  String get photoNext => 'Следующее фото';

  @override
  String get photoFileFailed => 'Не получилось сохранить фото';

  @override
  String get canvasSnap => 'Привязка к сетке';

  @override
  String get canvasSnapAlt => 'Привязка к сетке. С Alt — свободно';

  @override
  String get pdfPages => 'Страницы';

  @override
  String get pdfZoomIn => 'Крупнее';

  @override
  String get pdfZoomOut => 'Мельче';

  @override
  String pdfPageOf(Object count) {
    return 'из $count';
  }

  @override
  String get pdfPage => 'Страница';

  @override
  String get pdfFullScreen => 'На весь экран';

  @override
  String get pdfOpenApp => 'Открыть в программе';

  @override
  String get pdfOpenBrowser => 'Открыть в браузере';

  @override
  String get pdfFailed => 'Не получилось открыть PDF';

  @override
  String get historyLocalOnly => 'Только на этом устройстве';

  @override
  String historyEdits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правки',
      many: '$count правок',
      few: '$count правки',
      one: '$count правка',
    );
    return '$_temp0';
  }

  @override
  String get historyChanges => 'Изменения';

  @override
  String get historyChangesHint =>
      'Зачёркнуто — убрала эта правка, подсвечено — добавила';

  @override
  String get historyCopy => 'Скопировать текст';

  @override
  String get historyCopied => 'Текст версии скопирован';

  @override
  String get historyOffline =>
      'Нет связи с сервером: здесь только снимки этого устройства';

  @override
  String get historyPromoTitle => 'Все правки со всех устройств';

  @override
  String get historyPromoHint =>
      'С Stowa Sync история хранится на сервере, а удалённое можно вернуть.';

  @override
  String get historyEarlier => 'Показать раньше';

  @override
  String historyMoved(String path) {
    return 'Тогда лежала: $path';
  }

  @override
  String get historyCloudHint =>
      'Правки со всех устройств хранятся на сервере: за месяц — все, до года — последняя за каждый день.';

  @override
  String get historyLoadFailed => 'Версия не загрузилась';

  @override
  String get historySessionOpen => 'Показать правки';

  @override
  String get historySessionClose => 'Скрыть правки';

  @override
  String get trashCloudTitle => 'В облаке';

  @override
  String get trashCloudHint =>
      'Удалённое на любом устройстве и стёртое из корзины хранится год. Вернётся на прежнее место.';

  @override
  String trashCloudDeleted(String date) {
    return 'Удалено $date';
  }

  @override
  String trashCloudAttachments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вложения',
      many: '$count вложений',
      few: '$count вложения',
      one: '$count вложение',
    );
    return '$_temp0';
  }

  @override
  String trashCloudPurgeAsk(String name) {
    return 'Стереть «$name» навсегда? Файл и вся его история уйдут с сервера, вернуть будет нельзя.';
  }

  @override
  String get trashCloudPurge => 'Стереть навсегда';

  @override
  String get trashCloudPurged => 'Стёрто навсегда';

  @override
  String get trashCloudFailed => 'Не получилось: сервер не ответил';

  @override
  String get trashCloudOffline =>
      'Нет связи с сервером: удалённое в облаке сейчас не видно';

  @override
  String get syncLogTitle => 'Журнал правок';

  @override
  String get syncLogValue => 'Что, когда и откуда менялось';

  @override
  String get syncLogHint =>
      'Правки со всех устройств. Касание открывает историю заметки.';

  @override
  String get syncLogDeleted => 'удалено';

  @override
  String get syncLogEmpty => 'Правок пока нет';

  @override
  String get syncLogGone =>
      'Файла больше нет: удалённое возвращается из корзины';

  @override
  String syncCopyUntil(String date) {
    return 'Копия в облаке хранится до $date. Потом сервер её сотрёт вместе с историей версий, а на устройствах всё останется. Продлите подписку, и копия сохранится.';
  }

  @override
  String subCopyUntil(String date) {
    return 'Копия в облаке хранится до $date. Продлите, чтобы она не стёрлась.';
  }

  @override
  String get syncCopyWarnTitle => 'Копия в облаке скоро сотрётся';

  @override
  String syncCopyWarnBody(String date) {
    return '$date сервер сотрёт копию Stowa Sync и историю версий. На устройствах всё останется. Продлите подписку, чтобы их сохранить.';
  }

  @override
  String get subOwnedTitle => 'Подписка уже куплена';

  @override
  String subOwnedGrant(String date) {
    return 'Выдана командой Stowa, до $date';
  }

  @override
  String aiKeyProvider(String name) {
    return 'Поставщик: $name';
  }

  @override
  String get aiProviderCustom => 'Свой адрес';

  @override
  String get aiProviderCustomHint => 'Любой API, совместимый с OpenAI';

  @override
  String get aiSpeechUnavailable => 'Нет у этого поставщика';

  @override
  String get folderLooksHint =>
      'Коснись папки, чтобы поменять её название, цвет, форму и иконку.';

  @override
  String get aiStatePaused => 'На паузе';

  @override
  String get aiDisabledHint => 'Ключ сохранён, заметки раскладываются без ИИ.';

  @override
  String get aiPauseReasonPayment => 'На ключе кончились деньги';

  @override
  String get aiPauseReasonAuth => 'Поставщик не принял ключ';

  @override
  String get aiPauseAdvicePayment => 'Пополни счёт у поставщика и повтори.';

  @override
  String get aiPauseAdviceAuth => 'Проверь ключ или вставь новый.';

  @override
  String get aiPauseRetry => 'Повторить';

  @override
  String get aiPauseChangeKey => 'Сменить ключ';

  @override
  String get placeSettingHintBrowser =>
      'Место видно в заметке и на карте, наружу уходит только запрос названия улицы.';

  @override
  String get crashSettingHintBrowser =>
      'Разработчик получает ошибку и название браузера, без заметок и имён файлов.';

  @override
  String importReading(int done, int total) {
    return 'Читаю выгрузку: $done из $total';
  }

  @override
  String get importReadFailed =>
      'Не вышло прочитать выгрузку: в браузере не хватает места.';

  @override
  String get importScreenHintBrowser =>
      'Распакуй выгрузку на компьютер и выбери её папку, а для закладок — файл .html.';

  @override
  String get shareByLink => 'По ссылке';

  @override
  String get shareLinkNoteHint =>
      'Заметку увидит любой, у кого есть ссылка, а правки появятся по ней сами.';

  @override
  String get shareLinkFolderHint =>
      'Папку увидит любой, у кого есть ссылка, а новые заметки появятся в ней сами.';

  @override
  String get shareLinkCreating => 'Создаю ссылку…';

  @override
  String get shareLinkCopy => 'Скопировать';

  @override
  String get shareLinkSend => 'Отправить';

  @override
  String get shareLinkCopied => 'Ссылка скопирована';

  @override
  String get shareLinkRemove => 'Снять ссылку';

  @override
  String get shareLinkRemoved => 'Ссылка снята';

  @override
  String shareLinkViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Открыли $count раза',
      many: 'Открыли $count раз',
      few: 'Открыли $count раза',
      one: 'Открыли 1 раз',
      zero: 'Ещё не открывали',
    );
    return '$_temp0';
  }

  @override
  String shareLinkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count файла не вошли: они больше 8 МБ или ссылка переросла 30 МБ',
      many:
          '$count файлов не вошли: они больше 8 МБ или ссылка переросла 30 МБ',
      few: '$count файла не вошли: они больше 8 МБ или ссылка переросла 30 МБ',
      one: '1 файл не вошёл: он больше 8 МБ или ссылка переросла 30 МБ',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkSignIn =>
      'Ссылки работают через Stowa Sync: войдите в него на этом устройстве.';

  @override
  String get shareLinkOpenSync => 'Открыть Stowa Sync';

  @override
  String get shareLinkOtherVault =>
      'Делиться можно из хранилища, которое синхронизирует Stowa Sync.';

  @override
  String get shareLinkNeedSubscription =>
      'Делиться по ссылке можно с подпиской Stowa Sync.';

  @override
  String get shareLinkHidden => 'Скрытым по ссылке не делятся.';

  @override
  String get shareLinkDocument =>
      'Холст, базу и рисунок по ссылке пока не открыть.';

  @override
  String get shareLinkGone => 'Этого уже нет в хранилище.';

  @override
  String get shareLinkOffline => 'Нет связи с сервером, проверьте интернет.';

  @override
  String get shareLinkTooLarge =>
      'Для одной ссылки слишком много: до 2 МБ текста и 30 МБ файлов.';

  @override
  String get shareLinkLimit =>
      'Ссылок уже 10: снимите ненужную в Stowa Sync → «Ссылки».';

  @override
  String get shareLinkFailed => 'Сервер не справился, попробуйте ещё раз.';

  @override
  String get shareLinkRetry => 'Повторить';

  @override
  String get shareLinkQr => 'QR-код ссылки';

  @override
  String get shareLinks => 'Ссылки';

  @override
  String shareLinksValue(int count, int max) {
    return '$count из $max';
  }

  @override
  String get shareLinksHint =>
      'Здесь ссылки со всех ваших устройств, снятая перестаёт открываться сразу.';

  @override
  String get shareLinksEmpty =>
      'Ссылок пока нет: их создают в меню заметки или папки.';

  @override
  String get shareLinkAbsent => 'Нет на этом устройстве';

  @override
  String shareLinkDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '1 день',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkTerm => 'Ссылка будет открываться';

  @override
  String get shareLinkCreate => 'Создать ссылку';

  @override
  String shareLinkUntil(String date) {
    return 'до $date';
  }

  @override
  String get shareLinkExtend => 'Продлить на';

  @override
  String get appsTitle => 'Приложения Stowa';

  @override
  String get appsDesktop => 'На компьютер';

  @override
  String get appsPhone => 'На телефон';

  @override
  String get appsSoon => 'Скоро';

  @override
  String get appsDownload => 'Скачать';

  @override
  String get appsPage => 'Страница загрузки';

  @override
  String get appsRowHint => 'Компьютер и телефон';

  @override
  String get vaultSetupHintComputer =>
      'Не знаешь, что выбрать, — жми «Создать»: это обычная папка в «Документах».';

  @override
  String get vaultCreateHintComputer =>
      'Новая папка на компьютере: заметки останутся, даже если удалить приложение.';

  @override
  String get vaultInAppHintComputer =>
      'В служебной папке приложения: Obsidian и другие программы её не увидят.';

  @override
  String get crashSettingHintComputer =>
      'Разработчик получает ошибку и название системы, без заметок и имён файлов.';

  @override
  String get feedbackAttachComputer => 'Приложить версию и систему компьютера';

  @override
  String get feedbackTooManyComputer =>
      'На сегодня обращений с этого компьютера уже много. Напишите завтра или на почту в настройках.';

  @override
  String voiceNeedsTools(String tools) {
    return 'Для голосовых поставь программы $tools';
  }

  @override
  String get placesNoFixComputer =>
      'Не вышло узнать, где ты. Проверь, что в настройках системы включены службы местоположения.';

  @override
  String backupSavedTo(String name) {
    return 'Копия сохранена: $name';
  }

  @override
  String get syncKeyStoreFailed =>
      'Код принят, но телефон не дал сохранить вход в защищённое хранилище. Попробуй ещё раз с новым кодом.';

  @override
  String get syncKeyStoreFailedComputer =>
      'Код принят, но вход не сохранился: связка ключей системы недоступна или заперта. Открой её и запроси новый код.';

  @override
  String get reminderNeedsExact =>
      'Чтобы напоминание пришло минута в минуту, разрешите Stowa будильники';

  @override
  String get exactCardTitle => 'Напоминания могут опаздывать';

  @override
  String get exactCardBody =>
      'Без разрешения на будильники телефон сдвигает напоминание на несколько минут.';

  @override
  String aiConsentTitle(String name) {
    return 'Отправлять заметки в $name?';
  }

  @override
  String aiConsentWhere(String host) {
    return 'Разбор идёт по твоему ключу на сервере $host.';
  }

  @override
  String get aiConsentWhat => 'Что уйдёт';

  @override
  String get aiConsentNotes => 'Текст заметок и расшифровка голосовых';

  @override
  String get aiConsentLinks => 'Текст страниц по ссылкам';

  @override
  String get aiConsentImages => 'Картинки, если модель их видит';

  @override
  String get aiConsentKeep =>
      'Stowa ключ и заметки к себе не получает: запросы уходят с этого устройства прямо поставщику.';

  @override
  String get aiConsentAllow => 'Разрешить';

  @override
  String get aiConsentLater => 'Не сейчас';

  @override
  String get aiStateNeedsConsent => 'Ждёт разрешения';

  @override
  String get itemAllActions => 'Все действия';

  @override
  String get wsNoRoomToSplit => 'Мало места для ещё одного окна';

  @override
  String get aiProviderUrlInvalid =>
      'Нужен адрес сервера, например https://api.example.com/v1';

  @override
  String get syncDevices => 'Устройства';

  @override
  String get syncDevicesHint =>
      'Здесь видно, где открыт вход в Stowa Sync, и можно выйти там, где он больше не нужен.';

  @override
  String get syncDeviceThis => 'Это устройство';

  @override
  String syncDeviceSeen(Object date) {
    return 'В сети $date';
  }

  @override
  String get syncDeviceUnnamed => 'Устройство без имени';

  @override
  String get syncDeviceSignOut => 'Выйти на этом устройстве';

  @override
  String get syncDevicesSignOutOthers => 'Выйти на всех, кроме этого';

  @override
  String get syncDevicesRelogin => 'Там придётся снова войти кодом с почты';

  @override
  String get duoPaneEmpty => 'Заметка откроется здесь';

  @override
  String get settingsNotes => 'Заметки';

  @override
  String get noteOpenTitle => 'Открывать заметки';

  @override
  String get noteOpenEmpty => 'Пустые — в правке';

  @override
  String get noteOpenEdit => 'Всегда в правке';

  @override
  String get noteOpenRead => 'Всегда для чтения';

  @override
  String get noteOpenHint =>
      'Пустая заметка сразу ждёт текста, заполненную удобно читать.';

  @override
  String get mdParagraph => 'Обычный текст';

  @override
  String mdHeadingLevel(int level) {
    return 'Заголовок $level';
  }

  @override
  String get mdNumbered => 'Нумерованный список';

  @override
  String get mdTextColor => 'Цвет текста';

  @override
  String get mdHighlight => 'Маркер';

  @override
  String get colorNone => 'Без цвета';

  @override
  String get highlightNone => 'Без маркера';

  @override
  String get colorHint => 'Цвет подстраивается под тему, чтобы текст читался.';

  @override
  String get mdAlign => 'Выравнивание';

  @override
  String get alignLeft => 'По левому краю';

  @override
  String get alignCenter => 'По центру';

  @override
  String get alignRight => 'По правому краю';

  @override
  String get alignHint =>
      'В правке строка у левого края, выравнивание видно при чтении и в PDF.';

  @override
  String get itemExportPdf => 'Экспорт в PDF';

  @override
  String get pdfSaved => 'PDF сохранён';

  @override
  String get pdfExportFailed => 'Не получилось сделать PDF';

  @override
  String get pdfNeedsWebkit =>
      'Для PDF нужен WebKitGTK: sudo apt install libwebkit2gtk-4.1-0';

  @override
  String get wsCmdExportPdf => 'Экспорт заметки в PDF';

  @override
  String get homeLayoutTitle => 'Вид главной';

  @override
  String get homeLayoutStickers => 'Стикеры';

  @override
  String get homeLayoutStickersAbout =>
      'Две колонки разной высоты, как на сайте';

  @override
  String get homeLayoutChat => 'Чат с собой';

  @override
  String get homeLayoutChatAbout => 'Новое внизу у строки, как переписка';

  @override
  String get homeLayoutTimeline => 'Лента по дням';

  @override
  String get homeLayoutTimelineAbout => 'Одна колонка, точки папок на оси';

  @override
  String chatFiledRule(String folder) {
    return 'Положила в «$folder» по правилу';
  }

  @override
  String chatFiledSimilar(String folder) {
    return 'Положила в «$folder»: похоже на прошлые';
  }

  @override
  String chatFiledAi(String folder) {
    return 'ИИ положил в «$folder»';
  }

  @override
  String chatRemind(String when) {
    return 'Напомню $when';
  }

  @override
  String chatPinnedCount(int index, int total) {
    return '$index из $total';
  }

  @override
  String get lineClear => 'Стереть всё';

  @override
  String get lineCleared => 'Текст стёрт';

  @override
  String get wsCalendar => 'Календарь';

  @override
  String get wsMoveBlock => 'Перетащить';

  @override
  String get chatPinnedAll => 'Все закреплённые';

  @override
  String trayAddCount(int count) {
    return 'Добавить · $count';
  }

  @override
  String get themeDarkFrom => 'Тёмная с';

  @override
  String get themeLightFrom => 'Светлая с';

  @override
  String get noteSwipeTitle => 'Листание заметок';

  @override
  String get noteSwipeOlder => 'Справа налево — прошлая';

  @override
  String get noteSwipeOlderAbout => 'Слева направо — следующая заметка.';

  @override
  String get noteSwipeNewer => 'Справа налево — следующая';

  @override
  String get noteSwipeNewerAbout => 'Слева направо — прошлая заметка.';

  @override
  String get backdropSection => 'Фон';

  @override
  String get backdropTitleNone => 'Без фото';

  @override
  String get backdropTitleOwn => 'Своё фото';

  @override
  String get backdropHint =>
      'Фото ляжет под главную и папки, у заметок фон свой.';

  @override
  String get backdropPick => 'Выбрать фото';

  @override
  String get backdropChange => 'Другое фото';

  @override
  String get backdropRemove => 'Убрать';

  @override
  String get backdropDim => 'Затемнение';

  @override
  String get backdropBlur => 'Размытие';

  @override
  String get backdropFailed => 'Это фото не открылось, выберите другое';

  @override
  String get noteBackdropTitle => 'Фон заметки';

  @override
  String get noteBackdropHint => 'Фото ляжет только под эту заметку.';

  @override
  String get edgeKeepTitle => 'Чтобы корешки не пропадали';

  @override
  String get edgeKeepHint =>
      'Когда Stowa закрыта, корешки возвращает система, и ей нужны эти разрешения.';

  @override
  String get edgeKeepAutostart => 'Автозапуск';

  @override
  String get edgeKeepAlarms => 'Точные будильники';

  @override
  String get edgeKeepBattery => 'Батарея без ограничений';

  @override
  String get edgeKeepOn => 'Включено';

  @override
  String get edgeKeepOff => 'Включить';

  @override
  String get edgeKeepCheck => 'Проверить';

  @override
  String get cmdAsk => 'попроси';

  @override
  String get cmdAskHint => 'ИИ напишет готовые заметки по поручению';

  @override
  String get actionAsk => 'Сделать';

  @override
  String get askRowTitle => 'Сделать через ИИ';

  @override
  String get askRowOffer => 'Напишет новое или поправит готовое';

  @override
  String get askRowEmpty => 'Напиши, что сделать';

  @override
  String get askChip => 'Попросить ИИ';

  @override
  String get askHint => 'Составь список покупок';

  @override
  String askWorking(String request) {
    return 'Делаю: «$request»';
  }

  @override
  String askDoneOne(String title) {
    return 'Готово: «$title»';
  }

  @override
  String askDoneMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Готово: $count заметки',
      many: 'Готово: $count заметок',
      few: 'Готово: $count заметки',
      one: 'Готово: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String get askSourceReason => 'Источник';

  @override
  String get askFailOff => 'ИИ выключен: включи его в настройках';

  @override
  String get askFailNetwork => 'Нет связи с поставщиком ИИ';

  @override
  String get askFailAuth => 'Поставщик не принял ключ ИИ';

  @override
  String get askFailPayment => 'На ключе ИИ кончились деньги';

  @override
  String get askFailRateLimit => 'Поставщик ИИ просит подождать минуту';

  @override
  String get askFailTimeout => 'Модель думала слишком долго, попробуй ещё раз';

  @override
  String get askFailServer => 'Поставщик ИИ не ответил, попробуй ещё раз';

  @override
  String get askFailEmpty => 'Модель ничего не сделала, скажи поручение иначе';

  @override
  String askFailNothing(String query) {
    return 'Не нашёл заметок про «$query»';
  }

  @override
  String get askVoiceFailed => 'Не получилось разобрать голос';

  @override
  String get aiConsentAsks =>
      'Твои поручения ИИ, приложенные к ним файлы и заметки, найденные для них';

  @override
  String get chartOfWeight => 'Вес';

  @override
  String get chartOfSleep => 'Сон';

  @override
  String get chartOfSteps => 'Шаги';

  @override
  String get chartOfWater => 'Вода';

  @override
  String get chartOfPulse => 'Пульс';

  @override
  String get chartOfWorkout => 'Тренировки';

  @override
  String get chartOfMoney => 'Траты';

  @override
  String get chartOfIncome => 'Доходы';

  @override
  String get unitKg => 'кг';

  @override
  String get unitLb => 'фунт.';

  @override
  String get unitH => 'ч';

  @override
  String get unitMin => 'мин';

  @override
  String get unitKm => 'км';

  @override
  String get unitMi => 'миль';

  @override
  String get unitL => 'л';

  @override
  String get unitP => 'стр.';

  @override
  String get unitKcal => 'ккал';

  @override
  String get unitX => 'раз';

  @override
  String get chartPartFood => 'Еда';

  @override
  String get chartPartCafe => 'Кафе';

  @override
  String get chartPartHome => 'Дом';

  @override
  String get chartPartTransport => 'Транспорт';

  @override
  String get chartPartHealth => 'Здоровье';

  @override
  String get chartPartClothes => 'Одежда';

  @override
  String get chartPartFun => 'Отдых';

  @override
  String get chartPartOther => 'Прочее';

  @override
  String get chartPartRun => 'Бег';

  @override
  String get chartPartGym => 'Зал';

  @override
  String get chartPartYoga => 'Йога';

  @override
  String get chartPartSwim => 'Плавание';

  @override
  String get chartPartBike => 'Велосипед';

  @override
  String get chartPartWalk => 'Прогулки';

  @override
  String get chartGoalWord => 'Цель';

  @override
  String get chartTopWord => 'Максимум';

  @override
  String get chartAverageWord => 'Среднее';

  @override
  String chartToGoal(String value) {
    return 'До цели $value';
  }

  @override
  String get chartGoalReached => 'Цель достигнута';

  @override
  String chartAbove(String month, String value) {
    return '$month: на $value больше среднего';
  }

  @override
  String chartBelow(String month, String value) {
    return '$month: на $value меньше среднего';
  }

  @override
  String chartBelowYet(String month, String value) {
    return '$month: пока на $value меньше среднего';
  }

  @override
  String chartMadeOf(String month) {
    return 'Из чего сложился $month';
  }

  @override
  String get chartPeriodMonth => 'Месяц';

  @override
  String get chartPeriodQuarter => '3 месяца';

  @override
  String get chartPeriodYear => 'Год';

  @override
  String get chartPeriodAll => 'Всё';

  @override
  String get chartTotalWord => 'всего';

  @override
  String chartWorkoutDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'тренировки за 16 недель',
      many: 'тренировок за 16 недель',
      few: 'тренировки за 16 недель',
      one: 'тренировка за 16 недель',
    );
    return '$_temp0, на этой $week';
  }

  @override
  String chartRecordDays(int count, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня за 16 недель',
      many: 'дней за 16 недель',
      few: 'дня за 16 недель',
      one: 'день за 16 недель',
    );
    return '$_temp0, на этой $week';
  }

  @override
  String chartDayEmpty(String day) {
    return '$day: ничего';
  }

  @override
  String get chartLatest => 'Последние записи';

  @override
  String chartEmpty(String example) {
    return 'Напиши в строке «$example», и появится первая точка';
  }

  @override
  String get chartEmptyMonth => 'За это время записей нет';

  @override
  String get chartExampleWeight => 'вес 84,1';

  @override
  String get chartExampleMoney => 'такси 120';

  @override
  String get chartExampleWorkout => 'бег 40';

  @override
  String get chartExampleSleep => 'сон 7 ч';

  @override
  String get chartExampleSteps => 'шаги 8000';

  @override
  String get chartExampleWater => 'вода 1,5 л';

  @override
  String get chartExampleIncome => 'зарплата 15000';

  @override
  String get chartMenu => 'Настроить график';

  @override
  String get chartKindLine => 'Линия к цели';

  @override
  String get chartKindRing => 'Кольцо';

  @override
  String get chartKindBars => 'Столбцы по месяцам';

  @override
  String get chartKindDays => 'Календарь дней';

  @override
  String get chartNoGoal => 'Убрать цель';

  @override
  String chartCreate(String title) {
    return 'Создать график: $title';
  }

  @override
  String get chartCreateHint => 'Соберёт записи и будет обновляться сам';

  @override
  String get startGuide => 'Что где';

  @override
  String get guideAttach => 'Фото, камера, файл или ссылка.';

  @override
  String get guideVoice => 'Голосовая заметка, когда строка пуста.';

  @override
  String get guideCatalog => 'Каталог: все папки и заметки деревом.';

  @override
  String get guideMap => 'Карта: где записаны заметки.';

  @override
  String get guideSettings => 'Настройки: вид, поле ввода, ИИ, код.';

  @override
  String askChangedOne(Object title) {
    return 'Изменено: «$title»';
  }

  @override
  String askChangedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изменено $count заметки',
      many: 'Изменено $count заметок',
      few: 'Изменены $count заметки',
      one: 'Изменена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String askDeletedOne(Object title) {
    return 'Удалено: «$title»';
  }

  @override
  String askDeletedMany(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count заметки',
      many: 'Удалено $count заметок',
      few: 'Удалены $count заметки',
      one: 'Удалена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String askMissed(Object count) {
    return 'Не получилось: $count';
  }

  @override
  String get askChangesTitle => 'Что изменилось';

  @override
  String get askChangeCreated => 'Новая заметка';

  @override
  String get askChangeDeleted => 'Теперь в корзине';

  @override
  String askDeleteAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count заметки?',
      many: 'Удалить $count заметок?',
      few: 'Удалить $count заметки?',
      one: 'Удалить $count заметку?',
    );
    return '$_temp0';
  }

  @override
  String get askDeleteYes => 'Удалить';

  @override
  String get askFailMissed => 'Не нашёл, что изменить';

  @override
  String get askFailBlind =>
      'Эта модель не видит картинок, выбери в настройках ИИ другую';

  @override
  String askFailUnreadable(String name) {
    return 'Не получилось прочитать «$name»';
  }

  @override
  String get askFailNoKey => 'Ключ ИИ не читается, вставь его заново';

  @override
  String get aiPausedLost => 'Разбор на паузе: вставь ключ заново';

  @override
  String get aiPauseReasonLost => 'Ключ пропал с устройства';

  @override
  String get aiPauseAdviceLost =>
      'Вставь его ещё раз, поставщик и модель на месте.';

  @override
  String get aiPauseInsertKey => 'Вставить ключ';

  @override
  String get aiKeyNotSaved => 'Телефон не сохранил ключ, попробуй ещё раз';

  @override
  String get askFailTooLong => 'Слишком много за раз, попроси по частям';

  @override
  String get chartOfCalories => 'Калории';

  @override
  String get chartOfProtein => 'Белки';

  @override
  String get chartOfFat => 'Жиры';

  @override
  String get chartOfCarbs => 'Углеводы';

  @override
  String get unitG => 'г';

  @override
  String get chartExampleCalories => 'завтрак 450 ккал';

  @override
  String get foodTitle => 'Калории на фото';

  @override
  String get foodPer100 => 'на 100 г';

  @override
  String foodPack(String grams) {
    return 'упаковка $grams г';
  }

  @override
  String foodMacros(String protein, String fat, String carbs) {
    return 'Белки $protein, жиры $fat, углеводы $carbs на 100 г';
  }

  @override
  String get foodAte => 'Я это съел';

  @override
  String get foodAteTitle => 'Что и сколько съел';

  @override
  String foodAteSave(String kcal) {
    return 'Записать · $kcal ккал';
  }

  @override
  String get foodGrams => 'Сколько граммов';

  @override
  String get chartOfPressure => 'Давление';

  @override
  String get chartOfPressureLow => 'Давление, нижнее';

  @override
  String get photoNumbersTitle => 'Числа на фото';

  @override
  String get photoNumbersSave => 'Записать в заметку';

  @override
  String get photoNumbersPick => 'Проверьте числа';

  @override
  String get photoNumbersSaved => 'Записано в заметку';

  @override
  String get photoRead => 'Прочитать фото';

  @override
  String get photoReading => 'Читаю фото…';

  @override
  String get photoNothing => 'Ни еды, ни чисел на фото не видно';

  @override
  String get tallyAllTime => 'за всё время';

  @override
  String tallyPerDay(String value) {
    return 'в среднем $value в день';
  }

  @override
  String tallyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get answerShow => 'Показать';

  @override
  String get answerNoRecords => 'Записей об этом нет';

  @override
  String get answerCheck => 'Чисел из ответа в заметках нет, проверь их';

  @override
  String get answerKeep => 'В заметку';

  @override
  String get askRowQuestion => 'Спросить ИИ';

  @override
  String get askRowQuestionHint => 'Ответит по твоим заметкам';

  @override
  String get diaryTitle => 'Дневник питания';

  @override
  String get diaryTotal => 'Итого';

  @override
  String get eatenSave => 'Записать';

  @override
  String eatenRowHint(String kcal) {
    return '$kcal · в дневник питания';
  }

  @override
  String get chartOfMileage => 'Пробег';

  @override
  String get chartOfFuel => 'Топливо';

  @override
  String get chartOfConsumption => 'Расход топлива';

  @override
  String insightBelowMore(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'Когда $cause меньше $value, $effect в среднем больше на $diff';
  }

  @override
  String insightBelowLess(
    String cause,
    String value,
    String effect,
    String diff,
  ) {
    return 'Когда $cause меньше $value, $effect в среднем меньше на $diff';
  }

  @override
  String insightWithMore(String cause, String effect, String diff) {
    return 'В дни, когда есть $cause, $effect в среднем больше на $diff';
  }

  @override
  String insightWithLess(String cause, String effect, String diff) {
    return 'В дни, когда есть $cause, $effect в среднем меньше на $diff';
  }

  @override
  String get chartLowWord => 'Минимум';

  @override
  String get chartNowWord => 'Сейчас';

  @override
  String get chartKindPath => 'Путь к цели';

  @override
  String get chartKindLevels => 'Три высоты';

  @override
  String get chartChanges => 'Сколько прибавилось или ушло за месяц';

  @override
  String chartDaysTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get chartPartEarlier => 'Раньше';

  @override
  String get chartOfNote => 'Числа заметки';

  @override
  String get chartExampleNote => 'Аренда: 300';

  @override
  String chartEmptyNote(Object example) {
    return 'Напиши в этой заметке «$example», и появится первая часть';
  }

  @override
  String get chartNeedDates =>
      'Календарю нужны даты: начни строку с «01.12.2026»';

  @override
  String get chartChangesRows => 'Насколько отличается от предыдущей строки';

  @override
  String get chartFromNote => 'График из чисел';

  @override
  String get reminderSeenAction => 'Понятно';

  @override
  String get leadOnTime => 'в срок';

  @override
  String leadMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count минуты',
      many: 'за $count минут',
      few: 'за $count минуты',
      one: 'за $count минуту',
    );
    return '$_temp0';
  }

  @override
  String leadHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count часа',
      many: 'за $count часов',
      few: 'за $count часа',
      one: 'за $count час',
    );
    return '$_temp0';
  }

  @override
  String leadDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count дня',
      many: 'за $count дней',
      few: 'за $count дня',
      one: 'за $count день',
    );
    return '$_temp0';
  }

  @override
  String leadWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count недели',
      many: 'за $count недель',
      few: 'за $count недели',
      one: 'за $count неделю',
    );
    return '$_temp0';
  }

  @override
  String get leadTitle => 'Когда напомнить';

  @override
  String get leadCustom => 'Своё время';

  @override
  String get leadUnitMinutes => 'Минуты';

  @override
  String get leadUnitHours => 'Часы';

  @override
  String get leadUnitDays => 'Дни';

  @override
  String get leadUnitWeeks => 'Недели';

  @override
  String get leadSetting => 'О событиях';

  @override
  String get leadSettingHint =>
      'Когда напомнить, если в заметке есть время: «стрижка в 12».';

  @override
  String get chatRepliesTitle => 'Подписи под заметками';

  @override
  String get chatRepliesHint =>
      'Показывать в чате, куда Stowa положила заметку.';

  @override
  String get actionToastsTitle => 'Сообщения о действиях';

  @override
  String get actionToastsHint =>
      'Всплывают внизу после каждого действия: сохранил, переложил, закрепил.';

  @override
  String get trashKeepTitle => 'Хранить удалённое 30 дней';

  @override
  String get trashKeepHint =>
      'Удалённая заметка лежит в корзине, оттуда её можно вернуть.';

  @override
  String get trashOffHint =>
      'Корзина выключена: удалённая заметка стирается сразу и насовсем.';

  @override
  String get homeTopFold => 'Свернуть верх';

  @override
  String get homeTopUnfold => 'Развернуть верх';

  @override
  String get feedToNewest => 'К новым заметкам';

  @override
  String get settingsSearch => 'Поиск по настройкам';

  @override
  String get settingsSearchEmpty => 'Такой настройки нет';

  @override
  String get settingsSearchEmptyHint => 'Попробуйте назвать её другим словом.';

  @override
  String get edgeLockedTitle => 'Заметки закрыты кодом';

  @override
  String get edgeLockedHint =>
      'Новую можно записать прямо здесь, остальные откроются в Stowa.';

  @override
  String get edgeHiddenTitle => 'Открыты скрытые папки';

  @override
  String get edgeHiddenHint =>
      'Закройте их в Stowa, и заметки снова появятся здесь.';

  @override
  String selFoldersAsk(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count папки? Заметки из них останутся без папки.',
      many: 'Удалить $count папок? Заметки из них останутся без папки.',
      few: 'Удалить $count папки? Заметки из них останутся без папки.',
      one: 'Удалить $count папку? Заметки из неё останутся без папки.',
    );
    return '$_temp0';
  }

  @override
  String selNotesToTrash(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки уйдут в корзину.',
      many: '$count заметок уйдут в корзину.',
      few: '$count заметки уйдут в корзину.',
      one: '$count заметка уйдёт в корзину.',
    );
    return '$_temp0';
  }

  @override
  String selFoldersDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалил $count папки',
      many: 'Удалил $count папок',
      few: 'Удалил $count папки',
      one: 'Удалил $count папку',
    );
    return '$_temp0';
  }

  @override
  String get repeatTitle => 'Повтор';

  @override
  String get repeatNever => 'Не повторять';

  @override
  String get repeatCustom => 'Свой период';

  @override
  String repeatHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'каждые $count часа',
      many: 'каждые $count часов',
      few: 'каждые $count часа',
      one: 'каждые $count час',
    );
    return '$_temp0';
  }

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'каждые $count дня',
      many: 'каждые $count дней',
      few: 'каждые $count дня',
      one: 'каждые $count день',
    );
    return '$_temp0';
  }

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'каждые $count недели',
      many: 'каждые $count недель',
      few: 'каждые $count недели',
      one: 'каждые $count неделю',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'каждые $count месяца',
      many: 'каждые $count месяцев',
      few: 'каждые $count месяца',
      one: 'каждые $count месяц',
    );
    return '$_temp0';
  }

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'каждые $count года',
      many: 'каждые $count лет',
      few: 'каждые $count года',
      one: 'каждые $count год',
    );
    return '$_temp0';
  }

  @override
  String repeatOnDay(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'каждый понедельник',
      'd2': 'каждый вторник',
      'd3': 'каждую среду',
      'd4': 'каждый четверг',
      'd5': 'каждую пятницу',
      'd6': 'каждую субботу',
      'other': 'каждое воскресенье',
    });
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'по будням';

  @override
  String get repeatWeekends => 'по выходным';

  @override
  String repeatMonthDay(Object days) {
    return '$days числа каждого месяца';
  }

  @override
  String get repeatMonthEnd => 'в последний день месяца';

  @override
  String get repeatUnitMonths => 'Месяцы';

  @override
  String get repeatUnitYears => 'Годы';

  @override
  String get plansTitle => 'Планы';

  @override
  String get plansOverdue => 'Просрочено';

  @override
  String get plansEarlier => 'Больше недели назад';

  @override
  String get plansToday => 'Сегодня';

  @override
  String get plansTomorrow => 'Завтра';

  @override
  String get plansByPlace => 'По месту';

  @override
  String get plansEmpty =>
      'Напишите «каждый понедельник вынести мусор», и напоминание появится здесь.';

  @override
  String get plansClear => 'Снять все';

  @override
  String plansCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Снято $count напоминания',
      many: 'Снято $count напоминаний',
      few: 'Снято $count напоминания',
      one: 'Снято $count напоминание',
    );
    return '$_temp0';
  }

  @override
  String get plansMove => 'Перенести';

  @override
  String get plansMoveOnce => 'Перенести только этот раз';

  @override
  String get plansInHour => 'Через час';

  @override
  String get plansTonight => 'Сегодня вечером';

  @override
  String get plansMorning => 'Завтра утром';

  @override
  String get plansNextWeek => 'Через неделю';

  @override
  String get plansPick => 'Выбрать день и время';

  @override
  String get repeatEachHour => 'каждый час';

  @override
  String get repeatEachDay => 'каждый день';

  @override
  String get repeatEachWeek => 'каждую неделю';

  @override
  String get repeatEachYear => 'каждый год';
}
