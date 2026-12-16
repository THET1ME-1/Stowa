import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/item/note_swipe.dart';

import '../../helpers/test_app.dart';

/// Хозяин 15.12.2026: «чтобы заметки можно было листать, свайпая влево и вправо, палец справа
/// налево — прошлая, наоборот следующая (в настройках — поменять местами). В правке отключать.
/// Учитывать управление жестами, чтобы не было конфликта».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  // три заметки по времени: a раньше всех, c — последняя
  Future<void> open(WidgetTester tester, String id, {Map<String, String> bodies = const {}}) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (index, note) in ['a', 'b', 'c'].indexed) {
      final at = world.now.subtract(Duration(minutes: 10 - index));
      await world.db.into(world.db.items).insert(
        ItemsCompanion.insert(id: note, kind: ItemKind.note, title: 'Заметка $note', body: Value(bodies[note] ?? 'текст $note'), createdAt: at, updatedAt: at),
      );
    }
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    // как в itemRoute: перелистнутые открываются для чтения
    await tester.pumpWidget(world.wrap(NoteSwiper(id: id, builder: (shown, first) => ItemScreen(id: shown, forReading: !first))));
    await tester.pumpAndSettle();
  }

  // палец по середине экрана, мимо краёв
  Future<void> swipe(WidgetTester tester, double dx, {double from = 200}) async {
    await tester.dragFrom(Offset(from, 520), Offset(dx, 0));
    await tester.pumpAndSettle();
  }

  bool shows(String id) => find.text('Заметка $id').evaluate().isNotEmpty;

  testWidgets('палец справа налево — прошлая заметка, слева направо — следующая', (tester) async {
    await open(tester, 'b');
    await swipe(tester, -260);
    expect(shows('a'), isTrue);
    expect(shows('b'), isFalse);
    await swipe(tester, 260);
    expect(shows('b'), isTrue);
    await swipe(tester, 260);
    expect(shows('c'), isTrue);
  });

  testWidgets('в настройках стороны наоборот: справа налево — следующая', (tester) async {
    world.noteSwipeReversed = true;
    await open(tester, 'b');
    await swipe(tester, -260);
    expect(shows('c'), isTrue);
    await swipe(tester, 260);
    expect(shows('b'), isTrue);
  });

  testWidgets('дальше заметок нет — заметка остаётся и встаёт на место', (tester) async {
    await open(tester, 'c');
    await swipe(tester, 260);
    expect(shows('c'), isTrue);
    expect(tester.getTopLeft(find.byType(ItemScreen)).dx, 0);
  });

  testWidgets('короткий медленный сдвиг не листает', (tester) async {
    await open(tester, 'b');
    final gesture = await tester.startGesture(const Offset(200, 520));
    for (var step = 0; step < 6; step++) {
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(shows('b'), isTrue);
  });

  testWidgets('в правке листание выключено', (tester) async {
    // пустая заметка открывается в правке
    await open(tester, 'b', bodies: {'b': ''});
    expect(find.text('Готово'), findsOneWidget);
    await swipe(tester, -260);
    expect(find.byType(ItemScreen), findsOneWidget);
    expect(find.text('Готово'), findsOneWidget);
    expect(shows('a'), isFalse);
  });

  testWidgets('свайп от края экрана остаётся системе («назад» жестом)', (tester) async {
    await open(tester, 'b');
    await swipe(tester, 260, from: 8);
    expect(shows('b'), isTrue);
    await swipe(tester, -260, from: 392);
    expect(shows('b'), isTrue);
  });

  testWidgets('на пустую заметку перелистнули — она для чтения, листать можно дальше', (tester) async {
    // пустая по умолчанию открывается в правке, но не когда на неё перелистнули
    await open(tester, 'b', bodies: {'a': ''});
    await swipe(tester, -260);
    expect(shows('a'), isTrue);
    expect(find.text('Готово'), findsNothing);
    await swipe(tester, 260);
    expect(shows('b'), isTrue);
  });

  testWidgets('палец на блоке кода с прокруткой вбок двигает код, а не листает', (tester) async {
    await open(tester, 'b', bodies: {'b': '```\n${'x' * 400}\n```'});
    final code = find.byWidgetPredicate((widget) => widget is SingleChildScrollView && widget.scrollDirection == Axis.horizontal);
    expect(code, findsWidgets);
    await tester.dragFrom(tester.getCenter(code.first), const Offset(-260, 0));
    await tester.pumpAndSettle();
    expect(shows('b'), isTrue);
    expect(shows('a'), isFalse);
  });

  // хозяин 17.12.2026: «пролистывание заметок сопровождается чёрным фоном… мигает, если быстро
  // листать, почему не фоном приложения»
  testWidgets('за сдвинутой заметкой — фон приложения, а не чёрная пустота', (tester) async {
    await open(tester, 'b');
    final gesture = await tester.startGesture(const Offset(200, 520));
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.moveBy(const Offset(-80, 0));
    await tester.pump();
    final moving = find.descendant(of: find.byType(NoteSwiper), matching: find.byType(Transform));
    final fill = find.ancestor(of: moving.first, matching: find.byType(ColoredBox)).evaluate().map((element) => element.widget as ColoredBox);
    final background = Theme.of(tester.element(find.byType(NoteSwiper))).scaffoldBackgroundColor;
    expect(fill.any((box) => box.color == background), isTrue);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('палец тронул заметку — экран не строится заново и не мигает пустым', (tester) async {
    await open(tester, 'b');
    final before = tester.state(find.byType(ItemScreen));
    final gesture = await tester.startGesture(const Offset(200, 520));
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    expect(tester.state(find.byType(ItemScreen)), same(before));
    expect(shows('b'), isTrue);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(ItemScreen)), same(before));
  });

  testWidgets('с главной: перелистнули и вернулись — ошибок нет, карточки на месте', (tester) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (index, note) in ['a', 'b', 'c'].indexed) {
      final at = world.now.subtract(Duration(minutes: 10 - index));
      await world.db.into(world.db.items).insert(
        ItemsCompanion.insert(id: note, kind: ItemKind.note, title: 'Заметка $note', body: Value('текст $note'), createdAt: at, updatedAt: at),
      );
    }
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Заметка b').first);
    await tester.pumpAndSettle();
    expect(find.byType(NoteSwiper), findsOneWidget);
    await swipe(tester, -260);
    expect(find.descendant(of: find.byType(NoteSwiper), matching: find.text('Заметка a')), findsWidgets);
    Navigator.of(tester.element(find.byType(ItemScreen))).pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(NoteSwiper), findsNothing);
    // карточка, из которой заметка выросла, снова видна и нажимается
    expect(find.text('Заметка b').hitTestable(), findsWidgets);
  });

  test('мёртвые полосы — не уже системных и не уже 24 точек у краёв', () {
    const media = MediaQueryData(systemGestureInsets: EdgeInsets.only(left: 30, right: 30, bottom: 32), padding: EdgeInsets.only(bottom: 20));
    expect(swipeDeadZones(media), const EdgeInsets.only(left: 30, right: 30, bottom: 32));
    const buttons = MediaQueryData(padding: EdgeInsets.only(bottom: 48));
    expect(swipeDeadZones(buttons), const EdgeInsets.only(left: 24, right: 24, bottom: 48));
  });
}
