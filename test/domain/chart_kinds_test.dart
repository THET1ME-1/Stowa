import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/chart_cue.dart';
import 'package:stowa/domain/chart_svg.dart';
import 'package:stowa/domain/measures.dart';

// Хозяин 23.12.2026: «Все 6 видов для всех данных должны быть доступны».
void main() {
  final now = DateTime(2026, 12, 22, 10);
  Measure at(DateTime when, double value, String key, {String? unit, String? group}) => Measure(itemId: 'n', key: key, value: value, unit: unit, group: group, at: when, label: key);
  List<Measure> series(String key, List<double> values, {String? unit, String? group}) =>
      [for (final (index, value) in values.indexed) at(DateTime(2026, 12 - (values.length - 1 - index), 10), value, key, unit: unit, group: group)];
  const words = ChartWords(title: 'Т', unit: '', goal: 'цель', months: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'], groups: {});

  // по одному на род данных: группы, сумма, среднее, еда, счётчик, своё
  final kinds = <String, List<Measure>>{
    'money': [...series('money', [100, 300], unit: 'MDL', group: 'food'), ...series('money', [50, 20], unit: 'MDL', group: 'cafe')],
    'income': series('income', [900, 1200], unit: 'MDL'),
    'steps': series('steps', [4000, 9000, 7000]),
    'weight': series('weight', [90, 88, 84.6], unit: 'kg'),
    'calories': series('calories', [1800, 2100], unit: 'kcal'),
    'mileage': series('mileage', [1000, 1500, 2100], unit: 'km'),
    'x:настроен': series('x:настроен', [5, 7, 8]),
  };

  for (final MapEntry(key: of, value: rows) in kinds.entries) {
    for (final kind in ChartKind.values) {
      test('${kind.name} по $of: есть что показать на экране, в файле и на бумаге', () {
        final spec = ChartSpec(kind: kind, of: of);
        for (final list in [rows, [rows.last]]) {
          final shown = switch (kind) {
            ChartKind.line => lineOf(spec, list, now: now).points.length,
            ChartKind.path => pathOf(spec, list, now: now) == null ? 0 : 1,
            ChartKind.levels => levelsOf(spec, list, now: now).length,
            ChartKind.ring => ringOf(spec, list, now: now, period: ChartPeriod.all).parts.length,
            ChartKind.bars => barsOf(spec, list, now: now).bars.length,
            ChartKind.days => daysOf(spec, list, now: now).count,
          };
          expect(shown, greaterThan(0));
          final file = expandCharts(chartBlock(spec), list, (_) => words);
          expect(collapseCharts(file), chartBlock(spec));
          expect(file, anyOf(contains('xychart-beta'), contains('pie showData')));
          expect(chartSvg(spec, list, words, number: (value) => '$value', now: now), isNotNull);
        }
        expect(chartSvg(spec, const [], words, number: (value) => '$value', now: now), isNull);
      });
    }
  }

  group('файл читает и прежняя версия', () {
    test('новый вид лежит линией с пометкой, обратно — тем же видом', () {
      for (final kind in [ChartKind.path, ChartKind.levels]) {
        final json = ChartSpec(kind: kind, of: 'weight').toJson();
        expect((json['kind'], json['view']), ('line', kind.name));
        expect(ChartSpec.fromJson(json)?.kind, kind);
      }
      expect(const ChartSpec(kind: ChartKind.ring, of: 'weight').toJson().containsKey('view'), isFalse);
    });

    test('незнакомая пометка будущей версии — просто линия', () => expect(ChartSpec.fromJson({'kind': 'line', 'view': 'spiral', 'of': 'weight'})?.kind, ChartKind.line));
  });

  group('путь', () {
    test('вес с целью: от максимума к цели, месяцы — насколько ушло', () {
      final path = pathOf(const ChartSpec(kind: ChartKind.path, of: 'weight', goal: 80), kinds['weight']!, now: now)!;
      expect((path.from, path.to, path.current, path.toGoal), (90, 80, 84.6, true));
      expect(path.share, closeTo(.54, .001));
      expect([for (final one in path.changes) (one.month.month, (one.value * 10).round() / 10)], [(11, -2.0), (12, -3.4)]);
    });

    test('цель выше нынешнего: от минимума к цели', () {
      final path = pathOf(const ChartSpec(kind: ChartKind.path, of: 'weight', goal: 95), kinds['weight']!, now: now)!;
      expect((path.from, path.to), (84.6, 95));
      expect(path.share, 0);
    });

    test('цели нет: от минимума к максимуму', () {
      final path = pathOf(const ChartSpec(kind: ChartKind.path, of: 'x:настроен'), kinds['x:настроен']!, now: now)!;
      expect((path.from, path.to, path.share, path.toGoal), (5, 8, 1, false));
    });

    test('траты: месяц к месяцу от нуля, а неполный месяц с полным не сравнивается', () {
      final path = pathOf(const ChartSpec(kind: ChartKind.path, of: 'money'), series('money', [400, 1000, 250], unit: 'MDL'), now: now)!;
      expect((path.current, path.from, path.to, path.share), (250, 0, 1000, .25));
      expect([for (final one in path.changes) (one.month.month, one.value)], [(11, 600.0)]);
    });

    // на кадре 23.12.2026 сон 7,5 ч при цели 8 назывался «Цель достигнута»
    test('сон, шаги и вода растут к цели, с чего бы ни начали', () {
      const spec = ChartSpec(kind: ChartKind.path, of: 'sleep', goal: 8);
      final rows = series('sleep', [9, 6, 7.5], unit: 'h');
      final path = pathOf(spec, rows, now: now)!;
      expect((path.fromTop, path.from, path.left), (false, 6, .5));
      expect(lineOf(spec, rows, now: now).left, .5);
      expect(lineOf(spec, series('sleep', [6, 9], unit: 'h'), now: now).left, 0);
      expect(lineOf(const ChartSpec(kind: ChartKind.line, of: 'weight', goal: 80), kinds['weight']!, now: now).left, closeTo(4.6, .001));
    });
  });

  test('три высоты: столбик от наименьшего до наибольшего за отрезок, не больше шестнадцати', () {
    final rows = [for (var day = 0; day < 200; day++) at(DateTime(2026, 6, 1 + day), 80 + (day % 7), 'weight', unit: 'kg')];
    final levels = levelsOf(const ChartSpec(kind: ChartKind.levels, of: 'weight'), rows, now: now);
    expect(levels.length, inInclusiveRange(10, 16));
    expect((levels.first.low, levels.first.high), (80, 86));
  });

  group('кольцо не только из групп', () {
    RingData ring(String of, List<Measure> rows) => ringOf(ChartSpec(kind: ChartKind.ring, of: of), rows, now: now, period: ChartPeriod.all);

    test('вес: сколько дней в каких пределах, пределы по возрастанию', () {
      final data = ring('weight', [for (final (day, value) in [80.2, 81.0, 83.5, 84.0, 87.9].indexed) at(DateTime(2026, 12, 1 + day), value, 'weight', unit: 'kg')]);
      expect(data.byDays, isTrue);
      expect(data.total, 5);
      expect([for (final one in data.parts) (rangeOf(one.key), one.value)], [((80.0, 82.0), 2.0), ((82.0, 84.0), 1.0), ((84.0, 86.0), 1.0), ((86.0, 88.0), 1.0)]);
    });

    test('одно и то же значение — одна часть', () => expect(ring('weight', [at(now, 80, 'weight', unit: 'kg')]).parts.single.value, 1));

    test('еда: белки, жиры, углеводы за период', () {
      final data = ring('calories', [...kinds['calories']!, at(now, 90, 'protein', unit: 'g'), at(now, 30, 'fat', unit: 'g'), at(now, 200, 'carbs', unit: 'g'), at(now, 10, 'protein', unit: 'g')]);
      expect([for (final one in data.parts) (one.key, one.value)], [('protein', 100.0), ('fat', 30.0), ('carbs', 200.0)]);
      expect((data.total, data.unit, data.byDays), (330, 'g', false));
    });

    test('доходы и пробег — по месяцам', () {
      expect([for (final one in ring('income', kinds['income']!).parts) (monthOfPart(one.key), one.value)], [(DateTime(2026, 11), 900.0), (DateTime(2026, 12), 1200.0)]);
      expect([for (final one in ring('mileage', kinds['mileage']!).parts) one.value], [500, 600]);
    });
  });

  test('календарь веса: день — последнее число, яркость от минимума к максимуму', () {
    final data = daysOf(const ChartSpec(kind: ChartKind.days, of: 'weight'), [
      at(DateTime(2026, 12, 20, 9), 84, 'weight', unit: 'kg'),
      at(DateTime(2026, 12, 20, 20), 86, 'weight', unit: 'kg'),
      at(DateTime(2026, 12, 21), 80, 'weight', unit: 'kg'),
    ], now: now);
    expect(data.valueOn(DateTime(2026, 12, 20)), 86);
    expect((data.levelOn(DateTime(2026, 12, 20)), data.levelOn(DateTime(2026, 12, 21)), data.levelOn(DateTime(2026, 12, 19))), (1, .42, 0));
  });

  test('просьба словами: вид не подменяется', () {
    expect(chartCue('круговая диаграмма веса')?.kind, ChartKind.ring);
    expect(chartCue('кольцо сна')?.kind, ChartKind.ring);
    expect(chartCue('путь веса до 80')?.kind, ChartKind.path);
    expect(chartCue('путь веса до 80')?.goal, 80);
    expect(chartCue('график высот веса')?.kind, ChartKind.levels);
  });
}
