import 'package:flutter/material.dart';

import '../composer/color_tags.dart';
import '../composer/inline_marks.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/text_colors.dart';
import '../../core/theme/tokens.dart';
import '../../domain/note_blocks.dart';
import '../../domain/note_links.dart' show WikiPiece, wikiPieces;
import 'note_body.dart' show headingSize;

final _lineMark = RegExp(r'^(#{1,6} |\s*[-*] \[[ xX]\] |\s*[-*•] |\s*\d{1,3}[.)] |> ?)');

/// Поле правки с живой разметкой, как в Obsidian: жирное жирным, заголовок крупно, сделанное
/// зачёркнуто, а значки (`**`, `_`, `~~`, `` ` ``, `# `) видны приглушённо, только пока курсор в
/// этом куске (для решёток — в этой строке); иначе спрятаны. Значки списков, галочек, номеров и
/// цитаты видны всегда: по ним видно, что это список. Текст в поле тот же до буквы.
class MarkdownController extends TextEditingController {
  MarkdownController({super.text});

  // разметка строки по её тексту: на букву меняется одна строка, остальные берутся готовыми
  // (на телефоне разметка всех строк окна шла на каждую букву, тестировщик 23.11: «лагает»).
  // Строка с курсором считается заново: у курсора видны скобки [[ссылки]]. Цвета из Tokens
  // дольше кадра держать нельзя — готовые строки помнятся вместе с палитрой, на которой
  // посчитаны, и выбрасываются, как только палитра другая
  final _lineSpans = <String, List<InlineSpan>>{};

  /// Теги цвета не видны, поэтому курсор внутрь них не встаёт. Ушёл из пустой пары знаков
  /// (включил жирный и передумал) — пара уходит: иначе в тексте всплыло бы `****`.
  @override
  set value(TextEditingValue next) => super.value = outOfColorTags(value, _leftEmptyMarks(value, next));

  static TextEditingValue _leftEmptyMarks(TextEditingValue old, TextEditingValue next) {
    if (old.text != next.text || !old.selection.isValid || !old.selection.isCollapsed || !next.selection.isValid || old.selection == next.selection) return next;
    final empty = emptyMarksAt(old.text, old.selection.baseOffset);
    if (empty.isEmpty) return next;
    final (from, to) = (empty.first.start, empty.first.end);
    int moved(int offset) => offset <= from ? offset : (offset >= to ? offset - (to - from) : from);
    // курсор внутри знаков — это всё ещё пустая пара: он остаётся посередине
    if (next.selection.start > from && next.selection.end < to) return next.copyWith(selection: old.selection);
    return TextEditingValue(
      text: old.text.replaceRange(from, to, ''),
      selection: TextSelection(baseOffset: moved(next.selection.baseOffset), extentOffset: moved(next.selection.extentOffset)),
    );
  }

  StowaPalette? _linePalette;

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    if (!identical(_linePalette, Tokens.palette) || _lineSpans.length > 4000) {
      _linePalette = Tokens.palette;
      _lineSpans.clear();
    }
    final caret = selection.isValid && selection.isCollapsed ? selection.baseOffset : -1;
    final children = <InlineSpan>[];
    final lines = text.split('\n');
    var offset = 0;
    for (final (index, line) in lines.indexed) {
      final lineStart = offset;
      offset += line.length + 1;
      if (caret >= lineStart && caret <= lineStart + line.length) {
        final empty = emptyMarksAt(text, caret);
        empty.isEmpty ? _line(line, lineStart, children) : _emptyMarked(line, lineStart, empty, children);
      } else {
        children.addAll(_lineSpans[line] ??= _line(line, -1, []));
      }
      if (index < lines.length - 1) children.add(const TextSpan(text: '\n'));
    }
    return TextSpan(style: style, children: children);
  }

  // строка с пустой парой знаков у курсора: оформление включено, а слова ещё нет. Знаков не
  // видно — что включено, показывают кнопки панели (тестировщик 27.12.2026: вместо пустого
  // места `==~~_****_~~==`); остальное рисуется так, будто пары нет
  void _emptyMarked(String line, int lineStart, List<MarkLayer> empty, List<InlineSpan> out) {
    final from = empty.first.start - lineStart, to = empty.first.end - lineStart;
    final hidden = TextSpan(text: line.substring(from, to), style: _hidden);
    var at = 0;
    var placed = false;
    for (final span in _line(line.replaceRange(from, to, ''), -1, [])) {
      final text = (span as TextSpan).text ?? '';
      if (!placed && from <= at + text.length) {
        if (from > at) out.add(TextSpan(text: text.substring(0, from - at), style: span.style));
        out.add(hidden);
        if (from < at + text.length) out.add(TextSpan(text: text.substring(from - at), style: span.style));
        placed = true;
      } else {
        out.add(span);
      }
      at += text.length;
    }
    if (!placed) out.add(hidden);
  }

  // куски одной строки; [lineStart] — где она в тексте, −1 — курсора в ней нет
  List<InlineSpan> _line(String line, int lineStart, List<InlineSpan> out) {
    // строка-картинка приглушена целиком: подчёркивания в имени файла — не курсив
    if (embedLine.hasMatch(line)) {
      out.add(TextSpan(text: line, style: TextStyle(color: Tokens.muted, fontSize: 14)));
      return out;
    }
    // выровненная строка: теги видны, только пока курсор в ней; в поле она слева (поле
    // выравнивает всё разом), по центру — в чтении и PDF
    if (alignedLine.firstMatch(line) case final aligned?) {
      final tag = aligned.group(1)!.toLowerCase();
      final inner = aligned.group(3)!;
      final open = line.indexOf('>') + 1;
      final edge = lineStart < 0 ? _hidden : TextStyle(color: Tokens.muted);
      out.add(TextSpan(text: line.substring(0, open), style: edge));
      _inline(inner, lineStart < 0 ? -1 : lineStart + open, tag == 'p' ? const TextStyle() : TextStyle(fontWeight: FontWeight.w700, fontSize: headingSize(int.parse(tag.substring(1)))), out);
      out.add(TextSpan(text: line.substring(open + inner.length), style: edge));
      return out;
    }
    final lead = _lineMark.firstMatch(line)?.group(0) ?? '';
    final rest = line.substring(lead.length);
    var restStyle = const TextStyle();
    var leadStyle = TextStyle(color: Tokens.muted);
    if (lead.startsWith('#')) {
      restStyle = TextStyle(fontWeight: FontWeight.w700, fontSize: headingSize(lead.trim().length));
      // решётки — только пока курсор в этой строке
      if (lineStart < 0) leadStyle = _hidden;
    } else if (lead.contains('[x]') || lead.contains('[X]')) {
      restStyle = TextStyle(color: Tokens.muted, decoration: TextDecoration.lineThrough, decorationColor: Tokens.muted);
    } else if (lead.startsWith('>')) {
      restStyle = TextStyle(color: Tokens.onSurfaceVariant);
    }
    if (lead.isNotEmpty) out.add(TextSpan(text: lead, style: leadStyle));
    _inline(rest, lineStart < 0 ? -1 : lineStart + lead.length, restStyle, out);
    return out;
  }

  // цвет, фон и маркер: теги HTML спрятаны всегда (тестировщики 22.12.2026: вместо слова в
  // строке `<span style=…>`), «==» — пока курсор не в куске; текст внутри — цветом
  // под тему (как встанет в чтении), маркер — подложкой. Остальная разметка внутри — как везде
  void _inline(String line, int start, TextStyle base, List<InlineSpan> out) {
    final caret = start >= 0 && selection.isValid && selection.isCollapsed ? selection.baseOffset - start : -1;
    final mark = base.merge(TextStyle(color: Tokens.muted, fontWeight: FontWeight.w400, fontStyle: FontStyle.normal));
    var last = 0;
    for (final match in colorWraps.allMatches(line)) {
      if (match.start > last) _marks(line.substring(last, match.start), start < 0 ? -1 : start + last, base, out);
      final whole = match.group(0)!;
      final inner = match.group(2) ?? match.group(4) ?? match.group(5)!;
      final innerStart = match.group(5) != null ? 2 : whole.indexOf('>') + 1;
      final innerEnd = innerStart + inner.length;
      final open = caret >= match.start && caret <= match.end;
      final edge = open && match.group(5) != null ? mark : base.merge(_hidden);
      var style = base;
      if (match.group(1) case final css? when cssColor(css, 'color') != null) style = style.merge(TextStyle(color: textInk(Color(cssColor(css, 'color')!), Tokens.container)));
      if (match.group(4) != null || match.group(5) != null) {
        final background = match.group(3) == null ? null : cssColor(match.group(3)!, 'background');
        style = style.merge(TextStyle(backgroundColor: markFill(background == null ? highlightDefault : Color(background), Tokens.container, Tokens.onSurface)));
      }
      out.add(TextSpan(text: whole.substring(0, innerStart), style: edge));
      _inline(inner, start < 0 ? -1 : start + match.start + innerStart, style, out);
      out.add(TextSpan(text: whole.substring(innerEnd), style: edge));
      last = match.end;
    }
    if (last < line.length) _marks(line.substring(last), start < 0 ? -1 : start + last, base, out);
  }

  // жирный, курсив, зачёркнутый, код: знаки по краям приглушены, середина выделена.
  // [[Ссылка]] — как в Obsidian: видно только название ссылкой, скобки и «Название|» перед
  // подписью спрятаны, пока курсор не внутри; [start] — где строка начинается во всём тексте
  void _marks(String line, int start, TextStyle base, List<InlineSpan> out) {
    final mark = base.merge(TextStyle(color: Tokens.muted, fontWeight: FontWeight.w400, fontStyle: FontStyle.normal));
    final links = wikiPieces(line);
    // start < 0 — строка без курсора (её разметку запоминают): скобки ссылок скрыты
    final caret = start >= 0 && selection.isValid && selection.isCollapsed ? selection.baseOffset - start : -1;
    var last = 0;
    for (final match in [...inlineMarks.allMatches(line), ...links.map((piece) => piece)]..sort((a, b) => _startOf(a).compareTo(_startOf(b)))) {
      if (_startOf(match) < last) continue;
      if (match is WikiPiece) {
        if (match.start > last) out.add(TextSpan(text: line.substring(last, match.start), style: base));
        final open = caret >= match.start && caret <= match.end;
        final aside = open ? mark : base.merge(_hidden);
        out
          ..add(TextSpan(text: line.substring(match.start, match.shownStart), style: aside))
          ..add(TextSpan(text: line.substring(match.shownStart, match.shownEnd), style: base.merge(_link)))
          ..add(TextSpan(text: line.substring(match.shownEnd, match.end), style: aside));
        last = match.end;
        continue;
      }
      match as RegExpMatch;
      if (match.start > last) out.add(TextSpan(text: line.substring(last, match.start), style: base));
      final kind = inlineMarkOf(match);
      final width = kind.width;
      final inner = switch (kind.style) {
        MarkupStyle.bold => const TextStyle(fontWeight: FontWeight.w700),
        MarkupStyle.italic => const TextStyle(fontStyle: FontStyle.italic),
        MarkupStyle.strike => const TextStyle(decoration: TextDecoration.lineThrough),
        // подложка как у кода на странице: поле правки само цвета containerHigh
        _ => TextStyle(fontFamily: 'monospace', backgroundColor: Tokens.containerLowest),
      };
      final whole = match.group(0)!;
      // знаки видны, пока курсор в куске или у его края: видно, куда ляжет буква
      final edge = caret >= match.start && caret <= match.end ? mark : base.merge(_hidden);
      out.add(TextSpan(text: whole.substring(0, width), style: edge));
      // жирный, курсив и зачёркнутый вкладываются: внутри снова разметка («~~_**слово**_~~»)
      if (kind.nests) {
        _marks(whole.substring(width, whole.length - width), start < 0 ? -1 : start + match.start + width, base.merge(inner), out);
      } else {
        out.add(TextSpan(text: whole.substring(width, whole.length - width), style: base.merge(inner)));
      }
      out.add(TextSpan(text: whole.substring(whole.length - width), style: edge));
      last = match.end;
    }
    if (last < line.length) out.add(TextSpan(text: line.substring(last), style: base));
  }

  static int _startOf(Object token) => token is WikiPiece ? token.start : (token as RegExpMatch).start;

  /// Спрятанные знаки ссылки: в поле они есть, на экране не занимают места.
  static const _hidden = TextStyle(fontSize: 0.01, color: Colors.transparent, letterSpacing: 0);

  TextStyle get _link => TextStyle(fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: Tokens.onSurface);
}
