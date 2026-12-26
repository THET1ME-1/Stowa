import 'dart:async';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../core/format/chart_words.dart';
import '../core/format/diary_words.dart';
import '../core/format/tally_words.dart';
import '../data/repositories/food_repository.dart';
import '../data/repositories/measures_repository.dart';
import '../domain/chart.dart';
import '../domain/diary_edit.dart';
import '../domain/food_memory.dart';
import '../domain/measures.dart' show Measure;
import '../l10n/app_localizations.dart';
import '../data/db/database.dart';
import '../data/repositories/items_repository.dart';
import '../data/settings_repository.dart';
import '../domain/ask_contract.dart';
import '../domain/line_query.dart' show searchWords;
import '../domain/models.dart';
import '../domain/note_edit.dart' show excerptFor;
import '../domain/reminder_leads.dart' show unpackLeads;
import '../domain/search_query.dart';
import '../domain/tally.dart';
import '../domain/word_forms.dart' show stemOf;
import 'ai_client.dart';
import 'ai_worker.dart' show createAiFolder, foldersForAi, tagsForAi, writeAiLog;
import 'ask_files.dart';
import 'capture_service.dart';
import 'note_changes.dart';

export 'note_changes.dart' show NoteChange;

/// Почему поручение не выполнилось. Строка показывает причину и возвращает текст.
/// `noKey` — ключ не прочитался из защищённого хранилища, `blind` — модель не видит картинок,
/// `unreadable` — приложенный файл не прочитался, `tooLong` — ответ не уместился в предел модели.
enum AskFailure { off, noKey, network, auth, payment, rateLimit, timeout, server, empty, nothingFound, missed, blind, unreadable, tooLong }

/// Почему запроса к поставщику не вышло вовсе: ключа для него нет.
AskFailure askFailureOf(AiSettings ai, DateTime now) {
  if (!ai.hasKey || !ai.enabled || !ai.consented) return AskFailure.off;
  if (ai.paused && !ai.keyLost) return ai.pauseReason == AiFailureKind.payment.name ? AskFailure.payment : AskFailure.auth;
  if (ai.retryAt != null && ai.retryAt!.isAfter(now)) return AskFailure.rateLimit;
  // всё включено, а клиента нет: ключ не прочитался
  return AskFailure.noKey;
}

/// Отказ поставщика причиной для человека. Плохой ключ и пустой счёт ставят разбор на паузу,
/// «подожди» — откладывает его, как у очереди.
Future<AskFailure> askFailureFrom(AiFailure failure, SettingsRepository settings, DateTime now) async {
  if (failure.cut) return AskFailure.tooLong;
  switch (failure.kind) {
    case AiFailureKind.auth || AiFailureKind.payment:
      await settings.pause(failure.kind.name);
    case AiFailureKind.rateLimit:
      await settings.retryAfter(now.add(failure.retryAfter ?? const Duration(minutes: 1)));
    case AiFailureKind.network || AiFailureKind.timeout || AiFailureKind.server || AiFailureKind.badResponse:
      break;
  }
  return switch (failure.kind) {
    AiFailureKind.auth => AskFailure.auth,
    AiFailureKind.payment => AskFailure.payment,
    AiFailureKind.rateLimit => AskFailure.rateLimit,
    AiFailureKind.network => AskFailure.network,
    AiFailureKind.timeout => AskFailure.timeout,
    AiFailureKind.server => AskFailure.server,
    AiFailureKind.badResponse => AskFailure.empty,
  };
}

/// Что строка просит сделать.
class AskRequest {
  const AskRequest({required this.text, required this.sourceReason, this.chosenFolderId, this.chosenTags = const [], this.lang = 'en', this.files = const []});

  /// Приложенное к поручению: содержимое уходит модели, сами файлы — к заметке, если просят.
  final List<PickedFile> files;

  /// Язык интерфейса: на нём подписаны графики.
  final String lang;

  final String text;

  /// Папка и теги чипами строки: решение человека главнее модели.
  final String? chosenFolderId;
  final List<String> chosenTags;

  /// Подпись связи с заметкой-источником на языке интерфейса: «Источник».
  final String sourceReason;
}

sealed class AskResult {
  const AskResult();
}

class AskDone extends AskResult {
  const AskDone({required this.ids, required this.titles, this.folderIds = const [], this.changes = const [], this.missed = 0});

  /// Что поправлено и удалено из готового.
  final List<NoteChange> changes;

  /// Правки, которые не подошли: заметка уже другая.
  final int missed;

  /// Новые заметки.
  final List<String> ids;
  final List<String> titles;

  /// Папки, которые завела модель под это поручение: «Отменить» стирает их, если они пусты.
  final List<String> folderIds;
}

/// Заметка, из которой взят ответ.
typedef AnswerSource = ({String id, String title, DateTime at});

/// Спросили, а не поручили: ответ словами, ничего не записано.
class AskAnswered extends AskResult {
  const AskAnswered({required this.question, required this.text, this.sources = const [], this.grounded = true, this.saved});

  /// К вопросу приложили файл: приложенное всегда остаётся в заметке, поэтому вопрос с ответом
  /// уже записаны. Без файла — null.
  final AskDone? saved;

  final String question;
  final String text;

  /// Заметки ответа, свежие первыми.
  final List<AnswerSource> sources;

  /// Числа ответа взяты из записей. Нет — модель посчитала сама, и человеку стоит проверить.
  final bool grounded;
}

class AskFailed extends AskResult {
  const AskFailed(this.reason, {this.detail});

  final AskFailure reason;

  /// У «не нашёл» — что искали, у «файл не прочитался» — его имя.
  final String? detail;
}

/// Удалений много: сперва спросить человека. Ничего ещё не сделано — делает [AskService.confirm].
class AskConfirm extends AskResult {
  const AskConfirm._(this.deleting, this._request, this._answer, this._seen);

  /// Названия заметок, которые модель собралась удалить.
  final List<String> deleting;
  final AskRequest _request;
  final AskAnswer _answer;
  final Map<String, DateTime> _seen;
}

class AskCancelled extends AskResult {
  const AskCancelled();
}

/// Поручение не выполнилось, а строки, что его дала, уже нет (ушли из папки, пока модель
/// думала): следующая строка забирает его себе, чтобы набранное не пропало молча.
class AskLeftover {
  AskRequest? _request;
  AskAnswered? _answer;

  void keep(AskRequest request) => _request = request;

  /// Ответ пришёл, когда строки уже не было: его покажет следующая.
  void keepAnswer(AskAnswered answer) => _answer = answer;

  AskAnswered? takeAnswer() {
    final taken = _answer;
    _answer = null;
    return taken;
  }

  AskRequest? take() {
    final taken = _request;
    _request = null;
    return taken;
  }
}

/// Сколько заметок уходит модели по одному запросу поиска и всего.
const _perQuery = 30;
const _foundLimit = 200;

/// Первым — текст: ближайшим щедро (в них и правят), следующим короче, остальным только заголовок.
const _wideNotes = 6;
const _wideText = 6000;
const _textNotes = 30;
const _shortText = 1500;

/// «Последние заметки» — столько.
const _recentNotes = 20;

/// Больше удалений за раз — только с согласия человека.
const askDeleteFreely = 10;

/// Поручение строки «Попросить ИИ»: модель пишет готовые заметки, Stowa их сохраняет.
/// Свой провайдер, а не часть строки: ответ идёт до 90 с, строка за это время
/// сворачивается и пересоздаётся. Поручения идут по одному.
class AskService {
  AskService(
    this._db, {
    required SettingsRepository settings,
    required http.Client http,
    required DateTime Function() clock,
    required String timeZone,
    required CaptureService capture,
    required ItemsRepository items,
    this.isIcon,
    AskFileReader files = const AskFileReader(),
  }) : _files = files, // ignore: prefer_initializing_formals
       _settings = settings, // ignore: prefer_initializing_formals
       _http = http, // ignore: prefer_initializing_formals
       _clock = clock, // ignore: prefer_initializing_formals
       _timeZone = timeZone, // ignore: prefer_initializing_formals
       _capture = capture, // ignore: prefer_initializing_formals
       _items = items; // ignore: prefer_initializing_formals

  final AppDatabase _db;
  final SettingsRepository _settings;
  final http.Client _http;
  final DateTime Function() _clock;
  final String _timeZone;
  final CaptureService _capture;
  final ItemsRepository _items;
  final bool Function(String icon)? isIcon;

  final AskFileReader _files;

  late final _changes = NoteChanges(_db, _items, _capture);

  Future<void> _queue = Future.value();

  /// Выполнить поручение. [cancelled] спрашивается перед записью: отменённое ничего не создаёт.
  Future<AskResult> run(AskRequest request, {bool Function()? cancelled}) {
    final result = _queue.then((_) => _run(request, cancelled ?? () => false));
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// Поручение голосом: запись → текст моделью речи. null — расшифровать нечем.
  Future<String?> transcribe(String audioPath) async {
    final ai = _settings.ai;
    final speech = ai.speechModel;
    if (speech == null || !ai.canTranscribe) return null;
    final client = await _client();
    if (client == null) return null;
    return (await client.transcribe(model: speech, audioPath: audioPath)).trim();
  }

  Future<AiClient?> _client() async {
    final ai = _settings.ai;
    if (ai.retryAt != null && ai.retryAt!.isAfter(_clock())) return null;
    final key = await _settings.keyForRequest();
    if (key == null) return null;
    return AiClient(http: _http, baseUrl: ai.baseUrl, apiKey: key);
  }

  Future<AskResult> _run(AskRequest request, bool Function() cancelled) async {
    final client = await _client();
    if (client == null) return AskFailed(askFailureOf(_settings.ai, _clock()));
    final model = _settings.ai.sortModel;
    final folders = await foldersForAi(_db);
    final tags = await tagsForAi(_db);
    final data = await _data(request.lang);
    final foods = (await FoodRepository(_db).memory()).about(request.text);
    final chosen = request.chosenFolderId;
    final files = request.files.isEmpty ? const <AskFile>[] : await _files.read(request.files, transcribe: transcribe);
    if (cancelled()) return const AskCancelled();
    // модель ничего не сделала, а файл не прочитан — дело в файле, а не в словах поручения
    final unread = files.where((file) => !file.readable).firstOrNull;
    final nothing = unread == null ? const AskFailed(AskFailure.empty) : AskFailed(AskFailure.unreadable, detail: unread.name);
    AskContext context({List<FoundNote>? found}) => AskContext(
      files: files,
      chosenFolder: folders.where((folder) => folder.id == chosen).firstOrNull?.name,
      chosenTags: request.chosenTags,
      data: data,
      foods: foods,
      request: request.text,
      folders: folders,
      tags: tags,
      now: _clock(),
      timeZone: _timeZone,
      found: found,
    );
    var seen = const <String, DateTime>{};

    try {
      var asked = context();
      var answer = await _ask(client, model, asked);
      if (answer == null) return const AskFailed(AskFailure.empty);
      if (answer.search.isNotEmpty) {
        // вместе с поиском модель прислала и заметку: человек сообщил, что съел или потратил, —
        // место этому в дневнике, а не найдётся он, сгодится и новая. Так же с ответом: по
        // записям он уже есть, а заметки его только уточнят
        final draft = answer.isEmpty && answer.reply == null ? null : answer;
        final (:notes, :edited) = await _find(answer.search, folders: {for (final folder in folders) folder.id: folder.name});
        if (notes.isEmpty && draft == null) return AskFailed(AskFailure.nothingFound, detail: answer.search.first);
        if (cancelled()) return const AskCancelled();
        if (notes.isNotEmpty) {
          seen = edited;
          asked = context(found: notes);
          answer = await _ask(client, model, asked);
          if (draft != null && (answer == null || (answer.isEmpty && answer.reply == null))) answer = draft;
          if (answer == null) return const AskFailed(AskFailure.empty);
        }
      }
      if (answer.isEmpty && answer.reply != null) return cancelled() ? const AskCancelled() : await _answered(request, answer, asked);
      if (answer.isEmpty) return nothing;
      if (cancelled()) return const AskCancelled();
      if (answer.delete.length > askDeleteFreely) {
        final titles = {for (final note in asked.found ?? const <FoundNote>[]) note.id: note.title};
        return AskConfirm._([for (final id in answer.delete) titles[id] ?? ''], request, answer, seen);
      }
      return await _carryOut(request, answer, seen);
    } on AiFailure catch (failure) {
      if (failure.blind && files.any((file) => file.images.isNotEmpty)) return const AskFailed(AskFailure.blind);
      return AskFailed(await askFailureFrom(failure, _settings, _clock()));
    }
  }

  Future<AskAnswer?> _ask(AiClient client, String model, AskContext context) async {
    final messages = buildAskMessages(context);
    String? content;
    try {
      content = await client.chat(model: model, messages: messages, responseFormat: askResponseFormat(), needsImages: context.files.any((file) => file.images.isNotEmpty), long: true);
      await writeAiLog(_db, _clock(), null, messages, content, null);
    } on AiFailure catch (failure) {
      await writeAiLog(_db, _clock(), null, messages, null, '${failure.kind.name}: ${failure.message}');
      rethrow;
    }
    return parseAskAnswer(content, context, isIcon: isIcon);
  }

  /// Ответ на вопрос: числа на места модели ставит счёт по записям.
  Future<AskResult> _answered(AskRequest request, AskAnswer answer, AskContext asked) async {
    final l = _words(request.lang);
    final now = _clock();
    final all = answer.counts.isEmpty ? const <Measure>[] : await MeasuresRepository(_db).all();
    final counted = [for (final one in answer.counts) one == null ? null : tallyOf(one, all, now: now)];
    // спрашивали о записях, а их нет: «Ты потратил —» хуже честного «не записано»
    final text = counted.isNotEmpty && counted.every((one) => one == null)
        ? l.answerNoRecords
        : fillAnswer(answer.reply!, [for (final (index, one) in counted.indexed) one == null ? null : tallyValue(l, answer.counts[index]!, one, now: now)]);
    final ids = {...answer.sources, for (final one in counted.nonNulls) for (final row in one.rows) row.itemId};
    final rows = ids.isEmpty ? const <Item>[] : await (_db.select(_db.items)..where((t) => t.id.isIn(ids.take(400)) & t.deletedAt.isNull())..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    final question = request.text.trim();
    final saved = request.files.isEmpty
        ? null
        : await _save(request, AskAnswer(notes: [AskNote(title: '', body: '$question\n\n$text', attach: [for (var index = 0; index < request.files.length; index++) index])], search: const [], sources: const []));
    return AskAnswered(
      question: question,
      text: text,
      saved: saved,
      sources: [for (final row in rows) (id: row.id, title: row.title, at: row.createdAt)],
      grounded: answerGrounded(answer.reply!, asked),
    );
  }

  static L _words(String lang) => lookupL(L.supportedLocales.where((one) => one.languageCode == lang).firstOrNull ?? const Locale('en'));

  /// Что записано числами: модель выбирает, по чему строить график и что посчитать в ответ.
  /// Своё, записанное один раз («встреча: 15»), ещё не ряд.
  Future<List<DataForAi>> _data(String lang) async {
    final all = await MeasuresRepository(_db).all();
    final l = _words(lang);
    final byKey = <String, List<Measure>>{};
    for (final one in all) {
      if (!one.goal && one.key.isNotEmpty) (byKey[one.key] ??= []).add(one);
    }
    final keys = [for (final entry in byKey.entries) if (!entry.key.startsWith('x:') || entry.value.length > 1) entry.key]
      ..sort((a, b) => byKey[b]!.length.compareTo(byKey[a]!.length));
    return [
      for (final key in keys.take(30))
        () {
          final (:rows, :unit) = rowsOf(ChartSpec(kind: kindFor(key), of: key), all);
          return DataForAi(key: key, name: chartName(l, key, rows: rows), unit: chartUnit(l, unit), count: rows.length, last: rows.isEmpty ? '' : '${rows.last.value}');
        }(),
    ];
  }

  /// Заметки по запросам модели тем же поиском, что у строки. Скрытое модель не видит даже
  /// открытым: заметка из папки, которой нет в списке для модели, выбрасывается.
  /// `edited` — время правки каждой: по нему видно, что заметку сменили, пока модель думала.
  Future<({List<FoundNote> notes, Map<String, DateTime> edited})> _find(List<String> queries, {required Map<String, String> folders}) async {
    final now = _clock();
    final ids = <String>{};
    final stems = <String>{};
    Future<void> newest(String where, List<Variable<Object>> variables, int limit) async {
      final rows = await _db
          .customSelect('SELECT id FROM items WHERE deleted_at IS NULL $where ORDER BY created_at DESC, id LIMIT $limit', variables: variables, readsFrom: {_db.items})
          .get();
      ids.addAll([for (final row in rows) row.read<String>('id')]);
    }

    for (final query in queries) {
      if (query == askRecentQuery) {
        await newest("AND coalesce(folder_id, '') NOT IN (SELECT id FROM folders WHERE hidden = 1)", const [], _recentNotes);
      } else if (query.startsWith(askFolderQuery)) {
        final named = query.substring(askFolderQuery.length).trim();
        // модель иногда пишет имя папки вместо id
        final id = folders.containsKey(named) ? named : folders.entries.where((one) => one.value.toLowerCase() == named.toLowerCase()).firstOrNull?.key;
        if (id != null) await newest('AND folder_id = ?', [Variable.withString(id)], _foundLimit);
      } else {
        stems.addAll([for (final word in searchWords(query)) if (!isServiceWord(word)) stemOf(word)]);
        final found = await _items.search(query: parseSearch(query, now), now: now, limit: _perQuery);
        ids.addAll([for (final result in found.results) result.card.id]);
      }
    }
    if (ids.isEmpty) return (notes: const <FoundNote>[], edited: const <String, DateTime>{});
    final byId = {for (final row in await (_db.select(_db.items)..where((t) => t.id.isIn(ids) & t.deletedAt.isNull())).get()) row.id: row};
    final tags = <String, List<String>>{};
    for (final row
        in await _db
            .customSelect(
              'SELECT item_tags.item_id AS id, tags.name AS name FROM item_tags JOIN tags ON tags.id = item_tags.tag_id WHERE item_tags.item_id IN (${List.filled(ids.length, '?').join(',')})',
              variables: [for (final id in ids) Variable.withString(id)],
              readsFrom: {_db.itemTags, _db.tags},
            )
            .get()) {
      (tags[row.read<String>('id')] ??= []).add(row.read<String>('name'));
    }
    final notes = <FoundNote>[];
    final edited = <String, DateTime>{};
    for (final id in ids) {
      final item = byId[id];
      if (item == null) continue;
      if (item.folderId != null && !folders.containsKey(item.folderId)) continue;
      final brief = notes.length >= _textNotes;
      final limit = notes.length < _wideNotes ? _wideText : _shortText;
      final editable = !isDocumentKind(item.kind);
      final shown = brief || !editable ? (text: '', whole: false) : excerptFor(item.body, stems, limit);
      final said = brief ? null : item.transcript;
      edited[id] = item.updatedAt;
      notes.add(
        FoundNote(
          id: id,
          title: item.title,
          text: shown.text,
          whole: shown.whole,
          editable: editable,
          brief: brief,
          transcript: said == null ? null : excerptFor(said, stems, limit).text,
          tags: tags[id] ?? const [],
          reminder: item.reminderAt,
          remindBefore: unpackLeads(item.remindBefore),
          folderName: item.folderId == null ? null : folders[item.folderId],
          createdAt: item.createdAt,
        ),
      );
      if (notes.length == _foundLimit) break;
    }
    return (notes: notes, edited: edited);
  }

  /// Человек согласился на большое удаление: делается всё поручение.
  Future<AskResult> confirm(AskConfirm asked) => _carryOut(asked._request, asked._answer, asked._seen);

  /// Новые заметки — первыми: из удаляемых их и собрали, и сорванная запись ничего не потеряет.
  Future<AskResult> _carryOut(AskRequest request, AskAnswer answer, Map<String, DateTime> seen) async {
    final saved = answer.notes.isEmpty ? const AskDone(ids: [], titles: []) : await _save(request, answer);
    final (:done, :missed, :folderIds) = await _changes.apply(edits: answer.edits, delete: answer.delete, seen: seen, at: _clock(), files: request.files, lang: request.lang);
    if (saved.ids.isEmpty && done.isEmpty) return const AskFailed(AskFailure.missed);
    return AskDone(ids: saved.ids, titles: saved.titles, folderIds: [...saved.folderIds, ...folderIds], changes: done, missed: missed);
  }

  static final _diaryTitle = RegExp(r'дневник|щоденник|diary|journal|log|jurnal|dziennik|tagebuch|diario', caseSensitive: false);
  static final _foodTitle = RegExp(r'питани|харчуван|кбжу|бжу|калори|еда|еды|їж[аі]|food|meal|calor|kalor|alimenta|mânc|żywien|jedzen|ernähr|essen|comida', caseSensitive: false);

  /// Записать съеденное в дневник без ИИ. null — дневник есть, а как в него вписать, не понять:
  /// это дело модели. [anyway] — модели нет: тогда годится и дневник поменьше, и новый.
  Future<AskDone?> eat(List<Eaten> eaten, {String? meal, required String lang, bool anyway = false}) async {
    final l = _words(lang), now = _clock();
    final words = diaryWords(l, now);
    // дневник — заметка, где калории записаны хотя бы за два дня из последних тридцати или
    // которая названа дневником еды; первым — тот, что ведут чаще. Просто «Дневник» бывает
    // личным: без калорий в нём еде там не место
    final days = <String, Set<DateTime>>{};
    for (final one in await MeasuresRepository(_db).all()) {
      if (one.key != 'calories' || one.goal || now.difference(one.at).inDays > 30) continue;
      (days[one.itemId] ??= {}).add(DateTime(one.at.year, one.at.month, one.at.day));
    }
    // только что заведённый дневник калорий ещё не считает, но назван он дневником
    final folders = {for (final folder in await foldersForAi(_db)) folder.id};
    final rows = await (_db.select(_db.items)..where((t) => t.deletedAt.isNull() & (t.id.isIn(days.keys.take(400)) | t.updatedAt.isBiggerThanValue(now.subtract(const Duration(days: 60)))))).get();
    int kept(Item row) => days[row.id]?.length ?? 0;
    final diaries = [
      for (final row in rows)
        if (!isDocumentKind(row.kind) && (row.folderId == null || folders.contains(row.folderId)) && (kept(row) > 1 || (_diaryTitle.hasMatch(row.title) && (kept(row) > 0 || _foodTitle.hasMatch(row.title))))) row,
    ]..sort((a, b) => kept(b) != kept(a) ? kept(b).compareTo(kept(a)) : b.updatedAt.compareTo(a.updatedAt));
    for (final diary in anyway ? diaries : diaries.take(1)) {
      final body = addToDiary(diary.body, title: diary.title, written: diary.createdAt, today: now, eaten: eaten, meal: meal, words: words);
      if (body == null) continue;
      final (:done, missed: _, folderIds: _) = await _changes.apply(edits: [AskEdit(id: diary.id, body: body)], delete: const [], seen: {diary.id: diary.updatedAt}, at: now);
      if (done.isNotEmpty) return AskDone(ids: const [], titles: const [], changes: done);
    }
    if (diaries.isNotEmpty && !anyway) return null;
    return _save(AskRequest(text: '', sourceReason: '', lang: lang), AskAnswer(notes: [AskNote(title: words.title, body: newDiary(eaten, words: words))], search: const [], sources: const []));
  }

  /// «В заметку» у ответа: вопрос, ответ и связи с заметками, откуда он взят.
  Future<AskDone> keepAnswer(AskAnswered answer, {required String sourceReason, required String lang}) => _save(
    AskRequest(text: answer.question, sourceReason: sourceReason, lang: lang),
    AskAnswer(notes: [AskNote(title: '', body: '${answer.question}\n\n${answer.text}')], search: const [], sources: [for (final one in answer.sources.take(20)) one.id]),
  );

  /// «Отменить»: созданное — в корзину, папки модели, где ничего не осталось, — стираются.
  /// Папку, куда человек успел положить своё, не трогаем.
  /// Поправленное и удалённое возвращается как было.
  Future<void> undo(AskDone done) async {
    final now = _clock();
    await _changes.undo(done.changes, now);
    for (final id in done.ids) {
      await _items.softDelete(id, now);
    }
    for (final folderId in done.folderIds) {
      final used = await _db
          .customSelect(
            'SELECT 1 FROM items WHERE folder_id = ? AND deleted_at IS NULL UNION ALL SELECT 1 FROM folders WHERE parent_id = ? AND deleted_at IS NULL LIMIT 1',
            variables: [Variable.withString(folderId), Variable.withString(folderId)],
          )
          .getSingleOrNull();
      if (used == null) await (_db.update(_db.folders)..where((t) => t.id.equals(folderId))).write(FoldersCompanion(deletedAt: Value(now)));
    }
  }

  static String _chartName(String lang, ChartSpec chart) => chartName(_words(lang), chart.of);

  Future<AskDone> _save(AskRequest request, AskAnswer answer) async {
    final chosen = request.chosenFolderId;
    final inputs = <CaptureInput>[];
    final known = {for (final folder in await _db.select(_db.folders).get()) folder.id};
    final created = <String>[];
    for (final note in answer.notes) {
      // папка чипом главнее: новые папки модели тогда не заводятся
      final folderId = chosen != null ? null : note.folderId ?? (note.newFolder == null ? null : await createAiFolder(_db, note.newFolder!.name, note.newFolder!.icon));
      if (folderId != null && !known.contains(folderId) && !created.contains(folderId)) created.add(folderId);
      inputs.add(
        CaptureInput(
          // графики — в начале: их просили увидеть, а слова к ним — под ними
          text: [
            for (final chart in note.charts) chartBlock(chart.copyWith(lang: request.lang, goalAt: chart.goal == null ? null : _clock())),
            if (note.body.isNotEmpty) note.body,
          ].join('\n\n'),
          title: note.title.isNotEmpty ? note.title : (note.charts.isEmpty ? null : _chartName(request.lang, note.charts.first)),
          forcedFolderId: chosen,
          aiFolderId: folderId,
          forcedTagNames: request.chosenTags,
          aiTagNames: note.tagNames,
          forcedReminder: note.reminder,
          remindBefore: note.remindBefore,
          detectReminder: false,
          detectPlace: false,
          byAi: true,
          files: [for (final index in note.attach) await _capture.files.spare(request.files[index])],
        ),
      );
    }
    final ids = await _capture.captureAll(inputs);
    if (answer.sources.isNotEmpty) {
      await _db.batch((batch) {
        for (final id in ids) {
          for (final source in answer.sources) {
            batch.insert(_db.links, LinksCompanion.insert(fromId: id, toId: source, source: LinkSource.ai, reason: Value(request.sourceReason)), mode: InsertMode.insertOrIgnore);
          }
        }
      });
    }
    final saved = await (_db.select(_db.items)..where((t) => t.id.isIn(ids))).get();
    final titles = {for (final item in saved) item.id: item.title};
    return AskDone(ids: ids, titles: [for (final id in ids) titles[id] ?? ''], folderIds: created);
  }
}
