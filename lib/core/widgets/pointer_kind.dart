import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Мышь подключена: наведение работает. Без мыши (палец на iPad, телефон) то, что на сайте
/// проявляется при наведении, видно всегда, а мелкие кнопки ловят касание полосой в 44 точки.
bool get mouseConnected => _pointerMode.value;

/// Режим указателя: мышь — с первого её события, палец — с первого касания. Уход мыши из окна
/// режим не меняет: Linux снимает указатель, когда курсор выходит за окно, и кнопки прыгали
/// с 36 на 44 точки (ревью 04.12.2026). Начальное значение — подключена ли мышь сейчас.
final ValueNotifier<bool> _pointerMode = () {
  final mode = ValueNotifier<bool>(RendererBinding.instance.mouseTracker.mouseIsConnected);
  GestureBinding.instance.pointerRouter.addGlobalRoute((event) {
    switch (event.kind) {
      case PointerDeviceKind.mouse || PointerDeviceKind.trackpad:
        if (event is! PointerRemovedEvent) mode.value = true;
      case PointerDeviceKind.touch || PointerDeviceKind.stylus || PointerDeviceKind.invertedStylus:
        if (event is PointerDownEvent) mode.value = false;
      case PointerDeviceKind.unknown:
        break;
    }
  });
  // мышь подключили, а событий ещё не было (трекпад к iPad)
  RendererBinding.instance.mouseTracker.addListener(() {
    if (RendererBinding.instance.mouseTracker.mouseIsConnected) mode.value = true;
  });
  return mode;
}();

/// Пересобирает [builder], когда сменился режим указателя: подключили мышь или коснулись пальцем.
class MouseAware extends StatelessWidget {
  const MouseAware({super.key, required this.builder});

  final Widget Function(BuildContext context, bool mouse) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(valueListenable: _pointerMode, builder: (context, mouse, _) => builder(context, mouse));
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
