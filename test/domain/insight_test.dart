import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/insight.dart';
import 'package:stowa/domain/measures.dart';

// Связи между числами (22.12.2026): только заметные и не случайные
void main() {
  final start = DateTime(2026, 9, 1);
  Measure one(String key, int day, double value, {String? unit, String? group, String label = ''}) =>
      Measure(itemId: 'd$day', key: key, value: value, at: DateTime(start.year, start.month, start.day + day), unit: unit, group: group, label: label);

  // сон 5–8 ч, калории зависят от него и немного шумят
  List<Measure> linked(int days, {double effect = 500, int seed = 1}) {
    final random = Random(seed);
    return [
      for (var day = 0; day < days; day++)
        ...() {
          final sleep = 5 + random.nextInt(7) / 2;
          return [one('sleep', day, sleep, unit: 'h'), one('calories', day, 2000 + (sleep < 6.5 ? effect : 0) + random.nextInt(300) - 150, unit: 'kcal')];
        }(),
    ];
  }

  test('заметная связь найдена, с порогом и разницей', () {
    final got = insightOf('calories', linked(60))!;
    expect((got.cause, got.unit), ('sleep', 'h'));
    expect(got.below, inInclusiveRange(6, 7));
    expect(got.difference, inInclusiveRange(350, 600));
    // и со стороны сна: калорий меньше порога — сна больше
    final back = insightOf('sleep', linked(60))!;
    expect((back.cause, back.difference > 0), ('calories', true));
  });

  test('данных мало — молчим', () {
    expect(insightOf('calories', linked(18)), isNull);
    expect(insightOf('calories', const []), isNull);
  });

  test('слабая разница — не связь', () {
    expect(insightOf('calories', linked(80, effect: 60)), isNull);
  });

  // сторож от выдумок: двести наборов чистого шума, десять показателей в каждом
  test('шум за связь не выдаётся', () {
    var found = 0;
    for (var seed = 0; seed < 200; seed++) {
      final random = Random(seed);
      final all = [
        for (var day = 0; day < 60; day++) ...[
          one('calories', day, 1500 + random.nextInt(1500).toDouble(), unit: 'kcal'), one('sleep', day, 5 + random.nextInt(9) / 2, unit: 'h'), one('steps', day, 2000 + random.nextInt(12000).toDouble()), //
          one('pulse', day, 55 + random.nextInt(30).toDouble()), one('water', day, .5 + random.nextInt(8) / 4, unit: 'l'), one('money', day, 50 + random.nextInt(900).toDouble(), unit: 'MDL', group: 'food'),
          if (random.nextBool()) one('workout', day, 40, unit: 'min', group: 'run'),
          for (var own = 0; own < 4; own++) one('x:own$own', day, 1 + random.nextInt(10).toDouble(), label: 'own$own'),
        ],
      ];
      if (insightOf('calories', all) != null) found++;
    }
    expect(found, lessThanOrEqualTo(4));
  });

  test('общий ход — не связь: одно растёт, другое падает само по себе', () {
    final random = Random(3);
    final all = [for (var day = 0; day < 90; day++) ...[one('steps', day, 4000 + day * 80 + random.nextInt(900).toDouble()), one('pulse', day, 85 - day * .25 + random.nextInt(5))]];
    expect(insightOf('pulse', all), isNull);
  });

  test('очевидное не называется: белки с калориями, жим с тренировкой, верхнее давление с нижним', () {
    final random = Random(4);
    final all = [
      for (var day = 0; day < 60; day++) ...() {
        final size = random.nextInt(10).toDouble();
        return [one('calories', day, 1500 + size * 150, unit: 'kcal'), one('protein', day, 50 + size * 8, unit: 'g'), one('pressure', day, 110 + size * 3), one('pressure_low', day, 70 + size * 2)];
      }(),
    ];
    // калории с давлением связаны честно, а белки с калориями — одно и то же
    expect(insightOf('protein', [for (final one in all) if (nutrients.contains(one.key)) one]), isNull);
    expect(insightOf('pressure', [for (final one in all) if (one.key.startsWith('pressure')) one]), isNull);
  });

  test('дни с тренировкой против дней без неё', () {
    final random = Random(5);
    final all = [
      for (var day = 0; day < 60; day++) ...() {
        final ran = random.nextInt(3) == 0;
        return [if (ran) one('workout', day, 40, unit: 'min', group: 'run'), one('sleep', day, 6.5 + (ran ? 1.2 : 0) + random.nextInt(5) / 10, unit: 'h')];
      }(),
    ];
    final got = insightOf('sleep', all)!;
    expect((got.cause, got.below), ('workout', null));
    expect(got.difference, inInclusiveRange(1, 1.4));
  });

  test('вес, пробег и показания счётчиков в связи не идут', () {
    final random = Random(6);
    final all = [for (var day = 0; day < 60; day++) ...() {
      final sleep = 5 + random.nextInt(7) / 2;
      return [one('sleep', day, sleep, unit: 'h'), one('weight', day, 80 - sleep * 3, unit: 'kg'), one('mileage', day, 100000 + sleep * 9000, unit: 'km'), one('x:вода', day, sleep * 30, unit: 'm3', label: 'вода')];
    }()];
    expect(insightOf('sleep', all), isNull);
    expect(insightOf('weight', all), isNull);
  });

  test('на одних данных ответ один и тот же, с передышками — тоже', () async {
    final all = linked(60);
    expect((await insightInTurns('calories', all)).toString(), insightOf('calories', all).toString());
    expect(await insightInTurns('calories', linked(18)), isNull);
    expect(insightOf('calories', all).toString(), insightOf('calories', all.reversed.toList()).toString());
  });
}
