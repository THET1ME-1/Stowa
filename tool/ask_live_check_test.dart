// Живая проверка «Попросить ИИ»: настоящая модель правит и удаляет придуманные заметки.
// Запуск: AI_KEY=… AI_MODEL=… TMPDIR=~/.cache/flutter-tmp flutter test tool/ask_live_check_test.dart
// AI_URL=https://api.anthropic.com/v1 — другой поставщик, без него OpenRouter.
// AI_FILE=/путь/к/файлу — приложить его к поручению (файл — только придуманный).
// AI_NOTE=/путь/к/заметке.md — ещё одна заметка в базе (тоже придуманная).
// Без ключа ничего не делает. Настоящих заметок не трогает: база в памяти.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdfrx/pdfrx.dart' show Pdfrx;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/data/repositories/measures_repository.dart';
import 'package:stowa/data/repositories/tags_repository.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/ask_files.dart';
import 'package:stowa/services/ask_service.dart';
import 'package:stowa/services/capture_service.dart';

/// Печатает ответ модели: по нему видно, что она поняла не так. Ключ в вывод не попадает.
class _Loud extends http.BaseClient {
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await http.Response.fromStream(await _inner.send(request));
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
      final said = switch (body) {
        {'choices': [{'message': {'content': final Object text}}, ...]} => text,
        // у Anthropic ответ блоками, у отказа — error
        {'content': final Object blocks} => blocks,
        _ => 'ответ ${response.statusCode} ${body['error']}',
      };
      // ignore: avoid_print
      print('  модель: $said');
    } on Object {
      // ignore: avoid_print
      print('  ответ ${response.statusCode}');
    }
    return http.StreamedResponse(Stream.value(response.bodyBytes), response.statusCode, headers: response.headers, request: request);
  }
}

void main() {
  // одно поручение вместо всего списка: AI_ASK='Сократи заметку про ремонт'
  final only = Platform.environment['AI_ASK'];
  final key = Platform.environment['AI_KEY'];
  final url = Platform.environment['AI_URL'];
  final model = Platform.environment['AI_MODEL'];
  final attached = Platform.environment['AI_FILE'];
  final extra = Platform.environment['AI_NOTE'];

  test('модель правит, раскладывает и удаляет заметки', () async {
    HttpOverrides.global = null;
    Pdfrx.cacheDirectoryPath ??= Directory.systemTemp.createTempSync('stowa_pdfrx').path;
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'ai_sort_model': ?model});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey(key!);
    if (url != null) await settings.setBaseUrl(url);
    await settings.saveConsent(url == null ? 'openrouter.ai' : Uri.parse(url).host);

    await initializeDateFormatting();
    // несколько поручений разом — через «|»
    for (final request in only != null ? only.split('|') : const [
      'Отметь молоко и хлеб купленными и добавь в список сыр',
      'Удали старые черновики',
      'Переложи рецепт борща в папку Еда и напомни о нём завтра в 18',
      'Замени в заметке про отпуск Барселону на Лиссабон',
      'Сократи заметку про ремонт до двух пунктов',
    ]) {
      final db = AppDatabase.memory();
      final home = await Directory.systemTemp.createTemp('stowa_ask_live');
      final now = DateTime.now();
      await db.into(db.folders).insert(FoldersCompanion.insert(id: 'food', name: 'Еда', icon: 'restaurant', shape: 'pill'));
      Future<void> add(String id, String title, [String? body]) => db
          .into(db.items)
          .insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(body ?? title), createdAt: now.subtract(const Duration(days: 2)), updatedAt: now));
      await add('list', 'Покупки', '- [ ] молоко\n- [ ] хлеб\n- [ ] яйца');
      await add('d1', 'Черновик письма хозяйке');
      await add('d2', 'Черновик поста про велосипед');
      await add('borsch', 'Рецепт борща', 'Рецепт борща\nСвёкла, капуста, картошка. Варить час.');
      await add('trip', 'Отпуск в мае', 'Отпуск в мае\nЕдем в Барселону на неделю. В Барселоне посмотреть парк.');
      await add('fix', 'Ремонт', 'Нужно купить плитку в ванную, затирку и клей. Потом позвонить мастеру и договориться на март. Ещё выбрать краску для коридора, лучше светлую.');
      // AI_RECORDS=1 — придуманные записи числами за два месяца: для вопросов
      if (Platform.environment['AI_RECORDS'] != null) {
        for (var day = 0; day < 60; day++) {
          final at = now.subtract(Duration(days: day));
          final text = ['вес ${(80 + day * .05).toStringAsFixed(1)}', 'спал ${6 + day % 3} часов', if (day % 3 == 0) 'такси ${80 + day} лей', if (day % 7 == 0) 'бег ${4 + day % 4} км', if (day % 2 == 0) 'кофе 45 лей'].join('\n');
          await db.into(db.items).insert(ItemsCompanion.insert(id: 'day$day', kind: ItemKind.note, title: 'День ${at.day}.${at.month}', body: Value(text), createdAt: at, updatedAt: at));
        }
        await add('oil', 'Поменял масло', 'Поменял масло\nПробег 84500 км, залил 5W-30, фильтр тоже новый.');
        await add('doctor', 'Врач про спину', 'Врач про спину\nПлавать два раза в неделю, не поднимать больше 10 кг, приём через месяц.');
      }
      // первая строка файла — заголовок заметки
      if (extra != null) {
        final text = await File(extra).readAsString();
        await add('extra', text.split('\n').first, text.split('\n').skip(1).join('\n').trim());
      }
      if (attached != null) await add('chart', 'График веса', chartBlock(const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg')));
      final service = AskService(
        db,
        settings: settings,
        http: _Loud(),
        clock: DateTime.now,
        timeZone: 'Europe/Chisinau',
        capture: CaptureService(db, tags: TagsRepository(db), filesRoot: home),
        items: ItemsRepository(db),
        // сжимает фото плагин телефона, здесь его нет: картинка уходит как есть
        files: AskFileReader(image: (path) async => base64Encode(await File(path).readAsBytes())),
      );
      final started = DateTime.now();
      final result = await service.run(AskRequest(text: request, sourceReason: 'Источник', lang: 'ru', files: [
        if (attached != null) PickedFile(path: attached, mime: attached.endsWith('.pdf') ? 'application/pdf' : attached.endsWith('.jpg') ? 'image/jpeg' : 'text/plain', size: await File(attached).length()),
      ]));
      // ignore: avoid_print
      print('\n=== $request · ${DateTime.now().difference(started).inSeconds} с · ${result.runtimeType}${result is AskFailed ? ' ${result.reason} ${result.detail ?? ''}' : ''}');
      if (result is AskAnswered) {
        // ignore: avoid_print
        print('ОТВЕТ: ${result.text}\n  источники: ${[for (final one in result.sources.take(8)) one.title]}${result.grounded ? '' : ' · ЧИСЛА НЕ ИЗ ЗАМЕТОК'}');
      }
      if (result is AskDone) {
        for (final change in result.changes) {
          // ignore: avoid_print
          print('${change.deleted ? 'УДАЛЕНО' : 'ИЗМЕНЕНО'} ${change.title}${change.folderTo == null ? '' : ' → ${change.folderTo}'}${change.reminderTo == null ? '' : ' · ${change.reminderTo}'}\n${change.after}');
        }
        // ignore: avoid_print
        print('новых: ${result.titles}, не подошло: ${result.missed}');
        // ignore: avoid_print
        if (attached != null) print('на графике: ${[for (final one in await MeasuresRepository(db).all()) if (one.key == 'weight') '${one.at.day}.${one.at.month} ${one.value}']}');
      }
      await db.close();
      await home.delete(recursive: true);
    }
  }, skip: key == null ? 'нет AI_KEY' : null, timeout: const Timeout(Duration(minutes: 12)));
}
