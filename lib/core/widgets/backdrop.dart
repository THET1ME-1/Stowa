import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/backdrop.dart';
import '../theme/tokens.dart';

/// Что лежит под экраном: фото (или ничего), затемнение и цвет темы. Через него
/// [BackdropFill] рисует тот же кусок фото — полосы и тающие края поверх фото не темнеют.
class BackdropScope extends InheritedWidget {
  const BackdropScope({super.key, required this.image, required this.dim, required this.base, required this.root, required super.child});

  final ui.Image? image;
  final double dim;
  final Color base;
  final GlobalKey root;

  static BackdropScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<BackdropScope>();

  /// Под экраном фото: свой фон экрану рисовать не нужно, он закрыл бы фото.
  static bool photoOf(BuildContext context) => maybeOf(context)?.image != null;

  /// Цвет фона экрана: прозрачный над фото, иначе обычный.
  static Color? scaffoldColor(BuildContext context) => photoOf(context) ? Colors.transparent : null;

  @override
  bool updateShouldNotify(BackdropScope old) => image != old.image || dim != old.dim || base != old.base || root != old.root;
}

/// Рисует фото «по размеру экрана» ([BoxFit.cover] от [screen]) в кусок [area], будто
/// экран — окно, а кусок — его часть: [screenAt] — где на холсте левый верхний угол экрана.
void paintBackdrop(Canvas canvas, Rect area, {required ui.Image image, required Rect screenAt, required double dim, required Color base}) {
  final source = Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
  final fitted = applyBoxFit(BoxFit.cover, source.size, screenAt.size);
  final from = Alignment.center.inscribe(fitted.source, source);
  final to = Alignment.center.inscribe(fitted.destination, screenAt);
  canvas.save();
  canvas.clipRect(area);
  canvas.drawImageRect(image, from, to, Paint()..filterQuality = FilterQuality.medium);
  canvas.drawRect(area, Paint()..color = base.withValues(alpha: dim));
  canvas.restore();
}

/// Файл, который рисуется на экране, и время его правки: фото заметки меняют на месте, и без
/// времени кэш картинок показал бы прежнее.
class BackdropShown {
  const BackdropShown(this.file, this.stamp);

  final File file;
  final int stamp;

  ImageProvider image(int longest) => ResizeImage(_StampedFile(file, stamp), width: longest, height: longest, policy: ResizeImagePolicy.fit);
}

class _StampedFile extends FileImage {
  const _StampedFile(super.file, this.stamp);

  final int stamp;

  @override
  bool operator ==(Object other) => other is _StampedFile && other.file.path == file.path && other.stamp == stamp;

  @override
  int get hashCode => Object.hash(file.path, stamp);
}

Future<BackdropShown> _stamped(File file) async => BackdropShown(file, (await file.lastModified()).microsecondsSinceEpoch);

/// Фото приложения на экране — само фото или его готовое размытие. Пересчитывается только от
/// фото и размытия: затемнение рисуется поверх и файла не меняет.
final backdropFileProvider = FutureProvider<BackdropShown?>((ref) async {
  final (photo, blur) = ref.watch(backdropProvider.select((value) => (value.value?.photo, value.value?.blur ?? 0)));
  if (photo == null) return null;
  return _stamped(await ref.watch(backdropStoreProvider).shown(Backdrop(photo: photo, blur: blur)));
});

/// Фото заметки на экране — её собственное, не приложения.
final noteBackdropFileProvider = FutureProvider.family<BackdropShown?, String>((ref, id) async {
  final look = await ref.watch(noteBackdropProvider(id).future);
  if (look == null) return null;
  return _stamped(await ref.watch(noteBackdropsProvider).shown(id, look));
});

/// Фон экрана: цвет темы, а если выбрано своё фото — фото с затемнением. [note] — экран
/// заметки: под ней её собственный фон; без него — фон приложения (главная, папки).
/// Экраны внутри узнают о фото через [BackdropScope] и не рисуют свой фон.
///
/// Дерево одно и то же с фото и без: иначе экран внутри строился бы заново при смене фото.
class BackdropLayer extends ConsumerStatefulWidget {
  const BackdropLayer({super.key, this.note, required this.child});

  final String? note;
  final Widget child;

  @override
  ConsumerState<BackdropLayer> createState() => _BackdropLayerState();
}

class _BackdropLayerState extends ConsumerState<BackdropLayer> {
  final _root = GlobalKey();
  ImageStream? _stream;
  ImageInfo? _info;
  late final _listener = ImageStreamListener(_loaded, onError: (_, _) => _drop());

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }

  void _loaded(ImageInfo info, bool synchronous) {
    final before = _info;
    // прежний кадр держится до нового: фото не мигает цветом темы при смене размытия
    if (synchronous) {
      _info = info;
    } else {
      setState(() => _info = info);
    }
    before?.dispose();
  }

  void _drop() {
    if (_info == null) return;
    setState(() {
      _info?.dispose();
      _info = null;
    });
  }

  void _watch(ImageProvider? provider) {
    final stream = provider?.resolve(ImageConfiguration.empty);
    if (stream?.key == _stream?.key && stream != null) return;
    _stream?.removeListener(_listener);
    _stream = stream;
    if (stream == null) {
      _info?.dispose();
      _info = null;
      return;
    }
    stream.addListener(_listener);
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    final Backdrop backdrop;
    final BackdropShown? shown;
    if (note == null) {
      backdrop = ref.watch(backdropProvider).value ?? const Backdrop();
      shown = backdrop.photo == null ? null : ref.watch(backdropFileProvider).value;
    } else {
      backdrop = ref.watch(noteBackdropProvider(note)).value ?? const Backdrop();
      shown = backdrop.photo == null ? null : ref.watch(noteBackdropFileProvider(note)).value;
    }
    // фото декодируется не крупнее длинной стороны экрана, с шагом 512: поворот и клавиатура
    // не заставляют декодировать заново
    final media = MediaQuery.of(context);
    final longest = ((media.size.longestSide * media.devicePixelRatio / 512).ceil() * 512).clamp(512, 4096);
    _watch(shown?.image(longest));
    final base = Tokens.background;
    final image = shown == null ? null : _info?.image;
    return BackdropScope(
      image: image,
      dim: backdrop.dimShare,
      base: base,
      root: _root,
      child: ColoredBox(
        color: base,
        child: _BackdropPaint(key: _root, image: image, dim: backdrop.dimShare, base: base, child: widget.child),
      ),
    );
  }
}

class _BackdropPaint extends SingleChildRenderObjectWidget {
  const _BackdropPaint({super.key, required this.image, required this.dim, required this.base, super.child});

  final ui.Image? image;
  final double dim;
  final Color base;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBackdropPaint(image, dim, base);

  @override
  void updateRenderObject(BuildContext context, _RenderBackdropPaint renderObject) => renderObject
    ..image = image
    ..dim = dim
    ..base = base;
}

class _RenderBackdropPaint extends RenderProxyBox {
  _RenderBackdropPaint(this._image, this._dim, this._base);

  ui.Image? _image;
  set image(ui.Image? value) {
    if (value == _image) return;
    _image = value;
    markNeedsPaint();
  }

  double _dim;
  set dim(double value) {
    if (value == _dim) return;
    _dim = value;
    markNeedsPaint();
  }

  Color _base;
  set base(Color value) {
    if (value == _base) return;
    _base = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final image = _image;
    if (image != null) paintBackdrop(context.canvas, offset & size, image: image, screenAt: offset & size, dim: _dim, base: _base);
    super.paint(context, offset);
  }
}

/// Кусок фона под экраном: прилипшая полоса или тающий край. Над фото рисует тот же кусок
/// фото, что лежит под ним, без фото — цвет темы. [mask] — как кусок тает (непрозрачная
/// часть градиента — видимая часть куска).
class BackdropFill extends SingleChildRenderObjectWidget {
  const BackdropFill({super.key, this.mask, super.child});

  final Gradient? mask;

  @override
  RenderObject createRenderObject(BuildContext context) {
    final scope = BackdropScope.maybeOf(context);
    return RenderBackdropFill(scope: scope, color: scope?.base ?? Tokens.background, mask: mask);
  }

  @override
  void updateRenderObject(BuildContext context, RenderBackdropFill renderObject) {
    final scope = BackdropScope.maybeOf(context);
    renderObject
      ..scope = scope
      ..color = scope?.base ?? Tokens.background
      ..mask = mask;
  }
}

class RenderBackdropFill extends RenderProxyBox {
  RenderBackdropFill({BackdropScope? scope, required Color color, Gradient? mask})
    : _scope = scope, // ignore: prefer_initializing_formals
      _color = color, // ignore: prefer_initializing_formals
      _mask = mask; // ignore: prefer_initializing_formals

  BackdropScope? _scope;
  set scope(BackdropScope? value) {
    if (value?.image == _scope?.image && value?.dim == _scope?.dim && value?.base == _scope?.base && value?.root == _scope?.root) {
      _scope = value;
      return;
    }
    _scope = value;
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  Gradient? _mask;
  set mask(Gradient? value) {
    if (value == _mask) return;
    _mask = value;
    markNeedsPaint();
  }

  // где экран под фото относительно этого куска; кусок вне дерева экрана — фото нет
  Rect? _screenAt(Offset offset) {
    final root = _scope?.root.currentContext?.findRenderObject();
    if (root is! RenderBox || !root.attached || !root.hasSize) return null;
    final at = localToGlobal(Offset.zero, ancestor: root);
    return (offset - at) & root.size;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final area = offset & size;
    final canvas = context.canvas;
    final mask = _mask;
    final image = _scope?.image;
    final screenAt = image == null ? null : _screenAt(offset);
    if (image != null && screenAt != null) {
      // фото тает только через слой; слой — лишь у тех, кто выбрал фото, и лишь размером с край
      if (mask != null) canvas.saveLayer(area, Paint());
      paintBackdrop(canvas, area, image: image, screenAt: screenAt, dim: _scope!.dim, base: _scope!.base);
      if (mask != null) {
        canvas.drawRect(area, Paint()
          ..shader = mask.createShader(area)
          ..blendMode = BlendMode.dstIn);
        canvas.restore();
      }
    } else if (mask == null) {
      canvas.drawRect(area, Paint()..color = _color);
    } else {
      // без фото — обычный градиент в цвет фона, как прежде: без слоя
      canvas.drawRect(area, Paint()..shader = _tinted(mask).createShader(area));
    }
    super.paint(context, offset);
  }

  // маска в цвет фона: прозрачность та же, цвет — фон темы
  Gradient _tinted(Gradient mask) => switch (mask) {
    LinearGradient() => LinearGradient(
      begin: mask.begin,
      end: mask.end,
      stops: mask.stops,
      colors: [for (final color in mask.colors) _color.withValues(alpha: color.a)],
    ),
    _ => mask,
  };
}
