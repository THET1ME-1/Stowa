import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/reminder_service.dart';

class _FakePort implements NotificationPort {
  final scheduled = <int, ({String title, String body, DateTime at, String payload})>{};
  var cancels = 0;
  var asked = 0;

  @override
  Future<void> ensurePermission() async => asked++;

  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled.clear();
  }

  /// Все будильники по порядку, со временем: пересчёт снимает поставленные, а показанные
  /// сразу (пропущенные на компьютере) остаются здесь.
  final history = <(String, DateTime)>[];

  @override
  Future<void> schedule(Reminder one) async {
    scheduled[one.notification] = (title: one.title, body: one.body, at: one.at, payload: one.id);
    history.add((one.id, one.at));
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {}

  @override
  Future<void> scheduleQuiet({required int id, required String title, required String body, required DateTime at, required String payload}) async {}

  @override
  Future<void> showPinned({required int id, required String title, required String body, required String payload, required bool private}) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<List<int>> activePinned() async => const [];
}

void main() {
  final now = DateTime(2026, 11, 3, 12);
  late _FakePort port;
  late ReminderService service;

  setUp(() {
    port = _FakePort();
    service = ReminderService(port);
  });

  test('напоминание из будущего ставится будильником на своё время, тап откроет вещь', () async {
    await service.sync([Reminder(id: 'tooth', title: 'Зубной', body: 'взять снимок', at: DateTime(2026, 11, 4, 10))], now);
    final one = port.scheduled.values.single;
    expect(one.at, DateTime(2026, 11, 4, 10));
    expect(one.title, 'Зубной');
    expect(one.body, 'взять снимок');
    expect(one.payload, 'tooth');
  });

  test('компьютер: срок пришёл, пока Stowa была закрыта, — напоминание сразу при запуске и один раз', () async {
    // Stowa закрыли в 9:00, открыли в 12:00
    service = ReminderService(port, missedSince: DateTime(2026, 11, 3, 9));
    final reminders = [
      Reminder(id: 'before', title: 'Ещё до закрытия', body: '', at: DateTime(2026, 11, 3, 8)),
      Reminder(id: 'missed', title: 'Пока было закрыто', body: '', at: DateTime(2026, 11, 3, 10, 30)),
      Reminder(id: 'later', title: 'Вечером', body: '', at: DateTime(2026, 11, 3, 19)),
    ];
    await service.sync(reminders, now);
    expect(port.history, contains(('missed', now)));
    expect(port.history.map((one) => one.$1), isNot(contains('before')));
    expect(port.scheduled.values.single.payload, 'later');
    // следующий пересчёт того же запуска пропущенное не повторяет
    port.history.clear();
    await service.sync([...reminders, Reminder(id: 'new', title: 'Новое', body: '', at: DateTime(2026, 11, 3, 20))], now.add(const Duration(minutes: 5)));
    expect(port.history.map((one) => one.$1), isNot(contains('missed')));
  });

  test('пересчёт при открытии разрешение не спрашивает: окно — только по действию человека', () async {
    await service.sync([Reminder(id: 'tooth', title: 'Зубной', body: '', at: DateTime(2026, 11, 4, 10))], now);
    expect(port.scheduled, hasLength(1));
    expect(port.asked, 0);
  });

  test('текст под заголовком: первая живая строка после заголовка, без разметки, коротко', () {
    expect(reminderText('Зубной', 'Зубной\n\n- [ ] взять снимок\n- [ ] деньги'), 'взять снимок');
    expect(reminderText('Зубной', 'Зубной'), '');
    // из первой строки уже сделан заголовок, даже если дата из неё ушла
    expect(reminderText('Позвонить маме', 'Позвонить маме сегодня в 15:26\n- [ ] спросить про дачу'), 'спросить про дачу');
    expect(reminderText('Позвонить маме', 'Позвонить маме сегодня в 15:26'), '');
    expect(reminderText('Купить', '## Купить\n**молоко** и хлеб'), 'молоко и хлеб');
    expect(reminderText('Долго', 'Долго\n${'а' * 200}').length, lessThanOrEqualTo(120));
  });

  test('текст под заголовком: картинки пропускаются, ссылки — своими словами', () {
    // так уведомление у места показало «![[attachments/p102.webp]]» (ролик для Apple, 04.12)
    expect(reminderText('Raspberry tart', 'Raspberry tart\n![[attachments/p102.webp]]\nShortcrust, vanilla cream'), 'Shortcrust, vanilla cream');
    expect(reminderText('Торт', 'Торт\n![фото](https://example.com/a.jpg)\nкрем'), 'крем');
    expect(reminderText('Торт', 'Торт\nрецепт в [[Выпечка|тетради]] и [[Крем]]'), 'рецепт в тетради и Крем');
    expect(reminderText('Торт', 'Торт\nсм. [сайт](https://example.com) и фото ![[a.png]]'), 'см. сайт и фото');
    expect(reminderText('Фото', 'Фото\n![[a.png]] ![[b.png]]'), '');
  });

  test('текст под своим заголовком: первая строка — уже текст, её не пропускаем', () {
    // демо-заметка проверки Apple: заголовок — имя файла, текст начинается сразу с описания
    expect(reminderText('Raspberry tart', 'Shortcrust, vanilla cream, fresh raspberries\n![[attachments/p102.webp]]'), 'Shortcrust, vanilla cream, fresh raspberries');
    expect(reminderText('Raspberry tart', '![[attachments/p102.webp]]\nShortcrust, vanilla cream'), 'Shortcrust, vanilla cream');
  });

  test('заголовок, вырезанный из первой строки с датой или местом, не повторяется под ним', () {
    // ревью 04.12.2026: разбор уносит время и место, а заголовок пишется с заглавной
    expect(reminderText('Зубной', '23 декабря 13:00 зубной'), '');
    expect(reminderText('Купить хлеб', 'напомни дома купить хлеб\nбородинский'), 'бородинский');
    expect(reminderText('Купить молоко', 'купить молоко завтра в 10'), '');
  });

  test('прошедшее не ставится, ближайшие первыми и не больше полусотни', () async {
    await service.sync([
      Reminder(id: 'old', title: 'Было', body: '', at: now.subtract(const Duration(hours: 1))),
      for (var index = 0; index < 60; index++) Reminder(id: 'r$index', title: 'Дело $index', body: '', at: now.add(Duration(hours: 60 - index))),
    ], now);
    expect(port.scheduled, hasLength(50));
    expect(port.scheduled.values.any((one) => one.payload == 'old'), isFalse);
    expect(port.scheduled.values.any((one) => one.payload == 'r59'), isTrue);
  });

  test('сняли напоминание — будильник пропал; тот же список второй раз не дёргает систему', () async {
    final tooth = Reminder(id: 'tooth', title: 'Зубной', body: '', at: DateTime(2026, 11, 4, 10));
    await service.sync([tooth], now);
    await service.sync([tooth], now);
    expect(port.cancels, 1);
    await service.sync(const [], now);
    expect(port.scheduled, isEmpty);
  });

  test('у одной вещи всегда один и тот же номер уведомления', () {
    expect(notificationId('tooth'), notificationId('tooth'));
    expect(notificationId('tooth'), isNot(notificationId('teeth')));
    expect(notificationId('tooth'), inInclusiveRange(0, 0x7fffffff));
  });

  test('iPhone: у напоминания «Готово» и «Через час», у закреплённой «Убрать», все без открытия приложения', () {
    final categories = darwinCategories(done: 'Готово', snooze: 'Через час', seen: 'Понятно', remove: 'Убрать');
    final byId = {for (final one in categories) one.identifier: one};
    // раннее: «Готово» сняло бы и следующие отметки
    expect(byId[earlyCategory]!.actions.map((action) => (action.identifier, action.title)), [(reminderSeen, 'Понятно'), (reminderSnooze, 'Через час')]);
    expect(byId[soonCategory]!.actions.map((action) => action.identifier), [reminderSeen]);
    expect(byId[reminderCategory]!.actions.map((action) => (action.identifier, action.title)), [(reminderDone, 'Готово'), (reminderSnooze, 'Через час')]);
    expect(byId[pinnedCategory]!.actions.map((action) => (action.identifier, action.title)), [(noticeRemoveAction, 'Убрать')]);
    // кнопка с `foreground` открыла бы приложение и ушла бы мимо фонового обработчика
    for (final action in categories.expand((one) => one.actions)) {
      expect(action.options, isEmpty);
    }
  });

  // тестировщик 23.12: «напоминать, когда оно уже должно начаться, как будто бесполезно»
  group('напоминание заранее', () {
    List<Reminder> haircut({List<int> leads = const [1440, 60, 0], DateTime? again}) => remindersOf(
      id: 'cut',
      title: 'Стрижка',
      body: 'взять карту',
      at: DateTime(2026, 11, 5, 12),
      leads: leads,
      again: again,
      when: (event, from) => 'В ${event.hour}:00',
    );

    test('каждая отметка — свой будильник со своим номером, касание ведёт в одну заметку', () async {
      await service.sync(haircut(), now);
      expect(port.scheduled, hasLength(3));
      expect(port.history, [('cut', DateTime(2026, 11, 4, 12)), ('cut', DateTime(2026, 11, 5, 11)), ('cut', DateTime(2026, 11, 5, 12))]);
      // номер «в срок» прежний: будильник, поставленный прошлой версией, заменится, а не удвоится
      expect(port.scheduled.keys, contains(notificationId('cut')));
    });

    test('раннее называет время события, в срок — нет', () {
      expect(haircut().map((one) => one.body), ['В 12:00\nвзять карту', 'В 12:00\nвзять карту', 'взять карту']);
    });

    test('кнопки: до события больше часа, час и меньше, в срок', () {
      expect(haircut().map((one) => one.buttons), [ReminderButtons.early, ReminderButtons.soon, ReminderButtons.due]);
      final only = haircut(leads: const [60]).single;
      expect((only.buttons, only.until), (ReminderButtons.soon, null));
    });

    test('прежнее уходит из шторки, когда приходит следующее', () {
      expect(haircut().map((one) => one.until), [DateTime(2026, 11, 5, 11), DateTime(2026, 11, 5, 12), null]);
    });

    test('отложенное звенит между отметками', () {
      final rings = haircut(again: DateTime(2026, 11, 4, 13));
      expect(rings.map((one) => one.at), [DateTime(2026, 11, 4, 12), DateTime(2026, 11, 4, 13), DateTime(2026, 11, 5, 11), DateTime(2026, 11, 5, 12)]);
      expect(rings.map((one) => one.notification).toSet(), hasLength(4));
    });

    test('прошедшая отметка не ставится, остальные живут', () async {
      await service.sync(haircut(), DateTime(2026, 11, 5, 10));
      expect(port.history.map((one) => one.$2), [DateTime(2026, 11, 5, 11), DateTime(2026, 11, 5, 12)]);
    });

    test('компьютер: пропущено несколько отметок одной заметки — показывается последняя', () async {
      service = ReminderService(port, missedSince: DateTime(2026, 11, 4, 9));
      final morning = DateTime(2026, 11, 5, 11, 30);
      await service.sync(haircut(), morning);
      expect(port.history, [('cut', morning), ('cut', DateTime(2026, 11, 5, 12))]);
    });
  });

  test('закреплённое узнаётся и по каналу Android, и по стопке iPhone', () {
    expect(isPinnedNotification(channelId: 'pinned'), isTrue);
    expect(isPinnedNotification(groupKey: pinnedGroup), isTrue);
    expect(isPinnedNotification(channelId: 'reminders'), isFalse);
    expect(isPinnedNotification(), isFalse);
  });
}
