import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import '../domain/chart.dart' show withoutCharts;
import '../domain/item_title.dart' show isTitleLine;
import '../domain/note_blocks.dart' show plainMarks;
import '../domain/recurrence.dart';
import '../domain/reminder_leads.dart' show ringsOf, snoozeSlot;

/// Какие кнопки у звонка. «Готово» снимает напоминание целиком, поэтому на раннем звонке его
/// нет: человек закрыл бы им «за день» и остался без «за час».
enum ReminderButtons {
  /// В срок: «Готово» и «Через час».
  due,

  /// Заранее, до события больше часа: «Понятно» и «Через час».
  early,

  /// До события час или меньше: «Через час» пришлось бы уже после начала.
  soon,
}

/// Звонок напоминания: что показать и когда. У заметки их столько, сколько отметок.
class Reminder {
  const Reminder({required this.id, required this.title, required this.body, required this.at, this.slot = 0, this.buttons = ReminderButtons.due, this.until, this.turn});

  /// Адрес: id заметки, у скрытой — `hidden:…`. Один на все её звонки.
  final String id;
  final String title;
  final String body;
  final DateTime at;

  /// Отметка в минутах ([ringsOf]): по ней у звонков одной заметки разные номера.
  final int slot;
  final ReminderButtons buttons;

  /// Когда придёт следующий звонок той же заметки: к этому времени прежний из шторки уходит.
  final DateTime? until;

  /// Какой это раз у повтора: время события. null — напоминание разовое.
  final DateTime? turn;

  /// Номер уведомления: один и тот же при каждом пересчёте, у каждого раза серии свой.
  int get notification => switch (turn) {
    null => slot == 0 ? notificationId(id) : notificationId('$id#$slot'),
    final turn => notificationId('$id#$slot@${turn.millisecondsSinceEpoch ~/ 60000}'),
  };

  /// Тот же звонок сейчас: срок пришёл, пока Stowa была закрыта.
  Reminder ringing(DateTime now) => Reminder(id: id, title: title, body: body, at: now, slot: slot, buttons: buttons, until: until, turn: turn);

  @override
  String toString() => 'Reminder($id#$slot, $at, $title, $body)';
}

/// Все звонки одной заметки. [when] называет в раннем звонке время события («Сегодня в 12:00»):
/// из заголовка его уже вырезал разбор. Скрытой заметке — null, её уведомление ничего не выдаёт.
List<Reminder> remindersOf({
  required String id,
  required String title,
  required String body,
  required DateTime at,
  required List<int> leads,
  DateTime? again,
  String Function(DateTime event, DateTime from)? when,
}) {
  final rings = ringsOf(at, leads, again: again);
  return [
    for (final (index, ring) in rings.indexed)
      Reminder(
        id: id,
        title: title,
        body: ring.at.isBefore(at) && when != null ? [when(at, ring.at), body].where((line) => line.isNotEmpty).join('\n') : body,
        at: ring.at,
        slot: ring.slot,
        buttons: buttonsAt(ring.at, event: at),
        until: index + 1 < rings.length ? rings[index + 1].at : null,
      ),
  ];
}

/// На сколько раз вперёд ставятся звонки серии: она звенит, даже если Stowa не открывать месяц.
const seriesAhead = 30;

/// Звонки повтора: последний пропущенный раз и [seriesAhead] следующих. [at] — незакрытый раз
/// из базы, остальное считает правило: пока человек не нажал «Готово», в базе ничего не меняется.
List<Reminder> seriesRemindersOf({
  required String id,
  required String title,
  required String body,
  required DateTime at,
  required Recurrence repeat,
  required List<int> leads,
  required DateTime now,
  DateTime? again,
  String Function(DateTime event, DateTime from)? when,
}) {
  final turns = repeat.turns(at, now);
  final rings = <DateTime, ({int slot, DateTime turn})>{};
  for (final turn in [?turns.missed, ...repeat.coming(at, now, seriesAhead)]) {
    for (final ring in ringsOf(turn, leads)) {
      // «за день» о завтрашнем приходится на сегодняшний срок: звонок один, и он — в срок
      if (ring.slot == 0 || !rings.containsKey(ring.at)) rings[ring.at] = (slot: ring.slot, turn: turn);
    }
  }
  if (again != null) rings.putIfAbsent(again, () => (slot: snoozeSlot, turn: turns.missed ?? turns.next));
  final sorted = rings.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
  return [
    for (final (index, MapEntry(key: ring, value: one)) in sorted.indexed)
      Reminder(
        id: id,
        title: title,
        body: ring.isBefore(one.turn) && when != null ? [when(one.turn, ring), body].where((line) => line.isNotEmpty).join('\n') : body,
        at: ring,
        slot: one.slot,
        turn: one.turn,
        buttons: buttonsAt(ring, event: one.turn),
        until: index + 1 < sorted.length ? sorted[index + 1].key : null,
      ),
  ];
}

/// Все звонки заметки, разовой или с повтором.
List<Reminder> noteReminders({
  required String id,
  required String title,
  required String body,
  required DateTime at,
  required List<int> leads,
  required DateTime now,
  Recurrence? repeat,
  DateTime? again,
  String Function(DateTime event, DateTime from)? when,
}) => repeat == null
    ? remindersOf(id: id, title: title, body: body, at: at, leads: leads, again: again, when: when)
    : seriesRemindersOf(id: id, title: title, body: body, at: at, repeat: repeat, leads: leads, now: now, again: again, when: when);

/// Какие звонки держать в системе: сперва разовые и ближайший раз каждой серии, остаток места —
/// следующим разам. Иначе две ежедневные серии заняли бы всё, и билет на июнь не прозвенел бы.
List<Reminder> plannedReminders(List<Reminder> reminders, DateTime now) {
  final coming = reminders.where((one) => one.at.isAfter(now)).toList()..sort((a, b) => a.at.compareTo(b.at));
  final nearest = <String, DateTime>{};
  bool first(Reminder one) => one.turn == null || nearest.putIfAbsent(one.id, () => one.turn!) == one.turn;
  final main = <Reminder>[], later = <Reminder>[];
  for (final one in coming) {
    (first(one) ? main : later).add(one);
  }
  return [...main, ...later].take(_limit).toList()..sort((a, b) => a.at.compareTo(b.at));
}

/// Кнопки звонка в [ring] о событии в [event].
ReminderButtons buttonsAt(DateTime ring, {required DateTime event}) => switch (event.difference(ring)) {
  <= Duration.zero => ReminderButtons.due,
  <= const Duration(hours: 1) => ReminderButtons.soon,
  _ => ReminderButtons.early,
};

/// Сколько будильников держать в системе разом: ближайшие, остальные встанут потом.
const _limit = 50;

/// Кнопки на уведомлении.
const reminderDone = 'done';
const reminderSnooze = 'snooze';

/// «Понятно» на раннем звонке: закрыть уведомление, остальные отметки живут.
const reminderSeen = 'seen';

/// Кнопки с подписями — одни и те же на Android, компьютере и сайте.
List<(String, String)> reminderActions(ReminderButtons buttons, {required String done, required String snooze, required String seen}) => switch (buttons) {
  ReminderButtons.due => [(reminderDone, done), (reminderSnooze, snooze)],
  ReminderButtons.early => [(reminderSeen, seen), (reminderSnooze, snooze)],
  ReminderButtons.soon => [(reminderSeen, seen)],
};

/// «Убрать» на заметке, закреплённой в уведомлениях.
const noticeRemoveAction = 'notice_remove';

/// Категории уведомлений iPhone: какие кнопки у напоминания и у закреплённой заметки.
const reminderCategory = 'reminder';
const earlyCategory = 'reminder_early';
const soonCategory = 'reminder_soon';
const pinnedCategory = 'pinned';

String _categoryOf(ReminderButtons buttons) => switch (buttons) {
  ReminderButtons.due => reminderCategory,
  ReminderButtons.early => earlyCategory,
  ReminderButtons.soon => soonCategory,
};

/// Стопка закреплённых в шторке. На iPhone по ней закреплённые и узнаются: каналов там нет.
const pinnedGroup = 'stowa.pinned';

/// Вечернее возвращающее, поставленное заранее (iPhone: фон там не обещает проснуться к вечеру).
/// Пересчёт напоминаний его не снимает.
const returnPlannedNotificationId = 7000002;

/// Кнопки уведомлений iPhone. Без `foreground` кнопка выполняется фоновым процессом Dart и
/// приложение не открывает — как на Android. Подписи уходят в систему один раз за запуск.
List<DarwinNotificationCategory> darwinCategories({required String done, required String snooze, required String seen, required String remove}) => [
  for (final buttons in ReminderButtons.values)
    DarwinNotificationCategory(
      _categoryOf(buttons),
      actions: [
        for (final (action, label) in reminderActions(buttons, done: done, snooze: snooze, seen: seen)) DarwinNotificationAction.plain(action, label),
      ],
    ),
  DarwinNotificationCategory(pinnedCategory, actions: [DarwinNotificationAction.plain(noticeRemoveAction, remove)]),
];

/// Закреплённое ли это уведомление: Android узнаёт его по каналу, iPhone — по стопке.
bool isPinnedNotification({String? channelId, String? groupKey}) => channelId == 'pinned' || groupKey == pinnedGroup;

// значки разметки в начале строки и выделение внутри
final _lineMarks = RegExp(r'^(#{1,6}\s+|[-*+]\s+\[[ xX]\]\s+|[-*+]\s+|>\s+|\d+[.)]\s+)');
// картинки и вложения (`![[a.png]]`, `![alt](адрес)`) человеку в уведомлении не читаются
final _embeds = RegExp(r'!\[\[[^\]]*\]\]|!\[[^\]]*\]\([^)]*\)');
// ссылки — своими словами: `[[Заметка|подпись]]` → подпись, `[[Заметка]]` → Заметка, `[текст](адрес)` → текст
final _wikiLinks = RegExp(r'\[\[([^\]|]*)(?:\|([^\]]*))?\]\]');
final _webLinks = RegExp(r'\[([^\]]*)\]\([^)]*\)');

// жирный, курсив, цвет и маркер — текстом, вложенные тоже
String _plainLine(String raw) => plainMarks(raw
        .replaceAll(_embeds, '')
        .replaceAllMapped(_wikiLinks, (match) => match[2] ?? match[1]!)
        .replaceAllMapped(_webLinks, (match) => match[1]!)
        .trim()
        .replaceFirst(_lineMarks, ''))
    .replaceAll(RegExp(r'\s{2,}'), ' ')
    .trim();

/// Строка под заголовком уведомления: первая живая строка текста после заголовка, без разметки.
/// Первая строка пропускается, только если заголовок сделан из неё: разбор уносит из неё
/// время и место («23 декабря 13:00 зубной» → «Зубной»), поэтому её узнаём по заголовку
/// внутри без учёта регистра. У заметки со своим заголовком (имя файла Obsidian) первая
/// строка — уже текст.
String reminderText(String title, String body) {
  final heading = title.trim();
  var first = true;
  for (final raw in withoutCharts(body).split('\n')) {
    // в уведомление идёт 120 знаков: выражения ссылок по строке в десятки тысяч знаков
    // квадратичны («[» без пары), поэтому строка режется заранее
    final line = _plainLine(raw.length > 2000 ? raw.substring(0, 2000) : raw);
    if (line.isEmpty) continue;
    final fromTitle = line == heading || isTitleLine(line, heading) || (heading.isNotEmpty && line.toLowerCase().contains(heading.toLowerCase()));
    if (first && fromTitle || line == heading) {
      first = false;
      continue;
    }
    return line.length > 120 ? '${line.substring(0, 119)}…' : line;
  }
  return '';
}

/// Адрес уведомления скрытой заметки: касание сперва просит код.
String hiddenReminderPayload(String itemId) => 'hidden:$itemId';

/// Id заметки из адреса уведомления, скрытой или обычной.
String reminderItemId(String payload) => payload.startsWith('hidden:') ? payload.substring(7) : payload;

/// Номер уведомления вещи: один и тот же при каждом пересчёте.
int notificationId(String itemId) => itemId.codeUnits.fold(17, (hash, unit) => (hash * 31 + unit) & 0x7fffffff);

/// Без системы уведомлений: тесты и первый кадр до запуска.
class SilentNotificationPort implements NotificationPort {
  const SilentNotificationPort();

  @override
  Future<void> ensurePermission() async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> schedule(Reminder one) async {}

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

/// Система уведомлений за тонкой стенкой: в тестах её подменяют.
abstract interface class NotificationPort {
  /// Разрешение на уведомления: спрашивается по действию человека, не при открытии.
  Future<void> ensurePermission();

  /// Снять запланированные будильники напоминаний. Уже показанные уведомления остаются:
  /// пересчёт при открытии приложения не должен стирать вечернее «посмотреть потом».
  Future<void> cancelAll();

  /// Поставить звонок на его время; прошедшее время — показать сейчас.
  Future<void> schedule(Reminder one);

  /// Показать сейчас, в тихом канале «Возвращение»: то, о чём человек не просил, не звенит.
  Future<void> show({required int id, required String title, required String body, required String payload});

  /// То же тихое уведомление, но в назначенный момент: на iPhone вечернее возвращающее ставится
  /// заранее, фон к вечеру может и не проснуться. Его не снимает [cancelAll].
  Future<void> scheduleQuiet({required int id, required String title, required String body, required DateTime at, required String payload});

  /// Заметка, закреплённая в уведомлениях: тихо, без смахивания на экране блокировки, с
  /// кнопкой «Убрать». [private] — на экране блокировки без текста («Код на вход»).
  Future<void> showPinned({required int id, required String title, required String body, required String payload, required bool private});

  /// Снять одно уведомление.
  Future<void> cancel(int id);

  /// Номера закреплённых уведомлений, которые висят сейчас, — и от прошлых запусков.
  Future<List<int>> activePinned();
}

/// Порт, которому нужен запуск после первого кадра: подписка на касания и разбор запуска
/// касанием по уведомлению.
abstract interface class StartingNotificationPort implements NotificationPort {
  Future<void> start();
}

/// Касание уведомления ([action] — `open`) или его кнопки (`done`, `snooze`, `notice_remove`)
/// там, где кнопку выполняет само приложение, а не фоновый процесс: в браузере.
typedef NotificationTap = ({String action, String payload});

/// Действие «просто открыть» у [NotificationTap].
const notificationOpen = 'open';

/// Держит будильники системы в согласии с базой. Любая правка напоминаний —
/// сохранение, «Готово», удаление, «Отменить» — ведёт к одному пересчёту.
class ReminderService {
  ReminderService(this._port, {this.extra, this.missedSince});

  final NotificationPort _port;
  String? _last;

  /// Компьютер: когда Stowa была жива в прошлый раз. Будильники там держит само приложение,
  /// и напоминание, чей срок пришёл, пока оно было закрыто, иначе пропало бы молча. Первый
  /// пересчёт после запуска показывает такие сразу; дальше — null.
  DateTime? missedSince;

  /// Будильник не из заметок: «копия в облаке скоро сотрётся». Берётся из сохранённого снимка
  /// подписки на каждом пересчёте — пересчёт снимает все будильники разом, в любом окне
  /// приложения, и будильник, поставленный отдельно, пропал бы.
  final Future<Reminder?> Function(DateTime now)? extra;

  List<Reminder>? _reminders;

  /// Пересчитать с прошлым списком напоминаний: поменялось только [extra]. Списка ещё не было —
  /// ничего не трогаем: снять будильники, не зная напоминаний, значит потерять их.
  /// [again] — поставить заново, даже если список тот же: человек разрешил или запретил точные
  /// будильники, и уже стоящие надо переставить другим способом.
  Future<void> refresh(DateTime now, {bool again = false}) async {
    if (again) _last = null;
    if (_reminders case final reminders?) await sync(reminders, now);
  }

  Future<void> sync(List<Reminder> reminders, DateTime now) async {
    _reminders = reminders;
    if (missedSince case final since?) {
      missedSince = null;
      // у заметки пропущено несколько отметок — показать последнюю: «за день» и «за час» разом ни к чему
      final missed = <String, Reminder>{};
      for (final one in reminders.where((one) => one.at.isAfter(since) && !one.at.isAfter(now)).toList()..sort((a, b) => a.at.compareTo(b.at))) {
        missed[one.id] = one;
      }
      for (final one in missed.values) {
        await _port.schedule(one.ringing(now));
      }
    }
    final own = await extra?.call(now).catchError((Object _) => null);
    final planned = plannedReminders([...reminders, ?own], now);
    // тот же список — системе ничего не говорим
    final key = planned.map((one) => '${one.id}#${one.notification}|${one.at.toIso8601String()}|${one.buttons.name}|${one.until?.toIso8601String()}|${one.title}|${one.body}').join('\n');
    if (key == _last) return;
    _last = key;
    // разрешение здесь не спрашиваем: пересчёт идёт при открытии, а окно должно появляться
    // по действию — поставил напоминание, включил возврат (askReminderPermissions)
    await _port.cancelAll();
    for (final one in planned) {
      await _port.schedule(one);
    }
  }
}

/// Настоящие уведомления: на Android канал «Напоминания» и точные будильники, если разрешены;
/// на iPhone — категории с теми же кнопками (`darwinCategories`).
class LocalNotificationPort implements StartingNotificationPort {
  LocalNotificationPort({
    required this.channelName,
    required this.doneLabel,
    required this.snoozeLabel,
    required this.seenLabel,
    this.returnChannelName = '',
    this.pinnedChannelName = '',
    this.removeLabel = '',
    this.onOpen,
    this.onAction,
  });

  final String channelName;

  /// Канал возвращающих уведомлений: «посмотреть потом», «в этот день», сводка.
  final String returnChannelName;

  /// Канал закреплённых заметок и подпись кнопки «Убрать».
  final String pinnedChannelName;
  final String removeLabel;
  final String doneLabel;
  final String snoozeLabel;
  final String seenLabel;

  /// Тап по уведомлению: открыть вещь.
  final ValueChanged<String>? onOpen;

  /// Кнопки «Готово» и «Через час»: система зовёт её в отдельном фоновом процессе Dart,
  /// приложение может быть закрыто. Функция верхнего уровня с `vm:entry-point`.
  final DidReceiveBackgroundNotificationResponseCallback? onAction;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Часовой пояс и подписка на тапы. Если приложение открыли тапом — сразу открыть вещь.
  @override
  Future<void> start() async {
    if (_ready) return;
    zones.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
    } catch (_) {
      // незнакомый пояс: остаётся UTC, время всё равно считается от абсолютного момента
    }
    await _plugin.initialize(
      // на iPhone разрешение не спрашивается при запуске: только по действию человека, в ensurePermission
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_stat_reminder'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: darwinCategories(done: doneLabel, snooze: snoozeLabel, seen: seenLabel, remove: removeLabel),
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final id = response.payload;
        if (id != null && response.actionId == null) onOpen?.call(id);
      },
      onDidReceiveBackgroundNotificationResponse: onAction,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if (launch?.didNotificationLaunchApp == true && payload != null) onOpen?.call(payload);
    _ready = true;
  }

  /// Точные будильники (`SCHEDULE_EXACT_ALARM`): человек включает их в настройках телефона по
  /// просьбе `askTimeReminder`, поэтому ответ не запоминаем.
  Future<bool> _exactNow() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> ensurePermission() async {
    await start();
    await _android?.requestNotificationsPermission();
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> cancelAll() async {
    await start();
    // на iPhone среди будущих лежит и вечернее возвращающее: его ставит не пересчёт напоминаний
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      await _plugin.cancelAllPendingNotifications();
      return;
    }
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id != returnPlannedNotificationId) await _plugin.cancel(id: pending.id);
    }
  }

  @override
  Future<void> scheduleQuiet({required int id, required String title, required String body, required DateTime at, required String payload}) async {
    await start();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body.isEmpty ? null : body,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails('returns', returnChannelName, importance: Importance.low, priority: Priority.low),
        iOS: const DarwinNotificationDetails(presentSound: false, interruptionLevel: InterruptionLevel.passive),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {
    await start();
    await _plugin.show(
      id: id,
      title: title,
      body: body.isEmpty ? null : body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'returns',
          returnChannelName,
          importance: Importance.low,
          priority: Priority.low,
          styleInformation: body.isEmpty ? null : BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(presentSound: false, interruptionLevel: InterruptionLevel.passive),
      ),
      payload: payload,
    );
  }

  @override
  Future<void> showPinned({required int id, required String title, required String body, required String payload, required bool private}) async {
    await start();
    await _plugin.show(
      id: id,
      title: title,
      body: body.isEmpty ? null : body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'pinned',
          pinnedChannelName,
          // обычная важность: бесшумные (low) Android по умолчанию прячет из строки состояния,
          // а значок там и нужен. Звука и вибрации нет, поверх экрана не выскакивает
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          playSound: false,
          enableVibration: false,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          showWhen: false,
          visibility: private ? NotificationVisibility.private : NotificationVisibility.public,
          groupKey: pinnedGroup,
          styleInformation: body.isEmpty ? null : BigTextStyleInformation(body),
          actions: [AndroidNotificationAction(noticeRemoveAction, removeLabel, cancelNotification: true)],
        ),
        // iPhone не умеет «не смахивается»: смахнутое ставится снова при возврате в приложение,
        // поэтому баннером поверх экрана оно не выскакивает — только тихо ложится в шторку.
        // Скрыть текст на заблокированном экране там может только сам человек («Показ миниатюр»)
        iOS: const DarwinNotificationDetails(
          presentBanner: false,
          presentList: true,
          presentSound: false,
          interruptionLevel: InterruptionLevel.passive,
          threadIdentifier: pinnedGroup,
          categoryIdentifier: pinnedCategory,
        ),
      ),
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await start();
    await _plugin.cancel(id: id);
  }

  @override
  Future<List<int>> activePinned() async {
    await start();
    try {
      final active = await _plugin.getActiveNotifications();
      return [
        for (final one in active)
          if (isPinnedNotification(channelId: one.channelId, groupKey: one.groupKey) && one.id != null) one.id!,
      ];
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> schedule(Reminder one) async {
    await start();
    await _plugin.zonedSchedule(
      id: one.notification,
      title: one.title,
      body: one.body.isEmpty ? null : one.body,
      scheduledDate: tz.TZDateTime.from(one.at, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          styleInformation: one.body.isEmpty ? null : BigTextStyleInformation(one.body),
          // «за час» уходит из шторки, когда звенит «в срок»: два уведомления об одном ни к чему
          timeoutAfter: one.until?.difference(one.at).inMilliseconds,
          actions: [
            for (final (action, label) in reminderActions(one.buttons, done: doneLabel, snooze: snoozeLabel, seen: seenLabel))
              AndroidNotificationAction(action, label, cancelNotification: true),
          ],
        ),
        // iPhone прежнее сам не уберёт: звонки одной заметки складываются в стопку
        iOS: DarwinNotificationDetails(categoryIdentifier: _categoryOf(one.buttons), threadIdentifier: one.id, interruptionLevel: InterruptionLevel.active),
      ),
      // без разрешения на точные будильники система может сдвинуть на несколько минут; его
      // включают и выключают в настройках телефона, поэтому спрашиваем перед каждой постановкой
      androidScheduleMode: await _exactNow() ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: one.id,
    );
  }
}
