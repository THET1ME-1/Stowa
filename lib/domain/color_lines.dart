/// Цвет и маркер живут внутри одной строки: так их читают и Stowa, и Obsidian. Перенос
/// посреди цветного куска поэтому делит его на куски по строкам, у каждого своя пара тегов.
/// Иначе пара рвалась, и вместо цвета человек видел `<span style="color:#BCB1FF">итого`
/// (тестировщица 24.12.2026: «выделяешь и хочешь начать с новой строки — появляется это»).
library;

import 'note_blocks.dart' show codeLines;

// цвет — `span` со стилем, маркер — `mark` со стилем и без; голый `<span>` — чужая разметка
const _openTag = r'<span\s+style\s*=\s*"[^"]*"\s*>|<mark(?:\s+style\s*=\s*"[^"]*")?\s*>';
final _open = RegExp(_openTag, caseSensitive: false);
final _anyTag = RegExp('$_openTag|</(?:span|mark)>', caseSensitive: false);

String _kindOf(RegExpMatch open) => open.group(0)!.substring(1, 5).toLowerCase();

// значок строки остаётся снаружи цвета: внутри он перестал бы быть списком
final _lead = RegExp(r'^\s*(?:#{1,6} |[-*+] \[[ xX]\] |[-*+•] |\d{1,3}[.)] |> ?)?');

final _emptyPair = RegExp(r'<span\s+style\s*=\s*"[^"]*"\s*></span>|<mark(?:\s+style\s*=\s*"[^"]*")?\s*></mark>', caseSensitive: false);

/// Пара тегов: где открывается, где текст внутри и где кончается.
typedef _Pair = ({int start, int innerStart, int innerEnd, int end, String open, String close});

// самая короткая пара, внутри которой есть перенос: вложенная делится раньше внешней
_Pair? _broken(String text) {
  final stack = <RegExpMatch>[];
  // теги внутри блока кода — текст кода, а не цвет
  final code = text.contains('```') || text.contains('~~~') ? codeLines(text.split('\n')) : const <int>{};
  var line = 0, counted = 0;
  for (final tag in _anyTag.allMatches(text)) {
    if (code.isNotEmpty) {
      line += '\n'.allMatches(text.substring(counted, tag.start)).length;
      counted = tag.start;
      if (code.contains(line)) continue;
    }
    final whole = tag.group(0)!;
    if (!whole.startsWith('</')) {
      stack.add(tag);
      continue;
    }
    final kind = whole.substring(2, 6).toLowerCase();
    final at = stack.lastIndexWhere((one) => _kindOf(one) == kind);
    if (at < 0) continue;
    final open = stack[at];
    stack.removeRange(at, stack.length);
    if (text.substring(open.end, tag.start).contains('\n')) {
      return (start: open.start, innerStart: open.end, innerEnd: tag.start, end: tag.end, open: open.group(0)!, close: whole);
    }
  }
  return null;
}

/// Текст, где каждая цветная пара кончается в своей строке. [caret] — курсор: его место в
/// новом тексте возвращается вторым. Пустая строка цвета не получает, но с курсором в ней пара
/// остаётся: человек продолжит писать тем же цветом.
(String, int?) splitColorLines(String text, {int? caret}) {
  if (!text.contains('\n') || !text.contains('</')) return (text, caret);
  while (true) {
    final pair = _broken(text);
    if (pair == null) return (text, caret);
    final out = StringBuffer(text.substring(0, pair.start));
    var moved = caret;
    var at = pair.innerStart;
    for (final (index, line) in text.substring(pair.innerStart, pair.innerEnd).split('\n').indexed) {
      if (index > 0) out.write('\n');
      final lead = index == 0 ? 0 : _lead.firstMatch(line)!.end;
      final here = caret != null && caret >= at && caret <= at + line.length;
      final body = line.substring(lead);
      final wrapped = body.replaceAll(_anyTag, '').trim().isNotEmpty || (here && caret >= at + lead);
      final head = out.length;
      out
        ..write(line.substring(0, lead))
        ..write(wrapped ? '${pair.open}$body${pair.close}' : body);
      if (here) moved = head + caret - at + (wrapped && caret >= at + lead ? pair.open.length : 0);
      at += line.length + 1;
    }
    if (caret != null && caret >= pair.end) moved = out.length + caret - pair.end;
    out.write(text.substring(pair.end));
    text = out.toString();
    caret = moved;
  }
}

/// Без пар вокруг пустоты: цвет выбрали или перенесли на новую строку, а писать не стали.
String withoutEmptyColors(String text) {
  var next = text;
  while (next.contains('></')) {
    final cleaned = next.replaceAll(_emptyPair, '');
    if (cleaned == next) break;
    next = cleaned;
  }
  return next;
}

/// Строка без тегов цвета: что в ней написано на самом деле.
String withoutColorTags(String text) => text.contains('<') ? text.replaceAll(_anyTag, '') : text;

/// Две пары одного цвета встык — одна: строки снова склеили. Возвращает и место курсора.
(String, int) joinColors(String text, int caret) {
  for (final open in _open.allMatches(text)) {
    final close = '</${_kindOf(open)}>';
    if (!text.substring(0, open.start).toLowerCase().endsWith(close)) continue;
    // открывающий тег пары, что кончилась перед этой
    final before = _open.allMatches(text.substring(0, open.start - close.length)).where((one) => _kindOf(one) == _kindOf(open)).lastOrNull;
    if (before == null || before.group(0) != open.group(0)) continue;
    final from = open.start - close.length, size = open.end - from;
    return (text.replaceRange(from, open.end, ''), caret <= from ? caret : (caret >= open.end ? caret - size : from));
  }
  return (text, caret);
}
