import 'package:flutter/widgets.dart';

import '../../domain/note_blocks.dart' show MarkupStyle, codeLines, colorWraps, inlineMarkOf, inlineMarks;
import 'markdown_edit.dart' show MarkdownAction;

/// Оформление, в котором стоит курсор: жирный, курсив, зачёркнутый, код, формула, маркер и
/// цвет — от внешнего к внутреннему. По нему кнопки панели светятся и выключаются, а Enter
/// переносит оформление на новую строку.
typedef MarkLayer = ({MarkdownAction? action, String open, String close, int start, int innerStart, int innerEnd, int end});

/// Знаки кнопок панели, которые ставятся с двух сторон.
const inlineWraps = {MarkdownAction.bold: '**', MarkdownAction.italic: '_', MarkdownAction.strike: '~~', MarkdownAction.code: '`', MarkdownAction.math: r'$'};

final _colorOpen = RegExp(r'(?:<span\s+style\s*=\s*"[^"]*"\s*>|<mark(?:\s+style\s*=\s*"[^"]*")?\s*>)$', caseSensitive: false);
final _colorClose = RegExp(r'^</(?:span|mark)>', caseSensitive: false);

MarkdownAction _actionOf(MarkupStyle style, bool math) => switch (style) {
  MarkupStyle.bold => MarkdownAction.bold,
  MarkupStyle.italic => MarkdownAction.italic,
  MarkupStyle.strike => MarkdownAction.strike,
  _ => math ? MarkdownAction.math : MarkdownAction.code,
};

(int, int) _lineAt(String text, int offset) {
  final start = offset <= 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  final end = text.indexOf('\n', offset);
  return (start, end < 0 ? text.length : end);
}

/// Пустые пары вокруг курсора, как их ставят кнопки до первой буквы: `~~_**|**_~~`. От
/// внешней к внутренней; пусто — курсор не между парой знаков.
List<MarkLayer> emptyMarksAt(String text, int caret) {
  if (caret < 0 || caret > text.length) return const [];
  final (from, to) = _lineAt(text, caret);
  final layers = <MarkLayer>[];
  var left = caret, right = caret;
  void add(MarkdownAction? action, String open, String close) {
    layers.insert(0, (action: action, open: open, close: close, start: left - open.length, innerStart: left, innerEnd: right, end: right + close.length));
    left -= open.length;
    right += close.length;
  }

  while (true) {
    final before = text.substring(from, left), after = text.substring(right, to);
    if (_colorOpen.firstMatch(before) case final open?) {
      final close = _colorClose.firstMatch(after);
      if (close == null) break;
      add(null, open.group(0)!, close.group(0)!);
      continue;
    }
    if (before.endsWith('==') && after.startsWith('==')) {
      add(null, '==', '==');
      continue;
    }
    final found = inlineWraps.entries.where((one) => before.endsWith(one.value) && after.startsWith(one.value)).firstOrNull;
    if (found == null) break;
    // «____» — место для подписи, а не пустой курсив
    if (found.key == MarkdownAction.italic && (before.endsWith('__') || after.startsWith('__'))) break;
    add(found.key, found.value, found.value);
  }
  // одни цвета без знаков — дело color_tags: выбранный цвет ждёт слова
  return layers.any((layer) => layer.action != null || layer.open == '==') ? layers : const [];
}

/// Всё оформление, внутри которого лежит кусок от [from] до [to] (курсор — оба равны).
List<MarkLayer> marksAround(String text, int from, int to) {
  final (lineStart, lineEnd) = _lineAt(text, from);
  if (to > lineEnd) return const [];
  final empty = from == to ? emptyMarksAt(text, from) : const <MarkLayer>[];
  // пустые пары у курсора разбираются отдельно: выражения разметки пустого не понимают
  final low = empty.isEmpty ? from : empty.first.start, high = empty.isEmpty ? to : empty.first.end;
  final layers = <MarkLayer>[];
  void descend(int start, int end) {
    final part = text.substring(start, end);
    for (final match in colorWraps.allMatches(part)) {
      final whole = match.group(0)!;
      final inner = match.group(2) ?? match.group(4) ?? match.group(5)!;
      final open = match.group(5) != null ? '==' : whole.substring(0, whole.indexOf('>') + 1);
      final innerStart = start + match.start + open.length, innerEnd = innerStart + inner.length;
      if (low < innerStart || high > innerEnd) continue;
      layers.add((action: null, open: open, close: whole.substring(open.length + inner.length), start: start + match.start, innerStart: innerStart, innerEnd: innerEnd, end: start + match.end));
      return descend(innerStart, innerEnd);
    }
    for (final match in inlineMarks.allMatches(part)) {
      final kind = inlineMarkOf(match);
      final innerStart = start + match.start + kind.width, innerEnd = start + match.end - kind.width;
      if (low < innerStart || high > innerEnd) continue;
      layers.add((
        action: _actionOf(kind.style, kind.math),
        open: text.substring(start + match.start, innerStart),
        close: text.substring(innerEnd, start + match.end),
        start: start + match.start,
        innerStart: innerStart,
        innerEnd: innerEnd,
        end: start + match.end,
      ));
      if (kind.nests) descend(innerStart, innerEnd);
      return;
    }
  }

  descend(lineStart, lineEnd);
  return [...layers, ...empty];
}

/// Какие кнопки панели сейчас включены.
Set<MarkdownAction> activeMarks(TextEditingValue value) {
  final selection = value.selection;
  if (!selection.isValid) return const {};
  final wrapped = _wrapAtEdges(value.text, selection);
  return {
    for (final layer in marksAround(value.text, selection.start, selection.end)) ?layer.action,
    ?wrapped,
  };
}

// выделено вместе со знаками, как остаётся после нажатия кнопки: «**слово**»
MarkdownAction? _wrapAtEdges(String text, TextSelection selection) {
  if (selection.isCollapsed) return null;
  final part = text.substring(selection.start, selection.end);
  final match = inlineMarks.firstMatch(part);
  if (match == null || match.start != 0 || match.end != part.length) return null;
  final kind = inlineMarkOf(match);
  return _actionOf(kind.style, kind.math);
}

/// Снять оформление [action] с того места, где стоит курсор или выделение; null — его там нет.
TextEditingValue? withoutMark(TextEditingValue value, MarkdownAction action) {
  final text = value.text;
  final selection = value.selection;
  final around = marksAround(text, selection.start, selection.end).where((layer) => layer.action == action).lastOrNull;
  if (around != null) {
    final inner = text.substring(around.innerStart, around.innerEnd);
    int moved(int offset) => offset - around.open.length;
    return TextEditingValue(
      text: text.replaceRange(around.start, around.end, inner),
      selection: TextSelection(baseOffset: moved(selection.baseOffset), extentOffset: moved(selection.extentOffset)),
    );
  }
  if (_wrapAtEdges(text, selection) == action) {
    final width = inlineWraps[action]!.length;
    final inner = text.substring(selection.start + width, selection.end - width);
    return TextEditingValue(
      text: text.replaceRange(selection.start, selection.end, inner),
      selection: TextSelection(baseOffset: selection.start, extentOffset: selection.start + inner.length),
    );
  }
  return null;
}

/// Текст без пустых пар у курсора: оформление включили, а писать не стали.
TextEditingValue withoutEmptyMarks(TextEditingValue value) {
  if (!value.selection.isValid || !value.selection.isCollapsed) return value;
  final empty = emptyMarksAt(value.text, value.selection.baseOffset);
  if (empty.isEmpty) return value;
  return TextEditingValue(text: value.text.replaceRange(empty.first.start, empty.first.end, ''), selection: TextSelection.collapsed(offset: empty.first.start));
}

/// Правка у оформления. Backspace в пустой паре снимает её целиком, а не половину. Enter
/// закрывает оформление в конце строки и открывает на следующей — пара знаков через перенос не
/// читается. Стоит после продолжения списков: значок нового пункта остаётся снаружи.
TextEditingValue keepMarks(TextEditingValue old, TextEditingValue next) {
  if (!old.selection.isValid || !old.selection.isCollapsed || !next.selection.isCollapsed) return next;
  final caret = old.selection.baseOffset;
  final text = old.text;
  if (next.text.length == text.length - 1 && next.selection.baseOffset == caret - 1 && text.replaceRange(caret - 1, caret, '') == next.text) {
    final cleaned = withoutEmptyMarks(old);
    return cleaned.text == text ? _joined(text, next) ?? next : cleaned;
  }
  if (_joined(text, next) case final joined?) return joined;
  final tail = text.length - caret;
  if (next.text.length <= text.length || !next.text.startsWith(text.substring(0, caret)) || !next.text.endsWith(text.substring(caret))) return next;
  final typed = next.text.substring(caret, next.text.length - tail);
  if (!typed.startsWith('\n') || typed.indexOf('\n', 1) >= 0) return next;
  // в блоке кода знаки — текст кода
  if (text.contains('```') || text.contains('~~~')) {
    if (codeLines(text.split('\n')).contains('\n'.allMatches(text.substring(0, caret)).length)) return next;
  }
  // формула и код на новую строку не продолжаются: это другой кусок
  final layers = marksAround(text, caret, caret);
  if (layers.isEmpty || layers.any((layer) => layer.action == MarkdownAction.math)) return next;
  final outer = layers.first, inner = layers.last;
  final open = [for (final layer in layers) layer.open].join();
  // перед курсором одни знаки: на прежней строке оформлять нечего, оно целиком уходит вниз
  if (text.substring(outer.start, caret) == open) {
    return TextEditingValue(
      text: '${text.substring(0, outer.start)}$typed$open${text.substring(caret)}',
      selection: TextSelection.collapsed(offset: caret + typed.length),
    );
  }
  final close = [for (final layer in layers.reversed) layer.close].join();
  final rest = text.substring(caret);
  if (inner.action == MarkdownAction.code && caret == inner.innerEnd) {
    return TextEditingValue(text: '${text.substring(0, inner.end)}$typed${text.substring(inner.end)}', selection: TextSelection.collapsed(offset: inner.end + typed.length));
  }
  // пустой маркер `====` не читается: на новой строке он тегом, вид тот же
  final bare = caret == inner.innerEnd && layers.any((layer) => layer.open == '==');
  final head = '${text.substring(0, caret)}$close$typed${bare ? open.replaceFirst('==', '<mark>') : open}';
  return TextEditingValue(text: '$head${bare ? _closeMark(rest, layers) : rest}', selection: TextSelection.collapsed(offset: head.length));
}

// строки склеили: «**при**» и «**вет**» — снова одно слово, без знаков посередине
TextEditingValue? _joined(String old, TextEditingValue next) {
  final caret = next.selection.baseOffset;
  if (old.length != next.text.length + 1 || caret < 0 || old[caret] != '\n' || old.replaceRange(caret, caret + 1, '') != next.text) return null;
  var left = caret, right = caret;
  while (true) {
    final wrap = inlineWraps.entries.where((one) => one.key != MarkdownAction.math && next.text.substring(0, left).endsWith(one.value) && next.text.startsWith(one.value, right)).firstOrNull?.value;
    if (wrap == null) break;
    left -= wrap.length;
    right += wrap.length;
  }
  if (left == caret) return null;
  return TextEditingValue(text: next.text.replaceRange(left, right, ''), selection: TextSelection.collapsed(offset: left));
}

String _closeMark(String rest, List<MarkLayer> layers) {
  var at = 0;
  for (final layer in layers.reversed) {
    if (layer.open == '==') return '${rest.substring(0, at)}</mark>${rest.substring(at + 2)}';
    at += layer.close.length;
  }
  return rest;
}
