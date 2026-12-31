import 'package:flutter/material.dart';

import '../../core/format/reminder_format.dart';
import '../../core/widgets/sheet_options.dart';
import '../../l10n/app_localizations.dart';

/// День и час руками: сперва календарь, потом часы. null — передумал.
Future<DateTime?> pickMoment(BuildContext context, {required DateTime start, required DateTime now}) async {
  final day = await showDatePicker(context: context, initialDate: start.isBefore(now) ? now : start, firstDate: now, lastDate: DateTime(now.year + 5));
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
  return time == null ? null : DateTime(day.year, day.month, day.day, time.hour, time.minute);
}

/// Куда перенести напоминание. Под каждой строкой — когда это; уже прошедшее не предлагается.
Future<DateTime?> showMoveSheet(BuildContext context, {required DateTime at, required DateTime now, required bool repeats}) async {
  final l = L.of(context);
  DateTime day(int shift, int hour, [int minute = 0]) => DateTime(now.year, now.month, now.day + shift, hour, minute);
  final hour = now.add(const Duration(hours: 1));
  final options = [
    (title: l.plansInHour, icon: 'more_time', at: DateTime(hour.year, hour.month, hour.day, hour.hour, hour.minute)),
    (title: l.plansTonight, icon: 'nights_stay', at: day(0, 19)),
    (title: l.plansMorning, icon: 'wb_sunny', at: day(1, 9)),
    // через неделю от сегодня, в тот же час, что и было
    (title: l.plansNextWeek, icon: 'next_week', at: day(7, at.hour, at.minute)),
  ].where((one) => one.at.isAfter(now)).toList();
  final choice = await showOptionsSheet<DateTime>(
    context,
    title: repeats ? l.plansMoveOnce : l.plansMove,
    options: [
      for (final one in options) SheetChoice(value: one.at, title: one.title, subtitle: sentence(formatReminder(l, one.at, now)), icon: one.icon),
      // ноль эпохи — «выбрать самому»
      SheetChoice(value: _own, title: l.plansPick, icon: 'edit_calendar'),
    ],
  );
  if (choice != _own || !context.mounted) return choice == _own ? null : choice;
  return pickMoment(context, start: at.isAfter(now) ? at : day(1, at.hour, at.minute), now: now);
}

final _own = DateTime.fromMillisecondsSinceEpoch(0);
