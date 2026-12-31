import '../../data/repositories/items_repository.dart';

/// Строка «Планов»: напоминание и раз, о котором она говорит. [at] null — напоминание по месту.
class PlanEntry {
  const PlanEntry(this.plan, this.at, {this.missed = false});

  final Plan plan;
  final DateTime? at;

  /// Время прошло, а «Готово» не нажали.
  final bool missed;
}

/// День «Планов» и его напоминания по времени.
typedef PlanDay = ({DateTime day, List<PlanEntry> entries});

/// «Планы», разложенные для экрана.
class PlanBoard {
  const PlanBoard({this.overdue = const [], this.earlier = const [], this.days = const [], this.byPlace = const []});

  /// Просроченные за неделю, свежие первыми.
  final List<PlanEntry> overdue;

  /// Просрочены давно. До «Планов» прошедшее никто не снимал, и у старых хранилищ их десятки.
  final List<PlanEntry> earlier;
  final List<PlanDay> days;
  final List<PlanEntry> byPlace;

  bool get isEmpty => overdue.isEmpty && earlier.isEmpty && days.isEmpty && byPlace.isEmpty;
}

const _freshDays = 7;

/// Разложить напоминания по дням на [now].
PlanBoard planBoard(List<Plan> plans, DateTime now) {
  final missed = <PlanEntry>[], coming = <PlanEntry>[], byPlace = <PlanEntry>[];
  final today = DateTime(now.year, now.month, now.day);
  for (final plan in plans) {
    if (plan.at case final at?) {
      final turns = plan.repeat?.turns(at, now);
      final next = turns == null ? (at.isAfter(now) ? at : null) : turns.next;
      final late = turns == null ? (at.isAfter(now) ? null : at) : turns.missed;
      // пропущенный раз отложен «Через час»: он ещё впереди
      final snoozed = late != null && (plan.again?.isAfter(now) ?? false);
      if (late != null) snoozed ? coming.add(PlanEntry(plan, plan.again)) : missed.add(PlanEntry(plan, late, missed: true));
      if (next != null) coming.add(PlanEntry(plan, next));
    } else if (plan.place case final place?) {
      // день места прошёл — у него уже не напомнит
      if (place.day?.isBefore(today) ?? false) continue;
      byPlace.add(PlanEntry(plan, null));
    }
  }
  missed.sort((a, b) => b.at!.compareTo(a.at!));
  coming.sort((a, b) => a.at!.compareTo(b.at!));
  final fresh = DateTime(today.year, today.month, today.day - _freshDays);
  final days = <PlanDay>[];
  for (final entry in coming) {
    final day = DateTime(entry.at!.year, entry.at!.month, entry.at!.day);
    if (days.isEmpty || days.last.day != day) days.add((day: day, entries: []));
    days.last.entries.add(entry);
  }
  return PlanBoard(
    overdue: [for (final entry in missed) if (!entry.at!.isBefore(fresh)) entry],
    earlier: [for (final entry in missed) if (entry.at!.isBefore(fresh)) entry],
    days: days,
    byPlace: byPlace,
  );
}
