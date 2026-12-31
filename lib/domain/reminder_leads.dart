/// За сколько до события напомнить: минуты, 0 — в срок. «Стрижка в 12» звенит за час и в 12.
/// Время события живёт в `items.reminder_at`, отметки — рядом, в `items.remind_before`.
library;

/// Отметки по умолчанию у события с часом: за час и в срок.
const defaultLeads = [60, 0];

/// Готовые отметки листа выбора; своя добавляется рядом.
const leadPresets = [0, 10, 30, 60, 1440, 10080];

/// Место отложенного «Через час» среди звонков: отметкой оно не бывает.
const snoozeSlot = -1;

/// Звонок: [slot] — отметка в минутах или [snoozeSlot], по ней у уведомления свой номер.
typedef Ring = ({int slot, DateTime at});

/// Отметки по порядку от ранней к поздней, без повторов.
List<int> sortedLeads(Iterable<int> leads) => leads.where((one) => one >= 0).toSet().toList()..sort((a, b) => b.compareTo(a));

/// Отметки, которые ещё успеют прозвенеть. Не успевает ни одна («стрижка в 12», записанная
/// в 11:30) — напоминание в срок: молча пропасть оно не должно.
List<int> leadsFor(DateTime at, Iterable<int> wanted, DateTime now) {
  final coming = [
    for (final lead in sortedLeads(wanted))
      if (_before(at, lead).isAfter(now)) lead,
  ];
  return coming.isEmpty ? const [0] : coming;
}

/// Отметки напоминания. У повтора они нужны каждому разу: первый к «за час» уже не успевает,
/// а следующий успеет, поэтому прошедшие не отпадают.
List<int> leadsOf(DateTime at, Iterable<int> wanted, DateTime now, {required bool repeats}) {
  if (!repeats) return leadsFor(at, wanted, now);
  final all = sortedLeads(wanted);
  return all.isEmpty ? const [0] : all;
}

/// В базу: «60,0». Ровно в срок — пусто, так живут и все напоминания до этой версии.
String? packLeads(Iterable<int> leads) {
  final sorted = sortedLeads(leads);
  return sorted.isEmpty || (sorted.length == 1 && sorted.single == 0) ? null : sorted.join(',');
}

/// Из базы. Непонятное (файл правили руками) — в срок.
List<int> unpackLeads(String? packed) {
  final leads = sortedLeads((packed ?? '').split(',').map((one) => int.tryParse(one.trim())).nonNulls);
  return leads.isEmpty ? const [0] : leads;
}

/// Когда звенеть: каждая отметка и отложенное [again], по времени, без двух звонков в одну минуту.
List<Ring> ringsOf(DateTime at, Iterable<int> leads, {DateTime? again}) {
  final rings = <Ring>[for (final lead in sortedLeads(leads)) (slot: lead, at: _before(at, lead))];
  if (again != null && rings.every((one) => one.at != again)) rings.add((slot: snoozeSlot, at: again));
  return rings..sort((a, b) => a.at.compareTo(b.at));
}

/// Ближайший звонок после [now]; все прошли — само событие.
DateTime nextRing(DateTime at, Iterable<int> leads, DateTime now, {DateTime? again}) =>
    ringsOf(at, leads, again: again).map((one) => one.at).where((one) => one.isAfter(now)).firstOrNull ?? at;

// сутки и недели — по календарю: в ночь перевода часов «за день» остаётся тем же часом
DateTime _before(DateTime at, int lead) {
  final days = lead ~/ 1440;
  final minutes = lead % 1440;
  if (days == 0) return at.subtract(Duration(minutes: minutes));
  return DateTime(at.year, at.month, at.day - days, at.hour, at.minute, at.second).subtract(Duration(minutes: minutes));
}
