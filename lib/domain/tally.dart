/// Счёт по записям заметок: «сколько потратил на такси за месяц», «средний сон за неделю»,
/// «когда последний раз бегал». Вопрос ([Tally]) ставит строка (`question_cue.dart`) или модель
/// (`ask_contract.dart`), а считает всегда Stowa.
library;

import 'chart.dart';
import 'measures.dart';

enum TallyHow { sum, average, last, max, min, count, when }

class Tally {
  const Tally({required this.of, required this.how, this.group, this.word, this.from, this.to, this.around});

  /// Ключ записей: [Measure.key].
  final String of;
  final TallyHow how;

  /// Группа трат или вид тренировки.
  final String? group;

  /// Слово траты: «такси». Человек его записывал — считаются только такие траты, нет — вся
  /// [group].
  final String? word;

  /// Не раньше [from] и раньше [to]. Пусто — без границы.
  final DateTime? from;
  final DateTime? to;

  /// «Месяц назад»: нужна запись, ближайшая к этому дню.
  final DateTime? around;
}

class TallyResult {
  const TallyResult({required this.values, required this.rows, this.at, this.days = 1, this.perDay});

  /// Ответ по единицам, частая первой: «1 240 лей» и «10 €» не складываются. У «когда» — сама
  /// запись.
  final List<(double value, String? unit)> values;

  /// Записи, из которых сложен ответ, свежие первыми.
  final List<Measure> rows;

  /// День записи у «последний», «наибольший», «когда».
  final DateTime? at;

  /// Сколько разных дней в записях.
  final int days;

  /// Сумма в среднем за день; только у суммы больше чем за день.
  final double? perDay;
}

DateTime _day(DateTime at) => DateTime(at.year, at.month, at.day);

/// Суммы по дням у того, что пишется частями (приёмы пищи, траты); у остального — сами записи.
List<Measure> _points(String of, String? unit, List<Measure> rows) {
  if (!sumsInDay(of, unit: unit)) return rows;
  final points = <Measure>[];
  for (final one in rows) {
    final last = points.lastOrNull;
    if (last == null || _day(last.at) != _day(one.at)) {
      points.add(one);
    } else {
      points.last = Measure(itemId: one.itemId, key: one.key, value: last.value + one.value, at: one.at, unit: unit, label: one.label);
    }
  }
  return points;
}

/// null — таких записей нет: отвечать «0» нельзя, человек мог просто не записывать.
TallyResult? tallyOf(Tally asked, Iterable<Measure> all, {required DateTime now}) {
  final of = currentKey(asked.of);
  var own = [for (final one in all) if (one.key == of && !one.goal) one];
  if (asked.word case final word?) {
    final named = [for (final one in own) if (one.label.split(' ').any((part) => ownKey(part) == ownKey(word))) one];
    own = named.isNotEmpty ? named : (asked.group == null ? const [] : [for (final one in own) if (one.group == asked.group) one]);
  } else if (asked.group case final group?) {
    own = [for (final one in own) if (one.group == group) one];
  }
  final rows = [for (final one in own) if ((asked.from == null || !one.at.isBefore(asked.from!)) && (asked.to == null || one.at.isBefore(asked.to!))) one]..sort((a, b) => a.at.compareTo(b.at));
  if (rows.isEmpty) return null;
  final newest = rows.reversed.toList();
  final days = {for (final one in rows) _day(one.at)}.length;

  // запись без единицы («такси 120») — в главной
  final counts = <String, int>{};
  for (final one in rows) {
    if (one.unit != null) counts[one.unit!] = (counts[one.unit!] ?? 0) + 1;
  }
  final units = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  final main = units.firstOrNull;
  List<Measure> inUnit(String? unit) => [for (final one in rows) if ((one.unit ?? main) == unit) one];

  switch (asked.how) {
    case TallyHow.count:
      return TallyResult(values: [(rows.length.toDouble(), null)], rows: newest, days: days);
    case TallyHow.when:
      return TallyResult(values: [(newest.first.value, newest.first.unit)], rows: newest, at: newest.first.at, days: days);
    case TallyHow.last:
      final around = asked.around;
      final one = around == null ? newest.first : newest.reduce((best, one) => one.at.difference(around).abs() < best.at.difference(around).abs() ? one : best);
      final day = _points(of, one.unit ?? main, inUnit(one.unit ?? main)).firstWhere((point) => _day(point.at) == _day(one.at), orElse: () => one);
      return TallyResult(values: [(sumsInDay(of, unit: main) ? day.value : one.value, one.unit ?? main)], rows: around == null ? newest : [one], at: one.at, days: days);
    case TallyHow.max || TallyHow.min:
      final best = _points(of, main, inUnit(main)).reduce((best, one) => (asked.how == TallyHow.max ? one.value > best.value : one.value < best.value) ? one : best);
      return TallyResult(values: [(best.value, main)], rows: [for (final one in newest) if (_day(one.at) == _day(best.at)) one], at: best.at, days: days);
    case TallyHow.average:
      return TallyResult(
        values: [
          for (final unit in units.isEmpty ? [null] : units)
            () {
              final points = _points(of, unit, inUnit(unit));
              final sum = points.fold<double>(0, (total, one) => total + one.value);
              // день без трат — тоже день, а день без записи о сне просто не записан
              return (sum / (of == 'money' || of == 'income' ? _span(asked, rows, now) : points.length), unit);
            }(),
        ],
        rows: newest,
        days: days,
      );
    case TallyHow.sum:
      final values = [
        for (final unit in units.isEmpty ? [null] : units) (inUnit(unit).fold<double>(0, (total, one) => total + one.value), unit),
      ];
      final span = _span(asked, rows, now);
      final over = of == 'money' || of == 'income' ? span : days;
      return TallyResult(values: values, rows: newest, days: days, perDay: span > 1 && over > 1 && values.length == 1 ? values.single.$1 / over : null);
  }
}

/// Дней в периоде вопроса, но не дальше сегодня и не раньше первой записи.
int _span(Tally asked, List<Measure> rows, DateTime now) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final begin = asked.from ?? _day(rows.first.at);
  final finish = asked.to == null || asked.to!.isAfter(tomorrow) ? tomorrow : asked.to!;
  // сутки перехода на летнее время — 23 часа
  final days = (finish.difference(begin).inHours / 24).round();
  return days < 1 ? 1 : days;
}
