part of 'measures.dart';

// Дневники, у которых своя запись: силовые («жим 60х8х3»), лекарства («ибупрофен 400 мг»),
// машина («заправил 40 л, пробег 120500»). Читаются целой строкой или частью до запятой. Без
// знакомого слова рядом «доска 50х100х3» записью не становится.

// упражнение узнаётся по первому слову: «жим лёжа», «press de banca»
final _lifts = _set(
  'жим присед приседания приседание приседаний тяга становая сгибания разгибания подъём выпады бицепс трицепс шраги присідання станова згинання випади '
  'bench squat squats deadlift row rows press overhead curl curls lunge lunges leg military barbell dumbbell '
  'împins genuflexiuni îndreptări ramat fandări wyciskanie przysiad przysiady martwy wiosłowanie wykroki uginanie '
  'bankdrücken kniebeugen kniebeuge kreuzheben rudern schulterdrücken ausfallschritte sentadilla sentadillas remo zancadas peso',
);
final _bodyweight = _set(
  'подтягивания подтягивание подтянулся подтянулась отжимания отжимание отжался отжалась брусья скручивания берпи підтягування віджимання віджався pull-ups pullups pull-up chin-ups push-ups pushups push-up sit-ups situps burpees dips '
  'flotări tracțiuni abdomene pompki podciąganie brzuszki liegestütze klimmzüge flexiones dominadas abdominales',
);
// глагол и существительное — один ряд на графике
const _exerciseName = {'подтянулся': 'подтягивания', 'подтянулась': 'подтягивания', 'отжался': 'отжимания', 'отжалась': 'отжимания', 'віджався': 'віджимання'};
// что ещё стоит среди чисел подхода
final _setWords = _set('на по раз раза разів повторений повторения повторов повт подход подхода подходов сет сета сетов підхід підходи підходів x reps rep sets set times for of ori serii serie x po na razy powtórzeń pe wdh sätze satz mal auf de veces series repeticiones');
final _setsSaid = _set('подход подхода подходов сет сета сетов підхід підходи підходів sets set serii serie sätze satz series');
final _wordOrHyphen = RegExp(r'\p{L}[\p{L}’ʼ-]*', unicode: true);
final _times = RegExp(r'(\d)\s*[xх×*]\s*(?=\d)', caseSensitive: false);
final _setNumber = RegExp(r'\d+(?:[.,]\d+)?');

/// Силовое упражнение: рабочий вес подходов, а без веса — сколько раз всего. null — не оно.
Measure? _strength(String text, String itemId, DateTime at) {
  // почти каждая строка с числом — не упражнение: первое слово решает раньше всего остального
  final opening = _wordOrHyphen.firstMatch(text);
  if (opening == null) return null;
  final begins = foldText(opening.group(0)!);
  if (!_lifts.contains(begins) && !_bodyweight.contains(begins)) return null;
  // «peso muerto» — тяга, а просто «peso» — вес человека
  if (begins == 'peso' && !foldText(text).startsWith('peso muerto')) return null;
  final first = _hasDigit.firstMatch(text)!;
  final name = text.substring(0, first.start).replaceAll(':', ' ').replaceAll(RegExp(r'\s+(?:по|на|po|na|by|of)\s*$'), '').trim();
  final words = [for (final match in _wordOrHyphen.allMatches(name)) match.group(0)!];
  if (words.isEmpty || words.length > 4) return null;
  final head = foldText(words.first);
  final own = _bodyweight.contains(head);
  if (!own && !_lifts.contains(head)) return null;

  final spec = text.substring(first.start).replaceAllMapped(_times, (match) => '${match.group(1)}x');
  for (final match in RegExp(r'\p{L}+', unicode: true).allMatches(spec)) {
    final word = foldText(match.group(0)!);
    if (!_setWords.contains(word) && _units[word]?.$1 != 'kg' && _units[word]?.$1 != 'lb') return null;
  }
  double number(String said) => double.parse(said.replaceAll(',', '.'));
  final weighed = RegExp(r'(\d+(?:[.,]\d+)?)\s*(\p{L}+)', unicode: true).allMatches(spec).where((match) => const {'kg', 'lb'}.contains(_units[foldText(match.group(2)!)]?.$1)).toList();
  final label = _exerciseName[head] ?? words.join(' ');
  Measure make(double value, String unit) => Measure(itemId: itemId, key: ownKey(label), value: value, unit: unit, label: label, at: at);
  // «60 на 8» — то же, что «60x8»
  final series = [
    for (final match in RegExp(r'\d+(?:[.,]\d+)?(?:(?:x|\s+(?:на|na|pe|auf|for|por)\s+)\d+(?:[.,]\d+)?)*').allMatches(spec))
      if (!weighed.any((one) => one.start == match.start)) [for (final one in _setNumber.allMatches(match.group(0)!)) number(one.group(0)!)],
  ];

  if (own) {
    final plain = [for (final one in series) one.fold<double>(1, (total, value) => total * value)];
    final counted = spec.split(RegExp(r'[^\p{L}]+', unicode: true)).any((word) => _setsSaid.contains(foldText(word)));
    // «3 подхода по 10» — тоже тридцать
    final total = counted && plain.length == 2 ? plain.first * plain.last : plain.fold<double>(0, (sum, one) => sum + one);
    return total < 1 || total > 5000 ? null : make(total, 'x');
  }
  double? weight;
  var unit = 'kg';
  if (weighed.isNotEmpty) {
    for (final match in weighed) {
      final value = number(match.group(1)!);
      if (weight == null || value > weight) (weight, unit) = (value, _units[foldText(match.group(2)!)]!.$1);
    }
  } else {
    for (final one in series) {
      // «60x8x3» — вес, повторы, подходы; «5x5x100» — вес последним; «3x8» веса не называет
      final said = switch (one) {
        [final a, _, _] when a >= 10 => a,
        [_, _, final c] when c >= 10 => c,
        [final a, final b] when a >= 15 && a > b => a,
        _ => null,
      };
      if (said != null && (weight == null || said > weight)) weight = said;
    }
  }
  return weight == null || weight < 1 || weight > 600 ? null : make(weight, unit);
}

const _doseUnits = {
  'мг': 'mg', 'mg': 'mg', 'мкг': 'mcg', 'mcg': 'mcg', 'µg': 'mcg', 'μg': 'mcg', 'ме': 'iu', 'мо': 'iu', 'iu': 'iu', 'ui': 'iu', 'ie': 'iu', 'ед': 'u', 'од': 'u', 'units': 'u', //
  'таб': 'tab', 'таблетка': 'tab', 'таблетки': 'tab', 'таблеток': 'tab', 'таблетку': 'tab', 'капсула': 'tab', 'капсулы': 'tab', 'капсул': 'tab', 'пігулка': 'tab', 'пігулки': 'tab', 'tab': 'tab', 'tablet': 'tab', 'tablets': 'tab', 'pill': 'tab', 'pills': 'tab', //
  'capsule': 'tab', 'capsules': 'tab', 'pastila': 'tab', 'pastile': 'tab', 'comprimate': 'tab', 'tabletka': 'tab', 'tabletki': 'tab', 'tabletek': 'tab', 'tablette': 'tab', 'tabletten': 'tab', 'pastilla': 'tab', 'pastillas': 'tab', 'comprimidos': 'tab', //
  'капель': 'drop', 'капли': 'drop', 'крапель': 'drop', 'drops': 'drop', 'picaturi': 'drop', 'kropli': 'drop', 'tropfen': 'drop', 'gotas': 'drop', //
};
final _took = _set('выпил выпила принял приняла вколол вколола уколол випив випила прийняв прийняла took taken had am luat băut wziąłem wzięłam wypiłem wypiłam genommen tomé tomado he');
final _doseLight = _set('утром днём вечером ночью сегодня сейчас перед после сном еды вранці ввечері morning evening tonight today now dimineața seara rano wieczorem dziś morgens abends mittags heute mañana noche hoy');
// назначение, покупка и состав — не приём
final _notTaken = _set(
  'принимать пить пью купить купил купила заказать прописал прописала назначил назначила назначили врач доктор курс дозировка доза приймати купити призначив лікар take buy bought prescribed doctor course dose ia cumpără doctorul brać kupić lekarz nehmen kaufen arzt tomar comprar médico',
);
final _clock = RegExp(r'(?:\s(?:в|во|о|об|at|la|o|um|a\slas))?\s\d{1,2}:\d{2}(?!\d)', caseSensitive: false);
final _dosing = RegExp(r'\d+\s*(?:раз|дн|день|дня|нед|мес|times|days|weeks|ori|zile|razy|dni|mal|tage|veces|días)|(?:мг|mg|мкг|mcg)\s*/', caseSensitive: false);
final _doseLine = RegExp(r'^(\p{L}[\p{L}\d-]*(?: \p{L}[\p{L}\d-]*){0,2}) (\d+(?:[.,]\d+)?)\s?([\p{L}µμ]+)\.?$', unicode: true);

final _afterNumber = RegExp(r'\d\s*([\p{L}µμ]+)', unicode: true);

/// Принятое лекарство или витамин с дозой. null — не оно.
Measure? _dose(String text, String itemId, DateTime at) {
  if (!_afterNumber.allMatches(text).any((match) => _doseUnits.containsKey(foldText(match.group(1)!)))) return null;
  var said = text.replaceAll(_clock, '').replaceAll(':', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  final words = said.split(' ');
  if (words.length > 9 || words.any((word) => _notTaken.contains(foldText(word)))) return null;
  while (words.isNotEmpty && _took.contains(foldText(words.first))) {
    words.removeAt(0);
  }
  while (words.isNotEmpty && _doseLight.contains(foldText(words.last))) {
    words.removeLast();
  }
  while (words.isNotEmpty && _doseLight.contains(foldText(words.first))) {
    words.removeAt(0);
  }
  said = words.join(' ');
  final match = _doseLine.firstMatch(said);
  final unit = match == null ? null : _doseUnits[foldText(match.group(3)!)];
  if (unit == null) return null;
  final name = match!.group(1)!;
  if (name.split(' ').any((word) => word.length > 1 && isServiceWord(word))) return null;
  final value = double.parse(match.group(2)!.replaceAll(',', '.'));
  return value <= 0 ? null : Measure(itemId: itemId, key: ownKey(name), value: value, unit: unit, label: name, at: at);
}

final _fuelWords = _set(
  'бензин бензина бензину заправка заправку заправил заправила заправился заправилась дизель дизеля солярка соляра топливо топлива пальне пального паливо палива заправив заправила '
  'fuel petrol gas gasoline diesel refuel refueled refuelled benzină motorină carburant alimentat paliwo paliwa benzyna benzyny tankowanie zatankowałem zatankowałam benzin tanken getankt kraftstoff gasolina combustible repostar reposté',
);
final _octane = RegExp(r'(?<=\p{L})[\s-]+(?:9[258]|100)(?=\s+(?!\p{L}))', unicode: true);
final _litres = RegExp(r'(?<![\d.,])(\d{1,3}(?:[.,]\d+)?)\s*(\p{L}+)', unicode: true);

/// Литры на заправке. Отдаёт запись и строку без них: «заправил на 900 лей» — ещё и трата.
(Measure?, String) _fuel(String text, String itemId, DateTime at) {
  final found = [for (final match in _litres.allMatches(text)) if (_units[foldText(match.group(2)!)]?.$1 == 'l') match];
  if (found.length != 1) return (null, text);
  if (!_wordOrHyphen.allMatches(text).any((match) => _fuelWords.contains(foldText(match.group(0)!)))) return (null, text);
  final value = double.parse(found.single.group(1)!.replaceAll(',', '.'));
  if (value < 1 || value > 300) return (null, text);
  // «бензин 95 40 л 900 лей»: марка — не сумма
  final rest = text.replaceRange(found.single.start, found.single.end, ' ').replaceFirst(_octane, ' ');
  return (Measure(itemId: itemId, key: 'fuel', value: value, unit: 'l', at: at), rest);
}

final _consumption = _set('расход расхода расходу витрата витрати consumption consum consumul zużycie zużycia spalanie spalania verbrauch consumo');

/// «Расход топлива», «fuel consumption»: показатель из двух слов, каждое из которых порознь о
/// другом — о тратах и о заправке.
bool saysConsumption(String text) {
  final words = [for (final match in _wordOrHyphen.allMatches(text)) foldText(match.group(0)!)];
  if (words.any((word) => word == 'kraftstoffverbrauch' || word == 'spritverbrauch')) return true;
  return words.any(_consumption.contains) && words.any((word) => _in(_fuelWords, word));
}

/// Расход на 100 км между заправками, при которых записан пробег: литры, залитые с прошлого
/// пробега, на пройденное. Заправка без пробега уходит в следующий отрезок. Пробег меньше
/// прежнего или расход невозможный — опечатка, её точки нет.
List<Measure> withConsumption(List<Measure> all) {
  final fuel = [for (final one in all) if (one.key == 'fuel' && !one.goal) one]..sort((a, b) => a.at.compareTo(b.at));
  final readings = [for (final one in all) if (one.key == 'mileage' && !one.goal) one]..sort((a, b) => a.at.compareTo(b.at));
  if (fuel.isEmpty || readings.length < 2) return all;
  DateTime day(DateTime at) => DateTime(at.year, at.month, at.day);
  final found = <Measure>[];
  var last = readings.first;
  for (final one in readings.skip(1)) {
    final passed = (one.value - last.value) * (one.unit == 'mi' ? 1.609344 : 1);
    if (passed <= 0) continue;
    final filled = [for (final fill in fuel) if (day(fill.at).isAfter(day(last.at)) && !day(fill.at).isAfter(day(one.at))) fill];
    if (!filled.any((fill) => day(fill.at) == day(one.at))) continue;
    final litres = filled.fold<double>(0, (sum, fill) => sum + fill.value);
    final value = litres * 100 / passed;
    if (passed >= 30 && value >= 2 && value <= 60) found.add(Measure(itemId: one.itemId, key: 'consumption', value: value, unit: 'l/100km', at: one.at));
    last = one;
  }
  return found.isEmpty ? all : [...all, ...found];
}

String _canon(String text) => [for (final match in _wordOrHyphen.allMatches(foldText(text))) stemOf(match.group(0)!)].join(' ');

/// Слово из «расход топлива»: в вопросе и просьбе о графике оно уже понято ([saysConsumption]).
bool isConsumptionWord(String word) {
  final folded = foldText(word);
  return _consumption.contains(folded) || _in(_fuelWords, folded) || folded.endsWith('verbrauch');
}

/// Свой показатель, названный в тексте целиком: «график жима лёжа» — `x:жим лёжа`. Отдаёт ключ
/// и оставшиеся слова.
(String?, List<String>) ownNamed(List<String> words, Set<String> ownKeys) {
  if (ownKeys.isEmpty) return (null, words);
  final byCanon = {for (final key in ownKeys) _canon(key.substring(2)): key};
  for (var size = words.length < 4 ? words.length : 4; size > 0; size--) {
    for (var from = 0; from + size <= words.length; from++) {
      final key = byCanon[_canon(words.sublist(from, from + size).join(' '))];
      if (key != null) return (key, [...words.sublist(0, from), ...words.sublist(from + size)]);
    }
  }
  return (null, words);
}

/// Свой показатель по одному слову: «жим» — `x:жим лёжа`, если жим у человека один. Их
/// несколько — null: какой, не угадываем.
String? ownByWord(String word, Set<String> ownKeys) {
  if (isServiceWord(word) || word.length < 3) return null;
  final canon = _canon(word);
  final fit = [for (final key in ownKeys) if (_canon(key.substring(2)).split(' ').first == canon) key];
  return fit.length == 1 ? fit.single : null;
}
