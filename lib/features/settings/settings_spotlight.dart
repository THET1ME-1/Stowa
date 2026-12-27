import 'package:flutter/material.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';

/// Подводит к строке настроек, найденной поиском: докручивает экран до неё и один раз мягко
/// подсвечивает. Строка узнаёт себя по названию ([SettingsSpot] внутри `SettingsRow`,
/// `SettingsSwitchRow` и `SettingsSection`), поэтому экранам ничего делать не нужно.
class SettingsSpotlight extends StatefulWidget {
  const SettingsSpotlight({super.key, required this.target, required this.child});

  /// Название строки или раздела; null — подводить не к чему.
  final String? target;
  final Widget child;

  static String? targetOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_SpotScope>()?.target;

  @override
  State<SettingsSpotlight> createState() => _SettingsSpotlightState();
}

class _SettingsSpotlightState extends State<SettingsSpotlight> {
  var _found = false;
  var _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.target != null) WidgetsBinding.instance.addPostFrameCallback((_) => _hunt(0));
  }

  @override
  void didUpdateWidget(SettingsSpotlight old) {
    super.didUpdateWidget(old);
    if (old.target == widget.target) return;
    _found = _done = false;
    if (widget.target != null) WidgetsBinding.instance.addPostFrameCallback((_) => _hunt(0));
  }

  // список строит только видимое: строки ниже экрана ещё нет, пока до неё не доедешь. Экран
  // в эти кадры только проявляется, поэтому шаги не видны
  void _hunt(int step) {
    if (!mounted || _found || step > 40) return;
    final position = _listUnder(context)?.position;
    if (position == null || !position.hasContentDimensions) return;
    if (step > 0) {
      if (position.pixels >= position.maxScrollExtent) return;
      position.jumpTo((position.pixels + position.viewportDimension * 0.7).clamp(0, position.maxScrollExtent));
    }
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _hunt(step + 1))
      ..scheduleFrame();
  }

  ScrollableState? _listUnder(BuildContext context) {
    ScrollableState? found;
    void visit(Element element) {
      if (found != null) return;
      if (element is StatefulElement && element.state is ScrollableState) {
        final state = element.state as ScrollableState;
        if (state.axisDirection == AxisDirection.down) {
          found = state;
          return;
        }
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return found;
  }

  @override
  Widget build(BuildContext context) => _SpotScope(target: widget.target, claim: _claim, child: widget.child);

  // подводим один раз: ушедшая за край строка строится заново, когда к ней листают обратно, и
  // без этого снова тянула бы список к себе. Раздел и строка с одним именем строятся вместе —
  // светятся оба
  bool _claim() {
    if (_done) return false;
    _found = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _done = true);
    return true;
  }
}

class _SpotScope extends InheritedWidget {
  const _SpotScope({required this.target, required this.claim, required super.child});

  final String? target;

  /// Строка нашла себя: true — к ней ещё не подводили.
  final bool Function() claim;

  @override
  bool updateShouldNotify(_SpotScope old) => old.target != target;
}

/// Место, к которому может подвести поиск. Не та строка — просто [child].
class SettingsSpot extends StatelessWidget {
  const SettingsSpot({super.key, required this.title, this.radius = BorderRadius.zero, required this.child});

  final String title;

  /// Скругление подсветки; строки группы уже обрезаны самой группой.
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (SettingsSpotlight.targetOf(context) != title) return child;
    return _Glow(radius: radius, child: child);
  }
}

class _Glow extends StatefulWidget {
  const _Glow({required this.radius, required this.child});

  final BorderRadius radius;
  final Widget child;

  @override
  State<_Glow> createState() => _GlowState();
}

class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  late final AnimationController _light = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  // проявился, подержался, растаял
  late final Animation<double> _shine = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeOut)), weight: 25),
    TweenSequenceItem(tween: ConstantTween(1), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 45),
  ]).animate(_light);

  @override
  void initState() {
    super.initState();
    if (context.getInheritedWidgetOfExactType<_SpotScope>()?.claim() != true) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await Scrollable.ensureVisible(context, alignment: 0.3, duration: Motion.long, curve: Motion.emphasized);
      if (mounted) _light.forward().ignore();
    });
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: FadeTransition(
              opacity: _shine,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Tokens.accent.withValues(alpha: 0.16), borderRadius: widget.radius),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
