import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Точные будильники Android 12+. `USE_EXACT_ALARM` Google Play оставляет только будильникам и
/// календарям, поэтому у Stowa `SCHEDULE_EXACT_ALARM`: на Android 14+ при установке он
/// выключен, человек включает его сам («Будильники и напоминания»). Без него напоминание
/// приходит неточным будильником — система вправе сдвинуть его на несколько минут.
abstract interface class ExactAlarms {
  /// Можно ли сейчас ставить точные будильники.
  Future<bool> allowed();

  /// Открыть системный экран разрешения. Ответа нет: человек вернётся в приложение сам.
  Future<void> ask();
}

/// Через плагин уведомлений. Не Android (iPhone, компьютер, сайт) — точно всегда.
class PluginExactAlarms implements ExactAlarms {
  const PluginExactAlarms();

  AndroidFlutterLocalNotificationsPlugin? get _android => kIsWeb || defaultTargetPlatform != TargetPlatform.android
      ? null
      : FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> allowed() async {
    final android = _android;
    if (android == null) return true;
    try {
      return await android.canScheduleExactNotifications() ?? true;
    } catch (_) {
      // плагин не поднят (окно без него) — не пугаем плашкой
      return true;
    }
  }

  @override
  Future<void> ask() async {
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (_) {}
  }
}
