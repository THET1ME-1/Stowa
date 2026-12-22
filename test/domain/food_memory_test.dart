import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/diary_edit.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/food_memory.dart';
import 'package:stowa/domain/measures.dart';

// Свои продукты и дневник без ИИ (22.12.2026): «съел йогурт» каждый раз даёт одни и те же числа
void main() {
  final today = DateTime(2026, 12, 22);
  FoodMemory memory() => FoodMemory.of(
    labels: [
      (food: const Food(name: 'Йогурт греческий «Просто»', kcal: 118, protein: 5, fat: 9, carbs: 4, grams: 350, label: true), at: DateTime(2026, 12, 1)),
      (food: const Food(name: 'Сыр', kcal: 350, protein: 25, fat: 27, carbs: 1), at: DateTime(2026, 12, 2)),
    ],
    lines: [
      ('- Завтрак: овсянка 200 г, 180 ккал', DateTime(2026, 12, 10)),
      ('- Овсянка 250 г: 225 ккал, белки 8 г, жиры 4 г, углеводы 39 г', DateTime(2026, 12, 20)),
      ('- Перекус: макароны с сыром и мясом ≈280 г, 532 ккал (белки 24 г, жиры 25 г, углеводы 53 г)', DateTime(2026, 12, 18)),
      ('- йогурт греческий 200 г, 300 ккал', DateTime(2026, 12, 19)),
      ('- Чай, 0 ккал', DateTime(2026, 12, 19)),
      ('Итого за день: 1800 ккал', DateTime(2026, 12, 19)),
      ('- Гиря 16000 г, 500 ккал', DateTime(2026, 12, 19)),
    ],
  );

  test('продукты собираются с этикеток и из дневника; этикетка точнее записанного', () {
    final known = memory();
    final yogurt = known.find('йогурт')!;
    expect((yogurt.kcal, yogurt.label), (118, true));
    // порция — как в дневнике, а не вся упаковка
    expect(yogurt.usual, 200);
    final oats = known.find('овсянку')!;
    expect((oats.kcal, oats.protein, oats.usual), (90, 3.2, 225));
    expect(known.find('макароны с сыром и мясом')!.kcal, 190);
    expect(known.find('макароны'), isNotNull);
    expect(known.find('рис'), isNull);
    // «йогурт вишнёвый» — другой продукт
    expect(known.find('йогурт вишнёвый'), isNull);
    expect(known.find('итого'), isNull);
    expect(known.find('гиря'), isNull);
  });

  test('дневник таблицей: вес в названии или своим столбцом', () {
    const body = '## 20 декабря\n'
        '| Приём | Продукт | Ккал | Белки | Жиры | Углеводы |\n|---|---|---|---|---|---|\n| Обед | Рис варёный 150 г | 195 | 4 | 0,5 | 42 |\n| Итого | | 1800 | | | |\n\n'
        '| Дата | Продукт | Вес, г | Калории |\n|---|---|---|---|\n| 21.12 | Гречка | 200 | 220 |';
    final known = FoodMemory.of(labels: const [], lines: diaryLines(body, written: DateTime(2026, 11, 1), edited: today));
    expect((known.find('рис')!.kcal, known.find('рис')!.protein, known.find('рис')!.usual), (130, 2.7, 150));
    expect((known.find('гречка')!.kcal, known.find('гречка')!.usual), (110, 200));
    expect(known.all, hasLength(2));
  });

  test('с фото без этикетки калории — догадка: в память не идут', () {
    expect(memory().find('сыр'), isNull);
  });

  group('«съел …»', () {
    List<(String, double)>? cue(String text) => switch (eatenCue(text, memory())) {
      final eaten? => [for (final one in eaten.food) (one.food.name, one.grams)],
      null => null,
    };

    test('знакомое — с обычной порцией или названной', () {
      expect(cue('съел йогурт'), [('Йогурт греческий «Просто»', 200)]);
      expect(cue('поел на завтрак овсянку 300 г и йогурт 150г'), [('Овсянка', 300), ('Йогурт греческий «Просто»', 150)]);
      expect(cue('Обед: макароны с сыром и мясом 250 г'), [('Макароны с сыром и мясом', 250)]);
      expect(cue('I ate йогурт 100 g'), [('Йогурт греческий «Просто»', 100)]);
      expect(eatenCue('поел на завтрак овсянку', memory())!.meal, 'завтрак');
    });

    test('незнакомое, чужой день и не еда — молчим: пусть считает модель', () {
      for (final text in ['съел йогурт и пиццу', 'вчера съел йогурт', 'йогурт', 'купил йогурт', 'съел 2 йогурта', 'съел', 'кот съел йогурт', 'сколько съел йогурта', 'йогурт 200 г']) {
        expect(cue(text), isNull, reason: text);
      }
    });
  });

  group('запись в дневник', () {
    final eaten = [
      (food: const KnownFood(name: 'Овсянка', kcal: 90, protein: 3.2, fat: 1.6, carbs: 15.6, usual: 225), grams: 200.0),
    ];
    const words = DiaryWords(grams: 'г', kcal: 'ккал', protein: 'белки', fat: 'жиры', carbs: 'углеводы', total: 'Итого', day: '22 декабря', title: 'Дневник питания');
    String? add(String body, {DateTime? written}) => addToDiary(body, title: 'Дневник', written: written ?? DateTime(2026, 11, 1), today: today, eaten: eaten, words: words);
    Map<String, double> days(String body) {
      final sums = <String, double>{};
      for (final one in measuresOf(itemId: 'n', title: 'Дневник', body: body, written: DateTime(2026, 11, 1), edited: today)) {
        final key = '${one.at.day}.${one.at.month} ${one.key}';
        sums[key] = (sums[key] ?? 0) + one.value;
      }
      return sums;
    }

    test('сегодня уже есть: строка перед итогом, итог вырос', () {
      const before = '## 21 декабря\n- Обед: суп 300 г, 150 ккал\nИтого за день: 150 ккал\n\n## 22 декабря\n- Завтрак: яйца 160 ккал\nИтого за день: 160 ккал\n';
      expect(add(before), '## 21 декабря\n- Обед: суп 300 г, 150 ккал\nИтого за день: 150 ккал\n\n## 22 декабря\n- Завтрак: яйца 160 ккал\n- Овсянка 200 г: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г\nИтого за день: 340 ккал\n');
    });

    test('итог с БЖУ растёт целиком', () {
      final after = add('22.12\n* суп 300 г\nИтого: 1 160 ккал, белки 10 г, жиры 5 г, углеводы 20,5 г')!;
      expect(after, contains('* Овсянка 200 г'));
      expect(after, contains('Итого: 1340 ккал, белки 16 г, жиры 8 г, углеводы 51,5 г'));
      expect(days(after)['22.12 calories'], 1340);
    });

    test('сегодня ещё нет: новый день в том же виде и с той же стороны', () {
      final below = add('## 20 декабря\n- суп\nИтого: 100 ккал\n\n## 21 декабря\n- суп\nИтого: 150 ккал')!;
      expect(below, endsWith('Итого: 150 ккал\n\n## 22 декабря\n- Овсянка 200 г: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г\nИтого: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г'));
      final above = add('21.12.2026\nИтого: 150 ккал\n\n20.12.2026\nИтого: 100 ккал')!;
      expect(above, startsWith('22.12.2026\n'));
      expect(days(above), {'22.12 calories': 180, '22.12 protein': 6, '22.12 fat': 3, '22.12 carbs': 31, '21.12 calories': 150, '20.12 calories': 100});
    });

    test('пустой приём пищи заполняется', () {
      final after = addToDiary('## 22 декабря\n- Завтрак:\n- Обед:\nИтого: 0 ккал', title: '', written: DateTime(2026, 11, 1), today: today, eaten: eaten, meal: 'завтрак', words: words)!;
      expect(after, startsWith('## 22 декабря\n- Завтрак: Овсянка 200 г'));
      expect(after, endsWith('- Обед:\nИтого: 180 ккал'));
    });

    test('не поняли устройство — не трогаем: таблица, день без итога, где пропали бы калории', () {
      expect(add('| День | Калории |\n|---|---|\n| 21.12 | 1800 |\n| 22.12 | 900 |'), isNull);
      expect(add('Просто заметка о еде'), isNull);
      expect(add('## 22 декабря\n- завтрак 300 ккал\n- обед 500 ккал'), isNull);
    });

    test('нового дневника нет — первый день со своим видом', () {
      final body = newDiary(eaten, words: words);
      expect(body, '## 22 декабря\n- Овсянка 200 г: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г\nИтого: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г');
      expect(days(body)['22.12 calories'], 180);
      // второй раз за день — та же запись растёт
      expect(days(add(body)!)['22.12 calories'], 360);
    });
  });
}
