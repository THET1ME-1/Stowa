import 'package:intl/intl.dart';

import '../../domain/recurrence.dart';
import '../../l10n/app_localizations.dart';

/// Повтор словами: «каждый понедельник», «каждые 2 недели: пн, чт», «5 числа каждого месяца».
String repeatLabel(L l, Recurrence rule) {
  final locale = l.localeName;
  switch (rule.unit) {
    case RepeatUnit.hour:
      return rule.every == 1 ? l.repeatEachHour : l.repeatHours(rule.every);
    case RepeatUnit.day:
      return rule.every == 1 ? l.repeatEachDay : l.repeatDays(rule.every);
    case RepeatUnit.week:
      final days = rule.weekdays;
      if (rule.every == 1) {
        if (days.length == 1) return l.repeatOnDay('d${days.single}');
        if (_same(days, workdays)) return l.repeatWorkdays;
        if (_same(days, weekendDays)) return l.repeatWeekends;
        if (days.length == 7) return l.repeatEachDay;
      }
      return '${rule.every == 1 ? l.repeatEachWeek : l.repeatWeeks(rule.every)}: ${[for (final day in days) weekdayShort(l, day)].join(', ')}';
    case RepeatUnit.month:
      if (rule.every == 1) return _same(rule.monthDays, const {31}) ? l.repeatMonthEnd : l.repeatMonthDay(rule.monthDays.join(', '));
      return '${l.repeatMonths(rule.every)}: ${rule.monthDays.join(', ')}';
    case RepeatUnit.year:
      // високосный год: 29 февраля в нём есть
      return '${rule.every == 1 ? l.repeatEachYear : l.repeatYears(rule.every)}: ${DateFormat.MMMMd(locale).format(DateTime(2024, rule.month!, rule.monthDays.single))}';
  }
}

/// «пн», «Mon»: день недели 1–7.
String weekdayShort(L l, int day) => DateFormat.E(l.localeName).format(DateTime(2024, 1, day));

bool _same(Set<int> a, Set<int> b) => a.length == b.length && a.containsAll(b);
