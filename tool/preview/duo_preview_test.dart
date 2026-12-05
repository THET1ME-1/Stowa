// Stowa на iPhone Duo как есть: сложенный (внешний экран 466×678 точек), раскрытый
// (внутренний 669×951) и раскрытый боком (951×669). Размеры — из симулятора Xcode 27.2
// (1398×2034 и 2007×2853 пикселей при масштабе 3). Настоящий код и шрифты; отступы — из
// Xcode 27.1 (safearea.info): сложенный и раскрытый боком — полоса 84 справа и 34 снизу,
// раскрытый — 82 сверху и 34 снизу.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/duo_preview_test.dart
// Картинки: build/previews/duo/<состояние>-<экран>.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';
import 'package:stowa/app.dart' show appNavigator;

import '../../test/helpers/test_app.dart';

Future<void> _fill(TestWorld world) async {
  final db = world.db;
  final now = world.now;
  for (final (index, (id, name, icon)) in [
    ('recipes', 'Рецепты', 'restaurant'),
    ('work', 'Работа', 'work'),
    ('travel', 'Поездки', 'flight'),
    ('ideas', 'Идеи', 'lightbulb'),
    ('reading', 'Чтение', 'menu_book'),
  ].indexed) {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: icon, shape: 'pill', sortOrder: Value(index)));
  }
  final notes = [
    ('tickets', 'travel', 'Билеты в Стамбул', 'Вылет 15 декабря в 06:40\n- [ ] Паспорт\n- [ ] Переходник для розетки\n- [ ] Страховка', 0),
    ('meeting', 'work', 'Встреча с дизайнером в пятницу', 'Обсудить новый логотип\nПоказать мудборд', 30),
    ('pasta', 'recipes', 'Паста с тыквой и шалфеем', 'Тыква, шалфей, сливочное масло, пармезан. 20 минут', 60),
    ('shakshuka', 'recipes', 'Шакшука', 'Помидоры, перец, зира, 4 яйца.\nПод крышкой 6 минут.', 90),
    ('dune', 'reading', 'Дюна', 'Читаю вторую часть, первую закончил', 140),
    ('greece', 'travel', 'Поездка в Грецию', '## Что взять\n- [ ] паспорт\n- [ ] переходник\n\n**Вылет** в пятницу, *гостиница* у моря.', 200),
    ('gifts', 'ideas', 'Подарки для Кати', 'Книга про керамику, тёплый плед', 260),
  ];
  for (final (id, folder, title, body, minutes) in notes) {
    final at = now.subtract(Duration(minutes: minutes));
    await db.into(db.items).insert(
      ItemsCompanion.insert(
        id: id,
        kind: ItemKind.note,
        title: title,
        body: Value(body),
        folderId: Value(folder),
        sortState: const Value(SortState.sorted),
        sortedBy: const Value(SortedBy.user),
        createdAt: at,
        updatedAt: at,
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  const states = {
    'closed': (Size(466, 678), FakeViewPadding(right: 84, bottom: 34)),
    'open': (Size(669, 951), FakeViewPadding(top: 82, bottom: 34)),
    'open-side': (Size(951, 669), FakeViewPadding(right: 84, bottom: 34)),
  };

  for (final MapEntry(key: state, value: (size, padding)) in states.entries) {
    for (final screen in ['home', 'note', 'edit', if (state == 'closed') 'folder']) {
      testWidgets('duo $state $screen', (tester) async {
        final world = TestWorld()..ios = true;
        addTearDown(world.dispose);
        await _fill(world);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.view.viewPadding = padding;
        tester.view.padding = padding;
        addTearDown(tester.view.reset);
        addTearDown(() => tester.pumpWidget(const SizedBox()));
        await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
        await tester.pumpAndSettle();
        if (screen == 'folder') {
          await tester.tap(find.byKey(const ValueKey('rail-travel')));
          await tester.pumpAndSettle();
        } else if (screen != 'home' && state == 'open-side') {
          // раскрыт боком: заметка встаёт в правую половину касанием карточки в ленте
          await tester.tap(find.text('Встреча с дизайнером в пятницу').first);
          await tester.pumpAndSettle();
        } else if (screen != 'home') {
          final shell = WorkspaceScope.maybeOf(tester.element(find.byType(LineDock).first));
          if (shell != null) {
            shell.open(const WsTab.item('tickets'));
          } else {
            appNavigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => ItemScreen(id: screen == 'edit' ? 'greece' : 'tickets')));
          }
          await tester.pumpAndSettle();
        }
        // правка: «Дописать» — в полосе у Duo с полосой, у вертикального — в нижней панели
        if (screen == 'edit') {
          await tester.tap(find.text('Дописать').last);
          await tester.pumpAndSettle();
        }
        final errors = tester.takeException();
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final folder = Directory('build/previews/duo')..createSync(recursive: true);
          File('${folder.path}/$state-$screen.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
        expect(errors, isNull);
      });
    }
  }
}
