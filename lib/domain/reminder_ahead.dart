part of 'reminder_parser.dart';

// «За сколько напомнить» в тексте: «напомни за 2 часа и за день», «remind me an hour before»,
// «eine Stunde vorher», «una hora antes», «godzinę przed», «cu o oră înainte». Текст уже без
// знаков над буквами и строчный.

/// Найденное «за сколько»: минуты, где стоит и уходит ли из заголовка.
typedef _Ahead = ({List<int> leads, int start, int end, bool cut});

/// Числа словами: «за два часа», «two hours before».
const _countWords = {
  'два': 2, 'две': 2, 'три': 3, 'четыре': 4, 'пять': 5, 'шесть': 6, 'семь': 7, 'восемь': 8, 'десять': 10, 'пятнадцать': 15, 'двадцать': 20, 'тридцать': 30, 'сорок': 40,
  'дві': 2, 'чотири': 4, "п'ять": 5, 'шість': 6, 'сім': 7, 'вісім': 8, "п'ятнадцять": 15, 'двадцять': 20, 'тридцять': 30,
  'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'ten': 10, 'fifteen': 15, 'twenty': 20, 'thirty': 30,
  'zwei': 2, 'drei': 3, 'vier': 4, 'funf': 5, 'zehn': 10, 'funfzehn': 15, 'zwanzig': 20, 'dreißig': 30,
  'dos': 2, 'tres': 3, 'cuatro': 4, 'cinco': 5, 'diez': 10, 'quince': 15, 'veinte': 20, 'treinta': 30,
  'dwa': 2, 'dwie': 2, 'trzy': 3, 'cztery': 4, 'piec': 5, 'dziesiec': 10, 'pietnascie': 15, 'dwadziescia': 20, 'trzydziesci': 30,
  'doua': 2, 'doi': 2, 'trei': 3, 'patru': 4, 'zece': 10, 'cincisprezece': 15, 'douazeci': 20, 'treizeci': 30,
};

final _counts = _countWords.keys.map(RegExp.escape).join('|');

/// Просьба перед «за сколько»: вместе с ним она уходит из заголовка.
const _askAhead =
    'напомни(?:ть|те)?|предупреди(?:ть|те)?|скажи(?:те)?|сообщи(?:те)?|маякни|нагадай(?:те)?|нагадати|попередь(?:те)?|скажи'
    '|remind|alert|warn|tell|notify|erinnere|erinner|recuerdame|avisame|przypomnij|powiadom|aminteste|anunta';
const _askWhom = '(?:[\\s-]+(?:мне|мені|нам|me|us|mich|uns|mi|ma))?(?:\\s+(?:заранее|пожалуйста|заздалегідь|please|bitte))?';

// дальше по-русски и по-украински: «за час», «за 2 дня», «за полтора часа»
const _slavicHalf = 'полчаса|пол\\s?часа|півгодини|пів\\s?години';
const _slavicHourHalf = 'полтора\\s+часа|півтори\\s+години';
final _slavicItem = 'за\\s+(?:$_slavicHalf|$_slavicHourHalf|(?:(?:\\d{1,3}|$_counts)\\s+)?(?:$_units))$_after';
const _onTime = 'в срок|вовремя|в момент|вчасно|on time|punktlich|a la hora|o czasie|la timp';

final _slavicAhead = RegExp(
  '$_before(?:(?<ask>$_askAhead)$_askWhom\\s+)?(?<list>$_slavicItem(?:\\s*(?:,\\s*и|,|и|і|й|та)\\s*$_slavicItem)*)'
  '(?<sharp>\\s*(?:,|и|і|та)\\s*(?:$_onTime)$_after)?'
  '(?<until>\\s+(?:до|заранее|заздалегідь)$_after)?',
  unicode: true,
);

// латиница: число и единица, потом «раньше»; без числа — только польское «godzinę przed»
final _latinItem =
    '(?:half an hour|(?:eine )?halbe stunde|media hora|pol godziny|(?:o )?jumatate de ora'
    '|(?:\\d{1,3}|an?|one|einen?|eine|una?|o|$_counts)\\s+(?:de\\s+)?(?:$_units)|godzine|dzien|tydzien)$_after';

final _latinAhead = RegExp(
  '$_before(?:(?<ask>$_askAhead)$_askWhom\\s+)?(?:(?:cu|con|um)\\s+)?(?<list>$_latinItem(?:\\s*(?:,\\s*and|,|and|und|y|i|si)\\s*(?:cu\\s+)?$_latinItem)*)'
  '\\s+(?<until>beforehand|before|earlier|in advance|ahead|prior|vorher|davor|zuvor|im voraus|fruher|vor|antes|de antelacion|przedtem|przed|wczesniej|inainte)$_after'
  '(?:\\s+erinnern$_after)?(?<sharp>\\s*(?:,|and|und|y|i|si)\\s*(?:$_onTime)$_after)?',
  unicode: true,
);

final _aheadItem = RegExp(
  '(?<halfAgain>$_slavicHourHalf)|(?<half>$_slavicHalf|half an hour|halbe stunde|media hora|pol godziny|jumatate de ora)'
  '|(?:(?<count>\\d{1,3}|$_counts)\\s+(?:de\\s+)?)?$_before(?<unit>$_units)$_after',
  unicode: true,
);

// после «до», «before», «vor», «przed» стоит само событие («до экзамена») — фраза остаётся в
// заголовке: без неё от него был бы обрывок
final _aheadOfWhat = RegExp(r'^\s+(?:de\s+|the\s+|dem\s+|der\s+)?(?!(?:этого|начала|события|цього|початку|it|that|event)(?![\p{L}\p{N}]))[\p{L}]', unicode: true);
final _aheadOfIt = RegExp(r'^\s+(?:этого|начала|события|цього|початку|it|that)(?![\p{L}\p{N}])', unicode: true);
final _afterClock = RegExp(r'\d[\s,]{1,2}$');

/// «За сколько» в [text] или null. «За 2 часа» само по себе — просто слова («уборка за 2 часа»):
/// по-русски нужна просьба рядом или «до» следом.
_Ahead? _findAhead(String text) {
  for (final pattern in [_slavicAhead, _latinAhead]) {
    for (final match in pattern.allMatches(text)) {
      final asked = match.namedGroup('ask') != null;
      final until = match.namedGroup('until')?.trim();
      // «напомни о стрижке завтра в 12 за час»: просьба раньше, фраза в конце сразу за часом
      final last = _askAnywhere.hasMatch(text) && text.substring(match.end).trim().isEmpty && _afterClock.hasMatch(text.substring(0, match.start));
      if (!asked && until == null && !last) continue;
      final leads = [for (final item in _aheadItem.allMatches(match.namedGroup('list')!)) _leadOf(item)];
      if (match.namedGroup('sharp') != null) leads.add(0);
      final rest = text.substring(match.end);
      final linked = until != null && const {'до', 'before', 'vor', 'antes', 'przed', 'inainte'}.contains(until);
      final whole = !linked || !_aheadOfWhat.hasMatch(rest);
      final it = linked ? _aheadOfIt.firstMatch(rest)?.end ?? 0 : 0;
      return (leads: sortedLeads(leads), start: match.start, end: match.end + it, cut: whole);
    }
  }
  return null;
}

int _leadOf(RegExpMatch item) {
  if (item.namedGroup('halfAgain') != null) return 90;
  if (item.namedGroup('half') != null) return 30;
  final raw = item.namedGroup('count');
  final count = raw == null ? 1 : int.tryParse(raw) ?? _countWords[raw]!;
  return count *
      switch (_unitOf(item.namedGroup('unit')!)) {
        _Unit.minute => 1,
        _Unit.hour => 60,
        _Unit.day => 1440,
        _Unit.week => 10080,
        _Unit.month => 43200,
      };
}

/// Просьба напомнить где угодно в тексте.
final _askAnywhere = RegExp(
  '$_before(?:напомни(?:те|ть)?|напоминай(?:те)?|напоминание|нагадай(?:те)?|нагадуй(?:те)?|нагадати|нагадування|remind|reminder|erinnere|erinnerung|recuerdame|recordatorio|przypomnij|przypominaj|przypomnienie|aminteste|memento)'
  '(?:[\\s-]+(?:мне|мені|me|mich|mi))?$_after',
  unicode: true,
);

/// В тексте есть «напомни»: названное время — минута звонка, а не начало события.
bool asksToRemind(String text) => _askAnywhere.hasMatch(foldText(text));

// «напомни о встрече», «remind me about», «erinnere mich an»: дальше — событие. Перед числом
// это предлог часа: польское «przypomnij o 9»
final _askAbout = RegExp('^[\\s,:]*(?:про|обо|об|о|about|of|an|sobre|o|despre|de)\\s+(?!\\d)', unicode: true);
final _digit = RegExp(r'\d');

/// Время в тексте — это время события, а не минута, в которую просили позвонить. Событие —
/// названный час без «напомни»; с «напомни» — только «напомни о встрече в 15:00».
bool _isEvent(String text, _Time time, _Date? date) {
  if (!_digit.hasMatch(text.substring(time.start, time.end))) return false;
  final ask = _askAnywhere.firstMatch(text);
  if (ask == null) return true;
  if (ask.end > time.start) return false;
  var between = text.substring(ask.end, time.start);
  // «напомни завтра о встрече в 15:00»: день между просьбой и предлогом не мешает
  if (date != null && date.start >= ask.end && date.end <= time.start) {
    between = '${text.substring(ask.end, date.start)} ${text.substring(date.end, time.start)}';
  }
  return _askAbout.hasMatch('${between.trimRight()} ');
}
