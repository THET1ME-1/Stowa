part of 'chart_paint.dart';

/// Путь к цели: заполненная часть пилюли с нынешним числом на её конце.
class PathPainter extends _ChartPainter {
  PathPainter({required super.scaler, required super.palette, required this.share, required this.figure, required this.color, required this.surface, this.reveal = 1, this.mini = false});

  final double share;
  final String figure;
  final Color color;
  final Color surface;
  final double reveal;
  final bool mini;

  @override
  void paint(Canvas canvas, Size size) {
    final round = Radius.circular(size.height / 2);
    final whole = RRect.fromRectAndRadius(Offset.zero & size, round);
    canvas.drawRRect(whole, Paint()..color = Color.lerp(surface, color, .3)!);
    // меньше круга пилюля не бывает: у начала пути видна её шапка
    final width = math.max(size.height, size.width * share * reveal);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, width, size.height), round), Paint()..color = color);
    final pad = mini ? 12.0 : 18.0, room = math.max(width, size.width - width) - pad * 1.6;
    var number = mini ? 18.0 : 30.0;
    var text = words([(figure, chartFigure(number))]);
    while (text.width > room && number > 10) {
      text = words([(figure, chartFigure(number -= 1))]);
    }
    // в короткую заливку число не влезает и встаёт за ней
    final inside = text.width + pad * 1.6 <= width;
    text = words([(figure, chartFigure(number, color: inside ? inkOn(color) : Tokens.onSurface))]);
    put(canvas, text, inside ? width - pad : width + pad * .6, (size.height - text.height) / 2, align: inside ? 1 : 0);
  }

  @override
  bool shouldRepaint(PathPainter old) => old.share != share || old.figure != figure || old.reveal != reveal || old.color != color || old.palette != palette || old.scaler != scaler;
}

/// Сколько прибавилось или ушло за месяц: столбики вверх и вниз от нуля.
class ChangesPainter extends _ChartPainter {
  ChangesPainter({required super.scaler, required super.palette, required this.values, required this.figures, required this.labels, required this.color, required this.good, this.reveal = 1});

  final List<double> values;
  final List<String> figures;
  final List<String> labels;
  final Color color;

  /// К цели ли этот столбик: чужое направление — серым.
  final bool Function(double value) good;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    const text = 22.0;
    final up = values.fold<double>(0, math.max), down = -values.fold<double>(0, math.min);
    final above = up > 0 ? text : 6.0, below = (down > 0 ? text : 6.0) + 24;
    final room = size.height - above - below, scale = room / math.max(.0001, up + down);
    final zero = above + up * scale;
    final step = size.width / values.length, width = math.min(24.0, step - 8);
    canvas.drawLine(Offset(0, zero), Offset(size.width, zero), Paint()..color = Tokens.outline);
    for (final (index, value) in values.indexed) {
      final middle = step * index + step / 2, tall = math.max(2.0, value.abs() * scale) * reveal;
      final box = Rect.fromLTRB(middle - width / 2, value > 0 ? zero - tall : zero, middle + width / 2, value > 0 ? zero : zero + tall);
      final bend = Radius.circular(math.min(8, tall / 2)), flat = Radius.zero;
      canvas.drawRRect(
        RRect.fromRectAndCorners(box, topLeft: value > 0 ? bend : flat, topRight: value > 0 ? bend : flat, bottomLeft: value > 0 ? flat : bend, bottomRight: value > 0 ? flat : bend),
        Paint()..color = good(value) ? color : Tokens.muted,
      );
      // «−1 250» под узким столбиком сжимается, чтобы не лечь на соседнее
      var size0 = 13.0;
      var figure = words([(figures[index], _label(strong: true))]);
      while (figure.width > step - 2 && size0 > 8) {
        figure = words([(figures[index], _label(strong: true, size: size0 -= .5))]);
      }
      put(canvas, figure, middle, value > 0 ? box.top - figure.height - 3 : box.bottom + 3, align: .5);
      final label = words([(labels[index], _label())], fit: step - 1);
      put(canvas, label, middle, size.height - label.height, align: .5);
    }
  }

  @override
  bool shouldRepaint(ChangesPainter old) => old.values != values || old.reveal != reveal || old.color != color || old.palette != palette || old.scaler != scaler;
}

/// Подпись справа от столбиков, на высоте своего числа.
class LevelMark {
  const LevelMark({required this.value, required this.figure, required this.name, this.now = false, this.goal = false});
  final double value;
  final String figure;
  final String name;
  final bool now;
  final bool goal;
}

/// Три высоты: максимум, нынешнее и цель стоят справа каждая на своём месте шкалы.
class LevelsPainter extends _ChartPainter {
  LevelsPainter({
    required super.scaler,
    required super.palette,
    required this.levels,
    required this.low,
    required this.high,
    required this.marks,
    required this.color,
    required this.surface,
    this.from = '',
    this.to = '',
    this.reveal = 1,
    this.mini = false,
  });

  /// Наименьшее и наибольшее за отрезок.
  final List<(double, double)> levels;
  final double low;
  final double high;
  final List<LevelMark> marks;
  final Color color;
  final Color surface;
  final String from;
  final String to;
  final double reveal;
  final bool mini;

  @override
  void paint(Canvas canvas, Size size) {
    if (levels.isEmpty) return;
    final above = mini ? 12.0 : 22.0, below = mini ? 12.0 : 34.0;
    double y(double value) => above + (high - value) / (high == low ? 1 : high - low) * (size.height - above - below);

    // числа справа: место им — по самому длинному, но не больше сорока четырёх сотых ширины
    final gapX = mini ? 6.0 : 18.0, most = size.width * .44 - gapX;
    final drawn = [
      for (final mark in marks)
        () {
          var number = mini ? (mark.now ? 15.0 : 12.0) : (mark.now ? 28.0 : 19.0);
          final ink = mini && !mark.now ? Tokens.onSurfaceVariant : Tokens.onSurface;
          var figure = words([(mark.figure, chartFigure(number, color: ink))]);
          while (figure.width > most && number > 9) {
            figure = words([(mark.figure, chartFigure(number -= 1, color: ink))]);
          }
          return (mark: mark, figure: figure, name: mini ? null : words([(mark.name, _label())]));
        }(),
    ]..sort((a, b) => b.mark.value.compareTo(a.mark.value));
    final right = drawn.fold<double>(0, (wide, one) => math.max(wide, math.max(one.figure.width, one.name?.width ?? 0))) + gapX;
    final edge = size.width - math.min(right, size.width * .44);

    double tall(int at) => drawn[at].figure.height + (drawn[at].name?.height ?? 0);
    // близкие числа раздвигаются вниз, а упёршись в край — обратно вверх
    final tops = [for (var at = 0; at < drawn.length; at++) y(drawn[at].mark.value) - drawn[at].figure.height / 2];
    for (var at = 1; at < tops.length; at++) {
      tops[at] = math.max(tops[at], tops[at - 1] + tall(at - 1) + (mini ? 0 : 3));
    }
    var floor = size.height;
    for (var at = tops.length - 1; at >= 0; at--) {
      tops[at] = math.max(0, math.min(tops[at], floor - tall(at)));
      floor = tops[at] - (mini ? 0 : 3);
    }

    final step = edge / levels.length, width = math.min(mini ? 8.0 : 14.0, math.max(2.0, step - 3));
    final quiet = Color.lerp(surface, color, .5)!;
    for (final (at, one) in drawn.indexed) {
      final mark = one.mark, line = y(mark.value), spot = tops[at] + one.figure.height / 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = mark.now ? color : Tokens.onSurfaceVariant.withValues(alpha: mark.goal ? 1 : .5);
      if (mark.goal) {
        dashed(canvas, line, 0, edge);
      } else {
        canvas.drawLine(Offset(mark.now ? edge - step / 2 + width / 2 + 3 : 0, line), Offset(edge, line), paint);
      }
      if (!mini) canvas.drawLine(Offset(edge, line), Offset(edge + 12, spot), paint);
      put(canvas, one.figure, mini ? size.width : edge + gapX, tops[at], align: mini ? 1 : 0);
      if (one.name case final name?) put(canvas, name, edge + gapX, tops[at] + one.figure.height);
    }
    for (final (index, (least, greatest)) in levels.indexed) {
      // столбики встают слева направо
      final shown = ((reveal * (levels.length + 3) - index) / 3).clamp(0.0, 1.0);
      if (shown <= 0) continue;
      final height = math.max(width, y(least) - y(greatest)) * shown, middle = (y(least) + y(greatest)) / 2, x = step * index + step / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, middle), width: width, height: height), Radius.circular(width / 2)),
        Paint()..color = index == levels.length - 1 ? color : quiet,
      );
    }
    if (mini) return;
    final start = words([(from, _label())], fit: edge / 2 - 6), end = words([(to, _label())], fit: edge / 2 - 6);
    put(canvas, start, 0, size.height - start.height);
    if (start.width + end.width + 12 < edge) put(canvas, end, edge, size.height - end.height, align: 1);
  }

  @override
  bool shouldRepaint(LevelsPainter old) => old.levels != levels || old.low != low || old.high != high || old.marks != marks || old.reveal != reveal || old.color != color || old.palette != palette || old.scaler != scaler;
}
