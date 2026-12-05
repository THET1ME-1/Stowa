import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/widgets/pointer_kind.dart';

/// Ревью 04.12.2026: Linux снимает указатель, когда мышь уходит из окна, — Stowa решала, что
/// мыши нет, и кнопки рабочего пространства вырастали с 36 до 44 точек, вёрстка прыгала.
/// Режим пальца включает касание, а не уход мыши.
void main() {
  testWidgets('мышь ушла из окна — режим мыши остаётся; коснулись пальцем — режим пальца', (tester) async {
    final seen = <bool>[];
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: MouseAware(builder: (context, mouse) {
      seen.add(mouse);
      return const SizedBox.expand();
    })));
    expect(mouseConnected, isFalse);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    await mouse.moveTo(const Offset(20, 20));
    await tester.pump();
    expect(mouseConnected, isTrue);

    await mouse.removePointer();
    await tester.pump();
    expect(mouseConnected, isTrue, reason: 'указатель снят, но касания не было');

    await tester.tapAt(const Offset(50, 50));
    await tester.pump();
    expect(mouseConnected, isFalse);
    expect(seen.last, isFalse);
  });
}
