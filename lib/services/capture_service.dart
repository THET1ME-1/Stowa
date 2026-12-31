import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import '../core/fs/paths.dart' as p;
import 'package:uuid/uuid.dart';

import '../data/db/database.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/rules_repository.dart';
import '../data/repositories/tags_repository.dart';
import '../domain/folder_guess.dart';
import '../domain/inline_tags.dart';
import '../domain/item_kind.dart';
import '../domain/item_title.dart';
import '../domain/short_title.dart';
import '../domain/models.dart';
import '../domain/photo_facts.dart' show photoFactsOf;
import '../data/repositories/places_repository.dart';
import '../domain/place_cue.dart';
import '../domain/recurrence.dart';
import '../domain/reminder_leads.dart';
import '../domain/reminder_parser.dart';
import '../domain/shot_date.dart';
import '../domain/sort_rules.dart';
import '../domain/tag_name.dart';
import 'ai_worker.dart' show aiSortJob;
import 'file_keeper.dart';

export 'file_keeper.dart' show CopyFailure;

/// Сколько читать с начала JPEG ради даты съёмки: сегмент EXIF не длиннее 64 КБ,
/// перед ним бывает JFIF и XMP — с запасом вдвое, это доли миллисекунды.
const _exifHead = 128 * 1024;

/// Когда снят файл: дата из EXIF у JPEG, иначе из имени («VID_20261012_154510.mp4»).
/// Не узнать — null, подпись тогда по дню сохранения.
Future<DateTime?> shotDateOf(PickedFile? file) async {
  if (file == null) return null;
  if (file.mime == 'image/jpeg') {
    try {
      final handle = await File(file.path).open();
      try {
        final taken = photoFactsOf(await handle.read(_exifHead))?.takenAt;
        if (taken != null) return taken;
      } finally {
        await handle.close();
      }
    } on FileSystemException {
      // файл не читается: остаётся дата из имени
    }
  }
  return shotDateFromName(file.name ?? p.basename(file.path));
}

/// Папка серии по двум последним заметкам базы ([seriesOf]).
Future<String?> seriesFolder(AppDatabase db, DateTime now) async {
  final last = await (db.select(db.items)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
        ..limit(2))
      .get();
  return seriesOf([for (final item in last) (folderId: item.folderId, at: item.createdAt)], now);
}

/// Временные папки самого приложения: файл оттуда переносится во вложения, а не копируется.
/// Голосовые пишутся в `tmp`, файлы бота — в `telegram_inbox`; кэш выбора и «Поделиться» добавляет main.
List<Directory> ownTemporaryFolders(Directory filesRoot, [Directory? cache]) => [
  Directory(p.join(filesRoot.path, 'tmp')),
  Directory(p.join(filesRoot.path, 'telegram_inbox')),
  ?cache,
];

class PickedFile {
  const PickedFile({required this.path, required this.mime, required this.size, this.seconds, this.name});

  final String path;
  final String mime;
  final int size;

  /// Под каким именем файл ляжет к заметке; null — как назван у источника.
  /// Фото, вставленное в текст, получает своё: на него ссылается строка `![[имя]]`.
  final String? name;

  /// Длина записи, если её знает тот, кто записывал: голосовое строки.
  final int? seconds;
}

/// Что закинули в строку.
class CaptureInput {
  const CaptureInput({
    this.text = '',
    this.files = const [],
    this.forcedFolderId,
    this.forcedTagNames = const [],
    this.forcedReminder,
    this.remindBefore,
    this.repeat,
    this.detectReminder = true,
    this.asIs = false,
    this.title,
    this.untitled,
    this.here = true,
    this.at,
    this.detectPlace = true,
    this.forcedPlace,
    this.byAi = false,
    this.aiFolderId,
    this.aiTagNames = const [],
  });

  /// Заметку написала модель по поручению строки: в очередь разбора ИИ она не встаёт,
  /// второй платный запрос не нужен.
  final bool byAi;

  /// Папка, которую выбрала модель: `SortedBy.ai`, а не `user`, иначе угадыватель учился бы
  /// на ней, как на руке хозяина. Папка чипом ([forcedFolderId]) главнее.
  final String? aiFolderId;

  /// Теги, которые поставила модель: `TagSource.ai`.
  final List<String> aiTagNames;

  /// Искать место в тексте: «напомни дома». Человек снял чип места — не ищем.
  final bool detectPlace;

  /// Место, выбранное руками: главнее найденного в тексте.
  final PlaceReminder? forcedPlace;

  /// Когда заметка написана, если не сейчас: перенос из Telegram ставит дату сообщения.
  final DateTime? at;

  /// Вещь сохранена тут и сейчас: ей ставится место. Пересланное боту — нет,
  /// его могли написать где угодно и давно.
  final bool here;

  /// Свой заголовок, когда из текста его не взять: «Голосовое».
  final String? title;

  /// Подпись, если ни текст, ни имя файла заголовка не дали: «Фото от 3 ноября».
  /// День — когда снято (EXIF, имя файла), а не когда сохранено: фото июля — «от 15 июля».
  final String Function(DateTime at)? untitled;

  final String text;
  final List<PickedFile> files;

  /// Папка и теги, выбранные человеком чипами: решение человека главнее.
  final String? forcedFolderId;
  final List<String> forcedTagNames;
  final DateTime? forcedReminder;

  /// За сколько минут напомнить, выбранное чипом строки или названное моделью. null — решает
  /// текст: событие с часом звенит, как задано в настройках, остальное — ровно в срок.
  final List<int>? remindBefore;

  /// Повтор, выбранный чипом строки; правило null — человек его снял. Сам выбор null — решает
  /// текст: «каждый понедельник».
  final RepeatChoice? repeat;

  /// Искать дату в тексте. Человек снял чип напоминания — не ищем.
  final bool detectReminder;

  /// «Во Входящие как есть»: без папки, правила и ИИ вещь не трогают.
  final bool asIs;
}

/// Единая точка «сохранить вещь». Запись идёт одной транзакцией без сети,
/// файлы становятся задачами [FileKeeper] в той же транзакции и докладываются
/// после возврата: вещь видна сразу, вложение дорисуется и не потеряется.
class CaptureService {
  CaptureService(
    this._db, {
    required TagsRepository tags,
    required Directory filesRoot,
    DateTime Function()? clock,
    Uuid? uuid,
    FileKeeper? files,
    bool Function()? titleByShot,
    int Function()? workEnd,
    List<int> Function()? remindLeads,
    bool Function()? aiFirst,
  }) : _tags = tags, // ignore: prefer_initializing_formals
       _workEnd = workEnd ?? (() => defaultWorkEnd),
       _remindLeads = remindLeads ?? (() => defaultLeads),
       _aiFirst = aiFirst ?? (() => false),
       _filesRoot = filesRoot, // ignore: prefer_initializing_formals
       _clock = clock ?? DateTime.now,
       _uuid = uuid ?? const Uuid(),
       _titleByShot = titleByShot ?? (() => true),
       files = files ?? FileKeeper(_db, filesRoot: filesRoot, movable: ownTemporaryFolders(filesRoot), clock: clock ?? DateTime.now);

  final AppDatabase _db;
  final TagsRepository _tags;

  /// Подпись «Фото от …» по дню съёмки (по умолчанию) или по дню сохранения — выбор в настройках.
  final bool Function() _titleByShot;

  /// Конец рабочего дня для «после работы», в минутах от полуночи.
  final int Function() _workEnd;

  /// За сколько напоминать о событии с часом, если в тексте не сказано.
  final List<int> Function() _remindLeads;
  List<int> get remindLeads => _remindLeads();

  /// ИИ в приоритете: заметку, которую разложил угадыватель, всё равно проверит модель.
  final bool Function() _aiFirst;

  // заметки с «напомни тут» из текущей пачки: им нужна точка с телефона
  final _wantsHere = <String>{};
  final Directory _filesRoot;
  final DateTime Function() _clock;
  final Uuid _uuid;

  /// Очередь файлов: её же разбирают окно «Поделиться» и фон.
  final FileKeeper files;

  /// Что сделать после сохранения: правила, напоминание, очередь ИИ.
  void Function(String itemId)? afterCapture;

  /// То же для пачки [captureAll] разом: индекс соседей и разбор строятся один раз на пачку,
  /// а не на каждую заметку. Нет — пачка идёт через [afterCapture] по одной.
  void Function(List<String> itemIds)? afterBatch;

  /// Поставить вещи место, где её сохранили. Сохранение не ждёт.
  void Function(String itemId)? stampPlace;

  Future<String> capture(CaptureInput input) async => (await captureAll([input])).single;

  /// Пачка заметок одной транзакцией: на телефоне каждая транзакция — запись на диск, перенос
  /// тысячи сообщений по одной шёл бы минутами. Хранитель файлов, разбор и место запускаются
  /// после неё: изнутри они работали бы с транзакцией, которая уже закрылась.
  Future<List<String>> captureAll(List<CaptureInput> inputs) async {
    // пустой текст годится, только когда заголовок дан: заметка из связи пишется потом
    if (inputs.any((input) => input.text.trim().isEmpty && input.files.isEmpty && (input.title ?? '').trim().isEmpty)) throw ArgumentError('пустую вещь сохранять нечего');
    final ids = <String>[];
    // угадыватель папок — до транзакции: внутри неё он ждал бы идущую постройку, а та ждёт
    // конца транзакции, и встали бы оба
    final index = inputs.every((input) => input.forcedFolderId != null || input.asIs) ? null : await _readyFolders();
    await _db.transaction(() async {
      final rules = await RulesRepository(_db).enabled();
      // свои места один раз на пачку: «буду у Саши» узнаёт место «Саша»
      final places = [for (final place in await PlacesRepository(_db).all()) (id: place.id, name: place.name, kind: place.kind, label: place.label)];
      for (final input in inputs) {
        ids.add(await _insert(input, rules, index, places));
      }
    });

    if (inputs.any((input) => input.files.isNotEmpty)) files.drain().ignore();
    final batch = afterBatch;
    if (batch != null && ids.length > 1) batch(ids);
    for (final (index, id) in ids.indexed) {
      if (batch == null || ids.length == 1) afterCapture?.call(id);
      // «напомни тут» нужна точка, даже если заметку прислали издалека
      if (inputs[index].here || _wantsHere.remove(id)) stampPlace?.call(id);
    }
    return ids;
  }

  // дольше сохранение угадыватель не ждёт
  static const _guessWait = Duration(milliseconds: 300);

  /// Угадыватель папок к сохранению. Обычно он готов сразу: строка ввода держит его свежим.
  /// Не готов за [_guessWait] (хранилище в тысячи заметок режется на слова впервые, идёт
  /// долгая пересборка) — null: заметка ложится без папки, сохранение не ждёт, а разбор
  /// после сохранения ([afterCapture]) раскладывает её, как только угадыватель достроится.
  Future<FolderIndex?> _readyFolders() =>
      ItemsRepository(_db, clock: _clock).folderIndex().then<FolderIndex?>((index) => index).timeout(_guessWait, onTimeout: () => null);

  // одна заметка внутри транзакции [captureAll]; [folders] — угадыватель, если он успел
  Future<String> _insert(CaptureInput input, List<SortRule> enabledRules, FolderIndex? folders, List<KnownPlace> places) async {
    final text = input.text.trim();
    final id = _uuid.v4();
    final now = _clock();
    final firstFile = input.files.isEmpty ? null : input.files.first;
    final byHand = input.forcedFolderId != null || input.asIs;
    final byModel = !byHand && input.aiFolderId != null;
    final found = input.forcedReminder == null && input.detectReminder ? parseReminder(text, now, workEnd: _workEnd(), unseen: input.remindBefore == null) : null;
    // дата уходит из заголовка, если без неё что-то осталось: «23 декабря 13:00 зубной» → «Зубной»
    final rest = found?.restOf(text) ?? '';
    var titleSource = rest.isNotEmpty ? rest : text;
    // и место: «напомни дома купить хлеб» → «Купить хлеб»
    final cue = input.forcedPlace == null && input.detectPlace ? parsePlaceCue(titleSource, places: places) : null;
    // «завтра буду проходить мимо магазина»: день без часа рядом с местом — день места, а не звонок в 9 утра
    final placeDay = cue != null && found != null && !found.hasTime ? DateTime(found.at.year, found.at.month, found.at.day) : null;
    final repeat = input.repeat == null ? found?.repeat : input.repeat!.rule;
    final named = input.forcedReminder ?? (placeDay != null ? null : found?.at);
    // повтор поменяли чипом — первый раз по нему, а не по тексту
    final remindAt = named == null || repeat == null ? named : found?.firstOf(repeat, now) ?? repeat.first(named);
    // модель называет время события, выбранное руками — сам момент напоминания
    final leads = input.remindBefore ?? found?.leads(_remindLeads()) ?? (input.byAi ? _remindLeads() : const [0]);
    final place = input.forcedPlace ?? (cue == null ? null : PlaceReminder(cue.kind, ref: cue.placeId, name: cue.placeName, day: placeDay));
    if (cue != null && cue.restOf(titleSource).isNotEmpty) titleSource = cue.restOf(titleSource);
    final kind = detectKind(text: text, mime: firstFile?.mime);
    // заметка — короткий общий заголовок, а не первая строка целиком (Саня 05.12.2026); у ссылки,
    // фото и файла — как было: их заголовок дадут страница и имя файла
    final short = kind == ItemKind.note && input.title == null ? shortTitle(titleSource) : '';
    final fromContent = short.isNotEmpty ? short : titleFor(titleSource, fileName: firstFile == null ? null : p.basename(firstFile.path));
    final untitled = input.untitled;
    final shot = fromContent.isEmpty && untitled != null && _titleByShot() ? await shotDateOf(firstFile) : null;
    final title = fromContent.isNotEmpty || untitled == null ? fromContent : untitled(shot ?? input.at ?? now);
    final url = firstUrl(text);
    final ownTags = [...input.forcedTagNames.map(normalizeTagName), ...extractInlineTags(text)];

    // правила раньше ИИ: разложили — вещь в очередь ИИ не встаёт
    final rules = byHand || byModel ? const RuleOutcome() : applyRules(enabledRules, text: text, tags: ownTags, host: url?.host, kind: kind);
    final byRule = rules.folderId != null;
    // правила молчат — угадыватель смотрит, в какой папке уже живут слова заметки,
    // ссылки с того же сайта и такие же фото и файлы
    final signals = itemSignals(kind: kind, url: url?.toString(), fileName: firstFile == null ? null : p.basename(firstFile.path));
    // серия — только у живого ввода: у переноса из Telegram время сообщений старое
    final series = byHand || byModel || byRule || folders == null || input.at != null ? null : await seriesFolder(_db, now);
    final guess = byHand || byModel || byRule ? null : folders?.guess(text, signals: signals, series: series);
    final sorted = byHand || byModel || byRule || guess != null;
    await _db
        .into(_db.items)
        .insert(
          ItemsCompanion.insert(
            id: id,
            kind: kind,
            title: input.title ?? title,
            // без текста заголовок дало приложение — имя файла или «Фото от …»: файл на диске им не переименовывается
            titleAuto: Value(input.title == null && titleSource.trim().isEmpty),
            titleShort: Value(short.isNotEmpty),
            body: Value(text),
            url: Value(url?.toString()),
            folderId: Value(input.forcedFolderId ?? (byModel ? input.aiFolderId : null) ?? rules.folderId ?? guess?.folderId),
            sortedBy: Value(
              byHand
                  ? SortedBy.user
                  : byModel
                  ? SortedBy.ai
                  : byRule
                  ? SortedBy.rule
                  : guess != null
                  ? SortedBy.similar
                  : SortedBy.none,
            ),
            // заметку модели второй раз модели не отдаём: без папки она так и лежит разобранной
            sortState: Value(sorted || input.byAi ? SortState.sorted : SortState.pending),
            reminderAt: Value(remindAt),
            remindBefore: Value(remindAt == null ? null : packLeads(leadsOf(remindAt, leads, now, repeats: repeat != null))),
            remindRepeat: Value(remindAt == null ? null : repeat?.toString()),
            remindPlace: Value(place?.kind),
            remindLatitude: Value(place?.latitude),
            remindLongitude: Value(place?.longitude),
            remindPlaceName: Value(place?.name),
            remindPlaceRef: Value(place?.ref),
            remindPlaceDay: Value(place?.day),
            durationSeconds: Value(input.files.map((file) => file.seconds).nonNulls.firstOrNull),
            createdAt: input.at ?? now,
            updatedAt: input.at ?? now,
          ),
        );
    // выбранные руками ставятся первыми, тег из текста их источник не перебьёт
    for (final raw in input.forcedTagNames) {
      await _linkTag(id, raw, TagSource.user);
    }
    for (final name in extractInlineTags(text)) {
      await _linkTag(id, name, TagSource.inline);
    }
    for (final name in rules.tags) {
      await _linkTag(id, name, TagSource.rule);
    }
    for (final name in input.aiTagNames) {
      await _linkTag(id, name, TagSource.ai);
    }
    // папки так и нет — вещь ждёт ключ ИИ; без ключа или сети задача просто лежит.
    // голосовое ждёт всегда: его расшифрует модель речи, если она выбрана.
    // ИИ в приоритете — модели уходит и догадка угадывателя, но только живой ввод:
    // перенос из Telegram на тысячи заметок не превращается в тысячи платных запросов
    final checkGuess = guess != null && input.at == null && _aiFirst();
    if (!input.byAi && (!sorted || checkGuess || kind == ItemKind.voice)) await _db.into(_db.aiJobs).insert(AiJobsCompanion.insert(itemId: id, kind: aiSortJob, nextTryAt: now));
    // файлы — задачами в той же транзакции: вещь без своего файла не останется
    await files.enqueue(id, input.files);
    if (place?.kind == PlaceReminderKind.point && place?.latitude == null) _wantsHere.add(id);
    return id;
  }

  /// Очередь файлов разобрана: всё, что можно было положить, лежит.
  Future<void> settled() => files.drain();

  /// Файлы, которые не удалось сохранить.
  Stream<CopyFailure> get copyFailures => files.failures;

  Future<void> _linkTag(String itemId, String raw, TagSource source) async {
    final tag = await _tags.ensure(raw);
    await _db
        .into(_db.itemTags)
        .insert(
          ItemTagsCompanion.insert(itemId: itemId, tagId: tag.id, source: source),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Дописать файлы к готовой вещи со страницы правки: встают после уже приложенных.
  /// Возвращает номера новых вложений — тех, что уже легли.
  Future<List<String>> attach(String itemId, List<PickedFile> files) async {
    Future<List<Attachment>> all() => (_db.select(_db.attachments)..where((t) => t.itemId.equals(itemId))..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    final before = {for (final row in await all()) row.id};
    final waiting = await (_db.select(_db.fileJobs)..where((t) => t.itemId.equals(itemId))).get().then((rows) => rows.length);
    final from = before.length + waiting;
    await this.files.enqueue(itemId, files, from: from);
    await this.files.drain();
    return [for (final row in await all()) if (!before.contains(row.id) && row.position >= from) row.id];
  }

  /// Вещам без текста, которым раньше в заголовок шло имя файла, дать заголовок по
  /// нынешнему правилу: человеческое имя без расширения, машинное — подпись [untitled].
  /// Заголовок, который человек поменял, не трогается: он уже не совпадает с именем.
  Future<void> retitleFileNames(String Function({required String mime, required String fileName, required DateTime at}) untitled) async {
    final rows = await _db.customSelect('''
SELECT items.id AS id, items.title AS title, items.created_at AS created_at, attachments.path AS path, attachments.mime AS mime
FROM items JOIN attachments ON attachments.item_id = items.id AND attachments.position = 0
WHERE items.deleted_at IS NULL AND trim(items.body) = ''
''', readsFrom: {_db.items, _db.attachments}).get();
    for (final row in rows) {
      // файл хранится как «номер_имя»: имя — то, что было в заголовке
      final stored = p.basename(row.read<String>('path'));
      final fileName = stored.substring(stored.indexOf('_') + 1);
      if (row.read<String>('title') != fileName) continue;
      final fromName = titleFor('', fileName: fileName);
      final createdAt = _db.typeMapping.read(DriftSqlType.dateTime, row.data['created_at'])!;
      final title = fromName.isNotEmpty ? fromName : untitled(mime: row.read<String>('mime'), fileName: fileName, at: createdAt);
      await (_db.update(_db.items)..where((t) => t.id.equals(row.read<String>('id')))).write(ItemsCompanion(title: Value(title), titleAuto: const Value(true)));
    }
  }

  /// Подписи «Фото от …» — по выбранному дню: [byShot] — съёмки (EXIF, факт `takenAt`,
  /// или имя файла), иначе сохранения. Трогается только подпись, которую дало приложение
  /// (по одному из двух дней): название, которое человек поменял, остаётся как есть.
  Future<void> retitleUntitled(String Function({required String mime, required String fileName, required DateTime at}) untitled, {required bool byShot}) async {
    final rows = await _db.customSelect('''
SELECT items.id AS id, items.title AS title, items.created_at AS created_at, attachments.path AS path, attachments.mime AS mime,
  (SELECT facts.value FROM facts WHERE facts.item_id = items.id AND facts.kind = 'takenAt' LIMIT 1) AS taken
FROM items JOIN attachments ON attachments.item_id = items.id AND attachments.position = 0
WHERE items.deleted_at IS NULL AND trim(items.body) = ''
''', readsFrom: {_db.items, _db.attachments, _db.facts}).get();
    for (final row in rows) {
      final fileName = p.basename(row.read<String>('path')).replaceFirst(RegExp(r'^\d+_'), '');
      final mime = row.read<String>('mime');
      final shot = DateTime.tryParse(row.readNullable<String>('taken') ?? '') ?? shotDateFromName(fileName);
      if (shot == null) continue;
      final createdAt = _db.typeMapping.read(DriftSqlType.dateTime, row.data['created_at'])!;
      final title = row.read<String>('title');
      final bySaved = untitled(mime: mime, fileName: fileName, at: createdAt);
      final byShotTitle = untitled(mime: mime, fileName: fileName, at: shot);
      if (title != bySaved && title != byShotTitle) continue;
      final wanted = byShot ? byShotTitle : bySaved;
      if (wanted == title) continue;
      await (_db.update(_db.items)..where((t) => t.id.equals(row.read<String>('id')))).write(ItemsCompanion(title: Value(wanted), titleAuto: const Value(true)));
    }
  }

  /// Заметки, которые раньше записались ссылкой из-за адреса внутри текста, — снова заметки.
  /// И наоборот: ссылка с превью, которую правка сделала заметкой из-за длинного заголовка, — снова ссылка.
  Future<void> reclassifyNotes() async {
    final previewed = await (_db.select(_db.items)..where((t) => t.kind.equals(ItemKind.note.name) & t.previewAt.isNotNull() & t.url.isNotNull() & t.deletedAt.isNull())).get();
    for (final item in previewed) {
      final kind = detectKind(text: item.body);
      if (kind == ItemKind.note) continue;
      await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(ItemsCompanion(kind: Value(kind)));
    }
    final rows = await (_db.select(_db.items)..where((t) => t.kind.isIn([ItemKind.link.name, ItemKind.video.name]) & t.deletedAt.isNull())).get();
    for (final item in rows) {
      final files = await (_db.select(_db.attachments)..where((t) => t.itemId.equals(item.id))).get();
      // адрес только в своём поле, а в тексте подпись: это ссылка, судить по тексту нечего
      if (files.isNotEmpty || firstUrl(item.body) == null || detectKind(text: item.body) != ItemKind.note) continue;
      await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(const ItemsCompanion(kind: Value(ItemKind.note)));
    }
  }

  /// Названия мест, записанные до `streetOf`, — «улица, город, страна, город»: оставить улицу и город.
  Future<void> shortenPlaceNames() async {
    String? short(String? name) {
      final parts = name?.split(',').map((part) => part.trim()).toList();
      if (parts == null || parts.length < 3) return null;
      return '${parts.first}, ${parts.last}';
    }

    final rows = await (_db.select(_db.items)..where((t) => t.placeName.like('%,%,%') | t.remindPlaceName.like('%,%,%'))).get();
    for (final item in rows) {
      final place = short(item.placeName);
      final remind = short(item.remindPlaceName);
      await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(
        ItemsCompanion(
          placeName: place == null ? const Value.absent() : Value(place),
          remindPlaceName: remind == null ? const Value.absent() : Value(remind),
        ),
      );
    }
  }

  /// Картинкам, сохранённым до учёта размеров, дописать размер. Пропавший файл пропускается.
  Future<void> fillImageSizes() async {
    final missing = await (_db.select(_db.attachments)..where((t) => t.mime.isIn(shownImageTypes) & t.width.isNull())).get();
    for (final file in missing) {
      final full = p.join(_filesRoot.path, file.path);
      if (!await File(full).exists()) continue;
      final size = await imageSizeOfFile(full);
      if (size == null) continue;
      await (_db.update(_db.attachments)..where((t) => t.id.equals(file.id))).write(AttachmentsCompanion(width: Value(size.width), height: Value(size.height)));
    }
  }
}
