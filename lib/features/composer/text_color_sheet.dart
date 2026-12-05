import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/text_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/color_picker_sheet.dart';
import '../../core/widgets/sheet_options.dart';
import '../../l10n/app_localizations.dart';

/// Свои цвета с круга оттенков, последние пять: `#RRGGBB`.
const _recentKey = 'text_recent_colors';

/// Ответ «Без цвета»: снять цвет или маркер. null — окно закрыли.
const colorNone = Color(0x00000000);

/// Цвет текста ([background] ложь) или маркера: двенадцать цветов палитры кругами, где буква
/// или маркер нарисованы так, как они встанут в заметку на этой теме, «Без цвета», круг
/// оттенков и свои последние. Касание сразу выбирает.
Future<Color?> pickTextColor(BuildContext context, {required bool background, Color? current}) {
  final l = L.of(context);
  return showOptionsSheetWith<Color>(
    context,
    (sheet) => SheetOptionsBody(
      title: background ? l.mdHighlight : l.mdTextColor,
      top: _ColorGrid(sheet: sheet, background: background, current: current),
      children: const [],
    ),
  );
}

class _ColorGrid extends StatefulWidget {
  const _ColorGrid({required this.sheet, required this.background, required this.current});

  final BuildContext sheet;
  final bool background;
  final Color? current;

  @override
  State<_ColorGrid> createState() => _ColorGridState();
}

class _ColorGridState extends State<_ColorGrid> {
  List<Color> _recent = const [];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = [for (final key in prefs.getStringList(_recentKey) ?? const <String>[]) ?FolderPalette.custom(key)];
      if (mounted) setState(() => _recent = saved);
    }).catchError((_) {});
  }

  void _done(Color color) => Navigator.pop(widget.sheet, color);

  Future<void> _wheel(L l) async {
    final picked = await showColorPickerSheet(context, initial: widget.current ?? textPalette.first, title: widget.background ? l.mdHighlight : l.mdTextColor);
    if (picked == null || !mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = FolderPalette.keyOf(picked);
      await prefs.setStringList(_recentKey, [key, ...?prefs.getStringList(_recentKey)?.where((one) => one != key)].take(5).toList());
    } on Object {
      // окна без настроек: последние не помнятся
    }
    _done(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final custom = [for (final color in _recent) if (!textPalette.contains(color)) color];
    Widget swatch(Color color, {Key? key}) => _Swatch(key: key, color: color, background: widget.background, chosen: widget.current == color, onTap: () => _done(color));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // двенадцать цветов в два ряда по шесть
        for (final row in [textPalette.take(6), textPalette.skip(6)]) ...[
          Row(
            children: [
              for (final (index, color) in row.indexed) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: AspectRatio(aspectRatio: 1, child: swatch(color, key: ValueKey('text-color-${FolderPalette.keyOf(color)}')))),
              ],
            ],
          ),
          const SizedBox(height: 10),
        ],
        // «без цвета», круг оттенков и свои последние
        Row(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _Round(
                  key: const ValueKey('text-color-none'),
                  tooltip: widget.background ? l.highlightNone : l.colorNone,
                  onTap: () => _done(colorNone),
                  child: Icon(symbolIcon(widget.background ? 'format_color_reset' : 'format_clear'), size: 22, color: Tokens.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _Round(
                  key: const ValueKey('text-color-wheel'),
                  tooltip: l.colorCustom,
                  onTap: () => _wheel(l),
                  wheel: true,
                  child: Icon(symbolIcon('add'), size: 18, color: Tokens.onSurface),
                ),
              ),
            ),
            for (var index = 0; index < 4; index++) ...[
              const SizedBox(width: 10),
              Expanded(child: index < custom.length ? AspectRatio(aspectRatio: 1, child: swatch(custom[index])) : const SizedBox()),
            ],
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text(l.colorHint, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Tokens.muted)),
        ),
      ],
    );
  }
}

/// Круг цвета: буква «А» этим цветом на фоне карточки — или на подложке маркера, как встанет в заметку.
class _Swatch extends StatelessWidget {
  const _Swatch({super.key, required this.color, required this.background, required this.chosen, required this.onTap});

  final Color color;
  final bool background;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final surface = Tokens.containerHigh;
    final fill = background ? markFill(color, surface, Tokens.onSurface) : surface;
    final letter = background ? Tokens.onSurface : textInk(color, surface);
    return Semantics(
      button: true,
      selected: chosen,
      label: FolderPalette.keyOf(color),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.short,
          curve: Motion.emphasized,
          padding: EdgeInsets.all(chosen ? 3 : 0),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: chosen ? Tokens.onSurface : Colors.transparent, width: 2)),
          child: DecoratedBox(
            // кольцо самого цвета: видно, какой он, даже когда буква подстроена под тему
            decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: Border.all(color: color, width: 3)),
            child: Center(child: Text('А', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: letter))),
          ),
        ),
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({super.key, required this.tooltip, required this.onTap, required this.child, this.wheel = false});

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool wheel;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: wheel ? null : Tokens.containerHigh,
              // оттенки той же светлоты, что палитра: круг не кричит рядом с ней
              gradient: wheel ? SweepGradient(colors: [...textPalette, textPalette.first]) : null,
            ),
            child: Center(
              child: wheel
                  ? FractionallySizedBox(
                      widthFactor: 0.5,
                      heightFactor: 0.5,
                      child: DecoratedBox(decoration: BoxDecoration(color: Tokens.background, shape: BoxShape.circle), child: child),
                    )
                  : child,
            ),
          ),
        ),
      ),
    );
  }
}
