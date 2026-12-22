/// Запись съеденного в дневник без ИИ: строка в сегодняшний день и итог, который на неё вырос.
///
/// Дневники у всех разные, поэтому правка проверяется тем же разбором, что и графики: калории
/// сегодня выросли ровно на съеденное, остальные дни не изменились. Не сошлось — null, и запись
/// делает модель.
library;

import 'food_memory.dart';
import 'measures.dart';
import 'note_blocks.dart' show tableDivider;
import 'word_forms.dart' show foldText;

/// Слова строки на языке приложения.
class DiaryWords {
  const DiaryWords({required this.grams, required this.kcal, required this.protein, required this.fat, required this.carbs, required this.total, required this.day, required this.title});

  final String grams, kcal, protein, fat, carbs, total;

  /// Сегодня словами: «22 декабря».
  final String day;

  /// Название нового дневника.
  final String title;
}

final _bullet = RegExp(r'^\s*(?:[-*+•]|\d+[.)])\s+');
final _wordsIn = RegExp(r'\p{L}+', unicode: true);
final _numberUnit = RegExp(r'(\d+(?:[ \u00a0\u202f]\d{3})*(?:[.,]\d+)?)(\s*)(\p{L}+)', unicode: true);
final _wordNumber = RegExp(r'(\p{L}+)(\s*[:—–-]?\s*)(\d+(?:[.,]\d+)?)', unicode: true);
final _numericDay = RegExp(r'\d{1,2}\.\d{1,2}(?:\.(\d{2,4}))?');

String _parts(int kcal, int? protein, int? fat, int? carbs, DiaryWords words) => [
  '$kcal ${words.kcal}',
  if (protein != null) '${words.protein} $protein ${words.grams}',
  if (fat != null) '${words.fat} $fat ${words.grams}',
  if (carbs != null) '${words.carbs} $carbs ${words.grams}',
].join(', ');

String _line(Eaten one, DiaryWords words) {
  final sum = sumOf(one);
  return '${one.food.name} ${one.grams.round()} ${words.grams}: ${_parts(sum.kcal, sum.protein, sum.fat, sum.carbs, words)}';
}

/// Сумма записи. БЖУ неизвестны хоть у одного — в итоге их нет: неполная сумма хуже никакой.
({int kcal, int? protein, int? fat, int? carbs}) _all(List<Eaten> eaten) {
  final sums = [for (final one in eaten) sumOf(one)];
  int? add(int? Function(({int kcal, int? protein, int? fat, int? carbs}) sum) part) => sums.any((sum) => part(sum) == null) ? null : sums.fold<int>(0, (total, sum) => total + part(sum)!);
  return (kcal: add((sum) => sum.kcal)!, protein: add((sum) => sum.protein), fat: add((sum) => sum.fat), carbs: add((sum) => sum.carbs));
}

String _total(List<Eaten> eaten, DiaryWords words) {
  final all = _all(eaten);
  return _parts(all.kcal, all.protein, all.fat, all.carbs, words);
}

/// Первый день нового дневника.
String newDiary(List<Eaten> eaten, {required DiaryWords words}) => ['## ${words.day}', for (final one in eaten) '- ${_line(one, words)}', '${words.total}: ${_total(eaten, words)}'].join('\n');

/// Текст дневника с новой записью; null — его устройство не понять.
String? addToDiary(
  String body, {
  required String title,
  required DateTime written,
  required DateTime today,
  required List<Eaten> eaten,
  String? meal,
  required DiaryWords words,
}) {
  final lines = body.split('\n');
  if (eaten.isEmpty || lines.any(tableDivider.hasMatch)) return null;
  final span = spanOf(written, today);
  final spans = spansOf(lines, span);
  final days = [for (final (index, line) in lines.indexed) if (dayOfLine(line, spans[index]) case final day?) (index: index, day: day)];
  if (days.isEmpty) return null;
  int endOf(int at) {
    var end = at + 1;
    while (end < lines.length && dayOfLine(lines[end], spans[end]) == null && !lines[end].startsWith('#')) {
      end++;
    }
    while (end > at + 1 && lines[end - 1].trim().isEmpty) {
      end--;
    }
    return end;
  }

  final own = days.where((one) => one.day == DateTime(today.year, today.month, today.day)).lastOrNull;
  final List<String> next;
  if (own != null) {
    final end = endOf(own.index);
    final section = lines.sublist(own.index + 1, end);
    final totalAt = section.indexWhere(_isTotal);
    if (totalAt >= 0) {
      final grown = _grow(section[totalAt], eaten);
      if (grown == null) return null;
      section[totalAt] = grown;
    }
    final marker = section.reversed.map((line) => _bullet.stringMatch(line)).nonNulls.firstOrNull ?? '- ';
    final empty = meal == null ? -1 : section.indexWhere((line) => line.trim().endsWith(':') && _wordsIn.allMatches(line).length == 1 && foldText(_wordsIn.stringMatch(line)!) == foldText(meal));
    if (empty >= 0) {
      section[empty] = '${section[empty].trimRight()} ${eaten.map((one) => _line(one, words)).join('; ')}';
    } else {
      final at = totalAt >= 0 ? totalAt : section.length;
      section.insertAll(at, [for (final one in eaten) '$marker${_line(one, words)}']);
    }
    next = [...lines.sublist(0, own.index + 1), ...section, ...lines.sublist(end)];
  } else {
    // новый день — рядом с самым свежим: сверху, если дневник ведут от новых к старым
    final above = days.length > 1 && days.first.day.isAfter(days.last.day);
    final near = above ? days.first : days.last;
    final end = endOf(near.index);
    final section = lines.sublist(near.index + 1, end);
    final marker = section.map((line) => _bullet.stringMatch(line)).nonNulls.firstOrNull ?? '- ';
    final total = section.where(_isTotal).firstOrNull;
    final label = total == null ? '${words.total}: ' : total.substring(0, total.indexOf(RegExp(r'\d')));
    final block = [_dayLike(lines[near.index], today, words.day), for (final one in eaten) '$marker${_line(one, words)}', '$label${_total(eaten, words)}'];
    next = above ? [...lines.sublist(0, near.index), ...block, '', ...lines.sublist(near.index)] : [...lines.sublist(0, end), '', ...block, ...lines.sublist(end)];
  }
  final text = next.join('\n');
  return _adds(body, text, title: title, span: span, kcal: _all(eaten).kcal) ? text : null;
}

bool _isTotal(String line) => _wordsIn.allMatches(line).any((word) => isTotalWord(word.group(0)!)) && _numberUnit.allMatches(line).any((match) => unitOf(match.group(3)!)?.$1 == 'kcal');

double _value(String text) => double.parse(text.replaceAll(RegExp(r'[ \u00a0\u202f]'), '').replaceAll(',', '.'));

String _shown(double value, String like) {
  final round = (value * 10).round() / 10;
  final text = round == round.roundToDouble() ? '${round.round()}' : '$round';
  return like.contains(',') ? text.replaceAll('.', ',') : text;
}

/// Итог, выросший на съеденное; чисел калорий в строке несколько («осталось 500») — null.
String? _grow(String line, List<Eaten> eaten) {
  final all = _all(eaten);
  if (_numberUnit.allMatches(line).where((match) => unitOf(match.group(3)!)?.$1 == 'kcal').length != 1) return null;
  final counted = line.replaceAllMapped(_numberUnit, (match) => unitOf(match.group(3)!)?.$1 != 'kcal' ? match.group(0)! : '${_shown(_value(match.group(1)!) + all.kcal, match.group(1)!)}${match.group(2)}${match.group(3)}');
  return counted.replaceAllMapped(_wordNumber, (match) {
    final more = switch (metricOf(match.group(1)!)) {
      'protein' => all.protein,
      'fat' => all.fat,
      'carbs' => all.carbs,
      _ => null,
    };
    return more == null ? match.group(0)! : '${match.group(1)}${match.group(2)}${_shown(_value(match.group(3)!) + more, match.group(3)!)}';
  });
}

/// Сегодняшняя дата в виде соседней: «## 21 декабря» — «## 22 декабря», «21.12.2026» — «22.12.2026».
String _dayLike(String line, DateTime today, String inWords) {
  final numeric = _numericDay.firstMatch(line);
  String two(int value) => '$value'.padLeft(2, '0');
  if (numeric != null) {
    final year = numeric.group(1);
    return line.replaceRange(numeric.start, numeric.end, '${two(today.day)}.${two(today.month)}${year == null ? '' : '.${year.length == 2 ? two(today.year % 100) : today.year}'}');
  }
  final head = RegExp(r'^[\s#*_>-]*').stringMatch(line) ?? '', tail = RegExp(r'[\s:*_]*$').stringMatch(line) ?? '';
  return '$head$inWords$tail';
}

bool _adds(String before, String after, {required String title, required NoteSpan span, required int kcal}) {
  Map<String, double> sums(String body) {
    final sums = <String, double>{};
    for (final one in measuresOf(itemId: '', title: title, body: body, written: span.written, edited: span.edited)) {
      if (one.goal) continue;
      final key = '${one.at.year}-${one.at.month}-${one.at.day} ${one.key}';
      sums[key] = (sums[key] ?? 0) + one.value;
    }
    return sums;
  }

  final was = sums(before), now = sums(after);
  final today = '${span.edited.year}-${span.edited.month}-${span.edited.day} ';
  if (((now['${today}calories'] ?? 0) - (was['${today}calories'] ?? 0) - kcal).abs() > .5) return false;
  for (final key in {...was.keys, ...now.keys}) {
    if (key.startsWith(today) && nutrients.contains(key.substring(today.length))) continue;
    if (((now[key] ?? 0) - (was[key] ?? 0)).abs() > .001) return false;
  }
  return true;
}
