// Кадры карточки знакомства с «Что где», самой памятки и цветного слова в строке (22.12.2026).
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/start_guide_preview_test.dart
// Картинки — build/previews/start-guide/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/hints_repository.dart';
import 'package:stowa/features/composer/line_controller.dart';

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
    Directory('build/previews/start-guide').createSync(recursive: true);
    File(p.join('build/previews/start-guide', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);
  for (final width in [320.0, 412.0]) {
    testWidgets('памятка и цвет, $width', (tester) async {
      final world = TestWorld()..hints = HintsRepository.memory();
      addTearDown(world.dispose);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 820);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
      await tester.pumpAndSettle();
      await _shot(tester, '${width.round()}-1-card');
      await tester.tap(find.byKey(const ValueKey('start-guide')));
      await tester.pumpAndSettle();
      await _shot(tester, '${width.round()}-2-guide');
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await tester.showKeyboard(find.byType(TextField));
      final line = tester.widget<TextField>(find.byType(TextField)).controller! as LineController;
      const text = 'Скажи <span style="color:#FF66BA">привет</span> и купи <mark style="background:#76D5A4">хлеб</mark>';
      line.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.indexOf('</span>')));
      await tester.pumpAndSettle();
      await _shot(tester, '${width.round()}-3-color');
    });
  }
}
