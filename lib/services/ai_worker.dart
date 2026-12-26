import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import '../domain/chart.dart' show withoutCharts;
import '../core/fs/paths.dart' as p;
import 'package:uuid/uuid.dart';

import '../data/db/database.dart';
import '../data/repositories/measures_repository.dart';
import '../data/settings_repository.dart';
import '../domain/ai_contract.dart';
import '../domain/folder_tree.dart';
import '../domain/item_kind.dart' show shownImageTypes;
import '../domain/measures.dart';
import '../domain/measures_contract.dart';
import '../domain/models.dart';
import '../domain/note_links.dart' show shownTitle;
import '../domain/related.dart';
import '../domain/reminder_leads.dart' show leadsFor, packLeads;
import '../domain/reminder_parser.dart' show asksToRemind;
import '../domain/tag_name.dart';
import 'ai_client.dart';
import 'photo_service.dart';
import 'privacy/hidden_rows.dart' show plainWhere;

/// Итог одного прохода очереди.
class WorkerReport {
  const WorkerReport({this.sorted = 0, this.failed = 0, this.stopped});

  final int sorted;
  final int failed;

  /// Почему проход остановился раньше: пауза, просьба подождать, нет сети.
  final AiFailureKind? stopped;
}

/// Через сколько повторить задачу после неудачи: 2, 4, 8… минут, не дольше 6 часов.
Duration nextTryDelay(int attempts) => Duration(minutes: min(pow(2, attempts).toInt(), 360));

/// Задача разбора вещи в AiJobs.
const aiSortJob = 'sort';

/// Журнал запросов к ИИ хранит столько последних строк.
const _logKeep = 500;

/// Сколько вещей без папки нужно, чтобы предложить из них новые папки.
const _clusterAt = 4;

/// Столько ссылка ждёт превью, а фото — копирования, прежде чем уйти модели без них.
const _readyWait = Duration(minutes: 2);

/// ИИ положил вещь в папку: главная показывает «Положил в …» с «Другая».
class AiSorted {
  const AiSorted({required this.itemId, required this.folderId, required this.folderName});

  final String itemId;
  final String folderId;
  final String folderName;
}

/// Очередь разбора по ключу человека. Берёт вещи, которые не разложили ни
/// человек, ни правила, ни угадыватель, и спрашивает модель. Ручное решение
/// главнее: если человек успел переложить вещь, ответ добавит только описание.
class AiWorker {
  AiWorker(
    this._db, {
    required SettingsRepository settings,
    required http.Client http,
    required DateTime Function() clock,
    required String timeZone,
    Directory? filesRoot,
    this.imageForAi,
    this.isIcon,
  }) : _settings = settings, // ignore: prefer_initializing_formals
       _http = http, // ignore: prefer_initializing_formals
       _clock = clock, // ignore: prefer_initializing_formals
       _timeZone = timeZone, // ignore: prefer_initializing_formals
       _filesRoot = filesRoot; // ignore: prefer_initializing_formals

  final AppDatabase _db;
  final SettingsRepository _settings;
  final http.Client _http;
  final DateTime Function() _clock;
  final String _timeZone;
  final Directory? _filesRoot;

  /// Картинка для модели: JPEG base64 не больше 1024 точек. Без неё фото идёт именем файла.
  final Future<String?> Function(String path, {int? width, int? height})? imageForAi;
  final bool Function(String icon)? isIcon;

  final _sorted = StreamController<AiSorted>.broadcast();

  /// Вещи, которые ИИ только что положил в папку.
  Stream<AiSorted> get sorted => _sorted.stream;

  bool _running = false;
  int? _clusterTriedAt;

  /// Поставить вещь в очередь разбора.
  Future<void> enqueue(String itemId) => _db
      .into(_db.aiJobs)
      .insert(AiJobsCompanion.insert(itemId: itemId, kind: aiSortJob, nextTryAt: _clock()), mode: InsertMode.insertOrIgnore);

  /// Вещи, ждущие разбора, у которых почему-то нет задачи: сохранены до ключа.
  Future<void> enqueueMissing() async {
    final ids = await (_db.selectOnly(_db.items)
          ..addColumns([_db.items.id])
          ..where(_db.items.deletedAt.isNull() & _db.items.folderId.isNull() & _db.items.sortedBy.equalsValue(SortedBy.none) & _db.items.sortState.isNotValue(SortState.sorted.name)))
        .map((row) => row.read(_db.items.id)!)
        .get();
    for (final id in ids) {
      await enqueue(id);
    }
  }

  /// Сколько заметок «не знаю» спросить снова после новой папки: свежие, остальным хватит
  /// следующей новой папки — разбор платный.
  static const unsureRetryLimit = 30;

  /// Модель ответила «не знаю» — заметка лежит «Без папки» разобранной. Появилась новая
  /// папка — свежие такие заметки спрашиваются ещё раз: может, она им и нужна. Число папок
  /// помнится в базе (`ai:folders`), общей для окна, «Поделиться» и фона.
  Future<void> _askUnsureAgain() async {
    const flag = 'ai:folders';
    final count = (await _db.customSelect('SELECT count(*) AS n FROM folders WHERE deleted_at IS NULL AND hidden = 0').getSingle()).read<int>('n');
    final seen = int.tryParse((await (_db.select(_db.vaultFlags)..where((t) => t.name.equals(flag))).getSingleOrNull())?.value ?? '');
    if (seen == count) return;
    await _db.into(_db.vaultFlags).insertOnConflictUpdate(VaultFlagsCompanion.insert(name: flag, value: Value('$count')));
    // первый раз — только запомнить: старые «не знаю» не спрашиваются все разом
    if (seen == null || count < seen) return;
    final unsure = await _db
        .customSelect(
          "SELECT id FROM items WHERE deleted_at IS NULL AND folder_id IS NULL AND sorted_by = 'none' AND sort_state = 'sorted' "
          'AND ai_description IS NOT NULL ORDER BY created_at DESC LIMIT $unsureRetryLimit',
        )
        .get();
    for (final row in unsure) {
      final id = row.read<String>('id');
      await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(sortState: Value(SortState.pending)));
      await enqueue(id);
    }
  }

  Future<AiClient?> _client() async {
    final ai = _settings.ai;
    if (ai.retryAt != null && ai.retryAt!.isAfter(_clock())) return null;
    final key = await _settings.keyForRequest();
    if (key == null) return null;
    return AiClient(http: _http, baseUrl: ai.baseUrl, apiKey: key);
  }

  /// Один проход: задачи, чей срок пришёл, по одной.
  Future<WorkerReport> runOnce({int maxJobs = 10}) async {
    if (_running) return const WorkerReport();
    _running = true;
    try {
      final client = await _client();
      if (client == null) return const WorkerReport();
      await _askUnsureAgain();
      final jobs = await (_db.select(_db.aiJobs)
            ..where((t) => t.nextTryAt.isSmallerOrEqualValue(_clock()) & t.kind.equals(aiSortJob))
            ..orderBy([(t) => OrderingTerm.asc(t.nextTryAt)])
            ..limit(maxJobs))
          .get();
      var sorted = 0;
      var failed = 0;
      for (final job in jobs) {
        // выключили разбор посреди прохода — следующая заметка поставщику уже не уходит
        if (!_settings.ai.enabled) break;
        final found = await (_db.select(_db.items)..where((t) => t.id.equals(job.itemId))).getSingleOrNull();
        // скрытая заметка поставщику ИИ не уходит, даже голосовое на расшифровку
        if (found == null || found.deletedAt != null || await _hidden(found.folderId)) {
          await _dropJob(job.itemId);
          continue;
        }
        var item = found;
        if (await _notReady(item)) {
          await (_db.update(_db.aiJobs)..where((t) => t.itemId.equals(job.itemId))).write(AiJobsCompanion(nextTryAt: Value(_clock().add(const Duration(seconds: 20)))));
          continue;
        }
        // у Anthropic и других без расшифровки голосовое раскладывается по названию
        final speechModel = _settings.ai.canTranscribe ? _settings.ai.speechModel : null;
        final voice = item.kind == ItemKind.voice && item.transcript == null;
        // уже разложено — руками, правилом, похожестью: платный разбор дал бы одно описание,
        // а текст и так ищется. Как при сохранении: разложенное без ИИ в очередь не встаёт.
        // Голосовое без слов при модели речи только расшифровывается — расшифровку ищет поиск.
        // ИИ в приоритете — догадка угадывателя не в счёт, её модель перепроверит
        final guessed = item.sortedBy == SortedBy.similar && _settings.ai.aiFirst;
        final placed = (item.folderId != null && !guessed) || item.sortedBy == SortedBy.user;
        final transcribeOnly = placed && voice && speechModel != null;
        if (placed && !transcribeOnly) {
          await _dropJob(item.id);
          continue;
        }
        var messages = const <Map<String, Object?>>[];
        SortContext context;
        String content;
        try {
          // сперва слова голосового: по ним модель и разложит, и найдёт потом поиск
          if (voice && speechModel != null) item = await _transcribe(client, item, speechModel);
          if (transcribeOnly) {
            await _dropJob(item.id);
            continue;
          }
          context = await _context(item);
          messages = buildSortMessages(context);
          content = await client.chat(model: _settings.ai.sortModel, messages: messages, responseFormat: sortResponseFormat(photo: context.item.imageBase64Jpeg != null));
          await _log(item.id, messages, content, null);
        } on AiFailure catch (failure) {
          await _log(item.id, messages, null, failure.toString());
          switch (failure.kind) {
            case AiFailureKind.auth || AiFailureKind.payment:
              await _settings.pause(failure.kind.name);
              return WorkerReport(sorted: sorted, failed: failed, stopped: failure.kind);
            case AiFailureKind.rateLimit:
              await _settings.retryAfter(_clock().add(failure.retryAfter ?? const Duration(minutes: 1)));
              return WorkerReport(sorted: sorted, failed: failed, stopped: failure.kind);
            case AiFailureKind.network:
              return WorkerReport(sorted: sorted, failed: failed, stopped: failure.kind);
            // долгая вещь не держит очередь: она ждёт повтора, остальные идут
            case AiFailureKind.timeout || AiFailureKind.server || AiFailureKind.badResponse:
              await _fail(job, failure.message);
              failed++;
              continue;
          }
        }
        final decision = parseSortDecision(content, context, isIcon: isIcon);
        if (decision == null) {
          await _fail(job, 'ответ не разобрался');
          failed++;
          continue;
        }
        await _apply(item, decision);
        // «ничего нет» не записываем: модель без зрения ответила бы так же
        if (decision.photo case final photo? when !photo.isEmpty) await PhotoService.keep(_db, item.id, photo);
        await _dropJob(item.id);
        sorted++;
      }
      return WorkerReport(sorted: sorted, failed: failed);
    } finally {
      _running = false;
    }
  }

  /// Всё, что ждёт: забытые задачи, очередь до конца, потом новые папки из «Без папки».
  /// Зовут после сохранения, при открытии, при возврате сети и из фона раз в 15 минут.
  Future<void> drain() async {
    // второй вызов, пока идёт первый, ничего не добавит: первый и так дойдёт до конца
    if (_draining) return;
    _draining = true;
    _busy.add(true);
    try {
      // фоновая очередь могла поставить паузу, пока приложение спало
      await _settings.reload();
      await enqueueMissing();
      while (true) {
        final report = await runOnce();
        if (report.stopped != null) return;
        if (report.sorted + report.failed == 0) break;
      }
      await runCluster();
    } finally {
      _draining = false;
      _busy.add(false);
    }
    // после раскладки и мимо её замка: чтение чисел не держит заметки, пришедшие следом
    await readMeasures();
  }

  /// За один проход — столько запросов по столько строк: первый график в большом хранилище
  /// не должен разом потратить деньги на все старые заметки.
  static const _measureRounds = 3, _measureLines = 20;
  static const _measuresFlag = 'ai:measures';
  bool _readingMeasures = false;

  /// Фразы с числами, которых не понял свой разбор («отдал Феде половину за пиццу, вышло
  /// 140»), и группы незнакомых трат. Только о том, по чему есть графики; прочитанная строка
  /// второй раз не уходит. Ответ не разобрался — пауза растёт, а пачка сужается вдвое, пока
  /// не останется одна виновная строка: она считается пустой.
  Future<void> readMeasures() async {
    if (_readingMeasures) return;
    _readingMeasures = true;
    try {
      final measures = MeasuresRepository(_db);
      for (var round = 0; round < _measureRounds; round++) {
        final client = await _client();
        if (client == null) return;
        final waiting = ((await (_db.select(_db.vaultFlags)..where((t) => t.name.equals(_measuresFlag))).getSingleOrNull())?.value ?? '').split(' ');
        final attempts = int.tryParse(waiting.first) ?? 0;
        if (waiting.length > 1 && _clock().millisecondsSinceEpoch < (int.tryParse(waiting[1]) ?? 0)) return;

        final (:lines, :own) = await measures.unread();
        if (lines.isEmpty) return;
        // одна и та же фраза в двух заметках спрашивается один раз
        final size = max(1, _measureLines >> attempts);
        final once = <String, OpenLine>{};
        for (final (itemId: _, :line) in lines) {
          once.putIfAbsent(line.stamp, () => line);
        }
        final batch = once.values.take(size).toList();
        final messages = buildMeasuresMessages(batch, own: own);
        String? content;
        try {
          content = await client.chat(model: _settings.ai.sortModel, messages: messages, responseFormat: measuresResponseFormat());
          await _log(null, messages, content, null);
        } on AiFailure catch (failure) {
          await _log(null, messages, null, failure.toString());
          switch (failure.kind) {
            case AiFailureKind.auth || AiFailureKind.payment:
              return await _settings.pause(failure.kind.name);
            case AiFailureKind.rateLimit:
              return await _settings.retryAfter(_clock().add(failure.retryAfter ?? const Duration(minutes: 1)));
            case AiFailureKind.network:
              return;
            case AiFailureKind.timeout || AiFailureKind.server:
              return await _measuresLater(attempts + 1);
            case AiFailureKind.badResponse:
              break;
          }
        }
        var read = content == null ? null : parseMeasuresAnswer(content, batch, own: own);
        if (read == null) {
          if (batch.length > 1) return await _measuresLater(attempts + 1);
          read = {batch.single.stamp: LineReading.silent};
        }
        // «вчера» в заметке другого дня — другой день: такая ждёт своего запроса
        final sent = {for (final line in batch) line.stamp: line.at};
        bool sameDay(DateTime one, DateTime two) => one.year == two.year && one.month == two.month && one.day == two.day;
        final byNote = <String, Map<String, LineReading>>{};
        for (final (:itemId, :line) in lines) {
          final at = sent[line.stamp];
          if (at == null) continue;
          final said = read[line.stamp] ?? LineReading.silent;
          if (sameDay(at, line.at) || said.records.every((one) => one.day == null)) (byNote[itemId] ??= {})[line.stamp] = said;
        }
        for (final entry in byNote.entries) {
          await measures.keep(entry.key, entry.value);
        }
        await _measuresLater(min(attempts, 5) - 1, wait: false);
      }
      // осталось ещё — передышка: запись ответа будит график, а тот звал бы следующий проход
      if ((await measures.unread()).lines.isNotEmpty) await _measuresRest();
    } finally {
      _readingMeasures = false;
    }
  }

  Future<void> _measuresRest() async {
    final known = await (_db.select(_db.vaultFlags)..where((t) => t.name.equals(_measuresFlag))).getSingleOrNull();
    final attempts = (known?.value ?? '0').split(' ').first;
    final until = _clock().add(const Duration(minutes: 10)).millisecondsSinceEpoch;
    await _db.into(_db.vaultFlags).insertOnConflictUpdate(VaultFlagsCompanion.insert(name: _measuresFlag, value: Value('$attempts $until')));
  }

  // пауза помнится в базе: фон заводит очередь заново каждые 15 минут
  Future<void> _measuresLater(int attempts, {bool wait = true}) async {
    if (attempts <= 0) {
      await (_db.delete(_db.vaultFlags)..where((t) => t.name.equals(_measuresFlag))).go();
      return;
    }
    final until = wait ? _clock().add(nextTryDelay(min(attempts, 9))).millisecondsSinceEpoch : 0;
    await _db.into(_db.vaultFlags).insertOnConflictUpdate(VaultFlagsCompanion.insert(name: _measuresFlag, value: Value('$attempts $until')));
  }

  bool _draining = false;
  final _busy = StreamController<bool>.broadcast();

  /// Идёт ли сейчас разбор: настройки показывают «Разбираю…» вместо кнопки.
  Stream<bool> get busy => _busy.stream;

  /// В «Без папки» набралось несколько вещей: спросить, не собрать ли их в новые папки.
  Future<int> runCluster() async {
    final client = await _client();
    if (client == null) return 0;
    final rows = await (_db.select(_db.items)
          ..where((t) => t.deletedAt.isNull() & t.folderId.isNull() & t.sortedBy.equalsValue(SortedBy.none))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(40))
        .get();
    if (rows.length < _clusterAt || rows.length == _clusterTriedAt) return 0;
    _clusterTriedAt = rows.length;
    final folders = await _foldersForAi();
    final messages = buildClusterMessages([for (final row in rows) _itemForAi(row, null)], folders);
    final String content;
    try {
      content = await client.chat(model: _settings.ai.sortModel, messages: messages, responseFormat: const {'type': 'json_object'});
      await _log(null, messages, content, null);
    } on AiFailure catch (failure) {
      await _log(null, messages, null, failure.toString());
      if (failure.kind == AiFailureKind.auth || failure.kind == AiFailureKind.payment) await _settings.pause(failure.kind.name);
      return 0;
    }
    final decision = parseClusterDecision(content, {for (final row in rows) row.id});
    if (decision == null) return 0;
    for (final proposed in decision.folders) {
      final folderId = await _createFolder(proposed.name, proposed.icon);
      await (_db.update(_db.items)..where((t) => t.id.isIn(proposed.itemIds) & t.folderId.isNull() & t.sortedBy.equalsValue(SortedBy.none))).write(
        ItemsCompanion(folderId: Value(folderId), sortedBy: const Value(SortedBy.ai), sortState: const Value(SortState.sorted), updatedAt: Value(_clock())),
      );
      await (_db.delete(_db.aiJobs)..where((t) => t.itemId.isIn(proposed.itemIds))).go();
    }
    return decision.folders.length;
  }

  ItemForAi _itemForAi(Item item, String? image) {
    final previewed = item.previewAt != null;
    final text = [if (!previewed) item.title, withoutCharts(item.body), ?item.transcript].where((part) => part.trim().isNotEmpty).join('\n');
    return ItemForAi(
      id: item.id,
      kind: item.kind,
      text: text.isEmpty ? item.title : text,
      url: item.url,
      pageTitle: previewed ? item.title : null,
      pageDescription: item.previewText,
      imageBase64Jpeg: image,
      writtenAt: item.createdAt,
      wantsTitle: _wantsTitle(item),
    );
  }

  /// Заголовка нет, он из адреса или его придумало приложение — модель может написать свой;
  /// заголовок человека не трогается.
  static bool _wantsTitle(Item item) => item.title.trim().isEmpty || item.title.startsWith('http') || item.title == item.url || item.titleShort;

  Future<bool> _hidden(String? folderId) async =>
      folderId != null &&
      await _db.customSelect('SELECT 1 FROM folders WHERE id = ? AND hidden = 1', variables: [Variable.withString(folderId)]).getSingleOrNull() != null;

  Future<List<FolderForAi>> _foldersForAi() => foldersForAi(_db);

  Future<SortContext> _context(Item item) async {
    final tags = await tagsForAi(_db);
    final examples = await _db
        .customSelect(
          'SELECT items.title, items.body, folders.name AS folder FROM corrections '
          'JOIN items ON items.id = corrections.item_id JOIN folders ON folders.id = corrections.to_folder_id '
          'WHERE folders.hidden = 0 ORDER BY corrections."at" DESC LIMIT 20',
        )
        .get();
    // кандидаты для связей — тем же поиском похожего, что и «Связано», только щедрее; без скрытых заметок
    final docRows = await _db
        .customSelect(
          "SELECT id, title, title || ' ' || body AS text FROM items WHERE deleted_at IS NULL "
          'AND (folder_id IS NULL OR folder_id NOT IN (SELECT id FROM folders WHERE hidden = 1))',
        )
        .get();
    final docs = [for (final row in docRows) RelatedDoc(id: row.read<String>('id'), text: row.read<String>('text'))];
    final titles = {for (final row in docRows) row.read<String>('id'): (row.read<String>('title'), row.read<String>('text'))};
    final candidates = (await RelatedIndex.build(docs)).related(item.id, limit: 25, minScore: 0.5);

    String? image;
    final root = _filesRoot;
    final picture = await (_db.select(_db.attachments)
          ..where((t) => t.itemId.equals(item.id) & t.mime.isIn(shownImageTypes))
          ..orderBy([(t) => OrderingTerm.asc(t.position)])
          ..limit(1))
        .getSingleOrNull();
    if (picture != null && root != null && imageForAi != null) {
      image = await imageForAi!(p.join(root.path, picture.path), width: picture.width, height: picture.height);
    }

    return SortContext(
      lang: languageForAi(_settings),
      item: _itemForAi(item, image),
      folders: await _foldersForAi(),
      tags: tags,
      examples: [for (final row in examples) CorrectionExample(text: '${row.read<String>('title')} ${row.read<String>('body')}', folderName: row.read<String>('folder'))],
      candidates: [
        for (final one in candidates) LinkCandidate(id: one.id, title: titles[one.id]!.$1, snippet: titles[one.id]!.$2),
      ],
      now: _clock(),
      timeZone: _timeZone,
    );
  }

  Future<void> _apply(Item asked, SortDecision decision) async {
    String? folderId;
    String? folderName;
    await _db.transaction(() async {
      // пока модель думала, человек мог переложить вещь сам: читаем её заново
      final item = await (_db.select(_db.items)..where((t) => t.id.equals(asked.id))).getSingle();
      // ИИ в приоритете: догадку угадывателя модель может переложить
      final guessed = item.sortedBy == SortedBy.similar && _settings.ai.aiFirst;
      // человек или правило успели разложить: ответ даёт только описание для поиска
      if (item.sortedBy == SortedBy.user || (item.folderId != null && !guessed)) {
        await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(ItemsCompanion(aiDescription: Value(decision.description)));
        return;
      }
      folderId = decision.folderId;
      if (folderId == null && decision.newFolder != null) folderId = await _createFolder(decision.newFolder!.name, decision.newFolder!.icon);
      // модель ответила на догадку той же папкой — плашка «Положил в …» не нужна
      final moved = folderId != null && folderId != item.folderId;
      if (moved) {
        folderName = (await (_db.select(_db.folders)..where((t) => t.id.equals(folderId!))).getSingle()).name;
      }
      // модель не уверена — догадка остаётся на месте
      final keptGuess = folderId == null && guessed;
      final autoTitle = _wantsTitle(item);
      final reminder = item.reminderAt == null ? decision.reminder : null;
      // время из текста — время события; «напомни…» и день без часа (модель ставит 9:00) — сам звонок
      final event = reminder != null && !asksToRemind(item.body) && !(reminder.hour == 9 && reminder.minute == 0);
      final leads = event ? _settings.remindLeads : const [0];
      await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(
        ItemsCompanion(
          folderId: keptGuess ? const Value.absent() : Value(folderId),
          sortedBy: Value(
            keptGuess
                ? SortedBy.similar
                : folderId == null
                ? SortedBy.none
                : SortedBy.ai,
          ),
          sortState: const Value(SortState.sorted),
          aiDescription: Value(decision.description),
          title: decision.title != null && autoTitle ? Value(decision.title!) : const Value.absent(),
          reminderAt: reminder != null ? Value(reminder) : const Value.absent(),
          remindBefore: reminder != null ? Value(packLeads(leadsFor(reminder, leads, _clock()))) : const Value.absent(),
        ),
      );
      final icons = {for (final tag in decision.newTags) tag.name: tag.icon};
      for (final name in {...decision.tagNames, ...icons.keys}) {
        final tagId = await _ensureTag(name, icons[name]);
        await _db.into(_db.itemTags).insert(ItemTagsCompanion.insert(itemId: item.id, tagId: tagId, source: TagSource.ai), mode: InsertMode.insertOrIgnore);
      }
      for (final link in decision.links) {
        await _db
            .into(_db.links)
            .insert(LinksCompanion.insert(fromId: item.id, toId: link.id, source: LinkSource.ai, reason: Value(link.reason)), mode: InsertMode.insertOrIgnore);
      }
    });
    if (folderName != null) _sorted.add(AiSorted(itemId: asked.id, folderId: folderId!, folderName: folderName!));
  }

  /// Расшифровка голосового моделью речи. Текст ложится в transcript и сразу ищется.
  Future<Item> _transcribe(AiClient client, Item item, String model) async {
    final audio = await (_db.select(_db.attachments)
          ..where((t) => t.itemId.equals(item.id) & t.mime.like('audio/%'))
          ..limit(1))
        .getSingleOrNull();
    final root = _filesRoot;
    if (audio == null || root == null) return item;
    final text = (await client.transcribe(model: model, audioPath: p.join(root.path, audio.path))).trim();
    await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(ItemsCompanion(transcript: Value(text)));
    return item.copyWith(transcript: Value(text));
  }

  /// Ссылка ещё ждёт превью, фото ещё копируется: подождать, иначе модель увидит голый адрес или имя файла.
  Future<bool> _notReady(Item item) async {
    // файл ещё копируется: большой ролик может лечь и через сутки, если телефон выключали
    final copying = await (_db.select(_db.fileJobs)..where((t) => t.itemId.equals(item.id))).get();
    if (copying.isNotEmpty) return true;
    if (_clock().difference(item.createdAt) > _readyWait) return false;
    if (item.url != null && item.previewAt == null) return true;
    if (item.kind != ItemKind.image && item.kind != ItemKind.voice) return false;
    final copied = await (_db.select(_db.attachments)..where((t) => t.itemId.equals(item.id))).get();
    return copied.isEmpty;
  }

  Future<String> _ensureTag(String rawName, String? icon) async {
    final name = normalizeTagName(rawName);
    final existing = await (_db.select(_db.tags)..where((t) => t.name.equals(name))).getSingleOrNull();
    if (existing != null) return existing.id;
    final id = const Uuid().v4();
    await _db.into(_db.tags).insert(TagsCompanion.insert(id: id, name: name, createdAt: _clock(), iconValue: icon == null ? const Value.absent() : Value(icon)));
    return id;
  }

  Future<String> _createFolder(String rawName, String icon) => createAiFolder(_db, rawName, icon);

  Future<void> _fail(AiJob job, String error) async {
    final attempts = job.attempts + 1;
    await (_db.update(_db.aiJobs)..where((t) => t.itemId.equals(job.itemId))).write(
      AiJobsCompanion(attempts: Value(attempts), nextTryAt: Value(_clock().add(nextTryDelay(attempts))), lastError: Value(error)),
    );
    await (_db.update(_db.items)..where((t) => t.id.equals(job.itemId) & t.sortedBy.equalsValue(SortedBy.none))).write(const ItemsCompanion(sortState: Value(SortState.failed)));
  }

  Future<void> _dropJob(String itemId) => (_db.delete(_db.aiJobs)..where((t) => t.itemId.equals(itemId))).go();

  Future<void> _log(String? itemId, List<Map<String, Object?>> messages, String? response, String? error) => writeAiLog(_db, _clock(), itemId, messages, response, error);
}

/// Запись в журнал запросов к поставщику (экран журнала в настройках). Поручение строки
/// пишется сюда же, без заметки.
Future<void> writeAiLog(AppDatabase db, DateTime at, String? itemId, List<Map<String, Object?>> messages, String? response, String? error) async {
  String cut(String text) => text.length > 4000 ? text.substring(0, 4000) : text;
  // картинку в журнал не кладём: base64 раздувал бы базу
  final request = cut(jsonEncode(messages).replaceAll(RegExp(r'data:image/jpeg;base64,[A-Za-z0-9+/=]+'), 'data:image/jpeg;base64,…'));
  await db.into(db.aiLog).insert(AiLogCompanion.insert(at: at, itemId: Value(itemId), request: request, response: Value(response == null ? null : cut(response)), error: Value(error)));
  await db.customStatement('DELETE FROM ai_log WHERE id NOT IN (SELECT id FROM ai_log ORDER BY id DESC LIMIT $_logKeep)');
}

/// Папки, которые видит модель: без скрытых даже открытыми, вложенные — полным путём.
Future<List<FolderForAi>> foldersForAi(AppDatabase db) async {
  final rows = await db
      .customSelect(
        'SELECT folders.id, folders.name, folders.parent_id, '
        '(SELECT group_concat(name, char(31)) FROM (SELECT tags.name AS name FROM item_tags JOIN tags ON tags.id = item_tags.tag_id '
        'JOIN items ON items.id = item_tags.item_id WHERE items.folder_id = folders.id AND items.deleted_at IS NULL '
        'GROUP BY tags.name ORDER BY count(*) DESC LIMIT 3)) AS top_tags, '
        // образцы раскладки — решения человека и его правил (и заметки из Obsidian), а догадки
        // ИИ и угадывателя — только подтверждённые: заметку после раскладки открыли и не
        // переложили (как образцы угадывателя). Неподтверждённая ошибка учила бы следующие
        "(SELECT group_concat(title, char(31)) FROM (SELECT items.title AS title FROM items WHERE items.folder_id = folders.id AND items.deleted_at IS NULL "
        "AND (items.sorted_by IN ('user', 'rule') OR (items.sorted_by IN ('ai', 'similar') AND items.opened_at IS NOT NULL)) "
        "AND trim(items.title) <> '' ORDER BY items.updated_at DESC LIMIT 4)) AS samples "
        // скрытые папки ИИ не видит даже открытыми: ни имён, ни тегов
        'FROM folders WHERE folders.deleted_at IS NULL AND folders.hidden = 0 ORDER BY folders.sort_order',
      )
      .get();
  // вложенная папка — полным путём: «Дом / Ремонт / Кухня», а не голая «Кухня»
  final tree = FolderTree([
    for (final row in rows) FolderNode(id: row.read<String>('id'), name: row.read<String>('name'), parentId: row.readNullable<String>('parent_id')),
  ]);
  return [
    for (final row in rows)
      FolderForAi(
        id: row.read<String>('id'),
        name: tree.pathLabel(row.read<String>('id')),
        topTags: (row.readNullable<String>('top_tags') ?? '').split('\x1f').where((tag) => tag.isNotEmpty).toList(),
        samples: [for (final title in (row.readNullable<String>('samples') ?? '').split('\x1f')) if (title.isNotEmpty) shownTitle(title)],
      ),
  ];
}

/// Теги для модели, частые первыми; теги скрытого не видны.
Future<List<TagForAi>> tagsForAi(AppDatabase db) async {
  final rows = await db
      .customSelect(
        'SELECT tags.name, count(item_tags.item_id) AS uses FROM tags LEFT JOIN item_tags ON item_tags.tag_id = tags.id '
        'WHERE ${plainWhere('tags')} GROUP BY tags.id ORDER BY uses DESC LIMIT 60',
      )
      .get();
  return [for (final row in rows) TagForAi(name: row.read<String>('name'), count: row.read<int>('uses'))];
}

/// Папка, которую предложила модель: с заглавной, та же по имени не заводится второй раз.
Future<String> createAiFolder(AppDatabase db, String rawName, String icon) async {
  final name = rawName.trim()[0].toUpperCase() + rawName.trim().substring(1);
  final same = await (db.select(db.folders)..where((t) => t.name.lower().equals(name.toLowerCase()) & t.deletedAt.isNull())).getSingleOrNull();
  if (same != null) return same.id;
  final count = await db.folders.count().getSingle();
  const shapes = ['cookie9', 'squircle', 'gem', 'pill', 'cookie6'];
  final id = const Uuid().v4();
  await db.into(db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: icon, shape: shapes[count % shapes.length], sortOrder: Value(count), createdByAi: const Value(true)));
  return id;
}
