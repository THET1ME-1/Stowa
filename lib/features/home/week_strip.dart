import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/fs/paths.dart' as p;
import '../../core/theme/shapes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/file_picture.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/shape_badge.dart';
import '../../data/repositories/items_repository.dart' show DayMark;
import '../../l10n/app_localizations.dart';

/// Сколько капсул заметок видно у дня без картинки; с картинкой — на две меньше.
const _capsShown = 4;

/// Высота места под капсулы: у всех дней одна, полоса не скачет от дня к дню.
const _capsHeight = 68.0;

/// Мини-календарь над лентой: семь последних дней, сегодня справа. У дня столбик капсул в цвет
/// папок его заметок и первая картинка дня — видно, чем была занята неделя. Касание ведёт к дню.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.marks, required this.now, required this.filesRoot, required this.onDay});

  /// Заметки от новых к старым.
  final List<DayMark> marks;
  final DateTime now;
  final Directory filesRoot;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    final days = [for (var back = 6; back >= 0; back--) DateTime(today.year, today.month, today.day - back)];
    final byDay = <DateTime, List<DayMark>>{};
    for (final mark in marks) {
      final at = mark.at.toLocal();
      final day = DateTime(at.year, at.month, at.day);
      if (day.isBefore(days.first) || day.isAfter(today)) continue;
      byDay.putIfAbsent(day, () => []).add(mark);
    }
    return Container(
      key: const ValueKey('week-strip'),
      margin: const EdgeInsets.symmetric(horizontal: Space.screen),
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      decoration: BoxDecoration(color: Tokens.containerLow, borderRadius: BorderRadius.circular(Radii.card)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final day in days)
            Expanded(
              child: _Day(day: day, today: day == today, marks: byDay[day] ?? const [], filesRoot: filesRoot, onTap: () => onDay(day)),
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.today, required this.marks, required this.filesRoot, required this.onTap});

  final DateTime day;
  final bool today;
  final List<DayMark> marks;
  final Directory filesRoot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final weekday = DateFormat.E(l.localeName).format(day);
    final label = weekday.isEmpty ? weekday : weekday[0].toUpperCase() + weekday.substring(1);
    final number = text.headlineSmall!.copyWith(fontSize: 14, height: 1, color: today ? Tokens.onAccent : Tokens.onSurface);
    final photo = marks.map((mark) => mark.photo).nonNulls.firstOrNull;
    final room = photo == null ? _capsShown : _capsShown - 2;
    final more = marks.length - room;
    return Semantics(
      button: true,
      label: '$label ${day.day}, ${l.itemsCount(marks.length)}',
      excludeSemantics: true,
      child: Pressable(
        key: ValueKey('week-day-${day.day}'),
        onTap: onTap,
        radius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 6),
          // сегодня выделено подложкой: от него и считается неделя
          decoration: today ? BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(20)) : null,
          child: Column(
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.clip, style: text.labelSmall!.copyWith(color: Tokens.muted)),
              const SizedBox(height: 6),
              SizedBox.square(
                dimension: 34,
                child: today
                    ? ShapeBadge(shape: BadgeShape.cookie9, size: 34, color: Tokens.accent, child: Text('${day.day}', style: number))
                    : Center(child: Text('${day.day}', style: number)),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: _capsHeight,
                child: Column(
                  children: [
                    if (photo != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: FilePicture(
                            File(p.join(filesRoot.path, photo)),
                            width: 26,
                            height: 26,
                            fit: BoxFit.cover,
                            cacheWidth: 78,
                            errorBuilder: (_, _, _) => Container(width: 26, height: 26, color: Tokens.containerHighest),
                          ),
                        ),
                      ),
                    for (final mark in marks.take(room))
                      Container(
                        width: 24,
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 3),
                        decoration: BoxDecoration(color: mark.color ?? Tokens.muted, borderRadius: BorderRadius.circular(4)),
                      ),
                    if (more > 0) Text('+$more', style: text.labelSmall!.copyWith(fontSize: 11, height: 1.1, color: Tokens.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
