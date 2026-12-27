import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pressable.dart';
import '../../data/providers.dart';
import '../../data/settings_repository.dart' show HomeLayout;
import '../../domain/settings_search.dart';
import '../../domain/settings_words.dart';
import '../../l10n/app_localizations.dart';
import '../account/account_screen.dart';
import '../account/sign_in_screen.dart';
import '../links/dead_links_screen.dart';
import '../places/places_screen.dart';
import '../privacy/privacy_flows.dart' show BiometricKind, biometricIcon, biometricKindProvider, biometricLabel;
import '../privacy/privacy_settings.dart' show fingerprintSensorProvider;
import '../subscription/paywall_screen.dart';
import '../tags/tags_screen.dart';
import '../workspace/workspace_shell.dart' show workspaceWidth;
import 'ai_log_screen.dart';
import 'appearance_screen.dart';
import 'edge_screen.dart';
import 'feedback_screen.dart';
import 'folder_looks_screen.dart';
import 'import_screen.dart';
import 'returns_screen.dart';
import 'settings_blocks.dart';
import 'settings_screen.dart' show AiScreen;
import 'settings_spotlight.dart';
import 'storage_screen.dart';
import 'sync_devices_screen.dart';
import 'sync_log_screen.dart';
import 'sync_screen.dart';
import 'trash_screen.dart';

/// Настройка в указателе поиска: как называется, где лежит и как к ней попасть.
class SettingEntry {
  const SettingEntry({required this.id, required this.icon, required this.title, this.hint = '', required this.section, required this.path, this.page, this.target});

  /// Ключ слов в `settingWords`.
  final String id;
  final String icon;
  final String title;
  final String hint;

  /// Раздел: вкладка настроек широкого экрана с таким id открывает его первым.
  final String section;

  /// «Оформление · Чат с собой» — где это в настройках.
  final String path;

  /// Экран, на котором настройка стоит; null — главный экран настроек.
  final Widget Function()? page;

  /// Строка, к которой подвести на экране; null — открыть экран, он и есть настройка.
  final String? target;
}

/// Все настройки, которые сейчас есть на экранах: условия показа те же, что у самих строк.
/// Новая строка настроек — новая запись здесь и слова к ней в `settings_words.dart`; забытую
/// ловит `settings_index_test.dart`.
List<SettingEntry> settingsIndex(BuildContext context, WidgetRef ref) {
  final l = L.of(context);
  final inBrowser = ref.watch(storedInBrowserProvider);
  final wide = MediaQuery.sizeOf(context).width >= workspaceWidth(context, apple: ref.watch(onAppleProvider));
  final account = ref.watch(accountEmailProvider).value != null;
  final synced = ref.watch(syncSignedInProvider).value ?? false;
  final locked = ref.watch(privacyLockProvider).value != null;
  final appearance = ref.watch(appearanceProvider).value;
  final wallpaper = ref.watch(wallpaperProvider).value != null;

  final all = <SettingEntry>[];
  // строки одного экрана: общий раздел, экран и путь
  void on(String section, String path, Widget Function()? page, List<({String id, String icon, String title, String hint})> rows) {
    for (final row in rows) {
      all.add(SettingEntry(id: row.id, icon: row.icon, title: row.title, hint: row.hint, section: section, path: path, page: page, target: row.title));
    }
  }

  // экран целиком
  void screen(String id, String icon, String title, String section, String path, Widget Function() page, {String hint = ''}) =>
      all.add(SettingEntry(id: id, icon: icon, title: title, hint: hint, section: section, path: path, page: page));

  ({String id, String icon, String title, String hint}) row(String id, String icon, String title, [String hint = '']) => (id: id, icon: icon, title: title, hint: hint);

  final main = l.settingsTitle;
  screen('account', 'account_circle', account ? l.accountTitle : l.accountSignIn, 'account', main, account ? () => const AccountScreen() : () => const SignInScreen(), hint: l.accountTitle);
  screen('subscription', 'cloud_sync', l.subBuy, 'account', main, () => const PaywallScreen(), hint: l.subBuyHint);

  screen('storage', 'folder', l.vaultSection, 'vault', main, () => const StorageScreen());
  on('vault', l.vaultSection, () => const StorageScreen(), [
    if (ref.watch(manyVaultsProvider)) row('vault-add', 'add', l.vaultAdd),
    row('attachments', 'perm_media', l.attachmentsSection, l.attachmentsHint),
    row('backup', 'backup', l.backupSave, l.backupSaveHint),
    row('markdown', 'file_export', l.markdownExport),
    row('restore', 'settings_backup_restore', l.backupRestore),
    row('rebuild', 'manage_search', l.vaultRebuild),
  ]);

  screen('sync', 'cloud_sync', l.syncTitle, 'sync', l.vaultSection, () => const SyncScreen(), hint: l.syncOfferHint);
  if (synced) {
    screen('sync-devices', 'devices', l.syncDevices, 'sync', l.syncTitle, () => const SyncDevicesScreen());
    screen('sync-log', 'history', l.syncLogTitle, 'sync', l.syncTitle, () => const SyncLogScreen());
    on('sync', l.syncTitle, () => const SyncScreen(), [row('share-links', 'link', l.shareLinks), row('sync-password', 'key', l.syncOwnPassword)]);
  }

  on('look', l.appearanceTitle, () => const AppearanceScreen(), [
    row('theme', 'dark_mode', l.appearanceTheme, '${l.themeDark} ${l.themeLight} ${l.themeSystem} ${l.themeByTime}'),
    if (!((appearance?.wallpaper ?? false) && wallpaper)) row('color', 'palette', l.appearanceColor, l.colorCustom),
    if (wallpaper) row('wallpaper-colors', 'wallpaper', l.wallpaperColors, l.wallpaperColorsHint),
    if (Tokens.palette.isDark) row('amoled', 'contrast', l.amoledTitle, l.amoledHint),
    row('backdrop', 'image', l.backdropSection, l.backdropHint),
    row('home-layout', 'dashboard', l.homeLayoutTitle, '${l.homeLayoutStickers} ${l.homeLayoutChat} ${l.homeLayoutTimeline}'),
    if (ref.watch(homeLayoutProvider).value == HomeLayout.chat) row('chat-replies', 'forum', l.chatRepliesTitle, l.chatRepliesHint),
    if (wide) row('tabs', 'tab', l.tabsSection, '${l.tabCloseTitle} ${l.tabsHint}'),
  ]);
  if ((ref.watch(foldersProvider).value ?? const []).isNotEmpty) {
    screen('folder-look', 'folder', l.folderEdit, 'look', l.appearanceTitle, () => const FolderLooksScreen(), hint: l.foldersTab);
  }

  screen('ai', 'auto_awesome', l.settingsAi, 'ai', main, () => const AiScreen());
  on('ai', l.settingsAi, () => const AiScreen(), [
    row('ai-key', 'key', l.aiKey),
    row('ai-provider', 'dns', l.aiProvider),
    row('ai-model', 'category', l.aiSortModel),
    row('ai-first', 'auto_awesome', l.aiFirst, l.aiFirstHint),
    row('ai-speech', 'graphic_eq', l.aiSpeechModel),
  ]);
  screen('ai-log', 'receipt_long', l.aiLog, 'ai', l.settingsAi, () => const AiLogScreen());

  screen('returns', 'replay', l.settingsReturns, 'returns', main, () => const ReturnsScreen(), hint: l.returnSettingsHint);
  on('returns', l.settingsReturns, () => const ReturnsScreen(), [
    row('leads', 'notifications_active', l.leadSetting, l.leadSettingHint),
    row('watch-later', 'smart_display', l.returnWatchTitle),
    row('on-this-day', 'history', l.returnOnThisDay),
    row('week', 'calendar_view_week', l.returnWeekSetting),
    row('shopping', 'shopping_basket', l.returnShoppingSetting),
    row('evening', 'schedule', l.returnEveningRow),
    row('work-end', 'work_history', l.workEndRow),
    row('quiet', 'bedtime', l.returnQuietRow),
    row('week-day', 'event_repeat', l.returnWeekDayRow),
    row('action-toasts', 'chat_info', l.actionToastsTitle, l.actionToastsHint),
  ]);
  screen('places', 'location_on', l.placesTitle, 'returns', l.settingsReturns, () => const PlacesScreen());

  on('outside', l.settingsOutside, null, [row('telegram', 'send', l.tgTitle)]);
  if (ref.watch(edgeAvailableProvider)) {
    screen('edge', 'view_sidebar', l.edgeTitle, 'outside', l.settingsOutside, () => const EdgeScreen(), hint: '${l.edgeSwitch} ${l.edgeSwitchHint}');
    on('outside', l.edgeTitle, () => const EdgeScreen(), [
      row('edge-look', 'tune', l.edgeLook, '${l.edgeAlpha} ${l.edgeHideVideo}'),
      row('edge-gestures', 'swipe', l.edgeGestures, '${l.edgeGestureSwipe} ${l.edgeGestureHold} ${l.edgeGestureDouble}'),
    ]);
  }

  screen('tags', 'sell', l.tagsTab, 'order', l.settingsTooltip, () => const TagsScreen());
  screen('rules', 'rule', l.rulesTab, 'order', l.settingsTooltip, () => const TagsScreen(rules: true));

  screen('trash', 'delete', l.trashTitle, 'data', l.settingsData, () => const TrashScreen(), hint: l.trashHint);
  on('data', l.settingsData, null, [
    row('trash-keep', 'auto_delete', l.trashKeepTitle, l.trashKeepHint),
    row('place-stamp', 'location_on', l.placeSetting, inBrowser ? l.placeSettingHintBrowser : l.placeSettingHint),
    row('adult', 'explicit', l.adultSetting, l.adultSettingHint),
    row('crash', 'bug_report', l.crashSetting),
    row('article-images', 'image', l.articleImages, l.articleImagesAbout),
  ]);
  screen('dead-links', 'link_off', l.deadLinksTitle, 'data', l.settingsData, () => const DeadLinksScreen());
  final kind = ref.watch(biometricKindProvider).value ?? BiometricKind.fingerprint;
  on('data', l.privacySection, null, [
    if (!locked)
      row('app-lock', 'password', l.codeCreateRow, '${l.appLockRow} ${l.privacyHint}')
    else ...[
      row('app-lock', 'lock', l.appLockRow, l.privacyHint),
      if (ref.watch(fingerprintSensorProvider).value ?? false) row('biometrics', biometricIcon(kind), biometricLabel(l, kind)),
      row('close-after', 'timer', l.closeAfterRow),
      row('hidden', 'lock_open', (ref.watch(hiddenOpenProvider).value ?? false) ? l.hiddenCloseRow : l.hiddenOpenRow),
      row('code-change', 'password', l.codeChangeRow),
    ],
  ]);

  screen('import', 'move_down', l.settingsImport, 'import', l.settingsCatalog, () => const ImportScreen(), hint: l.importSummary);
  on('import', l.settingsImport, () => const ImportScreen(), [
    row('import-telegram', 'send', l.importTelegram),
    row('import-keep', 'sticky_note_2', l.importKeep),
    row('import-bookmarks', 'bookmarks', l.importBookmarks),
    row('import-obsidian', 'description', l.importObsidian),
    row('import-mymind', 'psychology', l.importMymind),
  ]);

  on('notes', l.settingsNotes, null, [
    row('start', 'start', l.startOpen, l.startHint),
    row('note-open', 'edit_note', l.noteOpenTitle, l.noteOpenHint),
    row('note-swipe', 'swipe', l.noteSwipeTitle),
    row('enter', 'keyboard_return', l.enterKeyTitle, l.enterHint),
    row('title-date', 'calendar_month', l.titleDateSetting, l.titleDateHint),
  ]);
  // сочетания клавиш — раздел только широкого экрана, своей строки на телефоне у них нет
  if (wide) all.add(SettingEntry(id: 'keys', icon: 'keyboard', title: l.wsKeys, section: 'keys', path: main));
  on('language', l.settingsLook, null, [row('language', 'translate', l.settingsLanguage)]);

  screen('feedback', 'flag', l.feedbackRow, 'help', l.settingsHelp, () => const FeedbackScreen(), hint: l.feedbackRowHint);
  on('help', l.settingsHelp, null, [
    row('support', 'mail', l.supportRow),
    row('apps', 'devices', l.appsTitle, l.appsRowHint),
    row('privacy-policy', 'policy', l.settingsPrivacyPolicy),
    row('hints', 'tips_and_updates', l.hintsToggle),
    row('hints-restart', 'replay', l.hintsRestart),
  ]);
  return [
    for (final one in all)
      if (settingsSectionShown(one.section, inBrowser: inBrowser)) one,
  ];
}

/// Подходящие настройки, лучшие первыми.
List<SettingEntry> searchSettings(String query, List<SettingEntry> index) => [
  for (final at in findSettings(query, [
    for (final one in index) SettingDoc(title: one.title, words: settingWords[one.id] ?? '', hint: one.hint, section: one.path),
  ]))
    index[at],
];

/// Экран найденной настройки: докручен до строки, и она подсвечена.
Route<void> settingRoute(SettingEntry entry) => settingsPageRoute(SettingsSpotlight(target: entry.target, child: entry.page!()));

/// Поле «Поиск по настройкам».
class SettingsSearchField extends StatelessWidget {
  const SettingsSearchField({super.key, required this.controller, required this.onChanged, this.narrow = false});

  /// Узкая колонка разделов на мониторе: «Поиск по настройкам» в неё не влезает.
  final bool narrow;

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: Tokens.containerHigh,
      borderRadius: BorderRadius.circular(100),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          const SizedBox(width: 18),
          Icon(symbolIcon('search'), size: 22, color: Tokens.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              key: const ValueKey('settings-search'),
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: text.bodyLarge,
              decoration: InputDecoration(
                hintText: narrow ? MaterialLocalizations.of(context).searchFieldLabel : l.settingsSearch,
                hintStyle: text.bodyLarge!.copyWith(color: Tokens.muted),
                hintMaxLines: 1,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => AnimatedOpacity(
              opacity: value.text.isEmpty ? 0 : 1,
              duration: Motion.short,
              child: IgnorePointer(
                ignoring: value.text.isEmpty,
                child: Tooltip(
                  message: MaterialLocalizations.of(context).clearButtonTooltip,
                  child: Pressable(
                    key: const ValueKey('settings-search-clear'),
                    pressedScale: 0.9,
                    onTap: () {
                      controller.clear();
                      onChanged('');
                    },
                    child: SizedBox.square(dimension: 48, child: Icon(symbolIcon('close'), size: 20, color: Tokens.onSurfaceVariant)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// Найденное: те же строки, что в настройках, под названием — где настройка лежит.
class SettingsFound extends ConsumerWidget {
  const SettingsFound({super.key, required this.query, required this.onOpen});

  final String query;
  final ValueChanged<SettingEntry> onOpen;

  /// Дальше первого десятка — случайные совпадения.
  static const _shown = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final found = searchSettings(query, settingsIndex(context, ref)).take(_shown).toList();
    if (found.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: Tokens.containerHigh, shape: BoxShape.circle),
              child: Icon(symbolIcon('search_off'), size: 32, color: Tokens.muted),
            ),
            const SizedBox(height: 16),
            Text(l.settingsSearchEmpty, textAlign: TextAlign.center, style: text.titleMedium!.copyWith(color: Tokens.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(l.settingsSearchEmptyHint, textAlign: TextAlign.center, style: text.bodyMedium!.copyWith(color: Tokens.muted)),
          ],
        ),
      );
    }
    return SettingsGroup(
      tint: settingsTint('sky'),
      children: [
        for (final entry in found)
          SettingsRow(key: ValueKey('found-${entry.id}'), icon: entry.icon, title: entry.title, value: entry.path, onTap: () => onOpen(entry)),
      ],
    );
  }
}
