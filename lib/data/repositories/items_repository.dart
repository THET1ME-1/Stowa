import 'dart:async';
import 'dart:math' as math;
import 'package:drift/drift.dart';

import 'package:flutter/painting.dart' show Color;

import '../../domain/chart.dart' show withoutCharts;
import '../../core/theme/folder_palette.dart';
import '../../core/user_first.dart';
import '../../domain/folder_guess.dart';
import '../../domain/image_fingerprint.dart';
import '../../domain/item_kind.dart';
import '../../domain/json_canvas.dart' show canvasCover;
import '../../domain/line_query.dart' show searchWords;
import '../../domain/models.dart';
import '../../domain/money.dart' show sumByCurrency;
import '../../domain/note_links.dart';
import '../../domain/place_groups.dart';
import '../../domain/qr.dart' show QrKind, parseQr;
import '../../domain/related.dart';
import '../../domain/recurrence.dart';
import '../../domain/reminder_leads.dart';
import '../../domain/search_query.dart';
import '../../domain/search_rank.dart';
import '../../domain/url_key.dart';
import '../../domain/vault_note.dart' show packVaultProperties;
import '../../domain/word_forms.dart';
import '../../services/notice_service.dart' show Notice, noticeText;
import '../../services/reminder_service.dart' show Reminder, hiddenReminderPayload, noteReminders, reminderText;
import '../db/database.dart';
import '../recompute.dart';

/// Напоминание заметки, как оно лежит в базе: время, отметки, отложенный звонок, повтор.
typedef RemindState = ({DateTime? at, String? before, DateTime? again, String? repeat});

/// Напоминание для экрана «Планы». [at] — незакрытый раз из базы, у напоминания по месту — null.
class Plan {
  const Plan({required this.card, this.at, this.again, this.repeat, this.place});

  final ItemCard card;
  final DateTime? at;

  /// «Через час» с уведомления повтора.
  final DateTime? again;
  final Recurrence? repeat;
  final PlaceReminder? place;
}

/// Вещь целиком: запись, теги с источником и вложения по порядку.
class ItemFull {
  const ItemFull({required this.item, required this.tags, required this.attachments, this.copying = 0});

  final Item item;
  final Map<String, TagSource> tags;
  final List<Attachment> attachments;

  /// Сколько файлов ещё ложится во вложения.
  final int copying;
}

/// Среди каких заметок листать свайпом: среди всех по времени (главная, поиск, уведомление),
/// в одной папке по времени или по видимому списку экрана — с его фильтром и сортировкой.
class NoteScope {
  const NoteScope.all() : inFolder = false, folderId = null, ids = null;

  /// [folderId] пустой — «Без папки».
  const NoteScope.folder(this.folderId) : inFolder = true, ids = null;

  /// Заметки в порядке от прошлой к следующей, как их видно на экране.
  const NoteScope.list(List<String> this.ids) : inFolder = false, folderId = null;

  final bool inFolder;
  final String? folderId;
  final List<String>? ids;
}

/// Карточка для лент: то, что нужно, чтобы нарисовать вещь в списке.
class ItemCard {
  const ItemCard({
    required this.id,
    required this.title,
    required this.kind,
    required this.folderId,
    required this.sortState,
    required this.createdAt,
    this.body = '',
    this.url,
    this.folderName,
    this.folderIcon,
    this.folderColor,
    this.reminderAt,
    this.thumbPath,
    this.thumbRatio,
    this.tags = const [],
    this.filePath,
    this.fileMime,
    this.fileSize = 0,
    this.transcript,
    this.durationSeconds,
    this.latitude,
    this.longitude,
    this.placeName,
    this.copying = 0,
    this.fileCount = 0,
    this.gone = false,
    this.hasCopy = false,
    this.mainColor,
    this.pinned = false,
    this.sortedBy = SortedBy.none,
    this.repeat,
  });

  /// Повтор напоминания; [reminderAt] у него — ближайший раз впереди.
  final Recurrence? repeat;

  /// Закреплена наверху главной.
  final bool pinned;

  /// Кто положил в папку: правило, угадыватель по похожим, ИИ или человек. Чат с собой
  /// говорит об этом строкой под заметкой.
  final SortedBy sortedBy;

  /// Главный цвет картинки или обложки «#1E3CC8»: доска «по цвету». Нет картинки — null.
  final String? mainColor;

  /// Сколько файлов вещи ещё ложится во вложения.
  final int copying;

  /// Сколько файлов у заметки: больше одного — на плитке «+N», остальные не теряются из виду.
  final int fileCount;

  /// Ссылка больше не открывается; [hasCopy] — текст статьи сохранён в Stowa.
  final bool gone;
  final bool hasCopy;

  /// Та же карточка в другом месте: событие и заведение стоят на карте там, где они есть.
  /// Та же карточка в другой точке. [name] null — имя места не известно: прежнее имя
  /// места сохранения к новой точке не относится и тоже снимается.
  ItemCard placedAt(double latitude, double longitude, String? name) => ItemCard(
    id: id,
    title: title,
    kind: kind,
    folderId: folderId,
    sortState: sortState,
    createdAt: createdAt,
    body: body,
    url: url,
    folderName: folderName,
    folderIcon: folderIcon,
    folderColor: folderColor,
    reminderAt: reminderAt,
    thumbPath: thumbPath,
    thumbRatio: thumbRatio,
    tags: tags,
    filePath: filePath,
    fileMime: fileMime,
    fileSize: fileSize,
    transcript: transcript,
    durationSeconds: durationSeconds,
    latitude: latitude,
    longitude: longitude,
    placeName: name,
    copying: copying,
    fileCount: fileCount,
    gone: gone,
    hasCopy: hasCopy,
    mainColor: mainColor,
    pinned: pinned,
    sortedBy: sortedBy,
    repeat: repeat,
  );

  /// Где вещь сохранена. Пусто — место не снималось.
  final double? latitude;
  final double? longitude;
  final String? placeName;

  final String id;
  final String title;
  final ItemKind kind;
  final String? folderId;
  final SortState sortState;
  final DateTime createdAt;
  final String body;
  final String? url;
  final String? folderName;
  final String? folderIcon;

  /// Цвет папки из палитры: метка заметки в ленте того же цвета, что и папка.
  final Color? folderColor;
  final DateTime? reminderAt;

  /// Первая картинка вещи, путь от папки приложения.
  final String? thumbPath;

  /// Высота к ширине первой картинки; неизвестна у сохранённых до учёта размеров.
  final double? thumbRatio;
  final List<String> tags;

  /// Первое вложение любого вида: голосовое, ролик, файл.
  final String? filePath;
  final String? fileMime;
  final int fileSize;
  final String? transcript;

  /// Длина ролика по ссылке, если страница её назвала.
  final int? durationSeconds;
}

/// Откуда связь: `[[…]]` в тексте этой заметки, `[[…]]` в тексте той (обратная),
/// «+ Связь», ИИ по ключу, похожие по словам или сайту.
enum LinkKind { text, backlink, manual, ai, similar }

/// Связанная заметка и почему: у ИИ — [reason], у похожих — [why] (общие слова, сайт).
typedef LinkedNote = ({ItemCard card, LinkKind kind, String? reason, Related? why});

/// Вещи и связи между ними для графа.
class GraphData {
  const GraphData({required this.nodes, required this.edges});

  final List<ItemCard> nodes;
  final List<(String, String)> edges;
}

/// Другая заметка с той же ссылкой или той же картинкой.
class RepeatNote {
  const RepeatNote({required this.id, required this.title, required this.folderName, required this.createdAt});

  final String id;
  final String title;
  final String? folderName;
  final DateTime createdAt;
}

/// Вещь сохранена дома или на работе, если не дальше этого от их середины: двор и офисное здание.
const _markMeters = 250.0;

/// Куда переложили, если в «Без папки»: в исправлениях это пустая строка, а не id папки.
const noFolder = '';

/// Что нашёл поиск и каким запросом: с фильтрами или, если они ничего не дали, простыми словами.
class SearchFound {
  const SearchFound(this.results, this.query, {this.spentFolder, this.total = const []});

  static const none = SearchFound([], SearchQuery());

  final List<SearchResult> results;
  final SearchQuery query;

  /// «Потратил на ремонт»: папка, которую узнал поиск, и итог по валютам всех её заметок с ценой.
  final String? spentFolder;
  final List<(double, String)> total;
}

/// Найденная вещь: карточка и что в ней совпало.
class SearchResult {
  const SearchResult({required this.card, required this.hit});

  final ItemCard card;
  final SearchHit hit;
}

// карточка целиком: вещь, её папка, первая картинка и теги одним запросом
/// Кандидатов поиска из индекса — лучших по нему; ещё 500 свежих заметок ловят опечатки.
const _indexCandidates = 400;

/// Заметок в порции ранжирования строки: между порциями — кадр.
const _rankChunk = 80;

const _cardSelect = '''
SELECT items.*, folders.name AS folder_name, folders.icon AS folder_icon, folders.color AS folder_color, folders.sort_order AS folder_order,
  -- своя картинка главнее, у ссылки и ролика без неё — обложка превью
  coalesce((SELECT attachments.path FROM attachments
    WHERE attachments.item_id = items.id AND attachments.mime IN ($shownImageMimes)
    ORDER BY attachments.position LIMIT 1), items.cover_path) AS thumb_path,
  -- пропорция того, что на плитке: своей картинки, а без неё — кадра своего ролика
  coalesce((SELECT CAST(attachments.height AS REAL) / attachments.width FROM attachments
    WHERE attachments.item_id = items.id AND attachments.mime IN ($shownImageMimes) AND attachments.width > 0
    ORDER BY attachments.position LIMIT 1),
  (SELECT CAST(attachments.height AS REAL) / attachments.width FROM attachments
    WHERE attachments.item_id = items.id AND attachments.mime LIKE 'video/%' AND attachments.width > 0
      AND NOT EXISTS (SELECT 1 FROM attachments AS pictures WHERE pictures.item_id = items.id AND pictures.mime IN ($shownImageMimes))
    ORDER BY attachments.position LIMIT 1)) AS thumb_ratio,
  (SELECT group_concat(tags.name, char(31)) FROM item_tags JOIN tags ON tags.id = item_tags.tag_id
    WHERE item_tags.item_id = items.id) AS tag_names,
  (SELECT attachments.path || char(31) || attachments.mime || char(31) || attachments.size FROM attachments
    WHERE attachments.item_id = items.id ORDER BY attachments.position LIMIT 1) AS first_file,
  (SELECT count(*) FROM file_jobs WHERE file_jobs.item_id = items.id) AS copying,
  (SELECT count(*) FROM attachments WHERE attachments.item_id = items.id) AS file_count,
  -- у мёртвой ссылки — сохранён ли текст статьи; у живой не важно, лишнего запроса нет
  CASE WHEN items.gone_at IS NULL THEN 0
    ELSE EXISTS (SELECT 1 FROM facts WHERE facts.item_id = items.id AND facts.kind = 'articleText') END AS has_copy,
  (SELECT facts.detail FROM facts WHERE facts.item_id = items.id AND facts.extractor = 'colors'
    ORDER BY facts.position LIMIT 1) AS main_color
FROM items LEFT JOIN folders ON folders.id = items.folder_id AND folders.deleted_at IS NULL
WHERE items.deleted_at IS NULL''';

/// Напоминание по месту из строки заметки; нет — null.
PlaceReminder? placeReminderOf(Item item) => item.remindPlace == null
    ? null
    : PlaceReminder(
        item.remindPlace!,
        latitude: item.remindLatitude,
        longitude: item.remindLongitude,
        name: item.remindPlaceName,
        ref: item.remindPlaceRef,
        day: item.remindPlaceDay,
      );

/// Угадыватель папки одной базы между вызовами: что уже разрезано на слова и что собрано.
class _FolderGuess {
  final memory = FolderMemory();

  /// Из чего собран [index]: заметки папок с отметками правки, имена папок, вынутое человеком.
  String? signature;
  FolderIndex? index;

  /// Конец идущей постройки: следующая ждёт его.
  Future<void> turn = Future<void>.value();
}

class ItemsRepository {
  ItemsRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  /// Название и текст заметок для поиска строки, пока их не правили (сверка по времени правки
  /// и длине): каждая буква не тянет из базы заново мегабайты текста.
  final _texts = <String, ({DateTime edited, int size, String title, String body, String deep})>{};

  /// Сейчас: догадка угадывателя становится образцом через неделю ([folderDocs]).
  final DateTime Function() _clock;

  final AppDatabase _db;

  /// Текст вещи поправили: факты из него пересчитываются, не дожидаясь запуска.
  void Function(String itemId)? onEdited;

  // таблицы карточки: лента перерисуется, когда изменится любая
  Set<ResultSetImplementation<dynamic, dynamic>> get _cardTables => {_db.items, _db.folders, _db.attachments, _db.fileJobs, _db.itemTags, _db.tags};

  /// Лежит ли уже в заметках картинка из галереи: то же имя файла и тот же размер в точках.
  /// Путь бывает во входящих с номером порядка («0_имя») и у заметки без него.
  Future<bool> hasPicture(String name, int width, int height) async {
    final rows = await _db
        .customSelect(
          'SELECT attachments.path AS path FROM attachments JOIN items ON items.id = attachments.item_id '
          'WHERE items.deleted_at IS NULL AND attachments.width = ? AND attachments.height = ? AND attachments.path LIKE ?',
          variables: [Variable.withInt(width), Variable.withInt(height), Variable.withString('%$name')],
          readsFrom: {_db.attachments, _db.items},
        )
        .get();
    return rows.any((row) => row.read<String>('path').split('/').last.replaceFirst(RegExp(r'^\d+_'), '') == name);
  }

  /// Самая ранняя другая заметка с той же ссылкой или той же картинкой, иначе null.
  /// Ссылки сравниваются по [urlKey], картинки — отпечатком не дальше [repeatDistance] бит.
  Future<RepeatNote?> repeatOf(String id) async {
    final self = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (self == null) return null;
    final repeats = <String>{};
    if (self.url case final url?) {
      final key = urlKey(url);
      final linked = await (_db.select(_db.items)..where((t) => t.url.isNotNull() & t.deletedAt.isNull() & t.id.equals(id).not())).get();
      repeats.addAll([for (final other in linked) if (urlKey(other.url!) == key) other.id]);
    }
    final prints = await (_db.select(_db.facts)..where((t) => t.kind.equals(FactKind.fingerprint.name))).get();
    final mine = [for (final fact in prints) if (fact.itemId == id) parseFingerprint(fact.value)];
    if (mine.isNotEmpty) {
      for (final fact in prints) {
        if (fact.itemId == id) continue;
        final other = parseFingerprint(fact.value);
        if (mine.any((print) => fingerprintDistance(print, other) <= repeatDistance)) repeats.add(fact.itemId);
      }
    }
    if (repeats.isEmpty) return null;
    final query = _db.select(_db.items).join([leftOuterJoin(_db.folders, _db.folders.id.equalsExp(_db.items.folderId) & _db.folders.deletedAt.isNull())])
      ..where(_db.items.id.isIn(repeats) & _db.items.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(_db.items.createdAt)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final item = row.readTable(_db.items);
    return RepeatNote(id: item.id, title: item.title, folderName: row.readTableOrNull(_db.folders)?.name, createdAt: item.createdAt);
  }

  /// Повтор, который обновляется, когда меняются заметки или их факты: отпечаток картинки приходит позже.
  Stream<RepeatNote?> watchRepeatOf(String id) =>
      _db.changesOf([_db.items, _db.facts, _db.folders]).asyncMap((_) => repeatOf(id));

  Future<ItemFull?> get(String id) async {
    final item = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (item == null) return null;
    final tagRows = await (_db.select(_db.itemTags).join([
      innerJoin(_db.tags, _db.tags.id.equalsExp(_db.itemTags.tagId)),
    ])..where(_db.itemTags.itemId.equals(id))).get();
    final attachments =
        await (_db.select(_db.attachments)
              ..where((t) => t.itemId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final copying = await (_db.select(_db.fileJobs)..where((t) => t.itemId.equals(id))).get();
    return ItemFull(
      item: item,
      tags: {for (final row in tagRows) row.readTable(_db.tags).name: row.readTable(_db.itemTags).source},
      attachments: attachments,
      copying: copying.length,
    );
  }

  /// Последние живые вещи, новые первыми. Ничья разрешается по id, иначе
  /// SQLite отдаёт равные строки в любом порядке, и лента тасуется сама.
  Stream<List<ItemCard>> watchRecent({int limit = 20}) {
    return _db
        .customSelect(
          // закреплённые стоят своим блоком над лентой, второй раз в ней не показываются
          '$_cardSelect AND items.pinned_at IS NULL ORDER BY items.created_at DESC, items.id DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
          readsFrom: _cardTables,
        )
        .watch()
        .map((rows) => [for (final row in rows) _card(row)]);
  }

  /// Закреплённые наверху главной: последняя закреплённая первой.
  Stream<List<ItemCard>> watchPinned() {
    return _db
        .customSelect('$_cardSelect AND items.pinned_at IS NOT NULL ORDER BY items.pinned_at DESC, items.id DESC', readsFrom: _cardTables)
        .watch()
        .map((rows) => [for (final row in rows) _card(row)]);
  }

  /// Закрепить заметку наверху главной ([at] — когда) или открепить (null). Это не правка
  /// заметки: время правки не меняется, а в файл уходит свойство `pinned`.
  Future<void> setPinned(String id, DateTime? at) {
    return (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(pinnedAt: Value(at)));
  }

  /// Закрепить заметку в уведомлениях или убрать оттуда. Не правка: время правки стоит, в
  /// файл не идёт — у каждого телефона свои закреплённые.
  Future<void> setNoticed(String id, bool on) {
    return (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(noticeAt: Value(on ? _clock() : null)));
  }

  Future<bool> isNoticed(String id) async =>
      (await (_db.select(_db.items)..where((t) => t.id.equals(id) & t.noticeAt.isNotNull())).getSingleOrNull()) != null;

  /// Заметки, закреплённые в уведомлениях, старые первыми. Из скрытой папки — [hiddenTitle]
  /// без текста и адресом `hidden:…`: уведомление видно на экране блокировки.
  Stream<List<Notice>> watchNotices({String hiddenTitle = ''}) {
    return _db
        .customSelect(
          'SELECT items.*, coalesce(folders.hidden, 0) AS in_hidden FROM items LEFT JOIN folders ON folders.id = items.folder_id '
          'WHERE items.notice_at IS NOT NULL AND items.deleted_at IS NULL ORDER BY items.notice_at, items.id',
          readsFrom: {_db.items, _db.folders},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              if (row.read<bool>('in_hidden'))
                (id: hiddenReminderPayload(row.read<String>('id')), title: hiddenTitle, body: '')
              else
                (id: row.read<String>('id'), title: shownTitle(row.read<String>('title')), body: noticeText(row.read<String>('title'), row.read<String>('body'))),
          ],
        );
  }

  /// Когда заметка закреплена: «Отменить» у открепления возвращает её на прежнее место в блоке.
  Future<DateTime?> pinnedAt(String id) async =>
      (await (_db.selectOnly(_db.items)..addColumns([_db.items.pinnedAt])..where(_db.items.id.equals(id))).getSingleOrNull())?.read(_db.items.pinnedAt);

  /// Карточки этих заметок в том же порядке: экраны возврата получают список id, а рисуют ленту.
  Stream<List<ItemCard>> watchCards(List<String> ids) {
    if (ids.isEmpty) return Stream.value(const []);
    return _db
        .customSelect('$_cardSelect AND items.id IN (${List.filled(ids.length, '?').join(', ')})', variables: [for (final id in ids) Variable.withString(id)], readsFrom: _cardTables)
        .watch()
        .map((rows) {
          final cards = {for (final row in rows) row.read<String>('id'): _card(row)};
          return [for (final id in ids) ?cards[id]];
        });
  }

  /// Ближайшие напоминания с этого момента, по времени. Их мало, поэтому
  /// отбор идёт в Dart: время хранится текстом, сравнивать строки ненадёжно.
  Stream<List<ItemCard>> watchUpcoming(DateTime now, {int limit = 12}) {
    return _db
        .customSelect('$_cardSelect AND items.reminder_at IS NOT NULL', readsFrom: _cardTables)
        .watch()
        .map((rows) {
      final cards = [for (final row in rows) _card(row)].where((card) => !card.reminderAt!.isBefore(now)).toList()
        ..sort((a, b) => a.reminderAt!.compareTo(b.reminderAt!));
      return cards.take(limit).toList();
    });
  }

  /// Всё, о чём Stowa напомнит или уже напомнила: по времени и по месту.
  Stream<List<Plan>> watchPlans() => _db
      .customSelect('$_cardSelect AND (items.reminder_at IS NOT NULL OR items.remind_place IS NOT NULL)', readsFrom: _cardTables)
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            if (_db.items.map(row.data) case final item)
              Plan(
                card: _card(row),
                at: item.reminderAt,
                again: item.remindAgain,
                repeat: item.reminderAt == null ? null : Recurrence.parse(item.remindRepeat),
                place: placeReminderOf(item),
              ),
        ],
      );

  static const _itemTags = '''
coalesce((SELECT group_concat(tags.name, ' ') FROM item_tags JOIN tags ON tags.id = item_tags.tag_id
    WHERE item_tags.item_id = items.id), '')''';

  // текст заметки глазами угадывателя: название, текст, описание ИИ, расшифровка, превью страницы и теги
  static const _folderText = '''
items.title || ' ' || items.body || ' ' || coalesce(items.ai_description, '') || ' ' || coalesce(items.transcript, '') || ' ' ||
  coalesce(items.preview_text, '') || ' ' || $_itemTags''';

  // всё про заметки папок, кроме самого текста: менялся ли он, видно по времени правки,
  // длине и тегам. Мегабайты текста на каждую запись в базу из неё не тянутся
  static const _folderNotesSql = '''
SELECT items.id AS id, items.folder_id AS folder_id, items.kind AS kind, items.url AS url,
  items.updated_at AS updated_at,
  length(items.title) + length(items.body) + length(coalesce(items.ai_description, '')) +
    length(coalesce(items.transcript, '')) + length(coalesce(items.preview_text, '')) AS size,
  $_itemTags AS tags,
  (SELECT attachments.path FROM attachments WHERE attachments.item_id = items.id ORDER BY attachments.position LIMIT 1) AS file_path,
  -- кто разложил и подтвердил ли человек: догадки угадывателя образцом идут не сразу
  items.sorted_by AS sorted_by, items.opened_at AS opened_at, items.created_at AS created_at
FROM items JOIN folders ON folders.id = items.folder_id AND folders.deleted_at IS NULL
WHERE items.deleted_at IS NULL''';

  /// Догадка угадывателя (`similar`) становится образцом папки, когда человек её подтвердил:
  /// открыл заметку и оставил там или неделю не перекладывал. Неподтверждённая — не образец:
  /// одна ошибка («смета» к статьям) иначе тянет следующие по тем же приметам, и так по кругу.
  static const _confirmAfter = Duration(days: 7);

  bool _isSample(QueryRow row, DateTime now) {
    if (row.read<String>('sorted_by') != SortedBy.similar.name) return true;
    if (row.data['opened_at'] != null) return true;
    final created = _db.typeMapping.read(DriftSqlType.dateTime, row.data['created_at'])!;
    return now.difference(created) >= _confirmAfter;
  }

  /// Имена живых папок: по ним угадыватель видит тему ещё пустой папки.
  Future<List<FolderLabel>> folderLabels() async => [
    for (final folder in await (_db.select(_db.folders)..where((t) => t.deletedAt.isNull())).get()) FolderLabel(folder.id, folder.name),
  ];

  // заметки, которые человек вынул из папки и не вернул: их слова от неё отталкивают
  static const _rejectedSql = '''
SELECT corrections.from_folder_id AS folder_id, items.title || ' ' || items.body AS text
FROM corrections JOIN items ON items.id = corrections.item_id
WHERE corrections.from_folder_id IS NOT NULL AND items.deleted_at IS NULL
  AND items.folder_id IS NOT corrections.from_folder_id''';

  Future<List<FolderDoc>> rejectedDocs() async => [
    for (final row in await _db.customSelect(_rejectedSql).get()) FolderDoc(folderId: row.read<String>('folder_id'), text: row.read<String>('text')),
  ];

  // угадыватель каждой базы: репозиторий создают и на один вызов (разбор после сохранения,
  // сохранение из «Поделиться»), а память и последняя постройка у них общие
  static final _folderGuesses = Expando<_FolderGuess>();

  _FolderGuess get _folderGuess => _folderGuesses[_db] ??= _FolderGuess();

  /// Память угадывателя этой базы: какие заметки уже разрезаны на слова.
  FolderMemory get folderMemory => _folderGuess.memory;

  /// Угадыватель целиком: заметки папок, их имена и вынутое человеком.
  ///
  /// Запись в базу, которая слов и папок не касается (разбор фактов пишет по заметке за раз,
  /// тысячи раз после первой загрузки хранилища), отдаёт прошлый угадыватель как есть. Иначе
  /// из базы тянется текст только правленых заметок, остальные помнит [folderMemory], а
  /// постройка идёт с передышками. Постройки одной базы — по одной: две разом резали бы
  /// одно и то же дважды.
  ///
  /// **Внутри транзакции не звать:** вызов ждёт идущую постройку, а её запросы ждут конца
  /// транзакции — встанут оба. Сохранение берёт угадыватель до своей транзакции.
  Future<FolderIndex> folderIndex() {
    final guess = _folderGuess;
    final before = guess.turn;
    final done = Completer<void>();
    guess.turn = done.future;
    return before.then((_) => _buildFolderIndex(guess)).whenComplete(done.complete);
  }

  Future<FolderIndex> _buildFolderIndex(_FolderGuess guess) async {
    final now = _clock();
    final notes = [
      for (final row in await _db.customSelect(_folderNotesSql).get())
        if (_isSample(row, now))
          (
            id: row.read<String>('id'),
            folderId: row.read<String>('folder_id'),
            signals: itemSignals(kind: ItemKind.values.byName(row.read<String>('kind')), url: row.readNullable<String>('url'), fileName: row.readNullable<String>('file_path')),
            // отметка правки: время, длина всех полей текста и теги
            stamp: (row.data['updated_at'], row.read<int>('size'), row.read<String>('tags')),
          ),
    ];
    final labels = await folderLabels();
    final rejected = await rejectedDocs();

    // из чего угадыватель собран: то же самое — тот же угадыватель
    final made = StringBuffer();
    for (final note in notes) {
      made
        ..writeAll([note.id, note.folderId, note.signals.join(' '), note.stamp.$1, note.stamp.$2, note.stamp.$3], '\x1f')
        ..write('\x1e');
    }
    for (final label in labels) {
      made.write('${label.id}\x1f${label.name}\x1e');
    }
    for (final doc in rejected) {
      made.write('${doc.folderId}\x1f${doc.text}\x1e');
    }
    final signature = made.toString();
    if (guess.index case final index? when guess.signature == signature) return index;

    final texts = await _folderTexts([for (final note in notes) if (!guess.memory.knows(note.id, note.stamp)) note.id]);
    final index = await FolderIndex.build(
      [
        for (final note in notes)
          if (texts[note.id] case final text?)
            FolderDoc(id: note.id, folderId: note.folderId, text: text, signals: note.signals, stamp: note.stamp)
          else
            FolderDoc.remembered(id: note.id, folderId: note.folderId, signals: note.signals, stamp: note.stamp),
      ],
      labels: labels,
      rejected: rejected,
      memory: guess.memory,
      // человек печатает — постройка ждёт: на телефоне она секундами занимала поток экрана
      wait: userFirst.doneTyping,
    );
    guess
      ..signature = signature
      ..index = index;
    return index;
  }

  // столько заметок за один запрос текста: предел переменных SQLite далеко, а короткий
  // запрос не держит базу, пока хранилище режется на слова впервые
  static const _textChunk = 300;

  /// Тексты заметок [ids] глазами угадывателя.
  Future<Map<String, String>> _folderTexts(List<String> ids) async {
    final texts = <String, String>{};
    for (var start = 0; start < ids.length; start += _textChunk) {
      final chunk = ids.sublist(start, math.min(start + _textChunk, ids.length));
      final rows = await _db
          .customSelect(
            'SELECT items.id AS id, $_folderText AS text FROM items WHERE items.id IN (${List.filled(chunk.length, '?').join(', ')})',
            variables: [for (final id in chunk) Variable.withString(id)],
          )
          .get();
      for (final row in rows) {
        texts[row.read<String>('id')] = row.read<String>('text');
      }
    }
    return texts;
  }

  // от этого веса угадывателя (слов во всех заметках) пересборка заметна: между двумя — передышка
  static const _heavyIndex = 50000;
  static const _indexRest = Duration(seconds: 1);

  /// [folderIndex], пересобранный при правке заметок, папок и исправлениях: строка ввода
  /// показывает, куда ляжет заметка, ещё до «Закинуть». Записи, пришедшие за время
  /// пересборки, сливаются в одну следующую; на большом хранилище между пересборками
  /// передышка, иначе сверка и перенос, которые пишут пачками, держали поток занятым без остановки.
  Stream<FolderIndex> watchFolderIndex() => recomputeOn(
    _db.changesOf([_db.items, _db.folders, _db.corrections, _db.itemTags, _db.tags, _db.attachments]),
    folderIndex,
    rest: (index) => index.weight >= _heavyIndex ? _indexRest : Duration.zero,
  );

  /// Все связи заметки [id] для «Связано»: из её текста (`[[…]]`), обратные (её упоминают
  /// в своём `[[…]]`), ручные («+ Связь»), от ИИ и похожие по словам или сайту — в этом
  /// порядке, каждая заметка один раз. Отклонённые человеком не показываются.
  /// Пересчитываются, когда меняются заметки или связи.
  Stream<List<LinkedNote>> watchLinked(String id) {
    // без очереди: пересчёт читает текст всех заметок, а фон пишет в них по одной
    return recomputeOn(_db.changesOf([_db.items, _db.links]), () async {
      final rows = await _db
          .customSelect(
            "SELECT items.id, items.url, items.title, items.body, items.title || ' ' || items.body || ' ' || coalesce(items.transcript, '') || ' ' || "
            "coalesce(items.preview_text, '') AS text FROM items WHERE items.deleted_at IS NULL",
          )
          .get();
      final docs = [
        for (final row in rows)
          RelatedDoc(
            id: row.read<String>('id'),
            text: row.read<String>('text'),
            site: switch (row.readNullable<String>('url')) {
              final url? => Uri.tryParse(url)?.host.replaceFirst(RegExp(r'^www\.'), ''),
              null => null,
            },
          ),
      ];
      final own = rows.where((row) => row.read<String>('id') == id).firstOrNull;
      if (own == null) return const <LinkedNote>[];
      final byTitle = _idsByTitle(rows);
      final ownTitle = own.read<String>('title').trim().toLowerCase();

      final found = <String, ({LinkKind kind, String? reason, Related? why})>{};
      void put(String other, LinkKind kind, {String? reason, Related? why}) {
        if (other == id || found.containsKey(other)) return;
        found[other] = (kind: kind, reason: reason, why: why);
      }

      for (final title in wikiTitles(own.read<String>('body'))) {
        if (byTitle[title.toLowerCase()] case final other?) put(other, LinkKind.text);
      }
      for (final row in rows) {
        if (ownTitle.isNotEmpty && wikiTitles(row.read<String>('body')).any((title) => title.toLowerCase() == ownTitle)) put(row.read<String>('id'), LinkKind.backlink);
      }
      final stored = await (_db.select(_db.links)..where((t) => t.fromId.equals(id) | t.toId.equals(id))).get();
      final refused = {for (final link in stored) if (link.rejected) link.fromId == id ? link.toId : link.fromId};
      for (final link in stored.where((link) => !link.rejected && link.source == LinkSource.manual)) {
        final other = link.fromId == id ? link.toId : link.fromId;
        if (!refused.contains(other)) put(other, LinkKind.manual);
      }
      for (final link in stored.where((link) => !link.rejected && link.source == LinkSource.ai)) {
        final other = link.fromId == id ? link.toId : link.fromId;
        if (!refused.contains(other)) put(other, LinkKind.ai, reason: link.reason);
      }
      // с передышками: слова всего хранилища режутся, пока открыта страница заметки
      for (final one in (await RelatedIndex.build(docs)).related(id, rejected: {...refused, ...found.keys})) {
        put(one.id, LinkKind.similar, why: one);
      }
      if (found.isEmpty) return const <LinkedNote>[];
      final cards = await _db
          .customSelect('$_cardSelect AND items.id IN (${List.filled(found.length, '?').join(',')})', variables: [for (final other in found.keys) Variable.withString(other)])
          .get();
      final byId = {for (final row in cards) row.read<String>('id'): _card(row)};
      return [
        for (final MapEntry(key: other, value: why) in found.entries)
          if (byId[other] case final card?) (card: card, kind: why.kind, reason: why.reason, why: why.why),
      ];
    });
  }

  // заголовок без регистра → заметка; у одинаковых заголовков — первая
  Map<String, String> _idsByTitle(List<QueryRow> rows) {
    final byTitle = <String, String>{};
    for (final row in rows) {
      byTitle.putIfAbsent(row.read<String>('title').trim().toLowerCase(), () => row.read<String>('id'));
    }
    return byTitle;
  }

  /// Заметка с этим заголовком (без учёта регистра), самая старая из одинаковых; нет — null.
  Future<String?> findByTitle(String title) async {
    final wanted = title.trim().toLowerCase();
    final rows = await _db
        .customSelect('SELECT id FROM items WHERE deleted_at IS NULL AND lower(trim(title)) = ? ORDER BY created_at LIMIT 1', variables: [Variable.withString(wanted)], readsFrom: {_db.items})
        .get();
    if (rows.isNotEmpty) return rows.first.read<String>('id');
    // lower() в SQLite не знает кириллицы: сверка в Dart
    final all = await (_db.select(_db.items)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return all.where((item) => item.title.trim().toLowerCase() == wanted).firstOrNull?.id;
  }

  /// Связать вручную («+ Связь»). Отклонённая раньше пара снова связана.
  Future<void> link(String id, String otherId) async {
    if (id == otherId) return;
    await _db.transaction(() async {
      await (_db.delete(_db.links)..where((t) => t.rejected.equals(true) & ((t.fromId.equals(id) & t.toId.equals(otherId)) | (t.fromId.equals(otherId) & t.toId.equals(id))))).go();
      await _db.into(_db.links).insert(LinksCompanion.insert(fromId: id, toId: otherId, source: LinkSource.manual), mode: InsertMode.insertOrReplace);
    });
  }

  /// Связи, поставленные человеком и ИИ (не отклонённые): стрелки холста.
  Stream<List<Link>> watchLinks() => (_db.select(_db.links)..where((t) => t.rejected.equals(false) & t.source.isNotInValues([LinkSource.similar]))).watch();

  /// Убрать ручную связь, с какой стороны её ни ставили.
  Future<void> unlink(String id, String otherId) => (_db.delete(_db.links)
        ..where((t) => t.source.equalsValue(LinkSource.manual) & ((t.fromId.equals(id) & t.toId.equals(otherId)) | (t.fromId.equals(otherId) & t.toId.equals(id)))))
      .go();

  /// С чем можно связать: все живые заметки, свежие первыми; текст — началом, для поиска по словам.
  Future<List<LinkTarget>> linkTargets() async {
    final rows = await (_db.select(_db.items)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return [
      for (final item in rows)
        (id: item.id, title: item.title, text: item.body.length > 400 ? item.body.substring(0, 400) : item.body, at: item.createdAt, kind: item.kind),
    ];
  }

  /// Граф папки, тега или всей базы (без папки и тега): вещи точками, связи — от ИИ,
  /// ручные и похожие по словам, как в «Связано». Отклонённые человеком не рисуются.
  Future<GraphData> graph({String? folderId, String? tag}) async {
    final scope = await _db
        .customSelect(
          folderId != null
              ? '$_cardSelect AND items.folder_id = ?'
              : tag != null
              ? '$_cardSelect AND items.id IN (SELECT item_tags.item_id FROM item_tags JOIN tags ON tags.id = item_tags.tag_id WHERE tags.name = ?)'
              // ни папки, ни тега — граф всей базы: вкладка «Граф связей» на широком экране
              : _cardSelect,
          variables: [if (folderId ?? tag case final value?) Variable.withString(value)],
        )
        .get();
    final cards = [for (final row in scope) _card(row)];
    final inside = {for (final card in cards) card.id};

    final links = await (_db.select(_db.links)..where((t) => t.fromId.isIn(inside) | t.toId.isIn(inside))).get();
    final refused = {for (final link in links) if (link.rejected) _pair(link.fromId, link.toId)};
    final edges = <String>{
      for (final link in links)
        if (!link.rejected && inside.contains(link.fromId) && inside.contains(link.toId) && !refused.contains(_pair(link.fromId, link.toId))) _pair(link.fromId, link.toId),
    };
    // связи из текста: [[Заголовок]] внутри той же папки или тега
    final byTitle = <String, String>{for (final card in cards.reversed) card.title.trim().toLowerCase(): card.id};
    final bodies = await (_db.select(_db.items)..where((t) => t.id.isIn(inside))).get();
    for (final item in bodies) {
      for (final title in wikiTitles(item.body)) {
        if (byTitle[title.toLowerCase()] case final other? when other != item.id) edges.add(_pair(item.id, other));
      }
    }

    // похожие считаются по всей базе: редкость слова меряется на всех вещах
    final rows = await _db
        .customSelect(
          "SELECT items.id, items.url, items.title || ' ' || items.body || ' ' || coalesce(items.transcript, '') || ' ' || "
          "coalesce(items.preview_text, '') AS text FROM items WHERE items.deleted_at IS NULL",
        )
        .get();
    final docs = [
      for (final row in rows)
        RelatedDoc(
          id: row.read<String>('id'),
          text: row.read<String>('text'),
          site: switch (row.readNullable<String>('url')) {
            final url? => Uri.tryParse(url)?.host.replaceFirst(RegExp(r'^www\.'), ''),
            null => null,
          },
        ),
    ];
    // слова режутся один раз на весь граф, с передышками: в браузере счёт идёт на потоке экрана
    final related = await RelatedIndex.build(docs);
    final busy = Stopwatch()..start();
    for (final card in cards) {
      for (final one in related.related(card.id, limit: 3)) {
        final pair = _pair(card.id, one.id);
        if (inside.contains(one.id) && !refused.contains(pair)) edges.add(pair);
      }
      if (busy.elapsedMilliseconds > 8) {
        await Future<void>.delayed(Duration.zero);
        busy.reset();
      }
    }
    return GraphData(
      nodes: cards,
      edges: [
        for (final pair in edges)
          if (pair.split('|') case [final a, final b]) (a, b),
      ],
    );
  }

  /// Связь без направления: A—B и B—A одна и та же.
  String _pair(String a, String b) => a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

  /// Человек сказал, что вещи не связаны: больше не предлагать.
  Future<void> rejectRelated(String id, String otherId) {
    return _db
        .into(_db.links)
        .insert(LinksCompanion.insert(fromId: id, toId: otherId, source: LinkSource.similar, rejected: const Value(true)), mode: InsertMode.insertOrReplace);
  }

  /// Вернуть отклонённую связь: «Отменить» сразу после.
  Future<void> restoreRelated(String id, String otherId) {
    return (_db.delete(_db.links)..where((t) => t.fromId.equals(id) & t.toId.equals(otherId) & t.rejected.equals(true))).go();
  }

  /// Все живые напоминания: по ним ставятся будильники системы.
  /// Напоминания живых заметок. У скрытой — [hiddenTitle] без текста: уведомление видно
  /// на экране блокировки, а скрытое должно оставаться скрытым.
  /// У каждой заметки столько звонков, сколько отметок «за сколько»; [when] называет в ранних
  /// время события ([remindersOf]).
  Stream<List<Reminder>> watchReminders({String hiddenTitle = '', String Function(DateTime event, DateTime from)? when}) {
    return _db
        .customSelect(
          'SELECT items.*, coalesce(folders.hidden, 0) AS in_hidden FROM items LEFT JOIN folders ON folders.id = items.folder_id '
          'WHERE items.reminder_at IS NOT NULL AND items.deleted_at IS NULL',
          readsFrom: {_db.items, _db.folders},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows) ..._rings(_db.items.map(row.data), hiddenTitle: row.read<bool>('in_hidden') ? hiddenTitle : null, when: when),
          ],
        );
  }

  // у скрытой ([hiddenTitle] задан) — ни текста, ни времени события
  List<Reminder> _rings(Item row, {String? hiddenTitle, String Function(DateTime event, DateTime from)? when, DateTime? now}) => noteReminders(
    id: hiddenTitle == null ? row.id : hiddenReminderPayload(row.id),
    title: hiddenTitle ?? row.title,
    body: hiddenTitle == null ? reminderText(row.title, row.body) : '',
    at: row.reminderAt!,
    leads: unpackLeads(row.remindBefore),
    again: row.remindAgain,
    repeat: Recurrence.parse(row.remindRepeat),
    now: now ?? _clock(),
    when: hiddenTitle == null ? when : null,
  );

  /// «Через час» на уведомлении. В срок и позже переносится само напоминание; на раннем звонке
  /// время события стоит на месте, а звонок добавляется ещё один — не позже начала. Вернёт его,
  /// чтобы сразу поставить будильник; остальные звонки заметки в системе уже стоят.
  Future<Reminder?> snoozeReminder(String id, DateTime now, {String Function(DateTime event, DateTime from)? when}) async {
    Future<Item?> alive() => (_db.select(_db.items)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    final row = await alive();
    if (row == null) return null;
    // база хранит миллисекунды: лишние микросекунды не дали бы узнать свой звонок ниже
    final later = DateTime.fromMillisecondsSinceEpoch(now.add(const Duration(hours: 1)).millisecondsSinceEpoch);
    // серия стоит на месте: звонок добавляется, но не позже следующего раза
    if ((row.reminderAt, Recurrence.parse(row.remindRepeat)) case (final open?, final repeat?)) {
      final next = repeat.turns(open, now).next;
      final at = later.isAfter(next) ? next : later;
      await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(remindAgain: Value(at)));
      return _rings((await alive())!, when: when, now: now).where((one) => one.at == at).firstOrNull;
    }
    final event = row.reminderAt;
    // без отметок раннего звонка не бывает: переносится само напоминание
    final early = event != null && event.isAfter(now) && row.remindBefore != null;
    final at = early && !later.isBefore(event) ? event : later;
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      early ? ItemsCompanion(remindAgain: Value(at)) : ItemsCompanion(reminderAt: Value(at), remindBefore: const Value(null), remindAgain: const Value(null)),
    );
    return _rings((await alive())!, when: when).where((one) => one.at == at).firstOrNull;
  }

  /// Вещи папки, новые первыми; без id — всё, что лежит без папки.
  Stream<List<ItemCard>> watchFolder(String? folderId) {
    return _db
        .customSelect(
          '$_cardSelect AND ${folderId == null ? 'items.folder_id IS NULL' : 'items.folder_id = ?'} ORDER BY items.created_at DESC, items.id DESC',
          variables: [if (folderId != null) Variable.withString(folderId)],
          readsFrom: _cardTables,
        )
        .watch()
        .map((rows) => [for (final row in rows) _card(row)]);
  }

  /// Соседняя заметка для листания свайпом: [older] — та, что раньше этой, иначе — та, что позже.
  /// Порядок тот же, что в ленте (время, при равном — id). Холст, база и рисунок — свои экраны во
  /// всю ширину со своими жестами, листание их пропускает. Нет соседа — `null`.
  Future<String?> neighbor(String id, NoteScope scope, {required bool older}) async {
    if (scope.ids case final ids?) return _neighborInList(id, ids, older: older);
    final compare = older ? '<' : '>';
    final order = older ? 'DESC' : 'ASC';
    final folderId = scope.folderId;
    final inFolder = !scope.inFolder ? '' : (folderId == null ? 'AND n.folder_id IS NULL ' : 'AND n.folder_id = ? ');
    final rows = await _db
        .customSelect(
          'SELECT n.id FROM items n, items c WHERE c.id = ? AND n.deleted_at IS NULL AND n.id <> c.id '
          "AND n.kind NOT IN ('${ItemKind.canvas.name}', '${ItemKind.base.name}', '${ItemKind.drawing.name}') $inFolder"
          'AND (n.created_at $compare c.created_at OR (n.created_at = c.created_at AND n.id $compare c.id)) '
          'ORDER BY n.created_at $order, n.id $order LIMIT 1',
          variables: [Variable.withString(id), if (scope.inFolder && folderId != null) Variable.withString(folderId)],
          readsFrom: {_db.items},
        )
        .get();
    return rows.isEmpty ? null : rows.first.read<String>('id');
  }

  // сосед по списку экрана: список снят при открытии, поэтому удалённое с тех пор пропускается
  Future<String?> _neighborInList(String id, List<String> ids, {required bool older}) async {
    final at = ids.indexOf(id);
    if (at < 0) return null;
    final ahead = older ? ids.sublist(0, at).reversed.toList() : ids.sublist(at + 1);
    if (ahead.isEmpty) return null;
    final rows = await _db
        .customSelect(
          'SELECT id FROM items WHERE deleted_at IS NULL '
          "AND kind NOT IN ('${ItemKind.canvas.name}', '${ItemKind.base.name}', '${ItemKind.drawing.name}') "
          'AND id IN (${List.filled(ahead.length, '?').join(', ')})',
          variables: [for (final one in ahead) Variable.withString(one)],
          readsFrom: {_db.items},
        )
        .get();
    final alive = {for (final row in rows) row.read<String>('id')};
    return ahead.where(alive.contains).firstOrNull;
  }

  /// Вещь целиком и дальше при каждой правке.
  /// Имена всех вложений в нижнем регистре: новому файлу нужно свободное.
  Future<Set<String>> attachmentNames() async => {
    for (final row in await (_db.selectOnly(_db.attachments)..addColumns([_db.attachments.path])).get())
      row.read(_db.attachments.path)!.split('/').last.replaceFirst(RegExp(r'^\d+_'), '').toLowerCase(),
  };

  Stream<ItemFull?> watchItem(String id) {
    return _db.changesOf([_db.items, _db.itemTags, _db.tags, _db.attachments, _db.fileJobs]).asyncMap((_) => get(id));
  }

  /// Человек переложил вещь сам: ИИ её больше не трогает, а пример запоминается.
  Future<void> moveToFolder(String id, String? folderId, DateTime at) async {
    await _db.transaction(() async {
      final item = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingle();
      await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
        ItemsCompanion(folderId: Value(folderId), sortedBy: const Value(SortedBy.user), sortState: const Value(SortState.sorted), updatedAt: Value(at)),
      );
      // и «вынул в „Без папки“» — тоже урок: эта заметка не для той папки ([noFolder])
      if (folderId != item.folderId) {
        await _db
            .into(_db.corrections)
            .insert(
              CorrectionsCompanion.insert(id: '$id-${at.microsecondsSinceEpoch}', itemId: id, fromFolderId: Value(item.folderId), toFolderId: folderId ?? noFolder, at: at),
              // «Отменить» сразу после переноса приходит в тот же миг: последнее решение и есть пример
              mode: InsertMode.insertOrReplace,
            );
      }
    });
  }

  /// Правка на странице вещи: заголовок и текст разом. Без файлов вид и адрес
  /// считаются по новому тексту: дописал к ссылке заметку — стала заметкой.
  Future<void> setTitleBody(String id, {required String title, required String body, required DateTime at}) async {
    final files = await (_db.select(_db.attachments)..where((t) => t.itemId.equals(id))).get();
    // вид решает текст: заголовок от сайта длинный и сделал бы ссылку заметкой, а свой — не часть текста
    final text = body.trim().isEmpty ? title : body;
    final url = firstUrl(text)?.toString();
    final before = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
    // другая ссылка — превью прежней ни к чему: сбросить, новое загрузится при открытии
    final relinked = files.isEmpty && before != null && before.url != url;
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(
        title: Value(title),
        // человек сменил название — оно его, файл на диске пойдёт следом
        titleAuto: before != null && before.title != title ? const Value(false) : const Value.absent(),
        // и короткий от приложения: модель его больше не заменит
        titleShort: before != null && before.title != title ? const Value(false) : const Value.absent(),
        body: Value(body),
        updatedAt: Value(at),
        kind: files.isEmpty ? Value(detectKind(text: text)) : const Value.absent(),
        url: files.isEmpty ? Value(url) : const Value.absent(),
        previewAt: relinked ? const Value(null) : const Value.absent(),
        previewText: relinked ? const Value(null) : const Value.absent(),
        previewSite: relinked ? const Value(null) : const Value.absent(),
        previewAuthor: relinked ? const Value(null) : const Value.absent(),
        coverPath: relinked ? const Value(null) : const Value.absent(),
      ),
    );
    onEdited?.call(id);
  }

  /// Напоминание руками со страницы вещи; null снимает.
  /// Заметку открыли: «ни разу не открыто» больше не про неё. Время правки и файл не трогаются.
  Future<void> markOpened(String id, DateTime at) => (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(openedAt: Value(at)));

  /// Последняя открытая заметка не из корзины: с неё продолжается работа при запуске.
  Future<String?> lastOpenedId() async {
    final query = _db.select(_db.items)
      ..where((t) => t.openedAt.isNotNull() & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.openedAt)])
      ..limit(1);
    return (await query.getSingleOrNull())?.id;
  }

  /// Любая заметка не из корзины: запуск напоминает что-то из сохранённого.
  Future<String?> randomId() async {
    final row = await _db.customSelect('SELECT id FROM items WHERE deleted_at IS NULL ORDER BY RANDOM() LIMIT 1', readsFrom: {_db.items}).getSingleOrNull();
    return row?.read<String>('id');
  }

  /// Битые ссылки, которые человек ещё не решил: свежие смерти сверху.
  Stream<List<ItemCard>> watchDeadLinks() => _db
      .customSelect('$_cardSelect AND items.gone_at IS NOT NULL AND items.gone_kept = 0 ORDER BY items.gone_at DESC', readsFrom: _cardTables)
      .watch()
      .map((rows) => [for (final row in rows) _card(row)]);

  /// Оставить заметку с мёртвой ссылкой: из «Битых ссылок» она уходит, пометка на карточке остаётся.
  Future<void> keepDeadLink(String id) => (_db.update(_db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(goneKept: Value(true)));

  /// Где остановился в читалке: доля прокрутки. В файл хранилища не идёт.
  Future<void> setReadPosition(String id, double position) =>
      (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(readPosition: Value(position.clamp(0, 1).toDouble())));

  /// Напомнить о [at]; [before] — за сколько минут ([leadsFor]: прошедшие отметки отпадают),
  /// без него — ровно в срок. null снимает напоминание вместе с отметками и повтором.
  /// [repeat] не назван — повтор прежний: у серии так переносится один раз.
  Future<void> setReminder(String id, DateTime? at, {List<int> before = const [0], Value<Recurrence?> repeat = const Value.absent()}) async {
    final series = repeat.present ? repeat.value : Recurrence.parse((await remindState(id))?.repeat);
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(
        reminderAt: Value(at),
        remindBefore: Value(at == null ? null : packLeads(leadsOf(at, before, _clock(), repeats: series != null))),
        remindAgain: const Value(null),
        remindRepeat: Value(at == null || series == null ? null : '$series'),
      ),
    );
  }

  /// «Готово»: разовое напоминание снимается, у повтора закрывается один раз. [shown] — раз,
  /// который человек видел на карточке: закрытый заранее, он больше не звенит. Вернёт прежнее
  /// для «Отменить» ([restoreReminder]).
  Future<RemindState?> completeReminder(String id, DateTime now, {DateTime? shown}) async {
    final state = await remindState(id);
    final repeat = Recurrence.parse(state?.repeat);
    final open = state?.at;
    if (repeat == null || open == null) return clearReminder(id);
    final done = [open, now, ?shown].reduce((a, b) => a.isAfter(b) ? a : b);
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(reminderAt: Value(repeat.next(open, done)), remindAgain: const Value(null)));
    return state;
  }

  /// Напоминание целиком: снять и по «Отменить» вернуть таким же.
  Future<RemindState?> remindState(String id) async {
    final row = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : (at: row.reminderAt, before: row.remindBefore, again: row.remindAgain, repeat: row.remindRepeat);
  }

  Future<void> restoreReminder(String id, RemindState? state) => (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
    ItemsCompanion(reminderAt: Value(state?.at), remindBefore: Value(state?.before), remindAgain: Value(state?.again), remindRepeat: Value(state?.repeat)),
  );

  /// Когда заметка записана: человек переносит её на другой день или на «сейчас».
  Future<void> setCreated(String id, DateTime at) async {
    final item = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingle();
    // правка не может быть старше самой заметки
    final updated = item.updatedAt.isBefore(at) ? at : item.updatedAt;
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(createdAt: Value(at), updatedAt: Value(updated)));
  }

  /// Свойства заметки, которых Stowa не знает: набор целиком, как он ляжет в файл.
  Future<void> setProperties(String id, Map<String, Object?> properties, DateTime at) {
    return (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(properties: Value(packVaultProperties(properties)), updatedAt: Value(at)));
  }

  Future<void> setBody(String id, String body, DateTime at) async {
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(body: Value(body), updatedAt: Value(at)));
    onEdited?.call(id);
  }

  /// Заголовки заметок по номерам: подписи к записям ответа.
  Future<Map<String, String>> titlesOf(Iterable<String> ids) async {
    final wanted = ids.toList();
    final titles = <String, String>{};
    // список номеров одного запроса у SQLite не бесконечен
    for (var from = 0; from < wanted.length; from += 400) {
      final part = wanted.sublist(from, from + 400 > wanted.length ? wanted.length : from + 400);
      final rows = await (_db.selectOnly(_db.items)..addColumns([_db.items.id, _db.items.title])..where(_db.items.id.isIn(part))).get();
      for (final row in rows) {
        titles[row.read(_db.items.id)!] = row.read(_db.items.title)!;
      }
    }
    return titles;
  }

  /// «Дописать»: новая мысль ложится в конец старой заметки, второй заметки нет.
  Future<void> append(String id, String text, DateTime at) async {
    final item = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingle();
    final body = item.body.trim().isEmpty ? text : '${item.body.trimRight()}\n\n$text';
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(body: Value(body), updatedAt: Value(at)));
    onEdited?.call(id);
  }

  /// Где заметка записана, выбранное руками: готовой заметке без места или вместо неверного.
  /// null снимает. Текст не правили — время правки прежнее, как у смены даты.
  Future<void> setLocation(String id, ({double latitude, double longitude, String? name})? place) => (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
    ItemsCompanion(latitude: Value(place?.latitude), longitude: Value(place?.longitude), placeName: Value(place?.name)),
  );

  /// Напоминание по месту со страницы заметки; null снимает.
  Future<void> setPlaceReminder(String id, PlaceReminder? place) => (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
    ItemsCompanion(
      remindPlace: Value(place?.kind),
      remindLatitude: Value(place?.latitude),
      remindLongitude: Value(place?.longitude),
      remindPlaceName: Value(place?.name),
      remindPlaceRef: Value(place?.ref),
      remindPlaceDay: Value(place?.day),
    ),
  );

  /// Снять напоминание. Вернёт, каким оно было, — для «Отменить» ([restoreReminder]).
  Future<RemindState?> clearReminder(String id) async {
    final state = await remindState(id);
    await restoreReminder(id, null);
    return state;
  }

  /// Мягкое удаление: вещь пропадает из лент и поиска, чистка — через 30 дней.
  Future<void> softDelete(String id, DateTime at) {
    return (_db.update(_db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(deletedAt: Value(at)));
  }

  /// Вернуть удалённое, пока человек жмёт «Отменить».
  Future<void> restore(String id) {
    return (_db.update(_db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(deletedAt: Value(null)));
  }

  /// Для напоминания о резервной копии: сколько заметок в хранилище и сколько из них
  /// правили после [since] — времени последней копии. Копии ещё не было — правлены все.
  Future<({int notes, int editedSince})> copyCounts(DateTime? since) async {
    final row = await _db
        .customSelect(
          'SELECT count(*) AS notes, coalesce(sum(CASE WHEN ?1 IS NULL OR updated_at > ?1 THEN 1 ELSE 0 END), 0) AS edited '
          'FROM items WHERE deleted_at IS NULL',
          variables: [since == null ? const Variable<DateTime>(null) : Variable.withDateTime(since)],
        )
        .getSingle();
    return (notes: row.read<int>('notes'), editedSince: row.read<int>('edited'));
  }

  // слово, которого нет ни в одной заметке: поиск по нему проходит весь путь и ничего не находит
  static const _warmWord = 'ъъъъъъ';

  /// Прогреть поиск строки: тексты последних заметок режутся на слова заранее, пока человек
  /// ничего не набирает. Иначе за это платит первый поиск после запуска: на хранилище с
  /// длинными конспектами в браузере — больше секунды. Идёт тем же путём, что настоящий
  /// поиск, порциями; [stale] — человек занялся делом, прогрев бросается.
  Future<void> warmSearch({required DateTime now, bool Function()? stale}) async {
    await _searchOnce(parseSearch(_warmWord, now), tags: const [], now: now, limit: 1, stale: stale ?? () => false);
  }

  /// Поиск строки ввода. Фильтры запроса (дата, вид, сайт, длина, «рядом»)
  /// отбирают вещи сами; не нашли ничего — запрос ищется простыми словами.
  /// [here] — где сейчас телефон, для «рядом».
  /// [stale] — поиск уже не нужен (набрали следующую букву): строка бросает его между
  /// порциями заметок и отдаёт кадр, иначе в браузере старые поиски стоят в очереди перед новым.
  Future<SearchFound> search({required SearchQuery query, List<String> tags = const [], String? folderId, required DateTime now, (double, double)? here, int limit = 6, bool Function()? stale}) async {
    if (query.spending) {
      final spent = await _searchSpent(query, tags: tags, folderId: folderId, now: now, here: here, limit: limit);
      if (spent.results.isNotEmpty) return spent;
      final plain = query.withoutFilters();
      return SearchFound(await _searchOnce(plain, tags: tags, folderId: folderId, now: now, here: here, limit: limit, stale: stale), plain);
    }
    if (query.hasFilters) {
      final results = await _searchOnce(query, tags: tags, folderId: folderId, now: now, here: here, limit: limit, stale: stale);
      if (results.isNotEmpty) return SearchFound(results, query);
      final plain = query.withoutFilters();
      return SearchFound(await _searchOnce(plain, tags: tags, folderId: folderId, now: now, here: here, limit: limit, stale: stale), plain);
    }
    return SearchFound(await _searchOnce(query, tags: tags, folderId: folderId, now: now, here: here, limit: limit, stale: stale), query);
  }

  /// Поиск умной папки: запрос разбирается заново на сегодня при каждой правке заметок,
  /// их фактов и папок. Поток смотрит на счётчики, которые меняет любая правка.
  Stream<SearchFound> watchSearch(String text, DateTime Function() clock) => _db
      .customSelect(
        'SELECT (SELECT count(*) FROM items WHERE deleted_at IS NULL) AS alive, (SELECT max(updated_at) FROM items) AS edited, '
        '(SELECT count(*) FROM facts) AS facts, (SELECT group_concat(folder_id) FROM items) AS placed',
        readsFrom: {_db.items, _db.facts, _db.folders},
      )
      .watch()
      .asyncMap((_) {
        final now = clock();
        return search(query: parseSearch(text, now), now: now, limit: 500);
      });

  // «потратил на ремонт»: слово с именем папки становится папкой (с вложенными), итог — по всем
  // подходящим заметкам, а не по тем, что влезли в панель. Без папки итог только у голого «потратил»
  Future<SearchFound> _searchSpent(SearchQuery query, {required List<String> tags, String? folderId, required DateTime now, (double, double)? here, required int limit}) async {
    final match = await _spentFolder(query.words);
    final restricted = match == null ? query : query.withWords([for (final word in query.words) if (word != match.word) word]);
    final inFolders = match == null ? null : await _folderTree(match.folder.id);
    final results = await _searchOnce(restricted, tags: tags, folderId: folderId, now: now, here: here, limit: limit, inFolders: inFolders);
    final counted = match != null || restricted.words.isEmpty;
    final total = counted ? await _priceTotal(await _admitted(restricted, here, inFolders: inFolders)) : const <(double, String)>[];
    return SearchFound(results, restricted, spentFolder: match?.folder.name, total: total);
  }

  // папка, чьё имя — одно из слов запроса в любой форме: «ремонт», «ремонте» — папка «Ремонт»
  Future<({Folder folder, QueryWord word})?> _spentFolder(List<QueryWord> words) async {
    if (words.isEmpty) return null;
    final folders = await (_db.select(_db.folders)..where((t) => t.deletedAt.isNull())).get();
    for (final word in words) {
      final stems = {for (final variant in word.variants) stemOf(variant.text)};
      for (final folder in folders) {
        final name = searchWords(folder.name);
        if (name.isNotEmpty && stems.contains(stemOf(name.first))) return (folder: folder, word: word);
      }
    }
    return null;
  }

  /// Папка и все вложенные в неё на любой глубине.
  Future<Set<String>> _folderTree(String folderId) async {
    final rows = await _db
        .customSelect(
          'WITH RECURSIVE tree(id) AS (SELECT ? UNION SELECT folders.id FROM folders JOIN tree ON folders.parent_id = tree.id) SELECT id FROM tree',
          variables: [Variable.withString(folderId)],
          readsFrom: {_db.folders},
        )
        .get();
    return {for (final row in rows) row.read<String>('id')};
  }

  // все цены заметок, сложенные по валютам
  Future<List<(double, String)>> _priceTotal(Iterable<String> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return const [];
    final facts = await (_db.select(_db.facts)..where((t) => t.kind.equals(FactKind.price.name) & t.itemId.isIn(list) & t.number.isNotNull())).get();
    return sumByCurrency([for (final fact in facts) (fact.number!, fact.detail ?? '')]);
  }

  // цены заметок папки и вложенных, сложенные по валютам прямо в базе: поток смотрит на сам итог
  Selectable<(double, String)> _folderTotalQuery(String folderId) => _db
      .customSelect(
        'WITH RECURSIVE tree(id) AS (SELECT ? UNION SELECT folders.id FROM folders JOIN tree ON folders.parent_id = tree.id) '
        'SELECT coalesce(facts.detail, \'\') AS currency, sum(facts.number) AS amount FROM facts JOIN items ON items.id = facts.item_id '
        "WHERE facts.kind = 'price' AND facts.number IS NOT NULL AND items.deleted_at IS NULL AND items.folder_id IN (SELECT id FROM tree) "
        'GROUP BY coalesce(facts.detail, \'\') ORDER BY amount DESC',
        variables: [Variable.withString(folderId)],
        readsFrom: {_db.items, _db.facts, _db.folders},
      )
      .map((row) => (row.read<double>('amount'), row.read<String>('currency')));

  /// Сколько денег в заметках папки и вложенных: «Всего 23 150 лей · €40» на её экране.
  Future<List<(double, String)>> folderTotal(String folderId) => _folderTotalQuery(folderId).get();

  /// [folderTotal], пересчитанный при любой правке заметок, фактов и папок.
  Stream<List<(double, String)>> watchFolderTotal(String folderId) => _folderTotalQuery(folderId).watch();

  // кандидаты: с фильтрами — все подходящие под них, без фильтров — из индекса по основам
  // всех вариантов слов и последние вещи (там ловятся опечатки и имена папок); порядок решает [rankSearch]
  Future<List<SearchResult>> _searchOnce(
    SearchQuery query, {
    required List<String> tags,
    String? folderId,
    required DateTime now,
    (double, double)? here,
    required int limit,
    Set<String>? inFolders,
    bool Function()? stale,
  }) async {
    final words = query.words;
    if (query.isEmpty && tags.isEmpty && folderId == null) return const [];
    final ids = <String>{};
    if (query.hasFilters) {
      ids.addAll(await _admitted(query, here, inFolders: inFolders));
    } else {
      if (words.isNotEmpty) {
        // и основы по правилам Snowball всех языков письма слова: «talossa» найдёт «talo» по началу
        final stems = {
          for (final word in words)
            for (final variant in word.variants) ...{stemOf(variant.text), ...languageStems(variant.text)},
        };
        // одна буква по началу совпадает почти со всем хранилищем: берутся лучшие по индексу
        ids.addAll(await _db.searchIds(stems.map((stem) => '"$stem"*').join(' OR '), limit: _indexCandidates));
      }
      final recent = await _db
          .customSelect('SELECT items.id FROM items WHERE items.deleted_at IS NULL ORDER BY items.created_at DESC LIMIT 500', readsFrom: {_db.items})
          .get();
      ids.addAll(recent.map((row) => row.read<String>('id')));
    }
    if (!query.hasFilters && (tags.isNotEmpty || folderId != null)) {
      final filtered = await _db
          .customSelect(
            'SELECT DISTINCT items.id FROM items LEFT JOIN item_tags ON item_tags.item_id = items.id '
            'LEFT JOIN tags ON tags.id = item_tags.tag_id WHERE items.deleted_at IS NULL '
            '${folderId != null ? 'AND items.folder_id = ?' : ''} ${tags.isNotEmpty ? 'AND tags.name LIKE ?' : ''} LIMIT 500',
            variables: [if (folderId != null) Variable.withString(folderId), if (tags.isNotEmpty) Variable.withString('${tags.first}%')],
            readsFrom: {_db.items, _db.itemTags, _db.tags},
          )
          .get();
      ids.addAll(filtered.map((row) => row.read<String>('id')));
    }
    if (ids.isEmpty) return const [];
    // устаревший поиск не занимает базу: в браузере она одна на всё и отвечает по очереди
    if (stale?.call() ?? false) return const [];
    // для ранжирования — лёгкая выборка без подзапросов карточки; название и текст — из памяти,
    // пока заметку не правили (в браузере база в отдельном потоке, и 600 полных карточек на
    // каждую букву шли секундами). Полные карточки — только для показанных
    final light = await _db
        .customSelect(
          'SELECT items.id, items.updated_at, length(items.title) + length(items.body) AS size, items.folder_id, items.place_name, items.url, '
          'folders.name AS folder_name, (SELECT group_concat(tags.name, char(31)) FROM item_tags JOIN tags ON tags.id = item_tags.tag_id '
          'WHERE item_tags.item_id = items.id) AS tag_names FROM items LEFT JOIN folders ON folders.id = items.folder_id AND folders.deleted_at IS NULL '
          'WHERE items.deleted_at IS NULL AND items.id IN (${List.filled(ids.length, '?').join(',')})',
          variables: [for (final id in ids) Variable.withString(id)],
          readsFrom: {_db.items, _db.folders, _db.itemTags, _db.tags},
        )
        .get();
    if (stale?.call() ?? false) return const [];
    if (_texts.length > 20000) _texts.clear();
    final fresh = [
      for (final row in light)
        if (_texts[row.read<String>('id')] case final known when known == null || known.edited != row.read<DateTime>('updated_at') || known.size != row.read<int>('size'))
          row.read<String>('id'),
    ];
    if (fresh.isNotEmpty) {
      final rows = await _db
          .customSelect(
            'SELECT id, updated_at, length(title) + length(body) AS size, title, body, ai_description, transcript FROM items WHERE id IN (${List.filled(fresh.length, '?').join(',')})',
            variables: [for (final id in fresh) Variable.withString(id)],
            readsFrom: {_db.items},
          )
          .get();
      for (final row in rows) {
        _texts[row.read<String>('id')] = (
          edited: row.read<DateTime>('updated_at'),
          size: row.read<int>('size'),
          title: row.read<String>('title'),
          body: withoutCharts(row.read<String>('body')),
          deep: [row.readNullable<String>('ai_description'), row.readNullable<String>('transcript')].nonNulls.join('\n'),
        );
      }
    }
    if (stale?.call() ?? false) return const [];
    final factParts = await _factParts(ids);
    final docs = <SearchDoc>[
      for (final row in light)
        if (_texts[row.read<String>('id')] case final text?)
          SearchDoc(
            id: row.read<String>('id'),
            title: text.title,
            body: text.body,
            tags: switch (row.readNullable<String>('tag_names')) {
              final names? when names.isNotEmpty => names.split('\x1f'),
              _ => const [],
            },
            folderName: row.readNullable<String>('folder_name'),
            folderId: row.readNullable<String>('folder_id'),
            deep: text.deep,
            place: row.readNullable<String>('place_name') ?? '',
            facts: factParts[row.read<String>('id')] ?? const [],
            url: row.readNullable<String>('url') ?? '',
            ageDays: now.difference(text.edited).inDays,
          ),
    ];
    final List<SearchHit> top;
    if (stale == null) {
      top = rankSearch(docs, words, tagFilters: tags, folderFilter: folderId, filtered: query.hasFilters, limit: limit);
    } else {
      // порциями: между ними — кадр и проверка, не устарел ли поиск. Лучшие порций сводятся в одни
      // кадр отдаётся, только когда ранжирование заняло больше кадра подряд
      final hits = <SearchHit>[];
      final busy = Stopwatch()..start();
      for (var start = 0; start < docs.length; start += _rankChunk) {
        if (stale()) return const [];
        hits.addAll(rankSearch(docs.sublist(start, math.min(start + _rankChunk, docs.length)), words, tagFilters: tags, folderFilter: folderId, filtered: query.hasFilters, limit: limit));
        if (busy.elapsedMilliseconds > 12) {
          await Future<void>.delayed(Duration.zero);
          busy.reset();
        }
      }
      if (stale()) return const [];
      hits.sort(compareHits);
      top = hits.take(limit).toList();
    }
    if (top.isEmpty) return const [];
    if (stale?.call() ?? false) return const [];
    final shown = {for (final hit in top) hit.doc.id};
    final rows = await _db
        .customSelect(
          '$_cardSelect AND items.id IN (${List.filled(shown.length, '?').join(',')})',
          variables: [for (final id in shown) Variable.withString(id)],
          readsFrom: _cardTables,
        )
        .get();
    final cards = {for (final row in rows) row.read<String>('id'): _card(row)};
    return [
      for (final hit in top)
        if (cards[hit.doc.id] case final card?) SearchResult(card: card, hit: hit),
    ];
  }

  // факты, по которым ищут: текст документов, страница ссылки, субтитры и главы ролика. Деньги,
  // телефоны и ссылки и так лежат в тексте вещи — в поле фактов они продублировали бы совпадения
  Future<Map<String, List<FactPart>>> _factParts(Set<String> ids) async {
    if (ids.isEmpty) return const {};
    const kinds = [
      FactKind.fileText,
      FactKind.ingredient,
      FactKind.subtitle,
      FactKind.chapter,
      FactKind.venue,
      FactKind.address,
      FactKind.shop,
      FactKind.author,
      FactKind.site,
      FactKind.description,
      FactKind.hashtag,
      FactKind.year,
      FactKind.camera,
      FactKind.pageType,
      FactKind.articleText,
      FactKind.qr,
    ];
    final rows =
        await (_db.select(_db.facts)
              ..where((t) => t.itemId.isIn(ids) & t.kind.isIn([for (final kind in kinds) kind.name]))
              ..orderBy([(t) => OrderingTerm.asc(t.extractor), (t) => OrderingTerm.asc(t.position)]))
            .get();
    final parts = <String, List<FactPart>>{};
    // цитаты статьи с пометками — первыми: их выделил сам человек
    final highlights = await (_db.select(_db.highlights)..where((t) => t.itemId.isIn(ids))).get();
    for (final one in highlights) {
      parts.putIfAbsent(one.itemId, () => []).add(FactPart(FactKind.highlight, [one.quote, ?one.note].join('\n')));
    }
    for (final fact in rows) {
      final timed = fact.kind == FactKind.subtitle || fact.kind == FactKind.chapter;
      parts.putIfAbsent(fact.itemId, () => []).add(FactPart(fact.kind, _shownFact(fact), place: fact.kind == FactKind.fileText ? fact.detail : null, seconds: timed ? fact.number : null));
    }
    return parts;
  }

  // как факт виден под найденным: Wi-Fi из QR — именем сети, как на кнопке, без пароля
  String _shownFact(Fact fact) {
    if (fact.kind != FactKind.qr) return fact.value;
    final payload = parseQr(fact.value);
    return payload.kind == QrKind.wifi ? 'WiFi «${payload.network}»' : fact.value;
  }

  // вещи под фильтры запроса, свежие первыми; полей мало, поэтому проход по всем дешёвый
  // [inFolders] — только эти папки: траты по папке вместе с вложенными
  Future<List<String>> _admitted(SearchQuery query, (double, double)? here, {Set<String>? inFolders}) async {
    final rows = await _db
        .customSelect(
          'SELECT items.*, (SELECT attachments.path FROM attachments WHERE attachments.item_id = items.id '
          'ORDER BY attachments.position LIMIT 1) AS first_path FROM items WHERE items.deleted_at IS NULL '
          '${inFolders == null ? '' : 'AND items.folder_id IN (${List.filled(inFolders.length, '?').join(',')}) '}'
          'ORDER BY items.created_at DESC',
          variables: [for (final id in inFolders ?? const <String>{}) Variable.withString(id)],
          readsFrom: {_db.items, _db.attachments},
        )
        .get();
    final items = [for (final row in rows) (item: _db.items.map(row.data), file: row.readNullable<String>('first_path'))];
    // дом и работа — по тому, где человек сохраняет ночью и в будни днём
    final places = query.at == null
        ? (home: null, work: null)
        : homeAndWork([
            for (final (:item, file: _) in items)
              if (item.latitude != null && item.longitude != null) (latitude: item.latitude!, longitude: item.longitude!, at: item.createdAt),
          ]);
    // суммы, скриншоты и время чтения знают извлекатели: читаются, только когда о них спросили
    final prices = <String, List<(double, String)>>{};
    final screenshots = <String>{};
    final reading = <String, int>{};
    final colors = <String, Set<String>>{};
    final byLength = query.minSeconds != null || query.maxSeconds != null;
    if (query.minPrice != null || query.maxPrice != null || query.spending || query.screenshots || byLength || query.colors.isNotEmpty) {
      final kinds = [FactKind.price, FactKind.screenshot, if (byLength) FactKind.readingTime, if (query.colors.isNotEmpty) FactKind.color];
      final facts = await (_db.select(_db.facts)..where((t) => t.kind.isIn([for (final kind in kinds) kind.name]))).get();
      for (final fact in facts) {
        if (fact.kind == FactKind.color) {
          colors.putIfAbsent(fact.itemId, () => {}).add(fact.value);
        } else if (fact.kind == FactKind.screenshot) {
          screenshots.add(fact.itemId);
        } else if (fact.kind == FactKind.readingTime && fact.number != null) {
          reading[fact.itemId] = (fact.number! * 60).round();
        } else if (fact.number != null) {
          prices.putIfAbsent(fact.itemId, () => []).add((fact.number!, fact.detail ?? ''));
        }
      }
    }
    final ids = <String>[];
    for (final (:item, :file) in items) {
      final placed = item.latitude != null && item.longitude != null;
      final away = here == null || !placed ? null : metersBetween(here.$1, here.$2, item.latitude!, item.longitude!);
      final marks = {
        for (final (mark, place) in [(PlaceMark.home, places.home), (PlaceMark.work, places.work)])
          if (place != null && placed && metersBetween(place.latitude, place.longitude, item.latitude!, item.longitude!) <= _markMeters) mark,
      };
      final admitted = query.admits(
        createdAt: item.createdAt,
        kind: item.kind,
        url: item.url ?? '',
        fileName: '${item.title} ${file ?? ''}',
        // у статьи длина — сколько её читать: «статьи до 10 минут»
        durationSeconds: item.durationSeconds ?? reading[item.id],
        metersAway: away,
        marks: marks,
        prices: prices[item.id] ?? const [],
        screenshot: screenshots.contains(item.id),
        colors: colors[item.id] ?? const {},
      );
      if (admitted) ids.add(item.id);
      if (ids.length >= 500) break;
    }
    return ids;
  }

  ItemCard _card(QueryRow row) {
    final item = _db.items.map(row.data);
    final tagNames = row.readNullable<String>('tag_names');
    final file = row.readNullable<String>('first_file')?.split('\x1f');
    // у холста своих вложений нет — обложка из первой картинки на нём, иначе его карточка —
    // одно название, и среди картинок ленты холст не узнать
    final cover = item.kind == ItemKind.canvas && row.readNullable<String>('thumb_path') == null ? canvasCover(item.document) : null;
    final repeat = item.reminderAt == null ? null : Recurrence.parse(item.remindRepeat);
    return ItemCard(
      repeat: repeat,
      tags: tagNames == null || tagNames.isEmpty ? const [] : tagNames.split('\x1f'),
      filePath: file?[0],
      fileMime: file != null && file.length > 1 ? file[1] : null,
      fileSize: file != null && file.length > 2 ? int.tryParse(file[2]) ?? 0 : 0,
      transcript: item.transcript,
      id: item.id,
      title: item.title,
      kind: item.kind,
      folderId: item.folderId,
      sortState: item.sortState,
      createdAt: item.createdAt,
      body: item.body,
      url: item.url,
      folderName: row.readNullable<String>('folder_name'),
      folderIcon: row.readNullable<String>('folder_icon'),
      folderColor: item.folderId == null ? null : FolderPalette.of(row.readNullable<String>('folder_color'), row.readNullable<int>('folder_order') ?? 0),
      // пропущенный раз на карточке ни к чему: она говорит, когда напомнит
      reminderAt: repeat == null ? item.reminderAt : repeat.turns(item.reminderAt!, _clock()).next,
      thumbPath: cover?.path ?? row.readNullable<String>('thumb_path'),
      thumbRatio: cover?.ratio ?? row.readNullable<double>('thumb_ratio'),
      durationSeconds: item.durationSeconds,
      latitude: item.latitude,
      longitude: item.longitude,
      placeName: item.placeName,
      copying: row.readNullable<int>('copying') ?? 0,
      fileCount: row.readNullable<int>('file_count') ?? 0,
      gone: item.goneAt != null,
      hasCopy: (row.readNullable<int>('has_copy') ?? 0) == 1,
      mainColor: row.data.containsKey('main_color') ? row.readNullable<String>('main_color') : null,
      pinned: item.pinnedAt != null,
      sortedBy: item.sortedBy,
    );
  }

  /// Всё, у чего есть место: точки карты заметок.
  /// Вещи на карте. Ссылка на событие или заведение стоит там, где оно, а не где её сохранили;
  /// фото — там, где снято (место из EXIF).
  Stream<List<ItemCard>> watchPlaced() => _db
      .customSelect(
        "$_cardSelect AND (items.latitude IS NOT NULL OR EXISTS (SELECT 1 FROM facts WHERE facts.item_id = items.id AND facts.kind IN ('venuePlace', 'takenPlace'))) "
        'ORDER BY items.created_at DESC',
        readsFrom: {..._cardTables, _db.facts},
      )
      .watch()
      .asyncMap((rows) async {
        final cards = [for (final row in rows) _card(row)];
        final ids = [for (final card in cards) card.id];
        final venues =
            await (_db.select(_db.facts)..where((t) => t.itemId.isIn(ids) & t.kind.isIn([FactKind.venuePlace.name, FactKind.venue.name, FactKind.takenPlace.name]))).get();
        final points = <String, (double, double)>{};
        final names = <String, String>{};
        // событие главнее места съёмки: афиша с фото зала стоит у зала
        for (final fact in venues.where((fact) => fact.kind == FactKind.takenPlace).followedBy(venues.where((fact) => fact.kind != FactKind.takenPlace))) {
          if (fact.kind == FactKind.venue) names[fact.itemId] = fact.value;
          final longitude = double.tryParse(fact.detail ?? '');
          if (fact.kind != FactKind.venue && fact.number != null && longitude != null) points[fact.itemId] = (fact.number!, longitude);
        }
        return [
          for (final card in cards)
            if (points[card.id] case final point?) card.placedAt(point.$1, point.$2, names[card.id]) else card,
        ];
      });
}
