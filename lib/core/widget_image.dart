import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Виджет картинкой PNG вне экрана: своё дерево отрисовки, на экране ничего не меняется.
/// Нужен там, где виджет должен уйти в файл (формула в PDF). [ratio] — точек картинки на точку
/// экрана, [max] — сколько места виджету дать; картинка — по размеру самого виджета.
Future<({Uint8List png, double width, double height})?> widgetImage(Widget widget, {double ratio = 3, Size max = const Size(1600, 800)}) async {
  final boundary = RenderRepaintBoundary();
  final view = WidgetsBinding.instance.platformDispatcher.implicitView ?? WidgetsBinding.instance.platformDispatcher.views.first;
  final root = RenderView(
    view: view,
    child: RenderPositionedBox(alignment: Alignment.topLeft, child: boundary),
    configuration: ViewConfiguration(logicalConstraints: BoxConstraints.tight(max), devicePixelRatio: ratio),
  );
  final pipeline = PipelineOwner()..rootNode = root;
  root.prepareInitialFrame();
  final build = BuildOwner(focusManager: FocusManager());
  final element = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: MediaQuery(
      data: MediaQueryData(devicePixelRatio: ratio),
      // цвет и кегль по умолчанию: вне приложения их не задаёт тема (формуле без них не нарисоваться)
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(style: const TextStyle(color: Color(0xFF222222), fontSize: 16), child: widget),
      ),
    ),
  ).attachToRenderTree(build);
  build
    ..buildScope(element)
    ..finalizeTree();
  pipeline
    ..flushLayout()
    ..flushCompositingBits()
    ..flushPaint();
  final size = boundary.size;
  if (size.isEmpty) return null;
  final image = await boundary.toImage(pixelRatio: ratio);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) return null;
  return (png: bytes.buffer.asUint8List(), width: size.width, height: size.height);
}
