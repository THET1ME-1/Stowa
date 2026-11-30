import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:stowa/services/image_shrink.dart';

void main() {
  test('компьютер: большая картинка уменьшается до стороны модели, пропорции те же', () {
    final photo = img.Image(width: 2000, height: 1000);
    final bytes = img.encodePng(photo);
    final shrunk = shrinkInDart(bytes, minWidth: 1024, minHeight: 512, quality: 80)!;
    final back = img.decodeJpg(shrunk)!;
    expect((back.width, back.height), (1024, 512));
  });

  test('маленькая не растёт, PNG остаётся PNG', () {
    final icon = img.Image(width: 300, height: 200);
    final shrunk = shrinkInDart(img.encodePng(icon), minWidth: 1024, minHeight: 1024, quality: 84, png: true)!;
    final back = img.decodePng(shrunk)!;
    expect((back.width, back.height), (300, 200));
  });

  test('снимок с пометкой EXIF «повернуть» встаёт прямо', () {
    // телефон держали вертикально: пиксели лежат боком 400×300, EXIF говорит повернуть на 90°
    final sideways = img.Image(width: 400, height: 300)..exif.imageIfd.orientation = 6;
    final shrunk = shrinkInDart(img.encodeJpg(sideways), minWidth: 1024, minHeight: 1024, quality: 80)!;
    final back = img.decodeJpg(shrunk)!;
    expect((back.width, back.height), (300, 400));
  });

  test('не картинка — null, а не падение', () {
    expect(shrinkInDart(Uint8List.fromList(utf8.encode('не картинка')), minWidth: 10, minHeight: 10, quality: 80), isNull);
  });
}
