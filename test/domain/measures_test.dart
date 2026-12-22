import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/measures.dart';

// Числа из обычного текста (22.12.2026, хозяин: «не только поверх баз, а поверх любых данных»)
void main() {
  final written = DateTime(2026, 12, 22, 9, 30);
  List<Measure> read(String text, {String title = '', Map<String, Object?> properties = const {}}) =>
      measuresOf(itemId: 'n', title: title, body: text, written: written, properties: properties);
  // «ключ число единица» — коротко для сверки
  List<String> short(String text) => [
    for (final one in read(text)) [one.key, if (one.group != null) one.group, _n(one.value), ?one.unit].join(' '),
  ];

  test('вес на семи языках, с единицей и без', () {
    for (final text in ['вес 84,1', 'Вес: 84.1 кг', 'сегодня вес 84,1', 'вешу 84,1', 'вага 84,1', 'weight 84.1', 'greutate 84,1 kg', 'waga 84,1', 'Gewicht 84,1 kg', 'peso 84,1 kg']) {
      expect(short(text), ['weight 84.1 kg'], reason: text);
    }
    expect(short('weight 185 lb'), ['weight 185 lb']);
  });

  test('вес посылки, рост и невозможный вес — не вес человека', () {
    for (final text in ['вес посылки 2 кг', 'вес собаки 12 кг', 'вес 2500', 'потерял вес, до 80 далеко и долго']) {
      expect(read(text).where((one) => one.key == 'weight'), isEmpty, reason: text);
    }
  });

  test('несколько записей в одной строке', () {
    expect(short('пробежал 5 км, спал 7 часов, вес 82'), ['workout run 5 km', 'sleep 7 h', 'weight 82 kg']);
    expect(short('Спал 7 ч 30 мин'), ['sleep 7.5 h']);
  });

  test('тренировки: минуты, часы и километры', () {
    expect(short('бег 40'), ['workout run 40 min']);
    expect(short('тренировка 1 ч 20 мин'), ['workout gym 80 min']);
    expect(short('Пробежал 5 км в парке'), ['workout run 5 km']);
    expect(short('йога 30 минут'), ['workout yoga 30 min']);
  });

  test('траты: знакомое слово без валюты или любое с валютой', () {
    expect(short('такси 120'), ['money transport 120']);
    expect(short('кофе 45 лей'), ['money cafe 45 MDL']);
    expect(short('продукты 1 250 лей'), ['money food 1250 MDL']);
    expect(short('купил кроссовки за 1500 лей'), ['money clothes 1500 MDL']);
    expect(short('подарок 300 лей'), ['money other 300 MDL']);
    expect(short(r'taxi $20'), ['money transport 20 USD']);
  });

  test('доход — отдельно от трат', () {
    expect(short('продал велосипед за 3000 лей'), ['income other 3000 MDL']);
    expect(short('зарплата 15000'), ['income other 15000']);
  });

  test('планы, код и цены в прозе — не траты', () {
    expect(read('- [ ] молоко 30 лей'), isEmpty);
    expect(short('- [x] молоко 30 лей'), ['money food 30 MDL']);
    expect(read('```\nтакси 120\n```'), isEmpty);
    expect(read('Билеты там стоят от 40 до 90 евро, а если брать заранее, выходит заметно дешевле'), isEmpty);
    expect(read('молоко 2'), isEmpty);
  });

  test('любое своё: «настроение: 7», «чтение 30 стр»', () {
    final mood = read('Настроение: 7').single;
    expect(mood.key, ownKey('настроения'));
    expect(mood.label, 'Настроение');
    expect(mood.value, 7);
    expect(read('чтение 30 стр').single.unit, 'p');
    expect(read('настроение: 7').single.key, mood.key);
  });

  test('шаги, вода, пульс', () {
    expect(short('шаги 10 400'), ['steps 10400']);
    expect(short('10400 шагов'), ['steps 10400']);
    expect(short('вода 1,5 л'), ['water 1.5 l']);
    expect(short('выпил 500 мл воды'), ['water 0.5 l']);
    expect(short('пульс 62'), ['pulse 62']);
  });

  test('цель: с названием и без', () {
    final named = read('цель по весу 78').single;
    expect((named.goal, named.key, named.value), (true, 'weight', 78.0));
    final bare = read('цель 78').single;
    expect((bare.goal, bare.key, bare.value), (true, '', 78.0));
    expect(read('goal weight 78 kg').single.key, 'weight');
    expect(read('хочу весить 78').single.goal, isTrue);
  });

  test('дата: из строки, из строки-заголовка, из имени ежедневной заметки', () {
    expect(read('12.10 вес 84').single.at, DateTime(2026, 10, 12));
    expect(read('12.10.2025: вес 90').single.at, DateTime(2025, 10, 12));
    // без года и позже дня записи — прошлый год
    expect(read('30.12 вес 91').single.at, DateTime(2025, 12, 30));
    expect([for (final one in read('01.12\nвес 85\n08.12\nвес 84')) one.at], [DateTime(2026, 12, 1), DateTime(2026, 12, 8)]);
    expect(read('вес 84', title: '2026-11-05').single.at, DateTime(2026, 11, 5));
    expect(read('вес 84').single.at, written);
  });

  test('таблица: дата в строке, название в шапке', () {
    const table = '| Дата | Вес | Сон |\n|---|---|---|\n| 01.12.2026 | 85 | 7 |\n| 08.12.2026 | 84,2 | 8 |';
    expect([for (final one in read(table)) (one.key, one.value, one.at)], [
      ('weight', 85.0, DateTime(2026, 12, 1)),
      ('sleep', 7.0, DateTime(2026, 12, 1)),
      ('weight', 84.2, DateTime(2026, 12, 8)),
      ('sleep', 8.0, DateTime(2026, 12, 8)),
    ]);
  });

  test('числа свойств шапки', () {
    final found = measuresOf(itemId: 'n', title: '2026-12-01', body: 'день как день', written: written, properties: {'вес': 84, 'mood': '7', 'tags': ['a']});
    expect([for (final one in found) (one.key, one.value)], [('weight', 84.0), ('x:mood', 7.0)]);
    expect(found.first.at, DateTime(2026, 12, 1));
  });

  // хозяин 22.12.2026: «А если 80кг, или я вешу 80, я взвесился на 80кг?»
  test('вес другими словами: взвесился, весы показали, похудел до', () {
    for (final text in ['Я вешу 80', 'Я взвесился на 80кг', 'взвесилась, 80 кг', 'взвесился 80', 'весы показали 80', 'похудел до 80 кг', 'поправился до 80', 'weighed in at 80 kg', 'schudłem do 80 kg']) {
      expect(short(text), ['weight 80 kg'], reason: text);
    }
    // на сколько похудел — не вес; весы за деньги и чужое — тоже
    for (final text in ['похудел на 30 кг', 'купил весы 80 лей', 'взвесился кот, 80', 'Купил 80 кг цемента', 'скинул 30 кг']) {
      expect(read(text).where((one) => one.key == 'weight'), isEmpty, reason: text);
    }
  });

  test('одно «80 кг» на всю заметку — может быть вес: решают соседние записи', () {
    Measure? bare(String text) => measuresIn(itemId: 'n', title: text, body: text, written: written).bare;
    for (final text in ['80кг', '80 кг', 'Сегодня 80 кг', '80,4 kg']) {
      expect(bare(text)?.value, text.contains('4') ? 80.4 : 80, reason: text);
      expect(read(text), isEmpty, reason: 'само по себе — не запись');
    }
    for (final text in ['80', '80 лей', '5 кг', 'картошка 80 кг', '80 кг\nкупить цемент']) {
      expect(bare(text), isNull, reason: text);
    }
  });

  test('калории, белки, жиры, углеводы — одинаково строкой и в таблице', () {
    expect(short('Калории: 450 ккал'), ['calories 450 kcal']);
    expect(short('калорий 450'), ['calories 450 kcal']);
    expect(short('Белки: 14 г, жиры 11, углеводы 60 г'), ['protein 14 g', 'fat 11 g', 'carbs 60 g']);
    expect(short('Завтрак: 450 ккал'), ['calories 450 kcal']);
    expect(short('съел 450 ккал'), ['calories 450 kcal']);
    for (final text in ['calories 450', 'calorii: 450', 'kalorie 450 kcal', 'Kalorien: 450', 'calorías 450']) {
      expect(short(text), ['calories 450 kcal'], reason: text);
    }
    const table = '| Дата | Калории, ккал | Белки (г) | Жиры, г | Вес, кг |\n| --- | --- | --- | --- | --- |\n| 21.12 | 1 850 | 90 | 60 | 80,2 |\n| 22.12 |  |  |  |  |';
    expect(short(table), ['calories 1850 kcal', 'protein 90 g', 'fat 60 g', 'weight 80.2 kg']);
  });

  test('сожжённое, продукты в граммах и калорийность — не съеденное', () {
    for (final text in ['сжёг 450 ккал', 'потрачено 2100 ккал', 'макароны 150 г', 'Сникерс 500 ккал', 'на 100 г 350 ккал', '- курица 200 г (330 ккал; 62/7/0)']) {
      expect(read(text).where((one) => one.key == 'calories'), isEmpty, reason: text);
    }
    expect(read('макароны 150 г'), isEmpty);
  });

  test('итог дня главнее приёмов пищи той же заметки: вдвойне не считается', () {
    List<(int, double)> calories(String text) => [for (final one in read(text)) if (one.key == 'calories') (one.at.day, one.value)];
    expect(calories('Завтрак: 450 ккал\nОбед: 700 ккал'), [(22, 450.0), (22, 700.0)]);
    expect(calories('Завтрак: 450 ккал\nОбед: 700 ккал\nИтого: 1150 ккал'), [(22, 1150.0)]);
    expect(calories('| Дата | Калории |\n|---|---|\n| 22.12 | 1150 |\n\n- Завтрак: 450 ккал\n- Обед: 700 ккал'), [(22, 1150.0)]);
  });

  test('раздел «Моя норма» — цели, а не съеденное', () {
    final found = read('## Моя норма\n\nКалории 1900, белки 120\n\n## Сегодня\n\nКалории: 450 ккал');
    expect([for (final one in found) (one.key, one.value, one.goal)], [('calories', 1900.0, true), ('protein', 120.0, true), ('calories', 450.0, false)]);
    expect(read('норма калорий 1900').single.goal, isTrue);
  });

  test('длинный текст читается быстро', () {
    final long = List.filled(4000, 'Обычная строка дневника про дорогу, погоду и 3 разных дела').join('\n');
    final watch = Stopwatch()..start();
    read(long);
    expect(watch.elapsedMilliseconds, lessThan(1500));
  });
}

String _n(double value) => value == value.roundToDouble() ? '${value.round()}' : '$value';
