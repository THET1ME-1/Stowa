// Кадры iPad: рабочее пространство на шести размерах (mini, Air, Pro 13 в портрете и
// пейзаже, Split View на трети) с настоящими шрифтами. На 820 — ещё кадр с выехавшим доком.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/ipad_preview_test.dart
// Картинки ложатся в build/previews/ipad-*.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';

import '../../test/helpers/test_app.dart';

Future<void> _fill(TestWorld world) async {
  final db = world.db;
  for (final (id, name, icon) in [('travel', 'Travel', 'flight'), ('recipes', 'Recipes', 'restaurant'), ('work', 'Work', 'work'), ('reading', 'Reading', 'menu_book')]) {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: icon, shape: 'pill'));
  }
  final notes = [
    ('travel', 'Lisbon in May', 'Tram 28 early, before the crowds.\nPastéis de Belém — go at 9.'),
    ('recipes', 'Shakshuka', 'Tomatoes, peppers, cumin, 4 eggs.\nLid on for 6 minutes.'),
    ('work', 'Standup notes', '- ship the iPad layout\n- review notes for Apple'),
    ('reading', 'Thinking, Fast and Slow', 'System 1 is fast and intuitive.'),
    ('travel', 'Packing list', '- adapter\n- passport\n- sunscreen'),
  ];
  for (final (index, (folder, title, body)) in notes.indexed) {
    final at = world.now.subtract(Duration(minutes: 20 * index));
    await db.into(db.items).insert(ItemsCompanion.insert(id: 'n$index', kind: ItemKind.note, title: title, body: Value(body), folderId: Value(folder), createdAt: at, updatedAt: at));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/previews').createSync(recursive: true);
    File('build/previews/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final size in const [Size(744, 1133), Size(820, 1180), Size(1032, 1376), Size(1180, 820), Size(1376, 1032), Size(320, 1133)]) {
    testWidgets('ipad ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      final world = TestWorld()..ios = true;
      addTearDown(world.dispose);
      await _fill(world);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app(locale: const Locale('en'))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _shot(tester, 'ipad-${size.width.toInt()}x${size.height.toInt()}');
      if (size.width == 820) {
        await tester.tap(find.byTooltip('Left panel'));
        await tester.pumpAndSettle();
        await _shot(tester, 'ipad-820x1180-dock');
      }
    });
  }
}
