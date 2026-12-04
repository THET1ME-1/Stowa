import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/places/reminder_permissions.dart';
import 'package:stowa/l10n/app_localizations.dart';

import '../../helpers/test_app.dart';

/// Окно разрешения уведомлений на iPhone висит, пока человек не ответит, а он тем временем
/// уходит с заметки. Просьба, дождавшись ответа, не должна трогать закрытый экран.
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> closeWhileAsking(WidgetTester tester, Future<void> Function(WidgetRef ref, BuildContext context) ask) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    world.notifications.answer = Completer<void>();
    final shown = ValueNotifier(true);
    await tester.pumpWidget(world.wrap(Scaffold(
      body: ValueListenableBuilder<bool>(
        valueListenable: shown,
        builder: (context, open, _) => open
            ? Consumer(
                builder: (context, ref, _) => TextButton(onPressed: () => ask(ref, context), child: const Text('поставить')),
              )
            : const SizedBox(),
      ),
    )));
    await tester.tap(find.text('поставить'));
    await tester.pump();
    shown.value = false;
    await tester.pump();
    world.notifications.answer!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('место: экран закрыт, пока система спрашивает уведомления, — плашка «всегда» всё равно встаёт', (tester) async {
    await closeWhileAsking(tester, (ref, context) => askPlaceReminder(providersOf(context), ScaffoldMessenger.of(context), L.of(context)));
    expect(tester.takeException(), isNull);
    expect(find.text(L.of(tester.element(find.byType(Scaffold).first)).remindPlaceNeedsAlways), findsOneWidget);
  });

  testWidgets('время: экран закрыт, пока система спрашивает уведомления, — без падения', (tester) async {
    world.exactAlarms.granted = false;
    await closeWhileAsking(tester, (ref, context) => askTimeReminder(providersOf(context), ScaffoldMessenger.of(context), L.of(context)));
    expect(tester.takeException(), isNull);
    expect(find.text(L.of(tester.element(find.byType(Scaffold).first)).reminderNeedsExact), findsOneWidget);
  });
}
