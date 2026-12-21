import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/text_colors.dart';
import '../../core/theme/tokens.dart';
import '../../domain/note_blocks.dart';
import '../../domain/note_links.dart' show noteLinkScheme;
import 'code_block_view.dart';
import 'html_block_view.dart';
import 'math_view.dart';

const _markWidth = 32.0;
// узкий пробел: поля подложки строчного кода
const _thinSpace = '\u2009';

/// Размер заголовка уровня 1–6: по убыванию, первый — чуть меньше заголовка самой заметки
/// (25). Тот же размер у заголовка в правке и в выборе уровня.
double headingSize(int level) => const [22.0, 20.0, 18.0, 17.0, 16.0, 15.0][(level - 1).clamp(0, 5)];

/// Текст заметки на странице вещи: абзацы, заголовки, списки, галочки, цитаты.
/// Касание по тексту открывает правку, по галочке — отмечает дело, по ссылке — открывает её.
class NoteBody extends StatelessWidget {
  const NoteBody({super.key, required this.blocks, required this.onToggle, required this.onEdit, required this.onLink, this.image, this.chart, this.sliver = false});

  final List<NoteBlock> blocks;

  /// Слоем прокрутки (`SliverList`), а не колонкой: длинная заметка верстает только видимые
  /// блоки. Колонкой конспект в 40 тысяч знаков верстался весь при открытии — на телефоне
  /// секунду и больше в потоке, через который идёт клавиатура (тестировщик 23.11: «клавиатура
  /// дёргано открывается и закрывается»).
  final bool sliver;
  final ValueChanged<int> onToggle;
  final VoidCallback onEdit;
  final ValueChanged<String> onLink;

  /// Картинка между абзацами по имени из `![[имя]]`. Нет — тихая плашка с именем файла.
  final Widget Function(String name)? image;

  /// График по записям из заметок. Нет — его место пустое.
  final Widget Function(ChartBlock chart)? chart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final body = text.bodyLarge!.copyWith(fontSize: 16, height: 1.55, color: Tokens.onSurface);
    final children = <Widget>[];
    NoteBlock? previous;
    for (final block in blocks) {
      // между абзацами воздух, пункты одного списка держатся вместе
      final listy = block is BulletBlock || block is NumberedBlock || block is CheckBlock;
      final wasListy = previous is BulletBlock || previous is NumberedBlock || previous is CheckBlock;
      final gap = previous == null ? 0.0 : (listy && wasListy ? 2.0 : (block is HeadingBlock ? 20.0 : 12.0));
      // воздух сверху у самого блока: в слое прокрутки блок — отдельный ребёнок
      final shown = _block(context, block, body);
      children.add(gap == 0 ? shown : Padding(padding: EdgeInsets.only(top: gap), child: shown));
      previous = block;
    }
    if (sliver) return SliverList.list(children: children);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  Widget _block(BuildContext context, NoteBlock block, TextStyle body) {
    final text = Theme.of(context).textTheme;
    Widget line(String value, {TextStyle? style, TableAlign align = TableAlign.left}) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onEdit,
      child: SizedBox(
        width: double.infinity,
        child: RichLine(
          text: value,
          style: style ?? body,
          onLink: onLink,
          textAlign: switch (align) {
            TableAlign.center => TextAlign.center,
            TableAlign.right => TextAlign.right,
            TableAlign.left => TextAlign.start,
          },
        ),
      ),
    );
    Widget marked(Widget mark, String value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // одна колонка для точки, номера и галочки: текст пунктов начинается ровно
        SizedBox(width: _markWidth, child: mark),
        Expanded(child: line(value)),
      ],
    );
    return switch (block) {
      ParagraphBlock(:final text, :final align) => line(text, align: align),
      HeadingBlock(:final level, text: final value, :final align) => line(
        align: align,
        value,
        style: (level == 1 ? text.titleLarge! : text.titleMedium!).copyWith(
          fontFamily: 'Unbounded',
          fontWeight: FontWeight.w700,
          fontSize: headingSize(level),
          height: 1.3,
          color: Tokens.onSurface,
        ),
      ),
      BulletBlock(text: final value) => marked(
        Padding(
          padding: const EdgeInsets.only(top: 10, left: 6),
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(width: 6, height: 6, decoration: BoxDecoration(color: Tokens.onSurfaceVariant, shape: BoxShape.circle)),
          ),
        ),
        value,
      ),
      NumberedBlock(:final number, text: final value) => marked(
        Text('$number.', style: body.copyWith(color: Tokens.muted, fontFeatures: const [FontFeature.tabularFigures()])),
        value,
      ),
      CheckBlock(text: final value, :final done, line: final index) => InkWell(
        onTap: () => onToggle(index),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _markWidth,
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Icon(symbolIcon(done ? 'check_box' : 'check_box_outline_blank', filled: done), size: 22, color: done ? Tokens.accent : Tokens.onSurfaceVariant),
                  ),
                ),
              ),
              Expanded(
                child: RichLine(
                  text: value,
                  style: body.copyWith(color: done ? Tokens.muted : Tokens.onSurface, decoration: done ? TextDecoration.lineThrough : null, decorationColor: Tokens.muted),
                  onLink: onLink,
                ),
              ),
            ],
          ),
        ),
      ),
      ImageBlock(:final name) => image?.call(name) ?? MissingImage(name: name),
      CodeBlock(:final code, :final language) => CodeBlockView(code: code, language: language, onTap: onEdit),
      // титульный лист и прочий HTML — движком браузера с CSS хранилища, как в Obsidian
      HtmlBlock(:final source) => HtmlBlockView(source: source, onTap: onEdit),
      ChartBlock() => chart?.call(block) ?? const SizedBox.shrink(),
      MathBlock(:final tex) => MathBlockView(tex: tex, onTap: onEdit),
      TableBlock() => NoteTable(table: block, body: body, onEdit: onEdit, onLink: onLink),
      // текст внутри выноски — те же блоки и те же касания, что у всей заметки
      CalloutBlock() => CalloutView(
        block: block,
        body: body,
        onEdit: onEdit,
        onLink: onLink,
        inner: (blocks) => NoteBody(blocks: blocks, onToggle: onToggle, onEdit: onEdit, onLink: onLink, image: image, chart: chart),
      ),
      QuoteBlock(text: final value) => GestureDetector(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(Radii.tile)),
          child: RichLine(text: value, style: body.copyWith(color: Tokens.onSurfaceVariant), onLink: onLink),
        ),
      ),
    };
  }
}

/// Таблица Markdown на странице заметки: шапка жирным, строки через тонкую черту, столбцы
/// по ширине содержимого и выравниванию из строки разделителя. Широкая листается вбок,
/// страница под ней не ломается. Ячейки — со строчной разметкой и ссылками.
class NoteTable extends StatelessWidget {
  const NoteTable({super.key, required this.table, required this.body, required this.onEdit, required this.onLink});

  final TableBlock table;
  final TextStyle body;
  final VoidCallback onEdit;
  final ValueChanged<String> onLink;

  @override
  Widget build(BuildContext context) {
    final style = body.copyWith(fontSize: 15, height: 1.4);
    final line = BorderSide(color: Tokens.outline.withValues(alpha: 0.5));
    Widget cell(String value, int column, {bool head = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Align(
        alignment: switch (table.aligns[column]) {
          TableAlign.left => Alignment.centerLeft,
          TableAlign.center => Alignment.center,
          TableAlign.right => Alignment.centerRight,
        },
        widthFactor: 1,
        child: ConstrainedBox(
          // длинная ячейка переносится, а не растягивает столбец на весь экран
          constraints: const BoxConstraints(maxWidth: 320),
          child: RichLine(text: value, style: head ? style.copyWith(fontWeight: FontWeight.w700) : style, onLink: onLink),
        ),
      ),
    );

    return GestureDetector(
      onTap: onEdit,
      child: Container(
        key: const ValueKey('note-table'),
        decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(Radii.tile)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: line),
            children: [
              TableRow(
                decoration: BoxDecoration(color: Tokens.containerHigh),
                children: [for (final (column, value) in table.header.indexed) cell(value, column, head: true)],
              ),
              for (final row in table.rows) TableRow(children: [for (final (column, value) in row.indexed) cell(value, column)]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Значок и цвет вида выноски, как у Obsidian: синие заметка, сведения и дела, бирюзовые
/// кратко и совет, зелёный успех, жёлтый вопрос, оранжевое предупреждение, красные сбой,
/// опасность и ошибка, фиолетовый пример. Цвета — из палитры папок, цитата — без цвета.
(String icon, String? color) _calloutLook(CalloutKind kind) => switch (kind) {
  CalloutKind.note => ('edit', 'blue'),
  CalloutKind.abstract => ('assignment', 'teal'),
  CalloutKind.info => ('info', 'sky'),
  CalloutKind.todo => ('check_circle', 'blue'),
  CalloutKind.tip => ('local_fire_department', 'teal'),
  CalloutKind.success => ('check', 'mint'),
  CalloutKind.question => ('help', 'amber'),
  CalloutKind.warning => ('warning', 'tangerine'),
  CalloutKind.failure => ('close', 'coral'),
  CalloutKind.danger => ('bolt', 'coral'),
  CalloutKind.bug => ('bug_report', 'coral'),
  CalloutKind.example => ('list', 'violet'),
  CalloutKind.quote => ('format_quote', null),
};

/// Выноска Obsidian на странице заметки: подложка в цвет вида, значок и заголовок, ниже текст.
/// Сворачиваемая (`-`, `+`) раскрывается касанием заголовка, мягко, без рывка.
class CalloutView extends StatefulWidget {
  const CalloutView({super.key, required this.block, required this.body, required this.onEdit, required this.onLink, required this.inner});

  final CalloutBlock block;
  final TextStyle body;
  final VoidCallback onEdit;
  final ValueChanged<String> onLink;
  final Widget Function(List<NoteBlock> blocks) inner;

  @override
  State<CalloutView> createState() => _CalloutViewState();
}

class _CalloutViewState extends State<CalloutView> {
  late bool _open = widget.block.fold != '-';

  @override
  Widget build(BuildContext context) {
    final block = widget.block;
    final (icon, key) = _calloutLook(block.kind);
    final hue = key == null ? null : FolderPalette.colors[key];
    final ink = hue == null ? Tokens.onSurfaceVariant : FolderPalette.ink(hue);
    final foldable = block.fold != null;
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(symbolIcon(icon, filled: true), size: 20, color: ink)),
        const SizedBox(width: 10),
        Expanded(
          child: RichLine(text: block.shownTitle, style: widget.body.copyWith(fontWeight: FontWeight.w700, color: ink), onLink: widget.onLink),
        ),
        if (foldable)
          AnimatedRotation(
            turns: _open ? 0 : -0.25,
            duration: Motion.medium,
            curve: Motion.emphasized,
            child: Icon(symbolIcon('expand_more'), size: 22, color: ink),
          ),
      ],
    );
    return Container(
      key: ValueKey('callout-${block.kind.name}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(color: hue == null ? Tokens.container : FolderPalette.tint(hue, 0.14), borderRadius: BorderRadius.circular(Radii.tile)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: foldable ? () => setState(() => _open = !_open) : widget.onEdit,
            child: header,
          ),
          AnimatedSize(
            duration: Motion.medium,
            curve: Motion.emphasized,
            alignment: Alignment.topCenter,
            child: _open && block.blocks.isNotEmpty
                ? Padding(padding: const EdgeInsets.only(top: 8), child: widget.inner(block.blocks))
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Картинка из текста, которой нет среди вложений (ещё копируется или файл убрали):
/// значок и имя файла, текст вокруг не прыгает.
class MissingImage extends StatelessWidget {
  const MissingImage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.tile)),
      child: Row(
        children: [
          Icon(symbolIcon('image'), size: 20, color: Tokens.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(name.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Tokens.muted)),
          ),
        ],
      ),
    );
  }
}

/// Строка со строчной разметкой: жирный, курсив, зачёркнутый, код, живые ссылки.
class RichLine extends StatefulWidget {
  const RichLine({super.key, required this.text, required this.style, required this.onLink, this.textAlign = TextAlign.start});

  final String text;
  final TextStyle style;
  final ValueChanged<String> onLink;
  final TextAlign textAlign;

  @override
  State<RichLine> createState() => _RichLineState();
}

class _RichLineState extends State<RichLine> {
  final _taps = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final tap in _taps) {
      tap.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
    final spans = <InlineSpan>[];
    for (final piece in parseInline(widget.text)) {
      // формула $…$ — в строке по базовой линии текста
      if (piece.math) {
        spans.add(WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: inlineMath(piece.text, widget.style)));
        continue;
      }
      final url = piece.url;
      TapGestureRecognizer? tap;
      if (url != null) {
        tap = TapGestureRecognizer()..onTap = () => widget.onLink(url);
        _taps.add(tap);
      }
      // [[заметка]] полужирная: видно, что это ссылка на свою заметку, а не на сайт
      final note = url != null && url.startsWith(noteLinkScheme);
      // строчный код: поля подложки — узкий пробел основного шрифта (в моноширинном он
      // шириной в целую букву), чтобы подложка не липла к буквам
      final margin = piece.code ? TextSpan(text: _thinSpace, style: TextStyle(backgroundColor: Tokens.containerLowest)) : null;
      // цвет и маркер — под тему: оттенок тот же, читается на любом фоне
      final marked = piece.mark != null || piece.highlight;
      final fill = marked ? markFill(piece.mark == null ? highlightDefault : Color(piece.mark!), Tokens.container, Tokens.onSurface) : null;
      final ink = piece.color == null ? null : textInk(Color(piece.color!), fill ?? Tokens.container);
      spans.add(
        TextSpan(
          text: piece.text,
          recognizer: tap,
          style: TextStyle(
            fontWeight: piece.bold ? FontWeight.w700 : (note ? FontWeight.w600 : null),
            fontStyle: piece.italic ? FontStyle.italic : null,
            decoration: piece.strike ? TextDecoration.lineThrough : (url != null ? TextDecoration.underline : null),
            decorationColor: url != null ? Tokens.onSurfaceVariant : null,
            fontFamily: piece.code ? 'monospace' : null,
            color: ink,
            // та же подложка, что у блоков кода: на карточке текста она видна в обеих темах
            backgroundColor: piece.code ? Tokens.containerLowest : fill,
          ),
        ),
      );
      if (margin != null) {
        spans.insert(spans.length - 1, margin);
        spans.add(margin);
      }
    }
    return Text.rich(TextSpan(style: widget.style, children: spans), textAlign: widget.textAlign);
  }
}
