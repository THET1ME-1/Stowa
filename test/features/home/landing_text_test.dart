import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/composer/line_dock.dart';

import '../../helpers/test_app.dart';

// 08.12.2026 хозяин про строку на stowa.work/download: «человек прям вписать сможет, а если
// нажмёт Enter или „Закинуть“, его перекинет на сам stowa.work» — набранное ждёт в строке
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  TextField line(WidgetTester tester) => tester.widget<TextField>(find.descendant(of: find.byType(LineDock), matching: find.byType(TextField)).first);

  testWidgets('текст со страницы скачивания встаёт в строку и не сохраняется сам', (tester) async {
    world.landingText = 'Купить хлеб завтра в 9';
    await open(tester);
    expect(line(tester).controller!.text, 'Купить хлеб завтра в 9');
    final saved = await world.db.select(world.db.items).get();
    expect(saved, isEmpty);
    // текст берётся один раз: повторного входа на главную он не ждёт
    expect(world.landingText, isNull);
  });

  testWidgets('без текста со страницы строка пустая', (tester) async {
    await open(tester);
    expect(line(tester).controller!.text, isEmpty);
  });
}
