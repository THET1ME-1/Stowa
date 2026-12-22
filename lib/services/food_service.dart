import 'dart:io';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../core/fs/paths.dart' as p;
import '../data/db/database.dart';
import '../data/settings_repository.dart';
import '../domain/chart.dart' show withoutCharts;
import '../domain/food.dart';
import '../domain/item_kind.dart' show shownImageTypes;
import 'ai_client.dart';
import 'ai_worker.dart' show writeAiLog;
import 'ask_service.dart' show AskFailure, askFailureFrom, askFailureOf;

/// Прогон, в котором лежит еда с фото: строка `extractor_runs` с ответом в поле `error`, как у
/// прочитанных фраз (`measures_repository.dart`). Она едет синхронизацией как есть, и старая
/// версия приложения просто везёт незнакомый прогон дальше; новый столбец или вид факта её бы
/// уронил.
const _foodReader = 'food_ai';
const _foodVersion = 1;

/// Что считала модель на фото заметки: приходит с разбором нового фото или по просьбе из меню.
class FoodService {
  FoodService(this._db, {required SettingsRepository settings, required http.Client http, required DateTime Function() clock, required Directory filesRoot, required this.image})
    : _settings = settings, // ignore: prefer_initializing_formals
      _http = http, // ignore: prefer_initializing_formals
      _clock = clock, // ignore: prefer_initializing_formals
      _filesRoot = filesRoot; // ignore: prefer_initializing_formals

  final AppDatabase _db;
  final SettingsRepository _settings;
  final http.Client _http;
  final DateTime Function() _clock;
  final Directory _filesRoot;

  /// Фото для модели: JPEG в base64, покрупнее, чем для раскладки, — на этикетке мелкие цифры.
  final Future<String?> Function(String path) image;

  /// Снимков в одном вопросе не больше: остальные у заметки обычно о том же.
  static const _photos = 4;

  /// Еда заметки; null — фото ещё не считали.
  static Stream<List<Food>?> watch(AppDatabase db, String itemId) => (db.select(db.extractorRuns)
        ..where((t) => t.itemId.equals(itemId) & t.extractor.equals(_foodReader)))
      .watchSingleOrNull()
      .map((run) => unpackFood(run?.error));

  static Future<void> keep(AppDatabase db, String itemId, List<Food> food) => db
      .into(db.extractorRuns)
      .insertOnConflictUpdate(ExtractorRunsCompanion.insert(itemId: itemId, extractor: _foodReader, version: _foodVersion, itemStamp: Value('${food.length}'), error: Value(packFood(food))));

  /// Посчитать еду на фото заметки. null — получилось (и когда еды там нет), иначе причина.
  Future<AskFailure?> count(String itemId) async {
    final ai = _settings.ai;
    final item = await (_db.select(_db.items)..where((t) => t.id.equals(itemId) & t.deletedAt.isNull())).getSingleOrNull();
    if (item == null) return AskFailure.missed;
    // скрытое поставщику не уходит, даже открытым
    final hidden = item.folderId != null && await (_db.select(_db.folders)..where((t) => t.id.equals(item.folderId!) & t.hidden.equals(true))).getSingleOrNull() != null;
    if (hidden) return AskFailure.missed;
    final key = await _settings.keyForRequest();
    if (key == null) return askFailureOf(_settings.ai, _clock());

    final rows =
        await (_db.select(_db.attachments)
              ..where((t) => t.itemId.equals(itemId) & t.mime.isIn(shownImageTypes))
              ..orderBy([(t) => OrderingTerm.asc(t.position)])
              ..limit(_photos))
            .get();
    final images = [for (final one in rows) ?await image(p.join(_filesRoot.path, one.path))];
    if (images.isEmpty) return AskFailure.unreadable;
    final messages = buildFoodMessages(images, text: withoutCharts(item.body));
    try {
      final content = await AiClient(http: _http, baseUrl: ai.baseUrl, apiKey: key).chat(model: ai.sortModel, messages: messages, responseFormat: foodResponseFormat(), needsImages: true);
      await writeAiLog(_db, _clock(), itemId, messages, content, null);
      final food = parseFoodAnswer(content);
      if (food == null) return AskFailure.empty;
      await keep(_db, itemId, food);
      return null;
    } on AiFailure catch (failure) {
      await writeAiLog(_db, _clock(), itemId, messages, null, failure.toString());
      if (failure.blind) return AskFailure.blind;
      return askFailureFrom(failure, _settings, _clock());
    }
  }
}
