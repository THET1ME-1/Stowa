/// Повтор напоминания: «каждый понедельник», «5 числа каждого месяца», «раз в 2 недели».
/// Хранится текстом RRULE (RFC 5545) рядом с временем ближайшего раза — в `items.remind_repeat` и
/// свойством `remind_repeat` в файле. Час и число лежат в самом правиле: один перенесённый раз
/// серию не сдвигает, а 31-е после февраля не становится 28-м.
library;

enum RepeatUnit {
  hour('HOURLY'),
  day('DAILY'),
  week('WEEKLY'),
  month('MONTHLY'),
  year('YEARLY');

  const RepeatUnit(this.freq);

  final String freq;
}

const _dayCodes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

/// Будни и выходные, как у [DateTime.weekday].
const workdays = {1, 2, 3, 4, 5};
const weekendDays = {6, 7};

class Recurrence {
  Recurrence({required this.unit, this.every = 1, Set<int> weekdays = const {}, Set<int> monthDays = const {}, this.month, required this.hour, required this.minute})
    : weekdays = {...weekdays.toList()..sort()},
      monthDays = {...monthDays.toList()..sort()};

  /// Серия, у которой день берётся из первого раза: «каждую неделю» от вторника — по вторникам.
  factory Recurrence.from(DateTime at, RepeatUnit unit, {int every = 1}) => Recurrence(
    unit: unit,
    every: every,
    weekdays: unit == RepeatUnit.week ? {at.weekday} : const {},
    monthDays: unit == RepeatUnit.month || unit == RepeatUnit.year ? {at.day} : const {},
    month: unit == RepeatUnit.year ? at.month : null,
    hour: at.hour,
    minute: at.minute,
  );

  final RepeatUnit unit;

  /// Каждые сколько: 2 у «раз в 2 недели».
  final int every;

  /// Дни недели 1–7, только у недель.
  final Set<int> weekdays;

  /// Числа месяца, у месяцев и лет. Числа нет в месяце — его последний день.
  final Set<int> monthDays;

  /// Месяц, только у лет.
  final int? month;
  final int hour;
  final int minute;

  /// Правило из базы и файла. Чего Stowa не ведёт (`COUNT`, `UNTIL`, «второй вторник»), — null.
  static Recurrence? parse(String? text) {
    if (text == null) return null;
    final parts = <String, String>{};
    for (final part in text.trim().split(';')) {
      final cut = part.indexOf('=');
      if (cut < 1) return null;
      parts[part.substring(0, cut).toUpperCase()] = part.substring(cut + 1).toUpperCase();
    }
    const known = {'FREQ', 'INTERVAL', 'BYDAY', 'BYMONTHDAY', 'BYMONTH', 'BYHOUR', 'BYMINUTE'};
    if (parts.keys.any((key) => !known.contains(key))) return null;
    final unit = RepeatUnit.values.where((one) => one.freq == parts['FREQ']).firstOrNull;
    int? number(String key, int from, int to) => switch (int.tryParse(parts[key] ?? '')) {
      final value? when value >= from && value <= to => value,
      _ => null,
    };
    final every = parts.containsKey('INTERVAL') ? number('INTERVAL', 1, 999) : 1;
    final hour = number('BYHOUR', 0, 23);
    final minute = number('BYMINUTE', 0, 59);
    if (unit == null || every == null || hour == null || minute == null) return null;
    final weekdays = [for (final code in (parts['BYDAY'] ?? '').split(',')) if (code.isNotEmpty) _dayCodes.indexOf(code) + 1];
    final monthDays = [for (final day in (parts['BYMONTHDAY'] ?? '').split(',')) if (day.isNotEmpty) int.tryParse(day) ?? 0];
    if (weekdays.contains(0) || monthDays.any((day) => day < 1 || day > 31)) return null;
    final month = number('BYMONTH', 1, 12);
    final whole = switch (unit) {
      RepeatUnit.hour || RepeatUnit.day => weekdays.isEmpty && monthDays.isEmpty && !parts.containsKey('BYMONTH'),
      RepeatUnit.week => weekdays.isNotEmpty && monthDays.isEmpty && !parts.containsKey('BYMONTH'),
      RepeatUnit.month => monthDays.isNotEmpty && weekdays.isEmpty && !parts.containsKey('BYMONTH'),
      RepeatUnit.year => monthDays.length == 1 && weekdays.isEmpty && month != null,
    };
    if (!whole) return null;
    return Recurrence(unit: unit, every: every, weekdays: weekdays.toSet(), monthDays: monthDays.toSet(), month: month, hour: hour, minute: minute);
  }

  @override
  String toString() => [
    'FREQ=${unit.freq}',
    if (every > 1) 'INTERVAL=$every',
    if (month != null) 'BYMONTH=$month',
    if (weekdays.isNotEmpty) 'BYDAY=${weekdays.map((day) => _dayCodes[day - 1]).join(',')}',
    if (monthDays.isNotEmpty) 'BYMONTHDAY=${monthDays.join(',')}',
    'BYHOUR=$hour',
    'BYMINUTE=$minute',
  ].join(';');

  @override
  bool operator ==(Object other) => other is Recurrence && other.toString() == toString();

  @override
  int get hashCode => toString().hashCode;

  /// Первый раз серии не раньше [from].
  DateTime first(DateTime from) {
    if (unit == RepeatUnit.hour) return from;
    // интервал считать ещё не от чего: первый раз — ближайший подходящий день
    return _with(every: 1)._after(from, from.subtract(const Duration(microseconds: 1)));
  }

  /// Раз после [after]; [anchor] — любой прошлый раз серии, от него идёт счёт «каждые две недели».
  DateTime next(DateTime anchor, DateTime after) => _after(anchor, after.isBefore(anchor) ? anchor : after);

  /// Где серия сейчас: [missed] — последний прошедший и не закрытый раз, [next] — ближайший
  /// впереди. [at] — незакрытый раз из базы.
  ({DateTime? missed, DateTime next}) turns(DateTime at, DateTime now) {
    if (at.isAfter(now)) return (missed: null, next: at);
    final coming = next(at, now);
    var missed = at;
    // последний раз перед [now]: шагаем с места поближе, а не от давно забытого начала
    final near = switch (unit) {
      RepeatUnit.hour => coming.subtract(Duration(hours: every)),
      RepeatUnit.day => DateTime(coming.year, coming.month, coming.day - every, coming.hour, coming.minute),
      RepeatUnit.week => DateTime(coming.year, coming.month, coming.day - 7 * every - 7, coming.hour, coming.minute),
      RepeatUnit.month => DateTime(coming.year, coming.month - every - 1, 1),
      RepeatUnit.year => DateTime(coming.year - every - 1, coming.month, 1),
    };
    if (near.isAfter(missed) && (unit == RepeatUnit.hour || unit == RepeatUnit.day)) return (missed: near, next: coming);
    var step = next(at, near);
    while (step.isBefore(coming)) {
      missed = step;
      step = next(at, step);
    }
    return (missed: missed, next: coming);
  }

  /// Ближайшие [count] раз после [now], с незакрытого.
  List<DateTime> coming(DateTime at, DateTime now, int count) {
    final found = <DateTime>[];
    var step = turns(at, now).next;
    while (found.length < count) {
      found.add(step);
      step = next(at, step);
    }
    return found;
  }

  /// Серия с новым временем: человек поменял день и час на странице заметки. Дней в серии
  /// несколько — меняется только час.
  Recurrence movedTo(DateTime at) => Recurrence(
    unit: unit,
    every: every,
    weekdays: weekdays.length == 1 ? {at.weekday} : weekdays,
    monthDays: monthDays.length == 1 ? {at.day} : monthDays,
    month: month == null ? null : at.month,
    hour: at.hour,
    minute: at.minute,
  );

  Recurrence _with({required int every}) =>
      Recurrence(unit: unit, every: every, weekdays: weekdays, monthDays: monthDays, month: month, hour: hour, minute: minute);

  DateTime _at(int year, int month, int day) => DateTime(year, month, day, hour, minute);

  // счёт по календарю, а не часами: в ночь перевода часов «каждый день в 9» остаётся в 9
  DateTime _after(DateTime anchor, DateTime after) {
    switch (unit) {
      case RepeatUnit.hour:
        final passed = after.difference(anchor).inMinutes ~/ (60 * every);
        var at = anchor.add(Duration(hours: passed * every));
        while (!at.isAfter(after)) {
          at = at.add(Duration(hours: every));
        }
        return at;
      case RepeatUnit.day:
        var step = _days(anchor, after) ~/ every * every;
        while (!_at(anchor.year, anchor.month, anchor.day + step).isAfter(after)) {
          step += every;
        }
        return _at(anchor.year, anchor.month, anchor.day + step);
      case RepeatUnit.week:
        final monday = anchor.day - anchor.weekday + 1;
        for (var week = _days(anchor, after) ~/ 7 ~/ every * every; ; week += every) {
          for (final day in weekdays) {
            final at = _at(anchor.year, anchor.month, monday + 7 * week + day - 1);
            if (at.isAfter(after)) return at;
          }
        }
      case RepeatUnit.month:
        final passed = (after.year - anchor.year) * 12 + after.month - anchor.month;
        for (var step = passed ~/ every * every; ; step += every) {
          final start = DateTime(anchor.year, anchor.month + step);
          for (final day in monthDays) {
            final at = _at(start.year, start.month, _inMonth(start.year, start.month, day));
            if (at.isAfter(after)) return at;
          }
        }
      case RepeatUnit.year:
        for (var step = (after.year - anchor.year) ~/ every * every; ; step += every) {
          final at = _at(anchor.year + step, month!, _inMonth(anchor.year + step, month!, monthDays.single));
          if (at.isAfter(after)) return at;
        }
    }
  }

  static int _days(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  static int _inMonth(int year, int month, int day) {
    final last = DateTime(year, month + 1, 0).day;
    return day > last ? last : day;
  }
}

/// Выбор повтора руками: [rule] null — «не повторять», хотя в тексте повтор есть.
typedef RepeatChoice = ({Recurrence? rule});
