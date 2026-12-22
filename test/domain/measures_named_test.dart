import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/measures.dart';

// «Название: число единица» с любой единицей и давление (22.12.2026, хозяин: «сделать универсальнее?»)
void main() {
  final written = DateTime(2026, 12, 22, 9, 30);
  List<Measure> read(String text) => measuresOf(itemId: 'n', title: '', body: text, written: written);
  String n(double value) => value == value.roundToDouble() ? '${value.round()}' : '$value';
  List<String> short(String text) => [for (final one in read(text)) [one.key.startsWith('x:') ? one.label : one.key, n(one.value), ?one.unit].join(' ')];

  test('анализы и счётчики: единица любая, название до четырёх слов', () {
    expect(short('Гемоглобин: 140 г/л'), ['Гемоглобин 140 g/l']);
    expect(short('Общий холестерин: 5,2 ммоль/л'), ['Общий холестерин 5.2 mmol/l']);
    expect(short('- 12.12.2026 Витамин B12: 310 пг/мл'), ['Витамин B12 310 pg/ml']);
    expect(short('Т4 свободный: 14,1 пмоль/л'), ['Т4 свободный 14.1 pmol/l']);
    expect(short('Счётчик горячей воды: 123,4 м³'), ['Счётчик горячей воды 123.4 m3']);
    expect(short('Электричество: 15 420 кВт·ч'), ['Электричество 15420 kwh']);
    expect(short('Температура: 36,6 °C'), ['Температура 36.6 °c']);
    expect(short('Лейкоциты: 6,12 10^9/л'), ['Лейкоциты 6.12 10^9/l']);
    expect(short('Лейкоциты: 6,12 10⁹/л'), ['Лейкоциты 6.12 10^9/l']);
    expect(short('Hemoglobin: 14.2 g/dL'), ['Hemoglobin 14.2 g/dl']);
    expect(short('Zimna woda: 88,1 m3'), ['Zimna woda 88.1 m3']);
  });

  test('одинаковая единица на разных языках — одна и та же', () {
    expect(read('Глюкоза: 5,1 ммоль/л').single.unit, read('Glucose: 5.1 mmol/L').single.unit);
  });

  test('доля меньше десятой не превращается в целое', () {
    expect(read('Тропонин: 0,012 нг/мл').single.value, .012);
    expect(read('Креатинин: 0.95 мг/дл').single.value, .95);
  });

  test('дата строки остаётся её датой', () {
    expect(read('03.11.2026 Гемоглобин: 138 г/л').single.at, DateTime(2026, 11, 3));
  });

  test('давление — верхнее и нижнее, на семи языках', () {
    for (final text in ['давление 120/80', 'Давление: 120/80', 'АД 120 / 80', 'тиск 120/80', 'blood pressure 120/80', 'BP: 120/80', 'tensiune 120/80', 'ciśnienie 120/80', 'Blutdruck 120/80', 'presión 120/80', 'утром давление 120 на 80']) {
      expect(short(text), ['pressure 120', 'pressure_low 80'], reason: text);
    }
    expect(short('давление 135/85, пульс 72'), ['pressure 135', 'pressure_low 85', 'pulse 72']);
  });

  test('не запись: размеры, дроби, даты, цены и невозможное давление', () {
    for (final text in [
      'доска 50х100', 'доска 50/100', '1/2 стакана', '12/08', 'давление в шинах 2,2', 'давление 80/120', 'давление 500/300', //
      'Глава 3: 15 страниц текста про то', 'Размер: 50/100', 'Рейс: 14:30', 'Кабинет: 215б',
    ]) {
      expect(read(text).where((one) => one.key.startsWith('pressure') || (one.unit?.contains('/') ?? false)), isEmpty, reason: text);
    }
    expect(read('Общая площадь всей нашей новой квартиры: 54 м²'), isEmpty);
    expect(read('Гемоглобин: 140 попугаев/л'), isEmpty);
    expect(read('- [ ] Гемоглобин: 140 г/л'), isEmpty);
    expect(read('Комната 3: 18 м²'), isEmpty);
  });

  // отпечатки строк — ключ к прочитанному моделью: сменятся — всё уйдёт на платное чтение заново
  test('строки, которые ждут модель, те же и с теми же отпечатками', () {
    const text = 'Отдал Феде половину за пиццу, вышло 140\nпотратил на подарок 300 лей\nскинулись на кальян 200 лей и ещё 50\nпроспал почти 9';
    final note = measuresIn(itemId: 'n', title: '', body: text, written: written);
    expect([for (final one in note.open) one.stamp], [
      for (final line in ['Отдал Феде половину за пиццу, вышло 140', 'потратил на подарок 300 лей', 'скинулись на кальян 200 лей и ещё 50', 'проспал почти 9']) lineStamp(line),
    ]);
    expect(lineStamp('Отдал Феде половину за пиццу, вышло 140'), lineStamp('  Отдал Феде  половину за пиццу, вышло 140 '));
  });
}
