import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pressable.dart';
import '../../l10n/app_localizations.dart';
import '../composer/line_dock.dart';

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

/// Сверху полосы камера, часы и связь: на симуляторе Duo (iOS 27.2) часы — 87–98 точек,
/// круг Wi‑Fi со свечением — до 142. Кнопки ниже, с зазором.
const _stripTop = 156.0;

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
        // главное действие всегда целиком внизу, кнопкам — что осталось: клавиатура в правке
        // съедает высоту, и тогда кнопки листаются, а не вылезают за край
        child: CustomMultiChildLayout(
          delegate: _StripLayout(),
          children: [
            LayoutId(id: _StripSlot.body, child: body),
            if (accent case final accent?) LayoutId(id: _StripSlot.accent, child: accent),
          ],
        ),
      ),
    );
  }
}

enum _StripSlot { body, accent }

class _StripLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    var room = size.height;
    if (hasChild(_StripSlot.accent)) {
      final accent = layoutChild(_StripSlot.accent, BoxConstraints.loose(size));
      positionChild(_StripSlot.accent, Offset((size.width - accent.width) / 2, size.height - accent.height));
      room = size.height - accent.height - 12;
    }
    final body = layoutChild(_StripSlot.body, BoxConstraints(maxWidth: size.width, maxHeight: room < 0 ? 0 : room));
    positionChild(_StripSlot.body, Offset((size.width - body.width) / 2, 0));
  }

  @override
  bool shouldRelayout(_StripLayout oldDelegate) => false;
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

/// Микрофон строки ввода внизу полосы, вровень со строкой. Пока строка занята (набор,
/// запись, лоток), у неё своя кнопка — этот уходит.
class StripMic extends StatefulWidget {
  const StripMic({super.key, required this.dock});

  final GlobalKey<LineDockState> dock;

  @override
  State<StripMic> createState() => _StripMicState();
}

class _StripMicState extends State<StripMic> {
  @override
  Widget build(BuildContext context) {
    final quiet = widget.dock.currentState?.quiet;
    // строка ещё не построена: её состояние появится кадром позже
    if (quiet == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
    final l = L.of(context);
    final mic = StripAccent(key: const ValueKey('strip-mic'), icon: 'mic', tooltip: l.voiceRecord, onTap: () => widget.dock.currentState?.startVoice());
    if (quiet == null) return mic;
    return ValueListenableBuilder(
      valueListenable: quiet,
      builder: (context, quiet, child) => IgnorePointer(
        ignoring: !quiet,
        child: AnimatedScale(
          scale: quiet ? 1 : 0.6,
          duration: Motion.medium,
          curve: Motion.emphasized,
          child: AnimatedOpacity(opacity: quiet ? 1 : 0, duration: Motion.short, child: child),
        ),
      ),
      child: mic,
    );
  }
}
