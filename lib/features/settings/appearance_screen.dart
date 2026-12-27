import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/backdrop.dart';
import '../../core/widgets/color_picker_sheet.dart';
import '../../core/widgets/pressable.dart';
import '../../data/providers.dart';
import '../../data/repositories/folders_repository.dart';
import '../../data/settings_repository.dart' show HomeLayout;
import '../../domain/appearance.dart';
import '../../domain/backdrop.dart';
import '../../l10n/app_localizations.dart';
import '../workspace/workspace_shell.dart' show workspaceWidth;
import 'backdrop_editor.dart';
import 'folder_looks_screen.dart';
import 'settings_blocks.dart';

Route<void> appearanceRoute() => MaterialPageRoute(builder: (_) => const AppearanceScreen());

String themeChoiceLabel(L l, ThemeChoice choice) => switch (choice) {
  ThemeChoice.light => l.themeLight,
  ThemeChoice.dark => l.themeDark,
  ThemeChoice.system => l.themeSystem,
  ThemeChoice.byTime => l.themeByTime,
};

/// Имя цвета: «Графит», одно из восьми или «Свой цвет».
String seedLabel(L l, int? seed) {
  if (seed == null) return l.colorGraphite;
  final names = [l.colorCoral, l.colorAmber, l.colorLime, l.colorMint, l.colorTeal, l.colorBlue, l.colorViolet, l.colorRose];
  final index = kThemeSeeds.indexWhere((color) => color.toARGB32() == seed);
  return index < 0 ? l.colorCustom : names[index];
}

/// «Тёмная · Графит» — подпись строки «Оформление» в настройках.
String appearanceSummary(L l, Appearance appearance) {
  final color = appearance.wallpaper ? l.colorFromWallpaper : seedLabel(l, appearance.seed);
  return '${themeChoiceLabel(l, appearance.choice)} · $color';
}

const _modeIcons = {
  ThemeChoice.light: 'light_mode',
  ThemeChoice.dark: 'dark_mode',
  ThemeChoice.system: 'brightness_auto',
  ThemeChoice.byTime: 'schedule',
};

const _homeLayouts = [(HomeLayout.stickers, 'dashboard'), (HomeLayout.chat, 'forum'), (HomeLayout.timeline, 'view_agenda')];

/// Вид главной: стикеры (по умолчанию), чат с собой, лента по дням.
String homeLayoutLabel(L l, HomeLayout layout) => switch (layout) {
  HomeLayout.stickers => l.homeLayoutStickers,
  HomeLayout.chat => l.homeLayoutChat,
  HomeLayout.timeline => l.homeLayoutTimeline,
};

String _homeLayoutAbout(L l, HomeLayout layout) => switch (layout) {
  HomeLayout.stickers => l.homeLayoutStickersAbout,
  HomeLayout.chat => l.homeLayoutChatAbout,
  HomeLayout.timeline => l.homeLayoutTimelineAbout,
};

/// «Оформление»: режим темы, цвет и насыщенность, обои, чёрный фон, вид главной. Всё
/// применяется сразу, экран перекрашивается вместе с приложением.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final appearance = ref.watch(appearanceProvider).value ?? const Appearance();
    final wallpaperAvailable = ref.watch(wallpaperProvider).value != null;
    final usesWallpaper = appearance.wallpaper && wallpaperAvailable;
    final layout = ref.watch(homeLayoutProvider).value ?? HomeLayout.stickers;
    final folders = inTreeOrder(ref.watch(foldersProvider).value ?? const <FolderCard>[]);
    Future<void> save(Appearance value) {
      HapticFeedback.selectionClick();
      return ref.read(settingsRepositoryProvider).setAppearance(value);
    }

    final hintStyle = text.bodySmall!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4);
    // «20:00» — как в часах уведомлений
    String clock(int minutes) => DateFormat.Hm(l.localeName).format(DateTime(2026, 1, 1, minutes ~/ 60, minutes % 60));
    Future<int?> pickTime(int minutes, String help) async {
      final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60), helpText: help);
      return picked == null ? null : picked.hour * 60 + picked.minute;
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screen, 6, Space.screen, 40),
          children: [
            SettingsHeader(l.appearanceTitle),
            SettingsSection(l.appearanceTheme),
            _Block(
              children: [
                Row(
                  children: [
                    for (final (index, choice) in ThemeChoice.values.indexed) ...[
                      if (index > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _ModeButton(
                          key: ValueKey('mode-${choice.name}'),
                          icon: _modeIcons[choice]!,
                          label: themeChoiceLabel(l, choice),
                          selected: appearance.choice == choice,
                          onTap: () => save(appearance.copyWith(choice: choice)),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(themeChoiceLabel(l, appearance.choice), style: text.titleMedium),
                if (appearance.choice == ThemeChoice.byTime) ...[
                  const SizedBox(height: 2),
                  Text(l.themeByTimeHint(clock(appearance.darkFrom), clock(appearance.lightFrom)), style: hintStyle),
                  const SizedBox(height: 14),
                  // часы тёмной и светлой: касание открывает выбор времени
                  Row(
                    children: [
                      Expanded(
                        child: _TimeChoice(
                          key: const ValueKey('theme-dark-from'),
                          icon: 'dark_mode',
                          label: l.themeDarkFrom,
                          time: clock(appearance.darkFrom),
                          onTap: () async {
                            final minutes = await pickTime(appearance.darkFrom, l.themeDarkFrom);
                            if (minutes != null) await save(appearance.copyWith(darkFrom: minutes));
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TimeChoice(
                          key: const ValueKey('theme-light-from'),
                          icon: 'light_mode',
                          label: l.themeLightFrom,
                          time: clock(appearance.lightFrom),
                          onTap: () async {
                            final minutes = await pickTime(appearance.lightFrom, l.themeLightFrom);
                            if (minutes != null) await save(appearance.copyWith(lightFrom: minutes));
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            if (!usesWallpaper) ...[
              SettingsSection(l.appearanceColor),
              _Block(
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _GraphiteSwatch(key: const ValueKey('seed-graphite'), selected: appearance.seed == null, onTap: () => save(appearance.copyWith(seed: () => null))),
                      for (final (index, seed) in kThemeSeeds.indexed)
                        _SeedSwatch(
                          key: ValueKey('seed-$index'),
                          tooltip: seedLabel(l, seed.toARGB32()),
                          seed: seed,
                          selected: appearance.seed == seed.toARGB32(),
                          onTap: () => save(appearance.copyWith(seed: () => seed.toARGB32())),
                        ),
                      _CustomSwatch(
                        key: const ValueKey('seed-custom'),
                        seed: appearance.seed == null || kThemeSeeds.any((seed) => seed.toARGB32() == appearance.seed) ? null : Color(appearance.seed!),
                        tooltip: l.colorCustom,
                        onTap: () async {
                          final picked = await showColorPickerSheet(context, initial: Color(appearance.seed ?? 0xFF92BFFF), title: l.colorCustom);
                          if (picked != null) await save(appearance.copyWith(seed: () => picked.toARGB32()));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(seedLabel(l, appearance.seed), style: text.titleMedium),
                  if (appearance.seed != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _TextChoice(
                            key: const ValueKey('intensity-vibrant'),
                            label: l.intensityVibrant,
                            selected: appearance.vibrant,
                            onTap: () => save(appearance.copyWith(vibrant: true)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _TextChoice(
                            key: const ValueKey('intensity-faithful'),
                            label: l.intensityFaithful,
                            selected: !appearance.vibrant,
                            onTap: () => save(appearance.copyWith(vibrant: false)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(l.intensityHint, style: hintStyle),
                  ],
                ],
              ),
            ],
            if (wallpaperAvailable || Tokens.palette.isDark) ...[
              const SizedBox(height: 8),
              SettingsGroup(
                tint: settingsTint('rose'),
                children: [
                  if (wallpaperAvailable)
                    SettingsSwitchRow(
                      icon: 'wallpaper',
                      title: l.wallpaperColors,
                      subtitle: l.wallpaperColorsHint,
                      value: appearance.wallpaper,
                      onChanged: (on) => save(appearance.copyWith(wallpaper: on)),
                    ),
                  if (Tokens.palette.isDark)
                    SettingsSwitchRow(
                      icon: 'contrast',
                      title: l.amoledTitle,
                      subtitle: l.amoledHint,
                      value: appearance.amoled,
                      onChanged: (on) => save(appearance.copyWith(amoled: on)),
                    ),
                ],
              ),
            ],
            // вид главной и всё, что к нему относится, — вместе (хозяин 27.12.2026: «почему выбор
            // главной в отдельном пункте, а не во внешнем виде, зачем он тогда»)
            SettingsSection(l.homeLayoutTitle),
            _Block(
              children: [
                Row(
                  children: [
                    for (final (index, one) in _homeLayouts.indexed) ...[
                      if (index > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _ModeButton(
                          key: ValueKey('home-layout-${one.$1.name}'),
                          icon: one.$2,
                          label: homeLayoutLabel(l, one.$1),
                          selected: layout == one.$1,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref.read(settingsRepositoryProvider).setHomeLayout(one.$1).ignore();
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(homeLayoutLabel(l, layout), style: text.titleMedium),
                const SizedBox(height: 2),
                Text(_homeLayoutAbout(l, layout), style: hintStyle),
              ],
            ),
            // подписи «Положила в «Работа»» есть только в чате
            AnimatedSize(
              duration: Motion.medium,
              curve: Motion.emphasized,
              alignment: Alignment.topCenter,
              child: layout != HomeLayout.chat
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SettingsGroup(
                        tint: settingsTint('rose'),
                        children: [
                          SettingsSwitchRow(
                            key: const ValueKey('chat-replies'),
                            icon: 'forum',
                            title: l.chatRepliesTitle,
                            subtitle: l.chatRepliesHint,
                            value: ref.watch(chatRepliesProvider).value ?? true,
                            onChanged: (on) => ref.read(settingsRepositoryProvider).setChatReplies(on),
                          ),
                        ],
                      ),
                    ),
            ),
            // своё фото под главной, папками и заметками
            SettingsSection(l.backdropSection),
            const _BackdropBlock(),
            // название и вид любой папки отсюда, не заходя в неё; «⋮» в папке открывает то же
            if (folders.isNotEmpty) ...[
              SettingsSection(l.foldersTab),
              SettingsGroup(
                tint: settingsTint('rose'),
                children: [
                  SettingsRow(
                    key: const ValueKey('appearance-folders'),
                    icon: 'folder',
                    leading: _FolderColors([for (final folder in folders) folder.color]),
                    title: l.folderEdit,
                    value: l.foldersCount(folders.length),
                    onTap: () => Navigator.of(context).push(settingsPageRoute<void>(const FolderLooksScreen())),
                  ),
                ],
              ),
            ],
            // вкладки есть только у рабочего пространства широкого окна: на телефоне выбирать нечего
            if (MediaQuery.sizeOf(context).width >= workspaceWidth(context, apple: ref.watch(onAppleProvider))) ...[
              SettingsSection(l.tabsSection),
              _Block(
                children: [
                  Text(l.tabCloseTitle, style: text.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _TextChoice(
                          key: const ValueKey('tab-close-left'),
                          label: l.tabCloseLeft,
                          selected: ref.watch(tabCloseLeftProvider).value ?? false,
                          onTap: () => ref.read(settingsRepositoryProvider).setTabCloseLeft(true),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TextChoice(
                          key: const ValueKey('tab-close-right'),
                          label: l.tabCloseRight,
                          selected: !(ref.watch(tabCloseLeftProvider).value ?? false),
                          onTap: () => ref.read(settingsRepositoryProvider).setTabCloseLeft(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l.tabsHint, style: hintStyle),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Цвета первых трёх папок кружками внахлёст, как «+N» на полке главной: видно, о чём строка.
class _FolderColors extends StatelessWidget {
  const _FolderColors(this.colors);

  final List<Color> colors;

  static const _dot = 24.0;
  static const _step = 10.0;

  @override
  Widget build(BuildContext context) {
    final dots = colors.take(3).toList();
    return SizedBox(
      width: 44,
      height: 44,
      child: Center(
        child: SizedBox(
          width: _dot + _step * (dots.length - 1),
          height: _dot,
          child: Stack(
            children: [
              // кружок обведён цветом строки: внахлёст они не сливаются
              for (final (index, color) in dots.indexed)
                Positioned(
                  left: _step * index,
                  child: Container(
                    width: _dot,
                    height: _dot,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Tokens.containerHigh, width: 2)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Фон»: своё фото под главной и папками. У заметок фон свой, его выбирают в самой заметке.
class _BackdropBlock extends ConsumerWidget {
  const _BackdropBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backdrop = ref.watch(backdropProvider).value ?? const Backdrop();
    // настройки читаются в нажатии, не при отрисовке: экран живёт и без них (тесты, окна)
    Future<void> save(Backdrop value) => ref.read(settingsRepositoryProvider).setBackdrop(value);
    Backdrop now() => ref.read(backdropProvider).value ?? backdrop;
    return BackdropEditor(
      backdrop: backdrop,
      shown: backdrop.photo == null ? null : ref.watch(backdropFileProvider).value,
      hint: L.of(context).backdropHint,
      onPicked: (bytes, extension) async {
        final name = await ref.read(backdropStoreProvider).keep(bytes, extension: extension);
        await save(now().copyWith(photo: () => name));
      },
      onRemove: () async {
        await save(now().copyWith(photo: () => null));
        await ref.read(backdropStoreProvider).clear();
      },
      onLook: save,
    );
  }
}

/// Блок раздела: та же ступень и скругление, что у групп настроек.
class _Block extends StatelessWidget {
  const _Block({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.card)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

/// Кнопка режима: значок в пилюле, выбранная залита акцентом.
class _ModeButton extends StatelessWidget {
  const _ModeButton({super.key, required this.icon, required this.label, required this.selected, required this.onTap});

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.short,
            curve: Motion.emphasized,
            height: 52,
            decoration: BoxDecoration(color: selected ? Tokens.accent : Tokens.containerHighest, borderRadius: BorderRadius.circular(selected ? 18 : 100)),
            child: Icon(symbolIcon(icon, filled: selected), size: 24, color: selected ? Tokens.onAccent : Tokens.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// Час смены темы: значок, «Тёмная с» и время крупно. Касание открывает выбор времени.
class _TimeChoice extends StatelessWidget {
  const _TimeChoice({super.key, required this.icon, required this.label, required this.time, required this.onTap});

  final String icon;
  final String label;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label $time',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.fromLTRB(16, 8, 18, 8),
          decoration: BoxDecoration(color: Tokens.containerHighest, borderRadius: BorderRadius.circular(100)),
          child: Row(
            children: [
              Icon(symbolIcon(icon), size: 22, color: Tokens.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: text.labelMedium!.copyWith(color: Tokens.onSurfaceVariant)),
                    Text(time, style: text.titleMedium!.copyWith(color: Tokens.onSurface)),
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

/// Выбор словом: «Сочно» или «Точь-в-точь».
class _TextChoice extends StatelessWidget {
  const _TextChoice({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.short,
          curve: Motion.emphasized,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: selected ? Tokens.accent : Tokens.containerHighest, borderRadius: BorderRadius.circular(selected ? 16 : 100)),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge!.copyWith(color: selected ? Tokens.onAccent : Tokens.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// Круг образца с кольцом и галочкой у выбранного.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.selected, required this.onTap, required this.child, this.tooltip});

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final String? tooltip;

  static const size = 48.0;

  @override
  Widget build(BuildContext context) {
    final swatch = Pressable(
      onTap: onTap,
      pressedScale: 0.9,
      child: AnimatedContainer(
        duration: Motion.short,
        width: size,
        height: size,
        padding: EdgeInsets.all(selected ? 4 : 0),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? Tokens.onSurface : Colors.transparent, width: 2.5)),
        child: ClipOval(child: child),
      ),
    );
    return Semantics(button: true, selected: selected, child: tooltip == null ? swatch : Tooltip(message: tooltip, child: swatch));
  }
}

/// «Графит»: тёмная и светлая половины — серый в обеих темах.
class _GraphiteSwatch extends StatelessWidget {
  const _GraphiteSwatch({super.key, required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Swatch(
      selected: selected,
      onTap: onTap,
      tooltip: L.of(context).colorGraphite,
      child: CustomPaint(painter: _QuadrantPainter([StowaPalette.graphiteLight.containerHighest, StowaPalette.graphiteDark.accent, StowaPalette.graphiteDark.graphite, StowaPalette.graphiteDark.containerHigh])),
    );
  }
}

/// Цвет четырьмя долями схемы от него: светлая и насыщенная, два оттенка.
class _SeedSwatch extends StatelessWidget {
  const _SeedSwatch({super.key, required this.seed, required this.tooltip, required this.selected, required this.onTap});

  final Color seed;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: seed);
    return _Swatch(
      selected: selected,
      onTap: onTap,
      tooltip: tooltip,
      child: CustomPaint(painter: _QuadrantPainter([scheme.primaryContainer, scheme.primary, scheme.tertiaryContainer, scheme.tertiary])),
    );
  }
}

/// «Свой цвет»: пипетка, а когда свой цвет выбран — круг этого цвета.
class _CustomSwatch extends StatelessWidget {
  const _CustomSwatch({super.key, required this.seed, required this.tooltip, required this.onTap});

  final Color? seed;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = seed ?? Tokens.containerHighest;
    return _Swatch(
      selected: seed != null,
      onTap: onTap,
      tooltip: tooltip,
      child: ColoredBox(
        color: fill,
        child: Center(child: Icon(symbolIcon('colorize'), size: 22, color: seed == null ? Tokens.onSurfaceVariant : inkOn(fill))),
      ),
    );
  }
}

class _QuadrantPainter extends CustomPainter {
  _QuadrantPainter(this.colors);

  /// Слева сверху, справа сверху, слева снизу, справа снизу.
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final half = Size(size.width / 2, size.height / 2);
    for (final (index, color) in colors.indexed) {
      final origin = Offset(index.isOdd ? half.width : 0, index >= 2 ? half.height : 0);
      canvas.drawRect(origin & half, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_QuadrantPainter old) => !listEquals(old.colors, colors);
}
