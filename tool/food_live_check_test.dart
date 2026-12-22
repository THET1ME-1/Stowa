// Живая проверка калорий по фото: настоящая модель, оба пути — вместе с разбором и из меню.
// Запуск: AI_KEY=… AI_MODEL=… AI_FILES=/путь/фото.jpg,/путь/второе.jpg TMPDIR=~/.cache/flutter-tmp flutter test tool/food_live_check_test.dart
// AI_URL=https://api.anthropic.com/v1 — другой поставщик, без него OpenRouter.
// Фото — только чужие свободные или придуманные, не из заметок человека. Ключ в вывод не попадает.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stowa/domain/ai_contract.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/ai_client.dart';

void main() {
  final key = Platform.environment['AI_KEY'];
  final url = Platform.environment['AI_URL'] ?? defaultAiBaseUrl;
  final model = Platform.environment['AI_MODEL'] ?? defaultSortModel;
  // язык приложения: AI_LANG=en
  final lang = Platform.environment['AI_LANG'] ?? 'ru';
  final files = (Platform.environment['AI_FILES'] ?? '').split(',').where((one) => one.isNotEmpty).toList();

  void show(String title, Iterable<Food>? food, DateTime started) {
    stdout.writeln('\n=== $title · ${DateTime.now().difference(started).inSeconds} с · ${food == null ? 'НЕ РАЗОБРАНО' : food.length}');
    for (final one in food ?? const <Food>[]) {
      stdout.writeln('  ${one.name} · ${one.served ? 'порция' : 'запас'} ${one.grams?.round() ?? '?'} г · на 100 г: ${one.kcal} ккал, ${one.protein}/${one.fat}/${one.carbs}');
    }
  }

  test('еда на фото', () async {
    final client = AiClient(http: http.Client(), baseUrl: url, apiKey: key!);
    for (final file in files) {
      final image = base64Encode(await File(file).readAsBytes());
      final name = file.split('/').last;
      var started = DateTime.now();
      final context = SortContext(
        item: ItemForAi(id: 'n', kind: ItemKind.image, text: 'Фото', imageBase64Jpeg: image),
        folders: const [],
        tags: const [],
        examples: const [],
        candidates: const [],
        now: DateTime.now(),
        timeZone: 'Europe/Chisinau',
        lang: lang,
      );
      final sorted = await client.chat(model: model, messages: buildSortMessages(context), responseFormat: sortResponseFormat(photo: true));
      final decision = parseSortDecision(sorted, context);
      show('$name, с разбором', decision?.food, started);
      expect(decision?.food, isNotNull);

      started = DateTime.now();
      final answer = await client.chat(model: model, messages: buildFoodMessages([image], text: '', lang: lang), responseFormat: foodResponseFormat(), needsImages: true);
      final food = parseFoodAnswer(answer);
      show('$name, из меню', food, started);
      expect(food, isNotNull);
    }
  }, skip: key == null || files.isEmpty ? 'нет AI_KEY или AI_FILES' : null, timeout: const Timeout(Duration(minutes: 10)));
}
