import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/chart_svg.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/note_numbers.dart';

// Хозяин 23.12.2026: «Он пишет не может и не откуда брать данные» — график по числам самой заметки.
void main() {
  List<(String, double, String?)> read(String body) => [for (final one in noteNumbers(body)) (one.label, one.value, one.unit)];

  group('числа заметки', () {
    test('строки списка: двоеточие, тире и просто пробел', () {
      expect(read('Бюджет\n\n- Аренда: 300 лей\n* Еда — 1 250,5 лей\n1. Связь 20 лей\n- [x] **Спорт**: 45 лей'), [
        ('Аренда', 300, 'MDL'),
        ('Еда', 1250.5, 'MDL'),
        ('Связь', 20, 'MDL'),
        ('Спорт', 45, 'MDL'),
      ]);
      expect(read('яблоки 5\nгруши 3 кг\nдоля: 40%\nигры: \$20'), [('яблоки', 5, null), ('груши', 3, 'kg'), ('доля', 40, '%'), ('игры', 20, 'USD')]);
    });

    test('таблица: первый числовой столбец, итог не часть', () {
      expect(read('| Город | Люди, тыс. | Год |\n|---|---:|---|\n| Кишинёв | 720 | 2024 |\n| Бельцы | 94,5 | 2024 |\n| Итого | 814,5 | |'), [('Кишинёв', 720, null), ('Бельцы', 94.5, null)]);
    });

    test('не данные: проза, заголовок, итог, цель, код и сам график', () {
      const chart = ChartSpec(kind: ChartKind.ring, of: noteKey);
      expect(read('# План 2026\nМы ездили в горы и потратили там 300\nИтого: 500\nЦель: 68 кг\nTotal: 9\n```\nx: 5\n```\n${chartBlock(chart)}'), isEmpty);
      expect(read('Позвонить в 18:30\nТелефон: 079 123 456 78\nhttps://site.ru/a: 5'), isEmpty);
    });

    test('даты с годом делают ряд по дням, без дат ряд идёт по порядку строк', () {
      final dated = noteNumbers('- 01.12.2026 Вода: 5\n- 2026-12-03: 7');
      expect([for (final one in dated) one.at], [DateTime(2026, 12, 1), DateTime(2026, 12, 3)]);
      expect(dated.any(isListed), isFalse);
      final listed = noteNumbers('яблоки 5\n- 01.12.2026 груши 3');
      expect(listed.every(isListed), isTrue);
      expect(listed.first.at.isBefore(listed.last.at), isTrue);
    });
  });

  group('график по ним', () {
    const body = '- Аренда: 300\n- Еда: 200\n- Связь: 20\n- Еда: 50';
    final now = DateTime(2026, 12, 22);
    const words = ChartWords(title: 'Бюджет', unit: '', goal: 'цель', months: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'], groups: {});
    List<Measure> rows(ChartSpec spec) => withNumbers(const [], '${chartBlock(spec)}\n$body');

    test('записи добавляются, только если такой график в заметке есть', () {
      expect(withNumbers(const [], body), isEmpty);
      expect(rows(const ChartSpec(kind: ChartKind.ring, of: 'weight')), isEmpty);
      expect(rows(const ChartSpec(kind: ChartKind.ring, of: noteKey)), hasLength(4));
    });

    test('кольцо: одинаковые названия складываются', () {
      const spec = ChartSpec(kind: ChartKind.ring, of: noteKey);
      final data = ringOf(spec, rows(spec), now: now);
      expect([for (final one in data.parts) (ownPart(one.key), one.value)], [('Аренда', 300.0), ('Еда', 250.0), ('Связь', 20.0)]);
      expect((data.total, data.byDays), (570, false));
    });

    test('кольцо: после семи частей остальное — «прочее»', () {
      const spec = ChartSpec(kind: ChartKind.ring, of: noteKey);
      final many = withNumbers(const [], '${chartBlock(spec)}\n${[for (var at = 1; at <= 12; at++) 'часть${String.fromCharCode(96 + at)} ${at * 10}'].join('\n')}');
      final data = ringOf(spec, many, now: now);
      expect(data.parts, hasLength(8));
      expect((data.parts.last.key, data.parts.last.value, data.total), ('other', 150, 780));
    });

    test('столбцы — по строке на столбец, путь — от строки к строке, высоты и линия — по порядку', () {
      const bars = ChartSpec(kind: ChartKind.bars, of: noteKey), path = ChartSpec(kind: ChartKind.path, of: noteKey);
      final data = barsOf(bars, rows(bars), now: now);
      expect([for (final bar in data.bars) (bar.label, bar.value)], [('Аренда', 300.0), ('Еда', 200.0), ('Связь', 20.0), ('Еда', 50.0)]);
      expect(data.average, isNull);
      final way = pathOf(path, rows(path), now: now)!;
      expect((way.current, way.from, way.to, way.byMonths), (50, 20, 300, false));
      expect([for (final one in way.changes) (one.label, one.value)], [('Еда', -100.0), ('Связь', -180.0), ('Еда', 30.0)]);
      expect(levelsOf(path, rows(path), now: now), hasLength(4));
    });

    test('в файле и на бумаге — названия строк, а не даты; обратно — та же настройка', () {
      for (final kind in ChartKind.values) {
        final spec = ChartSpec(kind: kind, of: noteKey), text = '${chartBlock(spec)}\n$body';
        final file = expandCharts(text, withNumbers(const [], text), (_) => words);
        expect(collapseCharts(file), text);
        if (kind == ChartKind.days) continue;
        expect(file, contains('"Аренда"'), reason: kind.name);
        expect(chartSvg(spec, withNumbers(const [], text), words, number: (value) => '$value', now: now), contains('>Еда<'), reason: kind.name);
      }
    });
  });
}
