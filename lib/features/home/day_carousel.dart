import 'dart:io';
import 'dart:math' as math;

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

/// Высота карусели: она держится наверху, пока листаешь ленту, поэтому невысокая.
const dayCarouselHeight = 92.0;

/// Ширина узкого дня и раскрытого.
const _small = 46.0;
const _big = 176.0;
const _gap = 6.0;

/// Сколько точек пальца — один день при перетаскивании.
const _perDay = _small + _gap + 18;

/// Карусель дней над лентой (хозяин 06.12.2026: «карусель дней прикольно… просто листать,
/// и оно листает ленту одновременно»). Дни идут слева направо от старых к сегодняшнему;
/// выбранный раскрыт карточкой с фото дня, числом и сколько заметок, соседние узкие.
///
/// Положение [position] — сколько дней назад от самого свежего, дробное: его двигает и палец
/// на карусели, и лента, когда листают её саму. Считается от свежего края, поэтому
/// подгруженные слева старые дни выбранный день не сдвигают. Карусель сообщает о своём
/// движении [onScrub] (тянут, пружинит, нажали день) — лента едет за ней; [onHold] — палец
/// лёг на карусель или ушёл с неё.
class DayCarousel extends StatefulWidget {
  const DayCarousel({super.key, required this.days, required this.position, required this.now, required this.filesRoot, required this.onScrub, required this.onHold});

  /// От старых к новым: последний — самый свежий день ленты.
  final List<CarouselDay> days;
  final ValueNotifier<double> position;
  final DateTime now;
  final Directory filesRoot;
  final ValueChanged<double> onScrub;
  final ValueChanged<bool> onHold;

  @override
  State<DayCarousel> createState() => _DayCarouselState();
}

class _DayCarouselState extends State<DayCarousel> with SingleTickerProviderStateMixin {
  late final _settle = AnimationController.unbounded(vsync: this)..addListener(_follow);
  double? _dragFrom;
  double _dragDx = 0;
  int _last = -1;

  int get _end => math.max(0, widget.days.length - 1);

  /// Положение слева направо: 0 — самый старый день, [_end] — самый свежий.
  double get _left => _end - widget.position.value;

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _follow() => _move(_settle.value);

  /// Новое положение карусели (слева направо): лента едет за ним; сменился день — отдача.
  void _move(double value) {
    final clamped = value.clamp(0.0, _end.toDouble());
    final back = _end - clamped;
    widget.position.value = back;
    widget.onScrub(back);
    final day = clamped.round();
    if (day != _last) {
      if (_last >= 0) HapticFeedback.selectionClick();
      _last = day;
    }
  }

  /// Пружиной к дню [target]: как отпущенная карточка в M3 Expressive.
  void _springTo(double target, {double velocity = 0}) {
    final to = target.clamp(0.0, _end.toDouble()).roundToDouble();
    final spring = SpringSimulation(const SpringDescription(mass: 1, stiffness: 420, damping: 38), _left, to, velocity);
    _settle
      ..value = _left
      ..animateWith(spring).whenComplete(() {
        _move(to);
        widget.onHold(false);
      });
  }

  void _down() {
    _settle.stop();
    _last = _left.round();
    widget.onHold(true);
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _down(),
          onTapUp: (details) {
            final hit = _hit(days.length, width, _left, details.localPosition.dx);
            _springTo(hit?.toDouble() ?? _left);
          },
          onTapCancel: () => widget.onHold(false),
          onHorizontalDragStart: (_) {
            _down();
            _dragFrom = _left;
            _dragDx = 0;
          },
          onHorizontalDragUpdate: (details) {
            _dragDx += details.delta.dx;
            _move(_dragFrom! - _dragDx / _perDay);
          },
          onHorizontalDragEnd: (details) {
            final velocity = -(details.primaryVelocity ?? 0) / _perDay;
            // бросок пальцем пролетает дальше, но встаёт ровно на день
            _springTo(_left + velocity * 0.18, velocity: velocity);
          },
          child: ValueListenableBuilder<double>(
            valueListenable: widget.position,
            builder: (context, back, _) {
              final places = _places(days.length, width, (_end - back).clamp(0.0, _end.toDouble()));
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final (index, day) in days.indexed)
                    Positioned(
                      key: ValueKey(day.day),
                      left: places[index].left,
                      top: 0,
                      width: places[index].width,
                      height: dayCarouselHeight,
                      child: _DayTile(day: day, open: ((places[index].width - _small) / (_big - _small)).clamp(0.0, 1.0), now: widget.now, filesRoot: widget.filesRoot),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Места дней: ширина растёт у того, что ближе к [position]; выбранный посередине, но лента
/// не отходит от краёв — сегодняшний прижат к правому.
List<({double left, double width})> _places(int count, double width, double position) {
  if (count == 0) return const [];
  final widths = [for (var i = 0; i < count; i++) _small + (_big - _small) * math.max(0, 1 - (i - position).abs())];
  final lefts = <double>[];
  var x = 0.0;
  for (final w in widths) {
    lefts.add(x);
    x += w + _gap;
  }
  final full = x - _gap;
  double center(int i) => lefts[i] + widths[i] / 2;
  final floor = position.floor().clamp(0, count - 1);
  final here = floor >= count - 1 ? center(count - 1) : center(floor) + (center(floor + 1) - center(floor)) * (position - floor);
  final shift = full <= width ? width - full : math.min(math.max(width / 2 - here, width - full), 0.0);
  return [for (var i = 0; i < count; i++) (left: lefts[i] + shift, width: widths[i])];
}

int? _hit(int count, double width, double position, double x) {
  final places = _places(count, width, position);
  for (final (index, place) in places.indexed) {
    if (x >= place.left && x <= place.left + place.width) return index;
  }
  return null;
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.day, required this.open, required this.now, required this.filesRoot});

  final CarouselDay day;

  /// 0 — узкий день, 1 — раскрытый.
  final double open;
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
    final ink = day.photo != null ? Colors.white : (day.colors.isEmpty ? Tokens.onSurface : const Color(0xFF141517));
    final Widget backdrop = day.photo != null
        ? FilePicture(File(p.join(filesRoot.path, day.photo!)), fit: BoxFit.cover, cacheWidth: 520, errorBuilder: (_, _, _) => ColoredBox(color: Tokens.containerHigh))
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors.length == 1 ? [colors.first, colors.first] : colors.take(3).toList()),
            ),
          );
    return Semantics(
      button: true,
      label: '$fullDay, ${day.day.day} $month, ${l.itemsCount(day.count)}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Tokens.containerLow),
            // узкий день — едва тронут цветом своих папок, раскрытый — картинкой дня во всю ширину
            Opacity(opacity: (day.photo != null ? 0.22 : 0.16) + (day.photo != null ? 0.78 : 0.84) * open, child: backdrop),
            // затемнение — только под белым текстом на фото; на светлых цветах папок текст тёмный
            if (day.photo != null)
              Opacity(
                opacity: open,
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66141517), Color(0x14141517), Color(0xC8141517)])),
                ),
              ),
            // узкий: день недели, число и полоски папок
            Opacity(
              opacity: (1 - open * 2.2).clamp(0.0, 1.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(shortDay, maxLines: 1, style: text.labelSmall!.copyWith(color: Tokens.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('${day.day.day}', style: text.headlineSmall!.copyWith(fontSize: 15, height: 1)),
                  const SizedBox(height: 6),
                  for (final color in day.colors.take(3))
                    Container(width: 16, height: 4, margin: const EdgeInsets.only(bottom: 2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
                ],
              ),
            ),
            // раскрытый: крупное число с месяцем, «сегодня» или день недели, сколько заметок
            if (open > 0.3)
              Opacity(
                opacity: ((open - 0.45) / 0.55).clamp(0.0, 1.0),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: _big - 26,
                    maxWidth: _big - 26,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('${day.day.day}', style: text.headlineSmall!.copyWith(fontSize: 30, height: 1, color: ink)),
                            const SizedBox(width: 6),
                            Flexible(child: Text(month, maxLines: 1, overflow: TextOverflow.clip, style: text.labelLarge!.copyWith(color: ink))),
                          ],
                        ),
                        Text(
                          '${fullDay[0].toUpperCase()}${fullDay.substring(1)} · ${l.itemsCount(day.count)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium!.copyWith(color: ink.withValues(alpha: 0.86), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
