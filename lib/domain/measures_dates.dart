part of 'measures.dart';

// Дни в тексте заметки: «12.10», «## 22 декабря», «Dec 22, 2026». Год пишут редко, и находит его
// порядок дат: дневник идёт день за днём и начинается около дня, когда заметку завели.

final _leadDate = RegExp(r'^(?:\*\*)?(\d{1,2})\.(\d{1,2})(?:\.(\d{2,4}))?(?:\*\*)?(?=$|[\s:,—–-])\s*[:,—–-]?\s*');
final _isoDate = RegExp(r'(\d{4})-(\d{2})-(\d{2})');

DateTime? _date(int year, int month, int day) {
  final at = DateTime(year, month, day);
  return at.month == month && at.day == day ? at : null;
}

/// Когда заметку завели, когда правили в последний раз и дата по соседству: от неё считается
/// год. Соседнюю дату каждой строке ставит [spansOf].
typedef NoteSpan = ({DateTime written, DateTime edited, DateTime? near});

NoteSpan spanOf(DateTime written, DateTime? edited) => (written: written, edited: edited == null || edited.isBefore(written) ? written : edited, near: null);

DateTime _lastDay(NoteSpan span) => DateTime(span.edited.year, span.edited.month, span.edited.day + 1);

/// День, как он написан: год — если назван, [words] — месяц словом. [end] — где дата кончилась.
typedef _Said = ({int? year, int month, int day, int end, bool words});

int _between(DateTime from, DateTime to) => (to.difference(from).inHours / 24).round();

/// Год даты, записанной без года, — ближайший к соседней дате. Соседей нет — первый между
/// заведением заметки и последней правкой, а нет такого — ближайший в прошлом.
DateTime? _inSpan(int month, int day, NoteSpan span) {
  if (span.near case final near?) return _step(month, day, near);
  final last = _lastDay(span);
  final first = DateTime(span.written.year, span.written.month, span.written.day);
  for (var year = first.year; year <= last.year; year++) {
    final at = _date(year, month, day);
    if (at != null && !at.isBefore(first) && !at.isAfter(last)) return at;
  }
  final at = _date(last.year, month, day);
  return at == null || !at.isAfter(last) ? at : _date(last.year - 1, month, day) ?? at;
}

/// Во сколько раз шаг против порядка дневника менее вероятен, чем по порядку.
const _against = 6;

int _cost(int days, {required bool? forward}) => forward == null || (days >= 0) == forward ? days.abs() : days.abs() * _against;

/// Та же дата в самом вероятном году рядом с [near].
DateTime? _step(int month, int day, DateTime near, {bool? forward}) {
  DateTime? best;
  // 29 февраля бывает раз в четыре года
  final reach = month == 2 && day == 29 ? 4 : 1;
  for (var year = near.year - reach; year <= near.year + reach; year++) {
    final at = _date(year, month, day);
    if (at == null) continue;
    if (best == null || _cost(_between(near, at), forward: forward) < _cost(_between(near, best), forward: forward)) best = at;
  }
  return best;
}

/// План за последней правкой заметки не дальше стольких дней — план, а не прошлый год.
const _planned = 31;

/// Каждой строке — дата по соседству. Год дат без года решает вся цепочка сразу, а не день
/// последней правки: иначе точки переезжали бы на год вперёд от каждой новой правки.
List<NoteSpan> spansOf(List<String> lines, NoteSpan span) => _spansOf(lines, span).spans;

/// [dated] — строки, в которых дата есть: искать её в остальных второй раз незачем.
({List<NoteSpan> spans, Set<int> dated}) _spansOf(List<String> lines, NoteSpan span) {
  final said = <({int index, _Said day, bool alone})>[];
  for (final (index, line) in lines.indexed) {
    if (!_hasDigit.hasMatch(line)) continue;
    if (_saidIn(line, span) case (final day, final alone)?) said.add((index: index, day: day, alone: alone));
  }
  final dated = {for (final one in said) one.index};
  if (said.isEmpty) return (spans: List.filled(lines.length, span), dated: dated);
  // дни-заголовки надёжнее дат посреди строк: «7.5 часов» тоже похоже на дату
  final chain = said.any((one) => one.alone) ? [for (final one in said) if (one.alone) one] : said;
  final days = _years([for (final one in chain) one.day], span);
  if (days == null) return (spans: List.filled(lines.length, span), dated: dated);
  final spans = <NoteSpan>[];
  var at = 0;
  for (var index = 0; index < lines.length; index++) {
    while (at + 1 < chain.length && chain[at + 1].index <= index) {
      at++;
    }
    spans.add((written: span.written, edited: span.edited, near: days[at]));
  }
  return (spans: spans, dated: dated);
}

(_Said, bool)? _saidIn(String line, NoteSpan span) {
  if (line.contains('|')) {
    for (final (column, cell) in tableCells(line).indexed) {
      if (_isoDate.firstMatch(cell) case final iso?) {
        return ((year: int.parse(iso.group(1)!), month: int.parse(iso.group(2)!), day: int.parse(iso.group(3)!), end: 0, words: false), false);
      }
      final day = _saidDay(cell) ?? (column == 0 ? _saidWords(cell, span) : null);
      if (day != null && (column == 0 || day.year != null)) return (day, false);
    }
    return null;
  }
  final plain = _plain(line);
  if (_saidDay(plain) ?? _saidWords(plain, span) case final day?) return (day, plain.substring(day.end).trim().isEmpty);
  final item = line.replaceFirst(_marker, '').replaceFirst(_box, '').trim();
  if (item == plain) return null;
  final day = _saidDay(item) ?? _saidWords(item, span);
  return day == null ? null : (day, item.substring(day.end).trim().isEmpty);
}

/// Даты цепочки с годами. Порядок — от старых к новым или наоборот — тот, при котором шаги
/// между днями короче, а начало ближе ко дню, когда заметку завели.
List<DateTime>? _years(List<_Said> said, NoteSpan span) {
  final first = DateTime(span.written.year, span.written.month, span.written.day), last = _lastDay(span);
  List<DateTime>? best;
  var least = 0;
  for (final forward in const [true, false]) {
    final fixed = said.indexWhere((one) => one.year != null);
    final from = fixed < 0 ? 0 : fixed;
    final start = _date(said[from].year ?? span.edited.year, said[from].month, said[from].day);
    if (start == null) return null;
    final days = List.filled(said.length, start);
    var total = 0;
    for (var index = from + 1; index < said.length; index++) {
      final one = said[index];
      final at = one.year == null ? _step(one.month, one.day, days[index - 1], forward: forward) : _date(one.year!, one.month, one.day);
      if (at == null) return null;
      days[index] = at;
      total += _cost(_between(days[index - 1], at), forward: forward);
    }
    for (var index = from - 1; index >= 0; index--) {
      final at = _step(said[index].month, said[index].day, days[index + 1], forward: !forward);
      if (at == null) return null;
      days[index] = at;
      total += _cost(_between(days[index + 1], at), forward: !forward);
    }
    if (fixed >= 0) {
      if (best == null || total < least) (best, least) = (days, total);
      continue;
    }
    final earliest = days.reduce((a, b) => a.isBefore(b) ? a : b), latest = days.reduce((a, b) => a.isAfter(b) ? a : b);
    DateTime moved(DateTime at, int years) => DateTime(at.year + years, at.month, at.day);
    // «31 декабря: шампанское» целиком бывает планом, а «05.01 вес 90» пишут о прошедшем
    final plan = said.every((one) => one.words);
    for (var year = first.year - 2 - (latest.year - earliest.year); year <= last.year + 1; year++) {
      final shift = year - earliest.year;
      // впереди последней правки — разве что ближайший план
      if ((!plan && moved(earliest, shift).isAfter(last)) || _between(last, moved(latest, shift)) > _planned) continue;
      final cost = total + _cost(_between(first, moved(earliest, shift)), forward: true);
      if (best == null || cost < least) (best, least) = ([for (final day in days) moved(day, shift)], cost);
    }
  }
  return best;
}

// день недели рядом с датой ничего не меняет: «22 декабря, вторник»
final _weekday = RegExp(
  r'^(?:понедельник|вторник|сред[ау]|четверг|пятниц[ау]|суббот[ау]|воскресенье|понеділок|вівторок|серед[ау]|четвер|пʼятниця|п’ятниця|субота|неділя|пн|вт|ср|чт|пт|сб|вс|нд|monday|tuesday|wednesday|thursday|friday|saturday|sunday|'
  r'mon|tue|wed|thu|fri|sat|sun|luni|marți|miercuri|joi|vineri|sâmbătă|duminică|poniedziałek|wtorek|środa|czwartek|piątek|sobota|niedziela|montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag|lunes|martes|miércoles|jueves|viernes|sábado|domingo|de)$',
  caseSensitive: false,
);
final _dayInWords = RegExp(r'^[\p{L}\d\s.,’ʼ]{4,40}$', unicode: true);
final _dayNumber = RegExp(r'(?<!\d)\d{1,2}(?!\d)');
final _yearNumber = RegExp(r'(?<!\d)(?:19|20)\d{2}(?!\d)');

final _letters = RegExp(r'[\p{L}’ʼ]+', unicode: true);
final _months = _WordMemo();

/// Память о словах: одни и те же повторяются во всех заметках. Полная — начинается заново.
class _WordMemo {
  final _known = <String, bool>{};

  bool? operator [](String word) => _known[word];

  void operator []=(String word, bool value) {
    if (_known.length > 20000) _known.clear();
    _known[word] = value;
  }
}

/// День словами отдельной строкой или перед двоеточием: «## 22 декабря», «Вторник, 22 декабря»,
/// «Dec 22, 2026», «22 декабря: вес 80».
_Said? _saidWords(String line, NoteSpan span) {
  final colon = line.indexOf(':');
  final head = (colon < 0 ? line : line.substring(0, colon)).replaceAll(RegExp(r'[*_]'), '').trim();
  if (!_dayInWords.hasMatch(head) || _dayNumber.allMatches(head).length != 1) return null;
  // коротких строк с числом много, а целый разбор дат недёшев: он только там, где назван месяц
  if (!_letters.allMatches(head).any((word) => _months[word.group(0)!] ??= isMonthWord(word.group(0)!))) return null;
  final (:from, :to, around: _, :rest) = periodIn(head.replaceAll(RegExp(r'[.,]'), ' '), span.edited);
  if (from == null || to == null || to.difference(from).inHours > 25 || !rest.every(_weekday.hasMatch)) return null;
  return (year: _yearNumber.hasMatch(head) ? from.year : null, month: from.month, day: from.day, end: colon < 0 ? line.length : colon + 1, words: true);
}

/// Дата в начале строки: «12.10», «12.10.2025».
_Said? _saidDay(String line) {
  final match = _leadDate.firstMatch(line);
  if (match == null) return null;
  final day = int.parse(match.group(1)!), month = int.parse(match.group(2)!);
  // «84.10» без года и без слов после — число, а не дата, его отсеет месяц; «7.5» остаётся датой
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final year = match.group(3);
  return (year: year == null ? null : int.parse(year) + (year.length == 2 ? 2000 : 0), month: month, day: day, end: match.end, words: false);
}

/// Дата в начале строки, числом или словами, и где она кончилась. [ahead] — без года и впереди
/// последней правки: это план, а не день записи.
({DateTime day, int end, bool ahead})? _dayAt(String line, NoteSpan span, {bool words = true}) {
  final said = _saidDay(line) ?? (words ? _saidWords(line, span) : null);
  if (said == null) return null;
  final day = said.year == null ? _inSpan(said.month, said.day, span) : _date(said.year!, said.month, said.day);
  return day == null ? null : (day: day, end: said.end, ahead: said.year == null && day.isAfter(_lastDay(span)));
}

final _headingMark = RegExp(r'^\s*#{1,6}\s+');
final _bold = RegExp(r'[*_]{2}');

String _plain(String line) => line.replaceFirst(_headingMark, '').replaceAll(_bold, '').trim();

({DateTime day, int end, bool ahead})? _dayLine(String line, NoteSpan span) {
  final plain = _plain(line);
  final found = _dayAt(plain, span);
  return found != null && plain.substring(found.end).trim().isEmpty ? found : null;
}

/// День, которым подписан раздел дневника, если строка — только дата: «## 22 декабря», «22.12».
DateTime? dayOfLine(String line, NoteSpan span) => _hasDigit.hasMatch(line) ? _dayLine(line, span)?.day : null;
