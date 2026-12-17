import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/edge_settings.dart';
import 'package:stowa/domain/spine_colors.dart';
import 'package:stowa/features/settings/edge_preview.dart';

/// Тестировщики 17.12.2026: «я тупой… я сам не понимал, потом разобрался» — что корешки на
/// макете телефона тянут пальцем, не видно. Подсказка — без слов: призрачный палец ведёт их.
void main() {
  final heights = <int>[];
  var learned = 0;

  setUp(() {
    heights.clear();
    learned = 0;
  });

  Future<void> show(WidgetTester tester, {required bool teach, int height = 50}) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: EdgePreview(
              settings: EdgeSettings(enabled: true, height: height),
              spines: const [Spine(Colors.pink, 1)],
              screen: const Size(412, 900),
              heightLabel: (value) => '$value',
              onHeight: heights.add,
              teach: teach,
              onLearned: () => learned++,
            ),
          ),
        ),
      ),
    );
  }

  final phone = find.byKey(const ValueKey('edge-preview'));

  testWidgets('подсказка идёт сама и настройку не трогает', (tester) async {
    await show(tester, teach: true);
    // палец водит корешки кругами: кадры идут, правки нет
    for (var step = 0; step < 20; step++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.hasRunningAnimations, isTrue);
    expect(heights, isEmpty);
    expect(learned, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('первая протяжка гасит подсказку, высота уходит одна', (tester) async {
    await show(tester, teach: true);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(phone, const Offset(0, -60));
    await tester.pump();
    expect(learned, 1);
    expect(heights, hasLength(1));
    expect(heights.single, lessThan(50));
    // подсказка снята снаружи — анимаций больше нет
    await show(tester, teach: false, height: heights.single);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('касание телефона переносит корешки туда, куда коснулись', (tester) async {
    await show(tester, teach: false);
    final box = tester.getRect(phone);
    await tester.tapAt(Offset(box.center.dx, box.top + box.height * 0.12));
    await tester.pump();
    expect(heights, hasLength(1));
    expect(heights.single, lessThan(20));
    await tester.tapAt(Offset(box.center.dx, box.bottom - box.height * 0.12));
    await tester.pump();
    expect(heights.last, greaterThan(80));
  });

  testWidgets('касание тоже считается: подсказка гаснет', (tester) async {
    await show(tester, teach: true);
    await tester.pump(const Duration(milliseconds: 300));
    final box = tester.getRect(phone);
    await tester.tapAt(Offset(box.center.dx, box.top + box.height * 0.3));
    await tester.pump();
    expect(learned, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('без подсказки ничего не движется', (tester) async {
    await show(tester, teach: false);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
