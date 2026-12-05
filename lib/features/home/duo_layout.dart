import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pressable.dart';

/// iPhone Duo (iOS 27): сложенный (466 × 678) и раскрытый горизонтально (951 × 669) держат
/// время и камеру в полосе 84 точки справа, слева отступа нет. У iPhone в пейзаже отступы с
/// обеих сторон, у iPad и Android такой полосы нет. Apple советует переносить в эту полосу
/// кнопки шапки и нижних панелей — так и сделано: решает размер отступа, а не модель телефона.
const _stripMin = 60.0;

/// Ширина полосы справа или 0, если её нет. Отступы окна, а не текущие: клавиатура их не
/// меняет, и главная от неё не пересобирается.
double sideStripOf(BuildContext context, {required bool apple}) {
  if (!apple) return 0;
  final padding = MediaQuery.viewPaddingOf(context);
  return padding.right >= _stripMin && padding.left < 1 ? padding.right : 0;
}

/// Раскрыт горизонтально: две половины по сгибу — лента слева, заметка справа.
/// Сложенный (466) и раскрытый вертикально (669, полосы нет) — одна колонка.
bool duoPanes(Size size, double strip) => strip > 0 && size.width >= 800;

/// Сверху полосы камера, часы и связь (вырез 84 × 124 у Duo): кнопки ниже.
const _stripTop = 132.0;

/// Полоса справа: сверху место часам, посередине [body], внизу главное действие [accent]
/// под большим пальцем.
class SideStrip extends StatelessWidget {
  const SideStrip({super.key, required this.width, required this.body, this.accent});

  final double width;
  final Widget body;
  final Widget? accent;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return SizedBox(
      width: width,
      child: Padding(
        padding: EdgeInsets.only(top: _stripTop, bottom: bottom + 8),
        child: Column(
          children: [
            Expanded(
              child: Align(alignment: Alignment.topCenter, child: body),
            ),
            if (accent case final accent?) ...[const SizedBox(height: 12), accent],
          ],
        ),
      ),
    );
  }
}

typedef StripAction = ({String icon, String tooltip, VoidCallback? onTap, bool active});

/// Кнопки столбиком одной пилюлей, как группа кнопок шапки, только вдоль полосы. Не влезают —
/// листаются внутри.
class StripButtons extends StatelessWidget {
  const StripButtons({super.key, required this.actions});

  final List<StripAction> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(26)),
      padding: const EdgeInsets.all(4),
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) const SizedBox(height: 4),
              Tooltip(
                message: action.tooltip,
                child: Material(
                  color: action.active ? Tokens.accent : Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('strip-${action.icon}'),
                    onTap: action.onTap,
                    child: SizedBox.square(
                      dimension: 44,
                      child: Icon(symbolIcon(action.icon, filled: action.active), size: 22, color: action.active ? Tokens.onAccent : (action.onTap == null ? Tokens.outline : Tokens.onSurface)),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Главное действие полосы: белый круг и подпись под ним («Дописать», «Готово»). Без подписи —
/// только круг (микрофон строки).
class StripAccent extends StatelessWidget {
  const StripAccent({super.key, required this.icon, required this.tooltip, this.label, required this.onTap});

  final String icon;
  final String tooltip;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Pressable(
      onTap: onTap,
      radius: BorderRadius.circular(28),
      child: Semantics(
        button: true,
        label: tooltip,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: Tokens.accent, shape: BoxShape.circle),
              child: Icon(symbolIcon(icon, filled: icon == 'mic'), size: 26, color: Tokens.onAccent),
            ),
            if (label != null) ...[
              const SizedBox(height: 4),
              SizedBox(
                width: 80,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(fontWeight: FontWeight.w600, color: Tokens.onSurface),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Часть экрана левее полосы: отступ полосы занят ей самой и второй раз не вычитается.
/// Своим виджетом, а не `MediaQuery.removePadding` в сборке экрана: тот подписывал бы весь
/// экран на клавиатуру, и он пересобирался бы на каждом кадре её выезда.
class BesideStrip extends StatelessWidget {
  const BesideStrip({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.removePadding(context: context, removeRight: true, child: child);
}

/// Раскрытый Duo: заметка открывается в правой половине, а не экраном поверх. Его ищут
/// [openItem] и [itemOpener], как рабочее пространство компьютера.
class NotePaneScope extends InheritedWidget {
  const NotePaneScope({super.key, required this.open, required super.child});

  final ValueChanged<String> open;

  static NotePaneScope? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<NotePaneScope>();

  @override
  bool updateShouldNotify(NotePaneScope old) => false;
}

/// Заметка правой половины раскрытого Duo: сменилась — новая проявляется на месте прежней.
/// Не рост из карточки: карточка в другой половине, а половина остаётся на месте.
class NotePanePage extends Page<void> {
  NotePanePage({required String name, required this.builder}) : super(key: ValueKey('pane-$name'));

  final WidgetBuilder builder;

  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder(
    settings: this,
    transitionDuration: Motion.medium,
    reverseTransitionDuration: Motion.short,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Motion.emphasized), child: child),
  );
}
