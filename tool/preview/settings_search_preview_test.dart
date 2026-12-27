// Кадры поиска по настройкам и новых переключателей: телефон 392 и 320, монитор.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/settings_search_preview_test.dart
// Картинки ложатся в build/previews/settings-search/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../test/helpers/test_app.dart';
import 'home_layout_preview_test.dart' show loadPreviewFonts, seedHomeLayout;

final _out = Directory('build/previews/settings-search');

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final png = await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File('${_out.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadPreviewFonts);

  late TestWorld world;
  setUp(() async {
    // ignore: invalid_use_of_visible_for_testing_member — кадры снимает flutter test
    SharedPreferences.setMockInitialValues({'returns_asked': true, 'home_layout': 'chat'});
    world = TestWorld(now: DateTime(2026, 12, 6, 15, 10))..settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
  });
  tearDown(() => world.dispose());

  final field = find.byKey(const ValueKey('settings-search'));

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.runAsync(() => seedHomeLayout(world));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
  }

  for (final width in [392.0, 320.0]) {
    testWidgets('phone $width', (tester) async {
      final w = width.round();
      await open(tester, Size(width, 860));
      await tester.tap(find.byTooltip('Настройки'));
      await tester.pumpAndSettle();
      await _shot(tester, 'phone-$w-1');
      await tester.enterText(field, 'убрать уведомления');
      await tester.pumpAndSettle();
      await _shot(tester, 'phone-$w-2');
      await tester.enterText(field, 'подписи чат');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('found-chat-replies')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 450));
      await _shot(tester, 'phone-$w-3');
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byKey(const ValueKey('chat-replies')))).pop();
      await tester.pumpAndSettle();
      await tester.enterText(field, 'удалённое 30 дней');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('found-trash-keep')));
      await tester.pumpAndSettle();
      await _shot(tester, 'phone-$w-4');
      // поле уехало вверх вместе со списком
      await tester.scrollUntilVisible(field, -400, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'борщ');
      await tester.pumpAndSettle();
      await _shot(tester, 'phone-$w-5');
    });
  }

  // весь экран настроек и «Оформление» целиком, одним высоким кадром
  testWidgets('whole', (tester) async {
    await open(tester, const Size(392, 2500));
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await _shot(tester, 'whole-settings');
    await tester.tap(find.text('Оформление'));
    await tester.pumpAndSettle();
    await _shot(tester, 'whole-appearance');
  });

  testWidgets('desk', (tester) async {
    await open(tester, const Size(1440, 900));
    WorkspaceScope.of(tester.element(find.byType(LineDock))).open(const WsTab.settings('look'));
    await tester.pumpAndSettle();
    await _shot(tester, 'desk-1');
    await tester.enterText(field, 'ночной');
    await tester.pumpAndSettle();
    await _shot(tester, 'desk-2');
  });
}
