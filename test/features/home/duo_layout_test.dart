import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/home/folder_shelf.dart';
import 'package:stowa/app.dart' show appNavigator;
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

/// iPhone Duo по таблице Xcode 27.1: сложенный и раскрытый боком держат время и камеру в
/// полосе 84 справа, раскрытый вертикально — сверху. Хозяин 05.12.2026 одобрил макет: в полосе
/// у ленты папки и микрофон, у заметки её кнопки и «Дописать»; раскрытый боком — лента слева
/// от сгиба, заметка справа; сложил и раскрыл — открытая заметка не теряется.
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld()..ios = true);
  tearDown(() => world.dispose());

  const folded = (Size(466, 678), FakeViewPadding(right: 84, bottom: 34));
  const side = (Size(951, 669), FakeViewPadding(right: 84, bottom: 34));
  const tall = (Size(669, 951), FakeViewPadding(top: 82, bottom: 34));

  Future<void> note(String id, String title, int minutes) async {
    final at = world.now.subtract(Duration(minutes: minutes));
    await world.db.into(world.db.folders).insertOnConflictUpdate(FoldersCompanion.insert(id: 'trips', name: 'Поездки', icon: 'flight', shape: 'pill'));
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(title), folderId: const Value('trips'), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at),
    );
  }

  void screen(WidgetTester tester, (Size, FakeViewPadding) state) {
    tester.view.physicalSize = state.$1;
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = state.$2;
    tester.view.padding = state.$2;
  }

  Future<void> open(WidgetTester tester, (Size, FakeViewPadding) state) async {
    screen(tester, state);
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  List<String> notesShown(WidgetTester tester) => [for (final screen in tester.widgetList<ItemScreen>(find.byType(ItemScreen))) screen.id];

  testWidgets('сложен: папки столбиком в полосе справа, строка в одну полосу, микрофон внизу полосы', (tester) async {
    await note('a', 'Билеты', 1);
    await open(tester, folded);
    expect(find.byKey(const ValueKey('rail-all')), findsOneWidget);
    expect(find.byKey(const ValueKey('rail-trips')), findsOneWidget);
    expect(find.byType(FolderShelf), findsNothing, reason: 'пилюли папок ушли в полосу');
    expect(find.byKey(const ValueKey('line-row')), findsOneWidget);
    // всё полосы — правее ленты, в последних 84 точках
    expect(tester.getRect(find.byKey(const ValueKey('rail-trips'))).left, greaterThanOrEqualTo(466 - 84));
    expect(tester.getRect(find.byKey(const ValueKey('line-row'))).right, lessThanOrEqualTo(466 - 84));
    final mic = tester.getRect(find.byKey(const ValueKey('strip-mic')));
    expect(mic.left, greaterThanOrEqualTo(466 - 84));
    expect(mic.bottom, lessThanOrEqualTo(678 - 34));
    expect(tester.takeException(), isNull);
  });

  testWidgets('сложен: у открытой заметки её кнопки в полосе, «Дописать» внизу, нижней панели нет', (tester) async {
    await note('a', 'Билеты', 1);
    await open(tester, folded);
    await tester.tap(find.text('Билеты').first);
    await tester.pumpAndSettle();
    expect(notesShown(tester), ['a']);
    for (final icon in ['edit', 'add_alarm', 'tag', 'drive_file_move', 'keep', 'more_vert']) {
      final button = find.byKey(ValueKey('strip-$icon'));
      expect(button, findsOneWidget, reason: icon);
      expect(tester.getRect(button).left, greaterThanOrEqualTo(466 - 84), reason: icon);
    }
    expect(find.text('Дописать'), findsOneWidget);
    expect(tester.getRect(find.text('Дописать')).left, greaterThanOrEqualTo(466 - 84 - 2));

    // «Дописать» в полосе открывает правку, в полосе — «Готово»
    await tester.tap(find.text('Дописать'));
    await tester.pumpAndSettle();
    expect(find.text('Готово'), findsOneWidget);
    expect(find.byKey(const ValueKey('strip-undo')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('раскрыт боком: лента до сгиба, касание карточки открывает заметку справа, главная остаётся', (tester) async {
    await note('a', 'Билеты', 1);
    await note('b', 'Встреча', 2);
    await open(tester, side);
    // пока ничего не выбрано — справа первая заметка ленты
    expect(notesShown(tester), ['a']);
    expect(tester.getRect(find.byType(ItemScreen)).left, closeTo(951 / 2, 1));

    await tester.tap(find.text('Встреча').first);
    await tester.pumpAndSettle();
    expect(notesShown(tester), ['b']);
    // экран поверх не открылся: лента слева на месте, «назад» у заметки нет
    expect(find.byKey(const ValueKey('rail-all')), findsNothing);
    expect(tester.getRect(find.text('Билеты').first).right, lessThan(951 / 2));
    expect(find.byTooltip('Назад'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('сложил с заметкой справа — она на весь экран; раскрыл — снова справа', (tester) async {
    await note('a', 'Билеты', 1);
    await note('b', 'Встреча', 2);
    await open(tester, side);
    await tester.tap(find.text('Встреча').first);
    await tester.pumpAndSettle();

    screen(tester, folded);
    await tester.pumpAndSettle();
    expect(notesShown(tester), ['b']);
    expect(tester.getRect(find.byType(ItemScreen)).left, 0, reason: 'заметка на весь внешний экран');

    screen(tester, side);
    await tester.pumpAndSettle();
    expect(notesShown(tester), ['b']);
    expect(tester.getRect(find.byType(ItemScreen)).left, closeTo(951 / 2, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('открыл заметку на сложенном и раскрыл — она встаёт справа, лента слева', (tester) async {
    await note('a', 'Билеты', 1);
    await note('b', 'Встреча', 2);
    await open(tester, folded);
    await tester.tap(find.text('Встреча').first);
    await tester.pumpAndSettle();

    screen(tester, side);
    await tester.pumpAndSettle();
    expect(notesShown(tester), ['b']);
    expect(tester.getRect(find.byType(ItemScreen)).left, closeTo(951 / 2, 1));
    expect(find.text('Билеты'), findsWidgets);
  });

  testWidgets('сложил, когда поверх главной открыты настройки, — заметка на них не ложится', (tester) async {
    await note('a', 'Билеты', 1);
    await open(tester, side);
    await tester.tap(find.text('Билеты').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();

    screen(tester, folded);
    await tester.pumpAndSettle();
    appNavigator.currentState!.pop();
    await tester.pumpAndSettle();
    // настройки закрыли — под ними главная, а не заметка
    expect(notesShown(tester), isEmpty);
    expect(find.byKey(const ValueKey('rail-all')), findsOneWidget);
  });

  testWidgets('закрыл заметку на сложенном — раскрыл и сложил снова, экраном она не всплывает', (tester) async {
    await note('a', 'Билеты', 1);
    await note('b', 'Встреча', 2);
    await open(tester, folded);
    await tester.tap(find.text('Встреча').first);
    await tester.pumpAndSettle();
    appNavigator.currentState!.pop();
    await tester.pumpAndSettle();

    screen(tester, side);
    await tester.pumpAndSettle();
    // справа — последняя открытая
    expect(notesShown(tester), ['b']);
    screen(tester, folded);
    await tester.pumpAndSettle();
    expect(notesShown(tester), isEmpty);
    expect(find.byKey(const ValueKey('rail-all')), findsOneWidget);
  });

  testWidgets('удалил заметку справа через «⋮» — встаёт следующая, «Отменить» возвращает', (tester) async {
    await note('a', 'Билеты', 1);
    await note('b', 'Встреча', 2);
    await open(tester, side);
    await tester.tap(find.text('Встреча').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('strip-more_vert')));
    await tester.pumpAndSettle();
    // экран низкий: меню прокручивается
    await tester.ensureVisible(find.text('Удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(notesShown(tester), ['a']);
    expect(find.text('Встреча'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('холст на раскрытом открывается своим экраном во всю ширину', (tester) async {
    await note('a', 'Билеты', 1);
    final at = world.now;
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: 'c', kind: ItemKind.canvas, title: 'Доска', body: const Value('{}'), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at),
    );
    await open(tester, side);
    await tester.tap(find.text('Доска').first);
    await tester.pumpAndSettle();
    final canvas = find.byWidgetPredicate((widget) => widget is ItemScreen && widget.id == 'c');
    expect(canvas, findsOneWidget);
    expect(tester.getRect(canvas).left, 0);
    expect(tester.takeException(), isNull);
  });

  for (final (name, state, keyboard) in [('сложен', folded, 300.0), ('раскрыт боком', side, 330.0)]) {
    testWidgets('$name: правка с клавиатурой — «Готово» в полосе целиком, без переполнения', (tester) async {
      await note('a', 'Билеты', 1);
      await open(tester, state);
      if (state == folded) {
        await tester.tap(find.text('Билеты').first);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Дописать'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      tester.view.padding = FakeViewPadding(right: 84, bottom: 0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final done = tester.getRect(find.text('Готово'));
      expect(done.bottom, lessThanOrEqualTo(state.$1.height - keyboard));
      expect(done.left, greaterThanOrEqualTo(state.$1.width - 84 - 2));
    });
  }

  testWidgets('сложен: папка из столбика — её поиск и «⋮» в полосе, внизу микрофон', (tester) async {
    await note('a', 'Билеты', 1);
    await open(tester, folded);
    await tester.tap(find.byKey(const ValueKey('rail-trips')));
    await tester.pumpAndSettle();
    for (final icon in ['search', 'more_vert']) {
      expect(tester.getRect(find.byKey(ValueKey('strip-$icon'))).left, greaterThanOrEqualTo(466 - 84), reason: icon);
    }
    expect(tester.getRect(find.byKey(const ValueKey('strip-mic'))).left, greaterThanOrEqualTo(466 - 84));
    expect(find.byKey(const ValueKey('line-row')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('раскрыт вертикально: полосы нет, шапка и папки как на телефоне', (tester) async {
    await note('a', 'Билеты', 1);
    await open(tester, tall);
    expect(find.byKey(const ValueKey('rail-all')), findsNothing);
    expect(find.byType(FolderShelf), findsOneWidget);
    expect(find.byKey(const ValueKey('line-row')), findsNothing);
  });

  testWidgets('iPhone боком (отступы с обеих сторон) и Android с отступом справа — без полосы', (tester) async {
    await note('a', 'Билеты', 1);
    await open(tester, (const Size(956, 440), const FakeViewPadding(left: 62, right: 62, bottom: 21)));
    expect(find.byKey(const ValueKey('rail-all')), findsNothing);
    await tester.pumpWidget(const SizedBox());

    world.ios = false;
    await open(tester, folded);
    expect(find.byKey(const ValueKey('rail-all')), findsNothing);
    expect(find.byType(FolderShelf), findsOneWidget);
  });
}
