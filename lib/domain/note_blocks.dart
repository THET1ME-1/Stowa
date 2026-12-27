import 'dart:math' show min;

import 'chart.dart';
import 'color_lines.dart' show splitColorLines;
import 'item_kind.dart';
import 'item_title.dart';
import 'note_links.dart' show noteLinkScheme, wikiLink;

/// Кусок текста заметки, как его рисует страница вещи.
sealed class NoteBlock {
  const NoteBlock();
}

/// Строки подряд без пустой между ними: перенос внутри сохраняется.
class ParagraphBlock extends NoteBlock {
  const ParagraphBlock(this.text, {this.align = TableAlign.left});
  final String text;

  /// `<p align="center">…</p>` — по центру; обычный абзац — слева.
  final TableAlign align;
}

class HeadingBlock extends NoteBlock {
  const HeadingBlock(this.level, this.text, {this.align = TableAlign.left});
  final int level;
  final String text;

  /// `<h2 align="right">…</h2>` — справа; `## …` — слева.
  final TableAlign align;
}

class BulletBlock extends NoteBlock {
  const BulletBlock(this.text);
  final String text;
}

class NumberedBlock extends NoteBlock {
  const NumberedBlock(this.number, this.text);
  final int number;
  final String text;
}

/// Галочка помнит номер строки в тексте: касание переключает именно её.
class CheckBlock extends NoteBlock {
  const CheckBlock({required this.text, required this.done, required this.line});
  final String text;
  final bool done;
  final int line;
}

class QuoteBlock extends NoteBlock {
  const QuoteBlock(this.text);
  final String text;
}

/// Выравнивание столбца таблицы по строке разделителя: `:---` влево, `:---:` по центру, `---:` вправо.
enum TableAlign { left, center, right }

/// Таблица Markdown, как в Obsidian: шапка, строка разделителя `|---|`, строки. Ячейки —
/// текст со строчной разметкой; короткая строка дополнена пустыми ячейками до шапки.
class TableBlock extends NoteBlock {
  const TableBlock({required this.header, required this.aligns, required this.rows});
  final List<String> header;
  final List<TableAlign> aligns;
  final List<List<String>> rows;
}

/// Строка разделителя таблицы: `|---|:---:|--:|`, крайние черты необязательны.
final tableDivider = RegExp(r'^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$');

/// Ячейки строки таблицы: крайние черты снимаются, `\|` — знак внутри ячейки.
List<String> tableCells(String line) {
  var text = line.trim();
  if (text.startsWith('|')) text = text.substring(1);
  if (text.endsWith('|') && !text.endsWith(r'\|')) text = text.substring(0, text.length - 1);
  final cells = <String>[];
  final cell = StringBuffer();
  for (var index = 0; index < text.length; index++) {
    if (text[index] == r'\' && index + 1 < text.length && text[index + 1] == '|') {
      cell.write('|');
      index++;
    } else if (text[index] == '|') {
      cells.add(cell.toString().trim());
      cell.clear();
    } else {
      cell.write(text[index]);
    }
  }
  cells.add(cell.toString().trim());
  return cells;
}

/// Таблица, начатая шапкой в строке [index]: шапка с чертой и строка разделителя под ней.
({TableBlock table, int end})? _tableAt(List<String> lines, int index) {
  if (index + 1 >= lines.length || !lines[index].contains('|') || !tableDivider.hasMatch(lines[index + 1])) return null;
  final header = tableCells(lines[index]);
  final divider = tableCells(lines[index + 1]);
  if (divider.length != header.length) return null;
  final aligns = [
    for (final mark in divider)
      mark.startsWith(':') && mark.endsWith(':')
          ? TableAlign.center
          : mark.endsWith(':')
          ? TableAlign.right
          : TableAlign.left,
  ];
  final rows = <List<String>>[];
  var end = index + 1;
  // строки таблицы — подряд идущие строки с чертой; строка без неё — уже текст после таблицы
  while (end + 1 < lines.length && lines[end + 1].contains('|')) {
    final cells = tableCells(lines[end + 1]);
    rows.add([for (var column = 0; column < header.length; column++) column < cells.length ? cells[column] : '']);
    end++;
  }
  return (table: TableBlock(header: header, aligns: aligns, rows: rows), end: end);
}

/// Вид выноски Obsidian: свой цвет и значок. Синонимы сводятся к виду, как в Obsidian.
enum CalloutKind { note, abstract, info, todo, tip, success, question, warning, failure, danger, bug, example, quote }

const _calloutKinds = {
  'note': CalloutKind.note,
  'abstract': CalloutKind.abstract,
  'summary': CalloutKind.abstract,
  'tldr': CalloutKind.abstract,
  'info': CalloutKind.info,
  'todo': CalloutKind.todo,
  'tip': CalloutKind.tip,
  'hint': CalloutKind.tip,
  'important': CalloutKind.tip,
  'success': CalloutKind.success,
  'check': CalloutKind.success,
  'done': CalloutKind.success,
  'question': CalloutKind.question,
  'help': CalloutKind.question,
  'faq': CalloutKind.question,
  'warning': CalloutKind.warning,
  'caution': CalloutKind.warning,
  'attention': CalloutKind.warning,
  'failure': CalloutKind.failure,
  'fail': CalloutKind.failure,
  'missing': CalloutKind.failure,
  'danger': CalloutKind.danger,
  'error': CalloutKind.danger,
  'bug': CalloutKind.bug,
  'example': CalloutKind.example,
  'quote': CalloutKind.quote,
  'cite': CalloutKind.quote,
};

/// Выноска Obsidian: строка `> [!вид]± Заголовок`, под ней строки `> …`. Внутри — обычный
/// текст заметки своими блоками, в том числе другая выноска.
class CalloutBlock extends NoteBlock {
  const CalloutBlock({required this.type, required this.title, required this.fold, required this.blocks});

  /// Вид, как написан: `abstract`, `FAQ`, свой.
  final String type;

  /// Свой заголовок; null — заголовка нет, на экране имя вида.
  final String? title;

  /// `-` — свёрнута, `+` — раскрыта и сворачивается, null — не сворачивается.
  final String? fold;
  final List<NoteBlock> blocks;

  /// Неизвестный вид рисуется как заметка, с его именем.
  CalloutKind get kind => _calloutKinds[type.toLowerCase()] ?? CalloutKind.note;

  String get shownTitle => title ?? calloutTypeTitle(type);
}

/// Заголовок выноски без своего: имя вида с заглавной, как в Obsidian («Faq», «Рецепт»).
String calloutTypeTitle(String type) => type.isEmpty ? type : '${type[0].toUpperCase()}${type.substring(1).toLowerCase()}';

/// Первая строка выноски: вид, знак сворачивания, заголовок.
final calloutHead = RegExp(r'^>\s?\[!([^\]\s]+)\]([+-]?)\s*(.*)$');
final _quoteSign = RegExp(r'^> ?');
final _calloutMark = RegExp(r'^\[!([^\]\s]+)\][+-]?\s*');

/// Картинка между абзацами: строка `![[имя]]`, как пишет Obsidian. [name] — короткое
/// имя файла вложения или путь от корня хранилища; [width] и [height] — размер из `|300` или
/// `|300x200`, как у Obsidian (иначе null).
class ImageBlock extends NoteBlock {
  const ImageBlock(this.name, {this.width, this.height});
  final String name;
  final int? width;
  final int? height;
}

final _imageSize = RegExp(r'^\|\s*(\d+)(?:\s*x\s*(\d+))?\s*$');

/// Блок кода между ``` или ~~~: строки внутри как есть, без разметки. [language] — слово
/// после открывающих кавычек («python», «dataviewjs»), без него — null.
class CodeBlock extends NoteBlock {
  const CodeBlock({required this.code, this.language});
  final String code;
  final String? language;
}

/// График по записям из заметок: блок Mermaid со строкой `%% stowa: {…}`. [index] — какой
/// он по счёту в тексте: настройка меняется у него одного.
class ChartBlock extends NoteBlock {
  const ChartBlock({required this.spec, required this.index});
  final ChartSpec spec;
  final int index;
}

/// Блок HTML, как в Obsidian: строка начинается с блочного тега (`<div>`, `<table>`, `<h1>`,
/// `<center>`…) и блок идёт до пустой строки. Показывает его движок браузера системы со
/// сниппетами CSS хранилища; [source] — как написано.
class HtmlBlock extends NoteBlock {
  const HtmlBlock(this.source);
  final String source;
}

// блочные теги HTML (правило CommonMark о блоках HTML): с такого тега в начале строки начинается блок
final _htmlBlockStart = RegExp(
  r'^ {0,3}</?(?:address|article|aside|blockquote|center|details|dialog|div|dl|dt|dd|fieldset|figcaption|figure|footer|form|h[1-6]|header|hr|li|main|nav|ol|p|section|summary|table|tbody|td|tfoot|th|thead|tr|ul|img|br|style)(?:\s|/?>|$)',
  caseSensitive: false,
);

/// Формула LaTeX между `$$`: своей строкой по центру. [tex] — без знаков `$$`.
class MathBlock extends NoteBlock {
  const MathBlock(this.tex);
  final String tex;
}

/// Блочная формула, начатая со строки [index] знаками `$$`: её текст и последняя строка.
/// Незакрытая (второго `$$` нет до конца) — не формула, а обычный текст.
({String tex, int end})? _mathAt(List<String> lines, int index) {
  final first = lines[index].trim();
  if (!first.startsWith(r'$$')) return null;
  final head = first.substring(2);
  // в одну строку: $$E = mc^2$$
  if (head.trimRight().endsWith(r'$$') && head.trim().length > 2) {
    return (tex: head.trimRight().substring(0, head.trimRight().length - 2).trim(), end: index);
  }
  final body = <String>[if (head.trim().isNotEmpty) head.trim()];
  for (var end = index + 1; end < lines.length; end++) {
    final line = lines[end].trimRight();
    if (line.endsWith(r'$$')) {
      final tail = line.substring(0, line.length - 2).trim();
      if (tail.isNotEmpty) body.add(tail);
      return (tex: body.join('\n').trim(), end: end);
    }
    body.add(line);
  }
  return null;
}

final _fenceOpen = RegExp(r'^\s{0,3}(`{3,}|~{3,})\s*([^`\s]*)');

/// Блок кода в строках текста: [start] — строка открывающих кавычек, [end] — последняя
/// строка блока (закрывающие кавычки, если [closed]). Незакрытый идёт до конца текста.
typedef CodeRange = ({int start, int end, bool closed, String? language});

List<CodeRange> codeRanges(List<String> lines) {
  final ranges = <CodeRange>[];
  var index = 0;
  while (index < lines.length) {
    final open = _fenceOpen.firstMatch(lines[index]);
    if (open == null) {
      index++;
      continue;
    }
    final fence = open.group(1)!;
    final language = open.group(2)!.isEmpty ? null : open.group(2);
    // закрывают только те же знаки, не меньше числом, и ничего больше в строке
    final close = RegExp('^\\s{0,3}${RegExp.escape(fence[0])}{${fence.length},}\\s*\$');
    var end = index + 1;
    while (end < lines.length && !close.hasMatch(lines[end])) {
      end++;
    }
    final closed = end < lines.length;
    ranges.add((start: index, end: closed ? end : lines.length - 1, closed: closed, language: language));
    index = end + 1;
  }
  return ranges;
}

/// Номера строк внутри блоков кода вместе со строками кавычек: в них нет ни галочек,
/// ни картинок, ни заголовков.
Set<int> codeLines(List<String> lines) => {
  for (final range in codeRanges(lines))
    for (var index = range.start; index <= range.end; index++) index,
};

/// Строка-картинка целиком; размер Obsidian (`|300`) отбрасывается.
final embedLine = RegExp(r'^\s*!\[\[([^\]|]+)(\|[^\]]*)?\]\]\s*$');

/// Имена картинок в тексте заметки по порядку; `![[…]]` внутри блока кода — не картинка.
List<String> embedNames(String body) {
  final lines = body.split('\n');
  final code = codeLines(lines);
  return [
    for (final (index, line) in lines.indexed)
      if (!code.contains(index))
        if (embedLine.firstMatch(line) case final match?) match.group(1)!.trim(),
  ];
}

final _order = RegExp(r'^\d+_');

/// Путь вложения, на которое ссылается картинка в тексте: по пути целиком или по имени
/// файла без регистра. Во входящих файл ждёт с номером порядка («3_имя») — имя то же.
String? embedPath(String name, List<String> paths) {
  final wanted = name.toLowerCase();
  for (final path in paths) {
    if (path.toLowerCase() == wanted) return path;
  }
  for (final path in paths) {
    final base = path.split('/').last.replaceFirst(_order, '').toLowerCase();
    if (base == wanted || path.toLowerCase().endsWith('/$wanted')) return path;
  }
  return null;
}

final checkLine = RegExp(r'^\s*[-*] \[([ xX])\] (.*)$');
final _heading = RegExp(r'^(#{1,6}) (.+)$');

/// Выровненная строка, как её пишет Obsidian: 1 — `p` или `h1`…`h6`, 2 — `left`, `center`,
/// `right`, 3 — текст внутри (в нём обычная разметка).
final alignedLine = RegExp(r'^<(p|h[1-6])\s+align\s*=\s*"(left|center|right)"\s*>(.*)</\1>\s*$', caseSensitive: false);

TableAlign alignNamed(String name) => switch (name.toLowerCase()) {
  'center' => TableAlign.center,
  'right' => TableAlign.right,
  _ => TableAlign.left,
};
final _bullet = RegExp(r'^\s*[-*•] (.+)$');
final _numbered = RegExp(r'^\s*(\d{1,3})[.)] (.+)$');
final _quote = RegExp(r'^> ?(.*)$');

/// Текст заметки в блоки, все строки как написаны. [lineOffset] — номер первой строки [body]
/// в тексте заметки: у текста внутри выноски галочка переключает свою строку всего текста.
List<NoteBlock> parseNoteBlocks(String body, {int lineOffset = 0}) {
  // цвет через несколько строк (так писала Stowa до 27.12.2026) — по строкам; число строк то же
  final lines = splitColorLines(body).$1.split('\n');
  final blocks = <NoteBlock>[];
  final paragraph = <String>[];
  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(ParagraphBlock(paragraph.join('\n')));
    paragraph.clear();
  }

  final code = {for (final range in codeRanges(lines)) range.start: range};
  var skipTo = -1;
  var charts = 0;
  for (final (index, raw) in lines.indexed) {
    if (index <= skipTo) continue;
    // блок кода: строки между кавычками как есть
    if (code[index] case final range?) {
      flush();
      final last = range.closed ? range.end - 1 : range.end;
      final source = lines.sublist(index + 1, last + 1).join('\n');
      final chart = range.language == 'mermaid' && range.closed ? specOf(source) : null;
      blocks.add(chart == null ? CodeBlock(code: source, language: range.language) : ChartBlock(spec: chart, index: charts++));
      skipTo = range.end;
      continue;
    }
    if (_mathAt(lines, index) case final math?) {
      flush();
      blocks.add(MathBlock(math.tex));
      skipTo = math.end;
      continue;
    }
    if (_tableAt(lines, index) case final table?) {
      flush();
      blocks.add(table.table);
      skipTo = table.end;
      continue;
    }
    final line = raw.trimRight();
    if (line.trim().isEmpty) {
      flush();
      continue;
    }
    if (embedLine.firstMatch(line) case final embed?) {
      flush();
      final size = _imageSize.firstMatch(embed.group(2) ?? '');
      blocks.add(ImageBlock(embed.group(1)!.trim(), width: int.tryParse(size?.group(1) ?? ''), height: int.tryParse(size?.group(2) ?? '')));
    } else if (!alignedLine.hasMatch(line) && _htmlBlockStart.hasMatch(line)) {
      // блок HTML до пустой строки
      flush();
      var end = index;
      while (end + 1 < lines.length && lines[end + 1].trim().isNotEmpty) {
        end++;
      }
      blocks.add(HtmlBlock(lines.sublist(index, end + 1).join('\n')));
      skipTo = end;
    } else if (alignedLine.firstMatch(line) case final aligned?) {
      flush();
      final tag = aligned.group(1)!.toLowerCase();
      final align = alignNamed(aligned.group(2)!);
      blocks.add(tag == 'p' ? ParagraphBlock(aligned.group(3)!, align: align) : HeadingBlock(int.parse(tag.substring(1)), aligned.group(3)!, align: align));
    } else if (checkLine.firstMatch(line) case final check?) {
      flush();
      blocks.add(CheckBlock(text: check.group(2)!, done: check.group(1) != ' ', line: lineOffset + index));
    } else if (_heading.firstMatch(line) case final heading?) {
      flush();
      blocks.add(HeadingBlock(heading.group(1)!.length, heading.group(2)!));
    } else if (_bullet.firstMatch(line) case final bullet?) {
      flush();
      blocks.add(BulletBlock(bullet.group(1)!));
    } else if (_numbered.firstMatch(line) case final numbered?) {
      flush();
      blocks.add(NumberedBlock(int.parse(numbered.group(1)!), numbered.group(2)!));
    } else if (calloutHead.firstMatch(line) case final head?) {
      flush();
      // строки выноски — подряд идущие с «>»; знак снимается один раз, внутри бывает своя выноска
      var end = index;
      while (end + 1 < lines.length && lines[end + 1].trimLeft().startsWith('>')) {
        end++;
      }
      final inner = [for (var at = index + 1; at <= end; at++) lines[at].trimLeft().replaceFirst(_quoteSign, '')];
      final title = head.group(3)!.trim();
      blocks.add(
        CalloutBlock(
          type: head.group(1)!,
          title: title.isEmpty ? null : title,
          fold: head.group(2)!.isEmpty ? null : head.group(2),
          blocks: parseNoteBlocks(inner.join('\n'), lineOffset: lineOffset + index + 1),
        ),
      );
      skipTo = end;
    } else if (_quote.firstMatch(line) case final quote?) {
      flush();
      blocks.add(QuoteBlock(quote.group(1)!));
    } else {
      paragraph.add(line);
    }
  }
  flush();
  return blocks;
}

/// Строка заметки в ленте главной. [done] — галочка пункта, null у обычной строки.
class NoteLine {
  const NoteLine({required this.index, required this.text, this.done});

  /// Номер строки в тексте заметки: касание пункта переключает именно её.
  final int index;
  final String text;
  final bool? done;
}

/// Начало длинного текста — до [enough] знаков по границе строки — и сколько непустых строк
/// осталось после него. Ленте, виджету и подписям хватает первых строк, а разбор и вёрстка
/// целого конспекта на каждое построение карточки занимали поток экрана на телефоне
/// (тестировщик 23.11: «клавиатура лагает» — главная перестраивается, когда она выезжает).
({String head, int restLines}) textHead(String body, {int enough = 3000}) {
  if (body.length <= enough) return (head: body, restLines: 0);
  final cut = body.lastIndexOf('\n', enough);
  final end = cut > 0 ? cut : enough;
  var rest = 0;
  var filled = false;
  for (var at = end; at < body.length; at++) {
    final code = body.codeUnitAt(at);
    if (code == 0x0A) {
      if (filled) rest++;
      filled = false;
    } else if (code != 0x20 && code != 0x09 && code != 0x0D) {
      filled = true;
    }
  }
  if (filled) rest++;
  return (head: body.substring(0, end), restLines: rest);
}

/// Непустые строки под заголовком с их номерами. Первая пропускается, только если заголовок из неё.
/// Блоки-запросы плагинов Obsidian: Dataview, Tasks и встроенный поиск.
const _queryLanguages = {'dataview', 'dataviewjs', 'tasks', 'query'};

List<NoteLine> noteLinesUnderTitle(String body, String title) {
  if (repeatsTitle(body, title)) return const [];
  final lines = splitColorLines(body).$1.split('\n');
  final first = lines.indexWhere((line) => line.trim().isNotEmpty);
  final skip = first >= 0 && titleIsFirstLine(body, title) ? first : -1;
  // строки кавычек блока кода в ленте не нужны, код внутри — как текст. Запрос Dataview —
  // вызов плагина Obsidian, а не текст заметки: в ленте его нет целиком
  final ranges = codeRanges(lines);
  final fences = {
    for (final range in ranges)
      if (_queryLanguages.contains(range.language?.toLowerCase()) || (range.start + 1 < lines.length && lines[range.start + 1].startsWith('%% stowa: ')))
        for (var line = range.start; line <= range.end; line++) line
      else ...[range.start, if (range.closed) range.end],
  };
  final code = codeLines(lines);
  return [
    for (final (index, line) in lines.indexed)
      // картинка из текста в ленте — фото карточки, а не строка `![[…]]`
      // строка из одних «$$» — знаки блочной формулы, не текст
      if (index != skip && !fences.contains(index) && line.trim().isNotEmpty && line.trim() != r'$$' && (code.contains(index) || !embedLine.hasMatch(line)))
        if (code.contains(index) ? null : checkLine.firstMatch(line) case final check?)
          NoteLine(index: index, text: check.group(2)!, done: check.group(1) != ' ')
        else
          NoteLine(index: index, text: line.trim()),
  ];
}

// галочка бывает и внутри выноски: «> - [ ] дело»
final _checkMark = RegExp(r'^((?:\s*> ?)*\s*[-*] \[)([ xX])(\] .*)$');

/// Текст с переключённой галочкой в строке [index]; отступ и значок пункта как были.
String toggleCheckLine(String body, int index) {
  final lines = body.split('\n');
  if (index < 0 || index >= lines.length) return body;
  // «- [ ]» внутри блока кода — текст кода, не дело
  if (codeLines(lines).contains(index)) return body;
  final match = _checkMark.firstMatch(lines[index]);
  if (match == null) return body;
  lines[index] = '${match.group(1)}${match.group(2) == ' ' ? 'x' : ' '}${match.group(3)}';
  return lines.join('\n');
}

/// Оформление, которое разметка даёт тексту: значков нет, есть стиль куска.
enum MarkupStyle { bold, italic, strike, code, heading, done }

final _leadKinds = RegExp(r'^(#{1,6} |\s*[-*] \[([ xX])\] |\s*[-*•] |> ?)');

/// Разметка в оформление для коротких подсказок: текст без значков, рядом — где какой
/// стиль. Галочка становится ☐ или ☑, пункт — точкой, как на странице вещи.
/// Отметки совпадений поиска сдвигаются следом за текстом.
({String text, List<(int, int)> marks, List<(int, int, MarkupStyle)> styles}) renderMarkup(String text, List<(int, int)> marks) {
  final out = StringBuffer();
  final styles = <(int, int, MarkupStyle)>[];
  // где в новом тексте оказался каждый знак старого: по этому едут отметки
  final moved = List<int>.filled(text.length + 1, 0);
  var from = 0;
  void keep(int start, int end) {
    for (var index = start; index < end; index++) {
      moved[index] = out.length;
      out.write(text[index]);
    }
  }

  void drop(int start, int end) {
    for (var index = start; index < end; index++) {
      moved[index] = out.length;
    }
  }

  final lines = text.split('\n');
  // таблицы: строка разделителя пропадает, ячейки строки — через «·», шапка жирным
  final tableRows = <int, bool>{};
  final dividers = <int>{};
  for (var index = 0; index + 1 < lines.length; index++) {
    if (!lines[index].contains('|') || !tableDivider.hasMatch(lines[index + 1])) continue;
    if (tableCells(lines[index]).length != tableCells(lines[index + 1]).length) continue;
    tableRows[index] = true;
    dividers.add(index + 1);
    var row = index + 2;
    while (row < lines.length && lines[row].contains('|')) {
      tableRows[row++] = false;
    }
    index = row - 1;
  }
  // строки блоков HTML: в подсказке — текст без тегов, строка из одних тегов не видна
  final htmlLines = <int>{};
  for (var index = 0; index < lines.length; index++) {
    if (alignedLine.hasMatch(lines[index]) || !_htmlBlockStart.hasMatch(lines[index])) continue;
    while (index < lines.length && lines[index].trim().isNotEmpty) {
      htmlLines.add(index++);
    }
  }
  for (final (lineIndex, line) in lines.indexed) {
    final lineEnd = from + line.length;
    if (htmlLines.contains(lineIndex)) {
      final words = line.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      drop(from, min(lineEnd + 1, text.length));
      if (words.isNotEmpty) {
        out.write(words);
        if (lineEnd < text.length) out.write('\n');
      }
      from = lineEnd + 1;
      continue;
    }
    // строка-картинка в подсказке не видна: у карточки своё фото
    if (embedLine.hasMatch(line) || dividers.contains(lineIndex)) {
      drop(from, min(lineEnd + 1, text.length));
      from = lineEnd + 1;
      continue;
    }
    if (tableRows[lineIndex] case final header?) {
      drop(from, lineEnd);
      final start = out.length;
      out.write(tableCells(line).where((cell) => cell.isNotEmpty).join(' · '));
      if (header && out.length > start) styles.add((start, out.length - start, MarkupStyle.bold));
      if (lineEnd < text.length) {
        moved[lineEnd] = out.length;
        out.write('\n');
      }
      from = lineEnd + 1;
      continue;
    }
    // выровненная строка: теги уходят, текст внутри — как обычная строка (заголовок — заголовком)
    final aligned = alignedLine.firstMatch(line);
    final open = aligned == null ? 0 : line.indexOf('>') + 1;
    final contentEnd = aligned == null ? lineEnd : from + open + aligned.group(3)!.length;
    final lead = aligned == null ? _leadKinds.firstMatch(line) : null;
    var at = from + open;
    if (open > 0) drop(from, at);
    MarkupStyle? lineStyle = aligned != null && aligned.group(1)!.toLowerCase() != 'p' ? MarkupStyle.heading : null;
    if (lead != null) {
      final sign = lead.group(0)!;
      drop(from, from + sign.length);
      if (sign.startsWith('#')) {
        lineStyle = MarkupStyle.heading;
      } else if (lead.group(2) != null) {
        final done = lead.group(2) != ' ';
        out.write(done ? '☑ ' : '☐ ');
        if (done) lineStyle = MarkupStyle.done;
      } else if (!sign.startsWith('>')) {
        out.write('• ');
      }
      at = from + sign.length;
    }
    // выноска: вместо «[!abstract]» — её заголовок жирным, без него — имя вида
    var calloutTitle = '';
    if (lead != null && lead.group(0)!.startsWith('>')) {
      if (_calloutMark.firstMatch(line.substring(at - from)) case final mark?) {
        drop(at, at + mark.end);
        at += mark.end;
        if (line.substring(at - from).trim().isEmpty) calloutTitle = calloutTypeTitle(mark.group(1)!);
        lineStyle = MarkupStyle.bold;
      }
    }
    final lineStart = out.length;
    out.write(calloutTitle);
    // разметка и [[ссылки]] по порядку; наложившиеся не берутся. Внутри жирного, курсива,
    // зачёркнутого и цвета — снова разметка: «~~_**слово**_~~» даёт все три стиля
    void inline(int start, int end) {
      final part = text.substring(start, end);
      final found = <(int start, int end, int innerStart, int innerEnd, MarkupStyle? style, bool nests)>[
        // формула в подсказке и ленте — исходником моноширинным, как код
        for (final match in inlineMarks.allMatches(part))
          if (inlineMarkOf(match) case final mark) (match.start, match.end, match.start + mark.width, match.end - mark.width, mark.style, mark.nests),
        // цвет, фон и маркер: теги и «==» уходят, текст внутри остаётся
        for (final match in colorWraps.allMatches(part))
          if (match.group(5) != null)
            (match.start, match.end, match.start + 2, match.end - 2, null, true)
          else
            (match.start, match.end, match.start + match.group(0)!.indexOf('>') + 1, match.end - (match.group(2) != null ? '</span>' : '</mark>').length, null, true),
        // [[Заметка]] — видна без скобок, [[Заметка|подпись]] — подписью
        for (final match in wikiLink.allMatches(part))
          if (match.group(2) case final label? when label.trim().isNotEmpty)
            (match.start, match.end, match.end - 2 - label.length, match.end - 2, null, false)
          else
            (match.start, match.end, match.start + 2, match.start + 2 + match.group(1)!.length, null, false),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      var cursor = start;
      var lastEnd = 0;
      for (final (markStart, markEnd, innerStart, innerEnd, style, nests) in found) {
        if (markStart < lastEnd) continue;
        keep(cursor, start + markStart);
        drop(start + markStart, start + innerStart);
        final shownStart = out.length;
        if (nests) {
          inline(start + innerStart, start + innerEnd);
        } else {
          keep(start + innerStart, start + innerEnd);
        }
        if (style != null) styles.add((shownStart, out.length - shownStart, style));
        drop(start + innerEnd, start + markEnd);
        cursor = start + markEnd;
        lastEnd = markEnd;
      }
      keep(cursor, end);
    }

    inline(at, contentEnd);
    if (contentEnd < lineEnd) drop(contentEnd, lineEnd);
    if (lineStyle != null && out.length > lineStart) styles.add((lineStart, out.length - lineStart, lineStyle));
    if (lineEnd < text.length) {
      moved[lineEnd] = out.length;
      out.write('\n');
    }
    from = lineEnd + 1;
  }
  moved[text.length] = out.length;
  styles.sort((a, b) => a.$1.compareTo(b.$1));
  // картинка последней строкой оставила бы перенос в конце
  var shown = out.toString();
  while (shown.endsWith('\n') && !text.endsWith('\n')) {
    shown = shown.substring(0, shown.length - 1);
  }
  int clamp(int value) => min(value, shown.length);
  return (
    text: shown,
    marks: [
      for (final (start, length) in marks)
        if (start >= 0 && start + length <= text.length) (clamp(moved[start]), clamp(moved[start + length]) - clamp(moved[start])),
    ],
    styles: [for (final (start, length, kind) in styles) if (start < shown.length) (start, clamp(start + length) - start, kind)],
  );
}

/// Кусок строки с его выделением.
/// [math] — формула LaTeX, [text] у неё — исходник без знаков `$`. [color] — цвет текста
/// (ARGB) из `<span style="color:…">`, [mark] — цвет фона из `<mark style="background:…">`,
/// [highlight] — `==маркер==` или `<mark>` без цвета: фон цвета маркера по умолчанию.
typedef InlinePiece = ({String text, bool bold, bool italic, bool strike, bool code, String? url, bool math, int? color, int? mark, bool highlight});

// выделение только по краям слова: «snake_case» и «2*3» остаются как есть. Формула — как
// в Obsidian: после открывающего `$` и перед закрывающим нет пробела, за закрывающим нет
// цифры, `\$` — просто знак. Поэтому «$5 и $10» — текст. `$$…$$` внутри строки — тоже формула
/// Строчная разметка: 1 и 2 — жирный (`**`, `__`), 3 и 4 — курсив (`*`, `_`), 5 — зачёркнутый,
/// 6 — код, 7 и 8 — формула. Что нашлось и как его читать — [inlineMarkOf]. Закрывающие `**`
/// не стоят перед ещё одной `*`: в «***слово***» жирный берёт «*слово*», а внутри — курсив.
final inlineMarks = RegExp(
  r'\*\*(.+?)\*\*(?!\*)|(?<![\w_])__(?!\s)(.+?)(?<!\s)__(?![\w_])'
  r'|(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])|(?<![\w_])_(?!\s)(.+?)(?<!\s)_(?![\w_])|~~(.+?)~~|`(.+?)`'
  r'|(?<![\\$])\$\$(?!\s)(.+?)(?<![\s\\])\$\$|(?<![\\$\w])\$(?![\s$])([^$\n]*?[^\s\\$])\$(?![\d$])',
);

/// Кусок, найденный [inlineMarks]: его оформление, сколько знаков разметки с каждой стороны
/// и можно ли внутри снова разметку. Жирный, курсив и зачёркнутый вкладываются друг в друга
/// («~~_**слово**_~~», как пишет полоса разметки, — всё сразу), код и формула — нет.
({MarkupStyle style, int width, bool nests, bool math}) inlineMarkOf(Match match) {
  if (match.group(1) != null || match.group(2) != null) return (style: MarkupStyle.bold, width: 2, nests: true, math: false);
  if (match.group(3) != null || match.group(4) != null) return (style: MarkupStyle.italic, width: 1, nests: true, math: false);
  if (match.group(5) != null) return (style: MarkupStyle.strike, width: 2, nests: true, math: false);
  if (match.group(6) != null) return (style: MarkupStyle.code, width: 1, nests: false, math: false);
  return (style: MarkupStyle.code, width: match.group(7) != null ? 2 : 1, nests: false, math: true);
}

/// Текст куска без знаков разметки по краям.
String inlineMarkInner(Match match) {
  final whole = match.group(0)!;
  final width = inlineMarkOf(match).width;
  return whole.substring(width, whole.length - width);
}

/// Строка без строчной разметки, для заголовка и уведомлений: жирный, курсив, зачёркнутый,
/// код, цвет, фон и маркер — текстом, вложенные тоже. Формула и `[[ссылки]]` остаются как есть.
String plainMarks(String line) {
  final uncolored = line.replaceAllMapped(colorWraps, (match) => plainMarks(match.group(2) ?? match.group(4) ?? match.group(5)!));
  return uncolored.replaceAllMapped(inlineMarks, (match) {
    final mark = inlineMarkOf(match);
    if (mark.math) return match.group(0)!;
    return mark.nests ? plainMarks(inlineMarkInner(match)) : inlineMarkInner(match);
  });
}

InlinePiece _piece(String text, {bool bold = false, bool italic = false, bool strike = false, bool code = false, String? url, bool math = false}) =>
    (text: text, bold: bold, italic: italic, strike: strike, code: code, url: url, math: math, color: null, mark: null, highlight: false);

/// Цвет, фон и маркер — как их пишет Obsidian (теги HTML и `==…==`): 1 — `style` у `span`,
/// 2 — текст в нём; 3 — `style` у `mark`, 4 — текст; 5 — текст в `==…==`. Внутри — обычная
/// разметка. Вложенный `<span>` в `<span>` не поддерживается: внешний кончается на первом
/// закрывающем.
final colorWraps = RegExp(
  r'<span\s+style\s*=\s*"([^"]*)"\s*>(.*?)</span>|<mark(?:\s+style\s*=\s*"([^"]*)")?\s*>(.*?)</mark>|==(?=\S)(.+?)(?<=\S)==',
  caseSensitive: false,
);

/// Цвет свойства [property] из `style`: `#rgb` или `#rrggbb`; другое — null.
int? cssColor(String style, String property) {
  final match = RegExp('(?:^|;)\\s*$property(?:-color)?\\s*:\\s*#([0-9a-f]{3}|[0-9a-f]{6})\\b', caseSensitive: false).firstMatch(style);
  if (match == null) return null;
  var hex = match.group(1)!;
  if (hex.length == 3) hex = [for (final digit in hex.split('')) '$digit$digit'].join();
  return 0xFF000000 | int.parse(hex, radix: 16);
}

/// Строка в куски: жирный, курсив, зачёркнутый, код, цвет, фон, маркер, ссылки и
/// `[[заметки]]` — ссылкой `stowa-note:Заголовок`, видна подписью или заголовком без скобок.
List<InlinePiece> parseInline(String text) => _parseColored(text);

List<InlinePiece> _parseColored(String text, {int? color, int? mark, bool highlight = false}) {
  final pieces = <InlinePiece>[];
  List<InlinePiece> tinted(List<InlinePiece> plain) => [
    for (final piece in plain) (text: piece.text, bold: piece.bold, italic: piece.italic, strike: piece.strike, code: piece.code, url: piece.url, math: piece.math, color: color, mark: mark, highlight: highlight),
  ];
  var last = 0;
  for (final match in colorWraps.allMatches(text)) {
    if (match.start > last) pieces.addAll(tinted(_parseLinks(text.substring(last, match.start))));
    if (match.group(2) case final inner?) {
      pieces.addAll(_parseColored(inner, color: cssColor(match.group(1)!, 'color') ?? color, mark: mark, highlight: highlight));
    } else if (match.group(4) case final inner?) {
      final background = match.group(3) == null ? null : cssColor(match.group(3)!, 'background');
      pieces.addAll(_parseColored(inner, color: color, mark: background ?? mark, highlight: background == null || highlight));
    } else {
      pieces.addAll(_parseColored(match.group(5)!, color: color, mark: mark, highlight: true));
    }
    last = match.end;
  }
  if (last < text.length) pieces.addAll(tinted(_parseLinks(text.substring(last))));
  return pieces;
}

List<InlinePiece> _parseLinks(String text) {
  final pieces = <InlinePiece>[];
  var last = 0;
  for (final match in wikiLink.allMatches(text)) {
    if (match.start > last) pieces.addAll(_parseMarks(text.substring(last, match.start)));
    final title = match.group(1)!.trim();
    final label = match.group(2)?.trim();
    pieces.add(_piece(label == null || label.isEmpty ? title : label, url: '$noteLinkScheme$title'));
    last = match.end;
  }
  if (last < text.length) pieces.addAll(_parseMarks(text.substring(last)));
  return pieces;
}

// [bold], [italic], [strike] — оформление снаружи: внутри жирного, курсива и зачёркнутого
// разметка разбирается снова, и кусок получает всё сразу
List<InlinePiece> _parseMarks(String text, {bool bold = false, bool italic = false, bool strike = false}) {
  final pieces = <InlinePiece>[];
  void plain(String part) {
    var last = 0;
    for (final match in urlMatches(part)) {
      if (match.start > last) pieces.add(_piece(part.substring(last, match.start), bold: bold, italic: italic, strike: strike));
      final raw = match.group(0)!;
      pieces.add(_piece(raw, url: raw.contains('://') ? raw : 'https://$raw', bold: bold, italic: italic, strike: strike));
      last = match.end;
    }
    if (last < part.length) pieces.add(_piece(part.substring(last), bold: bold, italic: italic, strike: strike));
  }

  var last = 0;
  for (final match in inlineMarks.allMatches(text)) {
    if (match.start > last) plain(text.substring(last, match.start));
    final mark = inlineMarkOf(match);
    final inner = inlineMarkInner(match);
    if (mark.nests) {
      pieces.addAll(_parseMarks(
        inner,
        bold: bold || mark.style == MarkupStyle.bold,
        italic: italic || mark.style == MarkupStyle.italic,
        strike: strike || mark.style == MarkupStyle.strike,
      ));
    } else {
      pieces.add(_piece(inner, bold: bold, italic: italic, strike: strike, code: !mark.math, math: mark.math));
    }
    last = match.end;
  }
  if (last < text.length) plain(text.substring(last));
  return pieces;
}
