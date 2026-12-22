import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/note_blocks.dart';

void main() {
  Measure at(DateTime when, double value, {String key = 'weight', String? unit = 'kg', String? group, String id = 'n', String label = '', bool goal = false}) =>
      Measure(itemId: id, key: key, value: value, unit: unit, group: group, at: when, label: label, goal: goal);
  const weight = ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg', goal: 80);

  group('линия', () {
    final list = [at(DateTime(2026, 3, 1), 90), at(DateTime(2026, 1, 1), 97.2), at(DateTime(2026, 12, 1), 84.6)];

    test('по дням по порядку, текущий — последний, максимум — за всё время', () {
      final data = lineOf(weight, list, now: DateTime(2026, 12, 22));
      expect([for (final one in data.points) one.value], [97.2, 90, 84.6]);
      expect(data.current?.value, 84.6);
      expect(data.top?.value, 97.2);
      expect(data.goal, 80);
    });

    test('период сужает точки, максимум остаётся за всё время', () {
      final data = lineOf(weight, list, now: DateTime(2026, 12, 22), period: ChartPeriod.month);
      expect([for (final one in data.points) one.value], [84.6]);
      expect(data.top?.value, 97.2);
    });

    test('цель заметкой новее цели графика — главнее; чужая и нелепая не берутся', () {
      double? goal(List<Measure> more) => lineOf(weight, [...list, ...more], now: DateTime(2026, 12, 22)).goal;
      expect(goal([at(DateTime(2026, 12, 2), 78, goal: true)]), 78);
      expect(goal([at(DateTime(2026, 12, 2), 79, key: '', goal: true)]), 79);
      expect(goal([at(DateTime(2026, 12, 2), 10000, key: '', unit: null, goal: true)]), 80);
      expect(goal([at(DateTime(2026, 12, 2), 8, key: 'sleep', goal: true)]), 80);
      final edited = weight.copyWith(goal: 77, goalAt: DateTime(2026, 12, 5));
      expect(lineOf(edited, [...list, at(DateTime(2026, 12, 2), 78, goal: true)], now: DateTime(2026, 12, 22)).goal, 77);
    });

    test('цель запись не считает точкой, фунты не мешаются с килограммами', () {
      final data = lineOf(weight, [...list, at(DateTime(2026, 12, 3), 78, goal: true), at(DateTime(2026, 12, 4), 185, unit: 'lb')], now: DateTime(2026, 12, 22));
      expect(data.current?.value, 84.6);
    });

    // хозяин 22.12.2026: завтрак и обед в разных заметках — «график должен откуда брать данные?»
    test('калории за день складываются, откуда бы ни пришли; вес и настроение — нет', () {
      final eaten = [
        at(DateTime(2026, 12, 22, 9), 450, key: 'calories', unit: 'kcal', id: 'a'),
        at(DateTime(2026, 12, 22, 14), 700, key: 'calories', unit: 'kcal', id: 'b'),
        at(DateTime(2026, 12, 21, 9), 1850, key: 'calories', unit: 'kcal', id: 'a'),
      ];
      final data = lineOf(const ChartSpec(kind: ChartKind.line, of: 'calories'), eaten, now: DateTime(2026, 12, 22));
      expect([for (final one in data.points) (one.at.day, one.value)], [(21, 1850.0), (22, 1150.0)]);
      expect((data.current!.value, data.top!.value), (1150, 1850));
      final file = expandCharts(chartBlock(const ChartSpec(kind: ChartKind.line, of: 'calories')), eaten, (_) => const ChartWords(title: 'Калории', unit: 'ккал', goal: 'цель', months: _months, groups: {}));
      expect(file, contains('line [1850, 1150]'));
      final twice = lineOf(weight, [at(DateTime(2026, 12, 1, 9), 84), at(DateTime(2026, 12, 1, 20), 85)], now: DateTime(2026, 12, 22));
      expect(twice.points, hasLength(2));
    });

    test('график, заведённый по слову «калории» до того, как они стали показателем, жив', () {
      final list = [at(DateTime(2026, 12, 22), 450, key: 'calories', unit: 'kcal'), at(DateTime(2026, 12, 21), 1900, key: 'calories', unit: 'kcal', goal: true)];
      final data = lineOf(ChartSpec(kind: ChartKind.line, of: ownKey('Калории')), list, now: DateTime(2026, 12, 22));
      expect((data.current?.value, data.goal), (450, 1900));
    });

    test('пусто — без падения', () {
      final data = lineOf(weight, const [], now: DateTime(2026, 12, 22));
      expect(data.points, isEmpty);
      expect(data.current, isNull);
    });
  });

  group('деньги', () {
    const ring = ChartSpec(kind: ChartKind.ring, of: 'money');
    final list = [
      at(DateTime(2026, 12, 2), 100, key: 'money', unit: 'MDL', group: 'food'),
      at(DateTime(2026, 12, 3), 50, key: 'money', unit: null, group: 'transport'),
      at(DateTime(2026, 12, 4), 200, key: 'money', unit: 'MDL', group: 'other'),
      at(DateTime(2026, 12, 4), 70, key: 'money', unit: 'EUR', group: 'food'),
      at(DateTime(2026, 11, 4), 30, key: 'money', unit: 'MDL', group: 'food'),
    ];

    test('кольцо: месяц, без валюты — в главную, чужая валюта не складывается, «прочее» последним', () {
      final data = ringOf(ring, list, now: DateTime(2026, 12, 22), period: ChartPeriod.month);
      expect([for (final one in data.parts) (one.key, one.value)], [('food', 100.0), ('transport', 50.0), ('other', 200.0)]);
      expect(data.total, 350);
      expect(data.unit, 'MDL');
      expect(ringOf(ring, list, now: DateTime(2026, 12, 22), period: ChartPeriod.all).total, 380);
    });

    test('столбцы: восемь месяцев, пропущенный — ноль, среднее без незаконченного месяца', () {
      final data = barsOf(ring.copyWith(kind: ChartKind.bars), list, now: DateTime(2026, 12, 22));
      expect(data.bars, hasLength(8));
      expect(data.bars.last.month, DateTime(2026, 12));
      expect(data.bars.last.value, 350);
      expect(data.bars[6].value, 30);
      expect(data.average, 30);
      expect(data.bars.last.parts.first.key, 'other');
    });
  });

  test('столбцы веса — среднее за месяц, а не сумма', () {
    final data = barsOf(weight.copyWith(kind: ChartKind.bars), [at(DateTime(2026, 12, 1), 84), at(DateTime(2026, 12, 3), 86)], now: DateTime(2026, 12, 22));
    expect(data.bars.last.value, 85);
  });

  test('столбцы калорий — средний день месяца, а не сумма и не средний приём пищи', () {
    const spec = ChartSpec(kind: ChartKind.bars, of: 'calories');
    final eaten = [for (final (day, value) in [(1, 500.0), (1, 1500.0), (2, 1000.0)]) at(DateTime(2026, 12, day), value, key: 'calories', unit: 'kcal')];
    expect(barsOf(spec, eaten, now: DateTime(2026, 12, 22)).bars.last.value, 1500);
  });

  test('календарь: 16 недель с понедельника, два раза в день — один день', () {
    const spec = ChartSpec(kind: ChartKind.days, of: 'workout');
    final data = daysOf(spec, [
      at(DateTime(2026, 12, 21, 9), 40, key: 'workout', unit: 'min', group: 'run'),
      at(DateTime(2026, 12, 21, 19), 20, key: 'workout', unit: 'min', group: 'gym'),
      at(DateTime(2026, 12, 18), 60, key: 'workout', unit: 'min', group: 'run'),
      at(DateTime(2025, 1, 1), 60, key: 'workout', unit: 'min', group: 'run'),
    ], now: DateTime(2026, 12, 22));
    expect(data.start.weekday, DateTime.monday);
    expect(data.start, DateTime(2026, 9, 7));
    expect(data.count, 2);
    expect(data.thisWeek, 1);
    expect(data.valueOn(DateTime(2026, 12, 21)), 60);
  });

  group('блок в файле', () {
    final list = [at(DateTime(2026, 12, 1), 84.6), at(DateTime(2026, 1, 1), 97.2)];
    final body = 'Слова\n\n${chartBlock(weight)}\n\nхвост';

    test('в тексте — одна строка настройки, читается обратно', () {
      expect(chartBlock(weight), startsWith('```mermaid\n%% stowa: {'));
      expect(chartsIn(body).single, weight);
      expect(hasChart('просто текст'), isFalse);
    });

    test('в файл ложатся числа и цель, обратно — та же строка', () {
      final file = expandCharts(body, list, (spec) => const ChartWords(title: 'Вес', unit: 'кг', goal: 'цель', months: _months, groups: {}));
      expect(file, contains('xychart-beta'));
      expect(file, contains('line [97.2, 84.6]'));
      expect(file, contains('line [80, 80]'));
      expect(file, contains('%% stowa: {'));
      expect(collapseCharts(file), body);
      expect(expandCharts(collapseCharts(file), list, (_) => const ChartWords(title: 'Вес', unit: 'кг', goal: 'цель', months: _months, groups: {})), file);
    });

    test('кольцо — pie с названиями групп', () {
      final file = expandCharts(chartBlock(const ChartSpec(kind: ChartKind.ring, of: 'money')), [at(DateTime(2026, 12, 2), 100, key: 'money', unit: 'MDL', group: 'food')],
          (_) => const ChartWords(title: 'Траты', unit: 'лей', goal: 'цель', months: _months, groups: {'food': 'Еда'}));
      expect(file, contains('pie showData title Траты, лей'));
      expect(file, contains('"Еда" : 100'));
    });

    test('чужой Mermaid и битая настройка остаются как есть', () {
      const own = '```mermaid\npie\n "A" : 1\n```';
      expect(collapseCharts(own), own);
      expect(chartsIn(own), isEmpty);
      const broken = '```mermaid\n%% stowa: {"kind":\npie\n```';
      expect(collapseCharts(broken), broken);
      expect(chartsIn(broken), isEmpty);
    });

    test('данных нет — файл без падения и обратимо', () {
      final file = expandCharts(body, const [], (_) => const ChartWords(title: 'Вес', unit: 'кг', goal: 'цель', months: _months, groups: {}));
      expect(collapseCharts(file), body);
    });

    test('смена вида меняет только свою строку', () {
      final two = '$body\n${chartBlock(weight.copyWith(goal: 70))}';
      final next = replaceChart(two, 1, weight.copyWith(kind: ChartKind.bars));
      expect(chartsIn(next), [weight, weight.copyWith(kind: ChartKind.bars)]);
      expect(next, startsWith('Слова'));
    });

    test('текст для карточки и поиска — без настройки', () {
      expect(withoutCharts(body).trim(), 'Слова\n\nхвост');
      // название приклеено к тексту пробелом: так его читают «Связано» и угадыватель
      expect(withoutCharts('Вес ${chartBlock(weight)}').trim(), 'Вес');
      expect([for (final line in noteLinesUnderTitle(body, 'Вес')) line.text], ['Слова', 'хвост']);
    });
  });
}

const _months = ['янв', 'фев', 'мар', 'апр', 'май', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
