// Живая проверка чтения фото (еда и числа): настоящая модель, оба пути — вместе с разбором и из меню.
// Запуск: AI_KEY=… AI_MODEL=… AI_FILES=/путь/фото.jpg,/путь/второе.jpg TMPDIR=~/.cache/flutter-tmp flutter test tool/photo_live_check_test.dart
// AI_URL=https://api.anthropic.com/v1 — другой поставщик, без него OpenRouter. AI_LANG=en — язык приложения.
// Фото — только чужие свободные или придуманные, не из заметок человека. Ключ в вывод не попадает.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:stowa/core/format/photo_lines.dart';
import 'package:stowa/domain/ai_contract.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/photo_reading.dart';
import 'package:stowa/l10n/app_localizations.dart';
import 'package:stowa/services/ai_client.dart';

void main() {
  final key = Platform.environment['AI_KEY'];
  final url = Platform.environment['AI_URL'] ?? defaultAiBaseUrl;
  final model = Platform.environment['AI_MODEL'] ?? defaultSortModel;
  final lang = Platform.environment['AI_LANG'] ?? 'ru';
  final files = (Platform.environment['AI_FILES'] ?? '').split(',').where((one) => one.isNotEmpty).toList();

  void show(String title, PhotoReading? read, DateTime started) {
    stdout.writeln('\n=== $title · ${DateTime.now().difference(started).inSeconds} с · ${read == null ? 'НЕ РАЗОБРАНО' : 'еды ${read.food.length}, записей ${read.records.length}'}');
    for (final one in read?.food ?? const []) {
      stdout.writeln('  ${one.name} · ${one.served ? 'порция' : 'запас'}${one.label ? ', с этикетки' : ''} ${one.grams?.round() ?? '?'} г · на 100 г: ${one.kcal} ккал, ${one.protein}/${one.fat}/${one.carbs}');
    }
    final l = lookupL(L.supportedLocales.firstWhere((one) => one.languageCode == lang));
    for (final one in read?.records ?? const <PhotoRecord>[]) {
      final line = photoLine(l, one, written: DateTime.now(), currency: 'MDL');
      stdout.writeln('  ${one.of} «${one.name}» ${one.value}${one.low == null ? '' : '/${one.low}'} ${one.unit ?? '—'} ${one.group ?? ''} ${one.day ?? ''} → ${line?.text ?? 'ГРАФИК НЕ ПРОЧТЁТ'}');
    }
  }

  test('фото', () async {
    await initializeDateFormatting();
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
      show('$name, с разбором', decision?.photo, started);
      expect(decision?.photo, isNotNull);

      started = DateTime.now();
      final answer = await client.chat(model: model, messages: buildPhotoMessages([image], text: '', lang: lang), responseFormat: photoResponseFormat(), needsImages: true, long: true);
      final read = parsePhotoAnswer(answer, now: DateTime.now());
      show('$name, из меню', read, started);
      expect(read, isNotNull);
    }
  }, skip: key == null || files.isEmpty ? 'нет AI_KEY или AI_FILES' : null, timeout: const Timeout(Duration(minutes: 10)));
}
