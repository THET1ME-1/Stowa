import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/sheet_options.dart';
import '../../l10n/app_localizations.dart';
import '../../core/theme/text_colors.dart' show highlightDefault;
import '../../domain/note_blocks.dart' show TableAlign;
import '../item/note_body.dart' show headingSize;
import 'inline_marks.dart';
import 'markdown_edit.dart';
import 'text_color_sheet.dart';
import 'math_edit.dart' show mathAround;

/// Полоса разметки: заголовок, жирный, курсив, зачёркнутый, список, чек-лист, цитата, код.
/// Одна и та же в строке на весь экран и в правке заметки. С [undo] — ещё «Отменить» и «Вернуть».
class MarkdownBar extends StatelessWidget {
  const MarkdownBar({super.key, required this.onAction, this.onLineFormat, this.onTransform, this.undo, this.field});

  final ValueChanged<MarkdownAction> onAction;

  /// Значок строки на все выделенные строки: кнопка заголовка спрашивает уровень, рядом —
  /// нумерованный список. Без него заголовок — сразу первого уровня.
  final ValueChanged<LineFormat>? onLineFormat;

  /// Правка выделенного по выбору в окне: цвет текста и маркер.
  final ValueChanged<TextEditingValue Function(TextEditingValue value)>? onTransform;
  final UndoHistoryController? undo;

  /// Поле, которое правит полоса: курсор в формуле — первой кнопкой «к следующему полю».
  final TextEditingController? field;

  // курсор вошёл в формулу или вышел из неё — полоса пересобирается
  @override
  Widget build(BuildContext context) => field == null ? _bar(context) : ListenableBuilder(listenable: field!, builder: (context, _) => _bar(context));

  Widget _bar(BuildContext context) {
    final l = L.of(context);
    // включённое под курсором светится: знаков пустой пары в поле не видно, видно здесь
    final on = field == null ? const <MarkdownAction>{} : activeMarks(field!.value);
    final colors = field == null || !field!.value.selection.isValid ? const <MarkLayer>[] : marksAround(field!.text, field!.selection.start, field!.selection.end);
    bool colored(bool Function(String open) test) => colors.any((layer) => layer.action == null && test(layer.open));
    Widget button(String icon, String tooltip, VoidCallback? onTap, {bool active = false}) => IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      isSelected: active,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        fixedSize: const Size(30, 40),
        minimumSize: const Size(30, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        foregroundColor: active ? Tokens.onAccent : Tokens.onSurface,
        disabledForegroundColor: Tokens.muted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      // подложка уже самой кнопки: соседние включённые не слипаются
      icon: Container(
        width: 27,
        height: 34,
        alignment: Alignment.center,
        decoration: active ? BoxDecoration(color: Tokens.accent, borderRadius: BorderRadius.circular(10)) : null,
        child: Icon(symbolIcon(icon), size: 21),
      ),
    );
    final divider = SizedBox(height: 22, child: VerticalDivider(width: 1, thickness: 1, color: Tokens.outline));
    List<Widget> history(UndoHistoryValue value) => [
      divider,
      button('undo', l.mdUndo, value.canUndo ? undo!.undo : null),
      button('redo', l.mdRedo, value.canRedo ? undo!.redo : null),
    ];
    final value = field?.value;
    final inMath = value != null && value.selection.isValid && mathAround(value.text, value.selection.extentOffset) != null;
    Widget row(List<Widget> tail) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // в формуле нужнее всего «дальше»: из числителя в знаменатель, из скобки — за неё
        if (inMath) ...[button('keyboard_tab', l.mdMathNext, () => onAction(MarkdownAction.mathNext)), divider],
        button('format_h1', l.mdHeading, () async {
          final format = onLineFormat;
          if (format == null) return onAction(MarkdownAction.heading);
          final value = field?.value;
          final picked = await pickHeading(context, value == null || !value.selection.isValid ? null : lineFormatAt(value.text, value.selection.start));
          if (picked != null) format(picked);
        }),
        button('format_bold', l.mdBold, () => onAction(MarkdownAction.bold), active: on.contains(MarkdownAction.bold)),
        button('format_italic', l.mdItalic, () => onAction(MarkdownAction.italic), active: on.contains(MarkdownAction.italic)),
        button('format_strikethrough', l.mdStrike, () => onAction(MarkdownAction.strike), active: on.contains(MarkdownAction.strike)),
        if (onTransform case final transform?) ...[
          button('format_color_text', l.mdTextColor, () async {
            final color = await pickTextColor(context, background: false);
            if (color != null) transform((value) => applyTextColor(value, color == colorNone ? null : color));
          }, active: colored((open) => open.startsWith('<span'))),
          // жёлтый маркер — просто ==…==, как в Obsidian без настроек
          button('ink_highlighter', l.mdHighlight, () async {
            final color = await pickTextColor(context, background: true);
            if (color == null) return;
            transform((value) => color == colorNone ? applyMark(value, null, remove: true) : applyMark(value, color == highlightDefault ? null : color));
          }, active: colored((open) => !open.startsWith('<span'))),
        ],
        divider,
        button('format_list_bulleted', l.mdBullets, () => onAction(MarkdownAction.bullets)),
        if (onLineFormat case final format?) button('format_list_numbered', l.mdNumbered, () => format(LineFormat.numbered)),
        if (onTransform case final transform?)
          button('format_align_center', l.mdAlign, () async {
            final value = field?.value;
            final align = await pickAlign(context, value == null || !value.selection.isValid ? TableAlign.left : alignAt(value.text, value.selection.start));
            if (align != null) transform((value) => applyAlign(value, align));
          }),
        button('check_box', l.mdChecklist, () => onAction(MarkdownAction.checklist)),
        button('format_quote', l.mdQuote, () => onAction(MarkdownAction.quote)),
        button('code', l.mdCode, () => onAction(MarkdownAction.code), active: on.contains(MarkdownAction.code)),
        button('functions', l.mdMath, () => onAction(MarkdownAction.math), active: on.contains(MarkdownAction.math)),
        // [[ ]] с курсором внутри: сразу появляется список заметок
        button('add_link', l.linkAdd, () => onAction(MarkdownAction.link)),
        ...tail,
      ],
    );
    // кнопки расходятся по всей ширине, а на узком экране листаются
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: undo == null ? row(const []) : ValueListenableBuilder(valueListenable: undo!, builder: (context, value, _) => row(history(value))),
          ),
        ),
      ),
    );
  }
}

/// Уровень заголовка: «Обычный текст» и «Заголовок 1»…«Заголовок 6», каждый своим размером;
/// у строки с курсором её уровень отмечен.
Future<LineFormat?> pickHeading(BuildContext context, LineFormat? current) {
  final l = L.of(context);
  return showOptionsSheetWith<LineFormat>(
    context,
    (sheet) => SheetOptionsBody(
      title: l.mdHeading,
      children: [
        SheetOption(key: const ValueKey('heading-0'), title: l.mdParagraph, mark: 'Aa', selected: current == LineFormat.paragraph, onTap: () => Navigator.pop(sheet, LineFormat.paragraph)),
        for (var level = 1; level <= 6; level++)
          SheetOption(
            key: ValueKey('heading-$level'),
            title: l.mdHeadingLevel(level),
            titleSize: headingSize(level),
            mark: 'H$level',
            selected: current == LineFormat.values[LineFormat.h1.index + level - 1],
            onTap: () => Navigator.pop(sheet, LineFormat.values[LineFormat.h1.index + level - 1]),
          ),
      ],
    ),
  );
}

/// Выравнивание строки: слева, по центру, справа; у строки с курсором её выравнивание отмечено.
Future<TableAlign?> pickAlign(BuildContext context, TableAlign current) {
  final l = L.of(context);
  return showOptionsSheetWith<TableAlign>(
    context,
    (sheet) => SheetOptionsBody(
      title: l.mdAlign,
      top: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
        child: Text(l.alignHint, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Tokens.muted)),
      ),
      children: [
        for (final (align, icon, title) in [
          (TableAlign.left, 'format_align_left', l.alignLeft),
          (TableAlign.center, 'format_align_center', l.alignCenter),
          (TableAlign.right, 'format_align_right', l.alignRight),
        ])
          SheetOption(key: ValueKey('align-${align.name}'), title: title, icon: icon, selected: current == align, onTap: () => Navigator.pop(sheet, align)),
      ],
    ),
  );
}
