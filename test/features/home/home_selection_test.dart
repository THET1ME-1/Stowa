import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/folder/folder_screen.dart';
import 'package:stowa/features/home/folder_shelf.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

/// Выбор заметок и папок на главной (29.12.2026, тестировщица: «по одному удалять много так
/// муторно»; хозяин: «при удержании заметки по умолчанию множественный выбор, а дальше действия»).
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> seed() async {
    final db = world.db;
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'food', name: 'Еда', icon: 'restaurant', shape: 'cookie9'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'home', name: 'Дом', icon: 'home', shape: 'pill', sortOrder: const Value(1)));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'repair', name: 'Ремонт', icon: 'build', shape: 'pill', sortOrder: const Value(2), parentId: const Value('home')));
    for (final (index, (id, title, folder)) in [('a', 'Борщ', 'food'), ('b', 'Сырники', 'food'), ('c', 'Лампа', 'home')].indexed) {
      final at = world.now.subtract(Duration(minutes: 10 - index));
      await db.into(db.items).insert(
        ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(title), folderId: Value(folder), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at),
      );
    }
  }

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 880)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  Finder folder(String name) => find.descendant(of: find.byType(FolderPill), matching: find.text(name));
  Future<void> hold(WidgetTester tester, Finder what) async {
    await tester.longPress(what);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<Item> item(String id) => (world.db.select(world.db.items)..where((t) => t.id.equals(id))).getSingle();
  Future<Folder> folderRow(String id) => (world.db.select(world.db.folders)..where((t) => t.id.equals(id))).getSingle();

  for (final layout in HomeLayout.values) {
    testWidgets('${layout.name}: удержание выбирает, касание добавляет, «Удалить» убирает пачкой, «Отменить» возвращает', (tester) async {
      world.homeLayout = layout;
      await seed();
      await open(tester);
      await hold(tester, find.text('Борщ'));
      expect(find.text('Выбрано: 1'), findsOneWidget);
      await tap(tester, find.text('Сырники'));
      expect(find.text('Выбрано: 2'), findsOneWidget);
      expect(find.byType(ItemScreen), findsNothing);

      await tap(tester, find.text('Удалить'));
      expect((await item('a')).deletedAt, isNotNull);
      expect((await item('b')).deletedAt, isNotNull);
      expect((await item('c')).deletedAt, isNull);
      expect(find.textContaining('Выбрано'), findsNothing);

      await tap(tester, find.text('Отменить'));
      expect((await item('a')).deletedAt, isNull);
      expect((await item('b')).deletedAt, isNull);
    });
  }

  testWidgets('снял последнюю отметку — выбор кончился, касание снова открывает', (tester) async {
    await seed();
    await open(tester);
    await hold(tester, find.text('Борщ'));
    await tap(tester, find.text('Борщ'));
    expect(find.textContaining('Выбрано'), findsNothing);
    await tap(tester, find.text('Борщ'));
    expect(find.byType(ItemScreen), findsOneWidget);
  });

  testWidgets('пока идёт выбор, пункт списка и метка папки только отмечают заметку', (tester) async {
    await seed();
    await (world.db.update(world.db.items)..where((t) => t.id.equals('c'))).write(const ItemsCompanion(body: Value('Лампа\n- [ ] Купить')));
    await open(tester);
    await hold(tester, find.text('Борщ'));
    await tap(tester, find.text('Купить'));
    expect(find.text('Выбрано: 2'), findsOneWidget);
    expect((await item('c')).body, contains('- [ ] Купить'));
  });

  testWidgets('«Выбрать все», крестик и «Назад»', (tester) async {
    await seed();
    await open(tester);
    await hold(tester, find.text('Борщ'));
    await tap(tester, find.text('Выбрать все'));
    expect(find.text('Выбрано: 3'), findsOneWidget);
    expect(find.text('Выбрать все'), findsNothing);
    await tap(tester, find.byTooltip('Снять выбор'));
    expect(find.textContaining('Выбрано'), findsNothing);

    await hold(tester, find.text('Борщ'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('Выбрано'), findsNothing);
    expect(find.text('Борщ'), findsOneWidget);
  });

  testWidgets('набранное в строке переживает выбор', (tester) async {
    await seed();
    await open(tester);
    // строка прячется, а не снимается: с ней остаются текст, вложения и запись голоса
    final line = tester.state<LineDockState>(find.byType(LineDock));
    await hold(tester, find.text('Лампа'));
    expect(tester.state<LineDockState>(find.byType(LineDock)), same(line));
    expect(find.byType(TextField).hitTestable(), findsNothing);
    await tap(tester, find.byTooltip('Снять выбор'));
    expect(tester.state<LineDockState>(find.byType(LineDock)), same(line));
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
  });

  testWidgets('папки: удержание выбирает, удаляются разом после вопроса, «Отменить» возвращает всё', (tester) async {
    await seed();
    await open(tester);
    await hold(tester, folder('Еда'));
    await tap(tester, folder('Дом'));
    expect(find.text('Выбрано: 2'), findsOneWidget);
    // с папками пачкой можно только удалить
    expect(find.text('В папку'), findsNothing);

    await tap(tester, find.text('Удалить'));
    expect(find.text('Удалить 2 папки? Заметки из них останутся без папки.'), findsOneWidget);
    await tap(tester, find.text('Отмена'));
    expect((await folderRow('food')).deletedAt, isNull);
    expect(find.text('Выбрано: 2'), findsOneWidget);

    await tap(tester, find.text('Удалить'));
    await tap(tester, find.byKey(const ValueKey('purge-yes')));
    expect((await folderRow('food')).deletedAt, isNotNull);
    expect((await folderRow('home')).deletedAt, isNotNull);
    expect((await folderRow('repair')).parentId, isNull);
    expect((await item('a')).folderId, isNull);
    expect((await item('a')).deletedAt, isNull);

    await tap(tester, find.text('Отменить'));
    expect((await folderRow('food')).deletedAt, isNull);
    expect((await folderRow('repair')).parentId, 'home');
    expect((await item('a')).folderId, 'food');
    expect((await item('c')).folderId, 'home');
  });

  testWidgets('папка вместе с заметкой из неё: заметка в корзине, «Отменить» кладёт её обратно в папку', (tester) async {
    world.actionToasts = false;
    await seed();
    await open(tester);
    await hold(tester, folder('Еда'));
    await tap(tester, find.text('Борщ'));
    await tap(tester, find.text('Удалить'));
    expect(find.textContaining('1 заметка уйдёт в корзину'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('purge-yes')));
    expect((await item('a')).deletedAt, isNotNull);
    expect((await item('b')).deletedAt, isNull);
    expect((await folderRow('food')).deletedAt, isNotNull);

    // папка идёт мимо корзины: «Отменить» есть и при выключенных сообщениях
    await tap(tester, find.text('Отменить'));
    expect((await item('a')).deletedAt, isNull);
    expect((await item('a')).folderId, 'food');
    expect((await folderRow('food')).deletedAt, isNull);
  });

  testWidgets('«Ещё»: закрепить и убрать пачкой; «В папку» перекладывает', (tester) async {
    await seed();
    await open(tester);
    await hold(tester, find.text('Борщ'));
    await tap(tester, find.text('Сырники'));
    await tap(tester, find.text('Ещё'));
    await tap(tester, find.text('Закрепить'));
    expect((await item('a')).pinnedAt, isNotNull);
    expect((await item('b')).pinnedAt, isNotNull);
    await tap(tester, find.text('Отменить'));
    expect((await item('a')).pinnedAt, isNull);

    await hold(tester, find.text('Борщ'));
    await tap(tester, find.text('Ещё'));
    await tap(tester, find.text('Закрепить в уведомлениях'));
    expect((await item('a')).noticeAt, isNotNull);

    await hold(tester, find.text('Борщ'));
    await tap(tester, find.text('В папку'));
    await tap(tester, find.descendant(of: find.byType(FolderPickerSheet), matching: find.text('Дом')).first);
    expect((await item('a')).folderId, 'home');
  });

  testWidgets('монитор: удержание выбирает, Esc снимает, правый щелчок открывает меню', (tester) async {
    await seed();
    await open(tester, size: const Size(1600, 960));
    final card = find.byKey(const ValueKey('ws-card-a'));
    await hold(tester, card);
    await tap(tester, find.byKey(const ValueKey('ws-card-b')));
    expect(find.text('Выбрано: 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.textContaining('Выбрано'), findsNothing);

    await tester.tap(card, buttons: kSecondaryButton, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Закрепить'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await hold(tester, card);
    await tap(tester, find.byKey(const ValueKey('ws-home-folder-food')));
    await tap(tester, find.text('Удалить'));
    await tap(tester, find.byKey(const ValueKey('purge-yes')));
    expect((await item('a')).deletedAt, isNotNull);
    expect((await folderRow('food')).deletedAt, isNotNull);
  });

  testWidgets('монитор, папка: удержание тоже выбирает, шапка папки остаётся на месте', (tester) async {
    await seed();
    await open(tester, size: const Size(1600, 960));
    await tap(tester, find.byKey(const ValueKey('ws-home-folder-food')));
    // под вкладкой папки жива и главная с той же карточкой
    final card = find.descendant(of: find.byType(FolderScreen), matching: find.byKey(const ValueKey('ws-card-a')));
    final before = tester.getTopLeft(card);
    await hold(tester, card);
    expect(find.text('Выбрано: 1'), findsOneWidget);
    expect(tester.getTopLeft(card), before);
    await tap(tester, find.text('Выбрать все'));
    await tap(tester, find.text('Удалить'));
    expect((await item('a')).deletedAt, isNotNull);
    expect((await item('b')).deletedAt, isNotNull);
    expect((await item('c')).deletedAt, isNull);
  });
}
