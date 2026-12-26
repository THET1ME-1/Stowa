import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

// тестировщик 23.12: «выбрать, когда и сколько раз напоминать»
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<Item> saved() => world.db.select(world.db.items).getSingle();
  DateTime tomorrow(int hour) => DateTime(world.now.year, world.now.month, world.now.day + 1, hour);

  Future<void> open(WidgetTester tester, {String body = 'Стрижка', DateTime? at, String? before}) async {
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Стрижка', body: Value(body), createdAt: world.now, updatedAt: world.now, reminderAt: Value(at), remindBefore: Value(before)),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder lead(int minutes) => find.byKey(ValueKey('lead-$minutes'));

  testWidgets('плашка заметки: отметки видны, выбор ложится сразу, под каждой — когда прозвенит', (tester) async {
    await open(tester, at: tomorrow(12), before: '60,0');
    expect(find.text('За\u00A0час, в\u00A0срок'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('item-leads')));
    expect(find.text('Завтра в 11:00'), findsOneWidget);
    await tap(tester, lead(10));
    expect((await saved()).remindBefore, '60,10,0');
    await tap(tester, lead(0));
    expect((await saved()).remindBefore, '60,10');
    expect((await saved()).reminderAt, tomorrow(12));
  });

  testWidgets('отметка, чьё время прошло, не предлагается', (tester) async {
    await open(tester, at: world.now.add(const Duration(minutes: 45)), before: null);
    await tap(tester, find.byKey(const ValueKey('item-leads')));
    expect(lead(30), findsOneWidget);
    expect(lead(60), findsNothing);
    expect(lead(1440), findsNothing);
  });

  testWidgets('своё время: единица и число калькулятором', (tester) async {
    await open(tester, at: DateTime(world.now.year, world.now.month, world.now.day + 9, 12), before: '60');
    await tap(tester, find.byKey(const ValueKey('item-leads')));
    await tap(tester, find.byKey(const ValueKey('lead-custom')));
    await tap(tester, find.text('Дни'));
    await tap(tester, find.descendant(of: find.byKey(const ValueKey('number-pad')), matching: find.text('3')));
    await tap(tester, find.byKey(const ValueKey('pad-done')));
    expect((await saved()).remindBefore, '4320,60');
    expect(find.text('За 3 дня'), findsOneWidget);
  });

  testWidgets('перенесли время в тексте — отметки прежние; назвали новую — берётся она', (tester) async {
    await open(tester, body: 'стрижка завтра в 12', at: tomorrow(12), before: '1440,60');
    Future<void> rewrite(String text) async {
      await tester.tap(find.byTooltip('Править'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, text);
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
    }

    await rewrite('стрижка завтра в 15');
    // «за день» до завтрашних 15:00 ещё впереди только с утра: прошедшие отпадают сами
    expect((await saved()).reminderAt, tomorrow(15));
    expect((await saved()).remindBefore, contains('60'));
    await rewrite('стрижка завтра в 15, напомни за 2 часа');
    expect((await saved()).remindBefore, '120');
  });

  testWidgets('время вписали в готовую заметку — событие получает отметки из настроек', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Править'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Стрижка завтра в 12');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(((await saved()).reminderAt, (await saved()).remindBefore), (tomorrow(12), '60,0'));
  });

  testWidgets('убрали напоминание и вернули — отметки целы', (tester) async {
    await open(tester, at: tomorrow(12), before: '60,0');
    await tap(tester, find.byKey(const ValueKey('item-reminder')));
    await tap(tester, find.text('Убрать напоминание'));
    expect(((await saved()).reminderAt, (await saved()).remindBefore), (null, null));
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(((await saved()).reminderAt, (await saved()).remindBefore), (tomorrow(12), '60,0'));
  });

  group('строка', () {
    Future<void> type(WidgetTester tester, String text) async {
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(world.app());
      await tester.pumpAndSettle();
      await tester.showKeyboard(find.byType(TextField));
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
    }

    testWidgets('касание чипа меняет отметки до отправки', (tester) async {
      await type(tester, 'стрижка завтра в 12');
      expect(find.text('Завтра в 12:00 · за час, в срок'), findsOneWidget);
      await tester.tap(find.text('Завтра в 12:00 · за час, в срок'));
      await tester.pumpAndSettle();
      await tap(tester, lead(30));
      await tap(tester, lead(60));
      await tester.tapAt(const Offset(400, 10));
      await tester.pumpAndSettle();
      expect(find.text('Завтра в 12:00 · за 30 минут, в срок'), findsOneWidget);
      await tester.tap(find.text('Закинуть').last);
      await tester.pumpAndSettle();
      expect((await saved()).remindBefore, '30,0');
    });

    testWidgets('«напомни в 11» — прежний чип и звонок ровно в срок', (tester) async {
      await type(tester, 'напомни завтра в 11 позвонить');
      expect(find.text('Напомню завтра в 11:00'), findsOneWidget);
      await tester.tap(find.text('Закинуть').last);
      await tester.pumpAndSettle();
      expect((await saved()).remindBefore, isNull);
    });
  });
}
