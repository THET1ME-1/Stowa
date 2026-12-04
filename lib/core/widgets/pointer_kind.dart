import 'package:flutter/rendering.dart';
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
