/// Свои продукты: что человек ест, сколько в этом калорий и какая порция для него обычная.
/// Собирается из уже записанного — этикеток с фото и строк дневника «Йогурт 150 г, 180 ккал».
/// Отдельного списка нет: он разошёлся бы с заметками.
library;

import 'food.dart';
import 'measures.dart';
import 'note_blocks.dart' show tableCells, tableDivider;
import 'search_query.dart' show isServiceWord;
import 'word_forms.dart';

class KnownFood {
  const KnownFood({required this.name, required this.kcal, this.protein, this.fat, this.carbs, required this.usual, this.label = false, this.times = 0});

  final String name;

  /// На 100 г. БЖУ в дневнике пишут не всегда — null.
  final double kcal;
  final double? protein, fat, carbs;

  /// Обычная порция, граммы.
  final double usual;

  /// Числа с этикетки, а не из дневника.
  final bool label;

  /// Сколько раз записан в дневник.
  final int times;
}

/// Продукт и сколько его съедено.
typedef Eaten = ({KnownFood food, double grams});

/// Съеденное в целых числах — такими же они ложатся в дневник, и итог сходится со строками.
({int kcal, int? protein, int? fat, int? carbs}) sumOf(Eaten one) {
  int? part(double? per100) => per100 == null ? null : (per100 * one.grams / 100).round();
  return (kcal: part(one.food.kcal)!, protein: part(one.food.protein), fat: part(one.food.fat), carbs: part(one.food.carbs));
}

/// Еда с фото, которую человек отметил съеденной.
KnownFood knownOf(Food food) => KnownFood(name: food.name, kcal: food.kcal, protein: food.protein, fat: food.fat, carbs: food.carbs, usual: usualPortion(food), label: food.label);

/// То же поручением для модели: числа уже посчитаны, ей остаётся найти в дневнике место.
String eatenRequest(List<Eaten> eaten) {
  String line(({int kcal, int? protein, int? fat, int? carbs}) sum) => [
    '${sum.kcal} ккал', if (sum.protein != null) 'белки ${sum.protein} г', if (sum.fat != null) 'жиры ${sum.fat} г', if (sum.carbs != null) 'углеводы ${sum.carbs} г', //
  ].join(', ');
  final sums = [for (final one in eaten) sumOf(one)];
  return [
    'Я это съел сейчас, запиши в дневник питания. Числа уже посчитаны, не меняй их:',
    for (final (index, one) in eaten.indexed) '- ${one.food.name}, ${one.grams.round()} г: ${line(sums[index])}',
    if (eaten.length > 1) 'Всего: ${sums.fold<int>(0, (total, sum) => total + sum.kcal)} ккал',
  ].join('\n');
}

final _gramsAt = RegExp(r'(?<![\d.,])(\d{1,4}(?:[.,]\d)?)\s*(\p{L}+)', unicode: true);
final _numberAt = RegExp(r'(\d+(?:[ \u00a0\u202f]\d{3})*(?:[.,]\d+)?)\s*(\p{L}+)', unicode: true);
final _part = RegExp(r'(\p{L}+)\s*[:—–-]?\s*(\d+(?:[.,]\d+)?)', unicode: true);
final _words = RegExp(r'\p{L}[\p{L}’ʼ-]*', unicode: true);

/// Слова названия основами: «Йогурта греческого» и «йогурт греческий» — одно.
Set<String> _stems(String name) => {for (final match in _words.allMatches(name)) if (!isServiceWord(match.group(0)!)) stemOf(foldText(match.group(0)!))};

String _tidy(String name) {
  final plain = name.replaceAll(RegExp(r'^[\s\-*+•—–≈~.,;]+|[\s\-—–≈~.,;:(]+$'), '').replaceAll(RegExp(r'\s+'), ' ');
  return plain.isEmpty ? plain : plain[0].toUpperCase() + plain.substring(1);
}

/// «Овсянка 250 г: 225 ккал, белки 8 г» — продукт, его вес и калории. Другое — null.
({String name, double grams, double kcal, double? protein, double? fat, double? carbs})? _eatenLine(String line) {
  Match? weight;
  for (final match in _gramsAt.allMatches(line)) {
    if (unitOf(match.group(2)!)?.$1 == 'g') {
      weight = match;
      break;
    }
  }
  if (weight == null) return null;
  final head = line.substring(0, weight.start), tail = line.substring(weight.end);
  final name = _tidy(head.substring(head.lastIndexOf(':') + 1));
  final grams = parseGrams(weight.group(1)!);
  final energy = [for (final match in _numberAt.allMatches(tail)) if (unitOf(match.group(2)!)?.$1 == 'kcal') match];
  if (name.isEmpty || name.length > 80 || energy.length != 1 || grams < 5 || grams > 3000) return null;
  if (_words.allMatches(name).any((word) => isTotalWord(word.group(0)!)) || RegExp(r'\d').hasMatch(name)) return null;
  final kcal = double.parse(energy.single.group(1)!.replaceAll(RegExp(r'[ \u00a0\u202f]'), '').replaceAll(',', '.'));
  if (kcal * 100 / grams > 950) return null;
  double? part(String key) {
    for (final match in _part.allMatches(tail)) {
      if (metricOf(match.group(1)!) == key) return parseGrams(match.group(2)!) * 100 / grams;
    }
    return null;
  }

  return (name: name, grams: grams, kcal: kcal * 100 / grams, protein: part('protein'), fat: part('fat'), carbs: part('carbs'));
}

final _weightHead = RegExp(r'^(?:вес|вага|грамм|грам|порц|кол|weight|gram|amount|portion|cantit|porț|waga|ilo|gewicht|menge|peso|cantid|г$|g$)', caseSensitive: false);

/// Строки дневника с их днём. Строка таблицы «| Обед | рис 150 г | 195 |» под шапкой с калориями
/// становится такой же строкой: «рис 150 г: 195 ккал».
List<(String, DateTime)> diaryLines(String body, {required DateTime written, required DateTime edited}) {
  final lines = body.split('\n');
  final spans = spansOf(lines, spanOf(written, edited));
  final found = <(String, DateTime)>[];
  var day = written;
  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    if (dayOfLine(line, spans[index]) case final date?) {
      day = date;
      continue;
    }
    if (!line.contains('|') || index + 1 >= lines.length || !tableDivider.hasMatch(lines[index + 1])) {
      found.add((line, day));
      continue;
    }
    final head = tableCells(line);
    String? metric(String cell) => _words.allMatches(cell).map((word) => metricOf(word.group(0)!)).nonNulls.firstOrNull;
    final columns = [for (final cell in head) metric(cell)];
    index += 2;
    for (; index < lines.length && lines[index].contains('|'); index++) {
      final cells = tableCells(lines[index]);
      if (!columns.contains('calories')) continue;
      final at = [for (final cell in cells) ?dayOfLine(cell, spans[index])].firstOrNull ?? day;
      String? name, grams;
      final parts = <String, String>{};
      for (final (column, cell) in cells.indexed) {
        if (column >= head.length || cell.trim().isEmpty || dayOfLine(cell, spans[index]) != null) continue;
        final number = RegExp(r'\d+(?:[.,]\d+)?').stringMatch(cell);
        if (nutrients.contains(columns[column])) {
          if (number != null) parts[columns[column]!] = number;
        } else if (_weightHead.hasMatch(head[column].trim()) && number != null) {
          grams = number;
        } else if (_gramsAt.hasMatch(cell) || (_words.allMatches(cell).isNotEmpty && !_words.allMatches(cell).every((word) => isMealWord(word.group(0)!)))) {
          name ??= cell.trim();
        }
      }
      if (name == null || parts['calories'] == null) continue;
      final weighed = _gramsAt.allMatches(name).any((match) => unitOf(match.group(2)!)?.$1 == 'g');
      if (!weighed && grams == null) continue;
      found.add((
        '$name${weighed ? '' : ' $grams g'}: ${parts['calories']} kcal${[for (final key in const ['protein', 'fat', 'carbs']) if (parts[key] != null) ', $key ${parts[key]}'].join()}',
        at,
      ));
    }
    index--;
  }
  return found;
}

double parseGrams(String text) => double.parse(text.replaceAll(',', '.'));

double _median(List<double> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
}

double _round(double value) => (value * 10).roundToDouble() / 10;

class FoodMemory {
  const FoodMemory._(this._known);

  static const empty = FoodMemory._([]);

  final List<({KnownFood food, Set<String> stems})> _known;

  bool get isEmpty => _known.isEmpty;

  /// Самые частые — первыми.
  Iterable<KnownFood> get all => _known.map((one) => one.food);

  /// [labels] — еда с фото: в счёт идёт только прочитанная с этикетки, остальное модель
  /// прикинула на глаз. [lines] — строки дневника с их днём.
  factory FoodMemory.of({required Iterable<({Food food, DateTime at})> labels, required Iterable<(String, DateTime)> lines}) {
    final eaten = <String, List<({String name, double grams, double kcal, double? protein, double? fat, double? carbs, DateTime at})>>{};
    final stemsOf = <String, Set<String>>{};
    for (final (line, at) in lines) {
      final one = _eatenLine(line);
      if (one == null) continue;
      final stems = _stems(one.name);
      if (stems.isEmpty) continue;
      final key = (stems.toList()..sort()).join(' ');
      stemsOf[key] = stems;
      (eaten[key] ??= []).add((name: one.name, grams: one.grams, kcal: one.kcal, protein: one.protein, fat: one.fat, carbs: one.carbs, at: at));
    }
    final known = <({KnownFood food, Set<String> stems})>[];
    final seen = <String>{};
    for (final (:food, at: _) in [for (final one in labels) if (one.food.label) one]..sort((a, b) => b.at.compareTo(a.at))) {
      final stems = _stems(food.name);
      if (stems.isEmpty || !seen.add((stems.toList()..sort()).join(' '))) continue;
      // «йогурт греческий» в дневнике — это он же: порция берётся оттуда
      final portions = [for (final entry in eaten.entries) if (stems.containsAll(stemsOf[entry.key]!)) for (final one in entry.value) one.grams];
      known.add((
        food: KnownFood(
          name: food.name,
          kcal: food.kcal,
          protein: food.protein,
          fat: food.fat,
          carbs: food.carbs,
          usual: portions.isEmpty ? usualPortion(food) : _median(portions),
          label: true,
          times: portions.length,
        ),
        stems: stems,
      ));
    }
    for (final entry in eaten.entries) {
      if (seen.contains(entry.key)) continue;
      final rows = entry.value..sort((a, b) => b.at.compareTo(a.at));
      final last = rows.first;
      // БЖУ — из последней записи, где они есть: калории при этом те же
      final full = rows.where((one) => one.protein != null && one.fat != null && one.carbs != null).firstOrNull ?? last;
      known.add((
        food: KnownFood(
          name: last.name,
          kcal: _round(last.kcal),
          protein: full.protein == null ? null : _round(full.protein!),
          fat: full.fat == null ? null : _round(full.fat!),
          carbs: full.carbs == null ? null : _round(full.carbs!),
          usual: _median([for (final one in rows) one.grams]),
          times: rows.length,
        ),
        stems: stemsOf[entry.key]!,
      ));
    }
    known.sort((a, b) => b.food.times.compareTo(a.food.times));
    return FoodMemory._(known);
  }

  /// Продукт по словам человека. Точное название главнее, дальше — этикетка, дальше — что едят
  /// чаще. Лишнее слово («йогурт вишнёвый») значит другой продукт.
  KnownFood? find(String name) {
    final asked = _stems(name);
    if (asked.isEmpty || RegExp(r'\d').hasMatch(name)) return null;
    KnownFood? best;
    var rank = -1;
    for (final (:food, :stems) in _known) {
      // «йогурт» — это «йогурт греческий», а «сыр» — не «макароны с сыром»: слово должно быть главным
      if (!stems.containsAll(asked) || (stems.length > asked.length && stems.first != asked.first)) continue;
      final own = (food.label ? 1 : 0) + (stems.length == asked.length ? 2 : 0) + (food.label && stems.length == asked.length ? 1 : 0);
      if (own > rank || (own == rank && food.times > best!.times)) (best, rank) = (food, own);
    }
    return best;
  }

  /// Знакомое, о чём говорит текст: его числа уходят модели готовыми.
  List<KnownFood> about(String text, {int most = 30}) {
    final said = _stems(text);
    return [for (final (:food, :stems) in _known) if (stems.any(said.contains)) food].take(most).toList();
  }
}

Set<String> _set(String words) => {for (final word in words.split(' ')) foldText(word)};

final _mealNames = _set(
  'завтрак обед ужин перекус полдник сніданок вечеря обід breakfast lunch dinner supper snack prânz cină gustare śniadanie obiad kolacja przekąska frühstück mittagessen abendessen desayuno almuerzo cena merienda',
);
final _ate = _set(
  'съел съела поел поела скушал скушала покушал покушала выпил выпила попил попила перекусил перекусила з’їв з’їла поїв поїла випив випила ate eaten drank had mâncat băut zjadłem zjadłam wypiłem wypiłam gegessen getrunken comí comido bebí tomé',
);
final _light = _set('сегодня сейчас только что ещё сьогодні щойно today just now azi acum dziś teraz heute gerade hoy ahora');
final _portion = RegExp(r'(?<![\d.,])(\d{1,4}(?:[.,]\d)?)\s*(\p{L}+)\.?', unicode: true);

/// «Съел йогурт 150 г и овсянку»: всё знакомо — запись готова без ИИ. Хоть одно слово
/// непонятно (новый продукт, «вчера», «2 штуки») — null.
({List<Eaten> food, String? meal})? eatenCue(String text, FoodMemory memory) {
  if (memory.isEmpty || text.length > 200 || text.contains('\n')) return null;
  var ate = false;
  String? meal;
  final kept = StringBuffer();
  var end = 0;
  for (final match in _words.allMatches(text)) {
    final word = foldText(match.group(0)!);
    final name = _mealNames.contains(word) || _mealNames.any((one) => one.length > 3 && stemOf(one) == stemOf(word));
    if (!name && !_ate.contains(word) && !_light.contains(word)) continue;
    if (name) meal ??= match.group(0)!.toLowerCase();
    if (name || _ate.contains(word)) ate = true;
    kept.write(text.substring(end, match.start));
    end = match.end;
  }
  kept.write(text.substring(end));
  if (!ate) return null;
  List<Eaten>? read(String part, int depth) {
    if (_stems(part.replaceAll(_portion, ' ')).isEmpty) return RegExp(r'\d').hasMatch(part) ? null : const [];
    if (_one(part, memory) case final one?) return [one];
    if (depth == 2) return null;
    final split = part.split(depth == 0 ? RegExp(r'[,;+]') : RegExp(r'\s(?:и|та|and|și|und|y|i)\s'));
    if (split.length == 1) return read(part, depth + 1);
    final all = <Eaten>[];
    for (final piece in split) {
      final said = read(piece, depth + 1);
      if (said == null) return null;
      all.addAll(said);
    }
    return all;
  }

  final food = read(kept.toString().replaceAll(':', ' '), 0);
  return food == null || food.isEmpty || food.length > 12 ? null : (food: food, meal: meal);
}

Eaten? _one(String part, FoodMemory memory) {
  double? grams;
  var rest = part;
  for (final match in _portion.allMatches(part)) {
    if (unitOf(match.group(2)!)?.$1 != 'g' || grams != null) return null;
    grams = parseGrams(match.group(1)!);
    rest = part.replaceRange(match.start, match.end, ' ');
  }
  if (RegExp(r'\d').hasMatch(rest) || (grams != null && (grams < 1 || grams > 3000))) return null;
  final food = memory.find(rest);
  return food == null ? null : (food: food, grams: grams ?? food.usual);
}
