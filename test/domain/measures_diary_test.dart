import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/measures.dart';

// Дневник одной заметкой на месяцы вперёд (22.12.2026): даты строк и итог дня
void main() {
  final written = DateTime(2026, 11, 3, 9);
  List<String> read(String text, {DateTime? edited, DateTime? created}) => [
    for (final one in measuresIn(itemId: 'n', title: 'Дневник', body: text, written: created ?? written, edited: edited ?? DateTime(2026, 12, 22, 20)).found)
      '${one.at.day}.${one.at.month}.${one.at.year % 100} ${one.key} ${one.value.round()}',
  ];

  test('дата без года в дневнике, который ведут дольше дня, — этого года, а не прошлого', () {
    expect(read('05.11 вес 82\n22.12 вес 80'), ['5.11.26 weight 82', '22.12.26 weight 80']);
    // прошлое, записанное задним числом
    expect(read('12.10 вес 84', edited: written), ['12.10.26 weight 84']);
    // дневник перешёл через год
    expect(read('20.12 вес 80\n05.01 вес 79', edited: DateTime(2027, 2, 1)), ['20.12.26 weight 80', '5.1.27 weight 79']);
  });

  test('день словами — датой для строк под ним, на семи языках', () {
    for (final day in [
      '22 декабря', '## 22 декабря', '**22 декабря**', '22 декабря, вторник', 'Вторник, 22 декабря:', '# 22 декабря 2026', '22 грудня', '## December 22', 'Dec 22, 2026', '22 decembrie', '22 grudnia', '22. Dezember', '22 de diciembre', //
    ]) {
      expect(read('21.12\nвес 81\n$day\nвес 80'), ['21.12.26 weight 81', '22.12.26 weight 80'], reason: day);
    }
    expect(read('22 декабря: вес 80'), ['22.12.26 weight 80']);
  });

  test('не дата: число со словом, срок и заголовок с днём', () {
    for (final line in ['22 отжимания', 'План на 22 декабря по ремонту', '5 мая улица', 'Глава 22']) {
      expect(read('21.12\n$line\nвес 80'), ['21.12.26 weight 80'], reason: line);
    }
  });

  test('итог дня главнее строк и по белкам, жирам, углеводам', () {
    const day = '## 22 декабря\n'
        '- Йогурт 150 г: 180 ккал, белки 8 г, жиры 15 г, углеводы 6 г\n'
        '- Обед: суп 300 г, 150 ккал (белки 9 г, жиры 6 г, углеводы 15 г)\n'
        'Итого за день: 330 ккал, белки 17 г, жиры 21 г, углеводы 21 г';
    expect(read(day), ['22.12.26 calories 330', '22.12.26 protein 17', '22.12.26 fat 21', '22.12.26 carbs 21']);
  });

  test('итог только по калориям — белки складываются из строк', () {
    expect(read('22.12\nзавтрак 300 ккал, белки 10 г\nобед 500 ккал, белки 20 г\nИтого 800 ккал').where((one) => one.contains('protein')), ['22.12.26 protein 10', '22.12.26 protein 20']);
  });
}
