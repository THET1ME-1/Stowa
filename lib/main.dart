import 'dart:async';
import 'dart:io' show Directory;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'app_session.dart';
import 'core/browser_info.dart' show browserAbout;
import 'core/desktop_info.dart' show desktopAbout, writeDesktopAbout;
import 'core/fs/web_files.dart';
import 'core/motion/unfold/unfold_touch.dart';
import 'core/platform.dart';
import 'core/theme/tokens.dart';
import 'data/db/database.dart';
import 'data/hints_repository.dart';
import 'data/providers.dart';
import 'data/settings_repository.dart';
import 'domain/appearance.dart';
import 'domain/reminder_parser.dart' show warmUpReminders;
import 'features/edge/edge_host.dart';
import 'features/edge/sticker_host.dart';
import 'features/quick/quick_host.dart';
import 'features/returns/return_screen.dart';
import 'features/share/share_receiver.dart';
import 'features/web/panel_host.dart';
import 'features/web/panel_screen.dart';
import 'features/web/tab_busy_screen.dart';
import 'l10n/app_language.dart';
import 'l10n/app_localizations.dart';
import 'services/panel_bridge.dart';
import 'services/panel_db.dart';
import 'services/panel_writes.dart';
import 'services/background.dart';
import 'services/crash_reporter.dart';
import 'services/privacy/privacy_service.dart';
import 'services/reminder_actions.dart';
import 'services/reminder_service.dart';
import 'services/desktop_notifications.dart';
import 'services/geoclue_location.dart';
import 'services/web_notifications.dart' if (dart.library.js_interop) 'services/web_notifications_web.dart';
import 'services/vault/vault_layout.dart' show attachmentsDefaultFor;
import 'services/vault/vault_location.dart';
import 'services/vault/vault_writer.dart';
import 'services/network/server_route.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (isWeb) {
    // панель, которой хранилище досталось оттого, что вкладка ушла, даёт ей вернуться:
    // перезагрузка вкладки освобождает замок на миг, и панель без паузы забирала его,
    // а вкладка показывала «уже открыта» (веб-панель Vivaldi без ?panel, 21.11)
    if (isPanelPage() && panelJustYielded()) await Future<void>.delayed(const Duration(seconds: 5));
    // одна вкладка на хранилище: две разом испортили бы файлы и базу
    if (!await claimTab()) await _waitForTab();
    // хранилище наше: на «кто держит» и «уйди» отвечаем сразу, ещё до файлов — вкладка,
    // перезагруженная при открытой панели, не должна застрять на «уже открыта» (STOWA-9).
    // Просьба уйти до файлов просто перезагружает страницу: записывать ещё нечего
    answerWho(panel: isPanelAddress());
    leaveWhenAsked();
    // в браузере файлы — свои, поверх личной папки сайта: ставятся до первого File(...).
    // Целиком поднимается только открытое хранилище, остальные — списком
    final opened = SettingsRepository(await SharedPreferences.getInstance(), const SecureKeyStore()).vaultPath;
    await startWebFiles(open: opened ?? browserFirstVault);
    // просим браузер не стирать заметки, когда на диске мало места
    unawaited(persistStorage());
    // напоминания, возврат и закреплённое — уведомлениями браузера, подписи на языке системы, как у телефона
    final l = lookupL(AppLanguage.resolve(PlatformDispatcher.instance.locales).locale);
    final notifications = browserNotificationPort(
      doneLabel: l.reminderDoneAction,
      snoozeLabel: l.reminderSnoozeAction,
      seenLabel: l.reminderSeenAction,
      removeLabel: l.noticeRemove,
    );
    await _run(const StowaApp(), notifications, 'web');
    return;
  }
  // компьютер: будильники держит само приложение, кнопки уведомлений выполняет главная
  if (isDesktop) {
    // место — системной службой GeoClue: Linux-части у geolocator нет
    GeoClueGeolocator.register();
    final l = lookupL(AppLanguage.resolve(PlatformDispatcher.instance.locales).locale);
    // когда Stowa была жива в прошлый раз: напоминания после этого пришлись на закрытое
    // приложение и покажутся при запуске. Читается до того, как порт начнёт отмечаться заново
    final prefs = await SharedPreferences.getInstance();
    final aliveBefore = DateTime.tryParse(prefs.getString(_desktopAliveKey) ?? '');
    final notifications = DesktopNotificationPort(
      openLabel: l.actionOpen,
      doneLabel: l.reminderDoneAction,
      snoozeLabel: l.reminderSnoozeAction,
      seenLabel: l.reminderSeenAction,
      removeLabel: l.noticeRemove,
      onAlive: (now) => prefs.setString(_desktopAliveKey, now.toIso8601String()).ignore(),
    );
    await _run(const StowaApp(), notifications, 'desktop', missedRemindersSince: aliveBefore);
    return;
  }
  final notifications = reminderPort(
    // тап по уведомлению: открыть заметку или экран возврата, как только навигатор готов
    onOpen: (payload) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (notificationRoute(payload) case final route?) appNavigator.currentState?.push(route);
    }),
  );
  await _run(const StowaApp(), notifications, 'main');
}

/// Окно «Поделиться»: его запускает ShareActivity, прозрачное поверх чужого приложения.
@pragma('vm:entry-point')
Future<void> shareMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _run(const StowaApp(home: ShareHost(), lockable: false), reminderPort(), 'share');
}

/// Окно виджета: его запускает QuickActivity, одна строка поверх рабочего стола.
@pragma('vm:entry-point')
Future<void> quickMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _run(const StowaApp(home: QuickHost(), lockable: false), reminderPort(), 'quick');
}

/// Полка «Под рукой»: её запускает EdgeService в окне поверх других приложений.
/// Движок живёт всё время службы: полку открывают и закрывают, а он остаётся тёплым.
@pragma('vm:entry-point')
Future<void> edgeMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _run(const StowaApp(home: EdgeHost(), lockable: false), reminderPort(), 'edge');
}

/// Стикер поверх приложений: его заводит EdgeService из общей группы движков,
/// аргумент — id заметки. Окон до трёх, у каждого свой движок.
@pragma('vm:entry-point')
Future<void> stickerMain(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await _run(StowaApp(home: StickerHost(noteId: args.first), lockable: false), reminderPort(), 'sticker');
}

/// Хранилище занято другой вкладкой: экран об этом, пока та вкладка не закроется сама или
/// по просьбе «Открыть здесь». Возвращается, когда хранилище наше.
Future<void> _waitForTab() async {
  final prefs = await SharedPreferences.getInstance();
  final appearance = SettingsRepository(prefs, const SecureKeyStore()).appearance;
  Tokens.use(paletteFor(appearance, brightnessFor(appearance, PlatformDispatcher.instance.platformBrightness, DateTime.now())));
  final ours = waitForTab();
  var askedHere = false;
  Future<void> openHere() {
    askedHere = true;
    askTabToLeave();
    return ours;
  }

  // боковая панель браузера (STOWA-9): строка телефона на базе вкладки, только чтение,
  // записи — просьбами вкладке. Вкладка старой сборки или под кодом — лёгкая панель.
  // Хранилище освободилось — с чистого листа: по «Открыть здесь» сразу полным приложением,
  // а если вкладка ушла сама (закрыли или перезагружают), сперва даём ей вернуться
  if (isPanelPage()) {
    final client = PanelClient(PanelLink());
    final db = await connectTabDatabase(client);
    if (db == null) {
      runApp(PanelApp(client: client, onOpenHere: openHere));
    } else {
      await _runPanel(client, db, openHere);
    }
    await ours;
    if (!askedHere) markPanelYield();
    reloadPage();
    await Completer<void>().future;
  }
  // хранилище держит панель — обычная вкладка забирает его сама, без «Открыть здесь»:
  // панель дописывает файлы и перезагружается в лёгкий режим
  if (await holderIsPanel()) askTabToLeave();
  runApp(TabBusyApp(onOpenHere: openHere));
  await ours;
}

/// Панель со строкой телефона (STOWA-9): тот же `StowaApp`, что у приложения, но база —
/// вкладки, на чтение, всё, что пишет строка, уходит вкладке, а файлы панели — в памяти.
/// Служб главной здесь нет: писатель хранилища, факты, ИИ и превью работают во вкладке.
Future<void> _runPanel(PanelClient client, AppDatabase db, Future<void> Function() openHere) async {
  UnfoldTouch.install();
  await startPanelFiles();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsRepository(prefs, const SecureKeyStore());
  final hints = HintsRepository(prefs);
  final appearance = settings.appearance;
  Tokens.use(paletteFor(appearance, brightnessFor(appearance, PlatformDispatcher.instance.platformBrightness, DateTime.now())));
  final timeZone = await FlutterTimezone.getLocalTimezone().then((zone) => zone.identifier, onError: (_) => DateTime.now().timeZoneName);
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        startFilesRootProvider.overrideWithValue(webAppDirectory),
        vaultRootProvider.overrideWith(() => VaultRootNotifier(null)),
        appSupportProvider.overrideWithValue(webAppDirectory),
        cacheRootProvider.overrideWithValue(webCacheDirectory),
        settingsRepositoryProvider.overrideWithValue(settings),
        hintsRepositoryProvider.overrideWithValue(hints),
        preferencesProvider.overrideWithValue(prefs),
        timeZoneProvider.overrideWithValue(timeZone),
        captureServiceProvider.overrideWith((ref) => PanelCaptureService(db, client, filesRoot: webCacheDirectory, clock: ref.watch(clockProvider))),
        // база панели только на чтение: папки и связи поручения ей не записать
        askWindowProvider.overrideWithValue(false),
        // стирает мимо корзины сама вкладка, когда получит «Отменить»: у панели база на чтение
        trashOnNowProvider.overrideWithValue(() => true),
        itemsRepositoryProvider.overrideWith((ref) => PanelItemsRepository(db, client, clock: ref.watch(clockProvider))),
        foldersRepositoryProvider.overrideWith((ref) => PanelFoldersRepository(db, client)),
        smartFoldersRepositoryProvider.overrideWith((ref) => PanelSmartFoldersRepository(db, client, clock: ref.watch(clockProvider))),
        documentsRepositoryProvider.overrideWith((ref) => PanelDocumentsRepository(db, client, clock: ref.watch(clockProvider))),
      ],
      child: StowaApp(home: PanelHost(client: client, onOpenHere: openHere, onLost: reloadPage), lockable: false),
    ),
  );
}

/// [window] — какое окно запущено: с ним ошибка уходит в отчёт. [notifications] нет
/// в браузере: там напоминания молчат.
Future<void> _run(StowaApp app, StartingNotificationPort? notifications, String window, {DateTime? missedRemindersSince}) async {
  // запоминает, по чему нажали: из этого места вырастет следующий экран
  UnfoldTouch.install();
  // запасной путь к серверу: у каждого окна свои глобалы, в браузере соединения открывает он сам
  if (!isWeb) await ServerRoute.install();
  // сюда выбор файлов, камера и «Поделиться» кладут свои копии: их можно переносить, а не копировать
  final cache = isWeb ? webCacheDirectory : await getTemporaryDirectory();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsRepository(prefs, const SecureKeyStore());
  // знакомство: кто выбрал место хранилища до этой версии, шагов и подсказок не увидит
  final hints = HintsRepository(prefs);
  await hints.settleOldInstall(vaultAskedBefore: settings.vaultAsked);
  final appSupport = isWeb ? webAppDirectory : await getApplicationSupportDirectory();
  // ошибки ловятся как можно раньше: база и хранилище ниже тоже могут упасть
  final crashes = crashReporterFor(appSupport, settings, window);
  // файла о телефоне у сайта нет: версию и браузер он узнаёт сам. Компьютер пишет его сам,
  // как Kotlin на Android: из него берут подпись отчёты и экран «Сообщить о проблеме»
  if (isWeb) unawaited(browserAbout().then(crashes.useAbout));
  if (isDesktop) {
    unawaited(desktopAbout().then((about) {
      crashes.useAbout(about);
      return writeDesktopAbout(appSupport, about);
    }).catchError((Object _) {}));
  }
  if (!kDebugMode) {
    crashes.attach();
    AppLifecycleListener(onResume: crashes.send);
    // выключили отчёты — накопленное стирается сразу
    settings.watchCrashReports().listen((on) => on ? null : crashes.clear());
  }
  // палитра до первого кадра: выбравший светлую тему не видит вспышку тёмной; обои подъедут следом
  final appearance = settings.appearance;
  Tokens.use(paletteFor(appearance, brightnessFor(appearance, PlatformDispatcher.instance.platformBrightness, DateTime.now())));
  final timeZone = await FlutterTimezone.getLocalTimezone().then((zone) => zone.identifier, onError: (_) => DateTime.now().timeZoneName);
  final home = await vaultHome();
  // компьютер: новое хранилище — в «Документах» человека, их место знает система
  final documents = isDesktop ? (await getApplicationDocumentsDirectory()).path : null;

  // открытое хранилище: своя база, место файлов и замок; другое хранилище — новая сессия
  Future<VaultSession> open(AppDatabase? prepared) async {
    final db = prepared ?? AppDatabase.named(settings.vaultDb);
    // хранилище файлами: в базе — пути от его корня; старая установка до переноса — от папки приложения
    final place = await VaultLocation(settings: settings, appSupport: appSupport, home: home, more: isWeb ? Directory(browserMoreVaults) : null).resolve(hasData: await hasSavedItems(db));
    // скрытое, оставшееся открытым от убитого приложения, запечатывается до первого кадра;
    // там же читается замок, чтобы запереть приложение до того, как что-то покажется
    final privacy = PrivacyService(
      db: db,
      vault: place.vault,
      appData: appSupport,
      flush: VaultWriter(db, root: place.vault, clock: DateTime.now, attachmentsDefault: attachmentsDefaultFor(settings.language?.code)).drain,
      fingerprintKey: const SecureKeyStore('sealed_key'),
    );
    await privacy.settle().catchError((_) {});
    return VaultSession(db: db, place: place, lock: privacy.lock);
  }

  final first = await open(null);
  runApp(
    SessionHost(
      first: first,
      open: open,
      app: (session, reopen) => ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(session.db),
          reopenSessionProvider.overrideWithValue(reopen),
          startFilesRootProvider.overrideWithValue(session.place.files),
          vaultRootProvider.overrideWith(() => VaultRootNotifier(session.place.vault)),
          vaultMissingProvider.overrideWithValue(!session.place.reachable),
          appSupportProvider.overrideWithValue(appSupport),
          vaultHomeProvider.overrideWithValue(home),
          if (documents != null) suggestedVaultFolderProvider.overrideWithValue(documents),
          if (missedRemindersSince != null) missedRemindersSinceProvider.overrideWithValue(missedRemindersSince),
          startLockProvider.overrideWithValue(session.lock),
          cacheRootProvider.overrideWithValue(cache),
          notificationPortProvider.overrideWithValue(notifications ?? const SilentNotificationPort()),
          // кнопки уведомлений, которые выполняет само приложение: в браузере и на компьютере
          // фонового процесса нет
          if (notifications is DesktopNotificationPort)
            notificationTapsProvider.overrideWithValue(notifications.taps)
          else if (notifications != null)
            notificationTapsProvider.overrideWithValue(browserNotificationTaps(notifications)),
          settingsRepositoryProvider.overrideWithValue(settings),
          hintsRepositoryProvider.overrideWithValue(hints),
          preferencesProvider.overrideWithValue(prefs),
          timeZoneProvider.overrideWithValue(timeZone),
        ],
        child: app,
      ),
    ),
  );
  if (notifications != null) unawaited(notifications.start());
  // фоновых задач по расписанию у браузера и компьютера нет: их работу делает главная, пока открыта
  if (!isWeb && !isDesktop) unawaited(scheduleBackgroundWork().catchError((_) {}));
  // накопленное с прошлого раза, в том числе падение, после которого приложение открыли заново
  unawaited(crashes.send());
  // таблицы времени ~100 языков собираются при первом разборе: пусть не на первой набранной букве
  WidgetsBinding.instance.addPostFrameCallback((_) => Timer(const Duration(milliseconds: 300), warmUpReminders));
  // проверка сбора на эмуляторе: сборка с --dart-define=CRASH_PROBE=true роняет ошибку сама
  if (_crashProbe) unawaited(Future<void>.delayed(const Duration(seconds: 3), () => throw StateError('crash probe')));
}

const _crashProbe = bool.fromEnvironment('CRASH_PROBE');

/// Когда Stowa на компьютере была жива последний раз (отмечает порт уведомлений).
const _desktopAliveKey = 'desktop_alive_at';
