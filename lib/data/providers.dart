import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PlatformDispatcher;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show BaseAggregate, DriftSqlType, OrderingTerm;
import 'package:dynamic_color/dynamic_color.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart' show AppLifecycleListener, Brightness, ColorScheme;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/icons/icon_registry.dart';
import '../core/fs/drop_source.dart';
import '../core/fs/web_files.dart' show watchAutofill;
import '../core/platform.dart' show aside, inFlutterTest, isAndroid, isDesktop, isIOS, isWeb;
import '../l10n/app_language.dart';
import 'package:intl/date_symbol_data_local.dart' show initializeDateFormatting;

import '../l10n/app_localizations.dart' show lookupL;
import '../core/format/reminder_format.dart' show eventWhen;
import '../domain/article_text.dart';
import '../domain/backdrop.dart';
import '../domain/backup_nudge.dart';
import '../domain/food_memory.dart' show FoodMemory;
import '../domain/hints.dart';
import '../domain/insight.dart';
import '../domain/known_vaults.dart' show VaultList;
import '../domain/models.dart' show FactKind;
import '../domain/measures.dart' show Measure;
import '../domain/photo_reading.dart' show PhotoReading;
import '../domain/place_groups.dart' show guessHomeAndWork;
import '../services/ai_image.dart';
import '../services/ask_files.dart' show askImage;
import '../services/ai_worker.dart';
import '../services/ask_service.dart';
import '../services/auto_sorter.dart';
import '../services/edge_channel.dart';
import '../services/backdrop_store.dart';
import '../services/note_backdrop.dart';
import '../services/backup_service.dart';
import '../services/background.dart';
import '../services/capture_service.dart';
import '../services/fact_rules.dart';
import '../services/facts/extractors.dart';
import '../services/facts/facts_pipeline.dart';
import '../services/facts/video_extractor.dart';
import '../services/file_opener.dart';
import '../services/facts/web_extractors.dart';
import '../services/file_keeper.dart';
import '../services/link_checker.dart';
import '../services/link_preview_service.dart';
import '../services/media_probe.dart';
import '../services/page_cache.dart';
import '../services/photo_service.dart';
import '../services/place_channel.dart';
import '../services/place_search.dart';
import '../services/place_service.dart';
import '../services/privacy/privacy_service.dart';
import '../services/notice_service.dart';
import '../services/exact_alarms.dart';
import '../services/reminder_service.dart';
import '../services/telegram_service.dart';
import '../services/vault/canvas_attachments.dart';
import '../services/vault/vault_layout.dart' show attachmentsDefaultFor;
import '../services/vault/vault_location.dart';
import '../services/vault/vault_reader.dart';
import '../core/clipboard/clipboard_images.dart';
import '../core/clipboard/keyboard_content.dart';
import '../core/clipboard/paste_menu.dart';
import '../core/clipboard/paste_router.dart';
import '../core/clipboard/paste_source.dart' if (dart.library.js_interop) '../core/clipboard/paste_source_web.dart';
import '../core/fs/import_pick.dart' if (dart.library.js_interop) '../core/fs/import_pick_web.dart';
import '../services/media_probe_pick.dart' if (dart.library.js_interop) '../services/media_probe_pick_web.dart';
import '../services/fetch_relay.dart';
import '../services/billing/billing_api.dart';
import '../services/billing/checkout.dart';
import '../services/billing/copy_warning.dart';
import '../services/billing/in_app_store_billing.dart';
import '../services/billing/lava_checkout.dart';
import '../services/billing/store_channel.dart';
import '../services/billing/store_checkout.dart';
import '../services/billing/subscription.dart';
import '../services/billing/subscription_service.dart';
import '../services/sync/cloud_history.dart';
import '../services/sync/key_lock.dart';
import '../services/sync/share_service.dart';
import '../services/sync/sync_crypto.dart' show VaultKey;
import '../services/sync/sync_service.dart';
import '../services/vault/vault_sync.dart';
import '../services/vault/vault_writer.dart';
import '../services/widget_snapshot.dart';
import 'db/database.dart';
import 'recompute.dart';
import 'repositories/canvas_repository.dart';
import 'repositories/documents_repository.dart';
import 'repositories/folder_suggestions.dart';
import 'repositories/folders_repository.dart';
import 'repositories/food_repository.dart';
import 'repositories/highlights_repository.dart';
import 'repositories/history_repository.dart';
import 'repositories/items_repository.dart';
import 'repositories/measures_repository.dart';
import 'repositories/places_repository.dart';
import 'repositories/return_repository.dart';
import 'repositories/rules_repository.dart';
import 'repositories/smart_folders_repository.dart';
import 'repositories/tags_repository.dart';
import 'repositories/trash_repository.dart';
import 'hints_repository.dart';
import 'settings_repository.dart';

/// База и папка файлов открываются в main и подставляются сюда.
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('база открывается в main'));

/// Открыть базу хранилища по имени. Тесты подменяют базой в памяти.
final vaultDatabaseProvider = Provider<AppDatabase Function(String name)>((ref) => AppDatabase.named);

/// Пересобрать приложение на другом хранилище (`SessionHost`). Без main — ничего не делает.
final reopenSessionProvider = Provider<Future<void> Function(AppDatabase? prepared)>((ref) => (prepared) async {});

/// Корень файлов этого запуска (`VaultLocation.resolve`): хранилище или, до переноса, папка приложения.
final startFilesRootProvider = Provider<Directory>((ref) => throw UnimplementedError('папка файлов задаётся в main'));

/// От этой папки считаются все пути в базе: хранилище, когда оно есть, иначе корень запуска.
/// Перенесли хранилище — корень меняется на ходу.
final filesRootProvider = Provider<Directory>((ref) => ref.watch(vaultRootProvider) ?? ref.watch(startFilesRootProvider));

/// Хранилище недоступно: папку удалили или отозвали разрешение.
final vaultMissingProvider = Provider<bool>((ref) => false);

/// Папка приложения: в ней хранилище «внутри приложения».
final appSupportProvider = Provider<Directory>((ref) => throw UnimplementedError('папка приложения задаётся в main'));

/// Временные файлы приложения: голосовые до сохранения, входящие бота. Всегда во внутренней
/// памяти: в хранилище их увидел бы Obsidian, а Syncthing гонял бы недописанное.
final scratchRootProvider = Provider<Directory>((ref) => ref.watch(appSupportProvider));

/// Разрешение «Доступ ко всем файлам».
final vaultChannelProvider = Provider<VaultChannel>((ref) => const VaultChannel());

/// Домашняя папка компьютера: от неё пути показываются коротко («Documents/Stowa»).
/// На телефоне и в браузере — null.
final homeFolderProvider = Provider<String?>((ref) => isDesktop ? Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'] : null);

/// Где по умолчанию создать хранилище: «Документы». На компьютере их место знает система
/// (`XDG_DOCUMENTS_DIR`), его ставит `main`.
final suggestedVaultFolderProvider = Provider<String>((ref) => VaultLocation.suggestedFolder);

/// Выбор папки системным окном; в тестах — готовая папка.
final vaultPickerProvider = Provider<Future<String?> Function()>((ref) {
  final start = ref.watch(suggestedVaultFolderProvider);
  return () => pickVaultFolder(initial: start);
});

/// Выбор файла закладок `.html` системным окном; в тестах — готовый файл.
final bookmarksPickerProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final picked = await FilePicker.pickFiles(dialogTitle: 'Stowa', type: FileType.custom, allowedExtensions: ['html', 'htm']).catchError((_) => <PlatformFile>[]);
    return picked.firstOrNull?.path;
  },
);

/// Выбор выгрузки для переноса окном браузера; на телефоне не зовётся, в тестах — подмена.
final browserImportPickerProvider = Provider<Future<BrowserImport?> Function({required bool file})>((ref) => chooseBrowserImport);

/// Единственное место хранилища на iPhone; null — место выбирает человек (Android).
final vaultHomeProvider = Provider<Directory?>((ref) => null);

/// Где хранилище и доступно ли оно.
final vaultLocationProvider = Provider(
  (ref) => VaultLocation(
    settings: ref.watch(settingsRepositoryProvider),
    appSupport: ref.watch(appSupportProvider),
    home: ref.watch(vaultHomeProvider),
    channel: ref.watch(vaultChannelProvider),
  ),
);

/// Место хранилища уже выбирали на экране первого запуска.
final vaultAskedProvider = Provider<bool>((ref) => ref.watch(settingsRepositoryProvider).vaultAsked);

/// Хранилища, которые открывали, и база открытого — для «Каталога» в настройках.
final vaultsProvider = StreamProvider<VaultList>((ref) => ref.watch(settingsRepositoryProvider).watchVaults());

/// Что открыть при этом запуске: читается один раз, смена в настройках сработает со следующего.
final startScreenProvider = Provider<StartScreen>((ref) => ref.read(settingsRepositoryProvider).startScreen);

/// Enter на клавиатуре строки отправляет заметку. Строка живёт и в окнах без настроек
/// (тесты, окно «Поделиться» до открытия базы) — там Enter ставит новую строку.
final enterSendsProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchEnterSends();
  } on Object {
    return Stream.value(false);
  }
});

/// Как открывать страницу заметки. Без настроек (окна без базы, тесты) — пустые в правке.
final noteOpenModeProvider = StreamProvider<NoteOpenMode>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchNoteOpenMode();
  } on Object {
    return Stream.value(NoteOpenMode.empty);
  }
});

/// Листание заметок свайпом наоборот. Без настроек (окна без базы) — как по умолчанию: палец
/// справа налево — прошлая заметка.
final noteSwipeReversedProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchNoteSwipeReversed();
  } on Object {
    return Stream.value(false);
  }
});

/// Вид главной. Без настроек (окна без базы) — стикеры, как по умолчанию.
final homeLayoutProvider = StreamProvider<HomeLayout>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchHomeLayout();
  } on Object {
    return Stream.value(HomeLayout.stickers);
  }
});

/// Подписи под заметками в чате. Без настроек (окна без базы) — видны, как по умолчанию.
final chatRepliesProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchChatReplies();
  } on Object {
    return Stream.value(true);
  }
});

/// Верх главной свёрнут до напоминаний и закреплённых.
final homeTopFoldedProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchHomeTopFolded();
  } on Object {
    return Stream.value(false);
  }
});

/// Сообщения после действий. Без настроек (окна без базы) — показываются: там они
/// единственный знак, что заметка легла.
final actionToastsProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchActionToasts();
  } on Object {
    return Stream.value(true);
  }
});

/// Удалённое держится в корзине. Без настроек — держится: стирать без возврата по умолчанию нельзя.
final trashOnProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchTrashOn();
  } on Object {
    return Stream.value(true);
  }
});

/// То же в момент удаления, без подписки: поток, который никто не слушает, Riverpod держит на
/// паузе, и ждать его значения можно вечно.
final trashOnNowProvider = Provider<bool Function()>((ref) {
  try {
    final settings = ref.watch(settingsRepositoryProvider);
    return () => settings.trashOn;
  } on Object {
    return () => true;
  }
});

/// Привязка карточек холста к сетке. Без настроек (окна без базы, тесты без настроек) —
/// выключена: карточка встаёт ровно там, где отпустили.
final canvasSnapProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchCanvasSnap();
  } on Object {
    return Stream.value(false);
  }
});

/// Крестик вкладки слева от названия (монитор); без настроек — справа.
final tabCloseLeftProvider = StreamProvider<bool>((ref) {
  try {
    return ref.watch(settingsRepositoryProvider).watchTabCloseLeft();
  } on Object {
    return Stream.value(false);
  }
});

/// Выбор «При запуске» для экрана настроек.
final startScreenChoiceProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchStartScreen());

/// Оформление, выбранное в настройках.
final appearanceProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchAppearance());

/// Своё фото на фоне главной, папок и заметок.
final backdropProvider = StreamProvider<Backdrop>((ref) => ref.watch(settingsRepositoryProvider).watchBackdrop());

/// Где лежит фото фона: папка приложения (на сайте — хранилище браузера).
final backdropStoreProvider = Provider((ref) => BackdropStore(ref.watch(appSupportProvider)));

/// Свой фон каждой заметки: в хранилище, рядом с обложками.
final noteBackdropsProvider = Provider((ref) => NoteBackdrops(vault: ref.watch(filesRootProvider), cache: ref.watch(backdropStoreProvider)));

/// Фон заметки: фото, затемнение, размытие; своего фона нет — null. После правки фона его
/// перечитывает `ref.invalidate`.
final noteBackdropProvider = FutureProvider.family<Backdrop?, String>((ref, id) => ref.watch(noteBackdropsProvider).read(id));

/// Выбор фото для фона окном системы; в тестах — готовые байты.
final backdropPickerProvider = Provider<Future<({Uint8List bytes, String extension})?> Function()>(
  (ref) => () async {
    final picked = await FilePicker.pickFiles(dialogTitle: 'Stowa', type: FileType.image).catchError((_) => <PlatformFile>[]);
    final file = picked.firstOrNull;
    if (file == null) return null;
    return (bytes: await file.readAsBytes(), extension: file.extension ?? 'jpg');
  },
);

/// Схемы из обоев (Android 12+). Пусто — система цвета не даёт, строки в настройках нет.
final wallpaperProvider = FutureProvider<({ColorScheme light, ColorScheme dark})?>((ref) async {
  try {
    final core = await DynamicColorPlugin.getCorePalette();
    if (core == null) return null;
    return (light: core.toColorScheme(), dark: core.toColorScheme(brightness: Brightness.dark));
  } catch (_) {
    return null;
  }
});

/// Часы: в тестах подменяются, чтобы «завтра» было предсказуемым.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final itemsRepositoryProvider = Provider((ref) {
  final facts = ref.watch(factsPipelineProvider);
  return ItemsRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider))..onEdited = (id) => facts.runItem(id).ignore();
});

/// Показывать ли обложки и описания 18+: решает человек в настройках.
final showAdultProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchShowAdult());

/// Отправлять ли отчёты об ошибках: включено, пока человек не выключит.
final crashReportsProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchCrashReports());

/// Что и когда возвращать уведомлениями.
final returnSettingsProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchReturns());

final returnRepositoryProvider = Provider((ref) => ReturnRepository(ref.watch(databaseProvider)));

/// Карточку «Возвращать сохранённое?» уже показывали.
final returnsAskedProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchReturnsAsked());

/// Предложения папки, на которые человек уже ответил. Тесты подменяют.
final dismissedSuggestionsProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchDismissedSuggestions());

/// Запомнить ответ на предложение папки. Тесты подменяют.
final dismissSuggestionProvider = Provider<Future<void> Function(String key)>((ref) => (key) => ref.read(settingsRepositoryProvider).dismissSuggestion(key));

final folderSuggestionsProvider = Provider((ref) => FolderSuggestions(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));

/// Карточка «12 ссылок с habr.com без папки — сделать папку?»: самая большая группа,
/// пересчитывается при правках заметок и ответах человека.
final folderSuggestionProvider = StreamProvider<FolderSuggestion?>((ref) {
  final dismissed = ref.watch(dismissedSuggestionsProvider).value;
  if (dismissed == null) return const Stream.empty();
  final db = ref.watch(databaseProvider);
  final suggestions = ref.watch(folderSuggestionsProvider);
  return db
      .customSelect(
        'SELECT (SELECT count(*) FROM items WHERE folder_id IS NULL AND deleted_at IS NULL) AS loose,'
        "(SELECT count(*) FROM facts WHERE kind = 'screenshot') AS shots, (SELECT max(updated_at) FROM items) AS edited",
        readsFrom: {db.items, db.facts},
      )
      .watch()
      .asyncMap((_) => suggestions.find(dismissed: dismissed));
});

/// Очередь «посмотреть потом», «в этот день», неделя и покупки — живые: экраны и пилюли главной.
final watchLaterProvider = StreamProvider.autoDispose((ref) {
  final returns = ref.watch(returnRepositoryProvider);
  final clock = ref.watch(clockProvider);
  return returns.watch(() => returns.watchLater(clock()), clock: clock);
});
final onThisDayProvider = StreamProvider.autoDispose((ref) {
  final returns = ref.watch(returnRepositoryProvider);
  final clock = ref.watch(clockProvider);
  return returns.watch(() => returns.onThisDay(clock()), clock: clock);
});
final weekReturnProvider = StreamProvider.autoDispose((ref) {
  final returns = ref.watch(returnRepositoryProvider);
  final clock = ref.watch(clockProvider);
  return returns.watch(() => returns.week(clock()), clock: clock);
});
final shoppingProvider = StreamProvider.autoDispose((ref) {
  final returns = ref.watch(returnRepositoryProvider);
  return returns.watch(returns.shopping);
});

/// Карточки этих заметок по порядку.
final cardsProvider = StreamProvider.autoDispose.family<List<ItemCard>, String>((ref, joinedIds) {
  final ids = joinedIds.isEmpty ? const <String>[] : joinedIds.split('\x1f');
  return ref.watch(itemsRepositoryProvider).watchCards(ids);
});

/// Вещи, страницы которых сказали о себе «18+».
final adultItemsProvider = StreamProvider<Set<String>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.facts)..where((t) => t.kind.equals(FactKind.adult.name))).watch().map((rows) => {for (final row in rows) row.itemId});
});

/// Факты одной вещи по порядку: для страницы вещи.
final itemFactsProvider = StreamProvider.autoDispose.family<List<Fact>, String>((ref, itemId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.facts)
        ..where((t) => t.itemId.equals(itemId))
        ..orderBy([(t) => OrderingTerm.asc(t.extractor), (t) => OrderingTerm.asc(t.position)]))
      .watch();
});

/// Длина и кадры своего ролика: в тестах подменяется.
final mediaProbeProvider = Provider<MediaProbe>((ref) => platformMediaProbe());

/// Конвейер извлекателей: деньги, контакты, текст документов, EXIF, автор и сайт ссылки.
/// Один на окно и зависит только от неизменного, как хранитель файлов.
final factsPipelineProvider = Provider((ref) {
  final fetch = ref.watch(linkFetchProvider);
  final rules = FactRules(ref.watch(databaseProvider), clock: ref.watch(clockProvider));
  return FactsPipeline(
    ref.watch(databaseProvider),
    filesRoot: ref.watch(filesRootProvider),
    clock: ref.watch(clockProvider),
    online: () async => ref.read(onlineProvider).value ?? true,
    // «рецепт → в „Рецепты“»: правила по фактам — когда факты появились
    onFacts: (id) => rules.apply(id).ignore(),
    extractors: [
      ...defaultExtractors(),
      // кадры своего ролика достаёт система через канал окна: в фоновом движке правила нет
      VideoExtractor(probe: ref.watch(mediaProbeProvider)),
      PageExtractor(),
      ArticleExtractor(),
      // выключены картинки статей — правила нет вовсе: ни прогонов, ни ошибок в очереди
      if (ref.watch(articleImagesProvider).value ?? false) ArticleImagesExtractor(fetch: ref.watch(linkFetchWithProvider), onWifi: onWifi),
      PageFetchExtractor(fetch: fetch),
      SubtitlesExtractor(fetch: fetch, post: ref.watch(linkPostProvider), languages: () => subtitleLanguages(ref.read(languageProvider).value?.code)),
    ],
  );
});
final foldersRepositoryProvider = Provider((ref) => FoldersRepository(ref.watch(databaseProvider)));

/// Скачивать ли картинки статей по Wi-Fi.
final articleImagesProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchArticleImages());

/// Как спросить адрес, жив ли он: в тестах — без сети.
final linkCheckProvider = Provider<LinkCheck>((ref) => isWeb ? relayLinkReply : httpLinkReply);
final linkCheckerProvider = Provider((ref) => LinkChecker(ref.watch(databaseProvider), clock: ref.watch(clockProvider), check: ref.watch(linkCheckProvider)));

/// Битые ссылки, которые ещё не решены: «Настройки → Битые ссылки».
final deadLinksProvider = StreamProvider.autoDispose((ref) => ref.watch(itemsRepositoryProvider).watchDeadLinks());

final highlightsRepositoryProvider = Provider((ref) => HighlightsRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));

/// Цитаты статьи по порядку в тексте.
final highlightsProvider = StreamProvider.autoDispose.family<List<Highlight>, String>((ref, itemId) => ref.watch(highlightsRepositoryProvider).watch(itemId));

final historyRepositoryProvider = Provider((ref) => HistoryRepository(ref.watch(databaseProvider), ref.watch(itemsRepositoryProvider)));

/// Снимки заметки, новый первым: «История» в меню заметки.
final noteVersionsProvider = StreamProvider.autoDispose.family<List<NoteVersion>, String>((ref, itemId) => ref.watch(historyRepositoryProvider).watch(itemId));

/// Статья из копии страницы для читалки. Разбор — в отдельном потоке: длинная статья не подвешивает экран.
final articleLoaderProvider = Provider<Future<Article?> Function(String itemId, String url)>((ref) {
  final root = ref.watch(filesRootProvider);
  return (itemId, url) async {
    final html = await readPage(root, itemId);
    final page = Uri.tryParse(url);
    if (html == null || page == null) return null;
    return aside(() => extractArticle(html, page));
  };
});
final tagsRepositoryProvider = Provider((ref) => TagsRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));

/// Кэш приложения: туда кладут файлы выбор файлов, камера и «Поделиться». Задаётся в main.
final cacheRootProvider = Provider<Directory?>((ref) => null);

/// Попросить систему доделать копирование файлов в фоне. Тесты подменяют.
final fileWorkProvider = Provider<Future<void> Function()>((ref) => () => scheduleFileWork().catchError((_) {}));

/// Хранитель файлов — один на окно и зависит только от неизменного. Сервис сохранения
/// пересоздаётся вместе с ИИ и местом; заведи он своего хранителя, старый копировал бы
/// дальше, а лента слушала бы новый, молчащий.
final fileKeeperProvider = Provider((ref) {
  final filesRoot = ref.watch(filesRootProvider);
  final facts = ref.watch(factsPipelineProvider);
  return FileKeeper(
    ref.watch(databaseProvider),
    filesRoot: filesRoot,
    movable: ownTemporaryFolders(ref.watch(scratchRootProvider), ref.watch(cacheRootProvider)),
    clock: ref.watch(clockProvider),
    onLeftover: ref.watch(fileWorkProvider),
  )..onKept = (id) => facts.runItem(id).ignore();
});

final captureServiceProvider = Provider((ref) {
  final sorter = ref.watch(autoSorterProvider);
  final drain = ref.watch(aiDrainProvider);
  final stamp = ref.watch(placeStampProvider);
  final facts = ref.watch(factsPipelineProvider);
  return CaptureService(
    ref.watch(databaseProvider),
    tags: ref.watch(tagsRepositoryProvider),
    filesRoot: ref.watch(filesRootProvider),
    clock: ref.watch(clockProvider),
    files: ref.watch(fileKeeperProvider),
    titleByShot: ref.watch(titleByShotProvider),
    workEnd: ref.watch(workEndProvider),
    remindLeads: ref.watch(remindLeadsProvider),
    aiFirst: ref.watch(aiFirstProvider),
  )
    // теги соседей и разбор ИИ идут после сохранения: строка не ждёт ни того, ни другого
    ..afterCapture = (id) {
      // угадыватель папок не успел к сохранению (большое хранилище режется на слова впервые) —
      // заметка легла без папки: раскладываем, как только он готов. Теги соседей — следом
      sorter.sortInbox(onlyId: id).then((_) => sorter.tagItem(id)).ignore();
      drain().ignore();
      // деньги, телефоны и ссылки из текста — сразу; из файлов — когда они лягут
      facts.runItem(id).ignore();
    }
    // перенос пачками: теги соседей одним индексом, факты одним проходом по всем, кому нужно
    ..afterBatch = (ids) {
      sorter.tagItems(ids).ignore();
      drain().ignore();
      facts.sweep().ignore();
    }
    ..stampPlace = (id) => stamp(id).ignore();
});

/// Подпись «Фото от …» по дню съёмки: читается в момент сохранения, смена в настройках
/// действует сразу. Тесты подменяют: настоящих настроек там нет.
final titleByShotProvider = Provider<bool Function()>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  return () => settings.titleDate == TitleDate.shot;
});

/// Конец рабочего дня для «после работы»: строка и сохранение читают его в момент разбора.
/// Тесты подменяют: настоящих настроек там нет.
/// ИИ в приоритете: сохранение читает выбор при каждой заметке, тесты подменяют.
final aiFirstProvider = Provider<bool Function()>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  return () => settings.ai.checkGuesses;
});

final workEndProvider = Provider<int Function()>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  return () => settings.workEnd;
});

/// За сколько напоминать о событии с часом, если в тексте не сказано: строка, заметка и
/// сохранение читают выбор в момент разбора.
final remindLeadsProvider = Provider<List<int> Function()>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  return () => settings.remindLeads;
});

/// То же для экрана настроек.
final remindLeadsChoiceProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchRemindLeads());

/// Конец рабочего дня для экрана настроек.
final workEndChoiceProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchWorkEnd());

/// Выбор дня подписи для экрана настроек.
final titleDateProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchTitleDate());

/// Поставить вещи место. Тесты подменяют пустышкой: GPS там нет.
final placeStampProvider = Provider<Future<void> Function(String itemId)>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  final service = PlaceService(
    ref.watch(databaseProvider),
    source: DevicePlaceSource(client: ref.watch(aiHttpProvider), language: () => settings.language?.code ?? PlatformDispatcher.instance.locale.languageCode),
    clock: ref.watch(clockProvider),
    enabled: () => settings.placeEnabled,
  );
  return service.stamp;
});

/// Вещи с местом: точки карты.
final placedItemsProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchPlaced());

final smartFoldersRepositoryProvider = Provider((ref) => SmartFoldersRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));

/// Умные папки по порядку: пилюли на главной после обычных.
final smartFoldersProvider = StreamProvider((ref) => ref.watch(smartFoldersRepositoryProvider).watchAll());

/// Найденное по запросу умной папки на сегодня; пересчитывается, когда меняются заметки.
final smartResultsProvider = StreamProvider.family<SearchFound, String>(
  (ref, query) => ref.watch(itemsRepositoryProvider).watchSearch(query, ref.watch(clockProvider)),
);

/// Деньги в заметках папки и вложенных по валютам: строка «Всего …» на экране папки.
final folderTotalProvider = StreamProvider.family<List<(double, String)>, String>((ref, folderId) => ref.watch(itemsRepositoryProvider).watchFolderTotal(folderId));

/// Где человек сейчас: кнопка «где я» на карте. Тесты подменяют.
final whereAmIProvider = Provider<Future<(double, double)?> Function()>(
  (ref) => () async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(accuracy: LocationAccuracy.high, forceLocationManager: true, timeLimit: const Duration(seconds: 15)),
      );
      return (position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  },
);

/// Отмеченные места: дом, работа, магазины.
final placesRepositoryProvider = Provider((ref) => PlacesRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));
final placesProvider = StreamProvider((ref) => ref.watch(placesRepositoryProvider).watchAll());

/// Android: место «всегда», имя Wi-Fi, тревоги по месту. Тесты подменяют.
final placeChannelProvider = Provider<PlaceChannel>((ref) => const MethodPlaceChannel());

/// Где телефон сейчас, с названием: «Я сейчас дома», «Я в магазине», «Напомнить здесь».
/// Точка отмечается надолго, поэтому свежая (до 30 с) и точная. Тесты подменяют.
final currentPlaceProvider = Provider<Future<PlaceFix?> Function()>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  final source = DevicePlaceSource(
    client: ref.watch(aiHttpProvider),
    language: () => settings.language?.code ?? PlatformDispatcher.instance.locale.languageCode,
    maxAge: const Duration(seconds: 30),
    accuracy: LocationAccuracy.high,
  );
  return source.current;
});

/// Поиск адреса и названия точки на экране места. Тесты подменяют.
final placeLookupProvider = Provider<PlaceLookup>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);
  return OnlinePlaceLookup(client: ref.watch(aiHttpProvider), language: () => settings.language?.code ?? PlatformDispatcher.instance.locale.languageCode);
});

/// Тронули заметки, теги или места — тревоги по месту, может быть, пора переставить.
final placeChangesProvider = StreamProvider((ref) {
  final db = ref.watch(databaseProvider);
  return db.changesOf([db.items, db.places, db.itemTags, db.tags]);
});

/// Место «пока открыто» разрешено. Тесты подменяют.
final placeGrantedProvider = FutureProvider.autoDispose<bool>((ref) async {
  try {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse || permission == LocationPermission.always;
  } catch (_) {
    return false;
  }
});

/// Спросить место — по действию человека (включил «Запоминать, где сохранено»), не при сохранении.
final askPlaceProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    try {
      final permission = await Geolocator.requestPermission();
      return permission == LocationPermission.whileInUse || permission == LocationPermission.always;
    } catch (_) {
      return false;
    }
  },
);

/// Срабатывают ли напоминания по месту на этом устройстве: геозоны есть у телефона. Сайт и
/// компьютер их ставят, а звенят они на телефоне после синхронизации. Тесты подменяют.
final placeAlarmsHereProvider = Provider<bool>((ref) => isAndroid || isIOS);

/// Есть напоминание по месту, а места «всегда» нет: оно молча не сработает. Карточка на главной.
/// Разрешение меняют в системных настройках — главная пересчитывает при возврате в приложение.
/// Где геозон нет (сайт, компьютер), просить нечего.
final placeNeedsAlwaysProvider = StreamProvider.autoDispose<bool>((ref) {
  if (!ref.watch(placeAlarmsHereProvider)) return Stream.value(false);
  final db = ref.watch(databaseProvider);
  final channel = ref.watch(placeChannelProvider);
  final waiting = db.customSelect('SELECT count(*) AS n FROM items WHERE remind_place IS NOT NULL AND deleted_at IS NULL', readsFrom: {db.items}).watchSingle();
  return waiting.asyncMap((row) async => row.read<int>('n') > 0 && !await channel.hasBackground());
});

/// «Похоже, дом — Ботаника»: где сохраняют ночью и в будни днём.
final placeGuessProvider = FutureProvider.autoDispose((ref) async => guessHomeAndWork(await ref.watch(placesRepositoryProvider).savedPoints()));

/// Где телефон для «рядом» в поиске: последнее известное место сразу, без него — свежее.
final searchHereProvider = Provider<Future<(double, double)?> Function()>((ref) {
  final whereAmI = ref.watch(whereAmIProvider);
  return () async {
    try {
      final known = await Geolocator.getLastKnownPosition(forceAndroidLocationManager: true);
      if (known != null) return (known.latitude, known.longitude);
    } catch (_) {
      // нет разрешения или плагина: спросит whereAmI
    }
    return whereAmI();
  };
});

/// Запоминать ли место: переключатель в настройках.
final placeEnabledProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchPlaceEnabled());

/// Файлы, которые не скопировались при сохранении.
final copyFailuresProvider = StreamProvider((ref) => ref.watch(fileKeeperProvider).failures);

/// Сколько скопировано у вещей, чьи файлы ещё ложатся: от 0 до 1.
/// Ход одной вещи для полоски: свой — сразу по событиям, чужой — раз в секунду по
/// недописанному файлу. Живёт, только пока полоска на экране.
final copyFractionProvider = StreamProvider.autoDispose.family<double?, String>((ref, itemId) {
  final files = ref.watch(fileKeeperProvider);
  final controller = StreamController<double?>();
  Future<void> poll() async {
    final fraction = await files.fractionOf(itemId);
    if (!controller.isClosed) controller.add(fraction);
  }

  final own = files.progress.listen((all) {
    final fraction = all[itemId];
    if (fraction != null && !controller.isClosed) controller.add(fraction);
  });
  final timer = Timer.periodic(const Duration(seconds: 1), (_) => poll().ignore());
  poll().ignore();
  ref.onDispose(() {
    own.cancel();
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Новый подписчик сразу получает то, что уже скопировано, а не ждёт следующего процента.
final fileProgressProvider = StreamProvider<Map<String, double>>((ref) async* {
  final files = ref.watch(fileKeeperProvider);
  yield files.current;
  yield* files.progress;
});

/// Знакомство и подсказки. Главное окно ставит хранилище на prefs (`main`); окна «Поделиться»,
/// виджета и полки подсказок не показывают — им достаётся выключенное в памяти.
final hintsRepositoryProvider = Provider<HintsRepository>((ref) => HintsRepository.memory(const HintsState(off: true)));
final hintsProvider = StreamProvider<HintsState>((ref) => ref.watch(hintsRepositoryProvider).watch());

/// Настройки и ключ ИИ. SharedPreferences открываются в main.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => throw UnimplementedError('настройки открываются в main'));
final aiSettingsProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchAi());

/// «Под рукой»: канал к службе окон поверх (на iPhone — пустой). Тесты подменяют.
final edgeChannelProvider = Provider<EdgeChannel>((ref) => platformEdgeChannel());

/// Есть ли окна поверх других приложений: только Android. Тесты включают.
final edgeAvailableProvider = Provider<bool>((ref) => platformEdgeChannel() is MethodEdgeChannel);

/// Включение и правка корешков: настройка и служба вместе.
final edgeControlProvider = Provider((ref) => EdgeControl.over(ref.watch(settingsRepositoryProvider), ref.watch(edgeChannelProvider)));

/// Настройки корешков для экрана: тесты без настоящих настроек подменяют поток.
final edgeSettingsProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchEdge());

/// Пояс устройства для напоминаний от ИИ: main подставляет имя вроде Europe/Chisinau.
final timeZoneProvider = Provider<String>((ref) => DateTime.now().timeZoneName);

/// Сеть до поставщика ИИ. Тесты подставляют поддельного поставщика.
final aiHttpProvider = Provider<http.Client>((ref) => http.Client());

final aiWorkerProvider = Provider(
  (ref) => AiWorker(
    ref.watch(databaseProvider),
    settings: ref.watch(settingsRepositoryProvider),
    http: ref.watch(aiHttpProvider),
    clock: ref.watch(clockProvider),
    timeZone: ref.watch(timeZoneProvider),
    filesRoot: ref.watch(filesRootProvider),
    imageForAi: imageForAi,
    isIcon: hasSymbol,
  ),
);

/// Записи для графиков: «вес 84», «такси 120» из всех заметок, свежие после каждой правки.
final measuresProvider = StreamProvider<List<Measure>>((ref) => MeasuresRepository(ref.watch(databaseProvider)).watch());

/// С чем заметно связан показатель графика; null — ни с чем. Счёт недешёвый, идёт в стороне от
/// кадров и только когда график на экране.
final insightProvider = FutureProvider.autoDispose.family<Insight?, String>((ref, of) async {
  final all = ref.watch(measuresProvider).value;
  if (all == null) return null;
  if (inFlutterTest) return insightOf(of, all);
  return isWeb ? insightInTurns(of, all) : aside(_insightJob(of, all));
});

// замыкание для потока — вне провайдера: иначе оно потянуло бы за собой его окружение
Insight? Function() _insightJob(String of, List<Measure> all) => () => insightOf(of, all);

/// Свои продукты: знакомая еда записывается без ИИ.
final foodMemoryProvider = StreamProvider<FoodMemory>((ref) => FoodRepository(ref.watch(databaseProvider)).watch());

/// Поручения строки «Попросить ИИ».
final askServiceProvider = Provider(
  (ref) => AskService(
    ref.watch(databaseProvider),
    settings: ref.watch(settingsRepositoryProvider),
    http: ref.watch(aiHttpProvider),
    clock: ref.watch(clockProvider),
    timeZone: ref.watch(timeZoneProvider),
    capture: ref.watch(captureServiceProvider),
    items: ref.watch(itemsRepositoryProvider),
    isIcon: hasSymbol,
  ),
);

/// Еда и числа с фото.
final photoServiceProvider = Provider(
  (ref) => PhotoService(
    ref.watch(databaseProvider),
    settings: ref.watch(settingsRepositoryProvider),
    http: ref.watch(aiHttpProvider),
    clock: ref.watch(clockProvider),
    filesRoot: ref.watch(filesRootProvider),
    image: ref.watch(photoImageProvider),
  ),
);

/// Сжатие фото для чтения: в тестах плагина телефона нет, они подставляют своё.
final photoImageProvider = Provider<Future<String?> Function(String path)>((ref) => askImage);

/// Прочитанное с фото заметки; null — ещё не читали.
final photoReadingProvider = StreamProvider.autoDispose.family<PhotoReading?, String>((ref, itemId) => PhotoService.watch(ref.watch(databaseProvider), itemId));

/// Невыполненное поручение закрытой строки: его заберёт следующая.
final askLeftoverProvider = Provider((ref) => AskLeftover());

/// Окно умеет поручения: в боковой панели браузера база только на чтение, там — нет.
final askWindowProvider = Provider<bool>((ref) => true);

/// Режим «Попросить ИИ» есть: ключ, разбор включён, поставщику разрешено, окно умеет.
/// Пауза (ключ не принят, деньги кончились) режим не прячет — поручение скажет причину.
final askAvailableProvider = Provider<bool>((ref) {
  if (!ref.watch(askWindowProvider)) return false;
  final ai = ref.watch(aiSettingsProvider).value;
  return ai != null && ai.hasKey && ai.enabled && ai.consented;
});

/// Разобрать всё, что ждёт ИИ. Тесты подменяют пустышкой: ключа и сети там нет.
final aiDrainProvider = Provider<Future<void> Function()>((ref) => ref.watch(aiWorkerProvider).drain);

/// Прочесть моделью фразы с числами для графиков.
final aiMeasuresProvider = Provider<Future<void> Function()>((ref) => ref.watch(aiWorkerProvider).readMeasures);

/// Вещи, которые ИИ только что положил в папку: плашка «Положил в …».
final aiSortedProvider = StreamProvider((ref) => ref.watch(aiWorkerProvider).sorted);

/// Последние 50 запросов к поставщику с названием вещи: экран журнала в настройках.
final aiLogProvider = StreamProvider((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .customSelect(
        'SELECT ai_log.at, ai_log.error, items.title FROM ai_log LEFT JOIN items ON items.id = ai_log.item_id ORDER BY ai_log.id DESC LIMIT 50',
        readsFrom: {db.aiLog, db.items},
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            (at: db.typeMapping.read(DriftSqlType.dateTime, row.data['at'])!, error: row.readNullable<String>('error'), title: row.readNullable<String>('title')),
        ],
      );
});

/// Разбор идёт прямо сейчас.
final aiBusyProvider = StreamProvider((ref) => ref.watch(aiWorkerProvider).busy);

/// Сколько вещей ждёт ИИ: в настройках рядом с «Разобрать сейчас».
final aiQueueProvider = StreamProvider((ref) {
  final db = ref.watch(databaseProvider);
  final count = db.aiJobs.itemId.count();
  return (db.selectOnly(db.aiJobs)..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
});

/// Появилась сеть: очередь ИИ и превью идут сразу, не дожидаясь фона.
final onlineProvider = StreamProvider<bool>(
  (ref) => Connectivity().onConnectivityChanged.map((kinds) => kinds.any((kind) => kind != ConnectivityResult.none)).distinct(),
);

/// Удалённое: лежит 30 дней, потом стирается вместе с файлами.
final trashRepositoryProvider = Provider((ref) => TrashRepository(ref.watch(databaseProvider), filesRoot: ref.watch(filesRootProvider)));
final trashProvider = StreamProvider((ref) => ref.watch(trashRepositoryProvider).watch());

/// SharedPreferences открываются в main.
final preferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('настройки открываются в main'));

/// Свой бот Telegram: токен в защищённом хранилище, скачанное ждёт копирования в папке бота.
final telegramServiceProvider = Provider(
  (ref) => TelegramService(
    capture: ref.watch(captureServiceProvider),
    prefs: ref.watch(preferencesProvider),
    tokens: const SecureKeyStore('tg_token'),
    http: ref.watch(aiHttpProvider),
    inbox: Directory('${ref.watch(scratchRootProvider).path}/telegram_inbox'),
  ),
);
final telegramStateProvider = StreamProvider((ref) => ref.watch(telegramServiceProvider).watch());

/// Забрать сообщения бота. Тесты подменяют пустышкой.
final telegramPullProvider = Provider<Future<int> Function()>((ref) => ref.watch(telegramServiceProvider).pull);

final backupServiceProvider = Provider(
  (ref) => BackupService(ref.watch(databaseProvider), filesRoot: ref.watch(filesRootProvider), vault: ref.watch(vaultRootProvider) != null, clock: ref.watch(clockProvider)),
);

/// Язык, выбранный в настройках; null — язык устройства.
final languageProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchLanguage());

/// Сеть для превью. В браузере чужие сайты закрыты (CORS) — через сервер Stowa.
/// Тесты подставляют свою, без интернета.
final linkFetchProvider = Provider<Fetch>((ref) => isWeb ? relayFetch : httpFetch);

/// Запрос со своими заголовками: API сайтов Lib. Тесты подставляют свой.
final linkFetchWithProvider = Provider<FetchWith>((ref) => isWeb ? relayFetchWith : httpFetchWith);

/// Запрос с телом: плеер YouTube за дорожками субтитров. Тесты подставляют свой.
final linkPostProvider = Provider<Post>((ref) => isWeb ? relayPost : httpPost);

/// Разбор без ИИ после сохранения: «Без папки» заново и теги соседей.
final autoSorterProvider = Provider((ref) => AutoSorter(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));

final linkPreviewServiceProvider = Provider((ref) {
  final sorter = ref.watch(autoSorterProvider);
  return LinkPreviewService(
    ref.watch(databaseProvider),
    filesRoot: ref.watch(filesRootProvider),
    clock: ref.watch(clockProvider),
    fetch: ref.watch(linkFetchProvider),
    fetchWith: ref.watch(linkFetchWithProvider),
    // у ссылки появились заголовок и описание страницы — по ним уже есть что угадывать
    onPreviewed: (id) async {
      // автор и описание сразу ищутся; рецепт, товар, событие — из только что сохранённой копии страницы,
      // субтитры ролика — пока сеть есть
      await ref.read(factsPipelineProvider).runItem(id, network: true);
      await sorter.sortInbox(onlyId: id);
      await sorter.tagItem(id);
      // ссылку, ждавшую превью, ИИ теперь видит с заголовком страницы
      await ref.read(aiDrainProvider)();
    },
  );
});

/// Сколько раз человек перекладывал вещи сам: после каждого раза «Без папки» разбирается заново.
final manualMovesProvider = StreamProvider((ref) {
  final db = ref.watch(databaseProvider);
  final count = db.corrections.id.count();
  return (db.selectOnly(db.corrections)..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
});

/// Ссылки и ролики без превью: их разбирает фоновая очередь главной.
final pendingPreviewsProvider = StreamProvider((ref) => watchPendingPreviews(ref.watch(databaseProvider)));

/// Корень хранилища файлами; null — хранилище ещё не выбрано, правки копятся в очереди.
final vaultRootProvider = NotifierProvider<VaultRootNotifier, Directory?>(VaultRootNotifier.new);

class VaultRootNotifier extends Notifier<Directory?> {
  VaultRootNotifier([this._start]);

  final Directory? _start;

  @override
  Directory? build() => _start;

  /// Хранилище выбрали или перенесли.
  void change(Directory? root) => state = root;
}

/// Переносит правки из базы в файлы хранилища.
final vaultWriterProvider = Provider((ref) {
  final writer = VaultWriter(
    ref.watch(databaseProvider),
    root: ref.watch(vaultRootProvider),
    clock: ref.watch(clockProvider),
    // «Вложения» на языке приложения, пока в хранилище нет ни Obsidian, ни выбора
    attachmentsDefault: () {
      String? language;
      try {
        language = ref.read(settingsRepositoryProvider).language?.code;
      } on Object {
        // настроек нет (тесты, окно без них) — язык телефона
      }
      return attachmentsDefaultFor(language)();
    },
  );
  ref.onDispose(writer.dispose);
  return writer;
});

/// Замок и скрытые папки. Ключ для отпечатка — в Keystore телефона, код и копия — в хранилище.
final privacyServiceProvider = Provider(
  (ref) => PrivacyService(
    db: ref.watch(databaseProvider),
    vault: ref.watch(vaultRootProvider),
    appData: ref.watch(appSupportProvider),
    flush: ref.watch(vaultWriterProvider).drain,
    fingerprintKey: ref.watch(fingerprintKeyProvider),
  ),
);

/// Где лежит ключ для отпечатка: Keystore телефона, в тестах — память.
final fingerprintKeyProvider = Provider<KeyStore>((ref) => const SecureKeyStore('sealed_key'));

/// Замок, прочитанный в main до первого кадра: запереть приложение сразу, без мелькания.
final startLockProvider = Provider<PrivacyLock?>((ref) => null);

/// Открыто ли скрытое сейчас.
final hiddenOpenProvider = StreamProvider<bool>((ref) async* {
  final privacy = ref.watch(privacyServiceProvider);
  yield privacy.isOpen;
  yield* privacy.changes.map((_) => privacy.isOpen);
});

/// Замок хранилища: код, замок на вход, через сколько закрывать. null — кода нет.
final privacyLockProvider = StreamProvider<PrivacyLock?>((ref) async* {
  final privacy = ref.watch(privacyServiceProvider);
  final out = StreamController<PrivacyLock?>();
  void tell(PrivacyLock? lock) {
    if (!out.isClosed) out.add(lock);
  }

  final own = privacy.changes.listen((_) => tell(privacy.lock));
  // код поставили или сняли в другом окне: у него своя служба замка, общие — база и файл
  final others = privacy.watchLock().listen((_) => privacy.loadLock().then(tell, onError: (_) {}));
  ref.onDispose(() {
    own.cancel();
    others.cancel();
    out.close();
  });
  yield* out.stream;
});

/// Лежит ли в базе открытое скрытое — из какого бы окна его ни открыли. Окна поверх чужих
/// экранов ключей от него не имеют и показывать его не должны.
final hiddenRowsProvider = StreamProvider<bool>((ref) {
  final db = ref.watch(databaseProvider);
  return db.customSelect('SELECT count(*) AS n FROM folders WHERE hidden = 1 AND deleted_at IS NULL', readsFrom: {db.folders}).watchSingle().map((row) => row.read<int>('n') > 0);
});

/// Файл для виджетов iPhone: заметки без скрытых и 18+, под «Кодом на вход» — пусто.
final widgetSyncProvider = Provider((ref) {
  final sync = WidgetSync(
    ref.watch(databaseProvider),
    locked: () => (ref.read(privacyLockProvider).value ?? ref.read(startLockProvider))?.appLock ?? false,
  );
  ref.onDispose(sync.dispose);
  return sync;
});

/// Забирает в базу правки, сделанные в файлах снаружи.
final vaultReaderProvider = Provider((ref) => VaultReader(ref.watch(databaseProvider), root: ref.watch(vaultRootProvider), clock: ref.watch(clockProvider)));

/// Сверка хранилища: сперва чужие правки, потом свои, потом синхронизация через сервер.
final vaultSyncProvider = Provider((ref) {
  final sync = ref.watch(syncServiceProvider);
  final vault = VaultSync(reader: ref.watch(vaultReaderProvider), writer: ref.watch(vaultWriterProvider), remote: sync.run, onProgress: sync.track);
  sync.trigger = vault.run;
  return vault;
});

/// Где телефон держит аккаунт синхронизации: защищённое хранилище, в тестах — память.
final syncAccountStoreProvider = Provider<KeyStore>((ref) => const SecureKeyStore('sync_account'));

/// Клиент сервера синхронизации; в тестах — поддельный.
final syncHttpProvider = Provider<http.Client?>((ref) => null);

/// Синхронизация хранилища через sync.stowa.work.
final syncServiceProvider = Provider((ref) {
  final service = SyncService(
    db: ref.watch(databaseProvider),
    root: ref.watch(vaultRootProvider),
    vaultDb: () {
      try {
        return ref.read(settingsRepositoryProvider).vaultDb;
      } on Object {
        // настроек нет (тесты, окно без них) — первое хранилище
        return 'stowa';
      }
    },
    reader: ref.watch(vaultReaderProvider),
    store: ref.watch(syncAccountStoreProvider),
    client: ref.watch(syncHttpProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// «По ссылке»: служба есть у вошедшего в Stowa Sync этого хранилища — и без подписки,
/// чтобы снять прежние ссылки; создавать и обновлять можно только с подпиской.
final shareAccessProvider = FutureProvider<ShareAccess>((ref) async {
  if (!await ref.watch(syncSignedInProvider.future)) return const ShareAccess.denied(ShareDenied.signedOut);
  final sync = ref.watch(syncServiceProvider);
  final account = await sync.account();
  if (account == null) return const ShareAccess.denied(ShareDenied.signedOut);
  if (!sync.syncsOpenVault(account)) return const ShareAccess.denied(ShareDenied.otherVault);
  final subscription = await ref.watch(subscriptionProvider.future);
  final root = ref.watch(filesRootProvider).path;
  final service = ShareService(
    db: ref.watch(databaseProvider),
    items: ref.watch(itemsRepositoryProvider),
    client: ref.watch(syncHttpProvider) ?? http.Client(),
    token: account.token,
    vaultKey: VaultKey(account.key),
    root: () => root,
  );
  return ShareAccess(service, canCreate: subscription.activeNow);
});

/// Файлы, вставленные из буфера (Ctrl+V). Тесты подменяют своим потоком.
final pastedFilesProvider = Provider<Stream<List<XFile>>>((ref) => pastedFilesStream());

/// Куда идёт вставка из буфера: текст заметки, холст, строка — где работали последним.
final pasteRouterProvider = Provider((ref) {
  final router = PasteRouter();
  final subscription = ref.watch(pastedFilesProvider).listen((files) => router.deliver(files).ignore());
  ref.onDispose(subscription.cancel);
  return router;
});

/// Поля ввода принимают картинку с клавиатуры телефона (Gboard): она идёт туда же, куда
/// вставка из буфера.
final keyboardContentProvider = Provider((ref) => keyboardContent(ref.watch(pasteRouterProvider), cache: ref.watch(cacheRootProvider)));

/// Файлы, положенные на холст-файл: вложения холста в папке вложений, не заметки.
final canvasAttachmentsProvider = Provider((ref) => CanvasAttachments(ref.watch(databaseProvider), root: ref.watch(filesRootProvider)));

/// Картинка в буфере Android. Тесты подменяют. Буфер проверяется заново, когда человек
/// вернулся в приложение: картинку обычно копируют в другом.
final clipboardImagesProvider = Provider((ref) {
  final images = ClipboardImages(cache: ref.watch(cacheRootProvider));
  final listener = AppLifecycleListener(onResume: () => images.refresh().ignore());
  ref.onDispose(listener.dispose);
  return images;
});

/// Меню полей ввода: «Вставить» на Android вставляет и картинку из буфера.
final pasteMenuProvider = Provider((ref) => pasteMenu(ref.watch(clipboardImagesProvider), ref.watch(pasteRouterProvider)));

/// Цена Argon2 для своего пароля шифрования. Тесты ставят лёгкую: цена не то, что они проверяют.
final keyLockCostProvider = Provider<KeyLockCost>((ref) => const KeyLockCost());

/// Касса этой сборки: внешняя, Google Play или App Store. Тесты подменяют.
final storeChannelProvider = Provider<StoreChannel>((ref) => storeChannelFrom(buildStoreChannel));

/// Касса на сервере синхронизации.
final billingApiProvider = Provider((ref) => BillingApi(ref.watch(syncHttpProvider) ?? http.Client()));

/// Где лежит снимок подписки; в тестах — память.
final subscriptionStoreProvider = Provider<KeyStore>((ref) => const SecureKeyStore('subscription'));

/// Подписка аккаунта: снимок с сервера, сохранённый на устройстве.
final subscriptionServiceProvider = Provider((ref) {
  final service = SubscriptionService(sync: ref.watch(syncServiceProvider), store: ref.watch(subscriptionStoreProvider), api: ref.watch(billingApiProvider));
  ref.onDispose(service.dispose);
  return service;
});

/// Подписка для экранов: сохранённый снимок сразу, свежий — как ответит сервер.
final subscriptionProvider = StreamProvider<Subscription>((ref) {
  final service = ref.watch(subscriptionServiceProvider);
  final out = StreamController<Subscription>();
  void send() {
    if (!out.isClosed) out.add(service.state.value);
  }

  service.state.addListener(send);
  service.load().then((_) {
    send();
    // аккаунт читается из защищённого хранилища: прочёлся — служба сама спросит сервер
    return service.sync.account();
  }).ignore();
  ref.onDispose(() {
    service.state.removeListener(send);
    out.close();
  });
  return out.stream.distinct();
});

/// Открыть ссылку во внешнем браузере (страница оплаты, условия). Тесты подменяют.
final urlOpenerProvider = Provider<Future<bool> Function(Uri url)>((ref) => (url) => launchUrl(url, mode: LaunchMode.externalApplication).catchError((_) => false));

/// Страна устройства: по ней валюта внешней кассы. Тесты подменяют.
final deviceCountryProvider = Provider<String?>((ref) => PlatformDispatcher.instance.locale.countryCode);

/// Магазин устройства для сборок Play и App Store; вне магазинов — null. Тесты подменяют.
final storeBillingProvider = Provider<StoreBilling?>((ref) {
  final channel = ref.watch(storeChannelProvider);
  return channel == StoreChannel.direct ? null : InAppStoreBilling(channel);
});

/// Касса этой сборки. Магазинная слушает покупки с запуска: недоделанная покупка прошлого
/// раза проверяется и закрывается, даже если экран покупки не открывали.
final checkoutProvider = Provider<Checkout>((ref) {
  final store = ref.watch(storeBillingProvider);
  final sync = ref.watch(syncServiceProvider);
  if (store == null) {
    return LavaCheckout(api: ref.watch(billingApiProvider), token: sync.token, open: ref.watch(urlOpenerProvider), currency: currencyForCountry(ref.watch(deviceCountryProvider)));
  }
  final checkout = StoreCheckout(store: store, api: ref.watch(billingApiProvider), subscription: ref.watch(subscriptionServiceProvider), channel: ref.watch(storeChannelProvider));
  ref.onDispose(checkout.dispose);
  return checkout;
});

/// Сколько задач ждёт записи в хранилище: изменилось — главная разбирает очередь.
/// Очередь записи хранилища: (задач, сумма версий) — меняется и от новой правки поверх старой.
final vaultQueueProvider = StreamProvider((ref) => ref.watch(databaseProvider).watchVaultQueue());

final recentItemsProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchRecent(limit: ref.watch(feedLimitProvider)));

/// Сколько последних заметок держит лента главной. Обычно 20; карусель дней, дотянутая до
/// самого старого дня, и прокрутка к концу ленты подгружают ещё по 20, до 160 (хозяин
/// 06.12.2026 про карусель: «просто листать, и оно листает ленту»). Вернулись наверх — снова 20.
final feedLimitProvider = NotifierProvider<FeedLimit, int>(FeedLimit.new);

class FeedLimit extends Notifier<int> {
  static const start = 20;
  static const step = 20;
  static const most = 160;

  @override
  int build() => start;

  void more() {
    if (state < most) state = math.min(most, state + step);
  }

  void reset() {
    if (state != start) state = start;
  }
}

/// Закреплённые наверху главной.
final pinnedItemsProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchPinned());

/// Сколько всего живых заметок: подпись под именем приложения на главной.
/// Заметки лежат только в браузере (личная папка сайта). На телефоне и компьютере они в
/// папке человека, и напоминать о копии там незачем. Тесты подменяют.
final storedInBrowserProvider = Provider((ref) => isWeb);

/// Приложение для компьютера (Linux, Windows, macOS): подписи без «телефона», окна вместо
/// касаний. Тесты изображают телефон и подменяют, когда проверяют компьютер.
final onComputerProvider = Provider((ref) => isDesktop);

/// Сборка для iPhone и iPad (одна на оба). iPad узнаётся по размеру окна
/// (`isTablet` в `workspace_shell.dart`). Тесты изображают Android и подменяют.
final onAppleProvider = Provider((ref) => isIOS);

/// Файлы, брошенные на окно iPad (`stowa/drop`). Вне Apple — нет: там бросок ловит
/// `desktop_drop` (сайт, компьютер), а у телефона Android перетаскивания из других
/// приложений на холст нет.
final dropSourceProvider = Provider<DropSource?>((ref) {
  if (!ref.watch(onAppleProvider)) return null;
  final source = DropSource(folder: dropFolderIn(ref.watch(scratchRootProvider)))..start();
  ref.onDispose(source.dispose);
  return source;
});

/// Хранилищ может быть несколько, и между ними переключаются: Android, компьютер и браузер.
/// На iPhone место одно — папка приложения в «Файлах».
final manyVaultsProvider = Provider((ref) => ref.watch(vaultHomeProvider) == null || ref.watch(storedInBrowserProvider));

/// Строка сама заглядывает в буфер, чтобы подсказать скопированную ссылку. В браузере — нет:
/// каждое такое чтение браузер встречает просьбой доступа к буферу (хозяин 09.12: «бесит, каждый
/// заход на сайт»). Там вставляют сами — Ctrl+V или «Вставить ссылку».
final clipboardPeekProvider = Provider<bool>((ref) => !isWeb);

/// Лоток «+» читает галерею телефона сам (плитки последних фото). В браузере и на компьютере
/// галереи нет: там фото выбирают окном выбора файлов. Тесты изображают телефон.
final galleryInTrayProvider = Provider<bool>((ref) => isAndroid || isIOS);

/// Открыть файл программой системы; false — нечем. Тесты подменяют: на компьютере настоящий
/// вызов запустил бы чужую программу.
final fileOpenerProvider = Provider<Future<bool> Function(String path, String mime)>((ref) => openWithSystem);

/// Браузер: где лежат второе и следующие хранилища. Тесты подменяют временной папкой.
final browserVaultsRootProvider = Provider<String>((ref) => browserMoreVaults);

/// Слежка за подстановкой менеджера паролей: подсказка поля («email») и что делать со значением;
/// возвращает, чем перестать следить. В браузере — по полям страницы, вне его — ничего.
typedef AutofillWatch = void Function() Function(String hint, void Function(String value) onFill);

final autofillWatchProvider = Provider<AutofillWatch>((ref) => watchAutofill);

final copyReminderProvider = StreamProvider((ref) => ref.watch(settingsRepositoryProvider).watchCopyReminder());

/// Пора ли напомнить о резервной копии: копии ещё не было, или она устарела.
/// Синхронизируется ли открытое хранилище: вошли в Stowa Sync, и аккаунт возит именно его.
/// Следит за состоянием службы: вход, выход и проходы его меняют. Другое хранилище того же
/// браузера или телефона лежит только здесь — шапка и плашка о копии говорят это честно.
final syncSignedInProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(syncServiceProvider);
  final out = StreamController<bool>();
  void send() {
    final status = service.status.value;
    if (!out.isClosed) out.add(status.email != null && !status.otherVault);
  }

  service.status.addListener(send);
  service.account().then((_) => send(), onError: (Object _) => out.isClosed ? null : out.add(false));
  ref.onDispose(() {
    service.status.removeListener(send);
    out.close();
  });
  return out.stream.distinct();
});

/// История версий в облаке для открытого хранилища; null — не вошли в Stowa Sync этого
/// хранилища. Подписку проверяет сервер. Тесты подменяют поддельным сервером.
final cloudHistoryProvider = FutureProvider<CloudHistory?>((ref) async {
  // вход и выход меняют аккаунт: история пересобирается
  await ref.watch(syncSignedInProvider.future);
  return ref.watch(syncServiceProvider).cloudHistory();
});

/// Почта аккаунта Stowa; null — не вошли. Вход не зависит от подписки и от хранилища.
final accountEmailProvider = StreamProvider<String?>((ref) {
  final service = ref.watch(syncServiceProvider);
  final out = StreamController<String?>();
  void send() {
    if (!out.isClosed) out.add(service.status.value.email);
  }

  service.status.addListener(send);
  service.account().then((_) => send(), onError: (Object _) => out.isClosed ? null : out.add(null));
  ref.onDispose(() {
    service.status.removeListener(send);
    out.close();
  });
  return out.stream.distinct();
});

final copyNudgeProvider = StreamProvider<BackupNudge>((ref) {
  if (!ref.watch(storedInBrowserProvider)) return Stream.value(BackupNudge.none);
  // вошли в Stowa Sync — заметки лежат и на сервере: пугать «только в этом браузере» незачем
  final signedIn = ref.watch(syncSignedInProvider).value;
  if (signedIn == null) return const Stream.empty();
  if (signedIn) return Stream.value(BackupNudge.none);
  final reminder = ref.watch(copyReminderProvider).value;
  if (reminder == null) return const Stream.empty();
  final db = ref.watch(databaseProvider);
  final items = ref.watch(itemsRepositoryProvider);
  final clock = ref.watch(clockProvider);
  return recomputeOn(db.changesOf([db.items]), () async {
    final counts = await items.copyCounts(reminder.lastCopy);
    return backupNudge(now: clock(), notes: counts.notes, editedSince: counts.editedSince, lastCopy: reminder.lastCopy, snoozedUntil: reminder.snoozedUntil);
  });
});

/// База в браузере работает в памяти или в ненадёжном режиме: приватное окно, старый
/// браузер, сайт без нужных заголовков. Режим известен, когда база открылась.
final storageWeakProvider = FutureProvider<bool>((ref) async {
  if (!ref.watch(storedInBrowserProvider)) return false;
  await ref.watch(databaseProvider).customSelect('SELECT 1').get();
  final mode = AppDatabase.webDatabaseMode;
  return mode != null && !mode.startsWith('opfs');
});

final notesCountProvider = StreamProvider((ref) {
  final db = ref.watch(databaseProvider);
  return db.customSelect('SELECT count(*) AS n FROM items WHERE deleted_at IS NULL', readsFrom: {db.items}).watchSingle().map((row) => row.read<int>('n'));
});

/// Ближайшие напоминания с момента подписки. Главная перечитывает их,
/// когда приложение возвращается на экран.
final upcomingProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchUpcoming(ref.watch(clockProvider)()));

/// Все напоминания для «Планов»: и прошедшие, и по месту. Что из них просрочено, решает экран.
final plansProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchPlans());

final foldersProvider = StreamProvider((ref) => ref.watch(foldersRepositoryProvider).watchAll());
final pinnedTagsProvider = StreamProvider((ref) => ref.watch(tagsRepositoryProvider).watchPinned());
final allTagsProvider = StreamProvider((ref) => ref.watch(tagsRepositoryProvider).watchAll());

/// Угадыватель папки по тому, что уже разложено. Пересобирается вместе с базой.
final folderIndexProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchFolderIndex());

final rulesRepositoryProvider = Provider((ref) => RulesRepository(ref.watch(databaseProvider)));
final rulesProvider = StreamProvider((ref) => ref.watch(rulesRepositoryProvider).watchEnabled());

/// Все правила вместе с выключенными: экран правил.
final allRulesProvider = StreamProvider((ref) => ref.watch(rulesRepositoryProvider).watchAll());

/// Вещи, связанные с открытой, с причиной: общие редкие слова или сайт.
final relatedProvider = StreamProvider.family<List<LinkedNote>, String>((ref, id) => ref.watch(itemsRepositoryProvider).watchLinked(id));

/// Связи заметок, поставленные человеком и ИИ: стрелки на холсте папки.
final noteLinksProvider = StreamProvider((ref) => ref.watch(itemsRepositoryProvider).watchLinks());

/// Одна вещь целиком для её страницы, обновляется вместе с базой.
final itemProvider = StreamProvider.family<ItemFull?, String>((ref, id) => ref.watch(itemsRepositoryProvider).watchItem(id));

/// Другая заметка с той же ссылкой или картинкой: строка на странице заметки.
final repeatProvider = StreamProvider.autoDispose.family<RepeatNote?, String>((ref, id) => ref.watch(itemsRepositoryProvider).watchRepeatOf(id));

/// Система уведомлений: настоящая подставляется в main, в тестах — тишина.
final notificationPortProvider = Provider<NotificationPort>((ref) => const SilentNotificationPort());

/// Точные будильники Android: разрешает человек (`SCHEDULE_EXACT_ALARM`), в тестах — поле мира.
final exactAlarmsProvider = Provider<ExactAlarms>((ref) => const PluginExactAlarms());

/// «Напоминания могут опаздывать»: впереди напоминание ко времени, а точные будильники не
/// разрешены. Вернулся из настроек — главная сбрасывает его.
final exactNeededProvider = FutureProvider.autoDispose<bool>((ref) async {
  final reminders = await ref.watch(remindersProvider.future);
  final now = ref.watch(clockProvider)();
  if (!reminders.any((one) => one.at.isAfter(now))) return false;
  return !await ref.watch(exactAlarmsProvider).allowed();
});

/// Касания и кнопки уведомлений, которые выполняет само приложение (браузер). На телефоне
/// кнопки выполняет фоновый процесс, а касание открывает экран из `main`, — здесь пусто.
final notificationTapsProvider = Provider<Stream<NotificationTap>>((ref) => const Stream.empty());
/// Компьютер: когда Stowa была жива в прошлый раз (ставит `main`). Напоминания, чей срок
/// пришёл после этого, показываются при запуске. Телефону и сайту не нужно: там будильники
/// держит система или сервер.
final missedRemindersSinceProvider = Provider<DateTime?>((ref) => null);

final reminderServiceProvider = Provider(
  (ref) => ReminderService(
    ref.watch(notificationPortProvider),
    missedSince: ref.watch(missedRemindersSinceProvider),
    // предупреждение о стирании копии — из сохранённого снимка подписки, в любом окне
    extra: (now) async {
      final subscription = ref.read(subscriptionServiceProvider);
      await subscription.load();
      final language = ref.read(languageProvider).value ?? AppLanguage.resolve(PlatformDispatcher.instance.locales);
      final l = lookupL(language.locale);
      // окно «Поделиться» или полка могут пересчитать будильники раньше, чем Flutter загрузит
      // даты языка: без них предупреждение упало бы и снялось
      await initializeDateFormatting(l.localeName);
      return copyWarning(subscription.state.value, l, now);
    },
  ),
);

/// Заметки, закреплённые в уведомлениях, и служба, которая держит их уведомления.
final noticeServiceProvider = Provider((ref) => NoticeService(ref.watch(notificationPortProvider)));
final noticesProvider = StreamProvider((ref) {
  final language = ref.watch(languageProvider).value ?? AppLanguage.resolve(PlatformDispatcher.instance.locales);
  return ref.watch(itemsRepositoryProvider).watchNotices(hiddenTitle: lookupL(language.locale).noticeHiddenTitle);
});
/// Напоминания для будильников. Скрытые — без текста; закрытого скрытого в базе нет,
/// его время берётся из списка, который служба приватности оставляет при закрытии.
final remindersProvider = StreamProvider((ref) {
  final language = ref.watch(languageProvider).value ?? AppLanguage.resolve(PlatformDispatcher.instance.locales);
  final l = lookupL(language.locale);
  final title = l.hiddenReminder;
  final privacy = ref.watch(privacyServiceProvider);
  final now = ref.watch(clockProvider);
  final items = ref.watch(itemsRepositoryProvider);
  // время события в раннем уведомлении пишется здесь, а «Поделиться» и полка могут прочесть
  // напоминания раньше, чем Flutter загрузит даты языка
  return Stream.fromFuture(initializeDateFormatting(l.localeName))
      .asyncExpand((_) => items.watchReminders(hiddenTitle: title, when: (event, from) => eventWhen(l, event, from)))
      .asyncMap(
        (list) async => [
          ...list,
          for (final one in await privacy.sealedReminders(now()))
            Reminder(id: hiddenReminderPayload(one.itemId), title: title, body: '', at: one.at, slot: one.slot, buttons: one.buttons, until: one.until, turn: one.turn),
        ],
      );
});

final canvasRepositoryProvider = Provider((ref) => CanvasRepository(ref.watch(databaseProvider)));

/// Холсты и базы Obsidian файлами (v19).
final documentsRepositoryProvider = Provider((ref) => DocumentsRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)));

/// Раскладка холста папки.
final canvasSpotsProvider = StreamProvider.family<Map<String, CanvasSpot>, String>((ref, folderId) => ref.watch(canvasRepositoryProvider).watch(folderId));

/// Вещи папки; null — всё, что лежит без папки.
final folderItemsProvider = StreamProvider.family<List<ItemCard>, String?>((ref, folderId) => ref.watch(itemsRepositoryProvider).watchFolder(folderId));
