import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/plans/plans_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  DateTime day(int shift, int hour) => DateTime(world.now.year, world.now.month, world.now.day + shift, hour);
  const daily = 'FREQ=DAILY;BYHOUR=9;BYMINUTE=0';

  Future<void> note(String id, String title, {DateTime? at, String? repeat, PlaceReminderKind? place}) => world.db.into(world.db.items).insert(
    ItemsCompanion.insert(
      id: id,
      kind: ItemKind.note,
      title: title,
      body: Value(title),
      sortState: const Value(SortState.sorted),
      reminderAt: Value(at),
      remindRepeat: Value(repeat),
      remindPlace: Value(place),
      createdAt: world.now,
      updatedAt: world.now,
    ),
  );

  Future<Item> item(String id) => (world.db.select(world.db.items)..where((t) => t.id.equals(id))).getSingle();

  Future<void> show(WidgetTester tester, Widget app, {double width = 400}) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  testWidgets('дни по порядку: просрочено, завтра, дальше, по месту; касание открывает заметку', (tester) async {
    await note('late', 'Счёт', at: day(-1, 9));
    await note('next', 'Стрижка', at: day(1, 12));
    await note('far', 'Билет', at: day(5, 12));
    await note('shop', 'Хлеб', place: PlaceReminderKind.shop);
    await show(tester, world.wrap(const PlansScreen()));
    final order = [for (final title in ['Просрочено', 'Завтра', 'Билет', 'По месту']) tester.getTopLeft(find.text(title)).dy];
    expect(order, [...order]..sort());
    await tester.tap(find.text('Стрижка'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemScreen), findsOneWidget);
  });

  testWidgets('галочка у повтора закрывает один раз, у разового снимает; «Отменить» возвращает', (tester) async {
    await note('rep', 'Таблетка', at: day(1, 9), repeat: daily);
    await note('one', 'Стрижка', at: day(1, 12));
    await show(tester, world.wrap(const PlansScreen()));
    expect(find.text('Каждый день'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan-done-rep')));
    await tester.pumpAndSettle();
    expect((await item('rep')).reminderAt, day(2, 9));
    await tester.tap(find.byKey(const ValueKey('plan-done-one')));
    await tester.pumpAndSettle();
    expect((await item('one')).reminderAt, isNull);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect((await item('one')).reminderAt, day(1, 12));
  });

  testWidgets('касание времени переносит, у повтора — только этот раз', (tester) async {
    await note('rep', 'Таблетка', at: day(1, 9), repeat: daily);
    await show(tester, world.wrap(const PlansScreen()));
    await tester.tap(find.byKey(const ValueKey('plan-move-rep')));
    await tester.pumpAndSettle();
    expect(find.text('Перенести только этот раз'), findsOneWidget);
    await tester.tap(find.text('Через неделю'));
    await tester.pumpAndSettle();
    expect(((await item('rep')).reminderAt, (await item('rep')).remindRepeat), (day(7, 9), daily));
  });

  testWidgets('давние свёрнуты, «Снять все» убирает их разом и возвращает', (tester) async {
    await note('a', 'Старое', at: day(-30, 9));
    await note('b', 'Древнее', at: day(-60, 9));
    await show(tester, world.wrap(const PlansScreen()));
    expect(find.text('Старое'), findsNothing);
    await tester.tap(find.text('Больше недели назад · 2'));
    await tester.pumpAndSettle();
    expect(find.text('Старое'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plans-clear')));
    await tester.pumpAndSettle();
    expect((await item('a')).reminderAt, isNull);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(((await item('a')).reminderAt, (await item('b')).reminderAt), (day(-30, 9), day(-60, 9)));
  });

  testWidgets('пусто — один пример, как написать', (tester) async {
    await show(tester, world.wrap(const PlansScreen()), width: 320);
    expect(find.textContaining('каждый понедельник'), findsOneWidget);
  });

  for (final layout in HomeLayout.values) {
    testWidgets('вход с главной, ${layout.name}: кнопка у напоминаний, без них — строка просроченных', (tester) async {
      world.homeLayout = layout;
      await note('next', 'Стрижка', at: day(1, 12));
      await show(tester, world.app(), width: 320);
      await tester.tap(find.byKey(const ValueKey('home-plans')));
      await tester.pumpAndSettle();
      expect(find.byType(PlansScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
      await (world.db.update(world.db.items)).write(ItemsCompanion(reminderAt: Value(day(-1, 9))));
      await tester.pumpAndSettle();
      expect(find.text('Планы, просрочено · 1'), findsOneWidget);
      // только давнее: главная о нём молчит, но в «Планы» попасть можно
      await (world.db.update(world.db.items)).write(ItemsCompanion(reminderAt: Value(day(-40, 9))));
      await tester.pumpAndSettle();
      expect(find.text('Планы'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-plans')));
      await tester.pumpAndSettle();
      expect(find.byType(PlansScreen), findsOneWidget);
    });
  }
}
