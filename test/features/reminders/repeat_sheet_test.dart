import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/recurrence.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> show(WidgetTester tester, Widget app) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  Future<Item> saved() => world.db.select(world.db.items).getSingle();
  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('страница заметки: повтор ставится, дни недели отмечаются по одному, «Не повторять» оставляет напоминание', (tester) async {
    final at = DateTime(world.now.year, world.now.month, world.now.day + 1, 12);
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Бассейн', body: const Value('Бассейн'), createdAt: world.now, updatedAt: world.now, reminderAt: Value(at)),
    );
    await show(tester, world.wrap(const ItemScreen(id: 'a')));
    await tap(tester, 'item-repeat');
    await tap(tester, 'repeat-week');
    var rule = Recurrence.parse((await saved()).remindRepeat)!;
    expect((rule.unit, rule.weekdays.single, (await saved()).reminderAt), (RepeatUnit.week, at.weekday, at));
    final other = at.weekday == 1 ? 2 : 1;
    await tap(tester, 'repeat-day-$other');
    rule = Recurrence.parse((await saved()).remindRepeat)!;
    expect(rule.weekdays, {at.weekday, other});
    await tap(tester, 'repeat-never');
    expect(((await saved()).remindRepeat, (await saved()).reminderAt), (null, at));
  });

  testWidgets('строка: «каждый понедельник» сохраняется серией, чип называет повтор и даёт его сменить', (tester) async {
    await show(tester, world.app());
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'каждый понедельник вынести мусор');
    await tester.pumpAndSettle();
    expect(find.textContaining('каждый понедельник', findRichText: false), findsWidgets);
    await tap(tester, 'reminder');
    await tap(tester, 'lead-repeat');
    await tap(tester, 'repeat-day-4');
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Закинуть').first);
    await tester.pumpAndSettle();
    final item = await saved();
    expect((item.title, item.remindRepeat), ('Вынести мусор', 'FREQ=WEEKLY;BYDAY=MO,TH;BYHOUR=9;BYMINUTE=0'));
    expect({1, 4}, contains(item.reminderAt!.weekday));
  });
}
