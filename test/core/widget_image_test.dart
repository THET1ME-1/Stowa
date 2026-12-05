import 'package:flutter/widgets.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/widget_image.dart';

/// Формула в PDF уходит картинкой: виджет рисуется вне экрана по своему размеру.
void main() {
  testWidgets('формула — PNG по размеру самой формулы', (tester) async {
    final shot = await tester.runAsync(() => widgetImage(Math.tex(r'\frac{a}{b} + x^2', textStyle: const TextStyle(fontSize: 20)), ratio: 2));
    expect(shot, isNotNull);
    expect(shot!.width, inExclusiveRange(10, 400));
    expect(shot.height, inExclusiveRange(10, 200));
    // начало файла PNG
    expect(shot.png.sublist(0, 4), [137, 80, 78, 71]);
  });
}
