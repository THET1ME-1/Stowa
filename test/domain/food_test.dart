import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/ai_contract.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/models.dart';

// Калории по фото (22.12.2026, идея хозяина: «сделать показ калорий на фото, если на загруженном
// фото есть продукты»)
void main() {
  Map<String, Object?> yogurt([Map<String, Object?> more = const {}]) => {'name': 'Йогурт греческий', 'served': false, 'grams': 350, 'kcal': 120, 'protein': 5, 'fat': 10, 'carbs': 4, ...more};

  test('ответ проверяется: невозможное и безымянное отбрасывается, вес бывает неизвестен', () {
    final found = parseFood([
      yogurt(),
      yogurt({'name': 'Чай', 'grams': null, 'served': true}),
      yogurt({'name': '  '}),
      yogurt({'kcal': 5000}),
      yogurt({'protein': 60, 'fat': 60}),
      yogurt({'fat': 'много'}),
      'чушь',
    ]);
    expect([for (final one in found) (one.name, one.grams, one.served)], [('Йогурт греческий', 350.0, false), ('Чай', null, true)]);
    expect(parseFood(null), isEmpty);
    expect(parseFood([for (var index = 0; index < 50; index++) yogurt()]), hasLength(20));
  });

  test('съеденное — по весу, порция по умолчанию — не вся упаковка', () {
    final food = parseFood([yogurt()]).single;
    expect(food.eaten(200).kcal, 240);
    expect(usualPortion(food), 150);
    expect(usualPortion(parseFood([yogurt({'grams': 90})]).single), 90);
    expect(usualPortion(parseFood([yogurt({'grams': 400, 'served': true})]).single), 400);
    expect(usualPortion(parseFood([yogurt({'grams': null})]).single), 100);
  });

  test('хранится и читается обратно; «не считали» и «еды нет» — разное', () {
    final food = parseFood([yogurt(), yogurt({'grams': null, 'served': true})]);
    expect([for (final one in unpackFood(packFood(food))!) one.toJson()], [for (final one in food) one.toJson()]);
    expect(unpackFood(null), isNull);
    expect(unpackFood('сломано'), isNull);
    expect(unpackFood(packFood(const [])), isEmpty);
  });

  test('поручение «съел» — с готовыми числами и итогом', () {
    final food = parseFood([yogurt(), yogurt({'name': 'Банан', 'kcal': 90, 'protein': 1, 'fat': 0, 'carbs': 21})]);
    final text = eatenRequest([(food: food.first, grams: 200), (food: food.last, grams: 100)]);
    expect(text, contains('- Йогурт греческий, 200 г: 240 ккал, белки 10 г, жиры 20 г, углеводы 8 г'));
    expect(text, contains('Всего: 330 ккал'));
  });

  group('разбор заметки', () {
    SortContext context(String? image) => SortContext(
      item: ItemForAi(id: 'n', kind: ItemKind.image, text: 'Холодильник', imageBase64Jpeg: image),
      folders: const [],
      tags: const [],
      examples: const [],
      candidates: const [],
      now: DateTime(2026, 12, 22),
      timeZone: 'Europe/Chisinau',
    );
    Map<String, Object?> schema(SortContext context) => ((sortResponseFormat(photo: context.item.imageBase64Jpeg != null)['json_schema']! as Map)['schema'] as Map).cast();

    test('про еду спрашивают только у фото: обычной заметке это лишние деньги', () {
      expect(jsonEncode(buildSortMessages(context(null))), isNot(contains('food')));
      expect(schema(context(null))['required'], isNot(contains('food')));
      expect(jsonEncode(buildSortMessages(context('QUJD'))), contains('food'));
      expect(schema(context('QUJD'))['required'], contains('food'));
    });

    test('еда из ответа — в решении; без фото её не бывает', () {
      final answer = jsonEncode({'folder_id': null, 'tags': <String>[], 'description': 'йогурт', 'food': [yogurt()]});
      expect(parseSortDecision(answer, context('QUJD'))!.food!.single.name, 'Йогурт греческий');
      expect(parseSortDecision(answer, context(null))!.food, isNull);
      // старая модель без схемы поле не вернула — фото не посчитано, а не «еды нет»
      expect(parseSortDecision(jsonEncode({'folder_id': null}), context('QUJD'))!.food, isNull);
    });
  });
}
