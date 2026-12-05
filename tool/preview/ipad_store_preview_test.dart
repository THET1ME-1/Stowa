// Экраны iPad для карточки App Store: те же восемь сцен, что у снимков iPhone 6.7", в рабочем
// пространстве iPad Pro 13" (1032×1376 точек, ×2 = 2064×2752). Настоящий код экранов и
// настоящие шрифты; подписи сверху кладёт tool/store/ipad_banners.py.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/ipad_store_preview_test.dart
// Картинки: build/store/ipad/<en|ru>/raw-<1..8>.png.
// Планшет Android для Google Play — те же сцены боком, 1440×900 точек (×2 = 2880×1800):
// --dart-define=STORE_DEVICE=tablet, картинки в build/store/tablet/<en|ru>/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/item/edit_toggle.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../test/helpers/test_app.dart';

/// Заметки и папки на языке карточки: те же, что на снимках iPhone.
Future<void> _fill(TestWorld world, String lang) async {
  final ru = lang == 'ru';
  final db = world.db;
  final now = world.now;
  final folders = [
    ('recipes', ru ? 'Рецепты' : 'Recipes', 'restaurant'),
    ('work', ru ? 'Работа' : 'Work', 'work'),
    ('travel', ru ? 'Поездки' : 'Travel', 'flight'),
    ('ideas', ru ? 'Идеи' : 'Ideas', 'lightbulb'),
    ('reading', ru ? 'Чтение' : 'Reading', 'menu_book'),
  ];
  for (final (index, (id, name, icon)) in folders.indexed) {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: icon, shape: 'pill', sortOrder: Value(index)));
  }
  for (final (id, name) in [('recipe', ru ? 'рецепт' : 'recipe'), ('idea', ru ? 'идея' : 'idea'), ('movie', ru ? 'кино' : 'movie'), ('work', ru ? 'работа' : 'work')]) {
    await db.into(db.tags).insert(TagsCompanion.insert(id: id, name: name, pinned: const Value(true), createdAt: now));
  }
  final notes = [
    (
      'tickets', 'travel', ru ? 'Билеты в Стамбул' : 'Istanbul tickets',
      ru ? 'Вылет 15 декабря в 06:40\n- [ ] Паспорт\n- [ ] Переходник для розетки\n- [ ] Страховка' : 'Departure Dec 15 at 06:40\n- [ ] Passport\n- [ ] Power adapter\n- [ ] Insurance',
      0, null,
    ),
    ('meeting', 'work', ru ? 'Встреча с дизайнером в пятницу' : 'Meeting with designer on Friday', ru ? 'Обсудить новый логотип\nПоказать мудборд' : 'Discuss the new logo\nShow the moodboard', 30, 'work'),
    ('pasta', 'recipes', ru ? 'Паста с тыквой и шалфеем' : 'Pumpkin sage pasta', ru ? 'Тыква, шалфей, сливочное масло, пармезан. 20 минут' : 'Pumpkin, sage, butter, parmesan. 20 minutes', 60, 'recipe'),
    ('shakshuka', 'recipes', ru ? 'Шакшука' : 'Shakshuka', ru ? 'Помидоры, перец, зира, 4 яйца.\nПод крышкой 6 минут.' : 'Tomatoes, peppers, cumin, 4 eggs.\nLid on for 6 minutes.', 90, 'recipe'),
    ('dune', 'reading', ru ? 'Дюна' : 'Dune', ru ? 'Читаю вторую часть, первую закончил' : 'Reading part two, finished part one', 140, null),
    (
      'greece', 'travel', ru ? 'Поездка в Грецию' : 'Trip to Greece',
      // заголовок свой, а не первая строка текста: в правке он стоит в поле заголовка, а не
      // пустой подсказкой «Заголовок» над текстом
      ru ? '## Что взять\n- [ ] паспорт\n- [ ] переходник\n- [ ] страховка\n\n**Вылет** в пятницу, *гостиница* у моря.' : '## What to pack\n- [ ] passport\n- [ ] adapter\n- [ ] insurance\n\n**Departure** on Friday, *hotel* by the sea.',
      200, null,
    ),
    ('gifts', 'ideas', ru ? 'Подарки для Кати' : 'Gifts for Kate', ru ? 'Книга про керамику, тёплый плед' : 'A book on ceramics, a warm blanket', 260, 'idea'),
    ('film', 'ideas', ru ? 'Посмотреть «Прибытие»' : 'Watch “Arrival”', ru ? 'Вилльнёв, 2016' : 'Villeneuve, 2016', 320, 'movie'),
  ];
  for (final (id, folder, title, body, minutes, tag) in notes) {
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
        reminderAt: id == 'tickets' ? Value(DateTime(now.year, 12, 15, 15, 59)) : const Value.absent(),
        pinnedAt: id == 'meeting' ? Value(at) : const Value.absent(),
      ),
    );
    if (tag != null) await db.into(db.itemTags).insert(ItemTagsCompanion.insert(itemId: id, tagId: tag, source: TagSource.user));
  }
}

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  // сцена: номер снимка и что сделать с рабочим пространством до него
  final scenes = <(int, Future<void> Function(WidgetTester tester, WorkspaceController ws))>[
    (1, (tester, ws) async {}),
    (2, (tester, ws) async => ws.open(const WsTab.folder('recipes'))),
    (3, (tester, ws) async => ws.open(const WsTab.item('tickets'))),
    (4, (tester, ws) async {
      await tester.tap(find.byKey(const ValueKey('capsule')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byType(LineDock), matching: find.byType(TextField)), 'pasta');
    }),
    (5, (tester, ws) async {
      ws.open(const WsTab.item('greece'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(LineDock).first));
      container.read(editToggleProvider.notifier).toggle('greece');
    }),
    (6, (tester, ws) async {
      ws.open(const WsTab.item('tickets'));
      ws.update((layout) => layout.split(layout.focusedId, WsAxis.row));
      ws.open(const WsTab.folder('recipes'));
    }),
    (7, (tester, ws) async => ws.open(const WsTab.settings('look'))),
    (8, (tester, ws) async => ws.open(const WsTab.settings('order'))),
  ];

  const device = String.fromEnvironment('STORE_DEVICE', defaultValue: 'ipad');
  // планшет Android боком: рабочее пространство с 1000 точек, как на сайте
  const tablet = device == 'tablet';
  for (final lang in ['en', 'ru']) {
    for (final (number, scene) in scenes) {
      testWidgets('$device $lang $number', (tester) async {
        final world = TestWorld()..ios = !tablet;
        addTearDown(world.dispose);
        await _fill(world, lang);
        tester.view.physicalSize = tablet ? const Size(1440, 900) : const Size(1032, 1376);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        addTearDown(() => tester.pumpWidget(const SizedBox()));
        await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app(locale: Locale(lang))));
        await tester.pumpAndSettle();
        final ws = WorkspaceScope.maybeOf(tester.element(find.byType(LineDock).first))!;
        final errors = <String>[];
        final report = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(details.toString());
        await scene(tester, ws);
        await tester.pumpAndSettle();
        FlutterError.onError = report;
        // переполнение — с виджетом-виновником: файл и строка в подробностях отчёта
        expect(errors, isEmpty, reason: errors.join('\n'));
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final folder = Directory('build/store/$device/$lang')..createSync(recursive: true);
          File('${folder.path}/raw-$number.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  }
}
