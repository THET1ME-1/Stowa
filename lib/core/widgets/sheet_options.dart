import 'package:flutter/material.dart';

import '../icons/icon_registry.dart';
import '../theme/tokens.dart';
import 'desk_mode.dart';

export 'desk_mode.dart' show DeskMode, showStowaSheet;

/// Листы снизу со списком — как меню «⋮» заметки: каждая строка свой блок, круглый значок,
/// подпись крупно. Устройство — `docs/specs/2026-11-13-sheet-options-design.md`.

const _outer = Radius.circular(24);
const _inner = Radius.circular(8);

/// Строка листа выбора: значение, подпись и то, что в круге.
class SheetChoice<T> {
  const SheetChoice({required this.value, required this.title, this.icon, this.mark, this.subtitle, this.badges = const [], this.danger = false});

  final T value;
  final String title;

  /// Значок в круге по имени из набора; без значка — [mark].
  final String? icon;

  /// Короткая надпись в круге, если значка по смыслу нет: «Пн», «RU», «150».
  final String? mark;
  final String? subtitle;

  /// Мелкие метки под подписью: «бесплатно», «картинки».
  final List<String> badges;
  final bool danger;
}

/// Лист со строками на выбор: касание отдаёт значение и закрывает лист, смахнули — null.
/// [selected] отмечается галочкой.
Future<T?> showOptionsSheet<T>(BuildContext context, {String? title, required List<SheetChoice<T>> options, T? selected}) {
  return showOptionsSheetWith<T>(
    context,
    (sheet) => SheetOptionsBody(
      title: title,
      children: [
        for (final option in options)
          SheetOption(
            title: option.title,
            icon: option.icon,
            mark: option.mark,
            subtitle: option.subtitle,
            badges: option.badges,
            danger: option.danger,
            selected: selected != null && option.value == selected,
            onTap: () => Navigator.pop(sheet, option.value),
          ),
      ],
    ),
  );
}

/// Тот же лист со своим содержимым: поиск над строками, строки из базы. На мониторе —
/// окном у верха экрана (`showStowaSheet`).
Future<T?> showOptionsSheetWith<T>(BuildContext context, Widget Function(BuildContext sheet) builder) =>
    showStowaSheet<T>(context, builder: builder, backgroundColor: Tokens.container);

/// Заголовок и строки блоками; листается, если не помещается.
class SheetOptionsBody extends StatelessWidget {
  const SheetOptionsBody({super.key, this.title, this.hint, this.top, required this.children});

  final String? title;

  /// Пояснение под заголовком: что даёт выбор.
  final String? hint;

  /// Над строками и не листается с ними: поле поиска.
  final Widget? top;
  final List<SheetOption> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?) Padding(padding: EdgeInsets.fromLTRB(20, 0, 20, hint == null ? 12 : 4), child: SheetTitle(title)),
        if (hint case final hint?)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Text(hint, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Tokens.muted, height: 1.4)),
          ),
        if (top case final top?) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: top),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: SheetOptions(children: children),
          ),
        ),
      ],
    );
  }
}

/// Бледный заголовок листа одной строкой: «Сдать кровь».
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Tokens.muted));
}

/// Строки блоками со щелью 4: у первой скруглён верх, у последней низ.
class SheetOptions extends StatelessWidget {
  const SheetOptions({super.key, required this.children});

  final List<SheetOption> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const SizedBox(height: 4),
          child.withRadius(sheetRowRadius(index, children.length)),
        ],
      ],
    );
  }
}

/// Строка-блок: круглый значок (или надпись), подпись, бледная подпись и метки, галочка у выбранного.
class SheetOption extends StatelessWidget {
  const SheetOption({
    super.key,
    required this.title,
    this.icon,
    this.mark,
    this.leading,
    this.trailing,
    this.subtitle,
    this.badges = const [],
    this.below,
    this.selected = false,
    this.danger = false,
    this.radius = const BorderRadius.all(_inner),
    this.titleSize = 16,
    required this.onTap,
  });

  final String title;

  /// Размер подписи: выбор уровня заголовка показывает каждый своим размером.
  final double titleSize;
  final String? icon;
  final String? mark;

  /// Свой круг вместо значка: значок папки, тега.
  final Widget? leading;

  /// Справа от подписи: пилюля «Скоро», кнопка.
  final Widget? trailing;

  /// Под подписью: то же, что [trailing], когда на узком экране рядом оно рвало бы подпись.
  final Widget? below;
  final String? subtitle;
  final List<String> badges;
  final bool selected;
  final bool danger;
  final BorderRadius radius;
  final VoidCallback? onTap;

  SheetOption withRadius(BorderRadius radius) => SheetOption(
    key: key,
    title: title,
    titleSize: titleSize,
    icon: icon,
    mark: mark,
    leading: leading,
    trailing: trailing,
    subtitle: subtitle,
    badges: badges,
    below: below,
    selected: selected,
    danger: danger,
    radius: radius,
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = danger ? Tokens.error : Tokens.onSurface;
    final circleInk = selected ? Tokens.onAccent : ink;
    final circle = selected ? Tokens.accent : (danger ? Tokens.error.withValues(alpha: 0.14) : Tokens.graphite);
    return Material(
      color: Tokens.containerHigh,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
          child: Row(
            children: [
              leading ??
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
                    child: icon != null
                        ? Icon(symbolIcon(icon!, filled: selected), size: 20, color: circleInk)
                        : Text(mark ?? title.characters.take(1).toString().toUpperCase(), style: text.labelLarge!.copyWith(fontWeight: FontWeight.w700, color: circleInk)),
                  ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: titleSize, fontWeight: FontWeight.w600, color: ink)),
                    if (subtitle case final subtitle?)
                      Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySmall!.copyWith(color: Tokens.muted)),
                    if (badges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final badge in badges)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Tokens.graphite, borderRadius: BorderRadius.circular(100)),
                              child: Text(badge, style: text.labelSmall!.copyWith(color: Tokens.onSurfaceVariant)),
                            ),
                        ],
                      ),
                    ],
                    if (below case final below?) Padding(padding: const EdgeInsets.only(top: 6), child: below),
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: 10),
                trailing,
              ],
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(symbolIcon('check'), key: const ValueKey('sheet-check'), size: 22, color: Tokens.onSurface),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Плитки одной строкой — для пунктов-соседей одного смысла («Создать внутри: папку, холст, базу»).
/// Тот же язык блоков, что у строк, только вбок: щель 4, наружные углы скруглены сильнее.
class SheetTiles extends StatelessWidget {
  const SheetTiles({super.key, required this.children});

  final List<SheetTile> children;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const SizedBox(width: 4),
            Expanded(
              child: child.withRadius(
                BorderRadius.horizontal(left: index == 0 ? _outer : _inner, right: index == children.length - 1 ? _outer : _inner),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Плитка: круглый значок сверху, подпись под ним.
class SheetTile extends StatelessWidget {
  const SheetTile({super.key, required this.title, required this.icon, required this.onTap, this.radius = const BorderRadius.all(_inner)});

  final String title;
  final String icon;
  final VoidCallback onTap;
  final BorderRadius radius;

  SheetTile withRadius(BorderRadius radius) => SheetTile(key: key, title: title, icon: icon, onTap: onTap, radius: radius);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.containerHigh,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Tokens.graphite, shape: BoxShape.circle),
                child: Icon(symbolIcon(icon), size: 22, color: Tokens.onSurface),
              ),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Tokens.onSurface)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Скругление строки [index] из [count] для длинных списков, которые строятся по мере прокрутки.
BorderRadius sheetRowRadius(int index, int count) => BorderRadius.vertical(top: index == 0 ? _outer : _inner, bottom: index == count - 1 ? _outer : _inner);

/// «понедельник» → «Понедельник»: в листах и строках подписи с заглавной.
String capitalized(String text) => text.isEmpty ? text : text.characters.first.toUpperCase() + text.characters.skip(1).toString();
