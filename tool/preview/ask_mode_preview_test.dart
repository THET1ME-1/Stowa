// Кадры режима «Попросить ИИ» с настоящими шрифтами на 320, 360 и 412 точках: пустой режим,
// набранное поручение, плашка «Делаю», готово, предложение «Сделать через ИИ» вне режима.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/ask_mode_preview_test.dart
// Картинки — build/previews/ask-mode/.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';

import '../../test/helpers/test_app.dart';

Future<void> _loadFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/previews/ask-mode').createSync(recursive: true);
    File(p.join('build/previews/ask-mode', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var step = 0; step < 12; step++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_loadFonts);

  // 390 — между 360 и 412: там знакам строки тесней всего с подписью кнопки
  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('режим поручения, $width', (tester) async {
      final world = TestWorld();
      addTearDown(world.dispose);
      final reply = Completer<http.Response>();
      world.aiHttp = MockClient((request) => reply.future);
      // кадры лежат в tool/, а не в test/: анализатор не узнаёт в них тест
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
      await settings.saveKey('sk-or-test');
      await settings.saveConsent('openrouter.ai');
      world.settings = settings;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.reset);
      final name = width.round();

      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
      await tester.pumpAndSettle();
      await tester.showKeyboard(find.byType(TextField));
      await tester.pumpAndSettle();
      await _shot(tester, '$name-1-line');

      await tester.enterText(find.byType(TextField), 'составь план ремонта кухни');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await _shot(tester, '$name-2-offer');

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('line-ask')));
      await tester.pumpAndSettle();
      await _shot(tester, '$name-3-mode');

      await tester.enterText(find.byType(TextField), 'Составь список покупок на неделю из обычных продуктов');
      await tester.pumpAndSettle();
      await _shot(tester, '$name-4-typed');

      await tester.tap(find.text('Сделать'));
      await _settle(tester);
      await _shot(tester, '$name-5-working');

      reply.complete(
        http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': jsonEncode({
                    'notes': [
                      {'title': 'Покупки на неделю', 'body': '- [ ] молоко\n- [ ] яйца\n- [ ] гречка', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null},
                    ],
                    'search': <String>[],
                    'sources': <String>[],
                  }),
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      await _settle(tester);
      await _shot(tester, '$name-6-done');
    });
  }
}
