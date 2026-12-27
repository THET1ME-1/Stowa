import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../core/widgets/pressable.dart';
import '../../l10n/app_localizations.dart';
import 'settings_spotlight.dart';

/// Цвет значков группы из палитры папок: разделы различаются с первого взгляда.
Color settingsTint(String key) => FolderPalette.colors[key]!;

/// Экран настроек вырастает из нажатой строки (переход темы). Раздел длиннее
/// пяти строк живёт на своём экране.
Route<T> settingsPageRoute<T>(Widget page) => MaterialPageRoute<T>(builder: (context) => DeskMode.of(context) ? _DeskPage(child: page) : page);

/// Экран настроек на мониторе: колонкой не шире 760 точек по центру окна, как текст заметки,
/// а не полями и кнопками во всю ширину вкладки.
class _DeskPage extends StatelessWidget {
  const _DeskPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: child),
      ),
    );
  }
}

/// Лист настроек снизу: поднимается над клавиатурой. На мониторе — окном у верха экрана.
Future<T?> showSettingsSheet<T>(BuildContext context, Widget child) => showStowaSheet<T>(context, builder: (_) => child, maxHeightFactor: null);

// разделы настроек, которым в браузере не с чем работать: пусто с 25.11.2026 — бот Telegram,
// перенос и уведомления работают и на сайте. Новый раздел только для телефона — сюда
const _noBrowserSections = <String>{};

/// Показывать ли раздел настроек [id]. [inBrowser] — заметки лежат в браузере
/// (`storedInBrowserProvider`): там прячется то, что без телефона не работает.
bool settingsSectionShown(String id, {required bool inBrowser}) => !inBrowser || !_noBrowserSections.contains(id);

/// Пояснение под группой строк.
class SettingsHint extends StatelessWidget {
  const SettingsHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Tokens.muted, height: 1.4)),
    );
  }
}

/// Заголовок раздела заглавными.
class SettingsSection extends StatelessWidget {
  const SettingsSection(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 4),
      // поиск по настройкам подводит и к разделу целиком: «Тема», «Фон», «Вложения»
      child: SettingsSpot(
        title: title,
        radius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium!.copyWith(color: Tokens.onSurfaceVariant, fontWeight: FontWeight.w700, letterSpacing: 1.1),
          ),
        ),
      ),
    );
  }
}

/// Каждая строка — свой блок: крайние скруглены крупно, средние слегка, между ними щель.
/// [tint] — цвет круглых значков всей группы, из палитры папок.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.tint, required this.children});

  final Color tint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const outer = Radius.circular(Radii.card);
    const inner = Radius.circular(8);
    return _GroupTint(
      color: tint,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 4),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: index == 0 ? outer : inner, bottom: index == children.length - 1 ? outer : inner),
                child: children[index],
              ),
            ),
        ],
      ),
    );
  }
}

/// Цвет значков группы для её строк.
class _GroupTint extends InheritedWidget {
  const _GroupTint({required this.color, required super.child});

  final Color color;

  static Color of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_GroupTint>()?.color ?? Tokens.onSurface;

  @override
  bool updateShouldNotify(_GroupTint old) => old.color != color;
}

/// Круглый значок строки: цвет группы на его же приглушённой подложке.
class SettingsIconChip extends StatelessWidget {
  const SettingsIconChip(this.icon, {super.key, this.color});

  final String icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? _GroupTint.of(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: FolderPalette.tint(tint, 0.22), shape: BoxShape.circle),
      child: Icon(symbolIcon(icon, filled: true), size: 22, color: FolderPalette.ink(tint)),
    );
  }
}

/// Заголовок строки крупно, значение подписью под ним.
class _RowText extends StatelessWidget {
  const _RowText({required this.title, this.value, this.valueLines = 2});

  final String title;
  final String? value;

  /// Сколько строк у подписи. null — пояснение целиком.
  final int? valueLines;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        if (value != null) ...[
          const SizedBox(height: 2),
          Text(value!, maxLines: valueLines, overflow: valueLines == null ? null : TextOverflow.ellipsis, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant)),
        ],
      ],
    );
  }
}

/// Строка-переход: значок, название, значение подписью, стрелка.
class SettingsRow extends StatelessWidget {
  const SettingsRow({super.key, required this.icon, required this.title, this.value, required this.onTap, this.leading});

  final String icon;
  final String title;
  final String? value;

  /// Своё слева вместо круглого значка [icon], того же размера 44.
  final Widget? leading;

  /// null — строка только показывает значение: без касания и без стрелки.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SettingsSpot(
      title: title,
      child: Material(
        color: Tokens.containerHigh,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                leading ?? SettingsIconChip(icon),
                const SizedBox(width: 16),
                Expanded(child: _RowText(title: title, value: value)),
                const SizedBox(width: 8),
                if (onTap != null) Icon(symbolIcon('chevron_right'), size: 22, color: Tokens.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Строка уже этого (без отступов) показывается без значка.
const _iconRowMin = 280.0;

/// Строка с переключателем: касание по всей строке переключает.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({super.key, required this.icon, required this.title, this.subtitle, required this.value, required this.onChanged});

  final String icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SettingsSpot(
      title: title,
      child: Material(
        color: Tokens.containerHigh,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            // в узком окне (полка «Под рукой») значок отдаёт место тексту: иначе длинное слово
            // заголовка рвалось посередине («полн / оэкранном»)
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  if (constraints.maxWidth >= _iconRowMin) ...[SettingsIconChip(icon), const SizedBox(width: 16)],
                  // под переключателем пояснение, что он делает: обрезанное на полуслове не помогает
                  Expanded(child: _RowText(title: title, value: subtitle, valueLines: null)),
                  const SizedBox(width: 8),
                  Switch(value: value, onChanged: onChanged),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Подпись, число на подложке и ползунок под ними во всю ширину блока. Касание числа —
/// калькулятор: ползунком точное значение не поймать (хозяин 21.11).
class SettingsSliderRow extends StatelessWidget {
  const SettingsSliderRow({super.key, this.valueKey, required this.label, required this.value, required this.slider, required this.onValueTap});

  final Key? valueKey;
  final String label;
  final String value;
  final Widget slider;
  final VoidCallback onValueTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: text.titleMedium)),
            // число на подложке: видно, что его можно нажать
            Tooltip(
              message: L.of(context).numberPadOpen,
              child: Pressable(
                key: valueKey,
                onTap: onValueTap,
                radius: BorderRadius.circular(100),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
                  decoration: BoxDecoration(color: Tokens.containerHighest, borderRadius: BorderRadius.circular(100)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(value, style: text.titleMedium!.copyWith(color: Tokens.onSurface, fontFeatures: const [FontFeature.tabularFigures()])),
                      const SizedBox(width: 6),
                      Icon(symbolIcon('dialpad'), size: 16, color: Tokens.muted),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        slider,
      ],
    );
  }
}

/// Круглая кнопка шапки экрана.
class SettingsRoundButton extends StatelessWidget {
  const SettingsRoundButton({super.key, required this.icon, required this.tooltip, required this.onTap});

  final String icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        pressedScale: 0.9,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: Tokens.containerHigh, shape: BoxShape.circle),
          child: Icon(symbolIcon(icon), color: Tokens.onSurface),
        ),
      ),
    );
  }
}

/// Шапка экрана настроек: «назад» и название.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // во вкладке широкого экрана настройки открыты первыми: возвращаться некуда
        if (Navigator.of(context).canPop()) ...[
          SettingsRoundButton(icon: 'arrow_back', tooltip: MaterialLocalizations.of(context).backButtonTooltip, onTap: () => Navigator.pop(context)),
          const SizedBox(width: 12),
        ],
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 22))),
      ],
    );
  }
}
