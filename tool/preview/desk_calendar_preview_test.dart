// Кадры вкладки «Календарь» на сайте: колонной рядом с лентой и полосой под ней.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/desk_calendar_preview_test.dart
// Картинки ложатся в build/previews/desk-calendar/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/workspace/workspace_home.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../test/helpers/test_app.dart';
import 'home_layout_preview_test.dart' show loadPreviewFonts, seedHomeLayout;

final _out = Directory('build/previews/desk-calendar');

Future<void> _shot(WidgetTester tester, String name) async {
  for (var round = 0; round < 6; round++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File(p.join(_out.path, '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadPreviewFonts);

  late TestWorld world;
  setUp(() => world = TestWorld(now: DateTime(2026, 12, 6, 15, 10)));
  tearDown(() => world.dispose());

  Future<WorkspaceController> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 940);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.runAsync(() => seedHomeLayout(world));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
    return WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!;
  }

  testWidgets('колонной рядом с лентой', (tester) async {
    final shell = await open(tester);
    shell.openBeside(const WsTab.calendar());
    await tester.pumpAndSettle();
    await _shot(tester, '1-колонна');
    await tester.drag(find.descendant(of: find.byType(WorkspaceHome), matching: find.byType(Scrollable)).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await _shot(tester, '2-колонна-лента-ниже');
  });

  testWidgets('полосой под лентой', (tester) async {
    final shell = await open(tester);
    shell.update((ws) {
      ws.split(ws.focusedId, WsAxis.column);
      ws.replace(ws.focusedId, const WsTab.calendar());
      (ws.root as WsSplit).ratios
        ..[0] = 0.76
        ..[1] = 0.24;
    });
    await tester.pumpAndSettle();
    await _shot(tester, '3-полоса');
  });
}
