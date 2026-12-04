import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/workspace/workspace_docks.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

// Хозяин 03.12: iPad — полноценный, с рабочим пространством сайта. На iPad оно включается
// с 744 точек (iPad mini в портрете), уже 1000 доки выезжают поверх. Сайт порог не меняет.
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld()..ios = true);
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  bool shown(WidgetTester tester, Type dock) => find.byType(dock).hitTestable().evaluate().isNotEmpty;

  // iPad mini, Air 11, Pro 13 в портрете и пейзаже
  for (final size in const [Size(744, 1133), Size(820, 1180), Size(1032, 1376), Size(1180, 820), Size(1376, 1032)]) {
    testWidgets('iPad ${size.width.toInt()}×${size.height.toInt()}: рабочее пространство без переполнений', (tester) async {
      await open(tester, size);
      expect(find.byType(WorkspaceShell), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Split View на трети экрана: телефонная главная, как на iPhone SE', (tester) async {
    await open(tester, const Size(320, 1133));
    expect(find.byType(WorkspaceShell), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('iPhone в пейзаже шириной 932 — телефонная главная', (tester) async {
    await open(tester, const Size(932, 430));
    expect(find.byType(WorkspaceShell), findsNothing);
  });

  testWidgets('сайт в окне 820 — по-прежнему телефонная главная', (tester) async {
    world.ios = false;
    await open(tester, const Size(820, 1180));
    expect(find.byType(WorkspaceShell), findsNothing);
  });

  testWidgets('iPad 820: доки закрыты и выезжают поверх по кнопке', (tester) async {
    await open(tester, const Size(820, 1180));
    expect(shown(tester, LeftDock), isFalse);
    expect(shown(tester, RightDock), isFalse);
    final center = tester.getRect(find.byKey(const ValueKey('tab-home:')));

    await tester.tap(find.byTooltip('Левая панель'));
    await tester.pumpAndSettle();
    expect(shown(tester, LeftDock), isTrue);
    expect(tester.getRect(find.byKey(const ValueKey('tab-home:'))).width, center.width, reason: 'середина не сжалась');
    expect(tester.takeException(), isNull);

    // касание мимо убирает
    await tester.tapAt(center.centerRight - const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(shown(tester, LeftDock), isFalse);

    await tester.tap(find.byTooltip('Правая панель'));
    await tester.pumpAndSettle();
    expect(shown(tester, RightDock), isTrue);
    expect(tester.takeException(), isNull);
  });
}
