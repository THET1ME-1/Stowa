/// Графики по записям из заметок: что считать ([ChartSpec]), сам счёт и блок в файле.
///
/// В тексте заметки лежит блок Mermaid с одной строкой настройки `%% stowa: {…}`; числа в
/// него дописывает только файл на диске ([expandCharts]), чтобы график видел и Obsidian.
/// Прочитанный файл снова сворачивается до настройки ([collapseCharts]): новая точка не
/// правит заметку и не плодит версий в истории.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'measures.dart';
import 'money.dart' show currencyOf;
import 'note_numbers.dart';

part 'chart_parts.dart';

/// Линия к цели, путь от максимума к цели, три высоты, кольцо частей, столбцы по месяцам,
/// календарь дней. Любой вид годится любому показателю.
enum ChartKind {
  line,
  path,
  levels,
  ring,
  bars,
  days;

  /// Вид показывает цель.
  bool get hasGoal => this == line || this == path || this == levels;
}

// версии до 0.1.10 этих видов не знают и показали бы вместо графика код: для них это линия
const _asLine = {ChartKind.path, ChartKind.levels};

enum ChartPeriod { month, quarter, year, all }

class ChartSpec {
  const ChartSpec({required this.kind, required this.of, this.unit, this.goal, this.goalAt, this.title, this.lang});

  final ChartKind kind;

  /// Ключ записей: [Measure.key].
  final String of;
  final String? unit;
  final double? goal;

  /// Когда цель поставили на графике: цель, названная позже заметкой, главнее.
  final DateTime? goalAt;

  /// Свой заголовок; null — название показателя.
  final String? title;

  /// Язык подписей в файле: два устройства с разным языком иначе переписывали бы его по кругу.
  final String? lang;

  ChartSpec copyWith({ChartKind? kind, String? unit, double? goal, DateTime? goalAt, bool noGoal = false, String? lang}) => ChartSpec(
    kind: kind ?? this.kind,
    of: of,
    unit: unit ?? this.unit,
    goal: noGoal ? null : goal ?? this.goal,
    goalAt: goalAt ?? this.goalAt,
    title: title,
    lang: lang ?? this.lang,
  );

  Map<String, Object?> toJson() => {
    'kind': _asLine.contains(kind) ? ChartKind.line.name : kind.name,
    'view': ?(_asLine.contains(kind) ? kind.name : null),
    'of': of,
    'unit': ?unit,
    'goal': ?(goal == null ? null : _tidy(goal!)),
    'goalAt': ?goalAt?.toIso8601String(),
    'title': ?title,
    'lang': ?lang,
  };

  static ChartSpec? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final kind = _asLine.where((one) => one.name == json['view']).firstOrNull ?? ChartKind.values.where((one) => one.name == json['kind']).firstOrNull;
    final of = json['of'];
    if (kind == null || of is! String || of.isEmpty) return null;
    String? text(String key) => json[key] is String && (json[key] as String).trim().isNotEmpty ? json[key] as String : null;
    return ChartSpec(
      kind: kind,
      of: of,
      unit: text('unit'),
      goal: json['goal'] is num ? (json['goal'] as num).toDouble() : null,
      goalAt: DateTime.tryParse(text('goalAt') ?? ''),
      title: text('title'),
      lang: text('lang'),
    );
  }

  @override
  bool operator ==(Object other) => other is ChartSpec && jsonEncode(other.toJson()) == jsonEncode(toJson());
  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

num _tidy(double value) {
  final round = (value * 100).round() / 100;
  return round == round.roundToDouble() ? round.round() : round;
}

/// Как показатель складывается за месяц: траты, шаги и минуты — суммой, вес и сон — средним.
bool sumsUp(String key, {String? unit}) => switch (currentKey(key)) {
  'money' || 'income' || 'workout' || 'steps' || 'water' => true,
  // съеденное за месяц никто не считает: столбец — средний день
  'fuel' => true,
  // суммы по дням складываются в месяц, прочие числа заметки — средним
  noteKey => unit != null && currencyOf(unit) != null,
  'weight' || 'sleep' || 'pulse' || 'pressure' || 'pressure_low' || 'mileage' || 'consumption' || 'calories' || 'protein' || 'fat' || 'carbs' => false,
  // «ммоль/л» и «м³» показывает анализ или счётчик: сумма таких показаний ничего не значит
  _ => unit != null && unit != '%' && !isCompoundUnit(unit),
};

/// Вид, который показателю подходит сам.
ChartKind kindFor(String key) => switch (key) {
  'money' || noteKey => ChartKind.ring,
  'workout' => ChartKind.days,
  'steps' || 'water' || 'income' || 'fuel' || 'mileage' => ChartKind.bars,
  _ => ChartKind.line,
};

DateTime _day(DateTime at) => DateTime(at.year, at.month, at.day);

/// Записи графика по порядку и единица, в которой они сложены. Другая единица (фунты среди
/// килограммов, евро среди леев) не складывается; без единицы — считается главной.
({List<Measure> rows, String? unit}) rowsOf(ChartSpec spec, Iterable<Measure> all) {
  final of = currentKey(spec.of);
  final own = [for (final one in all) if (one.key == of && !one.goal) one]..sort((a, b) => a.at.compareTo(b.at));
  var unit = spec.unit;
  if (unit == null) {
    final counts = <String, int>{};
    for (final one in own) {
      if (one.unit case final unit?) counts[unit] = (counts[unit] ?? 0) + 1;
    }
    for (final entry in counts.entries) {
      if (unit == null || entry.value > counts[unit]!) unit = entry.key;
    }
  }
  // дни тренировок считаются в любой единице: километры и минуты — всё равно тренировка
  if (spec.of == 'workout' && spec.kind == ChartKind.days) return (rows: own, unit: unit);
  return (rows: [for (final one in own) if (one.unit == null || one.unit == unit) one], unit: unit);
}

/// Пишется частями, а смотрят на день: завтрак и обед, два такси, вода по стакану. Вес и
/// настроение, названные дважды, — две точки. Шагомер показывает накопленное, его не складывать.
bool sumsInDay(String key, {String? unit}) => switch (key) {
  'money' || 'income' || 'workout' || 'water' => true,
  _ => nutrients.contains(key) || (key.startsWith('x:') && const {'p', 'min', 'km', 'mi', 'l', 'kcal', 'x', 'mg', 'mcg', 'iu', 'u', 'tab', 'drop'}.contains(unit)),
};

/// Показание счётчика: само оно только растёт, а смотрят, сколько набежало за месяц.
bool countsUp(String key, {String? unit}) => key == 'mileage' || (key.startsWith('x:') && (unit == 'm3' || unit == 'kwh'));

/// Точки линии: записи по порядку, а складываемое — суммой за день.
({List<Measure> points, String? unit}) pointsOf(ChartSpec spec, Iterable<Measure> all) {
  final (:rows, :unit) = rowsOf(spec, all);
  if (!sumsInDay(currentKey(spec.of), unit: unit)) return (points: rows, unit: unit);
  final points = <Measure>[];
  for (final one in rows) {
    final last = points.lastOrNull;
    if (last == null || _day(last.at) != _day(one.at)) {
      points.add(one);
      continue;
    }
    // касание точки открывает последнюю заметку дня
    points.last = Measure(itemId: one.itemId, key: one.key, value: last.value + one.value, at: one.at, unit: unit, label: one.label);
  }
  return (points: points, unit: unit);
}

DateTime? _from(ChartPeriod period, DateTime now) => switch (period) {
  ChartPeriod.month => DateTime(now.year, now.month, now.day - 30),
  ChartPeriod.quarter => DateTime(now.year, now.month, now.day - 91),
  ChartPeriod.year => DateTime(now.year - 1, now.month, now.day),
  ChartPeriod.all => null,
};

class LineData {
  const LineData({required this.points, required this.unit, this.current, this.top, this.goal, this.left = 0});

  /// Сколько осталось до цели; пройдена или её нет — ноль.
  final double left;
  final List<Measure> points;
  final String? unit;
  final Measure? current;

  /// Наибольшее за всё время, какой бы период ни показывали.
  final Measure? top;
  final double? goal;
}

LineData lineOf(ChartSpec spec, Iterable<Measure> all, {required DateTime now, ChartPeriod period = ChartPeriod.all}) {
  final list = all.toList();
  final (points: rows, :unit) = pointsOf(spec, list);
  Measure? top;
  for (final one in rows) {
    if (top == null || one.value > top.value) top = one;
  }
  final from = _from(period, now);
  final points = [for (final one in rows) if (from == null || !one.at.isBefore(from)) one];
  final goal = goalOf(spec, list, current: rows.lastOrNull?.value);
  final left = goal == null || rows.isEmpty ? 0.0 : _leftTo(goal, rows.last.value, down: _goesDown(spec, rows.first.value, goal));
  return LineData(points: points, unit: unit, current: rows.lastOrNull, top: top, goal: goal, left: left);
}

/// Цель: названная последней — на графике или заметкой. «Цель 78» без названия берётся,
/// только если похожа на нынешнее значение: «цель 10000» — про шаги, а не про вес.
double? goalOf(ChartSpec spec, Iterable<Measure> all, {double? current}) {
  Measure? said;
  final of = currentKey(spec.of);
  for (final one in all) {
    if (!one.goal || (one.key.isNotEmpty && one.key != of)) continue;
    if (one.unit != null && spec.unit != null && one.unit != spec.unit) continue;
    if (one.key.isEmpty && (current == null || !spec.kind.hasGoal || one.value < current * .5 || one.value > current * 1.5)) continue;
    if (said == null || !one.at.isBefore(said.at)) said = one;
  }
  if (said == null) return spec.goal;
  if (spec.goal != null && spec.goalAt != null && spec.goalAt!.isAfter(said.at)) return spec.goal;
  return said.value;
}

class ChartPart {
  const ChartPart(this.key, this.value);
  final String key;
  final double value;
}

/// Части по убыванию, «прочее» последним.
List<ChartPart> _parts(Iterable<Measure> rows) {
  final sums = <String, double>{};
  for (final one in rows) {
    final key = one.group ?? 'other';
    sums[key] = (sums[key] ?? 0) + one.value;
  }
  return [for (final entry in sums.entries) if (entry.value > 0) ChartPart(entry.key, entry.value)]
    ..sort((a, b) => a.key == 'other' ? 1 : (b.key == 'other' ? -1 : b.value.compareTo(a.value)));
}

class RingData {
  const RingData({required this.parts, required this.total, required this.unit, this.byDays = false});
  final List<ChartPart> parts;
  final double total;
  final String? unit;

  /// Величина части — число дней в пределах [rangeOf], а не сам показатель.
  final bool byDays;
}

/// Кольцо: «месяц» — нынешний календарный, «три месяца» — он и два прошлых. Что считать
/// частью, решает [ringBy]; период не назван — свой у показателя ([ringPeriod]).
RingData ringOf(ChartSpec spec, Iterable<Measure> all, {required DateTime now, ChartPeriod? period}) {
  final list = all.toList();
  final (:rows, :unit) = rowsOf(spec, list);
  final from = switch (period ?? ringPeriod(spec, list)) {
    ChartPeriod.month => DateTime(now.year, now.month),
    ChartPeriod.quarter => DateTime(now.year, now.month - 2),
    ChartPeriod.year => DateTime(now.year, now.month - 11),
    ChartPeriod.all => null,
  };
  bool inPeriod(Measure one) => from == null || !one.at.isBefore(from);
  RingData ring(List<ChartPart> parts, {String? unit, bool byDays = false}) =>
      RingData(parts: parts, total: parts.fold(0, (sum, one) => sum + one.value), unit: unit, byDays: byDays);
  final parts = switch (ringBy(spec, unit: unit)) {
    RingBy.groups => _fewParts(_parts(rows.where(inPeriod))),
    RingBy.nutrients => _nutrientParts(list, inPeriod),
    RingBy.months => rows.isEmpty ? const <ChartPart>[] : _monthParts(spec, list, rows, now: now, from: from),
    RingBy.ranges => const <ChartPart>[],
  };
  if (ringBy(spec, unit: unit) == RingBy.groups) return ring(parts, unit: unit);
  if (parts.isNotEmpty) return ring(parts, unit: ringBy(spec, unit: unit) == RingBy.nutrients ? 'g' : unit);
  // частей своих нет (калории без БЖУ, одно показание счётчика) — дни по значениям
  return ring(_rangeParts(pointsOf(spec, list).points.where(inPeriod)), unit: unit, byDays: true);
}

class ChartBar {
  const ChartBar({required this.month, required this.value, required this.parts, this.label});
  final DateTime month;

  /// Название строки заметки: у чисел без дат столбец — строка, а не месяц.
  final String? label;
  final double value;
  final List<ChartPart> parts;
}

class BarsData {
  const BarsData({required this.bars, required this.average, required this.unit});
  final List<ChartBar> bars;

  /// Среднее законченных месяцев, где что-то было. Таких нет — null.
  final double? average;
  final String? unit;
}

BarsData barsOf(ChartSpec spec, Iterable<Measure> all, {required DateTime now, int months = 8}) {
  final (rows: said, :unit) = rowsOf(spec, all);
  if (said.any(isListed)) {
    return BarsData(bars: [for (final one in said.take(_mostListed)) ChartBar(month: one.at, value: one.value, parts: const [], label: one.label)], average: null, unit: unit);
  }
  final sums = sumsUp(spec.of, unit: unit);
  // калории и дозы — средний день месяца, а пишут их частями
  final rows = !sums && sumsInDay(currentKey(spec.of), unit: unit) ? pointsOf(spec, all).points : said;
  final grows = countsUp(currentKey(spec.of), unit: unit);
  final bars = <ChartBar>[];
  for (var back = months - 1; back >= 0; back--) {
    final month = DateTime(now.year, now.month - back);
    final own = [for (final one in rows) if (one.at.year == month.year && one.at.month == month.month) one];
    if (grows && rows.isNotEmpty) {
      // от последнего показания до этого месяца; первого показания сравнить не с чем
      final before = rows.lastWhere((one) => one.at.isBefore(month), orElse: () => own.isEmpty ? rows.first : own.first);
      final passed = own.isEmpty ? 0.0 : math.max(0.0, own.last.value - before.value);
      bars.add(ChartBar(month: month, value: passed, parts: passed > 0 ? [ChartPart('other', passed)] : const []));
      continue;
    }
    final sum = own.fold<double>(0, (total, one) => total + one.value);
    final parts = _parts(own)..sort((a, b) => b.value.compareTo(a.value));
    bars.add(ChartBar(month: month, value: own.isEmpty ? 0 : (sums ? sum : sum / own.length), parts: parts));
  }
  final done = [for (final bar in bars.take(months - 1)) if (bar.value > 0) bar.value];
  return BarsData(bars: bars, average: done.isEmpty ? null : done.reduce((a, b) => a + b) / done.length, unit: unit);
}

class DaysData {
  const DaysData({required this.start, required this.end, required this.values, required this.rows, required this.thisWeek, this.floor = 0});

  /// С чего считается яркость: у трат с нуля, у веса — с наименьшего, иначе все дни одинаковы.
  final double floor;

  /// Понедельник первой недели и последний показанный день.
  final DateTime start;
  final DateTime end;
  final Map<DateTime, double> values;
  final List<Measure> rows;
  final int thisWeek;

  int get count => values.length;
  double valueOn(DateTime day) => values[_day(day)] ?? 0;

  /// Яркость дня: 0 — записи нет, дальше три ступени.
  double levelOn(DateTime day) {
    final value = values[_day(day)];
    if (value == null || (floor == 0 && value <= 0)) return 0;
    final high = values.values.reduce(math.max);
    final share = high == floor ? 1.0 : (value - floor) / (high - floor);
    return share < .4 ? .42 : (share < .7 ? .68 : 1);
  }
}

const chartWeeks = 16;

DaysData daysOf(ChartSpec spec, Iterable<Measure> all, {required DateTime now, int weeks = chartWeeks}) {
  final (:rows, :unit) = rowsOf(spec, all);
  final of = currentKey(spec.of);
  // шагомер и весы показывают итог дня: второе число за день — новое, а не добавка
  final adds = of != 'steps' && (sumsUp(of, unit: unit) || sumsInDay(of, unit: unit));
  final today = _day(now);
  final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
  final start = DateTime(monday.year, monday.month, monday.day - 7 * (weeks - 1));
  final shown = [for (final one in rows) if (!one.at.isBefore(start) && !_day(one.at).isAfter(today)) one];
  final values = <DateTime, double>{};
  for (final one in shown) {
    // километр бега — примерно шесть минут: яркость клетки сравнима у минут и километров
    // силовая без минут («жим 60х8х3») — обычная тренировка в три четверти часа
    final value = one.key != 'workout' ? one.value : switch (one.unit) {
      'km' || 'mi' => one.value * 6,
      'x' => 45.0,
      _ => one.value,
    };
    values[_day(one.at)] = (adds ? values[_day(one.at)] ?? 0 : 0) + value;
  }
  final floor = sumsUp(of, unit: unit) || values.isEmpty ? 0.0 : values.values.reduce(math.min);
  return DaysData(start: start, end: today, values: values, rows: shown, floor: floor, thisWeek: values.keys.where((day) => !day.isBefore(monday)).length);
}

// ———————————————— блок в файле

const _mark = '%% stowa: ';
final _block = RegExp(r'^```mermaid[ \t]*\r?\n([\s\S]*?)^```[ \t]*$', multiLine: true);

ChartSpec? specOf(String code) {
  for (final line in code.split('\n')) {
    if (!line.startsWith(_mark)) continue;
    try {
      return ChartSpec.fromJson(jsonDecode(line.substring(_mark.length)));
    } on FormatException {
      return null;
    }
  }
  return null;
}

/// Блок графика, как он лежит в тексте заметки.
String chartBlock(ChartSpec spec) => '```mermaid\n$_mark${jsonEncode(spec.toJson())}\n```';

bool hasChart(String body) => body.contains(_mark) && chartsIn(body).isNotEmpty;

List<ChartSpec> chartsIn(String body) => !body.contains(_mark) ? const [] : [for (final match in _block.allMatches(body)) ?specOf(match.group(1)!)];

String _each(String body, String Function(ChartSpec spec, String whole) change) => !body.contains(_mark)
    ? body
    : body.replaceAllMapped(_block, (match) {
        final spec = specOf(match.group(1)!);
        return spec == null ? match.group(0)! : change(spec, match.group(0)!);
      });

/// Заменить график номер [index]; null — убрать его.
String replaceChart(String body, int index, ChartSpec? next) {
  var at = 0;
  return _each(body, (spec, whole) => at++ == index ? (next == null ? '' : chartBlock(next)) : whole);
}

/// Прочитанный файл: блок снова одна строка настройки.
String collapseCharts(String body) => _each(body, (spec, _) => chartBlock(spec));

// настройка в тексте заметки; перед ней бывает приклеенный заголовок («Вес ```mermaid»)
final _setting = RegExp(r'```mermaid[ \t]*\n%% stowa: [^\n]*\n```');

/// Текст без графиков: для подписи карточки, поиска, «Связано», угадывателя папок и ИИ.
/// Иначе их сближали бы слова самой настройки: «mermaid», «kind».
String withoutCharts(String body) => !body.contains(_mark) ? body : body.replaceAll(_setting, '').replaceAll(RegExp(r'\n{3,}'), '\n\n');

/// Подписи графика в файле на его языке.
class ChartWords {
  const ChartWords({required this.title, required this.unit, required this.goal, this.top = '', this.low = '', required this.months, required this.groups});
  final String low;
  final String title;
  final String unit;
  final String goal;
  final String top;
  final List<String> months;
  final Map<String, String> groups;

  /// Месяц сам по себе, под столбцом: «май», а не «мая».
  String monthOf(DateTime at) => months[at.month - 1] == 'мая' ? 'май' : months[at.month - 1];

  /// Название части кольца: группа, месяц или пределы.
  String partOf(String key) {
    if (monthOfPart(key) case final month?) return '${monthOf(month)} ${month.year}';
    if (ownPart(key) case final own?) return own;
    if (rangeOf(key) case (final low, final high)?) return low == high ? '${_tidy(low)}' : '${_tidy(low)}–${_tidy(high)}';
    return groups[key] ?? key;
  }
}

/// Файл на диске: к настройке дописаны числа, чтобы график нарисовал и Obsidian. Числа
/// зависят только от записей, а не от сегодняшнего дня: устройства пишут одно и то же.
String expandCharts(String body, Iterable<Measure> all, ChartWords Function(ChartSpec spec) words) => _each(body, (spec, whole) {
  final drawn = _mermaid(spec, all, words(spec));
  final head = '$_mark${jsonEncode(spec.toJson())}';
  // Mermaid ждёт вид графика первой строкой, комментарий идёт за ней
  return drawn.isEmpty ? '```mermaid\n$head\n```' : '```mermaid\n${drawn.first}\n$head\n${drawn.skip(1).join('\n')}\n```';
});

String _clean(String text) => text.replaceAll(RegExp(r'["\n\r;#\[\]]'), ' ').trim();

// точек в файле не больше: длинный ряд Mermaid рисует сплошной кашей подписей
const _filePoints = 24;

List<String> _mermaid(ChartSpec spec, Iterable<Measure> all, ChartWords words) {
  final list = all.toList();
  final rows = rowsOf(spec, list).rows;
  if (rows.isEmpty) return const [];
  final now = rows.last.at;
  final title = _clean([words.title, if (words.unit.isNotEmpty) words.unit].join(', '));
  List<String> plot(List<String> labels, List<double> values, {double? goal, bool bars = false}) {
    final seen = [...values, ?goal];
    final low = seen.reduce(math.min), high = seen.reduce(math.max);
    final pad = high == low ? 1.0 : (high - low) * .05;
    return [
      'xychart-beta',
      '  title "$title"',
      '  x-axis [${labels.map((one) => '"${_clean(one)}"').join(', ')}]',
      '  y-axis ${bars ? 0 : _tidy(low - pad)} --> ${_tidy(high + pad)}',
      '  ${bars ? 'bar' : 'line'} [${values.map(_tidy).join(', ')}]',
      if (goal != null) '  line [${List.filled(values.length, _tidy(goal)).join(', ')}]',
    ];
  }

  String day(DateTime at) => '${at.day} ${words.months[at.month - 1]}';
  switch (spec.kind) {
    // пути и высот в Mermaid нет: в файле это та же линия с целью
    case ChartKind.line || ChartKind.path || ChartKind.levels:
      final points = pointsOf(spec, list).points;
      final picked = _thin(points);
      return plot([for (final one in picked) isListed(one) ? one.label : day(one.at)], [for (final one in picked) one.value], goal: goalOf(spec, list, current: points.last.value));
    case ChartKind.bars:
      final data = barsOf(spec, list, now: now);
      return plot([for (final bar in data.bars) bar.label ?? words.monthOf(bar.month)], [for (final bar in data.bars) bar.value], bars: true);
    case ChartKind.ring:
      final data = ringOf(spec, list, now: now);
      return ['pie showData title $title', for (final part in data.parts) '  "${_clean(words.partOf(part.key))}" : ${_tidy(part.value)}'];
    case ChartKind.days:
      // календаря в Mermaid нет: сколько дней в каждую неделю
      final data = daysOf(spec, list, now: now);
      final weeks = [for (var week = 0; week < chartWeeks; week++) DateTime(data.start.year, data.start.month, data.start.day + week * 7)];
      return plot([for (final one in weeks) day(one)], [
        for (final one in weeks) data.values.keys.where((at) => !at.isBefore(one) && at.isBefore(DateTime(one.year, one.month, one.day + 7))).length.toDouble(),
      ], bars: true);
  }
}

/// Не больше [_filePoints] точек: первая, последняя и наибольшая остаются всегда.
List<Measure> _thin(List<Measure> rows) {
  if (rows.length <= _filePoints) return rows;
  final keep = {0, rows.length - 1};
  var top = 0;
  for (final (index, one) in rows.indexed) {
    if (one.value > rows[top].value) top = index;
  }
  keep.add(top);
  for (var at = 0; at < _filePoints - 3; at++) {
    keep.add((at * (rows.length - 1) / (_filePoints - 3)).round());
  }
  return [for (final index in keep.toList()..sort()) rows[index]];
}
