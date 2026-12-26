import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'reminder_service.dart';

/// Уведомления на компьютере (Linux): показывает их система через D-Bus, а будильники —
/// таймеры открытого приложения, как вкладка сайта: Linux-часть плагина ставить уведомления
/// на время не умеет (`zonedSchedule` там бросает). Пока Stowa открыта, хоть свёрнута,
/// напоминание приходит в срок. Кнопки «Готово», «Через час» и «Убрать» фонового процесса
/// здесь не будят: нажатие приходит в это же приложение ([taps]), выполняет его главная.
class DesktopNotificationPort implements StartingNotificationPort {
  DesktopNotificationPort({required this.openLabel, required this.doneLabel, required this.snoozeLabel, required this.seenLabel, required this.removeLabel, this.onAlive, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Раз в полминуты: «Stowa ещё жива». По последней отметке следующий запуск узнаёт,
  /// какие напоминания пришлись на время, пока приложение было закрыто.
  final void Function(DateTime now)? onAlive;

  /// Подпись действия по щелчку на самом уведомлении: часть систем её показывает.
  final String openLabel;
  final String doneLabel;
  final String snoozeLabel;
  final String seenLabel;
  final String removeLabel;
  final DateTime Function() _clock;

  /// Таймер Dart идёт по монотонным часам и во сне компьютера стоит: проснувшись, приложение
  /// узнало бы о прошедшем сроке только по таймеру. Поэтому раз в полминуты сверяемся
  /// со стенными часами и показываем всё, чей срок прошёл.
  static const _recheck = Duration(seconds: 30);

  final _plugin = FlutterLocalNotificationsPlugin();
  final _reminders = <int, PlannedDesktopNotice>{};
  final _quiet = <int, PlannedDesktopNotice>{};
  final _pinned = <int>{};

  /// Последний показанный звонок заметки: следующий («в срок» после «за час») его сменяет.
  final _shown = <String, int>{};
  final _pending = <NotificationTap>[];
  final _listeners = <MultiStreamController<NotificationTap>>{};
  Timer? _next;
  Timer? _rearm;
  Future<void>? _starting;

  /// Будильники, которые ждут своего часа: напоминания и тихие.
  List<PlannedDesktopNotice> get planned => [..._reminders.values, ..._quiet.values]..sort((a, b) => a.at.compareTo(b.at));

  /// Нажатия на уведомление и его кнопки. Пришедшее до первого слушателя ждёт его.
  Stream<NotificationTap> get taps => Stream.multi((controller) {
    for (final tap in _pending) {
      controller.add(tap);
    }
    _pending.clear();
    _listeners.add(controller);
    controller.onCancel = () => _listeners.remove(controller);
  });

  void _deliver(NotificationTap tap) {
    if (_listeners.isEmpty) {
      _pending.add(tap);
      return;
    }
    for (final listener in _listeners) {
      listener.add(tap);
    }
  }

  @override
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    await _plugin.initialize(
      settings: InitializationSettings(linux: LinuxInitializationSettings(defaultActionName: openLabel, defaultIcon: _icon())),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        final action = response.actionId;
        _deliver((action: action == null || action.isEmpty ? notificationOpen : action, payload: payload));
      },
    );
    // уведомления прошлого запуска: их кнопки слушал прежний процесс, нажатие ушло бы в пустоту.
    // Закреплённые главная покажет заново своим пересчётом
    await _plugin.cancelAll().catchError((Object _) {});
    _rearm = Timer.periodic(_recheck, (_) => _fireDue());
  }

  /// Знак Stowa у уведомления: файл `data/app.stowa.png` рядом с программой (его кладёт
  /// сборка), без него — значок темы, если Stowa установлена в систему.
  static LinuxNotificationIcon _icon() {
    try {
      final beside = File('${File('/proc/self/exe').resolveSymbolicLinksSync().replaceFirst(RegExp(r'/[^/]+$'), '')}/data/app.stowa.png');
      if (beside.existsSync()) return FilePathLinuxIcon(beside.path);
    } on FileSystemException {
      // /proc нет — не Linux
    }
    return ThemeLinuxIcon('app.stowa');
  }

  /// Показать всё, чей срок прошёл, и поставить таймер на ближайшее.
  void _fireDue() {
    final now = _clock();
    onAlive?.call(now);
    for (final (plan, quiet) in [(_reminders, false), (_quiet, true)]) {
      for (final notice in plan.values.where((one) => !one.at.isAfter(now)).toList()) {
        plan.remove(notice.id);
        (quiet ? _showQuiet(notice) : _showReminder(notice)).catchError((Object _) {}).ignore();
      }
    }
    _next?.cancel();
    final coming = planned;
    if (coming.isEmpty) return;
    final wait = coming.first.at.difference(now);
    // дальний срок ловит сверка раз в полминуты: таймер на недели вперёд держать незачем
    if (wait <= _recheck) _next = Timer(wait, _fireDue);
  }

  Future<void> _showReminder(PlannedDesktopNotice notice) async {
    final before = _shown[notice.payload];
    _shown[notice.payload] = notice.id;
    if (before != null && before != notice.id) await _plugin.cancel(id: before);
    await _plugin.show(
      id: notice.id,
      title: notice.title,
      body: notice.body.isEmpty ? null : notice.body,
      notificationDetails: NotificationDetails(
        linux: LinuxNotificationDetails(
          urgency: LinuxNotificationUrgency.normal,
          actions: [
            for (final (action, label) in reminderActions(notice.buttons, done: doneLabel, snooze: snoozeLabel, seen: seenLabel))
              LinuxNotificationAction(key: action, label: label),
          ],
        ),
      ),
      payload: notice.payload,
    );
  }

  Future<void> _showQuiet(PlannedDesktopNotice notice) => _plugin.show(
    id: notice.id,
    title: notice.title,
    body: notice.body.isEmpty ? null : notice.body,
    // «Возвращение» о себе не просили: без звука и не поверх работы
    notificationDetails: const NotificationDetails(linux: LinuxNotificationDetails(urgency: LinuxNotificationUrgency.low, suppressSound: true)),
    payload: notice.payload,
  );

  @override
  Future<void> ensurePermission() => start();

  @override
  Future<void> cancelAll() async {
    await start();
    _reminders.clear();
    _fireDue();
  }

  @override
  Future<void> schedule(Reminder one) async {
    await start();
    _reminders[one.notification] = PlannedDesktopNotice(id: one.notification, title: one.title, body: one.body, at: one.at, payload: one.id, buttons: one.buttons);
    _fireDue();
  }

  @override
  Future<void> scheduleQuiet({required int id, required String title, required String body, required DateTime at, required String payload}) async {
    await start();
    _quiet[id] = PlannedDesktopNotice(id: id, title: title, body: body, at: at, payload: payload);
    _fireDue();
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {
    await start();
    await _showQuiet(PlannedDesktopNotice(id: id, title: title, body: body, at: _clock(), payload: payload));
  }

  @override
  Future<void> showPinned({required int id, required String title, required String body, required String payload, required bool private}) async {
    await start();
    // висит в списке уведомлений, пока не уберут: «resident» не даёт системе снять его по щелчку.
    // Экрана блокировки с текстом уведомлений у компьютера нет — [private] здесь не нужен
    await _plugin.show(
      id: id,
      title: title,
      body: body.isEmpty ? null : body,
      notificationDetails: NotificationDetails(
        linux: LinuxNotificationDetails(
          urgency: LinuxNotificationUrgency.low,
          suppressSound: true,
          resident: true,
          timeout: const LinuxNotificationTimeout.expiresNever(),
          actions: [LinuxNotificationAction(key: noticeRemoveAction, label: removeLabel)],
        ),
      ),
      payload: payload,
    );
    _pinned.add(id);
  }

  @override
  Future<void> cancel(int id) async {
    await start();
    _reminders.remove(id);
    _quiet.remove(id);
    _pinned.remove(id);
    await _plugin.cancel(id: id);
  }

  /// Закреплённые этого запуска: уведомления прошлых снимает [start].
  @override
  Future<List<int>> activePinned() async => [..._pinned];

  void dispose() {
    _next?.cancel();
    _rearm?.cancel();
  }
}

/// Будильник, который ждёт своего часа.
class PlannedDesktopNotice {
  const PlannedDesktopNotice({required this.id, required this.title, required this.body, required this.at, required this.payload, this.buttons = ReminderButtons.due});

  final ReminderButtons buttons;
  final int id;
  final String title;
  final String body;
  final DateTime at;
  final String payload;
}
