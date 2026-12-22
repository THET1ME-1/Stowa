import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/measures_contract.dart';

// Строки с числами, которые свой разбор не понял, читает модель (22.12.2026, хозяин:
// «отдал Феде половину за пиццу, вышло 140» в график пока не попадает)
void main() {
  final written = DateTime(2026, 12, 22, 9, 30);
  NoteMeasures note(String text, {Map<String, LineReading> read = const {}, Set<String> own = const {}, String title = ''}) =>
      measuresIn(itemId: 'n', title: title, body: text, written: written, read: read, own: own);
  List<String> open(String text, {Set<String> own = const {}}) => [for (final one in note(text, own: own).open) one.text];
  String short(Measure one) => [one.key, ?one.group, one.value, ?one.unit, one.label].join(' ');

  group('что спросить у модели', () {
    test('фраза с числом и словом о деньгах, весе или тренировке', () {
      expect(open('отдал Феде половину за пиццу, вышло 140'), ['отдал Феде половину за пиццу, вышло 140']);
      expect(open('весы сегодня показали страшное, вес уже почти под 91 подбирается'), hasLength(1));
      for (final text in [
        'Fedya and I split the pizza, my part cost 140',
        'скинулися з Федею на піцу, вийшло 140',
        'am împărțit pizza cu Fedea, a costat 140',
        'zapłaciliśmy z Fedią za pizzę, wyszło 140',
        'die Pizza mit Fedja geteilt, hat 140 gekostet',
        'pagamos la pizza a medias con Fedia, salió 140',
      ]) {
        expect(open(text), [text], reason: text);
      }
    });

    test('сон, бег и вес узнаются и по другим словам', () {
      for (final (text, kind) in [
        ('проспал сегодня аж 9 часов, давно так не было', 'sleep'),
        ('покатался по набережной ещё минут 25', 'workout'),
        ('похудел за осень до 82', 'weight'),
        ('lost some fat, down to 82', 'weight'),
      ]) {
        expect(note(text).open.map((one) => one.kinds.contains(kind)), [true], reason: text);
      }
    });

    test('понятное своему разбору, планы, время, даты и телефоны не уходят', () {
      for (final text in [
        'такси 120',
        'вес 84,1',
        'купил кроссовки за 1500 лей',
        '- [ ] отдать Феде за пиццу, вышло 140',
        'ужин с Федей в 19:30',
        'оплатили, чек от 12.10.2026',
        'врач, телефон +373 69 123 456',
        'купить бумагу A4',
        'в комнате 12 стульев',
        '```\nотдал Феде за пиццу, вышло 140\n```',
      ]) {
        expect(open(text), isEmpty, reason: text);
      }
    });

    test('трата с валютой без группы спрашивается, своё — только когда по нему есть график', () {
      expect(note('кальян 200 лей').open.single.label, 'кальян');
      expect(open('настроение с утра было где-то на 7 из 10'), isEmpty);
      expect(open('настроение с утра было где-то на 7 из 10', own: {ownKey('Настроение')}), hasLength(1));
    });

    test('длинный абзац и расшифровка идут по предложениям, а не целиком', () {
      final long = 'Сегодня встретились с Федей и долго гуляли по городу, говорили о работе и о планах на зиму. Потом зашли поесть, отдал за пиццу 140. '
          'Домой вернулся поздно и сразу лёг, потому что завтра рано вставать и ехать к родителям.';
      expect(open(long), ['Потом зашли поесть, отдал за пиццу 140.']);
    });

    test('дата строки едет вместе с ней', () {
      expect(note('12.10 отдал Феде за пиццу, вышло 140').open.single.at, DateTime(2026, 10, 12));
    });
  });

  group('прочитанное моделью', () {
    Map<String, LineReading> read(String line, List<ReadMeasure> records) => {lineStamp(line): LineReading(records)};

    test('ложится точкой с датой строки', () {
      const line = 'отдал Феде половину за пиццу, вышло 140';
      final found = note(line, read: read(line, const [ReadMeasure(key: 'money', value: 140, group: 'cafe', label: 'пицца')]));
      expect(found.found.map(short), ['money cafe 140.0 пицца']);
      expect(found.found.single.at, written);
      expect(found.open, isEmpty);
    });

    test('уже найденное своим разбором не задваивается', () {
      const line = 'такси 120, отдал Феде половину за пиццу, вышло 140';
      final found = note(
        line,
        read: read(line, const [
          ReadMeasure(key: 'money', value: 120, group: 'transport', label: 'такси'),
          ReadMeasure(key: 'money', value: 140, group: 'cafe', label: 'пицца'),
        ]),
      );
      expect(found.found.map(short), ['money transport 120.0 такси', 'money cafe 140.0 пицца']);
    });

    test('незнакомая трата получает группу и учит ей другие заметки', () {
      const line = 'кальян 200 лей';
      final found = note(line, read: read(line, const [ReadMeasure(key: 'money', value: 200, unit: 'MDL', group: 'fun', label: 'кальян')]));
      expect(found.found.map(short), ['money fun 200.0 MDL кальян']);
      expect(found.groups, {ownKey('кальян'): 'fun'});
      expect(withGroups(note('Кальян 350 лей').found, found.groups).map(short), ['money fun 350.0 MDL Кальян']);
    });

    test('имя человека или «вчера» группе не учит', () {
      const line = 'вчера отдал Феде 200 лей';
      final found = note(line, read: read(line, const [ReadMeasure(key: 'money', value: 200, unit: 'MDL', group: 'cafe', label: 'пицца')]));
      expect(found.found.single.group, 'cafe');
      expect(found.groups, isEmpty);
    });

    test('заголовок с той же фразой второй точки не даёт', () {
      const line = 'отдал Феде половину за пиццу, вышло 140';
      final found = note(line, title: line, read: read(line, const [ReadMeasure(key: 'money', value: 140, group: 'cafe', label: 'пицца')]));
      expect(found.found, hasLength(1));
    });

    test('пусто — строка прочитана и больше не спрашивается', () {
      const line = 'отдал бы и 140, но пицца закончилась';
      expect(note(line).open, hasLength(1));
      expect(note(line, read: read(line, const [])).open, isEmpty);
    });

    test('чужая трата и цена в магазине уходят с графика, короткая запись остаётся', () {
      for (final line in ['Федя отдал за свой телефон 9000 лей', 'надо бы купить что-нибудь, видел за 1500 лей']) {
        expect(note(line).found, hasLength(1), reason: line);
        expect(note(line, read: read(line, const [])).found, isEmpty, reason: line);
      }
      const line = 'заплатил штраф 500 лей';
      expect(note(line, read: read(line, const [])).found.map(short), ['money other 500.0 MDL штраф']);
    });

    test('другой день остаётся за моделью', () {
      const line = 'вчера отдал половину за пиццу, вышло 140';
      expect(note(line, read: read(line, [ReadMeasure(key: 'money', value: 140, day: DateTime(2026, 12, 21))])).found.single.at, DateTime(2026, 12, 21));
    });

    test('в базу и обратно', () {
      final records = {'ab': LineReading([ReadMeasure(key: 'money', value: 140, unit: 'MDL', group: 'cafe', label: 'пицца', day: DateTime(2026, 12, 21))]), 'cd': LineReading.silent, 'ef': const LineReading([])};
      expect(packReading(unpackReading(packReading(records))), packReading(records));
      expect(unpackReading(packReading(records)).map((stamp, one) => MapEntry(stamp, one.answered)), {'ab': true, 'cd': false, 'ef': true});
      expect(unpackReading('SocketException: нет сети'), isEmpty);
      expect(unpackReading(null), isEmpty);
    });
  });

  group('ответ модели', () {
    OpenLine line(String text) => OpenLine(stamp: lineStamp(text), text: text, at: written, kinds: const {'money'});
    List<ReadMeasure>? parse(String text, List<Map<String, Object?>> records) =>
        parseMeasuresAnswer(jsonEncode({'lines': [{'n': 1, 'records': records}]}), [line(text)], own: {ownKey('Настроение'): 'Настроение'})?[lineStamp(text)]?.records;
    Map<String, Object?> rec(String of, num value, {String? unit, String? group, String? label, bool goal = false, String? day}) =>
        {'of': of, 'value': value, 'unit': unit, 'group': group, 'label': label, 'goal': goal, 'day': day};

    test('число должно стоять в строке, валюта тоже', () {
      expect(parse('отдал за пиццу, вышло 140', [rec('money', 140, unit: 'MDL', group: 'cafe', label: 'пицца')])!.single.unit, isNull);
      expect(parse('отдал за пиццу, вышло 140 лей', [rec('money', 140, unit: 'лей', group: 'cafe')])!.single.unit, 'MDL');
      expect(parse('отдал за пиццу, вышло 140', [rec('money', 139)]), isEmpty);
      expect(parse('вышло 2 тыс за ремонт', [rec('money', 2000, group: 'home')])!.single.value, 2000);
      expect(parse('вышло 2к за ремонт', [rec('money', 2000, group: 'home')])!.single.value, 2000);
    });

    test('доля от счёта и цена за несколько — из чисел строки', () {
      expect(parse('счёт 900, скинулись на троих', [rec('money', 300, group: 'cafe')])!.single.value, 300);
      expect(parse('взял 2 кофе по 45', [rec('money', 90, group: 'cafe')])!.single.value, 90);
    });

    test('единицы приводятся, невозможное отбрасывается', () {
      expect(parse('проспал 7 часов 30 минут', [rec('sleep', 450, unit: 'min')])!.single.value, 7.5);
      expect(parse('бегал почти час, 50 минут', [rec('workout', 50, unit: 'min', group: 'run')])!.single.group, 'run');
      expect(parse('вес посылки оказался 2', [rec('weight', 2)]), isEmpty);
      expect(parse('отдал 140', [rec('money', 140, group: 'пицца')])!.single.group, 'other');
      expect(parse('отдал 140', [rec('карма', 140)]), isEmpty);
      expect(parse('настроение где-то на 7', [rec('Настроение', 7)])!.single.key, ownKey('Настроение'));
    });

    test('день — только прошлый и не старше года', () {
      expect(parse('вчера отдал 140', [rec('money', 140, day: '2026-12-21')])!.single.day, DateTime(2026, 12, 21));
      expect(parse('вчера отдал 140', [rec('money', 140, day: '2026-12-25')])!.single.day, isNull);
      expect(parse('вчера отдал 140', [rec('money', 140, day: '2020-01-01')])!.single.day, isNull);
    });

    test('строка без ответа считается прочитанной, мусор вместо ответа — нет', () {
      expect(parseMeasuresAnswer('{"lines":[]}', [line('отдал 140')], own: const {}), {lineStamp('отдал 140'): LineReading.silent});
      // об одной строке два ответа: отброшенная запись остаётся неответом и после пустого
      const wrong = {'of': 'money', 'value': 999, 'unit': null, 'group': 'cafe', 'label': 'пицца', 'goal': false, 'day': null};
      for (final (answers, answered) in [
        ([<Object?>[]], true),
        ([[wrong]], false),
        ([[wrong], <Object?>[]], false),
        ([<Object?>[], [wrong]], false),
      ]) {
        final text = jsonEncode({'lines': [for (final records in answers) {'n': 1, 'records': records}]});
        expect(parseMeasuresAnswer(text, [line('отдал 140')], own: const {})![lineStamp('отдал 140')]!.answered, answered, reason: text);
      }
      expect(parseMeasuresAnswer('не знаю', [line('отдал 140')], own: const {}), isNull);
      expect(parseMeasuresAnswer('{"notes":[]}', [line('отдал 140')], own: const {}), isNull);
    });

    test('в запросе — строки с номером и днём, группы и свои названия', () {
      final text = jsonEncode(buildMeasuresMessages([line('отдал Феде 140')], own: {'x:настроени': 'Настроение'}));
      expect(text, contains('1 · 2026-12-22 · отдал Феде 140'));
      expect(text, contains('Настроение'));
      for (final group in moneyGroups) {
        expect(text, contains(group));
      }
    });
  });
}
