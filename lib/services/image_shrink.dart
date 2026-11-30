import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;

import '../core/platform.dart';

/// Уменьшить и пережать картинку так, чтобы обе стороны остались не меньше [minWidth] и
/// [minHeight] (пропорции те же, больше исходника не растёт), — как `FlutterImageCompress`.
/// На телефоне и в браузере жмёт система, за доли секунды. На компьютере этого плагина нет:
/// там картинку разбирает и жмёт `package:image` в отдельном потоке. Не вышло — null.
Future<Uint8List?> shrinkImage(Uint8List bytes, {required int minWidth, required int minHeight, required int quality, bool png = false}) async {
  if (isDesktop) return aside(() => shrinkInDart(bytes, minWidth: minWidth, minHeight: minHeight, quality: quality, png: png));
  return FlutterImageCompress.compressWithList(bytes, minWidth: minWidth, minHeight: minHeight, quality: quality, format: png ? CompressFormat.png : CompressFormat.jpeg);
}

/// То же для файла: на телефоне плагин читает его сам, без копии в памяти Dart.
Future<Uint8List?> shrinkImageFile(String path, {required int minWidth, required int minHeight, required int quality}) async {
  if (isDesktop) return shrinkImage(await File(path).readAsBytes(), minWidth: minWidth, minHeight: minHeight, quality: quality);
  return FlutterImageCompress.compressWithFile(path, minWidth: minWidth, minHeight: minHeight, quality: quality);
}

/// Разбор и сжатие на Dart. Снимок с телефона лежит боком с пометкой EXIF о повороте —
/// его поворачивают по ней, как система: модель и доска видят картинку как человек.
Uint8List? shrinkInDart(Uint8List bytes, {required int minWidth, required int minHeight, required int quality, bool png = false}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final upright = img.bakeOrientation(decoded);
  final scale = min(1.0, max(minWidth / upright.width, minHeight / upright.height));
  final sized = scale < 1
      ? img.copyResize(upright, width: max(1, (upright.width * scale).round()), height: max(1, (upright.height * scale).round()), interpolation: img.Interpolation.average)
      : upright;
  return png ? img.encodePng(sized) : img.encodeJpg(sized, quality: quality);
}
