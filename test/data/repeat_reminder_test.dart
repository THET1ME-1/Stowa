import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/recurrence.dart';
import 'package:stowa/services/reminder_actions.dart';
import 'package:stowa/services/reminder_service.dart';

class _Port extends SilentNotificationPort {
  final planned = <Reminder>[];

  @override
  Future<void> cancelAll() async => planned.clear();

  @override
  Future<void> schedule(Reminder one) async => planned.add(one);
}

void main() {
  // понедельник, 4 января 2027, 9:00
  final monday = DateTime(2027, 1, 4, 9);
  final weekly = Recurrence.parse('FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0')!;
  final daily = Recurrence.parse('FREQ=DAILY;BYHOUR=9;BYMINUTE=0')!;
  late AppDatabase db;
  late DateTime now;
  late ItemsRepository items;

  Future<void> add(String id, DateTime at, {Recurrence? repeat, List<int> before = const [0]}) async {
    await db.into(db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: 'Мусор', createdAt: DateTime(2027), updatedAt: DateTime(2027)));
    await items.setReminder(id, at, before: before, repeat: Value(repeat));
  }

  Future<Item> item(String id) => (db.select(db.items)..where((t) => t.id.equals(id))).getSingle();

  setUp(() {
    db = AppDatabase.memory();
    now = DateTime(2027, 1, 3, 12);
    items = ItemsRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('серия звенит сама, без «Готово»: номера у повторов разные', () async {
    await add('a', monday, repeat: weekly);
    final rings = await items.watchReminders().first;
    expect(rings.take(3).map((one) => one.at), [monday, DateTime(2027, 1, 11, 9), DateTime(2027, 1, 18, 9)]);
    expect(rings.map((one) => one.notification).toSet(), hasLength(rings.length));
    expect(rings.map((one) => one.id).toSet(), {'a'});
    // прежний уходит из шторки, когда приходит следующий
    expect(rings.first.until, rings[1].at);
  });

  test('«Готово» закрывает один раз, снять — закончить серию', () async {
    await add('a', monday, repeat: weekly);
    now = monday;
    await handleReminderAction(items, actionId: reminderDone, itemId: 'a', now: now);
    expect(((await item('a')).reminderAt, (await item('a')).remindRepeat), (DateTime(2027, 1, 11, 9), '$weekly'));
    final before = await items.clearReminder('a');
    expect(((await item('a')).reminderAt, (await item('a')).remindRepeat), (null, null));
    await items.restoreReminder('a', before);
    expect(((await item('a')).reminderAt, (await item('a')).remindRepeat), (DateTime(2027, 1, 11, 9), '$weekly'));
  });

  test('«Готово» заранее и после пропуска двигает дальше того раза, который видел человек', () async {
    await add('a', monday, repeat: weekly);
    await items.completeReminder('a', now);
    expect((await item('a')).reminderAt, DateTime(2027, 1, 11, 9));
    // 11-е пропущено, на карточке уже 18-е
    now = DateTime(2027, 1, 13);
    expect((await items.watchUpcoming(now).first).single.reminderAt, DateTime(2027, 1, 18, 9));
    await items.completeReminder('a', now, shown: DateTime(2027, 1, 18, 9));
    expect((await item('a')).reminderAt, DateTime(2027, 1, 25, 9));
  });

  test('разовое «Готово» снимает, как и раньше', () async {
    await add('a', monday);
    final before = await items.completeReminder('a', monday);
    expect((await item('a')).reminderAt, isNull);
    await items.restoreReminder('a', before);
    expect((await item('a')).reminderAt, monday);
  });

  test('«Через час» серию не сдвигает', () async {
    await add('a', monday, repeat: weekly);
    now = monday;
    final again = await handleReminderAction(items, actionId: reminderSnooze, itemId: 'a', now: now);
    expect((again!.at, again.buttons), (DateTime(2027, 1, 4, 10), ReminderButtons.due));
    expect((await item('a')).reminderAt, monday);
    final rings = [for (final one in await items.watchReminders().first) if (one.at.isAfter(now)) one.at];
    expect(rings.take(2), [DateTime(2027, 1, 4, 10), DateTime(2027, 1, 11, 9)]);
    await items.completeReminder('a', DateTime(2027, 1, 4, 10));
    expect(((await item('a')).reminderAt, (await item('a')).remindAgain), (DateTime(2027, 1, 11, 9), null));
  });

  test('отметки заранее — у каждого раза, даже если к первому уже не успевают', () async {
    now = DateTime(2027, 1, 4, 8, 30);
    await add('a', monday, repeat: weekly, before: [60, 0]);
    expect((await item('a')).remindBefore, '60,0');
    final rings = [for (final one in await items.watchReminders().first) if (one.at.isAfter(now)) one.at];
    expect(rings.take(3), [monday, DateTime(2027, 1, 11, 8), DateTime(2027, 1, 11, 9)]);
  });

  test('перенос одного раза серию не меняет, снятое время убирает и повтор', () async {
    await add('a', monday, repeat: weekly);
    await items.setReminder('a', DateTime(2027, 1, 5, 15));
    expect((await item('a')).remindRepeat, '$weekly');
    await items.completeReminder('a', DateTime(2027, 1, 5, 15));
    expect((await item('a')).reminderAt, DateTime(2027, 1, 11, 9));
    await items.setReminder('a', null);
    expect((await item('a')).remindRepeat, isNull);
  });

  test('повторы не вытесняют разовые из потолка будильников', () async {
    await add('a', monday, repeat: daily);
    await add('b', monday, repeat: daily);
    await add('far', DateTime(2027, 6, 1, 9));
    final port = _Port();
    await ReminderService(port).sync(await items.watchReminders().first, now);
    expect(port.planned.length, 50);
    expect(port.planned.map((one) => one.id), contains('far'));
  });

  test('«Планы»: и пропущенные, и по месту', () async {
    await add('late', DateTime(2027, 1, 2, 9));
    await add('rep', DateTime(2026, 12, 28, 9), repeat: weekly);
    await db.into(db.items).insert(
      ItemsCompanion.insert(id: 'shop', kind: ItemKind.note, title: 'Хлеб', createdAt: DateTime(2027), updatedAt: DateTime(2027), remindPlace: const Value(PlaceReminderKind.shop)),
    );
    final plans = {for (final one in await items.watchPlans().first) one.card.id: one};
    expect(plans.keys.toSet(), {'late', 'rep', 'shop'});
    expect(plans['shop']!.place!.kind, PlaceReminderKind.shop);
    expect((plans['rep']!.at, plans['rep']!.repeat), (DateTime(2026, 12, 28, 9), weekly));
  });
}
