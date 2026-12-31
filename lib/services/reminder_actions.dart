import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/format/reminder_format.dart';
import '../data/db/database.dart';
import '../data/repositories/items_repository.dart';
import '../data/settings_repository.dart';
import '../l10n/app_language.dart';
import '../l10n/app_localizations.dart';
import 'network/server_route.dart';
import 'reminder_service.dart';

export 'reminder_service.dart' show noticeRemoveAction, reminderDone, reminderSeen, reminderSnooze;

/// Кнопка на уведомлении. «Готово» снимает напоминание, у повтора — только этот раз, «Через час» откладывает звонок
/// и возвращает его, чтобы поставить будильник сразу, даже если приложение закрыто.
/// «Понятно» на раннем звонке только закрывает уведомление — это сделала система.
Future<Reminder?> handleReminderAction(
  ItemsRepository items, {
  required String actionId,
  required String itemId,
  required DateTime now,
  String Function(DateTime event, DateTime from)? when,
}) async {
  switch (actionId) {
    case reminderDone:
      // у повтора закрывается этот раз; звонки следующих уже стоят в системе
      await items.completeReminder(itemId, now);
      return null;
    case reminderSnooze:
      return items.snoozeReminder(itemId, now, when: when);
    // «Убрать» на закреплённой: уведомление уже снято системой, признак — здесь
    case noticeRemoveAction:
      await items.setNoticed(itemId, false);
      return null;
  }
  return null;
}

/// Подписи уведомлений на языке телефона.
LocalNotificationPort reminderPort({void Function(String id)? onOpen}) {
  final l = lookupL(AppLanguage.resolve(PlatformDispatcher.instance.locales).locale);
  return LocalNotificationPort(
    channelName: l.reminderChannel,
    doneLabel: l.reminderDoneAction,
    snoozeLabel: l.reminderSnoozeAction,
    seenLabel: l.reminderSeenAction,
    returnChannelName: l.returnChannel,
    pinnedChannelName: l.noticeChannel,
    removeLabel: l.noticeRemove,
    onOpen: onOpen,
    onAction: reminderActionInBackground,
  );
}

/// Нажали кнопку на уведомлении. Система будит отдельный процесс Dart без экрана:
/// база общая с приложением, если оно открыто, — его ленты обновятся сами.
@pragma('vm:entry-point')
Future<void> reminderActionInBackground(NotificationResponse response) async {
  final itemId = response.payload;
  final actionId = response.actionId;
  // «Понятно» уже закрыло уведомление, базу ради него не открываем
  if (itemId == null || actionId == null || actionId == reminderSeen) return;
  DartPluginRegistrant.ensureInitialized();
  // запасной путь к серверу: у фонового движка свои глобалы
  await ServerRoute.install();
  // база открытого хранилища: уведомления других при смене хранилища снимаются
  final settings = SettingsRepository(await SharedPreferences.getInstance(), const SecureKeyStore());
  final db = AppDatabase.named(settings.vaultDb);
  try {
    final l = lookupL(AppLanguage.resolve(PlatformDispatcher.instance.locales).locale);
    await initializeDateFormatting(l.localeName);
    // скрытая заметка в базе, только пока скрытое открыто; закрытое кнопки не трогают
    final hidden = itemId.startsWith('hidden:');
    final again = await handleReminderAction(
      ItemsRepository(db),
      actionId: actionId,
      itemId: reminderItemId(itemId),
      now: DateTime.now(),
      when: hidden ? null : (event, from) => eventWhen(l, event, from),
    );
    if (again != null) {
      await reminderPort().schedule(
        hidden ? Reminder(id: itemId, title: l.hiddenReminder, body: '', at: again.at, slot: again.slot, buttons: again.buttons, until: again.until, turn: again.turn) : again,
      );
    }
  } finally {
    await db.close();
  }
}
