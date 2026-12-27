import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' show Finder, WidgetTester, find;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:pdfrx/pdfrx.dart' show Pdfrx;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stowa/services/landing_text.dart';
import 'package:stowa/services/pdf_export.dart' show PdfOutcome, notePdfExporterProvider;
import 'package:stowa/app.dart';
import 'package:stowa/core/fs/import_pick.dart' show BrowserImport;
import 'package:stowa/core/clipboard/clipboard_images.dart';
import 'package:stowa/core/theme/app_theme.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/hints_repository.dart';
import 'package:stowa/data/providers.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/known_vaults.dart' show KnownVault, VaultList;
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/backdrop.dart';
import 'package:stowa/domain/hints.dart';
import 'package:stowa/domain/article_text.dart';
import 'package:stowa/domain/edge_settings.dart';
import 'package:stowa/domain/reminder_leads.dart' show defaultLeads;
import 'package:stowa/domain/return_plan.dart';
import 'package:stowa/features/privacy/privacy_flows.dart';
import 'package:stowa/features/share/share_receiver.dart';
import 'package:stowa/services/privacy/seal_crypto.dart';
import 'package:stowa/services/billing/store_channel.dart';
import 'package:stowa/services/billing/store_checkout.dart';
import 'package:stowa/services/billing/subscription.dart';
import 'package:stowa/services/sync/cloud_history.dart';
import 'package:stowa/services/sync/key_lock.dart';
import 'package:stowa/services/sync/sync_service.dart' show SyncAccount;
import 'package:stowa/services/edge_channel.dart';
import 'package:stowa/services/link_checker.dart';
import 'package:stowa/services/media_probe.dart';
import 'package:stowa/services/place_channel.dart';
import 'package:stowa/services/place_service.dart';
import 'package:stowa/services/place_search.dart';
import 'package:stowa/services/reminder_service.dart';
import 'package:stowa/services/share_intake.dart';
import 'package:stowa/services/exact_alarms.dart';
import 'package:stowa/services/telegram_service.dart';
import 'package:stowa/services/vault/vault_location.dart';
import 'package:stowa/l10n/app_localizations.dart';
import 'package:stowa/domain/app_downloads.dart';
import 'package:stowa/features/settings/apps_sheet.dart' show appDownloadsProvider;

/// База в памяти, своя папка файлов и замёрзшие часы — для виджет-тестов.
class TestWorld {
  TestWorld({DateTime? now}) : now = now ?? DateTime(2026, 11, 2, 10) {
    // просмотр PDF спрашивает временную папку у системы, а канала path_provider в тестах нет
    Pdfrx.cacheDirectoryPath ??= Directory.systemTemp.createTempSync('stowa_pdfrx').path;
  }

  final DateTime now;
  final db = AppDatabase.memory();
  final files = Directory.systemTemp.createTempSync('stowa_test');

  /// База, которую видит приложение, если не [db]: боковая панель браузера читает базу
  /// вкладки через канал (`panel_db.dart`).
  AppDatabase? database;

  /// Сколько раз приложение просило систему доделать файлы в фоне.
  var fileWorkAsked = 0;

  /// Сколько раз главная просила модель прочесть фразы с числами для графиков.
  var measuresAsked = 0;

  /// Включён ли показ 18+ в настройках.
  var showAdult = false;

  /// Предложения папки, на которые уже ответили.
  var dismissedSuggestions = <String>{};
  final _dismissed = StreamController<Set<String>>.broadcast();

  /// Присланное через «Поделиться», как его отдаёт главному окну iPhone.
  final shared = StreamController<List<SharedPiece>>.broadcast();

  /// Место хранилища уже выбрано: по умолчанию сразу главная, без экрана первого запуска.
  var vaultAsked = true;

  /// Заметки лежат в браузере (`storedInBrowserProvider`): там прячется то, что без телефона не работает.
  var inBrowser = false;

  /// Приложение для компьютера (`onComputerProvider`): подписи без «телефона».
  var onComputer = false;

  /// Сборка для iPhone и iPad (`onAppleProvider`): iPad узнаётся по размеру окна.
  var ios = false;

  /// Свои геозоны у устройства: у телефона есть, у сайта и компьютера — нет.
  var placeAlarmsHere = true;

  /// Выгрузка, которую «выбрали» окном браузера для переноса; null — выбор отменили.
  BrowserImport? browserImport;

  /// Знакомство и подсказки. По умолчанию выключены: старые тесты не ждут карточек над строкой.
  /// Тесты знакомства ставят `HintsRepository.memory()` до `app()`.
  HintsRepository hints = HintsRepository.memory(const HintsState(off: true));

  /// Что открывать при запуске.
  var startScreen = StartScreen.home;

  /// Оформление без настоящих настроек.
  var appearance = const Appearance();

  /// Своё фото на фоне без настоящих настроек; файл фото тест кладёт в [files] сам.
  var backdrop = const Backdrop();

  /// Что «выбрали» окном выбора фото для фона; null — окно закрыли.
  ({Uint8List bytes, String extension})? backdropPick;

  /// Схемы из обоев; пусто — как Android до 12.
  ({ColorScheme light, ColorScheme dark})? wallpaper;

  /// Папка хранилища пропала или отозвали доступ.
  var vaultMissing = false;

  /// Что вернёт окно выбора папки.
  String? pickedFolder;

  /// Что вернёт окно выбора файла закладок.
  String? pickedFile;

  /// Единственное место хранилища, как на iPhone; null — как на Android.
  Directory? vaultHome;

  /// Браузер: папка, где лежат второе и следующие хранилища (на сайте — `/vaults`).
  String? browserVaults;

  /// Файлы, которые просили открыть программой системы, и есть ли чем: настоящий вызов на
  /// компьютере запустил бы чужую программу.
  final openedFiles = <String>[];
  var canOpenFiles = false;

  /// Базы других хранилищ по имени — в памяти, открываются при смене хранилища.
  final vaultDatabases = <String, AppDatabase>{};

  /// С какой готовой базой просили пересобрать приложение (смена хранилища).
  final reopened = <AppDatabase?>[];

  /// Дан ли «Доступ ко всем файлам».
  var allFiles = true;

  /// Android для мест: что разрешено и какие тревоги поставлены.
  final placeChannel = FakePlaceChannel();

  /// Точные будильники: по умолчанию разрешены, плашка не выскакивает в чужих тестах.
  final exactAlarms = FakeExactAlarms();

  /// Где телефон «сейчас» для «Я сейчас дома».
  PlaceFix? currentPlace;

  /// Поиск адреса на экране места: что найдётся и как назовётся точка.
  final placeLookup = FakePlaceLookup();

  /// Уведомления: сколько раз спросили разрешение.
  final notifications = FakeNotificationPort();

  /// Место «пока открыто» разрешено и сколько раз его спросили.
  var placeGranted = true;
  var placeAsked = 0;

  /// Копии страниц для читалки: id заметки → HTML. Разбор без отдельного потока —
  /// у виджет-теста поддельное время, и поток не дождался бы ответа.
  final pages = <String, String>{};

  /// Что ответят адреса проверке ссылок; кого нет — живой.
  final linkReplies = <String, LinkReply>{};

  /// «Под рукой»: канал к службе (вызовы по именам) и настройки корешков без настоящих prefs.
  final edge = FakeEdgeChannel();
  EdgeSettings edgeSettings = const EdgeSettings();
  final _edgeChanges = StreamController<EdgeSettings>.broadcast();

  /// Выгрузки в PDF (id заметок) и чем они кончаются.
  final pdfExports = <String>[];
  PdfOutcome pdfOutcome = PdfOutcome.saved;

  /// Текст со страницы stowa.work/download: главная забирает его один раз.
  String? landingText;

  /// Ключ отпечатка и сам палец: по умолчанию датчика нет.
  final fingerprintKey = MemoryKeyStore();
  final biometrics = FakeBiometrics();

  List<Override> get overrides => [
        notePdfExporterProvider.overrideWithValue((note, {origin}) async {
          pdfExports.add(note.item.id);
          return pdfOutcome;
        }),
        storedInBrowserProvider.overrideWithValue(inBrowser),
        onComputerProvider.overrideWithValue(onComputer),
        onAppleProvider.overrideWithValue(ios),
        notificationPortProvider.overrideWithValue(notifications),
        placeGrantedProvider.overrideWith((ref) async => placeGranted),
        askPlaceProvider.overrideWithValue(() async {
          placeAsked++;
          return placeGranted = true;
        }),
        databaseProvider.overrideWithValue(database ?? db),
        articleLoaderProvider.overrideWithValue((id, url) async => pages[id] == null ? null : extractArticle(pages[id]!, Uri.parse(url))),
        linkCheckProvider.overrideWithValue((uri) async => linkReplies['$uri'] ?? LinkReply.alive),
        startFilesRootProvider.overrideWithValue(files),
        appSupportProvider.overrideWithValue(files),
        fingerprintKeyProvider.overrideWithValue(fingerprintKey),
        biometricsProvider.overrideWithValue(biometrics),
        kdfSettingsProvider.overrideWithValue(const KdfSettings(memoryKib: 256, passes: 1)),
        vaultAskedProvider.overrideWithValue(vaultAsked),
        hintsRepositoryProvider.overrideWithValue(hints),
        vaultMissingProvider.overrideWithValue(vaultMissing),
        vaultPickerProvider.overrideWithValue(() async => pickedFolder),
        bookmarksPickerProvider.overrideWithValue(() async => pickedFile),
        backdropPickerProvider.overrideWithValue(() async => backdropPick),
        browserImportPickerProvider.overrideWithValue(({required bool file}) async => browserImport),
        vaultHomeProvider.overrideWithValue(vaultHome),
        if (browserVaults case final browserVaults?) browserVaultsRootProvider.overrideWithValue(browserVaults),
        // тесты изображают телефон; с [inBrowser] — сайт, где галереи нет
        galleryInTrayProvider.overrideWithValue(!inBrowser),
        clipboardPeekProvider.overrideWithValue(!inBrowser),
        fileOpenerProvider.overrideWithValue((path, mime) async {
          openedFiles.add(path);
          return canOpenFiles;
        }),
        vaultChannelProvider.overrideWithValue(_TestChannel(this)),
        vaultDatabaseProvider.overrideWithValue((name) => vaultDatabases[name] ??= AppDatabase.memory()),
        reopenSessionProvider.overrideWithValue((prepared) async => reopened.add(prepared)),
        clockProvider.overrideWithValue(() => now),
        // обоев в тестах нет: как Android до 12
        wallpaperProvider.overrideWith((ref) async => wallpaper),
        // превью ссылок в тестах без интернета: сеть «молчит», вещь остаётся как есть
        linkFetchProvider.overrideWithValue((uri) async => throw const SocketException('тест без сети')),
        linkPostProvider.overrideWithValue((uri, body) async => throw const SocketException('тест без сети')),
        linkFetchWithProvider.overrideWithValue((uri, headers) async => throw const SocketException('тест без сети')),
        // Android нет: система роликов не читает, кадров нет
        mediaProbeProvider.overrideWithValue(const _NoMedia()),
        // очередь ИИ в тестах не ходит в сеть сама, плашек разбора не бывает
        aiDrainProvider.overrideWithValue(() async {}),
        aiMeasuresProvider.overrideWithValue(() async => measuresAsked++),
        aiSortedProvider.overrideWith((ref) => const Stream.empty()),
        aiBusyProvider.overrideWith((ref) => const Stream.empty()),
        // GPS в тестах нет: место не ставится
        placeStampProvider.overrideWithValue((id) async {}),
        whereAmIProvider.overrideWithValue(() async => null),
        // Android нет: место «всегда», Wi-Fi и тревоги — из полей мира
        placeChannelProvider.overrideWithValue(placeChannel),
        exactAlarmsProvider.overrideWithValue(exactAlarms),
        // тесты изображают телефон: геозоны есть
        placeAlarmsHereProvider.overrideWithValue(placeAlarmsHere),
        currentPlaceProvider.overrideWithValue(() async => currentPlace),
        placeLookupProvider.overrideWithValue(placeLookup),
        landingTextProvider.overrideWithValue(() {
          final text = landingText;
          landingText = null;
          return text;
        }),
        // ссылки на приложения в тестах из поля, без сети
        appDownloadsProvider.overrideWith((ref) async => appDownloads),
        // бота Telegram в тестах нет
        telegramPullProvider.overrideWithValue(() async => 0),
        telegramStateProvider.overrideWith((ref) => Stream.value(const TelegramState())),
        onlineProvider.overrideWith((ref) => const Stream.empty()),
        // фоновой работы системы в тестах нет: сколько раз её просили, видно по счётчику
        fileWorkProvider.overrideWithValue(() async => fileWorkAsked++),
        edgeChannelProvider.overrideWithValue(edge),
        edgeAvailableProvider.overrideWithValue(true),
        sharedInboxProvider.overrideWithValue(shared.stream),
        if (settings case final settings?)
          settingsRepositoryProvider.overrideWithValue(settings)
        else ...[
          aiSettingsProvider.overrideWith((ref) => Stream.value(aiSettings)),
          languageProvider.overrideWith((ref) => Stream.value(null)),
          vaultsProvider.overrideWith((ref) => Stream.value(vaults)),
          placeEnabledProvider.overrideWith((ref) => Stream.value(true)),
          showAdultProvider.overrideWith((ref) => Stream.value(showAdult)),
          crashReportsProvider.overrideWith((ref) => Stream.value(true)),
          articleImagesProvider.overrideWith((ref) => Stream.value(false)),
          startScreenProvider.overrideWithValue(startScreen),
          appearanceProvider.overrideWith((ref) => Stream.value(appearance)),
          backdropProvider.overrideWith((ref) => Stream.value(backdrop)),
          startScreenChoiceProvider.overrideWith((ref) => Stream.value(startScreen)),
          titleByShotProvider.overrideWithValue(() => true),
          aiFirstProvider.overrideWithValue(() => settings?.ai.aiFirst ?? false),
          workEndProvider.overrideWithValue(() => 18 * 60),
          workEndChoiceProvider.overrideWith((ref) => Stream.value(18 * 60)),
          remindLeadsProvider.overrideWithValue(() => settings?.remindLeads ?? defaultLeads),
          remindLeadsChoiceProvider.overrideWith((ref) => settings?.watchRemindLeads() ?? Stream.value(defaultLeads)),
          titleDateProvider.overrideWith((ref) => Stream.value(TitleDate.shot)),
          noteOpenModeProvider.overrideWith((ref) => Stream.value(noteOpenMode)),
          homeLayoutProvider.overrideWith((ref) => Stream.value(homeLayout)),
          noteSwipeReversedProvider.overrideWith((ref) => Stream.value(noteSwipeReversed)),
          chatRepliesProvider.overrideWith((ref) => Stream.value(chatReplies)),
          homeTopFoldedProvider.overrideWith((ref) => Stream.value(homeTopFolded)),
          trashOnProvider.overrideWith((ref) => Stream.value(trashOn)),
          trashOnNowProvider.overrideWithValue(() => trashOn),
          actionToastsProvider.overrideWith((ref) => Stream.value(actionToasts)),
          // карточку «Возвращать сохранённое?» в чужих тестах уже закрыли
          returnsAskedProvider.overrideWith((ref) => Stream.value(true)),
          dismissedSuggestionsProvider.overrideWith((ref) async* {
            yield dismissedSuggestions;
            yield* _dismissed.stream;
          }),
          dismissSuggestionProvider.overrideWithValue((key) async {
            dismissedSuggestions = {...dismissedSuggestions, key};
            _dismissed.add(dismissedSuggestions);
          }),
          returnSettingsProvider.overrideWith((ref) => Stream.value(const ReturnSettings())),
          edgeSettingsProvider.overrideWith((ref) async* {
            yield edgeSettings;
            yield* _edgeChanges.stream;
          }),
          edgeControlProvider.overrideWithValue(
            EdgeControl(
              read: () => edgeSettings,
              write: (next) async {
                edgeSettings = next;
                _edgeChanges.add(next);
              },
              channel: edge,
            ),
          ),
        ],
        if (aiHttp case final aiHttp?) aiHttpProvider.overrideWithValue(aiHttp),
        if (photoImage case final photoImage?) photoImageProvider.overrideWithValue(photoImage),
        // аккаунт синхронизации — в памяти, сервер — поддельный, если тест его дал
        syncAccountStoreProvider.overrideWithValue(syncAccount),
        subscriptionStoreProvider.overrideWithValue(subscription),
        storeChannelProvider.overrideWithValue(storeChannel),
        storeBillingProvider.overrideWithValue(storeBilling),
        deviceCountryProvider.overrideWithValue(deviceCountry),
        keyLockCostProvider.overrideWithValue(keyLockCost),
        pastedFilesProvider.overrideWithValue(pasted.stream),
        notificationTapsProvider.overrideWithValue(notificationTaps.stream),
        clipboardImagesProvider.overrideWithValue(_TestClipboardImages(this)),
        urlOpenerProvider.overrideWithValue((url) async {
          openedUrls.add(url);
          return true;
        }),
        // тесты в сеть не ходят: без своего сервера — поддельный, который всем отказывает
        // по умолчанию сервер знает вошедшего (подписки нет) и отказывает во всём остальном:
        // служба подписки спрашивает аккаунт при запуске, и на 401 вышла бы из него
        syncHttpProvider.overrideWithValue(
          syncHttp ??
              MockClient((request) async {
                final email = SyncAccount.fromJson(syncAccount.value)?.email;
                if (request.url.path == '/v1/account' && email != null) return http.Response(jsonEncode({'email': email, 'active': false}), 200);
                return http.Response('', 401);
              }),
        ),
        if (vaultRoot case final vaultRoot?) vaultRootProvider.overrideWith(() => VaultRootNotifier(vaultRoot)),
        if (autofill case final autofill?) autofillWatchProvider.overrideWithValue(autofill),
        // история в облаке на поддельном сервере: вошли в Stowa Sync этого хранилища
        if (cloudHistory case final history?) ...[
          // как у настоящего: история ждёт входа. Экран, что читает её без слушателя, здесь зависнет
          cloudHistoryProvider.overrideWith((ref) async {
            await ref.watch(syncSignedInProvider.future);
            return history;
          }),
          syncSignedInProvider.overrideWith((ref) => Stream.value(true)),
          subscriptionProvider.overrideWith(
            (ref) => Stream.value(cloudSubscribed ? Subscription(signedIn: true, active: true, paidUntil: DateTime(2099)) : const Subscription(signedIn: true)),
          ),
        ],
      ];

  /// История версий в облаке на поддельном сервере; null — облака нет, как у невошедшего.
  CloudHistory? cloudHistory;

  /// С [cloudHistory]: действует ли подписка.
  var cloudSubscribed = true;

  /// Подстановка менеджера паролей в поле страницы (только браузер): тест отдаёт значение сам.
  AutofillWatch? autofill;

  /// Аккаунт синхронизации: по умолчанию не вошли.
  final syncAccount = MemoryKeyStore();

  /// Снимок подписки на устройстве: по умолчанию пусто.
  final subscription = MemoryKeyStore();

  /// Касса сборки: по умолчанию внешняя (APK с GitHub, сайт).
  StoreChannel storeChannel = StoreChannel.direct;

  /// Магазин устройства для сборок Play и App Store; вне магазинов — нет.
  StoreBilling? storeBilling;

  /// Страна устройства: по ней валюта внешней кассы.
  String? deviceCountry = 'RU';

  /// Цена Argon2 своего пароля шифрования: в тестах лёгкая.
  KeyLockCost keyLockCost = const KeyLockCost(memory: 64, iterations: 1);

  /// Буфер обмена: что «вставили» сочетанием Ctrl+V (в браузере — событие вставки страницы).
  final pasted = StreamController<List<XFile>>.broadcast();

  /// Касания и кнопки уведомлений браузера, которые выполняет главная.
  final notificationTaps = StreamController<NotificationTap>.broadcast();

  /// Картинка в буфере Android (то, что отдаёт канал `stowa/clipboard`); null — картинки нет.
  XFile? clipboardImage;

  /// Клавиатура телефона вставила картинку в поле [field] (Gboard: картинка из её буфера),
  /// дождаться, пока она ляжет.
  Future<void> fromKeyboard(WidgetTester tester, Finder field, XFile image) async {
    final bytes = await tester.runAsync(image.readAsBytes);
    final editable = tester.state<EditableTextState>(find.descendant(of: field, matching: find.byType(EditableText)));
    editable.insertContent(KeyboardInsertedContent(mimeType: image.mimeType ?? 'image/png', uri: 'content://keyboard/image', data: bytes));
    await settleFiles(tester);
  }

  /// Вставить картинку и дождаться, пока она ляжет. Обработчик живёт в поддельном времени
  /// теста, а файлы пишутся на настоящий диск: настоящая пауза и кадр по очереди.
  Future<void> paste(WidgetTester tester, List<XFile> files) async {
    pasted.add(files);
    await settleFiles(tester);
  }

  /// Дождаться, пока вставленный файл ляжет: настоящая пауза и кадр по очереди.
  Future<void> settleFiles(WidgetTester tester) async {
    // файл встаёт в очередь и уходит из неё, когда копия легла вложением; строка файлы
    // держит у себя до «Закинуть» — там очереди нет вовсе
    var queued = false;
    for (var step = 0; step < 120; step++) {
      final waiting = await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return (await db.select(db.fileJobs).get()).length;
      });
      await tester.pump(const Duration(milliseconds: 200));
      queued = queued || (waiting ?? 0) > 0;
      if ((queued && waiting == 0) || (!queued && step >= 40)) break;
    }
    await tester.pumpAndSettle();
  }

  /// Какие ссылки открывались во внешнем браузере.
  final openedUrls = <Uri>[];

  /// Поддельный сервер синхронизации.
  http.Client? syncHttp;

  /// Папка хранилища; null — хранилище не выбрано.
  Directory? vaultRoot;

  /// Без настоящих настроек: ключа нет. Тест плашки паузы подставляет сюда настройки на паузе.
  AiSettings aiSettings = const AiSettings();

  /// Настоящие настройки для тестов экрана настроек.
  SettingsRepository? settings;

  /// Как открывать заметки, когда настоящих настроек нет.
  NoteOpenMode noteOpenMode = NoteOpenMode.empty;

  /// Вид главной, когда настоящих настроек нет.
  HomeLayout homeLayout = HomeLayout.stickers;

  /// Листание заметок свайпом наоборот, когда настоящих настроек нет.
  bool noteSwipeReversed = false;

  /// Подписи под заметками в чате, когда настоящих настроек нет.
  bool chatReplies = true;

  /// Верх главной свёрнут, когда настоящих настроек нет.
  bool homeTopFolded = false;

  /// Корзина включена, когда настоящих настроек нет.
  bool trashOn = true;

  /// Сообщения после действий, когда настоящих настроек нет. У приложения по умолчанию их нет,
  /// а тестам нужна кнопка «Отменить» — здесь они включены.
  bool actionToasts = true;

  /// Известные хранилища и открытое, когда настоящих настроек нет.
  VaultList vaults = (current: 'stowa', all: const <KnownVault>[]);

  /// Поддельный поставщик ИИ.
  http.Client? aiHttp;

  /// Сжатие фото для чтения моделью: плагина телефона в тестах нет.
  Future<String?> Function(String path)? photoImage;

  /// Что отвечает `downloads.json` окну «Приложения Stowa».
  AppDownloads appDownloads = AppDownloads.soon;

  /// [locale] null — язык из настроек, как в приложении.
  Widget app({Locale? locale = const Locale('ru')}) => ProviderScope(overrides: overrides, child: StowaApp(locale: locale));

  /// Один виджет на теме и словарях приложения.
  Widget wrap(Widget child, {Locale locale = const Locale('ru')}) => ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: locale,
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: Scaffold(body: child),
        ),
      );

  Future<void> dispose() async {
    await pasted.close();
    await notificationTaps.close();
    await _dismissed.close();
    await _edgeChanges.close();
    shared.close().ignore();
    await db.close();
    for (final other in vaultDatabases.values) {
      await other.close();
    }
    if (files.existsSync()) files.deleteSync(recursive: true);
  }
}

/// Android мест в тестах: разрешение, сеть и тревоги — поля, которые тест читает и ставит.
class FakeNotificationPort implements NotificationPort {
  var asked = 0;

  /// Ответ системы на просьбу: пока не завершён, окно разрешения висит (как на iPhone).
  Completer<void>? answer;

  @override
  Future<void> ensurePermission() async {
    asked++;
    await answer?.future;
  }

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> schedule(Reminder one) async {}

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {}

  @override
  Future<void> scheduleQuiet({required int id, required String title, required String body, required DateTime at, required String payload}) async {}

  /// Заметки, закреплённые в уведомлениях: номер → заголовок.
  final pinned = <int, String>{};

  @override
  Future<void> showPinned({required int id, required String title, required String body, required String payload, required bool private}) async => pinned[id] = title;

  @override
  Future<void> cancel(int id) async => pinned.remove(id);

  @override
  Future<List<int>> activePinned() async => [...pinned.keys];
}

/// Поиск адреса без сети: [found] на любой запрос от трёх букв, точка зовётся [pointName].
class FakePlaceLookup implements PlaceLookup {
  List<FoundPlace> found = const [];
  String? pointName = 'Strada Pușkin 52, Chișinău';
  final queries = <String>[];

  @override
  Future<List<FoundPlace>> search(String query, {double? nearLatitude, double? nearLongitude}) async {
    queries.add(query);
    return query.trim().length < 3 ? const [] : found;
  }

  @override
  Future<String?> nameAt(double latitude, double longitude) async => pointName;
}

class FakeExactAlarms implements ExactAlarms {
  bool granted = true;
  int asked = 0;

  @override
  Future<bool> allowed() async => granted;

  @override
  Future<void> ask() async => asked++;
}

class FakePlaceChannel implements PlaceChannel {
  var background = false;
  var asked = 0;
  String? wifi;
  List<PlaceAlarm> alarms = const [];
  final fired = <String>[];

  @override
  Future<bool> hasBackground() async => background;

  @override
  Future<void> askBackground() async {
    asked++;
    background = true;
  }

  @override
  Future<String?> currentWifi() async => wifi;

  @override
  Future<void> sync(List<PlaceAlarm> alarms, {String channelName = ''}) async => this.alarms = List.of(alarms);

  @override
  Future<List<String>> takeFired() async {
    final taken = List.of(fired);
    fired.clear();
    return taken;
  }
}

/// Разрешение «Доступ ко всем файлам» из [TestWorld.allFiles]; просьба его сразу даёт.
class _NoMedia implements MediaProbe {
  const _NoMedia();

  @override
  Future<VideoInfo?> probe(String path) async => null;

  @override
  Future<List<bool>> frames(String path, List<Duration> at, List<String> outs, {int maxSide = 720}) async => [for (final _ in at) false];
}

class _TestChannel implements VaultChannel {
  _TestChannel(this.world);

  final TestWorld world;

  @override
  Future<bool> hasAllFiles() async => world.allFiles;

  @override
  Future<void> askAllFiles() async => world.allFiles = true;
}

/// Палец в тестах: есть ли датчик и что он ответит.
class FakeBiometrics implements Biometrics {
  bool present = false;
  bool answer = true;
  int asked = 0;

  /// Какой датчик у «телефона»: подпись строки и значок клавиши кода.
  BiometricKind kind = BiometricKind.fingerprint;

  @override
  Future<bool> available() async => present;

  @override
  Future<BiometricKind> sensorKind() async => kind;

  @override
  Future<bool> confirm(String reason) async {
    asked++;
    return present && answer;
  }
}

/// Буфер Android в тестах: картинку кладёт тест (`world.clipboardImage`).
class _TestClipboardImages extends ClipboardImages {
  _TestClipboardImages(this._world);

  final TestWorld _world;

  @override
  Future<bool> has() async => _world.clipboardImage != null;

  @override
  Future<XFile?> read() async => _world.clipboardImage;
}

/// Где на экране видимая часть слоя прокрутки: карточка текста заметки — слой, а не
/// прямоугольник виджета, и `getRect` её не меряет.
Rect sliverRect(WidgetTester tester, Finder finder) {
  final sliver = tester.renderObject(finder);
  return MatrixUtils.transformRect(sliver.getTransformTo(null), sliver.paintBounds);
}

/// Прокрутка экрана сверху вниз. Поле ввода внутри себя тоже `Scrollable`, вбок: на экране с
/// полем (настройки с поиском) `find.byType(Scrollable)` находит и его.
final Finder pageScroll = find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down);
