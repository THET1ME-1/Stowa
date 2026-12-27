import 'package:flutter/widgets.dart';

import '../../domain/color_lines.dart' show withoutColorTags;
import '../../domain/list_numbers.dart' show renumberLists;
import '../../domain/note_blocks.dart' show TableAlign, alignNamed, alignedLine, embedLine;
import 'inline_marks.dart' show inlineWraps, withoutMark;
import 'math_edit.dart' show mathTabOut;

final _listLead = RegExp(r'^(\s*)([-*•] \[[ xX]\] |[-*•] |(\d{1,3})([.)]) )');

/// Enter в конце пункта, галочки или номера начинает следующий такой же; Enter на
/// пустом пункте снимает значок и выходит из списка. Срабатывает только на один
/// набранный перенос, вставку текста не трогает. Стоит в каждом поле с разметкой:
/// в заметке и в строке главной (свёрнутой и на весь экран).
///
/// Следом номера списка, которого коснулась правка строк, встают подряд ([renumberLists]):
/// удалили пункт — 1, 2, 3 вместо 1, 3; новый пункт посреди списка сдвигает номера ниже.
TextEditingValue continueLists(TextEditingValue old, TextEditingValue next) => renumberLists(old, _continueLists(old, next));

TextEditingValue _continueLists(TextEditingValue old, TextEditingValue next) {
  final caret = next.selection.baseOffset;
  final typedNewline = next.text.length == old.text.length + 1 && caret > 0 && next.selection.isCollapsed && next.text[caret - 1] == '\n';
  if (!typedNewline) return next;
  final lineStart = next.text.lastIndexOf('\n', caret - 2) + 1;
  final line = next.text.substring(lineStart, caret - 1);
  final lead = _listLead.firstMatch(line);
  if (lead == null) return next;
  // пустой пункт: значок уходит вместе с переносом
  if (withoutColorTags(line).trim() == lead.group(0)!.trim()) {
    // цвет, выбранный для этой строки, остаётся: тег без значка пункта
    final color = line.substring(lead.end);
    final text = next.text.replaceRange(lineStart, caret, color.trim());
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: lineStart + color.trim().length));
  }
  final number = lead.group(3);
  // следующая галочка всегда пустая: сделанной она станет сама
  final prefix = '${lead.group(1)}${number != null ? '${int.parse(number) + 1}${lead.group(4)} ' : lead.group(2)!.replaceFirst(RegExp('[xX]'), ' ')}';
  final text = next.text.replaceRange(caret, caret, prefix);
  return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: caret + prefix.length));
}

/// [math] — обернуть в `$…$`, [mathNext] — к следующему полю формулы.
enum MarkdownAction { heading, bold, italic, strike, bullets, checklist, quote, code, link, math, mathNext }

const _lineActions = {MarkdownAction.heading: LineFormat.h1, MarkdownAction.bullets: LineFormat.bullets, MarkdownAction.checklist: LineFormat.checklist, MarkdownAction.quote: LineFormat.quote};

/// Значок строки: обычный текст, заголовки 1–6, списки, цитата.
enum LineFormat { paragraph, h1, h2, h3, h4, h5, h6, bullets, numbered, checklist, quote }

// значок в начале строки после отступа: заголовок, галочка, пункт, номер, цитата
final _lineLead = RegExp(r'^(\s*)(#{1,6} |[-*+] \[[ xX]\] |[-*+•] |\d{1,3}[.)] |> ?)');

LineFormat _formatOf(String line) {
  // выровненная строка: <p align> — абзац, <hN align> — заголовок
  if (alignedLine.firstMatch(line.trim()) case final aligned?) {
    final tag = aligned.group(1)!.toLowerCase();
    return tag == 'p' ? LineFormat.paragraph : LineFormat.values[LineFormat.h1.index + int.parse(tag.substring(1)) - 1];
  }
  final lead = _lineLead.firstMatch(line)?.group(2);
  if (lead == null) return LineFormat.paragraph;
  if (lead.startsWith('#')) return LineFormat.values[LineFormat.h1.index + lead.trim().length - 1];
  if (lead.contains('[')) return LineFormat.checklist;
  if (lead.startsWith('>')) return LineFormat.quote;
  if (RegExp(r'^\d').hasMatch(lead)) return LineFormat.numbered;
  return LineFormat.bullets;
}

/// Значок строки, в которой стоит [offset].
LineFormat lineFormatAt(String text, int offset) {
  final start = offset <= 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  final end = text.indexOf('\n', start);
  return _formatOf(text.substring(start, end < 0 ? text.length : end));
}

String _leadOf(LineFormat format, int number) => switch (format) {
  LineFormat.paragraph => '',
  LineFormat.bullets => '- ',
  LineFormat.numbered => '$number. ',
  LineFormat.checklist => '- [ ] ',
  LineFormat.quote => '> ',
  _ => '${'#' * (format.index - LineFormat.h1.index + 1)} ',
};

/// Значок строки на каждую строку, которую задевает выделение (без выделения — строку с
/// курсором): прежний значок заменяется, у всех уже такой — снимается. Пустые строки и
/// картинки `![[…]]` пропускаются, номера идут 1., 2., 3. по порядку.
TextEditingValue applyLineFormat(TextEditingValue value, LineFormat format) => _mapLines(value, (lines) {
  final drop = format != LineFormat.paragraph && lines.isNotEmpty && lines.every((line) => _formatOf(line) == format);
  final target = drop ? LineFormat.paragraph : format;
  var number = 0;
  return [
    for (final line in lines)
      // выровненная строка: заголовок и абзац сохраняют выравнивание, список и цитата — нет
      if (alignedLine.firstMatch(line.trim()) case final aligned?)
        switch (target) {
          LineFormat.paragraph => '<p align="${aligned.group(2)}">${aligned.group(3)}</p>',
          LineFormat.bullets || LineFormat.numbered || LineFormat.checklist || LineFormat.quote => '${_leadOf(target, ++number)}${aligned.group(3)}',
          _ => '<h${target.index - LineFormat.h1.index + 1} align="${aligned.group(2)}">${aligned.group(3)}</h${target.index - LineFormat.h1.index + 1}>',
        }
      else
        () {
          final lead = _lineLead.firstMatch(line);
          final indent = lead?.group(1) ?? RegExp(r'^\s*').firstMatch(line)!.group(0)!;
          final rest = line.substring(lead?.group(0)?.length ?? indent.length);
          return '$indent${_leadOf(target, ++number)}$rest';
        }(),
  ];
});

/// Выравнивание абзаца или заголовка на каждую строку выделения: `<p align="center">…</p>`,
/// `<h2 align="right">…</h2>`; влево — обёртка снимается (`## …`). Пункты списка, галочки и
/// цитаты не выравниваются — Obsidian их так не покажет.
TextEditingValue applyAlign(TextEditingValue value, TableAlign align) => _mapLines(value, (lines) => [
  for (final line in lines)
    () {
      final String tag;
      final String inner;
      if (alignedLine.firstMatch(line.trim()) case final aligned?) {
        (tag, inner) = (aligned.group(1)!.toLowerCase(), aligned.group(3)!);
      } else if (RegExp(r'^(#{1,6}) (.+)$').firstMatch(line.trim()) case final heading?) {
        (tag, inner) = ('h${heading.group(1)!.length}', heading.group(2)!);
      } else if (_lineLead.hasMatch(line)) {
        return line;
      } else {
        (tag, inner) = ('p', line.trim());
      }
      if (align == TableAlign.left) return tag == 'p' ? inner : '${'#' * int.parse(tag.substring(1))} $inner';
      return '<$tag align="${align.name}">$inner</$tag>';
    }(),
]);

/// Какое выравнивание у строки, в которой стоит [offset].
TableAlign alignAt(String text, int offset) {
  final start = offset <= 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  final end = text.indexOf('\n', start);
  final aligned = alignedLine.firstMatch(text.substring(start, end < 0 ? text.length : end).trim());
  return aligned == null ? TableAlign.left : alignNamed(aligned.group(2)!);
}

/// Строки, которые задевает выделение (без выделения — строка с курсором), через [change]:
/// пустые и картинки `![[…]]` ему не даются и остаются как были.
TextEditingValue _mapLines(TextEditingValue value, List<String> Function(List<String> lines) change) {
  final text = value.text;
  final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: text.length);
  final from = selection.start == 0 ? 0 : text.lastIndexOf('\n', selection.start - 1) + 1;
  // выделение, кончившееся в начале строки, её не задевает
  final last = selection.end > selection.start && text[selection.end - 1] == '\n' ? selection.end - 1 : selection.end;
  final cut = text.indexOf('\n', last);
  final to = cut < 0 ? text.length : cut;
  final lines = text.substring(from, to).split('\n');
  bool counts(String line) => line.trim().isNotEmpty && !embedLine.hasMatch(line);
  final changed = change([for (final line in lines) if (counts(line)) line]).iterator;
  final block = [for (final line in lines) counts(line) && changed.moveNext() ? changed.current : line].join('\n');
  final next = text.replaceRange(from, to, block);
  if (selection.isCollapsed) {
    // курсор остаётся у того же слова: сдвигается на разницу значка, не левее начала текста строки
    final shift = block.length - (to - from);
    final caret = (selection.baseOffset + shift).clamp(from, from + block.length);
    return TextEditingValue(text: next, selection: TextSelection.collapsed(offset: caret));
  }
  return TextEditingValue(text: next, selection: TextSelection(baseOffset: from, extentOffset: from + block.length));
}

/// Кнопка панели разметки: знак строки встаёт в её начало, знак слова оборачивает выделение.
/// Оформление уже включено — кнопка его снимает.
TextEditingValue applyMarkdown(TextEditingValue value, MarkdownAction action) {
  final text = value.text;
  final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: text.length);
  if (action == MarkdownAction.mathNext) return mathTabOut(value);
  // «Связь»: [[выделенное]], курсор перед «]]» — выделенное слово сразу ищется в подсказке
  if (action == MarkdownAction.link) {
    final selected = text.substring(selection.start, selection.end);
    return TextEditingValue(
      text: text.replaceRange(selection.start, selection.end, '[[$selected]]'),
      selection: TextSelection.collapsed(offset: selection.start + 2 + selected.length),
    );
  }
  if (_lineActions[action] case final format?) return applyLineFormat(value, format);
  final wrap = inlineWraps[action]!;
  final start = selection.start;
  final end = selection.end;
  final marked = value.copyWith(selection: selection);
  if (text.substring(start, end).contains('\n')) return _wrapLines(marked, action);
  if (withoutMark(marked, action) case final plain?) return plain;
  final next = text.substring(0, start) + wrap + text.substring(start, end) + wrap + text.substring(end);
  return TextEditingValue(
    text: next,
    selection: start == end ? TextSelection.collapsed(offset: start + wrap.length) : TextSelection(baseOffset: start, extentOffset: end + wrap.length * 2),
  );
}

/// Картинки на место курсора: каждая своей строкой `![[имя]]`, выделенное заменяется.
/// Курсор встаёт в начало строки после них — писать дальше можно сразу.
TextEditingValue insertImageLines(TextEditingValue value, List<String> names) {
  final text = value.text;
  final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: text.length);
  final before = text.substring(0, selection.start);
  final after = text.substring(selection.end);
  final lead = before.isEmpty || before.endsWith('\n') ? '' : '\n';
  final block = [for (final name in names) '![[$name]]'].join('\n');
  final tail = after.startsWith('\n') ? after : '\n$after';
  return TextEditingValue(
    text: '$before$lead$block$tail',
    selection: TextSelection.collapsed(offset: before.length + lead.length + block.length + 1),
  );
}

/// Имя вставленного фото: дата и время съёмки в заметку, как у камеры. [taken] — имена
/// вложений заметки в нижнем регистре: второе фото в ту же секунду получает «-2».
String photoFileName(DateTime at, String extension, Set<String> taken) {
  String two(int value) => value.toString().padLeft(2, '0');
  final stem = 'IMG-${at.year}${two(at.month)}${two(at.day)}-${two(at.hour)}${two(at.minute)}${two(at.second)}';
  var name = '$stem.$extension';
  for (var number = 2; taken.contains(name.toLowerCase()); number++) {
    name = '$stem-$number.$extension';
  }
  return name;
}

/// Оформление на несколько выделенных строк: знаки у каждой свои, значок списка снаружи — через
/// перенос пара знаков не читается. Уже у всех — снимается.
TextEditingValue _wrapLines(TextEditingValue value, MarkdownAction action) {
  final text = value.text;
  final (start, end) = (value.selection.start, value.selection.end);
  final wrap = inlineWraps[action]!;
  final lines = [
    for (final (index, line) in text.substring(start, end).split('\n').indexed)
      () {
        final lead = index > 0 || start == 0 || text[start - 1] == '\n' ? (_lineLead.firstMatch(line)?.end ?? 0) : 0;
        return (lead: line.substring(0, lead), body: line.substring(lead), skip: line.substring(lead).trim().isEmpty || embedLine.hasMatch(line));
      }(),
  ];
  TextEditingValue? plain(String body) => withoutMark(TextEditingValue(text: body, selection: TextSelection(baseOffset: 0, extentOffset: body.length)), action);
  final drop = lines.every((line) => line.skip || plain(line.body) != null);
  final block = [for (final line in lines) line.skip ? '${line.lead}${line.body}' : '${line.lead}${drop ? plain(line.body)!.text : '$wrap${line.body}$wrap'}'].join('\n');
  return TextEditingValue(text: text.replaceRange(start, end, block), selection: TextSelection(baseOffset: start, extentOffset: start + block.length));
}

// ———————————————— цвет текста и маркер (теги, которые показывает и Obsidian)

String _hex(Color color) => '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Обёртка цвета или маркера в тексте: где она, где текст внутри и как обернуть так же другой текст.
typedef _Wrapper = ({int start, int end, int innerStart, int innerEnd, String Function(String inner) again});

final _spanTag = RegExp(r'<span\s+style\s*=\s*"[^"]*"\s*>(.*?)</span>', caseSensitive: false);
final _markTag = RegExp(r'<mark(?:\s+style\s*=\s*"[^"]*")?\s*>(.*?)</mark>|==(?=\S)(.+?)(?<=\S)==', caseSensitive: false);

_Wrapper _wrapperOf(RegExpMatch match) {
  final whole = match.group(0)!;
  if (whole.startsWith('==')) {
    return (start: match.start, end: match.end, innerStart: match.start + 2, innerEnd: match.end - 2, again: (inner) => '==$inner==');
  }
  final open = whole.substring(0, whole.indexOf('>') + 1);
  final close = whole.substring(whole.lastIndexOf('</'));
  return (start: match.start, end: match.end, innerStart: match.start + open.length, innerEnd: match.end - close.length, again: (inner) => '$open$inner$close');
}

// сколько знаков у обёртки до текста внутри
int _openLength(String Function(String inner) wrap) => wrap('\u0000').indexOf('\u0000');

/// Обёртка [wrap] вокруг выделения (null — снять). Выделение внутри такой же обёртки делит её:
/// до и после остаются в прежней, вложенных тегов нет. Обёртки внутри выделения снимаются.
TextEditingValue _rewrap(TextEditingValue value, RegExp tag, String Function(String inner)? wrap) {
  final text = value.text;
  final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: text.length);
  final (start, end) = (selection.start, selection.end);
  final around = tag.allMatches(text).map(_wrapperOf).where((one) => one.innerStart <= start && end <= one.innerEnd).firstOrNull;
  if (around != null) {
    final inner = text.substring(around.innerStart, around.innerEnd);
    // курсор без выделения или выделено всё внутри — меняется вся обёртка
    final whole = start == end || (start == around.innerStart && end == around.innerEnd);
    final (from, to) = whole ? (0, inner.length) : (start - around.innerStart, end - around.innerStart);
    final before = inner.substring(0, from), middle = inner.substring(from, to), after = inner.substring(to);
    final head = before.isEmpty ? '' : around.again(before);
    final next = text.replaceRange(around.start, around.end, '$head${wrap == null ? middle : wrap(middle)}${after.isEmpty ? '' : around.again(after)}');
    final shown = around.start + head.length + (wrap == null ? 0 : _openLength(wrap));
    if (start == end) return TextEditingValue(text: next, selection: TextSelection.collapsed(offset: shown + start - around.innerStart));
    return TextEditingValue(text: next, selection: TextSelection(baseOffset: shown, extentOffset: shown + middle.length));
  }
  // внутри выделения обёртки снимаются: цвет ложится один на всё
  var middle = text.substring(start, end);
  for (final inside in tag.allMatches(middle).map(_wrapperOf).toList().reversed) {
    middle = middle.replaceRange(inside.start, inside.end, middle.substring(inside.innerStart, inside.innerEnd));
  }
  // выделено несколько строк: у каждой свой цвет, значки списков снаружи — пара тегов через
  // перенос не читается нигде
  if (wrap != null && middle.contains('\n')) {
    final block = [
      for (final (index, line) in middle.split('\n').indexed)
        () {
          final lead = index > 0 || start == 0 || text[start - 1] == '\n' ? (_lineLead.firstMatch(line)?.end ?? 0) : 0;
          final body = line.substring(lead);
          return body.trim().isEmpty || embedLine.hasMatch(line) ? line : '${line.substring(0, lead)}${wrap(body)}';
        }(),
    ].join('\n');
    return TextEditingValue(text: text.replaceRange(start, end, block), selection: TextSelection(baseOffset: start, extentOffset: start + block.length));
  }
  final shown = start + (wrap == null ? 0 : _openLength(wrap));
  return TextEditingValue(
    text: text.replaceRange(start, end, wrap == null ? middle : wrap(middle)),
    selection: start == end ? TextSelection.collapsed(offset: shown) : TextSelection(baseOffset: shown, extentOffset: shown + middle.length),
  );
}

/// Цвет текста выделенному: `<span style="color:#RRGGBB">…</span>`; null — снять цвет.
TextEditingValue applyTextColor(TextEditingValue value, Color? color) =>
    _rewrap(value, _spanTag, color == null ? null : (inner) => '<span style="color:${_hex(color)}">$inner</span>');

/// Маркер выделенному: без цвета — `==…==`, с цветом — `<mark style="background:#RRGGBB">…</mark>`;
/// [remove] — снять маркер.
TextEditingValue applyMark(TextEditingValue value, Color? color, {bool remove = false}) => _rewrap(
  value,
  _markTag,
  remove ? null : (color == null ? (inner) => '==$inner==' : (inner) => '<mark style="background:${_hex(color)}">$inner</mark>'),
);
