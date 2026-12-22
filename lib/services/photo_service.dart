import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../core/fs/paths.dart' as p;
import '../data/db/database.dart';
import '../data/settings_repository.dart';
import '../domain/chart.dart' show withoutCharts;
import '../domain/item_kind.dart' show shownImageTypes;
import '../domain/photo_reading.dart';
import '../l10n/app_language.dart';
import 'ai_client.dart';
import 'ai_worker.dart' show writeAiLog;
import 'ask_service.dart' show AskFailure, askFailureFrom, askFailureOf;

/// Прогон, в котором лежит прочитанное с фото: строка `extractor_runs` с ответом в поле
/// `error`, как у прочитанных фраз (`measures_repository.dart`). Она едет синхронизацией как
/// есть, и старая версия приложения просто везёт незнакомый прогон дальше; новый столбец или
/// вид факта её бы уронил.
const photoReader = 'photo_ai';
const _photoVersion = 1;

/// Код языка приложения; не выбран — язык устройства. Очередь работает и в фоне, без экрана.
String languageForAi(SettingsRepository settings) => (settings.language ?? AppLanguage.resolve(PlatformDispatcher.instance.locales)).code;

/// Заметка на месте и не спрятана: у скрытого прочитанное с фото не показывается и поставщику
/// не уходит, а «Я это съел» отправило бы названия продуктов.
const _plain = 'items.deleted_at IS NULL AND (items.folder_id IS NULL OR items.folder_id NOT IN (SELECT id FROM folders WHERE hidden = 1))';

/// Что модель увидела на фото заметки: приходит с разбором нового фото или по просьбе из меню.
class PhotoService {
  PhotoService(this._db, {required SettingsRepository settings, required http.Client http, required DateTime Function() clock, required Directory filesRoot, required this.image})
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

  /// Прочитанное; null — фото не читали, прочитанное фото убрали или заметку спрятали.
  static Stream<PhotoReading?> watch(AppDatabase db, String itemId) => db
      .customSelect(
        'SELECT runs.error AS said, runs.item_stamp AS seen, '
        '(SELECT group_concat(size) FROM attachments WHERE item_id = items.id) AS sizes FROM items '
        'JOIN extractor_runs runs ON runs.item_id = items.id AND runs.extractor = ? WHERE items.id = ? AND $_plain',
        variables: [Variable.withString(photoReader), Variable.withString(itemId)],
        readsFrom: {db.items, db.folders, db.attachments, db.extractorRuns},
      )
      .watchSingleOrNull()
      .map((row) {
        if (row == null) return null;
        final sizes = (row.readNullable<String>('sizes') ?? '').split(',').toSet();
        final seen = (row.readNullable<String>('seen') ?? '').split(',');
        return sizes.containsAll(seen) ? unpackPhoto(row.readNullable<String>('said')) : null;
      });

  /// Запомнить прочитанное с первых [photos] фото. Заметку стёрли или спрятали, пока модель
  /// думала, — не пишется. Фото узнаются по размеру файла: номер вложения у каждого устройства
  /// свой, а строка едет синхронизацией.
  static Future<void> keep(AppDatabase db, String itemId, PhotoReading reading, {int photos = 1}) => db.transaction(() async {
    final there = await db.customSelect('SELECT 1 FROM items WHERE items.id = ? AND $_plain', variables: [Variable.withString(itemId)]).getSingleOrNull();
    if (there == null) return;
    final seen = [for (final one in await _photosOf(db, itemId, photos)) '${one.size}'].join(',');
    await db
        .into(db.extractorRuns)
        .insertOnConflictUpdate(ExtractorRunsCompanion.insert(itemId: itemId, extractor: photoReader, version: _photoVersion, itemStamp: Value(seen), error: Value(packPhoto(reading))));
  });

  static Future<List<Attachment>> _photosOf(AppDatabase db, String itemId, int limit) =>
      (db.select(db.attachments)
            ..where((t) => t.itemId.equals(itemId) & t.mime.isIn(shownImageTypes))
            ..orderBy([(t) => OrderingTerm.asc(t.position)])
            ..limit(limit))
          .get();

  /// Прочитать фото заметки. Причина — если не вышло; ничего на фото нет — пустое прочитанное.
  Future<({PhotoReading? reading, AskFailure? failure})> read(String itemId) async {
    ({PhotoReading? reading, AskFailure? failure}) failed(AskFailure why) => (reading: null, failure: why);
    final ai = _settings.ai;
    // скрытое поставщику не уходит, даже открытым
    final item = await _db.customSelect('SELECT items.body AS body FROM items WHERE items.id = ? AND $_plain', variables: [Variable.withString(itemId)]).getSingleOrNull();
    if (item == null) return failed(AskFailure.missed);
    final waiting = ai.retryAt != null && ai.retryAt!.isAfter(_clock());
    final key = waiting ? null : await _settings.keyForRequest();
    if (key == null) return failed(askFailureOf(_settings.ai, _clock()));

    final rows = await _photosOf(_db, itemId, _photos);
    final images = [for (final one in rows) ?await image(p.join(_filesRoot.path, one.path))];
    if (images.isEmpty) return failed(AskFailure.unreadable);
    final messages = buildPhotoMessages(images, text: withoutCharts(item.read<String>('body')), lang: languageForAi(_settings));
    try {
      final content = await AiClient(http: _http, baseUrl: ai.baseUrl, apiKey: key).chat(model: ai.sortModel, messages: messages, responseFormat: photoResponseFormat(), needsImages: true, long: true);
      await writeAiLog(_db, _clock(), itemId, messages, content, null);
      final reading = parsePhotoAnswer(content, now: _clock());
      if (reading == null) return failed(AskFailure.empty);
      await keep(_db, itemId, reading, photos: _photos);
      return (reading: reading, failure: null);
    } on AiFailure catch (failure) {
      await writeAiLog(_db, _clock(), itemId, messages, null, failure.toString());
      if (failure.blind) return failed(AskFailure.blind);
      return failed(await askFailureFrom(failure, _settings, _clock()));
    }
  }
}
