import 'dart:async';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../core/format/chart_words.dart';
import '../data/repositories/measures_repository.dart';
import '../domain/chart.dart';
import '../domain/measures.dart' show Measure;
import '../l10n/app_localizations.dart';
import '../data/db/database.dart';
import '../data/repositories/items_repository.dart';
import '../data/settings_repository.dart';
import '../domain/ask_contract.dart';
import '../domain/models.dart';
import '../domain/search_query.dart';
import 'ai_client.dart';
import 'ai_worker.dart' show createAiFolder, foldersForAi, tagsForAi, writeAiLog;
import 'capture_service.dart';

/// Почему поручение не выполнилось. Строка показывает причину и возвращает текст.
enum AskFailure { off, network, auth, payment, rateLimit, timeout, server, empty, nothingFound }

/// Что строка просит сделать.
class AskRequest {
  const AskRequest({required this.text, required this.sourceReason, this.chosenFolderId, this.chosenTags = const [], this.lang = 'en'});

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
  const AskDone({required this.ids, required this.titles, this.folderIds = const []});

  final List<String> ids;
  final List<String> titles;

  /// Папки, которые завела модель под это поручение: «Отменить» стирает их, если они пусты.
  final List<String> folderIds;
}

class AskFailed extends AskResult {
  const AskFailed(this.reason, {this.detail});

  final AskFailure reason;

  /// У «не нашёл» — что искали.
  final String? detail;
}

class AskCancelled extends AskResult {
  const AskCancelled();
}

/// Поручение не выполнилось, а строки, что его дала, уже нет (ушли из папки, пока модель
/// думала): следующая строка забирает его себе, чтобы набранное не пропало молча.
class AskLeftover {
  AskRequest? _request;

  void keep(AskRequest request) => _request = request;

  AskRequest? take() {
    final taken = _request;
    _request = null;
    return taken;
  }
}

/// Сколько заметок уходит модели по одному запросу поиска и всего.
const _perQuery = 12;
const _foundLimit = 30;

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
  }) : _settings = settings, // ignore: prefer_initializing_formals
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
    if (!ai.active) return null;
    if (ai.retryAt != null && ai.retryAt!.isAfter(_clock())) return null;
    final key = await _settings.readKey();
    if (key == null) return null;
    return AiClient(http: _http, baseUrl: ai.baseUrl, apiKey: key);
  }

  AskFailure _offReason() {
    final ai = _settings.ai;
    if (ai.hasKey && ai.enabled && ai.consented && ai.paused) return ai.pauseReason == AiFailureKind.payment.name ? AskFailure.payment : AskFailure.auth;
    if (ai.retryAt != null && ai.retryAt!.isAfter(_clock())) return AskFailure.rateLimit;
    return AskFailure.off;
  }

  Future<AskResult> _run(AskRequest request, bool Function() cancelled) async {
    final client = await _client();
    if (client == null) return AskFailed(_offReason());
    final model = _settings.ai.sortModel;
    final folders = await foldersForAi(_db);
    final tags = await tagsForAi(_db);
    final data = await _data(request.lang);
    AskContext context({List<FoundNote>? found}) => AskContext(data: data, request: request.text, folders: folders, tags: tags, now: _clock(), timeZone: _timeZone, found: found);

    try {
      var asked = context();
      var answer = await _ask(client, model, asked);
      if (answer == null) return const AskFailed(AskFailure.empty);
      if (answer.notes.isEmpty && answer.search.isNotEmpty) {
        final found = await _find(answer.search, folders: {for (final folder in folders) folder.id: folder.name});
        if (found.isEmpty) return AskFailed(AskFailure.nothingFound, detail: answer.search.first);
        if (cancelled()) return const AskCancelled();
        asked = context(found: found);
        answer = await _ask(client, model, asked);
        if (answer == null) return const AskFailed(AskFailure.empty);
      }
      if (answer.notes.isEmpty) return const AskFailed(AskFailure.empty);
      if (cancelled()) return const AskCancelled();
      return await _save(request, answer);
    } on AiFailure catch (failure) {
      switch (failure.kind) {
        case AiFailureKind.auth || AiFailureKind.payment:
          await _settings.pause(failure.kind.name);
        case AiFailureKind.rateLimit:
          await _settings.retryAfter(_clock().add(failure.retryAfter ?? const Duration(minutes: 1)));
        case AiFailureKind.network || AiFailureKind.timeout || AiFailureKind.server || AiFailureKind.badResponse:
          break;
      }
      return AskFailed(switch (failure.kind) {
        AiFailureKind.auth => AskFailure.auth,
        AiFailureKind.payment => AskFailure.payment,
        AiFailureKind.rateLimit => AskFailure.rateLimit,
        AiFailureKind.network => AskFailure.network,
        AiFailureKind.timeout => AskFailure.timeout,
        AiFailureKind.server => AskFailure.server,
        AiFailureKind.badResponse => AskFailure.empty,
      });
    }
  }

  Future<AskAnswer?> _ask(AiClient client, String model, AskContext context) async {
    final messages = buildAskMessages(context);
    String? content;
    try {
      content = await client.chat(model: model, messages: messages, responseFormat: askResponseFormat());
      await writeAiLog(_db, _clock(), null, messages, content, null);
    } on AiFailure catch (failure) {
      await writeAiLog(_db, _clock(), null, messages, null, '${failure.kind.name}: ${failure.message}');
      rethrow;
    }
    return parseAskAnswer(content, context, isIcon: isIcon);
  }

  /// Что записано числами: модель выбирает, по чему строить график. Своё, записанное один
  /// раз («встреча: 15»), ещё не ряд.
  Future<List<DataForAi>> _data(String lang) async {
    final all = await MeasuresRepository(_db).all();
    final l = lookupL(L.supportedLocales.where((one) => one.languageCode == lang).firstOrNull ?? const Locale('en'));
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
  Future<List<FoundNote>> _find(List<String> queries, {required Map<String, String> folders}) async {
    final now = _clock();
    final ids = <String>[];
    for (final query in queries) {
      final found = await _items.search(query: parseSearch(query, now), now: now, limit: _perQuery);
      for (final result in found.results) {
        if (!ids.contains(result.card.id)) ids.add(result.card.id);
      }
    }
    if (ids.isEmpty) return const [];
    final rows = await _db
        .customSelect(
          'SELECT id, title, body, transcript, folder_id, created_at FROM items WHERE deleted_at IS NULL AND id IN (${List.filled(ids.length, '?').join(',')})',
          variables: [for (final id in ids) Variable.withString(id)],
          readsFrom: {_db.items},
        )
        .get();
    final byId = {for (final row in rows) row.read<String>('id'): row};
    final notes = <FoundNote>[];
    for (final id in ids) {
      final row = byId[id];
      if (row == null) continue;
      final folderId = row.readNullable<String>('folder_id');
      if (folderId != null && !folders.containsKey(folderId)) continue;
      notes.add(
        FoundNote(
          id: id,
          title: row.read<String>('title'),
          text: [withoutCharts(row.read<String>('body')), ?row.readNullable<String>('transcript')].join('\n'),
          folderName: folderId == null ? null : folders[folderId],
          createdAt: row.read<DateTime>('created_at'),
        ),
      );
      if (notes.length == _foundLimit) break;
    }
    return notes;
  }

  /// «Отменить»: созданное — в корзину, папки модели, где ничего не осталось, — стираются.
  /// Папку, куда человек успел положить своё, не трогаем.
  Future<void> undo(AskDone done) async {
    final now = _clock();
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

  static String _chartName(String lang, ChartSpec chart) => chartName(lookupL(L.supportedLocales.where((one) => one.languageCode == lang).firstOrNull ?? const Locale('en')), chart.of);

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
          detectReminder: false,
          detectPlace: false,
          byAi: true,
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
