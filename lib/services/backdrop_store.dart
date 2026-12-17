import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../core/fs/paths.dart' as p;
import '../domain/backdrop.dart';

/// Фото фона в папке приложения `backdrop/`: само фото и, если выбрано размытие, его готовая
/// размытая копия. Размытие считается один раз при выборе, а не на каждом кадре: размывать
/// весь экран при прокрутке — лишняя работа видеокарте на каждом кадре 120 Гц.
class BackdropStore {
  BackdropStore(this.root);

  /// Папка приложения (на сайте — `/app`, она хранится в браузере).
  final Directory root;

  /// Ширина размытой копии: размытая картинка на весь экран не теряет ничего и при 720 точках.
  static const blurWidth = 720;

  Directory get _folder => Directory(p.join(root.path, 'backdrop'));

  File fileOf(String name) => File(p.join(_folder.path, name));

  /// Кладёт выбранное фото и стирает прежнее со всеми его копиями. Возвращает имя файла.
  Future<String> keep(Uint8List bytes, {required String extension, DateTime? now}) async {
    final stamp = (now ?? DateTime.now()).microsecondsSinceEpoch;
    final name = 'photo-$stamp.${extension.toLowerCase()}';
    await _folder.create(recursive: true);
    await fileOf(name).writeAsBytes(bytes, flush: true);
    await _dropAllBut({name});
    return name;
  }

  /// Файл, который рисуется на экране: само фото или его размытая копия (считается при
  /// первом обращении, прежние копии стираются).
  Future<File> shown(Backdrop backdrop) async {
    final photo = backdrop.photo!;
    final original = fileOf(photo);
    final strength = backdrop.blur.clamp(0, 100);
    if (strength == 0) return original;
    final baked = fileOf('${p.basenameWithoutExtension(photo)}-blur$strength.png');
    if (!await baked.exists()) {
      final png = await _blur(await original.readAsBytes(), backdrop.blurSigma);
      final part = File('${baked.path}.part');
      await part.writeAsBytes(png, flush: true);
      await part.rename(baked.path);
    }
    await _dropAllBut({photo, p.basename(baked.path)});
    return baked;
  }

  /// Размытая копия чужого фото (фон заметки) в `backdrop/cache/`: копия своя у каждого
  /// устройства и в хранилище не идёт. В имени — размер и время фото: сменили фото —
  /// копия считается заново, прежние копии с тем же [key] стираются.
  Future<File> blurredCopy(File original, int strength, {required String key}) async {
    final stat = await original.stat();
    final cache = Directory(p.join(_folder.path, 'cache'));
    final name = '$key-${stat.size}-${stat.modified.millisecondsSinceEpoch}-blur$strength.png';
    final baked = File(p.join(cache.path, name));
    if (!await baked.exists()) {
      await cache.create(recursive: true);
      final png = await _blur(await original.readAsBytes(), strength.clamp(0, 100) / 100 * Backdrop.maxSigma);
      final part = File('${baked.path}.part');
      await part.writeAsBytes(png, flush: true);
      await part.rename(baked.path);
    }
    await dropCopies(key, keep: name);
    return baked;
  }

  /// Стирает размытые копии с этим [key], кроме [keep].
  Future<void> dropCopies(String key, {String? keep}) async {
    final cache = Directory(p.join(_folder.path, 'cache'));
    if (!await cache.exists()) return;
    await for (final entry in cache.list()) {
      final name = p.basename(entry.path);
      if (entry is File && name.startsWith('$key-') && name != keep) await entry.delete();
    }
  }

  /// Фото приложения убрали: стираются оно и его размытие. Копии фонов заметок остаются.
  Future<void> clear() => _dropAllBut(const {});

  Future<void> _dropAllBut(Set<String> keep) async {
    if (!await _folder.exists()) return;
    await for (final entry in _folder.list()) {
      if (entry is File && !keep.contains(p.basename(entry.path))) await entry.delete();
    }
  }

  /// Размытие видеокартой: фото уменьшается до [blurWidth] и рисуется с фильтром размытия.
  /// Края зеркалятся, иначе к краям картинка темнела бы.
  static Future<Uint8List> _blur(Uint8List bytes, double sigma) async {
    // крупное фото уменьшается до [blurWidth], мелкое остаётся своим: растягивать его незачем
    // ширину файл знает до декодирования
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final wide = descriptor.width > blurWidth;
    descriptor.dispose();
    buffer.dispose();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: wide ? blurWidth : null);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final width = image.width;
    final height = image.height;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImage(image, ui.Offset.zero, ui.Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: ui.TileMode.mirror));
    final blurred = await recorder.endRecording().toImage(width, height);
    final png = await blurred.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    blurred.dispose();
    codec.dispose();
    return png!.buffer.asUint8List();
  }
}
