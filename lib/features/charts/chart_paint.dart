/// Рисунок графиков: линия к цели, путь, три высоты, кольцо, столбцы, календарь. Только
/// краски и места — что считать, решает `domain/chart.dart`, слова даёт `chart_view.dart`.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/folder_palette.dart';
import '../../core/theme/palette.dart' show inkOn;
import '../../core/theme/tokens.dart';
import '../../domain/chart.dart' show monthOfPart, rangeOf;
import '../../domain/measures.dart' show currentKey, nutrients;
import '../../domain/note_numbers.dart' show ownPart;

part 'chart_paint_goal.dart';

/// Цвет показателя, когда у заметки нет папки.
Color chartColorOf(String of) => FolderPalette.colors[switch (currentKey(of)) {
  'calories' => 'tangerine',
  'protein' => 'rose',
  'fat' => 'lemon',
  'carbs' => 'violet',
  'weight' => 'mint',
  'money' || 'income' => 'amber',
  'workout' => 'orchid',
  'sleep' => 'blue',
  'water' => 'sky',
  'pulse' || 'pressure' || 'pressure_low' => 'coral',
  'steps' => 'lime',
  _ => 'teal',
}]!;

/// Цвет части кольца. Постоянный у части, а не по месту: «Еда» голубая и первой, и третьей.
/// Соседние первые четыре проверены на дальтонизм (сценарий `dataviz`, 22.12.2026).
/// У пределов и месяцев своего цвета нет — берут по порядку [index].
Color chartPartColor(String key, [int index = 0]) => FolderPalette.ink(switch (key) {
  _ when nutrients.contains(key) => chartColorOf(key),
  _ when rangeOf(key) != null || monthOfPart(key) != null || ownPart(key) != null => FolderPalette.colors[_inTurn[index % _inTurn.length]]!,
  'food' || 'run' => FolderPalette.colors['sky']!,
  'cafe' || 'gym' => FolderPalette.colors['tangerine']!,
  'home' || 'yoga' => FolderPalette.colors['violet']!,
  'transport' || 'swim' => FolderPalette.colors['lemon']!,
  'health' || 'bike' => FolderPalette.colors['mint']!,
  'clothes' || 'walk' => FolderPalette.colors['rose']!,
  'fun' => FolderPalette.colors['blue']!,
  _ => Tokens.muted,
});

const _inTurn = ['sky', 'tangerine', 'violet', 'lemon', 'mint', 'rose', 'blue'];

TextStyle _label({bool strong = false, double size = 13}) =>
    TextStyle(fontFamily: 'Onest', fontSize: size, fontWeight: strong ? FontWeight.w600 : FontWeight.w500, color: strong ? Tokens.onSurface : Tokens.onSurfaceVariant, height: 1.2);

TextStyle chartFigure(double size, {Color? color}) =>
    TextStyle(fontFamily: 'Unbounded', fontSize: size, fontWeight: FontWeight.w600, letterSpacing: -size * .03, height: 1.1, color: color ?? Tokens.onSurface);

/// Общее у всех рисунков: масштаб букв телефона и подписи.
abstract class _ChartPainter extends CustomPainter {
  _ChartPainter({required this.scaler, required this.palette});
  final TextScaler scaler;

  /// Тема, в которой нарисовано: сменилась — рисуем заново.
  final Object palette;

  /// Строка подписи; шире [fit] — с многоточием.
  TextPainter words(List<(String, TextStyle)> parts, {double fit = double.infinity}) => TextPainter(
    text: TextSpan(children: [for (final (text, style) in parts) TextSpan(text: text, style: style)]),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
    ellipsis: fit.isFinite ? '…' : null,
  )..layout(maxWidth: math.max(1, fit));

  void put(Canvas canvas, TextPainter text, double x, double y, {double align = 0}) => text.paint(canvas, Offset(x - text.width * align, y));

  void dashed(Canvas canvas, double y, double from, double to) {
    final paint = Paint()
      ..color = Tokens.onSurfaceVariant
      ..strokeWidth = 1.5;
    for (var x = from; x < to; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 6, to), y), paint);
    }
  }
}

class LinePoint {
  const LinePoint(this.at, this.value);

  /// Место по горизонтали от 0 до 1.
  final double at;
  final double value;
}

class LineChartPainter extends _ChartPainter {
  LineChartPainter({
    required super.scaler,
    required super.palette,
    required this.points,
    required this.low,
    required this.high,
    required this.color,
    required this.surface,
    this.goal,
    this.goalText,
    this.top,
    this.topAt,
    this.topText,
    this.from = '',
    this.to = '',
    this.reveal = 1,
    this.picked,
    this.pickedText,
    this.mini = false,
  });

  final List<LinePoint> points;
  final double low;
  final double high;
  final Color color;

  /// Подложка: ею обведены точки, чтобы не сливались с линией.
  final Color surface;
  final double? goal;
  final (String, String)? goalText;
  final double? top;

  /// Номер точки максимума; null — он раньше показанного периода, тогда линия во всю ширину.
  final int? topAt;
  final (String, String)? topText;
  final String from;
  final String to;
  final double reveal;
  final int? picked;
  final (String, String)? pickedText;
  final bool mini;

  static const _above = 30.0, _below = 26.0;

  Rect plot(Size size) => mini ? Rect.fromLTRB(2, 6, size.width - 6, size.height - 6) : Rect.fromLTRB(4, _above, size.width - 9, size.height - _below);
  Offset place(Size size, LinePoint one) {
    final area = plot(size);
    return Offset(area.left + one.at * area.width, _y(area, one.value));
  }

  double _y(Rect area, double value) => area.top + (high - value) / (high == low ? 1 : high - low) * area.height;

  @override
  void paint(Canvas canvas, Size size) {
    final area = plot(size);
    if (points.isEmpty) return;
    final spots = [for (final one in points) place(size, one)];
    final last = spots.last;
    final path = Path()..moveTo(spots.first.dx, spots.first.dy);
    for (final spot in spots.skip(1)) {
      path.lineTo(spot.dx, spot.dy);
    }
    canvas.save();
    // линия проявляется слева направо
    canvas.clipRect(Rect.fromLTRB(-8, -8, area.left + (area.width + 16) * reveal, size.height + 8));
    if (!mini && spots.length > 1) {
      final wash = Path.from(path)
        ..lineTo(last.dx, area.bottom)
        ..lineTo(spots.first.dx, area.bottom)
        ..close();
      canvas.drawPath(wash, Paint()..color = color.withValues(alpha: .1));
    }
    canvas.restore();
    if (goal case final goal?) {
      final y = _y(area, goal);
      dashed(canvas, y, 0, size.width);
      if (goalText case (final name, final value)?) {
        final text = words([('$name ', _label()), (value, _label(strong: true))]);
        // у цели выше линии подпись уходит под пунктир, чтобы не лечь на соседнюю
        final above = top == null || (_y(area, top!) - y).abs() > 44 || goal < top!;
        put(canvas, text, 0, above ? y - text.height - 4 : y + 4);
      }
    }
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(-8, -8, area.left + (area.width + 16) * reveal, size.height + 8));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = mini ? 2 : 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
    if (mini) {
      canvas.drawCircle(last, 4.5 * reveal, Paint()..color = color);
      return;
    }
    if (top case final top?) {
      final y = _y(area, top);
      final spot = topAt == null ? null : spots[topAt!];
      if (spot == null) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()..color = Tokens.outline);
      } else if (topAt != spots.length - 1) {
        _dot(canvas, spot, 5, Tokens.onSurface);
      }
      if (topText case (final name, final value)?) {
        final text = words([('$name ', _label()), (value, _label(strong: true))]);
        final double x = ((spot?.dx ?? 0) - 6).clamp(0.0, math.max(0.0, size.width - text.width));
        put(canvas, text, x, y - text.height - 9);
      }
    }
    if (reveal > .9) _dot(canvas, last, 7 * ((reveal - .9) * 10).clamp(0.0, 1.0), color);
    final start = words([(from, _label())], fit: size.width / 2 - 6), end = words([(to, _label())], fit: size.width / 2 - 6);
    put(canvas, start, 0, size.height - start.height);
    put(canvas, end, size.width, size.height - end.height, align: 1);
    if (picked case final picked? when picked < spots.length) {
      final spot = spots[picked];
      canvas.drawLine(Offset(spot.dx, area.top), Offset(spot.dx, area.bottom), Paint()..color = Tokens.onSurfaceVariant);
      _dot(canvas, spot, 6, Tokens.onSurface);
      final box = bubble(size)!;
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(16)), Paint()..color = Tokens.accent);
      final (value, day) = pickedText!;
      final strong = words([(value, _label(strong: true, size: 15).copyWith(color: Tokens.onAccent))]);
      put(canvas, strong, box.left + 14, box.top + 8);
      put(canvas, words([(day, _label().copyWith(color: Tokens.onAccentVariant))]), box.left + 14, box.top + 10 + strong.height);
    }
  }

  /// Место подсказки у выбранной точки: по ней же ловится касание.
  Rect? bubble(Size size) {
    if (picked == null || pickedText == null || picked! >= points.length) return null;
    final spot = place(size, points[picked!]);
    final value = words([(pickedText!.$1, _label(strong: true, size: 15))]), day = words([(pickedText!.$2, _label())]);
    final width = math.max(value.width, day.width) + 28, height = value.height + day.height + 19;
    final double left = (spot.dx - width / 2).clamp(0.0, math.max(0.0, size.width - width));
    return Rect.fromLTWH(left, spot.dy > height + 16 ? spot.dy - height - 14 : spot.dy + 16, width, height);
  }

  void _dot(Canvas canvas, Offset at, double radius, Color fill) {
    canvas.drawCircle(at, radius + 2, Paint()..color = surface);
    canvas.drawCircle(at, radius, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(LineChartPainter old) =>
      old.points != points || old.low != low || old.high != high || old.goal != goal || old.reveal != reveal || old.picked != picked || old.color != color || old.palette != palette || old.scaler != scaler || old.topText != topText;
}

class RingPainter extends _ChartPainter {
  RingPainter({required super.scaler, required super.palette, required this.parts, this.picked, required this.figure, required this.caption, this.reveal = 1, this.mini = false});

  /// Ключ и величина; доля считается здесь.
  final List<(String, double)> parts;
  final String? picked;
  final String figure;
  final String caption;
  final double reveal;
  final bool mini;

  double _radius(Size size) => mini ? math.min(size.height / 2 - 2, (size.width - 66) / 2) : size.height / 2 - 4;
  Offset _center(Size size) => mini ? Offset(_radius(size), size.height / 2) : size.center(Offset.zero);

  /// Дуги частей: с какого угла и сколько. Между ними просвет, у крошечной части — точка.
  List<(double, double)> _arcs(double radius, double thick) {
    final total = parts.fold<double>(0, (sum, one) => sum + one.$2);
    if (parts.length == 1) return const [(-math.pi / 2, 2 * math.pi)];
    final gap = (thick + (mini ? 3 : 4)) / radius;
    final raw = [for (final (_, value) in parts) math.max(.012, value / total * 2 * math.pi - gap)];
    final room = (2 * math.pi - gap * parts.length) / raw.fold<double>(0, (sum, one) => sum + one);
    var at = -math.pi / 2 + gap / 2;
    return [
      for (final one in raw)
        () {
          final arc = (at, one * room);
          at += one * room + gap;
          return arc;
        }(),
    ];
  }

  /// Часть под касанием; центр и мимо кольца — null.
  String? hit(Size size, Offset at) {
    final radius = _radius(size), from = at - _center(size);
    if (parts.isEmpty || from.distance < radius * .5 || from.distance > radius + 14) return null;
    var angle = from.direction;
    if (angle < -math.pi / 2) angle += 2 * math.pi;
    final arcs = _arcs(radius - 15, 30);
    for (final (index, (start, sweep)) in arcs.indexed) {
      final next = index + 1 < arcs.length ? arcs[index + 1].$1 : math.pi * 1.5;
      if (angle < (start + sweep + next) / 2) return parts[index].$1;
    }
    return parts.last.$1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _radius(size), thick = mini ? math.min(13.0, outer * .38) : 30.0, radius = outer - thick / 2, center = _center(size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thick
      ..strokeCap = StrokeCap.round;
    if (parts.isEmpty) {
      canvas.drawCircle(center, radius, paint..color = Tokens.graphite);
    } else {
      for (final (index, (start, sweep)) in _arcs(radius, thick).indexed) {
        final key = parts[index].$1;
        paint.color = chartPartColor(key, index).withValues(alpha: picked != null && picked != key ? .28 : 1);
        final from = -math.pi / 2 + (start + math.pi / 2) * reveal;
        canvas.drawArc(Rect.fromCircle(center: center, radius: radius), from, sweep * reveal, false, paint);
      }
    }
    if (mini) {
      var number = 16.0;
      var text = words([(figure, chartFigure(number))]);
      while (text.width > size.width - outer * 2 - 6 && number > 9) {
        text = words([(figure, chartFigure(number -= 1))]);
      }
      final small = words([(caption, _label())]);
      put(canvas, text, size.width, center.dy - text.height + 2, align: 1);
      put(canvas, small, size.width, center.dy + 4, align: 1);
      return;
    }
    final inside = (radius - thick / 2) * 2 - 16;
    var number = 27.0;
    var text = words([(figure, chartFigure(number))]);
    while (text.width > inside && number > 12) {
      text = words([(figure, chartFigure(number -= 1))]);
    }
    final small = words([(caption, _label())]);
    final height = text.height + small.height + 2;
    put(canvas, text, center.dx, center.dy - height / 2, align: .5);
    put(canvas, small, center.dx, center.dy - height / 2 + text.height + 2, align: .5);
  }

  @override
  bool shouldRepaint(RingPainter old) => old.parts != parts || old.picked != picked || old.figure != figure || old.reveal != reveal || old.palette != palette || old.scaler != scaler || old.caption != caption;
}

class BarsPainter extends _ChartPainter {
  BarsPainter({
    required super.scaler,
    required super.palette,
    required this.values,
    required this.labels,
    required this.color,
    required this.surface,
    required this.picked,
    this.pickedText = '',
    this.average,
    this.averageText,
    this.reveal = 1,
    this.mini = false,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;
  final Color surface;
  final int picked;
  final String pickedText;
  final double? average;
  final (String, String)? averageText;
  final double reveal;
  final bool mini;

  int at(Size size, Offset spot) => (spot.dx / (size.width / values.length)).floor().clamp(0, values.length - 1);

  @override
  void paint(Canvas canvas, Size size) {
    final above = mini ? 4.0 : 50.0, below = mini ? 2.0 : 28.0;
    final base = size.height - below, room = base - above;
    final high = [...values, average ?? 0, .0001].reduce(math.max);
    final step = size.width / values.length, width = math.min(24.0, step - 6), round = mini ? 5.0 : 8.0;
    double y(double value) => base - room * value / high * reveal;
    final quiet = Color.lerp(surface, color, .42)!;
    for (final (index, value) in values.indexed) {
      final on = index == picked, middle = step * index + step / 2;
      if (value > 0) {
        final top = math.min(y(value), base - 3);
        final bend = Radius.circular(math.min(round, (base - top) / 2 + 1));
        canvas.drawRRect(RRect.fromLTRBAndCorners(middle - width / 2, top, middle + width / 2, base, topLeft: bend, topRight: bend), Paint()..color = on ? color : quiet);
      }
      if (mini) continue;
      final label = words([(labels[index], _label(strong: on))], fit: step - 1);
      put(canvas, label, middle, size.height - label.height - 2, align: .5);
      if (on && pickedText.isNotEmpty) {
        final text = words([(pickedText, _label(strong: true))]);
        put(canvas, text, (middle - text.width / 2).clamp(0.0, math.max(0.0, size.width - text.width)), y(value) - text.height - 5);
      }
    }
    if (average case final average?) {
      dashed(canvas, y(average), 0, size.width);
      if (averageText case (final name, final value)? when !mini) {
        final text = words([('$name ', _label()), (value, _label(strong: true))]);
        put(canvas, text, 0, 2);
        dashed(canvas, 2 + text.height / 2, text.width + 10, text.width + 42);
      }
    }
  }

  @override
  bool shouldRepaint(BarsPainter old) => old.values != values || old.picked != picked || old.average != average || old.reveal != reveal || old.color != color || old.palette != palette || old.scaler != scaler || old.pickedText != pickedText;
}

class DaysPainter extends _ChartPainter {
  DaysPainter({
    required super.scaler,
    required super.palette,
    required this.start,
    required this.end,
    required this.weeks,
    required this.levelOf,
    required this.color,
    this.months = const {},
    this.weekdays = const [],
    this.blank,
    this.picked,
    this.reveal = 1,
    this.mini = false,
  });

  final DateTime start;
  final DateTime end;
  final int weeks;

  /// Насыщенность дня: 0 — ничего, до 1.
  final double Function(DateTime day) levelOf;
  final Color color;

  /// Подпись месяца над неделей с этим номером.
  final Map<int, String> months;
  final List<String> weekdays;

  /// Пустой день; на цветной карточке — чуть светлее её самой.
  final Color? blank;
  final DateTime? picked;
  final double reveal;
  final bool mini;

  static const gap = 3.0;
  double get _left => mini ? 0 : 28;
  double get _top => mini ? 0 : 24;

  double _cell(double width) => math.min(26, (width - _left - gap * (weeks - 1)) / weeks);

  double heightFor(double width) => _top + _cell(width) * 7 + gap * 6;

  DateTime? dayAt(Size size, Offset at) {
    final cell = _cell(size.width) + gap;
    final week = ((at.dx - _left) / cell).floor(), day = ((at.dy - _top) / cell).floor();
    if (week < 0 || week >= weeks || day < 0 || day > 6) return null;
    final date = DateTime(start.year, start.month, start.day + week * 7 + day);
    return date.isAfter(end) ? null : date;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = _cell(size.width), tall = mini ? math.min(cell, (size.height - gap * 6) / 7) : cell;
    final bend = Radius.circular(math.min(tall * .34, 7));
    final blank = this.blank ?? Tokens.containerHighest;
    for (var week = 0; week < weeks; week++) {
      final x = _left + week * (cell + gap);
      if (months[week] case final name? when !mini) put(canvas, words([(name, _label())]), x, 0);
      for (var day = 0; day < 7; day++) {
        final date = DateTime(start.year, start.month, start.day + week * 7 + day);
        if (date.isAfter(end)) continue;
        final box = RRect.fromRectAndRadius(Rect.fromLTWH(x, _top + day * (tall + gap), cell, tall), bend);
        final level = levelOf(date) * reveal;
        canvas.drawRRect(box, Paint()..color = level <= 0 ? blank : Color.lerp(blank, color, level)!);
        if (picked == date) {
          canvas.drawRRect(
            box,
            Paint()
              ..color = Tokens.onSurface
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
      }
    }
    if (mini) return;
    for (final (index, name) in weekdays.indexed) {
      if (index.isOdd) continue;
      final text = words([(name, _label())]);
      put(canvas, text, 0, _top + index * (tall + gap) + (tall - text.height) / 2);
    }
  }

  @override
  bool shouldRepaint(DaysPainter old) => old.start != start || old.end != end || old.picked != picked || old.reveal != reveal || old.color != color || old.palette != palette || old.scaler != scaler || old.levelOf != levelOf;
}
