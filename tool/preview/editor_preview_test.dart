// Редактор заметки с настоящими шрифтами: чтение, правка и окна (цвет, уровень заголовка) в
// тёмной, светлой и цветной теме. Запуск:
//   TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/editor_preview_test.dart
// Картинки: build/previews/editor/<тема>-<экран>.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart' show appNavigator;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../test/helpers/test_app.dart';

const _body = '''Поездка в Грецию
<h3 align="center">Маршрут</h3>
<p align="right">Афины → Санторини</p>
## Что взять
- [ ] паспорт
- [ ] <span style="color:#FFA098">переходник</span>
**Вылет** в пятницу, ==гостиница у моря==.
<mark style="background:#92BFFF">Сверить бронь</mark> и <span style="color:#76D5A4">купить страховку</span>.''';

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  const themes = {
    'dark': Appearance(),
    'light': Appearance(choice: ThemeChoice.light),
    'teal': Appearance(choice: ThemeChoice.light, seed: 0xFF51D5CE),
  };

  for (final MapEntry(key: theme, value: appearance) in themes.entries) {
    for (final screen in ['read', 'edit', 'color', 'mark', 'heading', 'align', 'attach']) {
      testWidgets('editor $theme $screen', (tester) async {
        final world = TestWorld()..appearance = appearance;
        addTearDown(world.dispose);
        await world.db.into(world.db.items).insert(
          ItemsCompanion.insert(id: 'g', kind: ItemKind.note, title: 'Поездка в Грецию', body: const Value(_body), createdAt: world.now, updatedAt: world.now),
        );
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 59, bottom: 21);
        tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 21);
        addTearDown(tester.view.reset);
        addTearDown(() => tester.pumpWidget(const SizedBox()));
        await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
        await tester.pumpAndSettle();
        appNavigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => const ItemScreen(id: 'g')));
        await tester.pumpAndSettle();
        if (screen != 'read') {
          await tester.tap(find.byTooltip('Править'));
          await tester.pumpAndSettle();
          final body = tester.widget<TextField>(find.byType(TextField).last).controller!;
          // курсор в конце первой строки: значки остальных строк спрятаны
          body.selection = const TextSelection.collapsed(offset: 16);
          await tester.pumpAndSettle();
          final tool = {'color': 'Цвет текста', 'mark': 'Маркер', 'heading': 'Заголовок', 'align': 'Выравнивание'}[screen];
          if (tool != null) await tester.ensureVisible(find.byTooltip(tool));
          if (tool != null) {
            await tester.tap(find.byTooltip(tool));
            await tester.pumpAndSettle();
          }
          // скрепка: галерея спрашивает плагин, ответ приходит только в настоящем времени
          if (screen == 'attach') {
            await tester.tap(find.byTooltip('Прикрепить'));
            for (var step = 0; step < 10; step++) {
              await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
              await tester.pump(const Duration(milliseconds: 100));
            }
            await tester.pumpAndSettle();
          }
        }
        final errors = tester.takeException();
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final folder = Directory('build/previews/editor')..createSync(recursive: true);
          File('${folder.path}/$theme-$screen.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
        expect(errors, isNull);
      });
    }
  }

  // файлы только что вставлены: строки в тексте, под ним миниатюра и плитка; ниже — цвет,
  // продолженный на новой строке. Кадр editor/files.png
  testWidgets('editor files', (tester) async {
    final world = TestWorld();
    addTearDown(world.dispose);
    final photo = File('${world.files.path}/attachments/g/0_IMG-20261224-105500.jpg')..createSync(recursive: true);
    File('design/mockup/img/p0.webp').copySync(photo.path);
    File('${world.files.path}/attachments/g/1_концерт.mp4')
      ..createSync(recursive: true)
      ..writeAsBytesSync(List.filled(4096, 0));
    const open = '<span style="color:#E1D569">';
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(
        id: 'g',
        kind: ItemKind.note,
        title: 'Концерт',
        body: const Value('Концерт в парке\n![[IMG-20261224-105500.jpg]]\n![[концерт.mp4]]\nПример $open' 'тек</span>\n$open' 'ста</span>'),
        createdAt: world.now,
        updatedAt: world.now,
      ),
    );
    for (final (index, (name, mime)) in [('0_IMG-20261224-105500.jpg', 'image/jpeg'), ('1_концерт.mp4', 'video/mp4')].indexed) {
      await world.db.into(world.db.attachments).insert(AttachmentsCompanion.insert(id: 'a$index', itemId: 'g', path: 'attachments/g/$name', mime: mime, size: 4096, position: Value(index)));
    }
    tester.view.physicalSize = const Size(392, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
    appNavigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => const ItemScreen(id: 'g', startEditing: true)));
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
    await tester.runAsync(() async {
      final png = await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png);
      Directory('build/previews/editor').createSync(recursive: true);
      File('build/previews/editor/files.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    expect(tester.takeException(), isNull);
  });
}
