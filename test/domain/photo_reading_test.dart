import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stowa/core/format/chart_words.dart';
import 'package:stowa/core/format/photo_lines.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/photo_reading.dart';
import 'package:stowa/l10n/app_localizations.dart';

// Любое фото с числами, а не только еда (22.12.2026, хозяин: «сделать универсальнее?»)
void main() {
  final now = DateTime(2026, 12, 22, 9);
  setUpAll(initializeDateFormatting);

  Map<String, Object?> raw(String of, num value, {String name = '', num? low, String? unit, String? group, String? day}) =>
      {'of': of, 'name': name, 'value': value, 'low': low, 'unit': unit, 'group': group, 'day': day};
  PhotoReading parse(List<Object?> records, {List<Object?> food = const []}) => parsePhotoAnswer(jsonEncode({'food': food, 'records': records}), now: now)!;

  test('запись проверяется: своё — с названием, давление — парой, день — не из будущего', () {
    final found = parse([
      raw('weight', 80.4, unit: 'кг'),
      raw('own', 140, name: 'Гемоглобин', unit: 'г/л', day: '2026-11-12'),
      raw('own', 140),
      raw('Гемоглобин', 140, name: 'Гемоглобин'),
      raw('pressure', 120, low: 80),
      raw('pressure', 120),
      raw('water', 500, unit: 'мл'),
      raw('weight', -3),
      raw('steps', 9000, day: '2027-01-02'),
      raw('steps', 9000, day: '1990-01-02'),
      'чушь',
    ]).records;
    expect(
      [for (final one in found) (one.of, one.value, one.unit, one.low, one.day?.month)],
      [
        ('weight', 80.4, 'kg', null, null), ('own', 140.0, 'g/l', null, 11), ('own', 140.0, null, null, null), ('pressure', 120.0, null, 80.0, null), ('water', .5, 'l', null, null), //
        ('steps', 9000.0, null, null, null), ('steps', 9000.0, null, null, null),
      ],
    );
  });

  test('хранится и читается обратно; «не читали» и «ничего нет» — разное', () {
    const food = Food(name: 'Йогурт', kcal: 120, protein: 5, fat: 10, carbs: 4, grams: 350, label: true);
    final reading = PhotoReading(food: const [food], records: parse([raw('own', 5.2, name: 'Глюкоза', unit: 'ммоль/л', day: '2026-11-12'), raw('pressure', 120, low: 80)]).records);
    final back = unpackPhoto(packPhoto(reading))!;
    expect(packPhoto(back), packPhoto(reading));
    expect(back.food.single.label, isTrue);
    expect(unpackPhoto(null), isNull);
    expect(unpackPhoto('сломано'), isNull);
    expect(unpackPhoto(packPhoto(const PhotoReading()))!.isEmpty, isTrue);
    expect(parsePhotoAnswer('{"folder_id":null}', now: now), isNull);
  });

  // строку пишет приложение, а читает потом разбор заметки: не прочтёт — точки на графике не будет
  group('строка читается обратно на семи языках', () {
    for (final locale in L.supportedLocales) {
      test('$locale', () {
        final l = lookupL(locale);
        PhotoLine? line(Map<String, Object?> one) => photoLine(l, parse([one]).records.single, written: now, currency: 'MDL');
        for (final group in moneyGroups) {
          for (final unit in [null, 'MDL', 'RUB', 'UAH', 'USD', 'EUR', 'PLN', 'RON', 'GBP']) {
            final said = line(raw('money', 1240.5, group: group, unit: unit, name: 'Linella'));
            expect(said?.found.single.group, group, reason: '$locale $group $unit: ${chartPart(l, group)}');
            expect(said!.found.single.unit, unit ?? 'MDL', reason: '$locale $group $unit');
          }
        }
        for (final (one, key) in [
          (raw('weight', 80.4, unit: 'kg'), 'weight'), (raw('weight', 185, unit: 'lb'), 'weight'), (raw('sleep', 7.5, unit: 'h'), 'sleep'), (raw('steps', 9120), 'steps'), (raw('water', .5, unit: 'l'), 'water'), //
          (raw('pulse', 64), 'pulse'), (raw('pressure', 120, low: 80), 'pressure'), (raw('income', 3000, unit: 'EUR'), 'income'), (raw('calories', 1900, unit: 'kcal'), 'calories'), (raw('protein', 90, unit: 'g'), 'protein'),
          (raw('mileage', 120500, unit: 'km'), 'mileage'), (raw('fuel', 42.5, unit: 'l'), 'fuel'),
          (raw('fat', 60, unit: 'g'), 'fat'), (raw('carbs', 200, unit: 'g'), 'carbs'),
          for (final group in ['run', 'gym', 'yoga', 'swim', 'bike', 'walk']) ...[(raw('workout', 45, unit: 'min', group: group), 'workout'), (raw('workout', 5.2, unit: 'km', group: group), 'workout')],
        ]) {
          expect(line(one)?.found.first.key, key, reason: '$locale $one');
        }
        for (final unit in ['g/l', 'mmol/l', 'мкмоль/л', 'пг/мл', 'мкМЕ/мл', 'kWh', 'м³', '°C', 'мм рт. ст.', 'Ед/л', '%', 'фл', '10^9/л', '10¹²/l']) {
          final said = line(raw('own', .012, name: 'Hemoglobin A', unit: unit));
          expect((said?.found.single.value, said?.found.single.unit != null), (.012, true), reason: '$locale $unit');
        }
        expect(line(raw('own', 310, name: 'Витамин B12', unit: 'пг/мл'))?.found.single.value, 310);
        expect(line(raw('own', 6.1, name: 'Лейкоциты (WBC)', unit: 'г/л'))?.found.single.value, 6.1);
        expect(line(raw('own', 7, name: 'Настроение'))?.found.single.value, 7);
      });
    }
  });

  test('дата с фото — в строке, день заметки не повторяется', () {
    final l = lookupL(L.supportedLocales.firstWhere((one) => one.languageCode == 'ru'));
    String? text(String? day) => photoLine(l, parse([raw('own', 140, name: 'Гемоглобин', unit: 'г/л', day: day)]).records.single, written: now, currency: 'MDL')?.text;
    expect(text('2026-11-12'), '12.11.2026 Гемоглобин: 140 г/л');
    expect(text('2026-12-22'), 'Гемоглобин: 140 г/л');
    expect(photoLine(l, parse([raw('money', 240.5, group: 'food', name: 'Linella')]).records.single, written: now, currency: 'MDL')!.text, 'Еда: 240,5 лей, Linella');
  });

  test('записанное в заметке второй раз не предлагается; невозможное не показывается', () {
    final l = lookupL(L.supportedLocales.firstWhere((one) => one.languageCode == 'ru'));
    final reading = PhotoReading(records: parse([raw('weight', 80.4, unit: 'кг'), raw('money', 240, group: 'food'), raw('weight', 900, unit: 'кг'), raw('pressure', 120, low: 80)]).records);
    List<String> left(String body) => [
      for (final one in photoLines(l, reading, written: now, currency: 'MDL', already: measuresOf(itemId: 'n', title: '', body: body, written: now))) one.text,
    ];
    expect(left(''), ['Вес: 80,4 кг', 'Еда: 240 лей', 'Давление: 120/80']);
    expect(left('купил продукты 240 лей\nвес 80,4'), ['Давление: 120/80']);
    expect(left(left('').join('\n')), isEmpty);
  });

  test('валюта чека без знака — та, в которой человек пишет траты, иначе страны', () {
    final spent = measuresOf(itemId: 'n', title: '', body: 'такси 120 лей\nкофе 3 евро\nхлеб 12 лей', written: now);
    expect(currencyFor(spent, 'DE'), 'MDL');
    expect(currencyFor(const [], 'DE'), 'EUR');
    expect(currencyFor(const [], 'MD'), 'MDL');
  });
}
