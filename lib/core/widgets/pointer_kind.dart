import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Мышь подключена: наведение работает. Без мыши (палец на iPad, телефон) то, что на сайте
/// проявляется при наведении, видно всегда, а мелкие кнопки ловят касание полосой в 44 точки.
bool get mouseConnected => RendererBinding.instance.mouseTracker.mouseIsConnected;

/// Пересобирает [builder], когда мышь подключили или отключили (трекпад к iPad).
class MouseAware extends StatelessWidget {
  const MouseAware({super.key, required this.builder});

  final Widget Function(BuildContext context, bool mouse) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: RendererBinding.instance.mouseTracker,
    builder: (context, _) => builder(context, mouseConnected),
  );
}

/// Наименьшая цель касания пальцем (Apple HIG, Material): 44 точки.
const touchTarget = 44.0;

/// К iPad подключена клавиатура: на ней уже нажимали настоящую клавишу. Спросить систему
/// напрямую Flutter не даёт, а экранная клавиатура событий клавиш не шлёт. Пока нет —
/// подсказки сочетаний («⌘K») на iPad не показываются: пальцу они ни к чему.
final ValueNotifier<bool> hardwareKeyboardSeen = () {
  final seen = ValueNotifier<bool>(false);
  bool watch(KeyEvent event) {
    if (event is KeyDownEvent && !seen.value) seen.value = true;
    return false;
  }

  HardwareKeyboard.instance.addHandler(watch);
  return seen;
}();

/// Подсказка сочетания клавиш: на компьютере и сайте — всегда, на iPad — когда есть клавиатура.
class KeyHintVisible extends StatelessWidget {
  const KeyHintVisible({super.key, required this.apple, required this.child});

  final bool apple;
  final Widget child;

  @override
  Widget build(BuildContext context) => !apple
      ? child
      : ValueListenableBuilder<bool>(valueListenable: hardwareKeyboardSeen, builder: (context, seen, child) => seen ? child! : const SizedBox.shrink(), child: child);
}
