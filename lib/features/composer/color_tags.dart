import 'package:flutter/widgets.dart';

import '../../domain/color_lines.dart';

/// Цвет и свой маркер лежат в тексте тегами HTML, как в Obsidian: `<span style="…">слово</span>`.
/// Человек их не видит, поэтому и встать внутрь тега или стереть его кусок не может: курсор
/// перешагивает тег целиком, стирание берёт соседнюю букву.
typedef ColorTag = ({int start, int innerStart, int innerEnd, int end});

final _tags = [
  RegExp(r'<span\s+style\s*=\s*"[^"]*"\s*>(.*?)</span>', caseSensitive: false),
  RegExp(r'<mark(?:\s+style\s*=\s*"[^"]*")?\s*>(.*?)</mark>', caseSensitive: false),
];

List<ColorTag> colorTagsIn(String text) => !text.contains('</')
    ? const []
    : [
        for (final tag in _tags)
          for (final match in tag.allMatches(text))
            () {
              final innerStart = match.start + match.group(0)!.indexOf('>') + 1;
              return (start: match.start, innerStart: innerStart, innerEnd: innerStart + match.group(1)!.length, end: match.end);
            }(),
      ];

/// Сами теги, без слов между ними.
List<(int, int)> _hiddenIn(List<ColorTag> tags) => [
  for (final tag in tags) ...[(tag.start, tag.innerStart), (tag.innerEnd, tag.end)],
];

/// Курсор и края выделения — вне тегов: шаг в тег переносит за него в ту же сторону.
TextEditingValue outOfColorTags(TextEditingValue old, TextEditingValue next) {
  final selection = next.selection;
  if (!selection.isValid || !next.text.contains('</')) return next;
  final hidden = _hiddenIn(colorTagsIn(next.text));
  if (hidden.isEmpty) return next;
  (int, int)? at(int offset) => hidden.where((one) => one.$1 < offset && offset < one.$2).firstOrNull;
  if (selection.isCollapsed) {
    final tag = at(selection.baseOffset);
    if (tag == null) return next;
    final back = old.text == next.text && old.selection.isValid && old.selection.extentOffset > selection.baseOffset;
    return next.copyWith(selection: TextSelection.collapsed(offset: back ? tag.$1 : tag.$2));
  }
  final from = at(selection.start), to = at(selection.end);
  if (from == null && to == null) return next;
  final start = from?.$1 ?? selection.start, end = to?.$2 ?? selection.end;
  final forward = selection.baseOffset <= selection.extentOffset;
  return next.copyWith(selection: TextSelection(baseOffset: forward ? start : end, extentOffset: forward ? end : start));
}

/// Правка поля с цветным текстом: теги не рвутся. Стёрли одну невидимую букву тега — уходит
/// видимая рядом; выделение, задевшее один тег пары, оставляет его, задевшее оба — снимает
/// цвет; от слова ничего не осталось — тегов тоже.
TextEditingValue guardColorTags(TextEditingValue old, TextEditingValue next) {
  if (old.text == next.text || !old.text.contains('</')) return next;
  final tags = colorTagsIn(old.text);
  if (tags.isEmpty) return next;
  final (a, b) = _changed(old, next);
  if (a == b) return next;
  final insert = next.text.substring(a, next.text.length - (old.text.length - b));
  final hidden = _hiddenIn(tags);
  if (!hidden.any((one) => a < one.$2 && b > one.$1)) return insert.isEmpty ? _withoutEmpty(old.text, next) : next;

  // одна буква тега: Backspace берёт видимую слева, Delete — справа
  if (insert.isEmpty && b - a == 1) {
    final forward = old.selection.isValid && old.selection.isCollapsed && old.selection.baseOffset == a;
    var edge = forward ? b : a;
    for (var moved = true; moved;) {
      moved = false;
      for (final (start, end) in hidden) {
        // несколько тегов подряд (цвет внутри маркера) перешагиваются разом
        if (forward ? start <= edge && edge < end : start < edge && edge <= end) {
          edge = forward ? end : start;
          moved = true;
        }
      }
    }
    final text = old.text;
    if (forward) {
      if (edge >= text.length) return old;
      final size = text.substring(edge).characters.first.length;
      return _withoutEmpty(text, TextEditingValue(text: text.replaceRange(edge, edge + size, ''), selection: TextSelection.collapsed(offset: a)));
    }
    if (edge == 0) return old;
    final size = text.substring(0, edge).characters.last.length;
    // стирали из-за закрывающего тега — курсор уже в слове, у его конца
    final closing = tags.any((tag) => tag.innerEnd == edge);
    return _withoutEmpty(text, TextEditingValue(text: text.replaceRange(edge - size, edge, ''), selection: TextSelection.collapsed(offset: closing ? edge - size : b - size)));
  }

  final out = StringBuffer();
  final gone = <(int, int)>[(a, b)], kept = <(int, int)>[];
  for (final tag in tags) {
    final open = a < tag.innerStart && b > tag.start, close = a < tag.end && b > tag.innerEnd;
    if (open && close) {
      gone
        ..add((tag.start, tag.innerStart))
        ..add((tag.innerEnd, tag.end));
    } else if (open) {
      kept.add((tag.start, tag.innerStart));
    } else if (close) {
      kept.add((tag.innerEnd, tag.end));
    }
  }
  bool covers(List<(int, int)> list, int at) => list.any((one) => one.$1 <= at && at < one.$2);
  int? caret;
  for (var at = 0; at <= old.text.length; at++) {
    if (at == a) {
      out.write(insert);
      caret = out.length;
    }
    if (at < old.text.length && (!covers(gone, at) || covers(kept, at))) out.write(old.text[at]);
  }
  return _withoutEmpty(old.text, TextEditingValue(text: out.toString(), selection: TextSelection.collapsed(offset: caret ?? out.length)));
}

final _highlight = RegExp(r'==(?=\S)(.+?)(?<=\S)==');

/// Перенос строки посреди цвета делит его по строкам, а новая строка пишется тем же цветом;
/// склеили строки обратно — цвет снова один. Ставится после [continueLists]: значок нового
/// пункта остаётся снаружи цвета.
TextEditingValue tidyColorLines(TextEditingValue old, TextEditingValue next) {
  if (old.text == next.text || !next.selection.isValid || !next.selection.isCollapsed) return next;
  var text = next.text;
  var caret = next.selection.baseOffset;
  final grown = '\n'.allMatches(text).length - '\n'.allMatches(old.text).length;
  // маркер `==…==` пустым не бывает: порванный переносом он становится тегом, вид у него тот же
  if (grown > 0 && old.selection.isValid) {
    final at = old.selection.start;
    for (final match in _highlight.allMatches(old.text)) {
      final innerEnd = match.end - 2, tail = old.text.length - innerEnd;
      if (at < match.start + 2 || at > innerEnd || old.selection.end > innerEnd || text.length < tail) continue;
      final close = text.length - tail;
      if (!text.startsWith(old.text.substring(0, at)) || !text.substring(close).startsWith('==')) continue;
      if (!text.substring(match.start, close).contains('\n')) continue;
      text = '${text.substring(0, match.start)}<mark>${text.substring(match.start + 2, close)}</mark>${text.substring(close + 2)}';
      caret += '<mark>'.length - 2;
      break;
    }
  }
  final (split, moved) = splitColorLines(text, caret: caret);
  final (joined, place) = grown < 0 ? joinColors(split, moved!) : (split, moved!);
  if (joined == next.text) return next;
  return TextEditingValue(text: joined, selection: TextSelection.collapsed(offset: place));
}

/// Что в старом тексте заменили: [a, b). У повторов букв место спорное — верно то, что у курсора.
(int, int) _changed(TextEditingValue old, TextEditingValue next) {
  final before = old.text, after = next.text;
  final selection = old.selection;
  if (selection.isValid) {
    final spots = [
      if (!selection.isCollapsed) (selection.start, selection.end),
      if (selection.isCollapsed && after.length < before.length) (selection.baseOffset - (before.length - after.length), selection.baseOffset),
      if (selection.isCollapsed && after.length < before.length) (selection.baseOffset, selection.baseOffset + before.length - after.length),
    ];
    for (final (a, b) in spots) {
      final tail = before.length - b;
      if (a < 0 || tail < 0 || after.length < a + tail) continue;
      if (before.substring(0, a) == after.substring(0, a) && before.substring(b) == after.substring(after.length - tail)) return (a, b);
    }
  }
  final short = before.length < after.length ? before.length : after.length;
  var a = 0;
  while (a < short && before[a] == after[a]) {
    a++;
  }
  var tail = 0;
  while (tail < short - a && before[before.length - 1 - tail] == after[after.length - 1 - tail]) {
    tail++;
  }
  return (a, before.length - tail);
}

/// Слово стёрли до конца — пара тегов вокруг пустоты уходит. Пустая пара, которая была и до
/// правки (выбрали цвет и ещё не написали), остаётся.
TextEditingValue _withoutEmpty(String before, TextEditingValue value) {
  final had = colorTagsIn(before).where((tag) => tag.innerStart == tag.innerEnd).length;
  var next = value;
  while (true) {
    final empty = colorTagsIn(next.text).where((tag) => tag.innerStart == tag.innerEnd).toList();
    if (empty.length <= had) return next;
    // уходит та, у которой курсор
    final caret = next.selection.baseOffset;
    empty.sort((x, y) => (x.innerStart - caret).abs().compareTo((y.innerStart - caret).abs()));
    final tag = empty.first;
    final size = tag.end - tag.start;
    next = TextEditingValue(
      text: next.text.replaceRange(tag.start, tag.end, ''),
      selection: TextSelection.collapsed(offset: caret <= tag.start ? caret : (caret >= tag.end ? caret - size : tag.start)),
    );
  }
}
