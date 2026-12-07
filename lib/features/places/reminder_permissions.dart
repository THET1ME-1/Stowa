import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

// Просьбы берут не `ref` экрана, а контейнер провайдеров (`providersOf(context)`), взятый до
// первого ожидания. Окно уведомлений на iPhone висит, пока человек не ответит, а он тем временем
// может закрыть заметку: `ref` закрытого экрана читать нельзя, контейнер живёт дольше экрана.

/// Контейнер провайдеров приложения — для просьб ниже.
ProviderContainer providersOf(BuildContext context) => ProviderScope.containerOf(context, listen: false);

/// Разрешение на уведомления — в тот момент, когда человек ставит напоминание или включает
/// возврат, а не при открытии приложения. Уже разрешено — Android окна не показывает.
Future<void> askNotifications(ProviderContainer providers) => providers.read(notificationPortProvider).ensurePermission();

/// Напоминание ко времени: уведомления и точные будильники. Без точных (на Android 14+ их
/// включает сам человек) система вправе сдвинуть напоминание на несколько минут — плашка с
/// «Разрешить» ведёт на системный экран; вернувшись, главная переставит будильники точными.
Future<void> askTimeReminder(ProviderContainer providers, ScaffoldMessengerState messenger, L l, {bool overDock = false}) async {
  await askNotifications(providers);
  final alarms = providers.read(exactAlarmsProvider);
  if (await alarms.allowed()) return;
  showUndo(
    messenger,
    message: l.reminderNeedsExact,
    label: l.placesPermissionAllow,
    onUndo: alarms.ask,
    duration: const Duration(seconds: 8),
    overDock: overDock,
    restores: false,
  );
}

/// Напоминание по месту: уведомления и место «всегда». Без «всегда» Android не будит Stowa у
/// точки и не отдаёт имя сети, напоминание молча не сработало бы — плашка с «Разрешить».
/// Сразу на системный экран не ведём: там Android 11+ просит выбрать «всегда» самому.
Future<void> askPlaceReminder(ProviderContainer providers, ScaffoldMessengerState messenger, L l, {bool overDock = false}) async {
  await askNotifications(providers);
  final channel = providers.read(placeChannelProvider);
  if (await channel.hasBackground()) return;
  showUndo(
    messenger,
    message: l.remindPlaceNeedsAlways,
    label: l.placesPermissionAllow,
    onUndo: () async {
      await channel.askBackground();
      providers.invalidate(placeNeedsAlwaysProvider);
    },
    duration: const Duration(seconds: 8),
    overDock: overDock,
    restores: false,
  );
}
