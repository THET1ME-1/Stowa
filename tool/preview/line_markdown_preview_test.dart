// Кадры строки ввода главной с разметкой (жирное, заголовок, галочки, номера), с настоящими
// шрифтами: свёрнутая и на весь экран. Текст должен выглядеть как в поле заметки.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/line_markdown_preview_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../test/helpers/test_app.dart';

Future<void> _loadFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

const _text = '## Поездка\n**завтра в 9** забрать билеты\n- [x] паспорт\n- [ ] зарядка\n1. такси\n~~отель~~ и _кафе_ рядом';

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/previews').createSync(recursive: true);
    File(p.join('build/previews', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('строка с разметкой', (tester) async {
    final world = TestWorld();
    addTearDown(world.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(392, 850);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), _text);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await _shot(tester, 'line-markdown-collapsed');
    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    await _shot(tester, 'line-markdown-full');
  });

  // включено на пустом месте: знаков в поле нет, светятся кнопки; потом набрано слово
  testWidgets('включённое оформление', (tester) async {
    final world = TestWorld();
    addTearDown(world.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(392, 850);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Собрать сумку\nКупить билеты, это ');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    for (final name in ['Жирный', 'Курсив', 'Зачеркнуть']) {
      await tester.tap(find.byTooltip(name));
      await tester.pumpAndSettle();
    }
    await _shot(tester, 'line-marks-empty');
    await tester.tap(find.byTooltip('Зачеркнуть'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField)).controller!;
    final at = field.selection.baseOffset;
    field.value = TextEditingValue(text: field.text.replaceRange(at, at, 'важное'), selection: TextSelection.collapsed(offset: at + 6));
    await tester.pumpAndSettle();
    await _shot(tester, 'line-marks-word');
  });
}
