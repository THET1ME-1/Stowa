import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Ход сворачивания верха главной, от 0 (свёрнуто) до 1. Все части верха идут одной
/// длительностью и кривой, поэтому складываются вместе, как одно целое.
///
/// [shown] null — настройка ещё читается: часть видна, а прочитанное значение встаёт сразу,
/// без хода, иначе свёрнутый верх складывался бы на глазах при каждом запуске.
class FoldProgress extends StatelessWidget {
  const FoldProgress({super.key, required this.shown, this.unknown = true, required this.builder});

  final bool? shown;

  /// Видна ли часть, пока [shown] null: кнопка «развернуть» ждёт ответа спрятанной.
  final bool unknown;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(shown == null),
      tween: Tween(end: shown ?? unknown ? 1 : 0),
      duration: Motion.medium,
      curve: Motion.emphasized,
      builder: (context, value, _) => builder(context, value.clamp(0, 1)),
    );
  }
}

/// Часть верха: высота (или ширина у [axis] вбок) тает вместе с содержимым. Свёрнутой нет в
/// дереве совсем — её не найдёт ни касание, ни чтение с экрана.
class Folding extends StatelessWidget {
  const Folding({super.key, required this.shown, this.unknown = true, required this.child, this.axis = Axis.vertical});

  final bool? shown;
  final bool unknown;
  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FoldProgress(
      shown: shown,
      unknown: unknown,
      builder: (context, value) {
        if (value == 0) return const SizedBox.shrink();
        return ClipRect(
          clipBehavior: value < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            // верх уходит вверх, под часы: низ части держится у того, что под ней
            alignment: axis == Axis.vertical ? Alignment.bottomCenter : Alignment.centerLeft,
            heightFactor: axis == Axis.vertical ? value : null,
            widthFactor: axis == Axis.vertical ? null : value,
            child: Opacity(opacity: value, child: child),
          ),
        );
      },
    );
  }
}

/// Верх свёрнут, а закреплённых рядом нет: полоска во всю ширину, касание возвращает верх.
class UnfoldBar extends StatelessWidget {
  const UnfoldBar({super.key, required this.onUnfold});

  final VoidCallback onUnfold;

  @override
  Widget build(BuildContext context) {
    final label = L.of(context).homeTopUnfold;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          key: const ValueKey('home-unfold'),
          behavior: HitTestBehavior.opaque,
          onTap: onUnfold,
          // касание ловит вся высота 48, видимая полоска тоньше
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 6, Space.screen, 10),
            child: Container(
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(100)),
              child: Icon(symbolIcon('expand_more'), size: 22, color: Tokens.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
