// Живая проверка: настоящая модель читает придуманные фразы с числами для графиков.
// Запуск: AI_KEY=… AI_MODEL=… TMPDIR=~/.cache/flutter-tmp flutter test tool/measures_live_check_test.dart
// Без ключа ничего не делает.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/measures_contract.dart';
import 'package:stowa/services/ai_client.dart';

void main() {
  final key = Platform.environment['AI_KEY'];
  final model = Platform.environment['AI_MODEL'] ?? defaultSortModel;

  // фраза и что из неё должно выйти: «показатель группа число день»; пусто — записи нет
  const expected = {
    'отдал Феде половину за пиццу, вышло 140': ['money cafe 140'],
    'вчера скинулись на такси до дома, с меня 60 лей': ['money transport 60 21'],
    'кальян 200 лей': ['money fun 200'],
    'пицца с людьми, счёт 900, поделили на троих поровну': ['money cafe 300'],
    'взял новую мышку, обошлась в 450 лей, старая сдохла': ['money * 450'],
    'весы утром порадовали, вес уже почти 83,4': ['weight 83.4'],
    'после зала пробежался ещё 25 минут на дорожке': ['workout run 25'],
    'проспал сегодня аж 9 часов, давно так не было': ['sleep 9'],
    'Fedya paid for dinner and I paid him back 180 lei': ['money cafe 180'],
    'на заправке по дороге домой залил почти полный бак, вышло 43 литра': ['fuel 43'],
    'глянул на одометр, там уже 121300 км, время летит': ['mileage 121300'],
    'сосед залил себе 60 литров и уехал': <String>[],
    'до Кишинёва от нас 1200 км, ехать не хочется': <String>[],
    'надо бы купить куртку, видел за 1500 лей': <String>[],
    'Федя отдал за свой телефон 9000 лей': <String>[],
    'чек лежит в папке 12, оплатили в прошлом году': <String>[],
    'кот на весах у врача: вес уже 6 кило, велели худеть': <String>[],
  };

  test('модель читает фразы', () async {
    HttpOverrides.global = null;
    final written = DateTime(2026, 12, 22, 20);
    final lines = [
      for (final text in expected.keys) OpenLine(stamp: lineStamp(text), text: text, at: written, kinds: const {'money'}),
    ];
    // что вообще дойдёт до модели: остальное свой разбор берёт сам или не считает записью
    for (final line in lines) {
      final note = measuresIn(itemId: 'n', title: '', body: line.text, written: written);
      if (note.open.isEmpty) stdout.writeln('до модели не дойдёт: ${line.text}');
    }
    final client = AiClient(http: http.Client(), baseUrl: Platform.environment['AI_URL'] ?? defaultAiBaseUrl, apiKey: key!);
    final started = DateTime.now();
    final content = await client.chat(model: model, messages: buildMeasuresMessages(lines), responseFormat: measuresResponseFormat());
    final read = parseMeasuresAnswer(content, lines, own: const {});
    stdout.writeln('$model · ${DateTime.now().difference(started).inSeconds} с');
    if (read == null) fail('не разобралось: $content');
    var right = 0;
    for (final line in lines) {
      final got = [
        for (final one in read[line.stamp]!.records)
          [one.key, ?one.group, one.value == one.value.roundToDouble() ? one.value.round() : one.value, ?one.day?.day].join(' '),
      ];
      final want = expected[line.text]!;
      final ok = got.length == want.length && [for (final (index, one) in want.indexed) RegExp('^${one.replaceAll('*', r'\w+')}\$').hasMatch(got[index])].every((one) => one);
      if (ok) right++;
      stdout.writeln('${ok ? 'да ' : 'НЕТ'} ${line.text} → $got [${read[line.stamp]!.records.map((one) => '${one.label} ${one.unit ?? ''}').join('; ')}]');
    }
    stdout.writeln('верно $right из ${lines.length}');
  }, skip: key == null ? 'нет AI_KEY' : null, timeout: const Timeout(Duration(minutes: 4)));
}
