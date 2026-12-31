import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart' show SharedPreferences;
import '../../core/fs/paths.dart' as p;
import '../../core/haptics.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/platform.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/shapes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/above_system_bar.dart';
import '../../core/widgets/backdrop.dart';
import '../../core/widgets/hint_banner.dart';
import '../../core/widgets/shape_badge.dart';
import '../../core/widgets/sheet_options.dart' show SheetChoice, showOptionsSheet;
import '../../core/widgets/undo_snack.dart';
import '../../data/db/database.dart' show AppDatabase;
import '../../data/providers.dart';
import '../../data/repositories/items_repository.dart' show ItemCard;
import '../../data/settings_repository.dart' show HomeLayout, VaultMode;
import '../../domain/hints.dart' show StartEvent, StartStep, Tip, visibleStep;
import '../../domain/models.dart' show ItemKind;
import '../../domain/return_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/item_title.dart' show linesUnderTitle;
import '../../domain/note_links.dart' show shownTitle;
import '../../domain/search_query.dart' show parseSearch;
import '../../services/vault/chart_files.dart';
import '../../services/capture_service.dart' show CaptureInput, PickedFile;
import '../../services/panel_bridge.dart';
import '../../services/panel_db.dart';
import '../../services/panel_writes.dart';
import '../../services/landing_text.dart';
import '../../services/launch_actions.dart';
import '../../services/notice_service.dart' show noticePrivatePref;
import '../../services/place_alarms.dart';
import '../../services/share_intake.dart';
import '../../core/fs/drop_source.dart' show DropFailure, DroppedFiles;
import '../../services/vault/vault_watch.dart';
import '../catalog/catalog_screen.dart';
import '../composer/line_dock.dart';
import '../composer/panel_text.dart';
import '../workspace/workspace_shell.dart';
import '../composer/picked_files.dart' show pickCameraPhoto;
import '../folder/folder_screen.dart';
import '../smart/smart_folder_screen.dart';
import 'folder_suggest_card.dart';
import '../item/delete_notes.dart';
import '../item/item_actions.dart';
import '../item/item_screen.dart';
import '../item/note_selection.dart' show HomeSelection, HomeSelectionDock;
import '../tags/tag_sheet.dart';
import '../map/map_screen.dart';
import '../settings/ai_consent_sheet.dart';
import '../settings/settings_screen.dart';
import '../settings/storage_screen.dart' show storageRoute;
import '../vault/vault_actions.dart' show vaultLabel;
import '../../core/widgets/pressable.dart';
import '../web/copy_nudge.dart';
import '../share/share_inbox.dart';
import '../share/share_receiver.dart';
import '../../domain/note_blocks.dart';
import 'duo_layout.dart';
import 'folder_shelf.dart';
import '../plans/plans_entry.dart';
import 'reminder_carousel.dart';
import 'note_timeline.dart';
import 'pinned_tags_row.dart';
import 'day_carousel.dart';
import 'feed_days.dart';
import 'feed_jump.dart';
import 'home_fold.dart';
import '../tags/tag_search.dart';
import '../returns/return_screen.dart' show notificationRoute, notificationTarget;
import '../../app.dart' show appNavigator;
import '../../l10n/app_language.dart';
import '../../services/billing/copy_warning.dart' show syncCopyPayload;
import '../../services/reminder_actions.dart' show handleReminderAction;
import '../../services/reminder_service.dart' show NotificationTap, notificationOpen, reminderItemId;
import '../../services/background.dart' show scheduleIPhoneProcessing;
import '../../services/link_preview_service.dart' show onWifi;
import '../../services/sync/share_service.dart' show ShareAccess;
import '../../services/sync/sync_service.dart' show SyncStatus;
import '../../services/return_service.dart' show ReturnService;
import '../places/exact_alarm_card.dart';
import '../places/place_always_card.dart';
import 'return_pills.dart';
import 'vault_sync_bar.dart';

/// Место под свёрнутую строку внизу ленты, чтобы последняя плитка не пряталась.
const _dockSpace = 150.0;

/// Главная: закреплённые теги, ближайшее напоминание, последние вещи, папки
/// и живая строка поверх ленты.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  // согласие на ИИ проверено при этом открытии: спрашиваем не больше раза
  bool _consentChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selection.addListener(_selected);
    // корешки «Под рукой» включены — служба на месте и при первом открытии, а не только при
    // возврате: HyperOS убивает их вместе с процессом, и открывать Stowa приходилось дважды
    ref.read(edgeControlProvider).resumed().ignore();
    // запомнить, разрешены ли точные будильники, чтобы при возврате заметить перемену
    _recheckExact().ignore();
    // браузер: эта вкладка держит хранилище и отвечает боковой панели (STOWA-9)
    if (isWeb) _panel = _panelBridge()..start();
    // набранное в строке на stowa.work/download ждёт здесь: сохраняет его сам человек
    final landing = ref.read(landingTextProvider)();
    if (landing != null) WidgetsBinding.instance.addPostFrameCallback((_) => _dock.currentState?.prefill(landing));
    // виджеты читают заметки из файла (iPhone — в папке группы, Android — в папке
    // приложения, STOWA-8): держать его свежим, замок — сразу
    if (isIOS || isAndroid) {
      ref.read(widgetSyncProvider).start();
      ref.listenManual(privacyLockProvider, (previous, next) => ref.read(widgetSyncProvider).refresh(now: true));
    }
    // закрепили, убрали, поправили текст закреплённой — уведомления следом; замок — тоже
    ref.listenManual(noticesProvider, (previous, next) => _syncNotices().ignore(), fireImmediately: true);
    ref.listenManual(privacyLockProvider, (previous, next) {
      _syncNotices(force: true).ignore();
      // включили код — строка телефона в панели браузера теряет базу
      _panel?.lockChanged();
    });
    // любая правка напоминаний в базе переставляет будильники системы
    ref.listenManual(remindersProvider, (previous, next) {
      final reminders = next.value;
      if (reminders != null) ref.read(reminderServiceProvider).sync(reminders, ref.read(clockProvider)());
    }, fireImmediately: true);
    // подписка кончилась или её продлили: предупреждение о стирании копии встаёт или снимается
    ref.listenManual(subscriptionProvider, (previous, next) {
      if (next.value == null || previous?.value == next.value) return;
      ref.read(reminderServiceProvider).refresh(ref.read(clockProvider)()).ignore();
    });
    // «По ссылке»: проход синхронизации что-то привёз или увёз — ссылки догоняют правки заметок
    ref.listenManual(shareAccessProvider, (previous, next) => _shareAccess = next.value, fireImmediately: true);
    _syncStatus = ref.read(syncServiceProvider).status..addListener(_refreshShares);
    // человек переложил вещь сам (и при запуске): похожее из «Без папки» ложится следом
    ref.listenManual(manualMovesProvider, (previous, next) {
      if (next.value == null || previous?.value == next.value) return;
      _sortInbox();
    }, fireImmediately: true);
    // включили картинки статей — качать сразу, а не при следующем открытии приложения
    ref.listenManual(articleImagesProvider, (previous, next) {
      if (next.value == true && previous?.value == false) _sweepFacts().ignore();
    });
    // ссылки без превью, свежие и старые: заголовок страницы и обложка грузятся в фоне
    ref.listenManual(pendingPreviewsProvider, (previous, next) {
      final ids = next.value;
      if (ids != null && ids.isNotEmpty) ref.read(linkPreviewServiceProvider).run(ids).ignore();
    }, fireImmediately: true);
    // новые «вес 84» и «такси 120» меняют числа графиков: их файлы встают в очередь записи
    ref.listenManual(measuresProvider, (previous, next) {
      if (next.value case final all?) ChartFiles(ref.read(databaseProvider)).refresh(all).ignore();
      // правка, новый график, заметка с другого устройства: сложную фразу читает модель, когда
      // человек допишет
      if (ref.read(aiSettingsProvider).value?.active != true) return;
      _measuresTimer?.cancel();
      _measuresTimer = Timer(const Duration(seconds: 5), () => ref.read(aiMeasuresProvider)().ignore());
    }, fireImmediately: true);
    // правки ждут записи в файлы хранилища: писатель забирает их, пока приложение открыто;
    // наткнулся на файл, поправленный снаружи, — полная сверка, чтобы его не затереть
    ref.listenManual(vaultQueueProvider, (previous, next) {
      if ((next.value?.$1 ?? 0) == 0) return;
      final writer = ref.read(vaultWriterProvider);
      writer.drain().then((_) {
        if (writer.sawExternalEdit) ref.read(vaultSyncProvider).run().ignore();
        // правка легла в файлы: отправить на другие телефоны, когда правки утихнут
        ref.read(syncServiceProvider).poke();
      }).ignore();
    });
    // ИИ положил вещь в папку, пока приложение открыто: сказать куда и дать переложить
    ref.listenManual(aiSortedProvider, (previous, next) {
      final sorted = next.value;
      if (sorted == null || !mounted) return;
      final l = L.of(context);
      showUndo(
        ScaffoldMessenger.of(context),
        message: l.aiSortedInto(sorted.folderName),
        label: l.aiOtherFolder,
        onUndo: () => moveItemById(context, ref, id: sorted.itemId, from: sorted.folderId),
        duration: const Duration(seconds: 3),
        overDock: true,
        restores: false,
        plain: true,
      );
    });
    // файл не скопировался: человек должен узнать сразу, а не найти пустую вещь потом
    ref.listenManual(copyFailuresProvider, (previous, next) {
      final failure = next.value;
      if (failure == null || !mounted) return;
      final l = L.of(context);
      showNote(ScaffoldMessenger.of(context), failure.removed ? l.shareFailed : l.copyPartlyFailed(failure.failed), overDock: true);
    });
    // заметки, теги или места поменялись: тревоги по месту переставляются, когда правки утихнут
    ref.listenManual(placeChangesProvider, (previous, next) {
      _placeTimer?.cancel();
      _placeTimer = Timer(const Duration(seconds: 1), () => _syncPlaces().ignore());
    });
    // ключ вставлен до окна согласия (старая установка): спросить один раз при открытии,
    // до ответа очередь стоит; отказ выключает разбор, и больше главная не спрашивает
    ref.listenManual(aiSettingsProvider, (previous, next) {
      final ai = next.value;
      if (ai == null || _consentChecked) return;
      _consentChecked = true;
      if (!ai.needsConsent) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        settleAiConsent(context, ref.read(settingsRepositoryProvider), provider: ai.provider, baseUrl: ai.baseUrl).then((yes) {
          if (yes && mounted) ref.read(aiDrainProvider)().ignore();
        }).ignore();
      });
    }, fireImmediately: true);
    // сеть вернулась: всё, что ждало ИИ без связи, уходит сразу
    ref.listenManual(onlineProvider, (previous, next) {
      if (next.value != true || previous?.value == true) return;
      ref.read(aiDrainProvider)().ignore();
      ref.read(telegramPullProvider)().ignore();
      _retryPreviews();
    });
    // старые вещи под нынешние правила: размеры картинок для доски и заголовки вместо имён файлов
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // открыли касанием уведомления по месту или заметки в окне виджета
      initialLaunch().then(_onRawLaunch).ignore();
      listenLaunches(_onRawLaunch);
      // на iPhone «Поделиться» открывает само приложение: присланное приходит сюда
      _shared = ref.read(sharedInboxProvider).listen((pieces) {
        if (mounted) receiveShared(context, ref, pieces).ignore();
      }, onError: (_) {});
      // iPad: файлы, брошенные мимо холстов, — заметка, как присланное через «Поделиться»
      final drops = ref.read(dropSourceProvider);
      _looseDrops = drops?.loose.listen((drop) {
        if (!mounted) return;
        receiveShared(context, ref, [
          for (final path in drop.paths) SharedPiece(value: path, kind: SharedKind.file),
          // текст и ссылка из Safari или Заметок — текстом заметки, а не файлом .txt
          for (final text in drop.texts) SharedPiece(value: text, kind: Uri.tryParse(text.trim())?.hasScheme == true && !text.trim().contains(' ') ? SharedKind.url : SharedKind.text),
        ]).ignore();
      });
      // не прочиталось мимо холста: плашка здесь
      _failedDrops = drops?.failed.listen((_) {
        if (mounted) showNote(ScaffoldMessenger.of(context), L.of(context).attachFailed);
      });
      // касания и кнопки уведомлений браузера: выполняет эта вкладка, фонового процесса там нет
      _taps = ref.read(notificationTapsProvider).listen((tap) => _onNotificationTap(tap).ignore());
      // вечерний возврат и смахнутые закреплённые — как фоновая задача телефона раз в 15 минут,
      // пока сайт открыт. iPhone тоже: его фон по расписанию не обещан; у компьютера фона нет вовсе
      if (isWeb || isIOS || isDesktop) {
        _browserTick().ignore();
        _browserTimer = Timer.periodic(const Duration(minutes: 15), (_) => _browserTick().ignore());
      }
      // при открытии: файлы, которые не успели лечь до закрытия или выключения телефона
      ref.read(captureServiceProvider).files.drain().ignore();
      // вещи, которые ещё не разобраны извлекателями или разобраны старой их версией
      _sweepFacts().ignore();
      // хранилище: сперва правки снаружи, сделанные, пока приложение было закрыто, потом свои
      ref.read(vaultSyncProvider).run().ignore();
      _watchVault();
      // всё, что накопилось без сети или без ключа, и что переслали боту
      ref.read(aiDrainProvider)().ignore();
      ref.read(telegramPullProvider)().ignore();
      // корзина держит удалённое 30 дней, дальше стирает вместе с файлами
      ref.read(trashRepositoryProvider).purgeExpired(ref.read(clockProvider)()).ignore();
      final l = L.of(context);
      final capture = ref.read(captureServiceProvider);
      capture.fillImageSizes().ignore();
      capture.reclassifyNotes().ignore();
      capture.shortenPlaceNames().ignore();
      // сперва подпись вместо имени файла, потом её день — съёмки или сохранения, как выбрано
      String untitled({required String mime, required String fileName, required DateTime at}) => untitledFor(l, mime: mime, fileName: fileName, at: at);
      final byShot = ref.read(titleByShotProvider)();
      capture.retitleFileNames(untitled).then((_) => capture.retitleUntitled(untitled, byShot: byShot)).ignore();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _measuresTimer?.cancel();
    _syncStatus?.removeListener(_refreshShares);
    _watch?.stop().ignore();
    _placeTimer?.cancel();
    _shared?.cancel().ignore();
    _looseDrops?.cancel().ignore();
    _failedDrops?.cancel().ignore();
    _taps?.cancel().ignore();
    _browserTimer?.cancel();
    _panel?.stop();
    _workspace.dispose();
    _selection.dispose();
    _days.dispose();
    super.dispose();
  }

  // раскладка рабочего пространства живёт здесь, выше переключения на телефонный вид:
  // поворот iPad и Split View на трети снимают оболочку, а вкладки и деление ждут возврата
  late final WorkspaceController _workspace = WorkspaceController(_preferences());

  SharedPreferences? _preferences() {
    try {
      return ref.read(preferencesProvider);
    } on Object {
      return null;
    }
  }

  PanelBridge? _panel;

  ShareAccess? _shareAccess;
  ValueNotifier<SyncStatus>? _syncStatus;
  DateTime? _sharesAt;

  // первый удачный проход после запуска — всегда, дальше — только когда файлы ходили
  void _refreshShares() {
    final status = _syncStatus!.value;
    // заметки приехали из облака раньше первой своей: это новое устройство, а не новый человек
    final hints = ref.read(hintsRepositoryProvider);
    if (status.received > 0 && hints.state.step == StartStep.stow && !hints.state.done.contains(StartEvent.stowed)) hints.finish().ignore();
    final access = _shareAccess;
    if (status.running || status.error != null || status.lastAt == null || status.lastAt == _sharesAt) return;
    if (access == null || !access.canCreate) return;
    final first = _sharesAt == null;
    _sharesAt = status.lastAt;
    if (!first && status.sent == 0 && status.received == 0) return;
    access.service!.refresh().catchError((Object _) {}).ignore();
  }

  /// Ответы боковой панели браузера: запись тем же сервисом, что строка, поиск тем же
  /// поиском. Под «Кодом на вход» панель только записывает: папку и найденное не видит.
  PanelBridge _panelBridge() {
    bool locked() => (ref.read(privacyLockProvider).value ?? ref.read(startLockProvider))?.appLock ?? false;
    return PanelBridge(
      link: PanelLink(),
      locked: locked,
      capture: (text) async {
        final id = await ref.read(captureServiceProvider).capture(CaptureInput(text: text));
        final saved = await ref.read(itemsRepositoryProvider).get(id);
        final folders = ref.read(foldersProvider).value ?? const [];
        return (id: id, folder: folders.where((one) => one.id == saved?.item.folderId).firstOrNull?.name);
      },
      undo: (id) => discardNotes(providersOf(context), [id]),
      search: (query) async {
        final now = ref.read(clockProvider)();
        final found = await ref.read(itemsRepositoryProvider).search(query: parseSearch(query, now), now: now, limit: 8);
        return [
          for (final result in found.results)
            PanelNote(id: result.card.id, title: shownTitle(result.card.title), line: linesUnderTitle(result.card.body, result.card.title).firstOrNull, folder: result.card.folderName),
        ];
      },
      // строка главной живёт и во вкладке рабочего места: от неё заметка откроется своей вкладкой
      open: (id) {
        final from = _dock.currentContext ?? context;
        if (from.mounted) openItem(from, id).ignore();
      },
      // строке телефона в панели — база на чтение, её записи выполняют те же службы
      database: PanelDbServer(ref.read(databaseProvider)),
      schema: AppDatabase.schema,
      writes: PanelWrites(
        captureAll: (inputs) => ref.read(captureServiceProvider).captureAll(inputs),
        append: (id, text) => ref.read(itemsRepositoryProvider).append(id, text, ref.read(clockProvider)()),
        makeFolder: (name, parentId) => ref.read(foldersRepositoryProvider).create(name, parentId: parentId),
        makeSmartFolder: (name, query) => ref.read(smartFoldersRepositoryProvider).create(name: name, query: query),
        makeDocument: (kind, title, folderId) => ref.read(documentsRepositoryProvider).create(kind, title: title, folderId: folderId),
        placeFile: (name, bytes) async {
          // вложение из панели — во временную папку вкладки: хранитель файлов перенесёт его в хранилище
          final Directory root = ref.read(cacheRootProvider) ?? ref.read(scratchRootProvider);
          final file = File(p.join(root.path, 'panel', '${DateTime.now().microsecondsSinceEpoch}-$name'));
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes);
          return file.path;
        },
      ),
    );
  }

  Timer? _placeTimer;
  Timer? _measuresTimer;
  StreamSubscription<List<SharedPiece>>? _shared;
  StreamSubscription<DroppedFiles>? _looseDrops;
  StreamSubscription<DropFailure>? _failedDrops;
  StreamSubscription<NotificationTap>? _taps;
  Timer? _browserTimer;

  /// Касание уведомления открывает заметку (на мониторе — вкладкой) или экран; кнопка
  /// выполняется так же, как фоновым процессом телефона, и база сама переставит будильники.
  Future<void> _onNotificationTap(NotificationTap tap) async {
    if (tap.action != notificationOpen) {
      await handleReminderAction(ref.read(itemsRepositoryProvider), actionId: tap.action, itemId: reminderItemId(tap.payload), now: ref.read(clockProvider)());
      return;
    }
    if (!mounted) return;
    final target = notificationTarget(tap.payload);
    final plain = target.kind == null && !tap.payload.startsWith('hidden:') && tap.payload != syncCopyPayload;
    if (plain && target.itemId != null) {
      // строка главной живёт и во вкладке рабочего места: от неё заметка откроется своей вкладкой
      final from = _dock.currentContext ?? context;
      if (from.mounted) openItem(from, target.itemId!).ignore();
      return;
    }
    if (notificationRoute(tap.payload) case final route?) appNavigator.currentState?.push(route);
  }

  /// Раз в 15 минут на сайте — то, что телефон делает фоновыми задачами: вечерний возврат,
  /// смахнутые закреплённые и недельная проверка мёртвых ссылок (берёт только ссылки, которые
  /// не проверялись неделю).
  Future<void> _browserTick() async {
    // на телефоне мёртвые ссылки проверяются только по Wi-Fi: мобильный трафик на это не тратится
    if (await onWifi()) ref.read(linkCheckerProvider).run().catchError((_) {}).ignore();
    if (!mounted) return;
    // открыто сутками: следующие разы повторов ставятся и без правок в базе
    ref.invalidate(remindersProvider);
    await _returns().tick().catchError((_) => null);
    await _syncNotices(force: true);
  }

  ReturnService _returns() {
    final language = ref.read(languageProvider).value ?? AppLanguage.resolve(WidgetsBinding.instance.platformDispatcher.locales);
    final l = lookupL(language.locale);
    return ReturnService(
      ref.read(databaseProvider),
      prefs: ref.read(preferencesProvider),
      port: ref.read(notificationPortProvider),
      clock: ref.read(clockProvider),
      settings: () => ref.read(returnSettingsProvider).value ?? const ReturnSettings(),
      l: () => l,
    );
  }

  /// Точные будильники при прошлом взгляде. Человек разрешает их в настройках телефона (по
  /// карточке или плашке) — вернувшись, напоминания переставляются точными, и наоборот.
  bool? _exactSeen;

  Future<void> _recheckExact() async {
    final allowed = await ref.read(exactAlarmsProvider).allowed();
    if (!mounted) return;
    ref.invalidate(exactNeededProvider);
    final changed = _exactSeen != null && _exactSeen != allowed;
    _exactSeen = allowed;
    if (changed) await ref.read(reminderServiceProvider).refresh(ref.read(clockProvider)(), again: true);
  }

  /// Сработавшее по месту снять, тревоги поставить заново. Без Android (тесты) канал молчит.
  Future<void> _syncPlaces() async {
    if (!mounted) return;
    final l = L.of(context);
    await PlaceAlarmService(
      ref.read(databaseProvider),
      channel: ref.read(placeChannelProvider),
      settings: () => ref.read(returnSettingsProvider).value ?? const ReturnSettings(),
      l: () => l,
    ).sync();
  }

  /// Слежка за папкой хранилища, пока приложение на экране.
  VaultWatch? _watch;

  void _watchVault() {
    _watch?.stop().ignore();
    _watch = VaultWatch(ref.read(databaseProvider), root: ref.read(vaultRootProvider), onChange: () => ref.read(vaultSyncProvider).run())..start();
    // пока приложение на экране, правка с другого телефона приходит сразу
    ref.read(syncServiceProvider).listen().ignore();
  }

  /// Запуск снаружи: уведомление по месту или заметка из окна виджета открывают заметку или экран
  /// возврата. Кнопки виджета iPhone (строка, микрофон, камера) выполняет строка главной: на
  /// Android у них своё окно, сюда они не приходят.
  void _onRawLaunch(String? raw) {
    if (!mounted) return;
    if (launchActionOf(raw) case final action?) {
      if (defaultTargetPlatform == TargetPlatform.iOS) _dockAction(action).ignore();
      return;
    }
    final payload = openPayloadOf(raw);
    if (payload == null) return;
    if (notificationRoute(payload) case final route?) Navigator.of(context).push(route);
  }

  Future<void> _dockAction(LaunchAction action) async {
    // приложение открылось на заметке или листе: кнопка виджета — про строку главной
    Navigator.of(context).popUntil((route) => route.isFirst);
    final dock = _dock.currentState;
    if (dock == null) return;
    switch (action) {
      case LaunchAction.compose:
        dock.focusLine();
      case LaunchAction.voice:
        await dock.startVoice();
      case LaunchAction.attach:
        dock.openTray();
      case LaunchAction.camera:
        var photos = const <PickedFile>[];
        try {
          photos = await pickCameraPhoto();
        } on PlatformException {
          // камеры нет или её не дали: снимка нет
        }
        if (!mounted || photos.isEmpty) return;
        _dock.currentState?.attach(photos);
        _dock.currentState?.focusLine();
    }
  }

  Future<void> _sweepFacts() async {
    final facts = ref.read(factsPipelineProvider);
    await facts.sweep();
    await facts.sweepNetwork();
    // сеть докачала копии страниц старых ссылок — разобрать их сразу
    await facts.sweep();
  }

  Future<void> _handOverFiles() async {
    final db = ref.read(databaseProvider);
    final waiting = await db.select(db.fileJobs).get();
    if (waiting.isNotEmpty) await ref.read(fileWorkProvider)();
  }

  /// Разобрать «Без папки» заново и сказать, сколько разложено, с «Отменить».
  Future<void> _sortInbox() async {
    final sorter = ref.read(autoSorterProvider);
    final moved = await sorter.sortInbox();
    if (moved.isEmpty || !mounted) return;
    Haptics.move().ignore();
    final l = L.of(context);
    showUndo(ScaffoldMessenger.of(context), message: l.autoSorted(moved.length), label: l.undo, onUndo: () => sorter.undoSort(moved), overDock: true, plain: true);
  }

  /// Ссылки, превью которых сорвалось (сеть оборвалась, телефон уснул), — ещё раз.
  void _retryPreviews() {
    final ids = ref.read(pendingPreviewsProvider).value;
    if (ids != null && ids.isNotEmpty) ref.read(linkPreviewServiceProvider).retry(ids).ignore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // ушёл из приложения, а файл ещё ложится: система доделает, даже если Stowa выгрузят
    if (state == AppLifecycleState.paused) {
      // снимок виджета ждал конца набора — пишется сейчас, пока процесс жив
      ref.read(widgetSyncProvider).flush();
      _handOverFiles().ignore();
      _watch?.stop().ignore();
      _watch = null;
      ref.read(syncServiceProvider).stopListening();
      // iPhone: вечернее возвращающее — заранее, пока процесс жив; долгую обработку — снова
      if (isIOS) {
        _returns().planAhead().catchError((_) => null).ignore();
        scheduleIPhoneProcessing().catchError((_) {}).ignore();
      }
      return;
    }
    // вернулся: вечер мог наступить, пока приложение было свёрнуто
    if (state == AppLifecycleState.resumed && (isIOS || isDesktop)) _browserTick().ignore();
    // «ближайшее» считается от момента подписки, после паузы его надо пересчитать
    if (state != AppLifecycleState.resumed) return;
    ref.read(captureServiceProvider).files.drain().ignore();
    _sweepFacts().ignore();
    _retryPreviews();
    // пока приложение было свёрнуто, могло сработать напоминание по месту — снять его
    _syncPlaces().ignore();
    // вернулся из системных настроек — место «всегда» могли разрешить
    ref.invalidate(placeNeedsAlwaysProvider);
    // и точные будильники: поменялось — стоящие напоминания переставляются другим способом
    _recheckExact().ignore();
    // пока приложение было свёрнуто, файлы могли поправить снаружи (Obsidian, Syncthing)
    ref.read(vaultSyncProvider).run().ignore();
    _watchVault();
    ref.invalidate(upcomingProvider);
    // повторы стоят на месяц вперёд от прошлого пересчёта: дни прошли — ставятся следующие
    ref.invalidate(remindersProvider);
    // вернулся в приложение: то, что фон не успел, разбирается сейчас
    ref.read(aiDrainProvider)().ignore();
    // корешки «Под рукой» включены — служба на месте; вернулся с правом — включаются
    ref.read(edgeControlProvider).resumed().ignore();
    ref.read(telegramPullProvider)().ignore();
    // смахнутые закреплённые (Android 14+ даёт смахнуть) встают обратно
    _syncNotices(force: true).ignore();
  }

  /// Уведомления заметок, закреплённых в уведомлениях. Под «Кодом на вход» на экране
  /// блокировки без текста; выбор записывается и для фонового прохода.
  Future<void> _syncNotices({bool force = false}) async {
    final notices = ref.read(noticesProvider).value;
    if (notices == null) return;
    final private = (ref.read(privacyLockProvider).value ?? ref.read(startLockProvider))?.appLock ?? false;
    try {
      await ref.read(preferencesProvider).setBool(noticePrivatePref, private);
    } on Object {
      // окна и тесты без настроек: фон возьмёт прежний выбор
    }
    if (!mounted) return;
    await ref.read(noticeServiceProvider).sync(notices, private: private, force: force);
  }

  final _dock = GlobalKey<LineDockState>();

  /// Заметки и папки, выбранные удержанием (29.12.2026). На мониторе выбор свой у вкладки.
  final _selection = HomeSelection();

  void _selected() => setState(() {});

  // лента со строкой — одним ключом: сложил и раскрыл Duo, и она переезжает на новое место
  // с прокруткой и набранным, а не собирается заново
  final _phoneKey = GlobalKey();

  /// Раскрытый Duo: заметка в правой половине. Выбрал человек — [_paneChosen]; не выбирал —
  /// там первая заметка ленты.
  String? _paneId;
  var _paneChosen = false;
  var _panes = false;

  /// Заметка, открытая экраном поверх главной: раскрыл Duo — она встаёт в правую половину.
  ({String id, Route<void> route})? _pushed;

  Future<void> _open(String id) async {
    if (_panes) {
      // холст, база и рисунок — свои экраны во всю ширину: в половине им тесно
      final kind = (await ref.read(itemsRepositoryProvider).get(id))?.item.kind;
      if (!mounted) return;
      if (kind == ItemKind.canvas || kind == ItemKind.base || kind == ItemKind.drawing) {
        Navigator.of(context).push(itemRoute(id)).ignore();
        return;
      }
      setState(() {
        _paneId = id;
        _paneChosen = true;
      });
      return;
    }
    _paneId = id;
    _show((switched) => itemRoute(id, onSwitched: switched), id);
  }

  /// Заметка экраном поверх главной. Закрыли её — раскрытый Duo покажет справа её же, но
  /// следующее складывание экран не откроет: человек её уже закрыл. Перелистнули свайпом на
  /// другую — раскрытый Duo покажет ту, что на экране сейчас.
  void _show(Route<void> Function(ValueChanged<String> switched) make, String id) {
    late final Route<void> route;
    route = make((shown) {
      if (_pushed?.route == route) _pushed = (id: shown, route: route);
      _paneId = shown;
    });
    _pushed = (id: id, route: route);
    Navigator.of(context).push(route).then((_) {
      if (_pushed?.route != route) return;
      _pushed = null;
      _paneChosen = false;
    }).ignore();
  }

  /// Лента главной и карусель дней над ней: двигают друг друга.
  final _timeline = GlobalKey<NoteTimelineState>();
  late final _days = FeedDays(
    source: () => _timeline.currentState,
    // заголовок дня встаёт сразу под прилипшей каруселью: её высоту место дня
    // (`getOffsetToReveal`) уже вычло само — прибавлять её второй раз нельзя, день вставал
    // на 110 точек ниже, и над ним висела заметка прошлого дня (снимок хозяина 06.12.2026)
    line: 0,
    more: () => ref.read(feedLimitProvider.notifier).more(),
    reset: () => ref.read(feedLimitProvider.notifier).reset(),
    gap: _carouselGap,
  );

  /// Карусель дней в прокрутке главной: по ней видно, сколько шапки ещё над ней.
  final _carousel = GlobalKey();

  double _carouselGap() {
    final box = _carousel.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached) return 0;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport is! RenderBox) return 0;
    return box.localToGlobal(Offset.zero, ancestor: viewport as RenderBox).dy;
  }

  /// «Все» в полосе: лента главной к началу. Лента листается общим контроллером экрана — тем же,
  /// что везёт её к началу касанием часов на iPhone.
  void _feedToTop() {
    for (final position in [...?PrimaryScrollController.maybeOf(context)?.positions]) {
      position.animateTo(0, duration: Motion.long, curve: Motion.emphasized).ignore();
    }
  }

  /// Duo сложили или раскрыли: открытая заметка не теряется. Экран поверх главной уходит
  /// в правую половину; заметка из правой половины встаёт экраном. Что набрано в правке,
  /// сохраняется при уходе со страницы заметки, строка ввода переезжает со своим текстом.
  void _switchPanes(bool panes) {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (panes) {
      final pushed = _pushed;
      _pushed = null;
      // поверх заметки открыто ещё что-то (история, фото) — не трогаем
      if (pushed == null || !pushed.route.isCurrent) return;
      navigator.removeRoute(pushed.route);
      setState(() {
        _paneId = pushed.id;
        _paneChosen = true;
      });
      return;
    }
    final id = _paneId;
    // поверх главной уже что-то открыто (настройки, папка) — заметку на него не кладём
    if (!_paneChosen || id == null || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    _show((switched) => itemRouteInPlace(id, onSwitched: switched), id);
  }

  @override
  Widget build(BuildContext context) {
    // касание тега где угодно (STOWA-10): строка главной ищет по нему. После кадра — экран
    // заметки ещё закрывается, и фокус строке до этого не отдать
    ref.listen(tagSearchProvider, (_, request) {
      if (request == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _dock.currentState?.searchTag(request.tag));
    });
    // оба вида собираются здесь, а не в LayoutBuilder: клавиатура меняет высоту тела каждый кадр
    // своего выезда, и LayoutBuilder пересобирал бы на каждом кадре всю ленту и строку (телефон:
    // «дёргается, 10 FPS»). Одни и те же виджеты Flutter второй раз не строит
    final wide = WorkspaceShell(
      controller: _workspace,
      onFind: () => _dock.currentState?.focusLine(),
      composer: (open) => LineDock(key: _dock, onOpenItem: open, onboarding: true, maxWidth: 760),
    );
    // iPhone Duo: время и камера в полосе справа. Сложен — в полосе папки и микрофон, раскрыт
    // горизонтально — экран делится по сгибу: лента слева, заметка справа. Отступы окна и его
    // ширина от клавиатуры не меняются: главная от неё не пересобирается
    final apple = ref.read(onAppleProvider);
    final strip = sideStripOf(context, apple: apple);
    final size = MediaQuery.sizeOf(context);
    final panes = duoPanes(size, strip);
    if (panes != _panes) {
      final now = panes;
      WidgetsBinding.instance.addPostFrameCallback((_) => _switchPanes(now));
    }
    _panes = panes;
    final railed = strip > 0 && !panes;
    final phone = KeyedSubtree(
      key: _phoneKey,
      child: Stack(
        children: [
          _Feed(
            onOpen: _open,
            selection: _selection,
            onTag: (name) => _dock.currentState?.searchTag(name),
            days: _days,
            timeline: _timeline,
            carousel: _carousel,
            shelf: !railed,
            paneId: panes ? _paneId : null,
            panes: panes,
          ),
          // строка на время выбора прячется, а не снимается: набранное в ней остаётся
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _selection.active,
              child: AnimatedOpacity(
                opacity: _selection.active ? 0 : 1,
                duration: Motion.medium,
                curve: Motion.emphasized,
                child: LineDock(key: _dock, onOpenItem: _open, onboarding: true, voiceOutside: railed),
              ),
            ),
          ),
          Positioned(
            left: Space.screen,
            right: Space.screen,
            bottom: 0,
            child: AboveSystemBar(lift: 16, child: HomeSelectionDock(selection: _selection)),
          ),
        ],
      ),
    );
    final Widget body;
    if (strip == 0) {
      body = phone;
    } else {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // раскрыт — ровно до сгиба посередине экрана, сложен — всё левее полосы
          SizedBox(width: panes ? size.width / 2 : size.width - strip, child: BesideStrip(child: phone)),
          Expanded(
            child: panes
                ? _NotePane(id: _paneId, onGone: () => setState(() => _paneId = null))
                : SideStrip(
                    width: strip,
                    body: _HomeRail(onAll: _feedToTop, selection: _selection),
                    accent: StripMic(dock: _dock),
                  ),
          ),
        ],
      );
    }
    // ширина экрана от клавиатуры не меняется: это решение не пересобирает главную при её выезде
    final wideNow = strip == 0 && size.width >= workspaceWidth(context, apple: apple);
    // раскрыли окно на рабочее пространство: отмеченного в ленте телефона там не видно
    if (wideNow && _selection.active) WidgetsBinding.instance.addPostFrameCallback((_) => _selection.clear());
    // под главной — своё фото, если выбрано: экран тогда прозрачный
    return PopScope(
      // «Назад» сперва снимает выбор, а не закрывает приложение
      canPop: !_selection.active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.clear();
      },
      child: BackdropLayer(
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: BackdropScope.scaffoldColor(context),
          // рабочее пространство под клавиатурой не сжимается: иначе окна, доки и карточки
          // меняли бы высоту на каждом кадре её выезда (iPad). Строку поднимает оболочка сама
          resizeToAvoidBottomInset: !wideNow,
          // широкое окно (браузер, компьютер) — рабочее пространство с доками и вкладками;
          // обходы, слежка за хранилищем и синхронизация остаются здесь, при любой ширине
          // iPad включает его раньше, с 744 точек (`workspaceWidth`); у Duo с полосой его нет
          body: LayoutBuilder(
            builder: (context, constraints) => strip == 0 && constraints.maxWidth >= workspaceWidth(context, apple: apple)
                ? wide
                : panes
                ? NotePaneScope(open: _open, child: body)
                : body,
          ),
        ),
      ),
      ),
    );
  }
}

/// Лента главной. Читает базу потоками: закинул — вещь въезжает сама.
class _Feed extends ConsumerWidget {
  const _Feed({
    required this.onOpen,
    required this.onTag,
    required this.days,
    required this.timeline,
    required this.carousel,
    this.shelf = true,
    this.paneId,
    this.panes = false,
    required this.selection,
  });

  final HomeSelection selection;

  final ValueChanged<String> onOpen;
  final ValueChanged<String> onTag;

  /// Карусель дней над лентой и её связь с прокруткой.
  final FeedDays days;
  final GlobalKey<NoteTimelineState> timeline;

  /// Ключ прилипшей карусели: по нему связь узнаёт, сколько шапки над ней.
  final GlobalKey carousel;

  /// Папки пилюлями наверху. Сложенный Duo держит их столбиком в полосе справа.
  final bool shelf;

  /// Раскрытый Duo: заметка, открытая в правой половине, — её карточка обведена.
  final String? paneId;
  final bool panes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final filesRoot = ref.watch(filesRootProvider);
    final now = ref.read(clockProvider)();
    final pinned = ref.watch(pinnedTagsProvider).value ?? const [];
    final upcoming = ref.watch(upcomingProvider).value ?? const [];
    final recent = ref.watch(recentItemsProvider).value ?? const [];
    final pinnedNotes = ref.watch(pinnedItemsProvider).value ?? const [];
    final inbox = [...pinnedNotes, ...recent].any((card) => card.folderId == null);
    final folders = ref.watch(foldersProvider).value ?? const [];
    final smart = ref.watch(smartFoldersProvider).value ?? const [];
    final items = ref.read(itemsRepositoryProvider);
    // карточка шага знакомства стоит над строкой: лента оставляет и под неё место, низ не прячется
    final hints = ref.watch(hintsProvider).value;
    // системную полосу снизу добавляют сами отступы ленты (AboveSystemBar) и точки: от неё лента
    // пересобиралась целиком на первых кадрах выезда клавиатуры, когда полоса уходит под неё
    final lift = _dockSpace + (hints != null && visibleStep(hints, today: ref.read(hintsRepositoryProvider).today) != null ? 130 : 0);

    final layout = ref.watch(homeLayoutProvider).value ?? HomeLayout.stickers;
    final chat = layout == HomeLayout.chat && (recent.isNotEmpty || pinnedNotes.isNotEmpty);
    final ai = ref.watch(aiSettingsProvider).value;
    // папки первыми: куда что лежит, видно сразу при открытии
    final shelfRow = shelf && (folders.isNotEmpty || smart.isNotEmpty || inbox)
        ? Padding(
            padding: EdgeInsets.only(top: 6, bottom: chat ? 10 : 16),
            child: FolderShelf(
              // только верхние: вложенные видны внутри своей папки
              folders: [for (final folder in folders) if (folder.parentId == null) folder],
              onOpen: (folder) => Navigator.of(context).push(folderRoute(folder.id)),
              selection: selection,
              smart: smart,
              onSmart: (one) => Navigator.of(context).push(smartFolderRoute(one.id)),
              // всё, что ещё не разложено, одной лентой
              onInbox: inbox ? () => Navigator.of(context).push(folderRoute(null)) : null,
            ),
          )
        : null;
    final aiBanner = ai != null && ai.stalled
        ? Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, 16),
            // плашка ведёт прямо к ключу, а не в общий список настроек
            child: AiPausedBanner(settings: ai, onTap: () => Navigator.of(context).push(aiRoute())),
          )
        : null;
    // над заметками: закреплённые теги, ближайшие напоминания
    Future<void> doneReminder(ItemCard next) async {
      final messenger = ScaffoldMessenger.of(context);
      Haptics.send().ignore();
      // у повтора закрывается тот раз, что на карточке, серия идёт дальше
      final before = await items.completeReminder(next.id, ref.read(clockProvider)(), shown: next.reminderAt);
      // случайный тап не стирает напоминание насовсем
      showUndo(messenger, message: l.reminderCleared, label: l.undo, onUndo: () => items.restoreReminder(next.id, before), overDock: true, plain: true);
    }

    final tagsRow = pinned.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: PinnedTagsRow(
              tags: pinned,
              filesRoot: filesRoot,
              onTap: (tag) => onTag(tag.name),
              onAdd: () => showTagSheet(context, pin: true),
              addTooltip: l.tagAdd,
            ),
          );
    final above = <Widget>[
      ?tagsRow,
      // «Планы» — плиткой справа от карточки, в её высоту: у свёрнутого верха она остаётся на месте
      if (upcoming.isNotEmpty && MediaQuery.sizeOf(context).width < plansBesideFrom) ...[
        ReminderCarousel(items: upcoming, now: now, onDone: doneReminder, onOpen: (next) => onOpen(next.id)),
        const PlansBar(always: true),
      ] else if (upcoming.isNotEmpty)
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 64),
              child: ReminderCarousel(items: upcoming, now: now, onDone: doneReminder, onOpen: (next) => onOpen(next.id)),
            ),
            const Positioned(top: 0, right: Space.screen, bottom: 16, width: 56, child: PlansButton()),
          ],
        )
      else
        const PlansBar(),
    ];
    // просьбы и подсказки: в чате они стоят у строки ввода, чтобы их было видно сразу
    final notices = <Widget>[
      // спросить про уведомления один раз, когда уже есть что возвращать
      if (recent.isNotEmpty && ref.watch(returnsAskedProvider).value == false) const ReturnsAskCard(),
      // «12 ссылок с habr.com без папки — сделать папку?»
      if (ref.watch(folderSuggestionProvider).value case final suggestion?) FolderSuggestCard(suggestion: suggestion),
      // напоминание по месту поставлено, а без места «всегда» оно не сработает
      const PlaceAlwaysCard(),
      // напоминание ко времени впереди, а точные будильники не разрешены — придёт с опозданием
      const ExactAlarmCard(),
      const ReturnPills(),
      // снаружи пришло много заметок (Syncthing, компьютер): видно, что приложение их забирает
      VaultSyncBar(sync: ref.watch(vaultSyncProvider)),
      // в браузере на узком окне: заметки лежат только в нём, напоминание о копии
      const CopyNudgeHost(padding: EdgeInsets.fromLTRB(Space.screen, 4, Space.screen, 8)),
      // меню долгого нажатия не видно, пока не нажмёшь: сказать, когда заметок уже несколько
      HintBanner(tip: Tip.longPress, when: recent.length + pinnedNotes.length >= 5, padding: const EdgeInsets.fromLTRB(Space.screen, 4, Space.screen, 8)),
    ];
    final feed = NoteTimeline(
      key: timeline,
      layout: layout,
      selection: selection,
      replies: ref.watch(chatRepliesProvider).value ?? true,
      // точки заметок держатся над строкой ввода, как аватарки в чате
      bottomInset: lift,
      selectedId: panes ? paneNoteOf(paneId, pinnedNotes, recent) : null,
      items: recent,
      // в чате закреплённые — строкой сверху, как в Telegram
      pinned: chat ? const [] : pinnedNotes,
      filesRoot: filesRoot,
      now: now,
      aiSorting: ai?.active ?? false,
      onOpen: (card) => onOpen(card.id),
      onMove: (card) => moveItem(context, ref, card),
      onAct: (card) => showItemActions(context, ref, card),
      // галочка пункта ставится прямо в ленте, заметку открывать не нужно
      onToggle: (card, line) {
        final body = toggleCheckLine(card.body, line);
        if (body != card.body) items.setBody(card.id, body, ref.read(clockProvider)()).ignore();
      },
    );

    // карусель дней ленты: держится наверху, пока листаешь, и двигает ленту, а лента — её
    days.days = carouselDays(recent);
    days.hasOlder = recent.length >= ref.watch(feedLimitProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => days.follow());
    final dayCarousel = days.days.isEmpty
        ? null
        : DayCarousel(
            key: const ValueKey('day-carousel'),
            days: days.days,
            position: days.at,
            now: now,
            filesRoot: filesRoot,
            onScrub: days.scrub,
            onHold: days.hold,
            height: chat ? chatDayCarouselHeight : dayCarouselHeight,
          );

    // верх главной сворачивается весь: шапка с кнопками, папки, полоса дней, теги. Напоминания
    // и закреплённые остаются (27.12.2026). null — настройка ещё читается
    final folded = ref.watch(homeTopFoldedProvider).value;
    final topShown = folded == null ? null : !folded;
    void fold(bool on) {
      HapticFeedback.selectionClick();
      ref.read(settingsRepositoryProvider).setHomeTopFolded(on).ignore();
    }

    final header = Folding(shown: topShown, child: _HomeHeader(onFold: () => fold(true)));
    // стрелка возврата стоит над строкой ввода
    Widget withJump(Widget scroll) => FeedJump(
      newestBelow: chat,
      bottom: lift - 16,
      onNewest: days.reset,
      child: scroll,
    );

    // чат с собой: шапка, папки, карусель дней, закреплённые теги, напоминания и закреплённые
    // заметки стоят сверху в том же порядке, что в других видах (хозяин 06.12.2026: напоминания
    // в начале переписки было не видно); переписка листается от строки ввода вверх — новое
    // внизу, у пальца
    if (chat) {
      final barred = upcoming.isNotEmpty || pinnedNotes.isNotEmpty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // отступ под часы остаётся и у свёрнутого верха
          SafeArea(bottom: false, child: header),
          // шапки нет — строка закреплённых не прижимается к часам
          if (barred) Folding(shown: folded, unknown: false, child: const SizedBox(height: 6)),
          if (!barred) Folding(shown: folded, unknown: false, child: UnfoldBar(onUnfold: () => fold(false))),
          ?aiBanner,
          if (shelfRow != null) Folding(shown: topShown, child: shelfRow),
          // порядок как в других видах (хозяин 07.12.2026): полоса дней, закреплённые теги,
          // ниже одной строкой напоминания и закреплённые заметки — ближе всего к переписке.
          // Верх в покое сжат: полоса дней узкая, напоминание — строкой, а не карточкой
          // («в покое пол экрана занято, это некрасиво»)
          if (dayCarousel != null)
            Folding(
              shown: topShown,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, 10),
                child: SizedBox(height: chatDayCarouselHeight, child: dayCarousel),
              ),
            ),
          if (tagsRow != null) Folding(shown: topShown, child: tagsRow),
          if (!barred) const PlansBar(),
          if (barred)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _ChatPinBar(reminders: upcoming, notes: pinnedNotes, now: now, onOpen: onOpen, onDone: doneReminder),
                  ),
                  // «Планы» рядом со строкой: есть, пока есть о чём напоминать
                  if (upcoming.isNotEmpty || overdueCount(ref) > 0)
                    const Padding(padding: EdgeInsets.only(left: 8), child: SizedBox.square(dimension: 48, child: PlansButton(radius: 24))),
                  // верх свёрнут — вернуть его кнопкой рядом со строкой, без своей полосы
                  Folding(
                    shown: folded, unknown: false,
                    axis: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _RoundBarButton(
                        key: const ValueKey('home-unfold'),
                        icon: 'expand_more',
                        tooltip: l.homeTopUnfold,
                        fill: Tokens.containerHigh,
                        color: Tokens.onSurface,
                        size: 48,
                        onTap: () => fold(false),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: withJump(
              NotificationListener<ScrollUpdateNotification>(
                onNotification: (_) {
                  days.follow();
                  return false;
                },
                child: CustomScrollView(
                  reverse: true,
                  slivers: [
                    SliverToBoxAdapter(child: AboveSystemBar(lift: lift)),
                    for (final widget in notices.reversed) SliverToBoxAdapter(child: widget),
                    SliverToBoxAdapter(child: feed),
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    // прокрутка под строкой состояния: карусель прилипает под ней, а не под часами
    return SafeArea(
      bottom: false,
      child: withJump(NotificationListener<ScrollUpdateNotification>(
        onNotification: (_) {
          days.follow();
          return false;
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: header),
            SliverToBoxAdapter(child: Folding(shown: folded, unknown: false, child: UnfoldBar(onUnfold: () => fold(false)))),
            if (aiBanner != null) SliverToBoxAdapter(child: aiBanner),
            if (shelfRow != null) SliverToBoxAdapter(child: Folding(shown: topShown, child: shelfRow)),
            if (dayCarousel != null)
              FoldProgress(
                shown: topShown,
                builder: (context, value) => value == 0
                    ? const SliverToBoxAdapter(child: SizedBox.shrink())
                    : SliverPersistentHeader(pinned: true, delegate: _PinnedCarousel(dayCarousel, boxKey: carousel, share: value)),
              ),
            // всё под каруселью — одним куском: пока палец держит карусель при видимой шапке,
            // заметки едут сдвигом вверх и уходят под карусель (`FeedDays.shift`)
            SliverToBoxAdapter(
              child: ValueListenableBuilder<double>(
                valueListenable: days.shift,
                builder: (context, shift, below) => ClipRect(
                  clipBehavior: shift > 0 ? Clip.hardEdge : Clip.none,
                  child: Transform.translate(offset: Offset(0, -shift), child: below),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [...above, ...notices, if (recent.isNotEmpty || pinnedNotes.isNotEmpty) feed],
                ),
              ),
            ),
            if (recent.isEmpty && pinnedNotes.isEmpty && folders.isEmpty)
              // не SliverFillRemaining: тот мерит высоту текста без его ширины 260 и в пейзаже
              // iPhone (430 точек) недодавал места — подпись вылезала за край. Здесь остаток
              // экрана — только нижняя граница, высота — настоящая
              SliverLayoutBuilder(
                builder: (context, constraints) => SliverToBoxAdapter(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: math.max(0, constraints.viewportMainAxisExtent - constraints.precedingScrollExtent)),
                    child: AboveSystemBar(lift: lift, child: _Empty(message: l.homeEmpty)),
                  ),
                ),
              )
            else
              SliverToBoxAdapter(child: AboveSystemBar(lift: lift)),
          ],
        ),
      )),
    );
  }
}

/// Карусель дней, прилипшая под строкой состояния: на фоне главной, с полями экрана.
class _PinnedCarousel extends SliverPersistentHeaderDelegate {
  _PinnedCarousel(this.carousel, {required this.boxKey, this.share = 1});

  final Widget carousel;
  final Key boxKey;

  /// Верх сворачивается: от высоты полосы осталась эта доля.
  final double share;

  /// Сверху 4, снизу 10: заголовок дня в ленте встаёт сразу под ней.
  static const extent = dayCarouselHeight + 14;

  @override
  double get minExtent => extent * share;

  @override
  double get maxExtent => extent * share;

  @override
  // полоса закрывает ленту под собой куском фона: над своим фото — тем же куском фото
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => BackdropFill(
    key: boxKey,
    child: ClipRect(
      clipBehavior: share < 1 ? Clip.hardEdge : Clip.none,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: extent,
        maxHeight: extent,
        child: Opacity(
          opacity: share,
          child: Padding(padding: const EdgeInsets.fromLTRB(Space.screen, 4, Space.screen, 10), child: carousel),
        ),
      ),
    ),
  );

  @override
  bool shouldRebuild(_PinnedCarousel old) => old.carousel != carousel || old.share != share;
}

/// Шапка главной: имя, сколько заметок и папок, кнопки каталога, карты и настроек, стрелка,
/// которая сворачивает весь верх.
class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({required this.onFold});

  final VoidCallback onFold;

  /// Столько ширины остаётся имени и строке «203 заметки · 4 папки»; кнопки делят остальное.
  static const _nameWidth = 150.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final folders = ref.watch(foldersProvider).value ?? const [];
    // имя открытого хранилища, как в шапке дока на сайте (хозяин 06.12.2026: «как на сайте,
    // чтобы не название, а как папка»); касание ведёт к хранилищам
    final list = ref.watch(vaultsProvider).value;
    final current = list?.all.where((one) => one.db == list.current).firstOrNull;
    // хранилище внутри приложения своего имени не имеет: «Внутри приложения» заголовком не годится
    final name = current == null || current.mode == VaultMode.app ? l.appName : vaultLabel(l, current, inBrowser: ref.watch(storedInBrowserProvider));
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 12, Space.screen, 14),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              key: const ValueKey('home-vault'),
              onTap: () => Navigator.of(context).push(storageRoute()),
              radius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.headlineSmall!.copyWith(fontSize: 24, height: 1.1)),
                  // итог под именем: сколько всего накопилось; в узкой шапке — двумя строками,
                  // а не обрезкой «3 па…»
                  if (ref.watch(notesCountProvider).value case final notes? when notes > 0) ...[
                    const SizedBox(height: 3),
                    Text(
                      // переносится только между частями: «193 заметки» и «3 папки» не рвутся
                      [l.itemsCount(notes), if (folders.isNotEmpty) l.foldersCount(folders.length)].map((part) => part.replaceAll(' ', ' ')).join(' · '),
                      maxLines: 2,
                      style: text.bodySmall!.copyWith(color: Tokens.muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // «Год назад», «Неделю назад»: круглой кнопкой, только когда есть что вспомнить
          const OnThisDayButton(),
          // сцепленные кнопки, как «править» и «ещё» на странице заметки
          _HeaderGroup(
            buttons: [
              // скрытое открыто: замок закрывает его сразу
              if (ref.watch(hiddenOpenProvider).value ?? false)
                (icon: 'lock_open', tooltip: l.hiddenCloseRow, onTap: () => ref.read(privacyServiceProvider).close()),
              // все папки и заметки деревом, отдельным экраном
              (icon: 'account_tree', tooltip: l.catalogTitle, onTap: () => Navigator.of(context).push(catalogRoute())),
              // где что сохранено
              (icon: 'map', tooltip: l.mapTitle, onTap: () => Navigator.of(context).push(mapRoute())),
              // ключ ИИ, теги, папки и правила, язык
              (icon: 'tune', tooltip: l.settingsTitle, onTap: () => Navigator.of(context).push(settingsRoute())),
              // свернуть шапку, папки, дни и теги: на экране останутся закреплённые и заметки
              (icon: 'expand_less', tooltip: l.homeTopFold, onTap: onFold),
            ],
            width: MediaQuery.sizeOf(context).width - Space.screen * 2 - _nameWidth,
          ),
        ],
      ),
    );
  }
}

/// Напоминания и закреплённое в чате — одной строкой сверху, как закреплённое в Telegram:
/// сперва напоминания по времени, за ними закреплённые заметки, «1 из 3», слева полоска
/// делений — сколько их и какая сейчас. Напоминание в строке белое с точками, как его
/// карточка в других видах, и с галочкой; закреплённая — тёмная, с кнопкой списка всех.
/// Касание открывает заметку, палец вверх или влево показывает следующую, вниз или вправо —
/// прежнюю. Хозяин 07.12.2026: про прежний счётчик-кнопку «совсем не понятно, даже я не
/// догадался», про карточку напоминания над чатом — «в покое пол экрана занято».
class _ChatPinBar extends StatefulWidget {
  const _ChatPinBar({required this.reminders, required this.notes, required this.now, required this.onOpen, required this.onDone});

  final List<ItemCard> reminders;
  final List<ItemCard> notes;
  final DateTime now;
  final ValueChanged<String> onOpen;
  final ValueChanged<ItemCard> onDone;

  @override
  State<_ChatPinBar> createState() => _ChatPinBarState();
}

/// Что стоит в строке: напоминание или закреплённая заметка (одна заметка бывает обоими).
typedef _BarEntry = ({ItemCard card, bool reminder});

class _ChatPinBarState extends State<_ChatPinBar> {
  // показанное помнится по ключу: сняли соседнее напоминание — строка не перескакивает
  String? _shownKey;
  var _forward = true;
  var _drag = 0.0;

  List<_BarEntry> get _entries => [
    for (final card in widget.reminders) (card: card, reminder: true),
    for (final card in widget.notes) (card: card, reminder: false),
  ];

  static String _keyOf(_BarEntry entry) => '${entry.reminder ? 'remind' : 'pin'}:${entry.card.id}';

  int _indexIn(List<_BarEntry> entries) => math.max(0, entries.indexWhere((entry) => _keyOf(entry) == _shownKey));

  void _step(int by) {
    final entries = _entries;
    if (entries.length < 2) return;
    HapticFeedback.selectionClick();
    setState(() {
      _forward = by > 0;
      _shownKey = _keyOf(entries[(_indexIn(entries) + by) % entries.length]);
    });
  }

  // палец прошёл порог или ушёл быстро: вверх и влево — следующая, вниз и вправо — прежняя
  void _release(double velocity) {
    final distance = _drag;
    _drag = 0;
    if (distance.abs() < 24 && velocity.abs() < 300) return;
    final direction = velocity.abs() >= 300 ? velocity : distance;
    _step(direction < 0 ? 1 : -1);
  }

  Future<void> _showAll(String shownId) async {
    final l = L.of(context);
    final picked = await showOptionsSheet<String>(
      context,
      title: l.chatPinnedAll,
      selected: shownId,
      options: [
        for (final note in widget.notes) SheetChoice(value: note.id, title: shownTitle(note.title), subtitle: note.folderName, icon: 'keep'),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _shownKey = 'pin:$picked');
    widget.onOpen(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final entries = _entries;
    final index = _indexIn(entries);
    final entry = entries[index];
    final card = entry.card;
    final reminder = entry.reminder;
    final many = entries.length > 1;
    final key = _keyOf(entry);
    // напоминание — белое, как его карточка в других видах; закреплённая — тёмная
    final fill = reminder ? Tokens.accent : Tokens.containerLow;
    final ink = reminder ? Tokens.onAccent : Tokens.onSurface;
    final soft = reminder ? Tokens.onAccentVariant : Tokens.onSurfaceVariant;
    final mark = reminder ? Tokens.onAccent : (card.folderColor == null ? Tokens.onSurface : FolderPalette.ink(card.folderColor!));
    final label = reminder ? reminderWhen(l, card.reminderAt!, widget.now) : l.homePinned;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: fill),
      duration: Motion.medium,
      curve: Motion.emphasized,
      builder: (context, color, child) => Material(color: color, borderRadius: BorderRadius.circular(20), clipBehavior: Clip.antiAlias, child: child),
      child: GestureDetector(
        onVerticalDragUpdate: many ? (details) => _drag += details.delta.dy : null,
        onVerticalDragEnd: many ? (details) => _release(details.velocity.pixelsPerSecond.dy) : null,
        onHorizontalDragUpdate: many ? (details) => _drag += details.delta.dx : null,
        onHorizontalDragEnd: many ? (details) => _release(details.velocity.pixelsPerSecond.dx) : null,
        child: InkWell(
          key: const ValueKey('chat-pin-bar'),
          onTap: () => widget.onOpen(card.id),
          child: Stack(
            children: [
              // точки напоминания проступают и тают вместе с белым
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: reminder ? 1 : 0,
                  duration: Motion.medium,
                  child: CustomPaint(painter: ReminderDots(Tokens.onAccent)),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(many ? 10 : 14, 9, 8, 9),
                child: Row(
                  children: [
                    if (many) ...[
                      _PinSegments(count: entries.length, index: index, color: mark, rest: soft.withValues(alpha: 0.3)),
                      const SizedBox(width: 10),
                    ],
                    AnimatedSwitcher(
                      duration: Motion.medium,
                      child: Icon(
                        symbolIcon(reminder ? 'alarm' : 'keep', filled: true),
                        key: ValueKey(key),
                        size: 20,
                        color: reminder ? Tokens.onAccent : (card.folderColor ?? Tokens.muted),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      // подпись и заголовок въезжают с той стороны, куда листали, прежние тают
                      child: AnimatedSwitcher(
                        duration: Motion.medium,
                        switchInCurve: Motion.emphasizedDecelerate,
                        switchOutCurve: Curves.easeOut,
                        layoutBuilder: (current, previous) => Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                        transitionBuilder: (child, animation) {
                          final incoming = child.key == ValueKey(key);
                          final from = (incoming ? 1 : -1) * (_forward ? 0.6 : -0.6);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(position: Tween(begin: Offset(0, from), end: Offset.zero).animate(animation), child: child),
                          );
                        },
                        child: Column(
                          key: ValueKey(key),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelSmall!.copyWith(fontWeight: FontWeight.w600, color: soft)),
                                ),
                                // на узком экране место нужнее времени, счёт показывает полоска делений
                                if (many && MediaQuery.sizeOf(context).width >= plansBesideFrom) ...[
                                  const SizedBox(width: 6),
                                  Text(l.chatPinnedCount(index + 1, entries.length), style: text.labelSmall!.copyWith(color: soft.withValues(alpha: 0.75))),
                                ],
                              ],
                            ),
                            Text(shownTitle(card.title), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodyMedium!.copyWith(color: ink)),
                          ],
                        ),
                      ),
                    ),
                    if (reminder) ...[
                      const SizedBox(width: 8),
                      _RoundBarButton(
                        key: const ValueKey('chat-pin-done'),
                        icon: 'check',
                        tooltip: l.homeReminderDone,
                        fill: Tokens.accentTonal,
                        color: Tokens.onAccent,
                        onTap: () => widget.onDone(card),
                      ),
                    ] else if (widget.notes.length > 1) ...[
                      const SizedBox(width: 8),
                      _RoundBarButton(
                        key: const ValueKey('chat-pin-all'),
                        icon: 'format_list_bulleted',
                        tooltip: l.chatPinnedAll,
                        fill: Tokens.containerHigh,
                        color: Tokens.onSurfaceVariant,
                        onTap: () => _showAll(card.id),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Круглая кнопка 40 справа в строке чата: галочка напоминания или список закреплённых.
class _RoundBarButton extends StatelessWidget {
  const _RoundBarButton({super.key, required this.icon, required this.tooltip, required this.fill, required this.color, this.size = 40, required this.onTap});

  final double size;

  final String icon;
  final String tooltip;
  final Color fill;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: fill,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(dimension: size, child: Icon(symbolIcon(icon), size: 22, color: color)),
        ),
      ),
    );
  }
}

/// Полоска делений слева в строке чата, как в Telegram: деление на напоминание или
/// закреплённую, нынешнее залито. Больше пяти — видно окно из пяти вокруг нынешней.
class _PinSegments extends StatelessWidget {
  const _PinSegments({required this.count, required this.index, required this.color, required this.rest});

  final int count;
  final int index;
  final Color color;
  final Color rest;

  static const _visible = 5;
  static const _height = 38.0;
  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    final shown = math.min(count, _visible);
    final start = (index - _visible ~/ 2).clamp(0, count - shown);
    final segment = (_height - _gap * (shown - 1)) / shown;
    return SizedBox(
      width: 3,
      height: _height,
      child: Column(
        children: [
          for (var slot = 0; slot < shown; slot++) ...[
            if (slot > 0) const SizedBox(height: _gap),
            AnimatedContainer(
              key: ValueKey('chat-pin-segment-$slot'),
              duration: Motion.short,
              curve: Motion.emphasized,
              height: segment,
              decoration: BoxDecoration(
                color: start + slot == index ? color : rest,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Заметка правой половины раскрытого Duo: выбранная или, пока не выбирали, первая в ленте.
String? paneNoteOf(String? chosen, List<ItemCard> pinned, List<ItemCard> recent) => chosen ?? [...pinned, ...recent].firstOrNull?.id;

/// Полоса справа сложенного Duo: папки столбиком, как полка главной.
class _HomeRail extends ConsumerWidget {
  const _HomeRail({required this.onAll, required this.selection});

  final HomeSelection selection;

  final VoidCallback onAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(foldersProvider).value ?? const [];
    final smart = ref.watch(smartFoldersProvider).value ?? const [];
    final recent = ref.watch(recentItemsProvider).value ?? const [];
    final pinned = ref.watch(pinnedItemsProvider).value ?? const [];
    final inbox = [...pinned, ...recent].any((card) => card.folderId == null);
    return FolderRail(
      // только верхние: вложенные видны внутри своей папки
      folders: [for (final folder in folders) if (folder.parentId == null) folder],
      onOpen: (folder) => Navigator.of(context).push(folderRoute(folder.id)),
      onAll: onAll,
      selection: selection,
      smart: smart,
      onSmart: (one) => Navigator.of(context).push(smartFolderRoute(one.id)),
      onInbox: inbox ? () => Navigator.of(context).push(folderRoute(null)) : null,
    );
  }
}

/// Правая половина раскрытого Duo: открытая заметка со своими кнопками в полосе у часов.
/// Заметку меняют касанием в ленте; удалили её — встаёт первая в ленте.
class _NotePane extends ConsumerWidget {
  const _NotePane({required this.id, required this.onGone});

  final String? id;
  final VoidCallback onGone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = id;
    if (chosen != null) {
      // удалили (в корзину или насовсем) — справа встаёт первая в ленте
      final item = ref.watch(itemProvider(chosen));
      if (item.hasValue && (item.value == null || item.value!.item.deletedAt != null)) WidgetsBinding.instance.addPostFrameCallback((_) => onGone());
    }
    final shown = paneNoteOf(chosen, ref.watch(pinnedItemsProvider).value ?? const [], ref.watch(recentItemsProvider).value ?? const []);
    // половина чуть светлее ленты: видно, где кончается одна и начинается другая
    return Theme(
      data: Theme.of(context).copyWith(scaffoldBackgroundColor: Tokens.containerLow),
      child: ColoredBox(
        color: Tokens.containerLow,
        child: shown == null
            ? _PaneEmpty(message: L.of(context).duoPaneEmpty)
            : Navigator(
                key: const ValueKey('note-pane'),
                pages: [NotePanePage(name: shown, builder: (_) => ItemScreen(id: shown))],
                onDidRemovePage: (_) {},
              ),
      ),
    );
  }
}

/// Заметок ещё нет: в правой половине — куда встанет первая.
class _PaneEmpty extends StatelessWidget {
  const _PaneEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final strip = sideStripOf(context, apple: true);
    return Padding(
      padding: EdgeInsets.only(right: strip),
      child: _Empty(message: message),
    );
  }
}

/// Кнопки шапки одной группой: крупные углы только снаружи, между кнопками узкий зазор.
class _HeaderGroup extends StatelessWidget {
  const _HeaderGroup({required this.buttons, required this.width});

  final List<({String icon, String tooltip, VoidCallback onTap})> buttons;

  /// Сколько места отдано группе: на узком телефоне кнопки уже, но не тоньше 40.
  final double width;

  @override
  Widget build(BuildContext context) {
    final each = ((width - 2 * (buttons.length - 1)) / buttons.length).clamp(40.0, 50.0);
    const outer = Radius.circular(24);
    const inner = Radius.circular(8);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, button) in buttons.indexed) ...[
          if (index > 0) const SizedBox(width: 2),
          Tooltip(
            message: button.tooltip,
            child: Material(
              color: Tokens.containerHigh,
              borderRadius: BorderRadius.horizontal(left: index == 0 ? outer : inner, right: index == buttons.length - 1 ? outer : inner),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: button.onTap,
                child: SizedBox(
                  width: each,
                  height: 48,
                  child: Icon(symbolIcon(button.icon), size: 21, color: Tokens.onSurface),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShapeBadge(
              shape: BadgeShape.cookie9,
              size: 72,
              color: Tokens.containerHigh,
              child: Icon(symbolIcon('inbox'), size: 32, color: Tokens.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Tokens.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
