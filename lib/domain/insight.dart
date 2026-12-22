/// Связь одного показателя с другим по дням: «Когда сон меньше 6 ч, калории в среднем больше на
/// 400 ккал».
///
/// Чисел у человека много, и какие-нибудь два всегда совпадут случайно. Поэтому связь
/// называется, только если дней хватает, разница заметна и перемешанные данные почти никогда не
/// дают такой же. Сравнений много — порог строже. Нет такой связи — молчим.
library;

import 'dart:math';

import 'chart.dart';
import 'measures.dart';

class Insight {
  const Insight({required this.cause, this.below, this.unit, this.label = '', required this.difference, this.effectUnit, required this.days});

  /// Показатель, от которого зависит.
  final String cause;

  /// «Меньше столько-то»; null — дни, когда [cause] вообще был: с тренировкой и без неё.
  final double? below;
  final String? unit;

  /// Название своего показателя, как его пишет человек.
  final String label;

  /// На сколько больше (или меньше нуля — меньше) в такие дни.
  final double difference;
  final String? effectUnit;

  /// Общих дней.
  final int days;

  @override
  String toString() => '$cause ${below ?? 'есть'} ${unit ?? ''} → ${difference.toStringAsFixed(3)} ${effectUnit ?? ''} ($days)';
}

/// Общих дней и дней с каждой стороны — не меньше.
const _leastDays = 20;
const _leastSide = 7;

/// Разница не меньше такой доли среднего.
const _leastShare = .08;

/// Столько перемешиваний: порог с поправкой на число сравнений бывает меньше тысячной.
const _shuffles = 20000;
const _chance = .01;

/// Показатели, у которых день сам по себе ничего не говорит: вес идёт неделями, а пробег и
/// счётчик только растут.
bool _daily(String key, String? unit) => key != 'weight' && key != 'consumption' && key != 'fuel' && !countsUp(key, unit: unit);

/// Одно и то же разными числами: белки и калории, жим и тренировка.
String _family(String key, String? unit) {
  if (nutrients.contains(key)) return 'food';
  if (key.startsWith('pressure')) return 'pressure';
  if (key == 'workout' || (key.startsWith('x:') && (unit == 'kg' || unit == 'lb' || unit == 'x'))) return 'workout';
  return key;
}

/// Важно, было ли это в тот день, а не сколько: тренировка, принятое лекарство.
bool _eventful(String key, String? unit) => key == 'workout' || (key.startsWith('x:') && const {'mg', 'mcg', 'iu', 'u', 'tab', 'drop'}.contains(unit));

class _Series {
  _Series(this.key, this.unit, this.label, this.days);

  final String key;
  final String? unit;
  final String label;
  final Map<int, double> days;
}

int _dayNumber(DateTime at) => DateTime.utc(at.year, at.month, at.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

_Series _seriesOf(String key, List<Measure> all) {
  final (:rows, :unit) = rowsOf(ChartSpec(kind: ChartKind.line, of: key), all);
  final sums = <int, double>{}, counts = <int, int>{};
  for (final one in rows) {
    final day = _dayNumber(one.at);
    sums[day] = (sums[day] ?? 0) + one.value;
    counts[day] = (counts[day] ?? 0) + 1;
  }
  final whole = sumsInDay(key, unit: unit);
  return _Series(key, unit, rows.isEmpty ? '' : rows.last.label, {for (final entry in sums.entries) entry.key: whole ? entry.value : entry.value / counts[entry.key]!});
}

double _mean(Iterable<double> values) => values.fold<double>(0, (sum, one) => sum + one) / values.length;

double _spread(List<double> values, double mean) => values.fold<double>(0, (sum, one) => sum + (one - mean) * (one - mean)) / max(1, values.length - 1);

/// Отличие групп в долях разброса (критерий Уэлча).
double _score(List<double> values, List<bool> inside) {
  final first = <double>[], second = <double>[];
  for (final (index, value) in values.indexed) {
    (inside[index] ? first : second).add(value);
  }
  final one = _mean(first), two = _mean(second);
  final noise = _spread(first, one) / first.length + _spread(second, two) / second.length;
  return noise <= 0 ? 0 : (one - two) / sqrt(noise);
}

/// Без общего хода: из дня вычтено среднее двух недель вокруг него. Иначе всё, что растёт, было
/// бы связано со всем, что падает.
List<double> _detrended(List<int> days, List<double> values) => [
  for (final (index, day) in days.indexed) values[index] - _mean([for (final (other, near) in days.indexed) if ((near - day).abs() <= 7) values[other]]),
];

/// Круглое число рядом: порог «6 ч», а не «6,13».
double _nice(double value, double range) {
  final rough = range / 12;
  final power = pow(10, (log(rough) / ln10).floor()).toDouble();
  final step = [1.0, 2.0, 5.0, 10.0].map((one) => one * power).firstWhere((one) => one >= rough, orElse: () => 10 * power);
  return double.parse(((value / step).round() * step).toStringAsFixed(4));
}

/// С чем заметнее всего связан показатель [of]; null — ни с чем или данных мало.
Insight? insightOf(String of, List<Measure> all) => _search(of, all).last;

/// То же с передышками: на сайте отдельного потока нет, и счёт целиком задержал бы кадры.
Future<Insight?> insightInTurns(String of, List<Measure> all) async {
  final busy = Stopwatch()..start();
  Insight? found;
  for (final step in _search(of, all)) {
    found = step;
    if (busy.elapsedMilliseconds < 6) continue;
    await Future<void>.delayed(Duration.zero);
    busy.reset();
  }
  return found;
}

// счёт по кускам: пустые шаги — места для передышки, последний — ответ
Iterable<Insight?> _search(String of, List<Measure> all) sync* {
  yield null;
  final target = currentKey(of);
  final keys = {for (final one in all) if (!one.goal && one.key.isNotEmpty) one.key}.toList()..sort();
  if (!keys.contains(target)) return;
  final effect = _seriesOf(target, all);
  if (!_daily(target, effect.unit) || _eventful(target, effect.unit) || effect.days.length < _leastDays) return;

  final tries = <({_Series cause, double? below, List<double> values, List<double> plain, List<bool> inside, double score})>[];
  for (final key in keys) {
    if (key == target) continue;
    yield null;
    final cause = _seriesOf(key, all);
    if (!_daily(key, cause.unit) || _family(key, cause.unit) == _family(target, effect.unit) || cause.days.isEmpty) continue;
    void consider(List<int> days, List<bool> inside, double? below) {
      final many = inside.where((one) => one).length;
      if (days.length < _leastDays || many < _leastSide || days.length - many < _leastSide) return;
      final values = [for (final day in days) effect.days[day]!];
      final plain = _detrended(days, values);
      tries.add((cause: cause, below: below, values: values, plain: plain, inside: inside, score: _score(plain, inside)));
    }

    if (_eventful(key, cause.unit)) {
      // дни без записи считаются днями без тренировки, пока её вообще отмечают
      final first = cause.days.keys.reduce(min), last = cause.days.keys.reduce(max);
      final days = [for (final day in effect.days.keys) if (day >= first && day <= last) day]..sort();
      consider(days, [for (final day in days) cause.days.containsKey(day)], null);
      continue;
    }
    final days = [for (final day in effect.days.keys) if (cause.days.containsKey(day)) day]..sort();
    if (days.length < _leastDays) continue;
    final sorted = [for (final day in days) cause.days[day]!]..sort();
    final range = sorted[(sorted.length * .95).floor()] - sorted[(sorted.length * .05).floor()];
    if (range <= 0) continue;
    final cuts = {for (final share in const [1 / 3, 1 / 2, 2 / 3]) _nice(sorted[(sorted.length * share).floor()], range)};
    for (final cut in cuts) {
      consider(days, [for (final day in days) cause.days[day]! < cut], cut);
    }
  }
  if (tries.isEmpty) return;

  tries.sort((a, b) => b.score.abs().compareTo(a.score.abs()));
  for (final one in tries) {
    // дальше только слабее, а перемешивание недёшево
    if (one.score.abs() < 3) return;
    final inside = [for (final (index, value) in one.values.indexed) if (one.inside[index]) value];
    final outside = [for (final (index, value) in one.values.indexed) if (!one.inside[index]) value];
    final difference = _mean(inside) - _mean(outside);
    if (difference.sign != one.score.sign || difference.abs() < _mean(one.values).abs() * _leastShare) continue;
    // перемешанные дни дают такую же разницу реже, чем раз на сто, — с поправкой на число сравнений
    final allowed = _shuffles * _chance / tries.length;
    final random = Random(7);
    final mixed = [...one.inside];
    var as = 0;
    for (var round = 0; round < _shuffles && as <= allowed; round++) {
      mixed.shuffle(random);
      if (_score(one.plain, mixed).abs() >= one.score.abs()) as++;
      if (round % 100 == 99) yield null;
    }
    if (as > allowed) continue;
    yield Insight(cause: one.cause.key, below: one.below, unit: one.cause.unit, label: one.cause.label, difference: difference, effectUnit: effect.unit, days: one.values.length);
    return;
  }
}
