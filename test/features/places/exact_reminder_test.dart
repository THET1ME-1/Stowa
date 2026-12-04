import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/places/exact_alarm_card.dart';
import 'package:stowa/features/places/reminder_permissions.dart';
import 'package:stowa/l10n/app_localizations.dart';
import 'package:stowa/services/reminder_service.dart';

import '../../helpers/test_app.dart';

/// Точные будильники в Google Play — только по просьбе человека (SCHEDULE_EXACT_ALARM): без
/// разрешения напоминание приходит с опозданием, поэтому сразу после постановки — плашка.
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> remind(WidgetTester tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(Scaffold(
      body: Consumer(
        builder: (context, ref, _) => TextButton(
          onPressed: () => askTimeReminder(providersOf(context), ScaffoldMessenger.of(context), L.of(context)),
          child: const Text('поставить'),
        ),
      ),
    )));
    await tester.tap(find.text('поставить'));
    await tester.pumpAndSettle();
  }

  testWidgets('точное время не разрешено — плашка, «Разрешить» ведёт в настройки', (tester) async {
    world.exactAlarms.granted = false;
    await remind(tester);
    expect(find.text('Чтобы напоминание пришло минута в минуту, разрешите Stowa будильники'), findsOneWidget);
    await tester.tap(find.text('Разрешить'));
    await tester.pumpAndSettle();
    expect(world.exactAlarms.asked, 1);
  });

  testWidgets('точное время разрешено — плашки нет', (tester) async {
    world.exactAlarms.granted = true;
    await remind(tester);
    expect(find.text('Чтобы напоминание пришло минута в минуту, разрешите Stowa будильники'), findsNothing);
  });

  Future<void> card(WidgetTester tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const Scaffold(body: ExactAlarmCard())));
    // список напоминаний заглядывает и в скрытое на диске — в поддельном времени ждём по-настоящему
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
  }

  Future<void> remindAt(DateTime at) => world.db.into(world.db.items).insert(
        ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Позвонить', reminderAt: Value(at), createdAt: world.now, updatedAt: world.now),
      );

  testWidgets('главная: впереди напоминание, точного времени нет — карточка с «Разрешить»', (tester) async {
    world.exactAlarms.granted = false;
    await remindAt(world.now.add(const Duration(hours: 2)));
    await card(tester);
    expect(find.text('Напоминания могут опаздывать'), findsOneWidget);
    await tester.tap(find.text('Разрешить'));
    await tester.pumpAndSettle();
    expect(world.exactAlarms.asked, 1);
  });

  testWidgets('главная: напоминание уже прошло или точное время есть — карточки нет', (tester) async {
    world.exactAlarms.granted = false;
    await remindAt(world.now.subtract(const Duration(hours: 2)));
    await card(tester);
    expect(find.text('Напоминания могут опаздывать'), findsNothing);
    world.exactAlarms.granted = true;
    await world.db.delete(world.db.items).go();
    await remindAt(world.now.add(const Duration(hours: 2)));
    await card(tester);
    expect(find.text('Напоминания могут опаздывать'), findsNothing);
  });

  test('пересчёт с «заново» ставит те же будильники ещё раз: точность могла смениться', () async {
    final port = _Port();
    final service = ReminderService(port);
    final now = DateTime(2026, 12, 1, 10);
    final List<Reminder> list = [(id: 'a', title: 'Позвонить', body: '', at: now.add(const Duration(hours: 1)))];
    await service.sync(list, now);
    await service.sync(list, now);
    expect(port.scheduled, 1);
    await service.refresh(now, again: true);
    expect(port.scheduled, 2);
  });
}

class _Port extends SilentNotificationPort {
  _Port();
  int scheduled = 0;

  @override
  Future<void> schedule({required int id, required String title, required String body, required DateTime at, required String payload}) async =>
      scheduled++;
}
