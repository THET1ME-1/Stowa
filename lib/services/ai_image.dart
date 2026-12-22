import 'dart:convert';
import 'dart:math';

import 'image_shrink.dart';

/// Длинная сторона картинки, которая уходит модели.
const aiImageSide = 1024;

/// Размер картинки для модели: длинная сторона не больше [side], пропорции те же.
(int, int) aiImageSize(int? width, int? height, {int side = aiImageSide}) {
  if (width == null || height == null || width <= 0 || height <= 0) return (side, side);
  final scale = min(1.0, side / max(width, height));
  return ((width * scale).round(), (height * scale).round());
}

/// JPEG качества 80 в base64. На телефоне сжимает система, поэтому даже снимок на 12 Мп
/// готов за доли секунды; на компьютере — Dart в отдельном потоке (`image_shrink.dart`).
/// Не вышло — null, вещь уйдёт модели без пикселей.
Future<String?> imageForAi(String path, {int? width, int? height, int side = aiImageSide}) async {
  final (targetWidth, targetHeight) = aiImageSize(width, height, side: side);
  try {
    final bytes = await shrinkImageFile(path, minWidth: targetWidth, minHeight: targetHeight, quality: 80);
    return bytes == null ? null : base64Encode(bytes);
  } catch (_) {
    return null;
  }
}
