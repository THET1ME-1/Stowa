part of 'chart.dart';

// Все шесть видов — для любых данных (хозяин 23.12.2026). Групп у веса и сна нет, поэтому
// кольцо делит их по-своему, а траты и шаги на пути к цели сравниваются месяцами.

// ———————————————— части кольца

const _rangeMark = 'range:', _monthMark = 'month:';

/// Пределы части «80–82»; null — часть не из пределов.
(double, double)? rangeOf(String key) {
  if (!key.startsWith(_rangeMark)) return null;
  final [_, low, high] = key.substring(_rangeMark.length).split(':');
  return (double.parse(low), double.parse(high));
}

/// Месяц части; null — часть не месяц.
DateTime? monthOfPart(String key) {
  if (!key.startsWith(_monthMark)) return null;
  final [year, month] = key.substring(_monthMark.length).split('-');
  return DateTime(int.parse(year), int.parse(month));
}

/// Из чего складывается кольцо показателя.
enum RingBy { groups, nutrients, months, ranges }

RingBy ringBy(ChartSpec spec, {String? unit}) {
  final of = currentKey(spec.of);
  if (of == 'money' || of == 'workout' || of == noteKey) return RingBy.groups;
  if (nutrients.contains(of)) return RingBy.nutrients;
  if (of == 'income' || of == 'fuel' || countsUp(of, unit: unit)) return RingBy.months;
  return RingBy.ranges;
}

/// За какое время показать кольцо сразу: траты и еду смотрят за месяц, остальное — целиком.
ChartPeriod ringPeriod(ChartSpec spec, Iterable<Measure> all) => spec.of == noteKey ? ChartPeriod.all : switch (ringBy(spec, unit: rowsOf(spec, all).unit)) {
  RingBy.groups || RingBy.nutrients => ChartPeriod.month,
  RingBy.months || RingBy.ranges => ChartPeriod.all,
};

// столбцов по строкам заметки больше на телефоне не подписать
const _mostListed = 12;

/// Мелкие части сверх семи — в «прочее»: больше цветов глаз не различает.
List<ChartPart> _fewParts(List<ChartPart> parts) {
  final own = [for (final one in parts) if (one.key != 'other') one];
  if (own.length <= _mostMonths) return parts;
  final shown = own.take(_mostMonths).toList(), names = {for (final one in shown) one.key};
  return [...shown, ChartPart('other', parts.where((one) => !names.contains(one.key)).fold<double>(0, (sum, one) => sum + one.value))];
}

/// Единица, в которой график показан: у кольца калорий это граммы белков, жиров и углеводов.
String? shownUnit(ChartSpec spec, Iterable<Measure> all) {
  final unit = rowsOf(spec, all).unit;
  return spec.kind == ChartKind.ring && ringBy(spec, unit: unit) == RingBy.nutrients && _nutrientParts(all, (_) => true).isNotEmpty ? 'g' : unit;
}

/// Записи, из которых сложилась часть кольца [key].
List<Measure> rowsOfPart(ChartSpec spec, Iterable<Measure> all, String key) {
  if (nutrients.contains(key)) return rowsOf(ChartSpec(kind: ChartKind.ring, of: key), all).rows;
  final rows = rowsOf(spec, all).rows;
  if (monthOfPart(key) case final month?) return [for (final one in rows) if (one.at.year == month.year && one.at.month == month.month) one];
  if (rangeOf(key) case (final low, final high)?) return [for (final one in pointsOf(spec, all).points) if (one.value >= low && (one.value < high || low == high)) one];
  // «раньше» — всё, чему своей части не нашлось: под касанием показываются самые первые записи
  if (key == 'earlier') return rows.take(5).toList();
  return [for (final one in rows) if ((one.group ?? 'other') == key) one];
}

/// Белки, жиры и углеводы в граммах; ничего из них не записано — пусто.
List<ChartPart> _nutrientParts(Iterable<Measure> all, bool Function(Measure one) inPeriod) => [
  for (final key in const ['protein', 'fat', 'carbs'])
    if (rowsOf(ChartSpec(kind: ChartKind.ring, of: key), all).rows.where(inPeriod).fold<double>(0, (sum, one) => sum + one.value) case final sum when sum > 0) ChartPart(key, sum),
];

// частей больше не различить: давние месяцы складываются в «раньше»
const _mostMonths = 7;

List<ChartPart> _monthParts(ChartSpec spec, List<Measure> all, List<Measure> rows, {required DateTime now, DateTime? from}) {
  final bars = barsOf(spec, all, now: now, months: _monthsFrom(rows.first.at, now)).bars;
  final parts = [for (final bar in bars) if (bar.value > 0 && (from == null || !bar.month.isBefore(from))) ChartPart('$_monthMark${bar.month.year}-${bar.month.month}', bar.value)];
  if (parts.length <= _mostMonths) return parts;
  final old = parts.take(parts.length - _mostMonths).fold<double>(0, (sum, one) => sum + one.value);
  return [...parts.skip(parts.length - _mostMonths), ChartPart('earlier', old)];
}

int _monthsFrom(DateTime first, DateTime now) => math.max(1, (now.year - first.year) * 12 + now.month - first.month + 1);

/// Сколько дней показатель был в каких пределах: «7–8 ч: 12 дней». Шаг круглый, частей до шести.
List<ChartPart> _rangeParts(Iterable<Measure> points) {
  final days = {for (final one in points) _day(one.at): one.value}.values.toList();
  if (days.isEmpty) return const [];
  final low = days.reduce(math.min), high = days.reduce(math.max);
  if (high == low) return [ChartPart('${_rangeMark}0:${_tidy(low)}:${_tidy(low)}', days.length.toDouble())];
  final step = _roundStep((high - low) / 4), first = (low / step).floor();
  final counts = <int, int>{};
  for (final value in days) {
    // шаг бывает дробным: 0,3 / 0,1 в двоичных числах чуть меньше трёх
    final at = (value / step + 1e-9).floor() - first;
    counts[at] = (counts[at] ?? 0) + 1;
  }
  return [
    for (final at in counts.keys.toList()..sort()) ChartPart('$_rangeMark$at:${_tidy((first + at) * step)}:${_tidy((first + at + 1) * step)}', counts[at]!.toDouble()),
  ];
}

/// Ближайший сверху круглый шаг: 1, 2, 5, 10, 20…
double _roundStep(double rough) {
  final power = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  return power * [1, 2, 5, 10].firstWhere((one) => one * power >= rough - 1e-9);
}

// ———————————————— путь к цели

// чего добиваются побольше: у них цель сверху, с какого бы дня ни начали
const _moreIsBetter = {'sleep', 'steps', 'water', 'protein', 'workout', 'income'};

/// Идут ли к цели вниз: худеют, тратят меньше. Начинали выше цели — значит вниз.
bool _goesDown(ChartSpec spec, double first, double goal) => !_moreIsBetter.contains(currentKey(spec.of)) && first > goal;

double _leftTo(double goal, double current, {required bool down}) => math.max(0, down ? current - goal : goal - current);

class PathData {
  const PathData({required this.from, required this.to, required this.current, required this.share, required this.toGoal, required this.left, required this.fromTop, required this.byMonths, required this.changes, required this.unit});

  /// Края пути: от максимума (худеют) или минимума (копят) до цели. Цели нет — до максимума.
  /// Месяц трат или шагов набирается с нуля.
  final double from;
  final double to;
  final double current;

  /// Пройдено, от 0 до 1.
  final double share;
  final bool toGoal;

  /// Сколько осталось; цели нет или она пройдена — ноль.
  final double left;

  /// [from] — максимум, а не минимум.
  final bool fromTop;

  /// Сравниваются месяцы целиком (траты, шаги), а не отдельные записи.
  final bool byMonths;

  /// Насколько прибавилось или ушло за месяц.
  /// У чисел заметки без дат — от строки к строке, [label] — её название.
  final List<({DateTime month, double value, String? label})> changes;
  final String? unit;
}

/// Пустой показатель — null.
PathData? pathOf(ChartSpec spec, Iterable<Measure> all, {required DateTime now, int months = 8}) {
  final list = all.toList();
  final (:rows, :unit) = rowsOf(spec, list);
  if (rows.isEmpty) return null;
  final of = currentKey(spec.of);
  final listed = rows.any(isListed);
  final byMonths = !listed && (sumsUp(of, unit: unit) || sumsInDay(of, unit: unit) || countsUp(of, unit: unit));
  final shown = _monthsFrom(rows.first.at, now);
  // чем закончился каждый месяц: сумма месяца или последняя запись
  final closed = <({DateTime month, double value, String? label})>[];
  if (listed) {
    // последние: нынешнее число — из последней строки
    closed.addAll([for (final one in rows.skip(math.max(0, rows.length - _mostListed))) (month: one.at, value: one.value, label: one.label)]);
  } else if (byMonths) {
    closed.addAll([for (final bar in barsOf(spec, list, now: now, months: shown).bars) if (bar.value > 0) (month: bar.month, value: bar.value, label: null)]);
  } else {
    for (final one in rows) {
      final month = DateTime(one.at.year, one.at.month);
      if (closed.lastOrNull?.month == month) closed.removeLast();
      closed.add((month: month, value: one.value, label: null));
    }
  }
  final values = byMonths ? [for (final one in closed) one.value] : [for (final one in rows) one.value];
  final current = values.lastOrNull ?? 0;
  final low = values.isEmpty ? 0.0 : values.reduce(math.min), high = values.isEmpty ? 0.0 : values.reduce(math.max);
  final goal = goalOf(spec, list, current: current);
  final down = !byMonths && goal != null && _goesDown(spec, values.first, goal);
  final from = down ? high : (byMonths ? 0.0 : low), to = goal ?? high;
  // этот месяц ещё идёт: его сумма рядом с полным месяцем — не «ушло»
  final unfinished = sumsUp(of, unit: unit) || countsUp(of, unit: unit) ? DateTime(now.year, now.month) : null;
  final share = to == from ? 1.0 : ((current - from) / (to - from)).clamp(0.0, 1.0);
  final recent = DateTime(now.year, now.month - months + 1);
  return PathData(
    from: from,
    to: to,
    current: current,
    share: share,
    toGoal: goal != null,
    left: goal == null ? 0 : _leftTo(goal, current, down: down),
    fromTop: down,
    byMonths: byMonths,
    unit: unit,
    changes: [
      for (var at = 1; at < closed.length; at++)
        if (listed || (!closed[at].month.isBefore(recent) && closed[at].month != unfinished))
          (month: closed[at].month, value: closed[at].value - closed[at - 1].value, label: closed[at].label),
    ],
  );
}

// ———————————————— три высоты

/// Отрезок времени: от наименьшего до наибольшего.
class ChartLevel {
  const ChartLevel({required this.low, required this.high, required this.last});
  final double low;
  final double high;

  /// Последняя запись отрезка: по касанию открывается она.
  final Measure last;
}

const _mostLevels = 15;

List<ChartLevel> levelsOf(ChartSpec spec, Iterable<Measure> all, {required DateTime now, ChartPeriod period = ChartPeriod.all}) {
  final points = lineOf(spec, all, now: now, period: period).points;
  if (points.isEmpty) return const [];
  final first = _day(points.first.at);
  int dayOf(Measure one) => (_day(one.at).difference(first).inHours / 24).round();
  final width = math.max(1, ((dayOf(points.last) + 1) / _mostLevels).ceil());
  final levels = <int, ChartLevel>{};
  for (final one in points) {
    final at = dayOf(one) ~/ width, known = levels[at];
    levels[at] = ChartLevel(low: math.min(known?.low ?? one.value, one.value), high: math.max(known?.high ?? one.value, one.value), last: one);
  }
  return levels.values.toList();
}
