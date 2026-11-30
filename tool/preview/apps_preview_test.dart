// Кадры окна «Приложения Stowa» с настоящими шрифтами: шторка на телефоне (из «Помощи»),
// окно на мониторе (кнопка в левом доке), «Скоро» и вышедшая сборка.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/apps_preview_test.dart
// Картинки ложатся в build/previews/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/domain/app_downloads.dart';
import 'package:stowa/features/settings/apps_sheet.dart';

import '../../test/helpers/test_app.dart';

final _out = Directory('build/previews');

Future<void> _loadFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File(p.join(_out.path, '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  Future<TestWorld> world(WidgetTester tester, Size size) async {
    final world = TestWorld();
    addTearDown(world.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    return world;
  }

  testWidgets('телефон: всё «Скоро»', (tester) async {
    final test = await world(tester, const Size(392, 850));
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: test.wrap(Builder(builder: (context) => Center(child: FilledButton(onPressed: () => showAppsSheet(context), child: const Text('открыть'))))),
      ),
    );
    await tester.tap(find.text('открыть'));
    await _shot(tester, 'apps-1-телефон');
  });

  testWidgets('телефон 320: вышла сборка Android', (tester) async {
    final test = await world(tester, const Size(320, 700));
    test.appDownloads = AppDownloads({AppPlatform.android: Uri.parse('https://github.com/THET1ME-1/Stowa/releases/latest')});
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: test.wrap(Builder(builder: (context) => Center(child: FilledButton(onPressed: () => showAppsSheet(context), child: const Text('открыть'))))),
      ),
    );
    await tester.tap(find.text('открыть'));
    await _shot(tester, 'apps-2-телефон-320');
  });

  testWidgets('монитор: кнопка в левом доке', (tester) async {
    final test = await world(tester, const Size(1440, 900));
    test.inBrowser = true;
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: test.app()));
    await tester.pumpAndSettle();
    await _shot(tester, 'apps-3-док');
    await tester.tap(find.byKey(const ValueKey('ws-apps')));
    await _shot(tester, 'apps-4-окно');
  });
}
