import 'package:intl/intl.dart';

import '../../domain/measures.dart';
import '../../domain/tally.dart';
import '../../l10n/app_localizations.dart';
import 'chart_words.dart';

/// День словами: «20 декабря», а прошлого года — «20 декабря 2025».
String tallyDay(L l, DateTime at, {required DateTime now}) =>
    (at.year == now.year ? DateFormat.MMMMd(l.localeName) : DateFormat.yMMMMd(l.localeName)).format(at);

/// Сам ответ: «1 240 лей и 10 €», «7,5 ч», а у «когда» — день.
String tallyValue(L l, Tally asked, TallyResult got, {required DateTime now}) => switch (asked.how) {
  TallyHow.when => tallyDay(l, got.at!, now: now),
  TallyHow.count => chartNumber(l, got.values.single.$1),
  _ => [for (final (value, unit) in got.values) chartValue(l, value, unit)].join(' + '),
};

/// О чём ответ: «Такси», «Бег», «Вес».
String _about(L l, Tally asked, TallyResult got) {
  if (asked.word case final word?) {
    // траты с этим словом записаны — ответ о них, а нет — обо всей группе
    final named = got.rows.every((one) => one.label.split(' ').any((part) => ownKey(part) == ownKey(word)));
    if (named || asked.group == null) return word[0].toUpperCase() + word.substring(1);
  }
  return asked.group == null ? chartName(l, asked.of, rows: got.rows) : chartPart(l, asked.group!);
}

String _period(L l, Tally asked, {required DateTime now}) {
  final from = asked.from;
  if (from == null && asked.to == null) return l.tallyAllTime;
  final short = DateFormat.MMMd(l.localeName), full = DateFormat.yMMMd(l.localeName);
  String day(DateTime at) => (at.year == now.year ? short : full).format(at);
  final today = DateTime(now.year, now.month, now.day);
  final last = asked.to == null || asked.to!.isAfter(today) ? today : DateTime(asked.to!.year, asked.to!.month, asked.to!.day - 1);
  if (from == null) return '… – ${day(last)}';
  return DateTime(from.year, from.month, from.day) == last ? tallyDay(l, last, now: now) : '${day(from)} – ${day(last)}';
}

/// Под ответом: «Такси · 23 нояб. – 22 дек. · в среднем 41 лей в день · 9 записей».
String tallyNote(L l, Tally asked, TallyResult got, {required DateTime now}) => [
  _about(l, asked, got),
  if (asked.how == TallyHow.when)
    ...[for (final (value, unit) in got.values) chartValue(l, value, unit)]
  else if (got.at != null)
    tallyDay(l, got.at!, now: now)
  else
    _period(l, asked, now: now),
  if (got.perDay case final perDay?) l.tallyPerDay(chartValue(l, perDay, got.values.single.$2)),
  if (got.at == null && asked.how != TallyHow.count) l.tallyRecords(got.rows.length),
].join(' · ');
