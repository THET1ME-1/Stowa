/// Правка готовой заметки по поручению: модель называет кусок, который меняет, а не присылает
/// заметку заново. Всё, чего она не назвала, остаётся как было.
library;

import 'chart.dart' show ChartSpec, chartBlock, chartsIn;
import 'item_title.dart' show titleFor, titleIsFirstLine;
import 'word_forms.dart' show foldText, stemOf;

/// «Вот этот кусок — на вот этот». Пустая замена стирает.
class TextChange {
  const TextChange(this.find, this.replace, {this.everywhere = false});

  final String find;
  final String replace;

  /// Все вхождения, а не одно: «замени Федю на Саню везде».
  final bool everywhere;
}

// неразрывные пробелы модель возвращает обычными: длина та же, места кусков совпадают
String _spaced(String text) => text.replaceAll(RegExp('[\u00a0\u202f]'), ' ');

List<int> _places(String text, String part) {
  final places = <int>[];
  for (var at = text.indexOf(part); at >= 0; at = text.indexOf(part, at + part.length)) {
    places.add(at);
  }
  return places;
}

/// Заметка после замены. null — куска нет или их несколько и непонятно, который: угадывать
/// нельзя, заметка остаётся прежней.
String? changeText(String body, TextChange change) {
  if (change.find.trim().isEmpty) return null;
  final text = _spaced(body);
  var part = _spaced(change.find);
  var places = _places(text, part);
  if (places.isEmpty) {
    part = part.trim();
    places = _places(text, part);
  }
  if (places.isEmpty) return null;
  if (places.length > 1 && !change.everywhere) {
    // «молоко» есть и в «кокосовое молоко»: строка целиком главнее куска
    places = [
      for (final at in places)
        if ((at == 0 || text[at - 1] == '\n') && (at + part.length == text.length || text[at + part.length] == '\n')) at,
    ];
    if (places.length != 1) return null;
  }
  // перенос в конце замены нужен, только если он был и в найденном
  final replace = part == part.trimRight() ? change.replace.trimRight() : change.replace;
  final result = StringBuffer();
  var from = 0;
  for (final at in places) {
    var start = at;
    var end = at + part.length;
    if (replace.isEmpty) {
      // стёртая строка не оставляет за собой пустую
      final opens = start == 0 || body[start - 1] == '\n';
      if (opens && end < body.length && body[end] == '\n') {
        end++;
      } else if (opens && end == body.length && start > 0) {
        start--;
      }
    }
    if (start > from) result.write(body.substring(from, start));
    result.write(replace);
    from = end;
  }
  result.write(body.substring(from));
  return result.toString();
}

final _listItem = RegExp(r'^\s*(?:[-*+]|\d+[.)])\s');

/// Дописать в конец: пункт к списку — следующей строкой, прочее — новым абзацем.
String appendText(String body, String text) {
  final before = body.trimRight();
  final added = text.trim();
  if (before.trim().isEmpty) return added;
  if (added.isEmpty) return body;
  final list = _listItem.hasMatch(before.split('\n').last) && _listItem.hasMatch(added.split('\n').first);
  return '$before${list ? '\n' : '\n\n'}$added';
}

/// Графики в начало заметки: их просили увидеть. Первая строка, ставшая заголовком, остаётся
/// первой. Такой же график уже есть — второй не нужен.
String addCharts(String body, List<ChartSpec> charts, {required String title}) {
  final own = chartsIn(body);
  final blocks = [for (final one in charts) if (!own.any((had) => had.kind == one.kind && had.of == one.of)) chartBlock(one)].join('\n\n');
  if (blocks.isEmpty) return body;
  if (body.trim().isEmpty) return blocks;
  if (!titleIsFirstLine(body, title)) return '$blocks\n\n$body';
  final [first, ...rest] = body.trimLeft().split('\n');
  return ['$first\n\n$blocks', rest.join('\n').trimLeft()].where((part) => part.isNotEmpty).join('\n\n');
}

final _embed =RegExp(r'!\[\[[^\]\n]+\]\]');

/// Модель переписала заметку целиком. Графики и вложения, которые она пропустила, встают в
/// конец: переписывать просили слова, а не терять фото.
String keepBlocks(String before, String after) {
  final kept = [
    for (final chart in chartsIn(before).map(chartBlock)) if (!after.contains(chart)) chart,
    for (final match in _embed.allMatches(before)) if (!after.contains(match.group(0)!)) match.group(0)!,
  ];
  return [after.trim(), ...kept].where((part) => part.isNotEmpty).join('\n\n');
}

/// Заголовок после правки текста: сделанный из первой строки идёт за ней, данный человеком —
/// остаётся.
String titleAfter({required String title, required String before, required String after}) {
  if (!titleIsFirstLine(before, title)) return title;
  final next = titleFor(after);
  return next.isEmpty ? title : next;
}

final _words = RegExp(r'[\p{L}\p{N}]+', unicode: true);
const _gap = '[…]';

/// Что показать модели: заметку до [limit] знаков — целиком, длинную — началом и строками вокруг
/// слов запроса ([stems] — их основы). [whole] — показано всё.
({String text, bool whole}) excerptFor(String text, Set<String> stems, int limit) {
  if (text.length <= limit) return (text: text, whole: true);
  final lines = text.split('\n');
  final taken = <int>{};
  var size = 0;
  bool take(int index) {
    if (index < 0 || index >= lines.length || taken.contains(index)) return true;
    if (size + lines[index].length + 1 > limit) return false;
    taken.add(index);
    size += lines[index].length + 1;
    return true;
  }

  for (var index = 0; index < lines.length && size < limit ~/ 3; index++) {
    if (!take(index)) break;
  }
  for (var index = 0; index < lines.length; index++) {
    if (!_words.allMatches(foldText(lines[index])).any((word) => stems.contains(stemOf(word.group(0)!)))) continue;
    if (!take(index)) break;
    for (final near in [index - 1, index + 1]) {
      take(near);
    }
  }
  // место осталось — дальше с начала
  for (var index = 0; index < lines.length; index++) {
    if (!take(index)) break;
  }
  if (taken.isEmpty) return (text: '${text.substring(0, limit)}$_gap', whole: false);
  final order = taken.toList()..sort();
  final shown = <String>[];
  var last = -1;
  for (final index in order) {
    if (index != last + 1) shown.add(_gap);
    shown.add(lines[index]);
    last = index;
  }
  if (last != lines.length - 1) shown.add(_gap);
  return (text: shown.join('\n'), whole: false);
}
