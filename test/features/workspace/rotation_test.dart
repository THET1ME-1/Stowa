import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

// iPad поворачивают и делят экран с другим приложением: рабочее пространство переходит в
// телефонную главную и обратно. Вкладки, деление окна и набранное в строке не теряются.
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld()..ios = true);
  tearDown(() => world.dispose());

  Future<void> resize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    await tester.pumpAndSettle();
  }

  WorkspaceController shell(WidgetTester tester) => WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!;

  Finder line() => find.descendant(of: find.byType(LineDock), matching: find.byType(TextField));

  testWidgets('1180 → 820 → 320 → 1180: вкладки и деление окна на месте', (tester) async {
    tester.view.physicalSize = const Size(1180, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();

    final ws = shell(tester);
    ws.open(const WsTab.later());
    ws.update((workspace) => workspace.split(workspace.panes.first.id, WsAxis.row));
    await tester.pumpAndSettle();
    final layout = ws.workspace.toJson().toString();
    expect(ws.workspace.panes, hasLength(2));

    await resize(tester, const Size(820, 1180));
    expect(shell(tester).workspace.toJson().toString(), layout);

    // Split View на трети: телефонная главная
    await resize(tester, const Size(320, 1180));
    expect(find.byType(WorkspaceShell), findsNothing);

    await resize(tester, const Size(1180, 820));
    expect(find.byType(WorkspaceShell), findsOneWidget);
    expect(shell(tester).workspace.toJson().toString(), layout);
    expect(tester.takeException(), isNull);
  });

  testWidgets('набранное в строке и фокус переживают поворот 1180 → 820 и уход в 320', (tester) async {
    tester.view.physicalSize = const Size(1180, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('capsule')));
    await tester.pumpAndSettle();
    await tester.enterText(line(), 'купить хлеб');
    await tester.pump();

    await resize(tester, const Size(820, 1180));
    expect(tester.widget<TextField>(line()).controller!.text, 'купить хлеб');
    expect(tester.widget<TextField>(line()).focusNode!.hasFocus, isTrue);

    await resize(tester, const Size(320, 1180));
    expect(tester.widget<TextField>(line()).controller!.text, 'купить хлеб');

    await resize(tester, const Size(1180, 820));
    expect(tester.widget<TextField>(line()).controller!.text, 'купить хлеб');
    expect(tester.takeException(), isNull);
  });
}
