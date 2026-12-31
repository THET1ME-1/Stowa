part of 'reminder_parser.dart';

// Повтор в тексте: «каждый понедельник», «по будням», «5 числа каждого месяца», «раз в 2 недели»
// на семи языках приложения. Текст уже без знаков над буквами и строчный. Час и дату ищет
// обычный разбор в тексте без этих слов.

/// Найденный повтор: чего и сколько, где это написано.
class _Repeat {
  RepeatUnit? unit;
  var every = 1;
  final weekdays = <int>{};
  final monthDays = <int>{};

  /// «Каждое утро» — 9, «каждый вечер» — 19 и поправка соседнего часа.
  (int, _Part)? part;

  /// Названо твёрдо («каждый понедельник»), а не словами, которые бывают и просто рассказом
  /// («каждый день», «по понедельникам закрыто»).
  var firm = false;
  final spans = <(int, int)>[];
}

/// Дни недели после «каждый», «every», «jeden», «cada», «co», «fiecare».
const _everyDay = {
  'понедельник': 1, 'вторник': 2, 'среду': 3, 'четверг': 4, 'пятницу': 5, 'субботу': 6, 'воскресенье': 7,
  'понеділок': 1, 'вівторок': 2, 'середу': 3, 'четвер': 4, "п'ятницю": 5, 'суботу': 6, 'неділю': 7,
  'понеділка': 1, 'вівторка': 2, 'середи': 3, 'четверга': 4, "п'ятниці": 5, 'суботи': 6, 'неділі': 7,
  'monday': 1, 'tuesday': 2, 'wednesday': 3, 'thursday': 4, 'friday': 5, 'saturday': 6, 'sunday': 7,
  'montag': 1, 'dienstag': 2, 'mittwoch': 3, 'donnerstag': 4, 'freitag': 5, 'samstag': 6, 'sonnabend': 6, 'sonntag': 7,
  'lunes': 1, 'martes': 2, 'miercoles': 3, 'jueves': 4, 'viernes': 5, 'sabado': 6, 'domingo': 7,
  'poniedzialek': 1, 'wtorek': 2, 'srode': 3, 'czwartek': 4, 'piatek': 5, 'sobote': 6, 'niedziele': 7,
  'luni': 1, 'marti': 2, 'miercuri': 3, 'joi': 4, 'vineri': 5, 'sambata': 6, 'duminica': 7,
};

/// «Щопонеділка» — уже с «каждый» внутри.
const _uaEach = {'щопонеділка': 1, 'щовівторка': 2, 'щосереди': 3, 'щочетверга': 4, "щоп'ятниці": 5, 'щосуботи': 6, 'щонеділі': 7};

/// После «по», «on», «los», «w»: привычный день. Немецкое «montags» — само по себе.
const _habitDay = {
  'понедельникам': 1, 'вторникам': 2, 'средам': 3, 'четвергам': 4, 'пятницам': 5, 'субботам': 6, 'воскресеньям': 7,
  'пн': 1, 'вт': 2, 'ср': 3, 'чт': 4, 'пт': 5, 'сб': 6, 'вс': 7, 'нд': 7,
  'понеділках': 1, 'вівторках': 2, 'середах': 3, 'четвергах': 4, "п'ятницях": 5, 'суботах': 6, 'неділях': 7,
  'mondays': 1, 'tuesdays': 2, 'wednesdays': 3, 'thursdays': 4, 'fridays': 5, 'saturdays': 6, 'sundays': 7,
  'lunes': 1, 'martes': 2, 'miercoles': 3, 'jueves': 4, 'viernes': 5, 'sabados': 6, 'domingos': 7,
  'poniedzialki': 1, 'wtorki': 2, 'srody': 3, 'czwartki': 4, 'piatki': 5, 'soboty': 6, 'niedziele': 7,
};
const _ownHabitDay = {
  'montags': 1, 'dienstags': 2, 'mittwochs': 3, 'donnerstags': 4, 'freitags': 5, 'samstags': 6, 'sonnabends': 6, 'sonntags': 7,
  'lunea': 1, 'martea': 2, 'miercurea': 3, 'joia': 4, 'vinerea': 5,
};

String _namesOf(Map<String, int> days) => days.keys.map(RegExp.escape).join('|');

const _joint = r'\s*(?:,\s*(?:и|і|й|та|and|und|y|i|si)?|(?:и|і|й|та|and|und|y|i|si|&)(?=\s))\s*';
const _eachLead =
    'кажд(?:ый|ую|ое)|кожн(?:ий|у|ого|ої|е)|кожен|every|each|jede[nrsm]?|immer|cada|todos los|(?:we?\\s+)?kazd(?:y|a|ego|ej)|co|(?:in\\s+)?fiecare';

// дни через запятую и «и», перед каждым предлог может повториться: «каждый вторник и каждый четверг»
RegExp _dayList(String lead, Map<String, int> days) =>
    RegExp('$_before(?:$lead)\\s+(?:${_namesOf(days)})$_after(?:$_joint(?:(?:$lead)\\s+)?(?:${_namesOf(days)})$_after)*', unicode: true);

final _eachDays = _dayList(_eachLead, _everyDay);
final _uaEachDays = RegExp('$_before(?:${_namesOf(_uaEach)})$_after(?:$_joint(?:${_namesOf(_uaEach)})$_after)*', unicode: true);
final _habitDays = _dayList('по|on|los|we?', _habitDay);
final _ownHabitDays = RegExp('$_before(?:${_namesOf(_ownHabitDay)})$_after(?:$_joint(?:${_namesOf(_ownHabitDay)})$_after)*', unicode: true);

final _workdays = _word(
  'по будням|по будним дням|в будни|в будние дни|кажд(?:ый|ые) будн(?:ий|ие) д(?:ень|ни)|по рабочим дням|кажд(?:ый|ые) рабочи[йе] д(?:ень|ни)|(?:с понедельника по|с пн по) (?:пятницу|пт)'
  '|по буднях|у будні|в будні|щобудня|у робочі дні|кожного робочого дня'
  '|(?:по\\s+)?пн\\s*[-–—]\\s*пт'
  '|on weekdays|every weekday|weekdays|every workday|on workdays|monday (?:to|through|till) friday|mon\\s*[-–—]\\s*fri'
  '|werktags|jeden werktag|an werktagen|unter der woche|(?:von )?montag bis freitag|mo\\s*[-–—]\\s*fr'
  '|entre semana|(?:todos )?los dias laborables|cada dia laborable|de lunes a viernes'
  '|w dni robocze|w dni powszednie|(?:w )?kazdy dzien roboczy|od poniedzialku do piatku'
  '|in zilele lucratoare|in timpul saptamanii|de luni pana vineri|luni\\s*[-–—]\\s*vineri',
);
final _weekendDays = _word(
  'по выходным|кажд(?:ые|ый) выходн(?:ые|ой)|по вихідних|щовихідних|кожні вихідні|on weekends|every weekend|weekends|jedes wochenende|an wochenenden|am wochenende immer'
  '|(?:todos )?los fines de semana|cada fin de semana|(?:w )?kazdy weekend|co weekend|w weekendy|in fiecare weekend|in weekenduri',
);

const _numbers = r'\d{1,2}(?:\s*(?:,|и|і|й|та|and|und|y|i|si)\s*\d{1,2})*';
const _eachMonth =
    'каждого месяца|каждый месяц|ежемесячно|кожного місяця|кожен місяць|щомісяця|щомісячно|(?:of )?(?:every|each) month|monthly|jede[ns] monats?|monatlich'
    '|de cada mes|cada mes|mensualmente|kazdego miesiaca|co miesiac|(?:ale )?fiecarei luni|in fiecare luna|lunar';
const _dayOfMonth =
    '(?:(?:по|к)\\s+)?(?<ru>$_numbers)(?:\\s*-?\\s*(?:го|е|ое))?\\s+числ(?:о|а)|(?:on\\s+)?(?:the\\s+)?(?<en>\\d{1,2})(?:st|nd|rd|th)|(?:am\\s+)?(?<de>\\d{1,2})\\.'
    '|(?:el\\s+)?(?:dia\\s+)?(?<es>\\d{1,2})(?=\\s+de\\s+cada)|(?<pl>\\d{1,2})\\.?(?:-?go)?(?:\\s+dnia)?(?=\\s+kazdego)|(?:pe|in data de)\\s+(?<ro>\\d{1,2})';

/// «5 числа каждого месяца», «каждый месяц 5 числа», «каждое 5 число», «every 5th».
final _monthly = [
  RegExp('(?<![\\p{L}\\p{N}.:])(?:$_dayOfMonth)\\s*,?\\s*(?:$_eachMonth)$_after', unicode: true),
  RegExp('$_before(?:$_eachMonth)\\s*,?\\s*(?:$_dayOfMonth|(?:el\\s+)?dia\\s+(?<es2>\\d{1,2})|(?<pl2>\\d{1,2})\\.?(?:-?go)?\\s+dnia)(?![\\p{L}\\p{N}]|\\.\\d)', unicode: true),
  RegExp('$_before(?:кажд(?:ое|ого)|кожного)\\s+(?<ru>$_numbers)(?:\\s*-?\\s*(?:го|е|ое))?\\s+числ(?:о|а)$_after', unicode: true),
  RegExp('$_before(?:on\\s+)?every\\s+(?<en>\\d{1,2})(?:st|nd|rd|th)$_after(?!\\s+(?:minute|hour|day|week|month|year|time))', unicode: true),
  RegExp('$_before(?:jeden\\s+(?<de>\\d{1,2})\\.|kazdego\\s+(?<pl>\\d{1,2})(?:\\.|-?go)(?:\\s+dnia)?)(?!\\s*(?:\\d|tag|woche|monat))', unicode: true),
];
final _monthEnd = _word(
  '(?:в )?последн(?:ий|его) д(?:ень|ня) каждого месяца|в конце каждого месяца|(?:в )?останній день кожного місяця|наприкінці кожного місяця|(?:on )?the last day of (?:every|each) month|at the end of (?:every|each) month'
  '|am letzten tag jedes monats|(?:el )?ultimo dia de cada mes|(?:w )?ostatni(?:ego)? d(?:zien|nia) kazdego miesiaca|(?:in )?ultima zi a fiecarei luni',
);

/// «Каждое утро», «every evening»: день и час разом.
final _eachPart = [
  for (final (body, hour, part) in const [
    ('каждое утро|кожного ранку|щоранку|every morning|each morning|jeden morgen|cada manana|todas las mananas|co rano|kazdego ranka|in fiecare dimineata', 9, _Part.morning),
    ('каждый вечер|кожного вечора|щовечора|every evening|each evening|jeden abend|todas las tardes|cada tarde|co wieczor|kazdego wieczoru|in fiecare seara', 19, _Part.evening),
    ('каждую ночь|щоночі|every night|each night|jede nacht|cada noche|todas las noches|co noc|in fiecare noapte', 21, _Part.evening),
  ])
    (_word(body), hour, part),
];

/// Одним словом: «ежедневно», «weekly», «todos los días».
final _adverbs = <(RegExp, RepeatUnit, int)>[
  for (final (body, unit, every) in const [
    ('ежедневно|щодня|щоденно|кожного дня|daily|taglich|diariamente|a diario|todos los dias|codziennie|co dzien|kazdego dnia|zilnic', RepeatUnit.day, 1),
    ('еженедельно|щотижня|щотижнево|weekly|wochentlich|semanalmente|todas las semanas|cotygodniowo|saptamanal', RepeatUnit.week, 1),
    ('ежемесячно|щомісяця|щомісячно|monthly|monatlich|mensualmente|todos los meses|lunar', RepeatUnit.month, 1),
    ('ежеквартально|кажд(?:ый|ого) квартал(?:а)?|раз в квартал|щокварталу|раз на квартал|quarterly|every quarter|vierteljahrlich|jedes quartal|trimestralmente|cada trimestre|co kwartal|trimestrial', RepeatUnit.month, 3),
    ('раз в полгода|каждые полгода|раз на півроку|кожні півроку|every half year|twice a year|halbjahrlich|cada medio ano|co pol roku|o data la jumatate de an', RepeatUnit.month, 6),
    ('ежегодно|щороку|щорічно|yearly|annually|jahrlich|anualmente|todos los anos|corocznie|anual', RepeatUnit.year, 1),
  ])
    (_word(body), unit, every),
];

const _repeatUnits =
    '$_units|годину|год|года|лет|рік|роки|років|years?|jahre?n?|anos?|roku|rok|lata|lat|ani|an'
    '|dia|tage|semana|miesiace|tygodnie|luna';

/// «Каждые 2 недели», «раз в месяц», «every other day», «alle 3 Tage», «co 2 tygodnie».
final _counted = [
  RegExp('$_before(?:every\\s+(?:other|second)|jede[nrsm]?\\s+zweite[nrsm]?|co\\s+drugi|кажд(?:ый|ую)\\s+втор(?:ой|ую)|кожн(?:ий|у)\\s+друг(?:ий|у))\\s+(?<unit>$_repeatUnits)$_after', unicode: true),
  RegExp(
    '$_before(?:раз\\s+(?:в|на|у)|once\\s+(?:every|an?|per)|einmal\\s+(?:pro|alle|am|im|in\\s+der)|una\\s+vez\\s+(?:al|a\\s+la|por|cada)|raz\\s+(?:na|we?)|o\\s+data\\s+(?:pe|la)'
    '|кажд(?:ый|ую|ое|ые)|кожн(?:ий|у|ого|ої|е|і)|кожен|every|each|jede[nrsm]?|alle|cada|co|kazd(?:y|a|e|ego)|(?:in\\s+|la\\s+)?fiecare)'
    '\\s+(?:(?<count>\\d{1,3}|$_counts)\\s+)?(?<unit>$_repeatUnits)$_after',
    unicode: true,
  ),
];

/// Повтор в [text] или null. Нашлось — эти места в [_Repeat.spans].
_Repeat? _findRepeat(String text) {
  final found = _Repeat();
  var rest = text;
  void take(RegExpMatch match) {
    found.spans.add((match.start, match.end));
    // места прежние: дальше ищется в тексте без уже понятого
    rest = rest.replaceRange(match.start, match.end, ' ' * (match.end - match.start));
  }

  for (final pattern in _monthly) {
    final match = pattern.firstMatch(rest);
    if (match == null) continue;
    final raw = [for (final name in match.groupNames) match.namedGroup(name)].nonNulls.first;
    final days = [for (final one in RegExp(r'\d+').allMatches(raw)) int.parse(one[0]!)];
    if (days.any((day) => day < 1 || day > 31)) continue;
    found.monthDays.addAll(days);
    take(match);
    break;
  }
  if (_monthEnd.firstMatch(rest) case final match?) {
    found.monthDays.add(31);
    take(match);
  }
  if (found.monthDays.isNotEmpty) {
    found
      ..unit = RepeatUnit.month
      ..firm = true;
    return found;
  }

  for (final (pattern, days) in [(_workdays, workdays), (_weekendDays, weekendDays)]) {
    if (pattern.firstMatch(rest) case final match?) {
      found.weekdays.addAll(days);
      take(match);
    }
  }
  for (final (pattern, names, firm) in [(_eachDays, _everyDay, true), (_uaEachDays, _uaEach, true), (_habitDays, _habitDay, false), (_ownHabitDays, _ownHabitDay, false)]) {
    for (final match in pattern.allMatches(rest).toList()) {
      for (final word in RegExp(r"[\p{L}']+", unicode: true).allMatches(match[0]!)) {
        if (names[word[0]] case final day?) found.weekdays.add(day);
      }
      found.firm |= firm;
      take(match);
    }
  }
  if (found.weekdays.isNotEmpty) found.unit = RepeatUnit.week;

  if (found.unit == null) {
    for (final (pattern, hour, part) in _eachPart) {
      if (pattern.firstMatch(rest) case final match?) {
        found
          ..unit = RepeatUnit.day
          ..part = (hour, part);
        take(match);
        return found;
      }
    }
  }
  final generic = _genericRepeat(rest);
  if (generic != null) {
    final (match, unit, every) = generic;
    // «раз в 2 недели по понедельникам» — дни от одного, счёт от другого
    if (found.unit == null || unit == RepeatUnit.week) {
      found
        ..unit = unit
        ..every = every;
      take(match);
    }
  }
  return found.unit == null ? null : found;
}

(RegExpMatch, RepeatUnit, int)? _genericRepeat(String text) {
  for (final (pattern, unit, every) in _adverbs) {
    if (pattern.firstMatch(text) case final match?) return (match, unit, every);
  }
  for (final (index, pattern) in _counted.indexed) {
    for (final match in pattern.allMatches(text)) {
      final unit = _repeatUnitOf(match.namedGroup('unit')!);
      if (unit == null) continue;
      final raw = index == 0 ? '2' : match.namedGroup('count');
      // «alle Tage» без числа — «все дни», а не «каждый день»
      if (raw == null && match[0]!.startsWith('alle')) continue;
      final every = raw == null ? 1 : int.tryParse(raw) ?? _countWords[raw]!;
      if (every > 0) return (match, unit, every);
    }
  }
  return null;
}

RepeatUnit? _repeatUnitOf(String unit) {
  if (RegExp(r'^(?:год|года|лет|рік|роки|років|years?|jahre?n?|anos?|roku|rok|lata|lat|ani|an)$').hasMatch(unit)) return RepeatUnit.year;
  if (unit == 'сутки') return RepeatUnit.day;
  return switch (_unitOf(unit)) {
    // чаще раза в час телефон напоминать не будет
    _Unit.minute => null,
    _Unit.hour => RepeatUnit.hour,
    _Unit.day => RepeatUnit.day,
    _Unit.week => RepeatUnit.week,
    _Unit.month => RepeatUnit.month,
  };
}

/// Длиннее — уже рассказ, а не просьба.
const _repeatLine = 140;

ReminderMatch? _parseRepeat(String text, String lower, DateTime now, int workEnd, {required bool unseen}) {
  if (unseen && !_askAnywhere.hasMatch(lower)) return null;
  final found = _findRepeat(lower);
  if (found == null) return null;
  final (from, to) = _lineOf(lower, found.spans.first.$1);
  if (to - from > _repeatLine || found.spans.any((span) => span.$1 < from || span.$2 > to)) return null;
  // час ищется в той же строке и без слов повтора: «в 2» из «раз в 2 недели» — не два часа
  var line = '${' ' * from}${lower.substring(from, to)}';
  for (final (start, end) in found.spans) {
    line = line.replaceRange(start, end, ' ' * (end - start));
  }
  final time = _parse(text, line, now, workEnd);
  // «каждый день думаю: через час встану» — просьба разовая
  if (_findRelative(line) != null) return null;
  final asked = _askAnywhere.hasMatch(lower);
  final phrase = lower.substring(from, to).trim();
  final short = _repeatWords.allMatches(phrase).length <= 12;
  final spoken = _spoken.hasMatch(phrase);
  if (time == null && !asked && !(short && !spoken && (found.firm || _isTask(line, phrase, found)))) return null;

  final unit = found.unit!;
  var at = time?.at;
  var hour = at?.hour ?? _morning;
  if (found.part case (final partHour, final part)?) hour = at != null && time!.hasTime ? _hourOfPart(hour, part) : partHour;
  final minute = at?.minute ?? 0;
  if (at == null && unit == RepeatUnit.hour) {
    at = now.add(Duration(hours: found.every));
    at = DateTime(at.year, at.month, at.day, at.hour, at.minute);
  } else {
    at = DateTime(at?.year ?? now.year, at?.month ?? now.month, at?.day ?? now.day, hour, minute);
    if (found.part != null && at.subtract(const Duration(days: 1)).isAfter(now)) at = DateTime(at.year, at.month, at.day - 1, hour, minute);
    if (!at.isAfter(now)) at = DateTime(at.year, at.month, at.day + 1, hour, minute);
  }
  final base = Recurrence.from(at, unit, every: found.every);
  final repeat = Recurrence(
    unit: unit,
    every: found.every,
    weekdays: found.weekdays.isEmpty ? base.weekdays : found.weekdays,
    monthDays: found.monthDays.isEmpty ? base.monthDays : found.monthDays,
    month: base.month,
    hour: at.hour,
    minute: at.minute,
  );
  final parts = [...found.spans, ...?time?.parts]..sort((a, b) => a.$1.compareTo(b.$1));
  return ReminderMatch(
    start: parts.first.$1,
    end: parts.map((part) => part.$2).reduce((a, b) => a > b ? a : b),
    parts: parts,
    at: repeat.first(at),
    // «каждый понедельник» без часа — всё равно звонок, а не день места
    hasTime: true,
    event: time?.event ?? false,
    repeat: repeat,
  );
}

(int, int) _lineOf(String text, int at) {
  final end = text.indexOf('\n', at);
  return (at == 0 ? 0 : text.lastIndexOf('\n', at - 1) + 1, end < 0 ? text.length : end);
}

final _repeatWords = RegExp(r'[\p{L}\p{N}]+', unicode: true);

// рассказ о себе и других, а не дело: «я каждый день…», «every day is the same», «закрыто»
final _spoken = _word(
  'я|мы|он|она|они|ты|вы|был|была|было|были|есть у|закрыт[аоы]?|открыт[аоы]?|одно и то же|ми|він|вона|вони|ти|ви|був|була|було|були|зачинено|відчинено|одне й те саме'
  '|i|we|he|she|it|they|you|is|are|was|were|closed|open|same|ich|wir|er|sie|es|du|ihr|ist|sind|war|waren|geschlossen|geoffnet'
  // без польских «on», «my» и немецкого «am»: по-английски и по-немецки это предлоги и «мой»
  '|yo|nosotros|ella|ellos|es|son|era|fue|cerrado|abierto|ja|ona|oni|jest|sa|byl|byla|bylo|zamkniete|otwarte|eu|noi|ei|este|sunt|erau|inchis|deschis',
);

// неопределённая форма: «пить воду», «полити кактус», «zmienić pościel», «sacar la basura», «Blumen gießen»
// «пять минут», «почти» — не дела
final _infinitive = RegExp(r'(?<![\p{L}])(?!(?:пять|шесть|девять|десять|опять|есть|часть|почти|дети|гости|новости|сети|шість|дев|області)(?![\p{L}]))\p{L}*\p{L}{2}(?:ть|ться|ти|тися)(?![\p{L}])|\p{L}[aeiy]c(?: sie)?(?![\p{L}])|\p{L}{2}(?:[aei]r|[aei]rse)(?![\p{L}])|\p{L}{2}e?n$', unicode: true);

/// Рядом с повтором — дело: «каждый день пить воду». Английский и румынский глагол по виду не
/// узнать, там хватает того, что повтор стоит в начале или в конце.
bool _isTask(String line, String phrase, _Repeat found) {
  final rest = line.trim();
  if (rest.isEmpty || _nameLike.hasMatch(phrase)) return false;
  if (_latinOnly.hasMatch(rest) && _plainLanguage.hasMatch(phrase)) return rest.contains(' ');
  return _infinitive.hasMatch(rest);
}

final _latinOnly = RegExp(r'^[^\u0400-\u04FF]+$');
// «daily standup», «monthly budget», «Lunar New Year» — чаще название: ему нужен час или просьба
final _nameLike = _word('daily|weekly|monthly|yearly|annually|quarterly|lunar|anual|saptamanal|trimestrial');
final _plainLanguage = _word('every|each|once|fiecare|o data');
