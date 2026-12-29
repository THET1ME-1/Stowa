import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../charts/chart_view.dart' show ChartMini;
import '../../domain/chart.dart' show chartsIn;
import '../../core/fs/paths.dart' as p;

import '../../core/haptics.dart';
import '../../core/widgets/file_count_badge.dart';
import '../../core/widgets/file_picture.dart';
import '../../core/format/reminder_format.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/shapes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/marked_text.dart';
import '../../core/widgets/motion_bits.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/shape_badge.dart';
import '../../data/providers.dart' show foldersProvider;
import '../../data/repositories/items_repository.dart';
import '../../data/settings_repository.dart' show HomeLayout;
import '../../domain/item_kind.dart';
import '../../domain/item_title.dart' show titleIsFirstLine;
import '../../domain/note_links.dart' show shownTitle;
import '../../domain/models.dart';
import '../../domain/note_blocks.dart';
import '../../l10n/app_localizations.dart';
import '../item/adult_veil.dart';
import '../item/copying_bar.dart';
import '../item/note_selection.dart' show ChoiceMark, HomeSelection;
import 'feed_days.dart' show FeedDaySource;
import 'timeline_scrub.dart';

/// Ось ленты: по ней идёт пунктир, на ней точка в цвет папки.
const _rail = Space.screen + 6;

/// Полоса быстрой прокрутки у самого края, левее заголовков дней.
const _track = 10.0;

/// Отступ карточки заметки от края экрана: ось с точкой занимает узкую полосу слева.
const _indent = Space.screen + 22;

/// Точка заметки не выше уровня заголовка карточки.
const _dotTop = 18.0;

/// Точка у низа карточки — на уровне строки с меткой и временем.
const _dotBottom = 22.0;

/// Фото в ленте не выше этого: лента листается быстро, а целиком оно на странице заметки.
const _photoMax = 220.0;

/// Стикеры показывают больше, чем строка ленты: колонки получают разную высоту, как на сайте.
const _stickerLines = 6;
const _stickerPhotoMax = 280.0;

/// С этой ширины ленты заметки идут по две в ряд: раскрытый iPhone Duo (669 точек), планшет
/// в телефонном виде. Сложенный Duo (382 под ленту) и обычный iPhone — одной колонкой.
const pairFrom = 600.0;

/// Промежуток между двумя карточками ряда.
const _pairGap = 10.0;

/// Сколько карточка показывает: на телефоне — две строки и фото до 220, в плитке
/// широкого экрана больше. Короткая заметка остаётся низкой, длинная растёт: колонки
/// получают разную высоту, как в Pinterest.
class CardDepth extends InheritedWidget {
  const CardDepth({super.key, required this.lines, required this.photoMax, this.stacked = false, required super.child});

  final int lines;
  final double photoMax;

  /// Узкая колонка (стикеры на телефоне): обложка ссылки и файла сверху, а не сбоку.
  final bool stacked;

  static CardDepth? _of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<CardDepth>();

  static int linesOf(BuildContext context) => _of(context)?.lines ?? _excerptLines;

  static double photoMaxOf(BuildContext context) => _of(context)?.photoMax ?? _photoMax;

  static bool stackedOf(BuildContext context) => _of(context)?.stacked ?? false;

  @override
  bool updateShouldNotify(CardDepth old) => old.lines != lines || old.photoMax != photoMax || old.stacked != stacked;
}

/// Сколько строк текста видно на карточке; целиком заметку читают на её странице.
const _excerptLines = 2;

const _cardRadius = 24.0;

/// Лента главной: последние заметки по дням, точки в цвет папок на пунктирной оси слева, как в дневнике.
/// Заметку видно целиком, пункты списка отмечаются прямо здесь.
class NoteTimeline extends StatefulWidget {
  const NoteTimeline({
    super.key,
    required this.items,
    this.pinned = const [],
    required this.filesRoot,
    required this.now,
    this.aiSorting = false,
    this.bottomInset = 0,
    this.selectedId,
    this.layout = HomeLayout.timeline,
    this.replies = true,
    this.selection,
    required this.onOpen,
    required this.onMove,
    required this.onAct,
    required this.onToggle,
  });

  final List<ItemCard> items;

  /// Стикеры в две колонки с осью прокрутки справа или лента с осью и точками слева.
  final HomeLayout layout;

  /// Чат: подписи под заметками, куда Stowa их положила («Оформление → Чат с собой»).
  final bool replies;

  /// Заметка, открытая рядом с лентой (раскрытый iPhone Duo): её карточка обведена.
  final String? selectedId;

  /// Закреплённые: своим блоком над днями, у карточки вместо часа — день записи.
  final List<ItemCard> pinned;

  /// Сколько закрывает строка ввода над системной полосой снизу: точка заметки держится над ней.
  /// Полосу точки и полоса прокрутки добавляют сами: она меняется на первых кадрах выезда
  /// клавиатуры, и лента от неё пересобиралась бы целиком.
  final double bottomInset;
  final Directory filesRoot;
  final DateTime now;

  /// Ключ ИИ работает: заметки без папки в очереди подписаны «разбираю», а не «Без папки».
  final bool aiSorting;
  final ValueChanged<ItemCard> onOpen;

  /// Касание метки папки: переложить.
  final ValueChanged<ItemCard> onMove;

  /// Меню действий: правый щелчок, а без [selection] и долгое нажатие.
  final ValueChanged<ItemCard> onAct;

  /// Выбор нескольких: долгое нажатие начинает его, дальше касание отмечает, а не открывает.
  final HomeSelection? selection;

  /// Касание пункта списка: номер строки в тексте заметки.
  final void Function(ItemCard item, int line) onToggle;

  @override
  State<NoteTimeline> createState() => NoteTimelineState();
}

/// Сколько закреплённых видно сразу; остальные — по «Ещё N», чтобы лента не уезжала вниз.
const pinnedShown = 3;

class NoteTimelineState extends State<NoteTimeline> implements FeedDaySource {
  /// Прокрутка, в которой стоит лента.
  @override
  ScrollPosition? get feedPosition => Scrollable.maybeOf(context)?.position;

  /// Дни ленты от нового к старому и смещение прокрутки, при котором заголовок дня стоит на
  /// [line] точек ниже верха прокрутки (под каруселью дней). Смещение не дальше конца ленты:
  /// последние дни до верха не доезжают. Пустой список — лента ещё не разложена.
  @override
  List<({DateTime day, double offset})> dayOffsets(double line) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || !position.hasContentDimensions) return const [];
    final days = <({DateTime day, double offset})>[];
    // чат листается от низа: день встаёт к верхнему краю переписки, это дальний край прокрутки,
    // и опустить его на [line] — прибавить, а не вычесть
    final chat = widget.layout == HomeLayout.chat;
    for (final (day, _) in _days()) {
      final box = _dayKeys[day]?.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return const [];
      // место дня во всей прокрутке, а не на экране: на кадре прокрутки экранные места ещё
      // прошлого кадра, а смещение уже новое — дни уезжали на величину прокрутки
      final reveal = RenderAbstractViewport.maybeOf(box)?.getOffsetToReveal(box, chat ? 1 : 0).offset;
      if (reveal == null) return const [];
      // без обрезки по краям прокрутки: её делает связь (`FeedDays`) — со сдвигом заметок
      // ей нужно и место за краем
      days.add((day: day, offset: chat ? reveal + line : reveal - line));
    }
    return days;
  }

  /// Прокрутить ленту к дню [day]: его заголовок встаёт под строку состояния. false — дня в
  /// ленте нет (она держит последние 20 заметок), тогда мини-календарь ищет его в строке.
  bool showDay(DateTime day) {
    final box = _dayKeys[day]?.currentContext?.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    final view = scrollable?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || scrollable == null || view is! RenderBox) return false;
    // чат листается от низа: день встаёт к верхнему краю переписки
    if (widget.layout == HomeLayout.chat) {
      final context = _dayKeys[day]!.currentContext!;
      Scrollable.ensureVisible(context, alignment: 1, duration: Motion.long, curve: Motion.emphasized).ignore();
      return true;
    }
    final position = scrollable.position;
    final top = box.localToGlobal(Offset.zero, ancestor: view).dy;
    final inset = context.getInheritedWidgetOfExactType<MediaQuery>()?.data.padding.top ?? 0;
    final target = (position.pixels + top - inset - 8).clamp(position.minScrollExtent, position.maxScrollExtent);
    position.animateTo(target, duration: Motion.long, curve: Motion.emphasized).ignore();
    return true;
  }

  // заметки, которые уже были на экране: им въезжать не нужно
  late final Set<String> _seen = {for (final item in [...widget.pinned, ...widget.items]) item.id};
  var _allPinned = false;

  // места точек и дней: по ним полоса быстрой прокрутки снимает карту ленты
  final _dotKeys = <String, GlobalKey>{};
  final _dayKeys = <DateTime, GlobalKey>{};
  final _pinnedKey = GlobalKey();

  /// Видимость настоящей оси: гаснет, пока её место занимает полоса.
  final _railFade = ValueNotifier<double>(1);

  // ось, ставшая полосой: слой поверх экрана и палец, который её ведёт
  OverlayEntry? _scrub;
  ScrubSession? _session;

  /// Заметки идут от новых к старым: день начинается, когда меняется дата.
  List<(DateTime, List<ItemCard>)> _days() {
    final days = <(DateTime, List<ItemCard>)>[];
    for (final item in widget.items) {
      final at = item.createdAt;
      final day = DateTime(at.year, at.month, at.day);
      if (days.isEmpty || days.last.$1 != day) days.add((day, []));
      days.last.$2.add(item);
    }
    return days;
  }

  @override
  void didUpdateWidget(NoteTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    // подгруженные снизу старые заметки не въезжают: въезжает только новое сверху, иначе
    // при подгрузке выросли бы разом все старые дни и лента уехала посреди прыжка карусели
    if (oldWidget.items.isEmpty) return;
    final oldest = oldWidget.items.last.createdAt;
    for (final item in widget.items) {
      if (item.createdAt.isBefore(oldest)) _seen.add(item.id);
    }
  }

  /// Закреплённые с отметкой в ключе: заметка может быть и среди закреплённых, и в своём дне.
  GlobalKey _dotKey(ItemCard item, bool dated) => _dotKeys.putIfAbsent('${dated ? 'pin' : 'day'}-${item.id}', GlobalKey.new);

  @override
  void dispose() {
    if (_scrub case final entry?) _drop(entry);
    _railFade.dispose();
    super.dispose();
  }

  void _drop(OverlayEntry entry) {
    if (_scrub == entry) {
      _scrub = null;
      _session = null;
      _railFade.value = 1;
    }
    entry
      ..remove()
      ..dispose();
  }

  /// Снимок ленты на миг удержания: где каждая точка и каждый день во всей прокрутке.
  ScrubMap? _map(RenderBox overlay) {
    final scrollable = Scrollable.maybeOf(context);
    final view = scrollable?.context.findRenderObject();
    final self = context.findRenderObject();
    if (scrollable == null || view is! RenderBox || self is! RenderBox) return null;
    final position = scrollable.position;
    final viewTop = view.localToGlobal(Offset.zero, ancestor: overlay).dy;
    double content(RenderBox box) => box.localToGlobal(Offset.zero, ancestor: overlay).dy - viewTop + position.pixels;
    final l = L.of(context);
    final marks = <ScrubMark>[];
    void mark(ItemCard item, bool dated) {
      final box = _dotKeys['${dated ? 'pin' : 'day'}-${item.id}']?.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      marks.add((top: content(box), height: box.size.height, color: _dotColor(item)));
    }

    final sections = <ScrubSection>[];
    void section(GlobalKey key, String name, String date, List<ItemCard> items) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      sections.add((y: content(box), name: name, date: date, colors: [for (final item in items) _dotColor(item)]));
    }

    if (widget.pinned.isNotEmpty) section(_pinnedKey, l.homePinned, '', widget.pinned);
    for (final item in widget.pinned) {
      mark(item, true);
    }
    for (final (day, items) in _days()) {
      final (name, date) = dayLabel(l, day, widget.now);
      section(_dayKeys[day] ?? GlobalKey(), name, date, items);
      for (final item in items) {
        mark(item, false);
      }
    }
    // отступы читаются без подписки: снимок берётся на миг удержания, а подписка пересобирала бы
    // всю ленту на кадрах выезда клавиатуры
    final padding = context.getInheritedWidgetOfExactType<MediaQuery>()?.data.padding ?? EdgeInsets.zero;
    final lift = widget.bottomInset + padding.bottom;
    final viewBottom = viewTop + view.size.height;
    final trackTop = math.max(viewTop, padding.top) + 16;
    final trackBottom = viewBottom - lift - 16;
    if (trackBottom - trackTop < 120) return null;
    return ScrubMap(
      marks: marks,
      sections: sections,
      railX: self.localToGlobal(const Offset(_rail, 0), ancestor: overlay).dx,
      trackX: self.localToGlobal(const Offset(_track, 0), ancestor: overlay).dx,
      viewTop: viewTop,
      viewHeight: view.size.height,
      trackTop: trackTop,
      trackBottom: trackBottom,
      dotTop: _dotTop,
      dotBottom: _dotBottom,
      dotEdge: viewBottom - lift - _dotBottom,
    );
  }

  /// Палец задержался на оси: ось становится полосой, лента идёт за пальцем.
  void _scrubStart(LongPressStartDetails details) {
    final overlay = Overlay.maybeOf(context);
    final box = overlay?.context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (overlay == null || box is! RenderBox || position == null) return;
    final map = _map(box);
    if (map == null) return;
    if (_scrub case final old?) _drop(old);
    Haptics.longPress().ignore();
    final session = ScrubSession(box.globalToLocal(details.globalPosition).dy);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => TimelineScrubber(
        map: map,
        position: position,
        session: session,
        rail: _railFade,
        onGone: () {
          if (_scrub == entry) _drop(entry);
        },
      ),
    );
    _scrub = entry;
    _session = session;
    overlay.insert(entry);
  }

  void _scrubMove(LongPressMoveUpdateDetails details) {
    final box = Overlay.maybeOf(context)?.context.findRenderObject();
    if (box is RenderBox) _session?.move(box.globalToLocal(details.globalPosition).dy);
  }

  void _scrubEnd() {
    if (_session case final session? when !session.released) session.release();
  }

  bool get _stickers => widget.layout == HomeLayout.stickers;

  @override
  Widget build(BuildContext context) {
    // ширина ленты от клавиатуры не меняется: сборка внутри не повторяется на кадрах её выезда
    return LayoutBuilder(
      builder: (context, box) => widget.layout == HomeLayout.chat ? _chat(context, box.maxWidth) : _build(context, pairs: box.maxWidth >= pairFrom),
    );
  }

  /// Пузырь чата: хвостик внизу справа, у края, откуда пишут.
  static const _bubble = BorderRadius.only(
    topLeft: Radius.circular(_cardRadius),
    topRight: Radius.circular(_cardRadius),
    bottomLeft: Radius.circular(_cardRadius),
    bottomRight: Radius.circular(8),
  );

  /// Чат с собой: дни от старых к новым, заметки пузырями у правого края, под заметкой —
  /// что сделала Stowa: куда положила и когда напомнит. Список листается от строки ввода
  /// вверх (`reverse` у прокрутки главной), поэтому новое внизу, у пальца.
  Widget _chat(BuildContext context, double width) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final max = math.max(0.0, (width - Space.screen * 2) * 0.86);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (day, items) in _days().reversed) ...[
            _ChatDay(key: _dayKeys.putIfAbsent(day, GlobalKey.new), day: day, now: widget.now),
            for (final item in items.reversed)
              _Arrive(
                key: ValueKey(item.id),
                play: _seen.add(item.id),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: _bubbleWidth(context, item, max),
                          child: _card(item, radius: _bubble),
                        ),
                      ),
                      for (final (icon, reply) in _replies(l, item))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(symbolIcon(icon, filled: true), size: 15, color: Tokens.muted),
                              const SizedBox(width: 5),
                              Flexible(child: Text(reply, textAlign: TextAlign.center, style: text.labelMedium!.copyWith(fontSize: 12.5, color: Tokens.muted))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// Что Stowa ответила на заметку: куда положила (правилом, по похожим, ИИ). Разложенное
  /// руками — без строки: это сделал сам человек. Напоминание ответом не повторяется: оно
  /// пилюлей на самой карточке и в блоке напоминаний сверху, как в других видах (хозяин 06.12.2026)
  List<(String, String)> _replies(L l, ItemCard item) => [
    if (item.folderName case final folder? when widget.replies)
      ...switch (item.sortedBy) {
        SortedBy.rule => [(item.folderIcon ?? 'folder', l.chatFiledRule(folder))],
        SortedBy.similar => [(item.folderIcon ?? 'folder', l.chatFiledSimilar(folder))],
        SortedBy.ai => [(item.folderIcon ?? 'folder', l.chatFiledAi(folder))],
        _ => const <(String, String)>[],
      },
  ];

  /// Ширина пузыря: короткая заметка в одну строку — по тексту и меткам, как сообщение в
  /// мессенджере; всё, где есть текст ниже, фото, файл или список, — во всю ширину пузыря.
  double _bubbleWidth(BuildContext context, ItemCard item, double max) {
    final short = item.kind == ItemKind.note && item.thumbPath == null && !item.body.trim().contains('\n') && !item.title.contains('\n');
    if (!short) return max;
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context);
    double measure(String value, TextStyle style) =>
        (TextPainter(text: TextSpan(text: value, style: style), textDirection: Directionality.of(context), textScaler: scale, maxLines: 1)..layout()).width;
    final title = measure(shownTitle(item.title), _titleStyle(text));
    // метка папки (поля 9 и 11, значок 14 с щелью 5) и время рядом
    final label = item.folderName ?? l.folderNone;
    final marks = 9 + 14 + 5 + measure(label, text.labelMedium!.copyWith(fontSize: 12.5)) + 11 + 8 + measure(DateFormat.jm(l.localeName).format(item.createdAt), text.labelSmall!);
    return math.min(max, math.max(title, marks) + 34).clamp(math.min(140.0, max), max);
  }

  Widget _build(BuildContext context, {required bool pairs}) {
    final l = L.of(context);
    final days = _days();
    final pinned = widget.pinned;
    final hidden = pinned.length - pinnedShown;
    final stickers = _stickers;
    Widget group(List<ItemCard> items, {bool dated = false}) => stickers ? _stickerGroup(items, dated: dated) : _group(items, dated: dated, pairs: pairs);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pinned.isNotEmpty) ...[
          KeyedSubtree(key: _pinnedKey, child: const _PinnedHeader()),
          group(_allPinned || hidden <= 0 ? pinned : pinned.take(pinnedShown).toList(), dated: true),
          if (hidden > 0)
            Padding(
              padding: EdgeInsets.only(left: stickers ? Space.screen - 12 : _indent - 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('pinned-more'),
                  onPressed: () => setState(() => _allPinned = !_allPinned),
                  icon: Icon(symbolIcon(_allPinned ? 'expand_less' : 'expand_more'), size: 18),
                  label: Text(_allPinned ? l.homePinnedLess : l.homePinnedMore(hidden)),
                ),
              ),
            ),
        ],
        for (final (day, items) in days) ...[
          _DayHeader(key: _dayKeys.putIfAbsent(day, GlobalKey.new), day: day, now: widget.now),
          group(items),
        ],
      ],
    );
    // у стикеров оси нет: по дням листает карусель над лентой (хозяин 06.12.2026: «у нас уже
    // прокрутка через мини-календарь, убери справа от заметок пунктирную линию»)
    if (stickers) return column;
    // полоса у края, где ось: удержание превращает её в быструю прокрутку,
    // короткое касание и обычная прокрутка проходят сквозь неё к ленте
    return Stack(
      children: [
        _RailFade(fade: _railFade, child: column),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: _indent,
          child: RawGestureDetector(
            behavior: HitTestBehavior.translucent,
            gestures: {
              LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(duration: const Duration(milliseconds: 300), debugOwner: this),
                (recognizer) => recognizer
                  ..onLongPressStart = _scrubStart
                  ..onLongPressMoveUpdate = _scrubMove
                  ..onLongPressEnd = ((_) => _scrubEnd())
                  ..onLongPressCancel = _scrubEnd,
              ),
            },
          ),
        ),
      ],
    );
  }

  /// Карточки на пунктирной оси. [dated] — у карточки день записи, а не час: закреплённые не по дням.
  /// [pairs] — по две в ряд, слева направо и вниз; у ряда одна точка, в цвет левой заметки.
  Widget _card(ItemCard item, {bool dated = false, BorderRadius? radius}) {
    final selection = widget.selection;
    final selecting = selection?.active ?? false;
    void choose() => selection?.toggleNote(item);
    return ChoiceMark(
      selecting: selecting,
      selected: selection?.hasNote(item.id) ?? false,
      child: NoteCard(
        item: item,
        dated: dated,
        radius: radius,
        selected: item.id == widget.selectedId,
        filesRoot: widget.filesRoot,
        now: widget.now,
        aiSorting: widget.aiSorting,
        // пока идёт выбор, вся карточка с пунктами и меткой папки только отмечается
        onOpen: selecting ? choose : () => widget.onOpen(item),
        onMove: selecting ? choose : () => widget.onMove(item),
        onAct: selection == null ? () => widget.onAct(item) : choose,
        onMenu: selecting ? choose : () => widget.onAct(item),
        onToggle: (line) => selecting ? choose() : widget.onToggle(item, line),
      ),
    );
  }

  /// Стикеры дня в две колонки разной высоты, как на сайте, с полями экрана по обе стороны.
  Widget _stickerGroup(List<ItemCard> items, {bool dated = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, 10),
      child: CardDepth(
        lines: _stickerLines,
        photoMax: _stickerPhotoMax,
        stacked: true,
        child: _Masonry(
          children: [
            for (final item in items)
              _Arrive(
                key: ValueKey(item.id),
                play: _seen.add(item.id),
                child: KeyedSubtree(key: _dotKey(item, dated), child: _card(item, dated: dated)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _group(List<ItemCard> items, {bool dated = false, bool pairs = false}) {
    Widget card(ItemCard item) => _card(item, dated: dated);
    final rows = <List<ItemCard>>[
      if (pairs)
        for (var index = 0; index < items.length; index += 2) items.sublist(index, math.min(index + 2, items.length))
      else
        for (final item in items) [item],
    ];
    return Stack(
      children: [
        const Positioned(left: _rail - 0.75, top: _dotTop, bottom: 0, child: _DottedRail()),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in rows)
              _Arrive(
                key: ValueKey(row.map((item) => item.id).join('|')),
                // каждую заметку — в множество: сдвинутая в соседний ряд второй раз не въезжает
                play: [for (final item in row) _seen.add(item.id)].contains(true),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _Entry(
                    dotKey: _dotKey(row.first, dated),
                    // правая заметка ряда видна полосе быстрой прокрутки тем же местом
                    pairKey: row.length > 1 ? _dotKey(row.last, dated) : null,
                    item: row.first,
                    bottomInset: widget.bottomInset,
                    card: pairs ? _Pair(children: [for (final item in row) card(item)]) : card(row.first),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Две карточки ряда: каждая меряется по своей половине, потом обе встают высотой большей —
/// метки и время у обеих внизу на одной линии. Последняя без пары — тоже половина.
class _Pair extends MultiChildRenderObjectWidget {
  const _Pair({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPair();
}

class _PairData extends ContainerBoxParentData<RenderBox> {}

class _RenderPair extends RenderBox with ContainerRenderObjectMixin<RenderBox, _PairData>, RenderBoxContainerDefaultsMixin<RenderBox, _PairData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PairData) child.parentData = _PairData();
  }

  @override
  void performLayout() {
    final half = math.max(0.0, (constraints.maxWidth - _pairGap) / 2);
    // у карточки внутри LayoutBuilder: высоту по ширине узнаёт только настоящая раскладка
    var tallest = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: half), parentUsesSize: true);
      tallest = math.max(tallest, child.size.height);
    }
    var x = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child.size.height != tallest) child.layout(BoxConstraints.tightFor(width: half, height: tallest), parentUsesSize: true);
      (child.parentData! as _PairData).offset = Offset(x, 0);
      x += half + _pairGap;
    }
    size = constraints.constrain(Size(constraints.maxWidth, tallest));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}

/// Промежуток между стикерами по горизонтали и по вертикали.
const _stickerGap = 10.0;

/// Две колонки разной высоты: каждую карточку меряют по половине ширины и кладут в ту колонку,
/// что сейчас ниже. Колонки назначаются от старой заметки к новой — новая заметка не
/// перекладывает старые из колонки в колонку, — а показывается каждая колонка новыми сверху.
class _Masonry extends MultiChildRenderObjectWidget {
  const _Masonry({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMasonry();
}

class _MasonryData extends ContainerBoxParentData<RenderBox> {}

class _RenderMasonry extends RenderBox with ContainerRenderObjectMixin<RenderBox, _MasonryData>, RenderBoxContainerDefaultsMixin<RenderBox, _MasonryData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MasonryData) child.parentData = _MasonryData();
  }

  @override
  void performLayout() {
    // одна заметка за день — во всю ширину, на обе колонки: половина рядом с пустотой выглядела обрубком
    if (firstChild case final only? when childCount == 1) {
      only.layout(BoxConstraints.tightFor(width: constraints.maxWidth), parentUsesSize: true);
      (only.parentData! as _MasonryData).offset = Offset.zero;
      size = constraints.constrain(Size(constraints.maxWidth, only.size.height));
      return;
    }
    final half = math.max(0.0, (constraints.maxWidth - _stickerGap) / 2);
    final children = <RenderBox>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: half), parentUsesSize: true);
      children.add(child);
    }
    // дети идут от новых к старым: колонку назначаем с конца, с самой старой
    final column = List.filled(children.length, 0);
    final filled = [0.0, 0.0];
    for (var index = children.length - 1; index >= 0; index--) {
      final shorter = filled[0] <= filled[1] ? 0 : 1;
      column[index] = shorter;
      filled[shorter] += children[index].size.height + _stickerGap;
    }
    // в каждой колонке новые сверху
    final y = [0.0, 0.0];
    for (final (index, child) in children.indexed) {
      final side = column[index];
      (child.parentData! as _MasonryData).offset = Offset(side * (half + _stickerGap), y[side]);
      y[side] += child.size.height + _stickerGap;
    }
    final height = math.max(0.0, math.max(y[0], y[1]) - _stickerGap);
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}

/// «Закреплено» над закреплёнными, тем же кеглем, что дни, со значком булавки.
class _PinnedHeader extends StatelessWidget {
  const _PinnedHeader();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      key: const ValueKey('pinned-header'),
      padding: const EdgeInsets.fromLTRB(Space.screen, 22, Space.screen, 12),
      child: Row(
        children: [
          Text(L.of(context).homePinned, style: text.headlineSmall),
          const SizedBox(width: 8),
          Icon(symbolIcon('keep', filled: true), size: 20, color: Tokens.muted),
        ],
      ),
    );
  }
}

String _capitalized(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// Цвет точки заметки: папки, у неразложенной серый.
Color _dotColor(ItemCard item) => item.folderColor == null ? Tokens.muted : FolderPalette.ink(item.folderColor!);

/// «Сегодня» и «7 ноября», «Вчера», «Среда»; другой год — с годом.
/// «Сегодня» и «17 ноября»: день ленты именем и датой. Её же берёт плитка широкого экрана.
(String, String) dayLabel(L l, DateTime day, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final name = switch (today.difference(day).inDays) {
    0 => l.dateToday,
    1 => l.dateYesterday,
    _ => DateFormat.EEEE(l.localeName).format(day),
  };
  final date = day.year == now.year ? DateFormat.MMMMd(l.localeName).format(day) : DateFormat.yMMMMd(l.localeName).format(day);
  return (_capitalized(name), date);
}

/// Точка заметки на оси, как аватарка в чате Telegram: у низа своей карточки; низ ушёл под
/// строку ввода — держится над строкой и едет с лентой, пока не упрётся в верх карточки.
class _TimelineDot extends LeafRenderObjectWidget {
  const _TimelineDot({super.key, required this.color, required this.ring, required this.bottomInset});

  final Color color;
  final Color ring;
  final double bottomInset;

  // системная полоса снизу — подпиской самой точки: на её смене обновляются только точки,
  // а не вся лента
  @override
  RenderTimelineDot createRenderObject(BuildContext context) => RenderTimelineDot(
    color: color,
    ring: ring,
    bottomInset: bottomInset + MediaQuery.paddingOf(context).bottom,
    scroll: Scrollable.maybeOf(context)?.position,
    fade: _RailFade.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderTimelineDot renderObject) {
    renderObject
      ..color = color
      ..ring = ring
      ..bottomInset = bottomInset + MediaQuery.paddingOf(context).bottom
      ..scroll = Scrollable.maybeOf(context)?.position
      ..fade = _RailFade.of(context);
  }
}

/// Видимость оси ленты для пунктира и точек: полоса быстрой прокрутки гасит её на время.
class _RailFade extends InheritedWidget {
  const _RailFade({required this.fade, required super.child});

  final ValueListenable<double> fade;

  static ValueListenable<double>? of(BuildContext context) => context.getInheritedWidgetOfExactType<_RailFade>()?.fade;

  @override
  bool updateShouldNotify(_RailFade old) => fade != old.fade;
}

/// Точка ленты сама решает, где стоять, по месту карточки на экране. Прокрутка её только
/// перерисовывает: ни сборки, ни раскладки ленты на каждый кадр.
class RenderTimelineDot extends RenderBox {
  RenderTimelineDot({required Color color, required Color ring, required double bottomInset, ScrollPosition? scroll, ValueListenable<double>? fade})
    : _color = color, // ignore: prefer_initializing_formals
      _ring = ring, // ignore: prefer_initializing_formals
      _bottomInset = bottomInset, // ignore: prefer_initializing_formals
      _scroll = scroll, // ignore: prefer_initializing_formals
      _fade = fade; // ignore: prefer_initializing_formals

  ValueListenable<double>? _fade;
  set fade(ValueListenable<double>? value) {
    if (value == _fade) return;
    if (attached) _fade?.removeListener(markNeedsPaint);
    _fade = value;
    if (attached) _fade?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  Color _ring;
  set ring(Color value) {
    if (value == _ring) return;
    _ring = value;
    markNeedsPaint();
  }

  double _bottomInset;
  set bottomInset(double value) {
    if (value == _bottomInset) return;
    _bottomInset = value;
    markNeedsPaint();
  }

  ScrollPosition? _scroll;
  set scroll(ScrollPosition? value) {
    if (value == _scroll) return;
    if (attached) _scroll?.removeListener(markNeedsPaint);
    _scroll = value;
    if (attached) _scroll?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scroll?.addListener(markNeedsPaint);
    _fade?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _scroll?.removeListener(markNeedsPaint);
    _fade?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  /// Середина точки от верха карточки: у низа, но не ниже кромки строки ввода и не выше заголовка.
  double get dotCenter {
    final natural = size.height - _dotBottom;
    final viewport = RenderAbstractViewport.maybeOf(this);
    final box = viewport is RenderBox ? viewport as RenderBox : null;
    if (box == null || !box.hasSize) return math.max(_dotTop, natural);
    final edge = box.localToGlobal(Offset(0, box.size.height)).dy - _bottomInset - _dotBottom;
    final top = localToGlobal(Offset.zero).dy;
    return math.max(_dotTop, math.min(natural, edge - top));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final center = offset + Offset(size.width / 2, dotCenter);
    final seen = _fade?.value ?? 1;
    if (seen <= 0) return;
    context.canvas
      ..drawCircle(center, 6, Paint()..color = _ring.withValues(alpha: _ring.a * seen))
      ..drawCircle(center, 3.5, Paint()..color = _color.withValues(alpha: _color.a * seen));
  }
}

/// «Сегодня 7 ноября», «Вчера 6 ноября», «Среда 4 ноября».
class _DayHeader extends StatelessWidget {
  const _DayHeader({super.key, required this.day, required this.now});

  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (name, date) = dayLabel(L.of(context), day, now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 22, Space.screen, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(name, style: text.headlineSmall),
          const SizedBox(width: 10),
          Flexible(
            child: Text(date, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodyMedium!.copyWith(color: Tokens.muted)),
          ),
        ],
      ),
    );
  }
}

/// День в чате: пилюлей посередине, как дата в переписке.
class _ChatDay extends StatelessWidget {
  const _ChatDay({super.key, required this.day, required this.now});

  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (name, date) = dayLabel(L.of(context), day, now);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(14)),
          child: Text('$name, $date', style: text.labelMedium!.copyWith(fontWeight: FontWeight.w600, color: Tokens.onSurfaceVariant)),
        ),
      ),
    );
  }
}

class _DottedRail extends StatelessWidget {
  const _DottedRail();

  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(1.5, double.infinity), painter: _DotsPainter(_RailFade.of(context)));
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.fade) : super(repaint: fade);

  final ValueListenable<double>? fade;

  @override
  void paint(Canvas canvas, Size size) {
    final seen = fade?.value ?? 1;
    if (seen <= 0) return;
    final paint = Paint()
      ..color = Tokens.outline.withValues(alpha: Tokens.outline.a * seen)
      ..strokeWidth = size.width
      ..strokeCap = StrokeCap.round;
    for (var y = 0.0; y < size.height; y += 7) {
      canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, y + 2.5), paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) => oldDelegate.fade != fade;
}

/// Ряд ленты: точка на оси и карточка (или две), внизу карточки метки и время.
class _Entry extends StatelessWidget {
  const _Entry({required this.dotKey, this.pairKey, required this.item, required this.bottomInset, required this.card});

  /// По нему полоса прокрутки находит точку.
  final GlobalKey dotKey;

  /// Правая заметка ряда: своей точки нет, полоса прокрутки берёт место точки ряда.
  final GlobalKey? pairKey;

  /// Заметка, в цвет которой точка.
  final ItemCard item;
  final double bottomInset;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (pairKey case final key?) Positioned(left: _rail - 6, top: 0, bottom: 0, width: 12, child: KeyedSubtree(key: key, child: const SizedBox.expand())),
        // точка в цвет папки, у неразложенной серая; кольцо цвета фона разрывает пунктир.
        // Как аватарка в Telegram: у низа карточки, а низ под строкой ввода — над строкой
        Positioned(
          left: _rail - 6,
          top: 0,
          bottom: 0,
          width: 12,
          child: KeyedSubtree(
            key: dotKey,
            child: _TimelineDot(key: ValueKey('dot-${item.id}'), color: _dotColor(item), ring: Tokens.background, bottomInset: bottomInset),
          ),
        ),
        Padding(padding: const EdgeInsets.only(left: _indent, right: Space.screen), child: card),
      ],
    );
  }
}

/// Карточка заметки, как в ленте главной: текст в две строки, фото, ссылка или файл, метка
/// папки и время. Её же показывает полка «Под рукой»; [trailing] — кнопка в правом верхнем углу.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.item,
    this.dated = false,
    this.selected = false,
    required this.filesRoot,
    required this.now,
    this.aiSorting = false,
    required this.onOpen,
    required this.onMove,
    this.onAct,
    this.onMenu,
    required this.onToggle,
    this.trailing,
    this.radius,
  });

  final ItemCard item;

  /// Форма карточки; по умолчанию скругление 24 со всех сторон, у пузыря чата — с хвостиком.
  final BorderRadius? radius;

  /// В углу день записи вместо часа.
  final bool dated;

  /// Заметка открыта рядом с лентой: карточка обведена цветом акцента.
  final bool selected;
  final Directory filesRoot;
  final DateTime now;
  final bool aiSorting;
  final VoidCallback onOpen;
  final VoidCallback onMove;

  /// Долгое нажатие — выбор или меню действий. Нет — долгое нажатие свободно для перетаскивания
  /// (полка «Под рукой» решает сама: унёс — стикер, отпустил на месте — меню).
  final VoidCallback? onAct;

  /// Правый щелчок; пусто — то же, что долгое нажатие.
  final VoidCallback? onMenu;
  final ValueChanged<int> onToggle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final at = item.createdAt;
    final stamp = !dated
        ? DateFormat.jm(l.localeName).format(at)
        : at.year == now.year
        ? DateFormat.MMMd(l.localeName).format(at)
        : DateFormat.yMMMd(l.localeName).format(at);
    final thumb = item.thumbPath == null ? null : p.join(filesRoot.path, item.thumbPath!);
    final attachment = switch (item.kind) {
      ItemKind.link || ItemKind.video || ItemKind.file || ItemKind.voice => true,
      _ => false,
    };
    // у ссылки обложка слева с узким полем, у текста и фото поле шире
    final pad = attachment ? 10.0 : 16.0;
    // карточка чуть в цвет папки: заметки одной папки узнаются в ленте издалека
    final fill = item.folderColor == null ? Tokens.container : FolderPalette.tint(item.folderColor!, 0.1);
    final Widget content = switch (item.kind) {
      _ when attachment => Padding(padding: EdgeInsets.fromLTRB(pad, pad, pad, 0), child: _Attachment(item: item, thumb: thumb)),
      _ when thumb != null => _Photo(item: item, path: thumb, fill: fill, onToggle: onToggle),
      _ => Padding(padding: EdgeInsets.fromLTRB(pad, 14, pad, 0), child: _Text(item: item, fill: fill, onToggle: onToggle)),
    };
    final time = Text(
      stamp,
      style: Theme.of(context).textTheme.labelSmall!.copyWith(color: Tokens.muted, fontFeatures: const [FontFeature.tabularFigures()]),
    );
    final trailing = this.trailing;
    final shape = radius ?? BorderRadius.circular(_cardRadius);
    return Pressable(
      onTap: onOpen,
      onLongPress: onAct,
      onSecondaryTap: onMenu,
      pressedScale: 0.98,
      radius: shape,
      child: Container(
        decoration: BoxDecoration(color: fill, borderRadius: shape),
        foregroundDecoration: selected ? BoxDecoration(border: Border.all(color: Tokens.accent, width: 2), borderRadius: shape) : null,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              // в ряду из двух карточка бывает выше своего текста: метки и время уходят вниз
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // у текста место под кнопку в углу, фото и обложка идут под неё
                if (trailing != null && thumb == null) Padding(padding: const EdgeInsets.only(right: 36), child: content) else content,
                // время — в углу рядом с меткой папки, а не отдельной строкой над карточкой
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 12, pad + 2, pad),
                  // метки слева, время справа; в узкой колонке стикеров время уходит строкой ниже,
                  // а не сжимает метку папки до многоточия
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 8,
                    runSpacing: 2,
                    children: [
                      _Marks(item: item, now: now, aiSorting: aiSorting, onMove: onMove),
                      Padding(padding: const EdgeInsets.only(bottom: 6), child: time),
                    ],
                  ),
                ),
              ],
            ),
            if (trailing != null) Positioned(top: 8, right: 8, child: trailing),
          ],
        ),
      ),
    );
  }
}

TextStyle _titleStyle(TextTheme text) => text.titleMedium!.copyWith(fontSize: 17, height: 1.3);

TextStyle _bodyStyle(TextTheme text) => text.bodyMedium!.copyWith(fontSize: 15, height: 1.45, color: Tokens.onSurfaceVariant);

/// Текст заметки без своего заголовка: обычное начертание, цвет основного текста.
TextStyle _leadStyle(TextTheme text) => text.bodyLarge!.copyWith(fontSize: 16, height: 1.4, color: Tokens.onSurface);

/// Заметка текстом: заголовок и две строки под ним — целиком её читают на странице заметки.
/// Список начинается с пунктов — два пункта с галочками, которые отмечаются прямо отсюда.
class _Text extends StatelessWidget {
  const _Text({required this.item, required this.fill, required this.onToggle});

  final ItemCard item;

  /// Цвет карточки: в него растворяется конец второй строки.
  final Color fill;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // заметка с графиком — график маленьким: число и ход видны прямо в ленте
    if (chartsIn(item.body).firstOrNull case final chart?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(shownTitle(item.title), maxLines: 2, overflow: TextOverflow.ellipsis, style: _titleStyle(text)),
          const SizedBox(height: 8),
          ChartMini(spec: chart, note: item.body, color: item.folderColor, surface: fill),
        ],
      );
    }
    // заголовок не дан человеком, а взят из первой строки — это текст, а не заголовок: карточка
    // показывает его текстом обычного начертания, с первой строки (хозяин 06.12.2026: «почему у
    // всех заметок текст жирный, если это текст, а не заголовок»)
    if (titleIsFirstLine(item.body, item.title)) {
      final whole = _excerptOf(item, whole: true);
      final lines = whole.lines;
      // список отмечается прямо в ленте: текст до него — строками, пункты — галочками
      final firstCheck = lines.indexWhere((line) => line.done != null);
      if (firstCheck == 0) return _Checks(lines: lines, rest: whole.rest, color: item.folderColor, onToggle: onToggle);
      if (firstCheck > 0) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Excerpt(id: item.id, excerpt: _ExcerptData(lines.sublist(0, firstCheck), 0), fill: fill, lead: true),
            const SizedBox(height: 6),
            _Checks(lines: lines.sublist(firstCheck), rest: whole.rest, color: item.folderColor, onToggle: onToggle),
          ],
        );
      }
      if (lines.isNotEmpty) return _Excerpt(id: item.id, excerpt: whole, fill: fill, lead: true);
    }
    final excerpt = _excerptOf(item);
    final lines = excerpt.lines;
    final restLines = excerpt.rest;
    final checklist = lines.isNotEmpty && lines.first.done != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(shownTitle(item.title), maxLines: lines.isEmpty ? 4 : (CardDepth.linesOf(context) > _excerptLines ? 3 : 2), overflow: TextOverflow.ellipsis, style: _titleStyle(text)),
        if (lines.isNotEmpty) const SizedBox(height: 6),
        if (checklist)
          _Checks(lines: lines, rest: restLines, color: item.folderColor, onToggle: onToggle)
        else if (lines.isNotEmpty)
          _Excerpt(id: item.id, excerpt: excerpt, fill: fill),
      ],
    );
  }
}

/// Разобранная выдержка карточки: строки начала текста, сколько непустых осталось после него и
/// они же с оформлением, без значков разметки.
class _ExcerptData {
  _ExcerptData(this.lines, this.rest)
    : shown = renderMarkup([for (final line in lines) line.done == null ? line.text : '${line.done! ? '☑' : '☐'} ${line.text}'].join('\n'), const []);

  final List<NoteLine> lines;
  final int rest;
  final ({String text, List<(int, int)> marks, List<(int, int, MarkupStyle)> styles}) shown;

  /// Сколько строк займёт текст при ширине — считается один раз на ширину.
  final linesAt = <double, int>{};
}

// выдержки по тексту заметки. Главная перестраивается от фокуса строки, выезда клавиатуры и
// каждой правки, а текст карточек тот же: разбор и вёрстка начала конспекта на каждое
// построение стояли в кадре выезда клавиатуры (эмулятор, 1485 заметок: кадр 135 мс)
final _excerpts = <(String, String, int, int, bool), _ExcerptData>{};

/// [whole] — с первой строки текста, не пропуская ту, из которой сделан заголовок.
_ExcerptData _excerptOf(ItemCard item, {bool whole = false}) {
  final key = (item.id, item.title, item.body.length, item.body.hashCode, whole);
  if (_excerpts[key] case final known?) return known;
  if (_excerpts.length > 400) _excerpts.clear();
  // карточке нужны первые строки: длинный конспект разбирается по началу, остальное — числом
  final (:head, :restLines) = textHead(item.body, enough: 1200);
  return _excerpts[key] = _ExcerptData(noteLinesUnderTitle(head, whole ? '' : item.title), restLines);
}

/// Две строки текста. Не влез — конец второй строки растворяется в цвете карточки,
/// и поверх тихо сказано, сколько строк ещё внутри: вместо многоточия.
class _Excerpt extends StatelessWidget {
  const _Excerpt({required this.id, required this.excerpt, required this.fill, this.lead = false});

  final String id;

  /// Строки начала текста; непустые строки после него идут в «ещё N строк» числом.
  final _ExcerptData excerpt;
  final Color fill;

  /// Заметка без своего заголовка: текст крупнее и светлее подписи, на месте заголовка
  /// и строк под ним — на две строки больше.
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final style = lead ? _leadStyle(Theme.of(context).textTheme) : _bodyStyle(Theme.of(context).textTheme);
    // пункты среди текста — значком, как их видно в заметке
    final rendered = excerpt.shown;
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final shown = CardDepth.linesOf(context) + (lead ? 2 : 0);
        // сколько строк текст займёт при этой ширине и этом размере букв — один раз на ширину
        final measured = excerpt.linesAt[box.maxWidth * 1000 + scaler.scale(100)] ??= () {
          final painter = TextPainter(text: TextSpan(text: rendered.text, style: style), textDirection: Directionality.of(context), textScaler: scaler)..layout(maxWidth: box.maxWidth);
          final count = painter.computeLineMetrics().length;
          painter.dispose();
          return count;
        }();
        final hidden = measured - shown + excerpt.rest;
        // высота строки от текста не зависит — меряется на пустом
        final probe = TextPainter(text: TextSpan(text: '', style: style), textDirection: Directionality.of(context), textScaler: scaler);
        final line = probe.preferredLineHeight;
        probe.dispose();
        final more = l.homeMoreLines(hidden);
        final moreStyle = Theme.of(context).textTheme.labelMedium!.copyWith(color: Tokens.muted);
        // подложка под подписью сплошная во всю её ширину и плавно уходит влево на 48 точек:
        // текст строки не просвечивает сквозь «ещё N строк» даже на узкой карточке
        final label = TextPainter(text: TextSpan(text: more, style: moreStyle), textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context), maxLines: 1)
          ..layout();
        final solid = label.width + 6;
        label.dispose();
        const blend = 48.0;
        final width = math.min(box.maxWidth, solid + blend);
        return Stack(
          children: [
            KeyedSubtree(
              key: ValueKey('excerpt-$id'),
              child: MarkedText(text: rendered.text, marks: const [], styles: rendered.styles, style: style, markColor: Colors.transparent, maxLines: shown, overflow: TextOverflow.clip),
            ),
            if (hidden > 0)
              Positioned(
                key: ValueKey('excerpt-fade-$id'),
                right: 0,
                bottom: 0,
                height: line,
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [fill.withValues(alpha: 0), fill, fill], stops: [0, math.max(0, 1 - solid / width), 1]),
                  ),
                  child: Align(alignment: Alignment.centerRight, child: Text(more, maxLines: 1, style: moreStyle)),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Список: первые два пункта галочками, которые отмечаются отсюда, остальное — «ещё N».
class _Checks extends StatelessWidget {
  const _Checks({required this.lines, required this.rest, required this.color, required this.onToggle});

  final List<NoteLine> lines;

  /// Непустые строки после разобранного начала длинного списка.
  final int rest;
  final Color? color;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final shown = lines.where((line) => line.done != null).take(CardDepth.linesOf(context)).toList();
    final hidden = lines.length - shown.length + rest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in shown) _CheckRow(text: line.text, done: line.done!, color: color ?? Tokens.accent, onTap: () => onToggle(line.index)),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 2),
            child: Text(l.homeChecksMore(hidden), style: text.bodySmall!.copyWith(color: Tokens.muted)),
          ),
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.text, required this.done, required this.color, required this.onTap});

  final String text;
  final bool done;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _bodyStyle(Theme.of(context).textTheme);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            AnimatedContainer(
              duration: Motion.short,
              curve: Motion.emphasized,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: done ? null : Border.all(color: Tokens.muted, width: 1.6),
              ),
              child: done ? Icon(symbolIcon('check'), size: 15, color: inkOn(color)) : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MarkedText.note(
                text,
                maxLines: 2,
                style: done ? style.copyWith(color: Tokens.muted, decoration: TextDecoration.lineThrough, decorationColor: Tokens.muted) : style.copyWith(color: Tokens.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Своя картинка заметки во всю ширину; подпись, если человек её написал.
class _Photo extends StatelessWidget {
  const _Photo({required this.item, required this.path, required this.fill, required this.onToggle});

  final ItemCard item;
  final String path;
  final Color fill;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    // есть ли подпись — по началу текста: целиком длинную заметку разбирать незачем
    final lines = noteLinesUnderTitle(textHead(item.body).head, item.title);
    final width = (360 * MediaQuery.devicePixelRatioOf(context)).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // фото во всю ширину карточки, края скругляет сама карточка
        LayoutBuilder(
          builder: (context, box) => SizedBox(
            height: math.min(box.maxWidth * (item.thumbRatio ?? 0.75), CardDepth.photoMaxOf(context)),
            child: WithCopyingBar(
              itemId: item.id,
              copying: item.copying > 0,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AdultVeil(
                    itemId: item.id,
                    child: FilePicture(File(path), fit: BoxFit.cover, cacheWidth: width, errorBuilder: (_, _, _) => ColoredBox(color: Tokens.containerHigh)),
                  ),
                  FileCountBadge(count: item.fileCount),
                ],
              ),
            ),
          ),
        ),
        // у фото без текста заголовок — «Фото от 7 ноября», день и так над ним
        // подпись — как текст заметки: заголовок и две строки; у холста название всегда —
        // обложка лишь первая картинка на нём, без названия холст среди фото не узнать
        if (lines.isNotEmpty || item.kind == ItemKind.canvas) Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: _Text(item: item, fill: fill, onToggle: onToggle)),
      ],
    );
  }
}

/// Ссылка, ролик, файл или голосовое: обложка или значок слева, заголовок и откуда — справа.
class _Attachment extends StatelessWidget {
  const _Attachment({required this.item, required this.thumb});

  final ItemCard item;
  final String? thumb;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final icon = switch (item.kind) {
      ItemKind.video => 'play_arrow',
      ItemKind.voice => 'graphic_eq',
      ItemKind.file => 'description',
      _ => 'link',
    };
    final host = item.url == null ? null : Uri.tryParse(item.url!)?.host;
    final source = switch (item.kind) {
      ItemKind.link || ItemKind.video when host != null && host.isNotEmpty => sourceName(host),
      ItemKind.voice when item.durationSeconds != null => _duration(item.durationSeconds!),
      ItemKind.file when item.fileMime != null => item.fileMime!.split('/').last.toUpperCase(),
      _ => null,
    };
    final width = (76 * MediaQuery.devicePixelRatioOf(context)).round();
    final Widget art = thumb != null
        ? Stack(
            fit: StackFit.expand,
            children: [
              AdultVeil(
                itemId: item.id,
                compact: true,
                child: FilePicture(File(thumb!), fit: BoxFit.cover, cacheWidth: width, errorBuilder: (_, _, _) => ColoredBox(color: Tokens.containerHigh)),
              ),
              if (item.kind == ItemKind.video)
                Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: Tokens.containerLowest.withValues(alpha: 0.7), shape: BoxShape.circle),
                    child: Icon(symbolIcon('play_arrow', filled: true), size: 20, color: Tokens.onSurface),
                  ),
                ),
            ],
          )
        : ColoredBox(
            color: item.folderColor == null ? Tokens.containerHighest : FolderPalette.tint(item.folderColor!, 0.28),
            child: Center(
              child: ShapeBadge(
                shape: BadgeShape.cookie9,
                size: 40,
                color: item.folderColor ?? Tokens.accent,
                child: Icon(symbolIcon(icon, filled: true), size: 20, color: inkOn(item.folderColor ?? Tokens.accent)),
              ),
            ),
          );
    final caption = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(shownTitle(item.title), maxLines: 3, overflow: TextOverflow.ellipsis, style: text.titleSmall!.copyWith(fontSize: 15, height: 1.3)),
        if (source != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(symbolIcon(icon), size: 14, color: Tokens.muted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(source, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall!.copyWith(color: Tokens.muted)),
              ),
            ],
          ),
        ] else if (item.kind == ItemKind.voice) ...[
          const SizedBox(height: 4),
          Text(l.kindVoice, style: text.bodySmall!.copyWith(color: Tokens.muted)),
        ],
      ],
    );
    // в узкой колонке стикеров обложка сверху во всю ширину, название под ней: сбоку на
    // название оставалось три буквы в строке
    if (CardDepth.stackedOf(context)) {
      return WithCopyingBar(
        itemId: item.id,
        copying: item.copying > 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: thumb != null ? AspectRatio(aspectRatio: 16 / 11, child: art) : SizedBox(height: 76, child: art),
            ),
            const SizedBox(height: 10),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: caption),
          ],
        ),
      );
    }
    return WithCopyingBar(
      itemId: item.id,
      copying: item.copying > 0,
      child: SizedBox(
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox.square(dimension: 76, child: art),
            ),
            const SizedBox(width: 12),
            Expanded(child: caption),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  static String _duration(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// Метки под заметкой: папка в её цвете (касание перекладывает) и напоминание.
class _Marks extends ConsumerWidget {
  const _Marks({required this.item, required this.now, required this.aiSorting, required this.onMove});

  final ItemCard item;
  final DateTime now;
  final bool aiSorting;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final waiting = item.folderId == null && (item.sortState == SortState.queued || item.sortState == SortState.pending);
    // метка — надпись цветом папки: в светлой теме тёмный тон того же оттенка
    final color = item.folderColor == null ? null : FolderPalette.ink(item.folderColor!);
    // папок у человека нет совсем — «Без папки» на каждой карточке только шумит
    final anyFolders = ref.watch(foldersProvider).value?.isNotEmpty ?? true;
    final Widget? folder;
    if (aiSorting && waiting) {
      folder = _Chip(
        fill: Tokens.containerHigh,
        ink: Tokens.onSurfaceVariant,
        lead: SizedBox(
          width: 14,
          height: 3,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(2)),
            child: LinearProgressIndicator(color: Tokens.onSurfaceVariant, backgroundColor: Tokens.graphite),
          ),
        ),
        label: l.itemSortingBadge,
      );
    } else if (item.folderName != null) {
      folder = _Chip(
        // поверх карточки в цвет папки: подложка метки — тот же цвет погуще
        fill: (color ?? Tokens.muted).withValues(alpha: 0.18),
        ink: color ?? Tokens.onSurfaceVariant,
        lead: Icon(symbolIcon(item.folderIcon ?? 'folder', filled: true), size: 14, color: color ?? Tokens.onSurfaceVariant),
        label: item.folderName!,
      );
    } else if (anyFolders) {
      folder = _Chip(
        fill: Tokens.containerHigh,
        ink: Tokens.onSurfaceVariant,
        lead: Icon(symbolIcon('inbox'), size: 14, color: Tokens.onSurfaceVariant),
        label: l.folderNone,
      );
    } else {
      folder = null;
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        // метка ловит касание с запасом: палец крупнее пилюли
        if (folder != null) GestureDetector(behavior: HitTestBehavior.opaque, onTap: onMove, child: folder),
        if (item.reminderAt case final at?)
          _Chip(
            fill: Tokens.containerHigh,
            ink: Tokens.onSurfaceVariant,
            lead: Icon(symbolIcon('alarm'), size: 14, color: Tokens.onSurfaceVariant),
            label: formatReminderShort(l, at, now),
          ),
        if (item.gone)
          _Chip(
            fill: Tokens.containerHigh,
            ink: Tokens.onSurfaceVariant,
            lead: Icon(symbolIcon('link_off'), size: 14, color: Tokens.onSurfaceVariant),
            label: item.hasCopy ? l.readerGone : l.linkGone,
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.fill, required this.ink, required this.lead, required this.label});

  final Color fill;
  final Color ink;
  final Widget lead;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.only(left: 9, right: 11),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          lead,
          const SizedBox(width: 5),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 12.5, color: ink)),
          ),
        ],
      ),
    );
  }
}

/// Новая заметка въезжает сверху: место растёт, сама поднимается и проявляется.
class _Arrive extends StatefulWidget {
  const _Arrive({super.key, required this.play, required this.child});

  final bool play;
  final Widget child;

  @override
  State<_Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<_Arrive> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 550), value: widget.play ? 0 : 1);

  @override
  void initState() {
    super.initState();
    if (widget.play) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rise = CurvedAnimation(parent: _controller, curve: Motion.spatial);
    final room = CurvedAnimation(parent: _controller, curve: const Interval(0, 500 / 550, curve: Motion.emphasized));
    // SizeTransition обрезал бы всегда: встала на место — отметка выбора выходит за угол карточки
    return AnimatedBuilder(
      animation: room,
      builder: (context, child) => ClipRect(
        clipBehavior: room.value < 1 ? Clip.hardEdge : Clip.none,
        child: Align(alignment: AlignmentDirectional.topStart, heightFactor: math.max(room.value, 0), child: child),
      ),
      // двигается готовый слой, содержимое на каждом кадре не перерисовывается
      child: FadeTransition(
        opacity: rise.drive(const UnitClamp()),
        child: MatrixTransition(
          animation: rise,
          onTransform: (t) => Matrix4.translationValues(0, 16 * (1 - t), 0),
          child: widget.child,
        ),
      ),
    );
  }
}
