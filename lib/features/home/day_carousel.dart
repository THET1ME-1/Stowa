import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/fs/paths.dart' as p;
import '../../core/theme/tokens.dart';
import '../../core/widgets/file_picture.dart';
import '../../l10n/app_localizations.dart';

/// День ленты в карусели: число заметок, цвета их папок и первая картинка дня.
typedef CarouselDay = ({DateTime day, int count, List<Color> colors, String? photo});

/// Высота горизонтальной карусели: она держится наверху, пока листаешь ленту, поэтому невысокая.
const dayCarouselHeight = 92.0;

/// Полоса дней в чате с собой: там она стоит наверху всегда, поэтому узкая — раскрытый день
/// одной строкой числа и строкой «Сегодня · 4 заметки» (хозяин 07.12.2026: «в покое пол экрана
/// занято, это некрасиво»).
const chatDayCarouselHeight = 52.0;

/// Размер дня вдоль карусели: узкого и раскрытого. Поперёк — вся её толщина.
({double small, double big}) _sizes(Axis axis) => axis == Axis.horizontal ? (small: 46, big: 176) : (small: 42, big: 158);
const _gap = 6.0;

/// Карусель дней (хозяин 06.12.2026: «карусель дней прикольно… просто листать, и оно листает
/// ленту одновременно»; на сайте — «отдельным блоком… ставить горизонтально и вертикально»).
/// Выбранный день раскрыт карточкой с фото дня, числом и сколько заметок, соседние узкие.
/// Полосой дни идут слева направо от старых к сегодняшнему, столбиком — сверху вниз от
/// сегодняшнего к старым, как сама лента.
///
/// Положение [position] — сколько дней назад от самого свежего, дробное: его двигает и палец
/// на карусели, и лента, когда листают её саму. Считается от свежего края, поэтому
/// подгруженные старые дни выбранный день не сдвигают. Карусель сообщает о своём
/// движении [onScrub] (тянут, пружинит, нажали день) — лента едет за ней; [onHold] — палец
/// лёг на карусель или ушёл с неё.
class DayCarousel extends StatefulWidget {
  const DayCarousel({
    super.key,
    required this.days,
    required this.position,
    required this.now,
    required this.filesRoot,
    required this.onScrub,
    required this.onHold,
    this.axis = Axis.horizontal,
    this.height = dayCarouselHeight,
  });

  /// От старых к новым: последний — самый свежий день ленты.
  final List<CarouselDay> days;
  final ValueNotifier<double> position;
  final DateTime now;
  final Directory filesRoot;
  final ValueChanged<double> onScrub;
  final ValueChanged<bool> onHold;
  final Axis axis;

  /// Толщина полосой; ниже 70 дни рисуются сжато ([chatDayCarouselHeight]).
  final double height;

  @override
  State<DayCarousel> createState() => _DayCarouselState();
}

class _DayCarouselState extends State<DayCarousel> with SingleTickerProviderStateMixin {
  late final _settle = AnimationController.unbounded(vsync: this)..addListener(_follow);
  double? _dragFrom;
  double _dragDistance = 0;
  int _last = -1;

  int get _end => math.max(0, widget.days.length - 1);
  bool get _row => widget.axis == Axis.horizontal;

  /// Сколько точек пальца — один день при перетаскивании.
  double get _perDay => _sizes(widget.axis).small + _gap + 18;

  /// Колесо мыши: щелчок колеса — ровно день, тачпад ведёт плавно и после паузы встаёт на день.
  Timer? _wheelRest;
  int? _wheelDay;

  @override
  void dispose() {
    _wheelRest?.cancel();
    _settle.dispose();
    super.dispose();
  }

  /// Колесо и тачпад на сайте (хозяин 06.12.2026: «календарь не пролистывается колёсиком»).
  /// Вниз — к старым дням, как в ленте; полосой ещё и вбок: вправо — к свежим.
  void _wheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      final scroll = (event as PointerScrollEvent).scrollDelta;
      final delta = _row ? scroll.dy - scroll.dx : scroll.dy;
      if (delta == 0 || widget.days.isEmpty) return;
      _wheelRest?.cancel();
      widget.onHold(true);
      if (delta.abs() >= 40) {
        // щелчок колеса: на следующий день пружиной, щелчки подряд копятся
        final from = _wheelDay ?? widget.position.value.round();
        final day = (from + delta.sign.toInt()).clamp(0, _end);
        _wheelDay = day;
        _springTo(day.toDouble());
        _wheelRest = Timer(const Duration(milliseconds: 400), () => _wheelDay = null);
        return;
      }
      // тачпад: за пальцами, а замер — встаёт на ближний день
      _settle.stop();
      _wheelDay = null;
      _move(widget.position.value + delta / _perDay);
      _wheelRest = Timer(const Duration(milliseconds: 140), () => _springTo(widget.position.value));
    });
  }

  void _follow() => _move(_settle.value);

  /// Новое положение (дней назад): лента едет за ним; сменился день — короткая отдача.
  void _move(double back) {
    final clamped = back.clamp(0.0, _end.toDouble());
    widget.position.value = clamped;
    widget.onScrub(clamped);
    final day = clamped.round();
    if (day != _last) {
      if (_last >= 0) HapticFeedback.selectionClick();
      _last = day;
    }
  }

  /// Пружиной к дню [target]: как отпущенная карточка в M3 Expressive.
  void _springTo(double target, {double velocity = 0}) {
    final to = target.clamp(0.0, _end.toDouble()).roundToDouble();
    final from = widget.position.value;
    final spring = SpringSimulation(const SpringDescription(mass: 1, stiffness: 420, damping: 38), from, to, velocity);
    _settle
      ..value = from
      ..animateWith(spring).whenComplete(() {
        _move(to);
        widget.onHold(false);
      });
  }

  void _down() {
    _settle.stop();
    _last = widget.position.value.round();
    widget.onHold(true);
  }

  // палец вбок к старым дням (полосой — вправо, к левому краю; столбиком — вверх) — дальше назад
  double _backOf(double distance) => _dragFrom! + (_row ? distance : -distance) / _perDay;

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    return LayoutBuilder(
      builder: (context, box) {
        final length = _row ? box.maxWidth : box.maxHeight;
        void start(DragStartDetails _) {
          _down();
          _dragFrom = widget.position.value;
          _dragDistance = 0;
        }

        void update(DragUpdateDetails details) {
          _dragDistance += _row ? details.delta.dx : details.delta.dy;
          _move(_backOf(_dragDistance));
        }

        void end(DragEndDetails details) {
          final speed = (details.primaryVelocity ?? 0) / _perDay;
          final velocity = _row ? speed : -speed;
          // бросок пальцем пролетает дальше, но встаёт ровно на день
          _springTo(widget.position.value + velocity * 0.18, velocity: velocity);
        }

        return Listener(
          onPointerSignal: _wheel,
          child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _down(),
          onTapUp: (details) {
            final at = _row ? details.localPosition.dx : details.localPosition.dy;
            final hit = _hit(days.length, length, widget.position.value, at, widget.axis);
            _springTo(hit?.toDouble() ?? widget.position.value);
          },
          onTapCancel: () => widget.onHold(false),
          onHorizontalDragStart: _row ? start : null,
          onHorizontalDragUpdate: _row ? update : null,
          onHorizontalDragEnd: _row ? end : null,
          onVerticalDragStart: _row ? null : start,
          onVerticalDragUpdate: _row ? null : update,
          onVerticalDragEnd: _row ? null : end,
          child: ValueListenableBuilder<double>(
            valueListenable: widget.position,
            builder: (context, back, _) {
              final places = _places(days.length, length, back.clamp(0.0, _end.toDouble()), widget.axis);
              final sizes = _sizes(widget.axis);
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final (index, day) in days.indexed)
                    Positioned(
                      key: ValueKey(day.day),
                      left: _row ? places[index].start : 0,
                      top: _row ? 0 : places[index].start,
                      width: _row ? places[index].size : box.maxWidth,
                      height: _row ? widget.height : places[index].size,
                      child: _DayTile(
                        day: day,
                        open: ((places[index].size - sizes.small) / (sizes.big - sizes.small)).clamp(0.0, 1.0),
                        axis: widget.axis,
                        compact: _row && widget.height < 70,
                        now: widget.now,
                        filesRoot: widget.filesRoot,
                      ),
                    ),
                ],
              );
            },
          ),
          ),
        );
      },
    );
  }
}

/// Места дней вдоль карусели, по номеру в [count] (0 — самый старый). Размер растёт у того,
/// что ближе к [back] дней назад; выбранный встаёт к середине, но лента не отходит от краёв:
/// полосой сегодняшний прижат к правому краю, столбиком — к верхнему.
List<({double start, double size})> _places(int count, double length, double back, Axis axis) {
  if (count == 0) return const [];
  final (:small, :big) = _sizes(axis);
  final row = axis == Axis.horizontal;
  // порядок вдоль оси: полосой от старого к свежему, столбиком от свежего к старому
  final order = [for (var k = 0; k < count; k++) row ? k : count - 1 - k];
  final along = row ? count - 1 - back : back;
  final sizes = [for (var k = 0; k < count; k++) small + (big - small) * math.max(0, 1 - (k - along).abs())];
  final starts = <double>[];
  var x = 0.0;
  for (final size in sizes) {
    starts.add(x);
    x += size + _gap;
  }
  final full = x - _gap;
  double center(int k) => starts[k] + sizes[k] / 2;
  final floor = along.floor().clamp(0, count - 1);
  final here = floor >= count - 1 ? center(count - 1) : center(floor) + (center(floor + 1) - center(floor)) * (along - floor);
  final double shift;
  if (full <= length) {
    shift = row ? length - full : 0;
  } else {
    final anchor = row ? length / 2 : length * 0.3;
    shift = math.min(math.max(anchor - here, length - full), 0.0);
  }
  final byIndex = List.filled(count, (start: 0.0, size: 0.0));
  for (var k = 0; k < count; k++) {
    byIndex[order[k]] = (start: starts[k] + shift, size: sizes[k]);
  }
  return byIndex;
}

/// Какой день под пальцем: сколько дней назад; null — мимо.
int? _hit(int count, double length, double back, double at, Axis axis) {
  final places = _places(count, length, back, axis);
  for (final (index, place) in places.indexed) {
    if (at >= place.start && at <= place.start + place.size) return count - 1 - index;
  }
  return null;
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.day, required this.open, required this.axis, required this.now, required this.filesRoot, this.compact = false});

  final CarouselDay day;

  /// 0 — узкий день, 1 — раскрытый.
  final double open;
  final Axis axis;

  /// Узкая полоса чата: узкий день — день недели и число, полоски папок точками в ряд.
  final bool compact;
  final DateTime now;
  final Directory filesRoot;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final today = DateUtils.isSameDay(day.day, now);
    final weekday = DateFormat.E(l.localeName).format(day.day);
    final shortDay = weekday.isEmpty ? weekday : weekday[0].toUpperCase() + weekday.substring(1);
    final fullDay = today ? l.dateToday : DateFormat.EEEE(l.localeName).format(day.day);
    final month = DateFormat.MMM(l.localeName).format(day.day);
    final colors = day.colors.isEmpty ? [Tokens.containerHigh] : day.colors;
    // на фото текст белый под затемнением, на светлых цветах папок — тёмный
    final ink = day.photo != null ? Colors.white : (day.colors.isEmpty ? Tokens.onSurface : const Color(0xFF141517));
    final Widget backdrop = day.photo != null
        ? FilePicture(File(p.join(filesRoot.path, day.photo!)), fit: BoxFit.cover, cacheWidth: 520, errorBuilder: (_, _, _) => ColoredBox(color: Tokens.containerHigh))
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors.length == 1 ? [colors.first, colors.first] : colors.take(3).toList()),
            ),
          );
    final narrow = axis == Axis.horizontal
        // полосой: день недели, число и полоски папок столбиком; крупный шрифт — ужимается
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(shortDay, maxLines: 1, style: text.labelSmall!.copyWith(color: Tokens.onSurfaceVariant)),
              SizedBox(height: compact ? 2 : 4),
              Text('${day.day.day}', style: text.headlineSmall!.copyWith(fontSize: 15, height: 1)),
              SizedBox(height: compact ? 4 : 6),
              if (compact)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final color in day.colors.take(3))
                      Container(width: 4, height: 4, margin: const EdgeInsets.symmetric(horizontal: 1), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  ],
                )
              else
                for (final color in day.colors.take(3))
                  Container(width: 16, height: 4, margin: const EdgeInsets.only(bottom: 2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            ],
          ),
          )
        // столбиком: строка — день недели, число, полоски папок справа
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                SizedBox(width: 26, child: Text(shortDay, maxLines: 1, style: text.labelSmall!.copyWith(color: Tokens.onSurfaceVariant))),
                Text('${day.day.day}', style: text.headlineSmall!.copyWith(fontSize: 14, height: 1)),
                const Spacer(),
                for (final color in day.colors.take(4))
                  Container(width: 5, height: 14, margin: const EdgeInsets.only(left: 3), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
              ],
            ),
          );
    return Semantics(
      button: true,
      label: '$fullDay, ${day.day.day} $month, ${l.itemsCount(day.count)}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 18 : (axis == Axis.horizontal ? 24 : 20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Tokens.containerLow),
            // узкий день едва тронут цветом своих папок, раскрытый — картинкой дня во всю ширину
            Opacity(opacity: (day.photo != null ? 0.22 : 0.16) + (day.photo != null ? 0.78 : 0.84) * open, child: backdrop),
            if (day.photo != null)
              Opacity(
                opacity: open,
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66141517), Color(0x14141517), Color(0xC8141517)])),
                ),
              ),
            Opacity(opacity: (1 - open * 2.2).clamp(0.0, 1.0), child: narrow),
            // раскрытый: крупное число с месяцем, «сегодня» или день недели, сколько заметок
            if (open > 0.3)
              Opacity(
                opacity: ((open - 0.45) / 0.55).clamp(0.0, 1.0),
                child: Padding(
                  padding: compact ? const EdgeInsets.fromLTRB(14, 7, 12, 7) : const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  // число сверху, подпись снизу — каждое на своём месте, без растянутой
                  // колонки: пока день раскрывается, места мало, и колонка переполнялась бы
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('${day.day.day}', maxLines: 1, style: text.headlineSmall!.copyWith(fontSize: compact ? 18 : 30, height: 1, color: ink)),
                            SizedBox(width: compact ? 4 : 6),
                            Flexible(child: Text(month, maxLines: 1, overflow: TextOverflow.clip, style: text.labelLarge!.copyWith(color: ink))),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Text(
                          '${fullDay[0].toUpperCase()}${fullDay.substring(1)} · ${l.itemsCount(day.count)}',
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium!.copyWith(color: ink.withValues(alpha: 0.86), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
