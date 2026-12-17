import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/backdrop.dart';
import 'package:stowa/services/backdrop_store.dart';

// картинка 400×800: левая половина белая, правая чёрная — размытие видно на стыке
Future<Uint8List> _halves() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 800), Paint()..color = const Color(0xFFFFFFFF));
  canvas.drawRect(const Rect.fromLTWH(200, 0, 200, 800), Paint()..color = const Color(0xFF000000));
  final image = await recorder.endRecording().toImage(400, 800);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

Future<ui.Image> _decode(File file) async {
  final codec = await ui.instantiateImageCodec(await file.readAsBytes());
  return (await codec.getNextFrame()).image;
}

Future<int> _redAt(ui.Image image, int x, int y) async {
  final pixels = (await image.toByteData())!;
  return pixels.getUint8((y * image.width + x) * 4);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late BackdropStore store;

  setUp(() {
    root = Directory.systemTemp.createTempSync('stowa_backdrop');
    store = BackdropStore(root);
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('новое фото ложится в папку приложения, прежнее стирается', () async {
    final first = await store.keep(await _halves(), extension: 'png');
    expect(store.fileOf(first).existsSync(), isTrue);
    final second = await store.keep(Uint8List.fromList([1, 2, 3]), extension: 'JPG');
    expect(second, endsWith('.jpg'));
    expect(second, isNot(first));
    expect(store.fileOf(first).existsSync(), isFalse);
    expect(Directory('${root.path}/backdrop').listSync().map((entry) => entry.uri.pathSegments.last), [second]);
  });

  test('без размытия на экран идёт само фото', () async {
    final photo = await store.keep(await _halves(), extension: 'png');
    final shown = await store.shown(Backdrop(photo: photo));
    expect(shown.path, store.fileOf(photo).path);
  });

  test('размытие считается один раз и ложится рядом готовой картинкой', () async {
    final photo = await store.keep(await _halves(), extension: 'png');
    final shown = await store.shown(Backdrop(photo: photo, blur: 60));
    expect(shown.path, isNot(store.fileOf(photo).path));
    final image = await _decode(shown);
    // мелкое фото (400 в ширину) не растягивается до 720
    expect(image.width, 400);
    expect(image.height, 800);
    // на стыке белого и чёрного — серое, а у краёв цвета прежние
    final middle = await _redAt(image, image.width ~/ 2, image.height ~/ 2);
    expect(middle, inInclusiveRange(60, 200));
    expect(await _redAt(image, 2, image.height ~/ 2), greaterThan(230));
    expect(await _redAt(image, image.width - 3, image.height ~/ 2), lessThan(25));
    // второй раз — тот же файл без пересчёта
    final modified = shown.lastModifiedSync();
    final again = await store.shown(Backdrop(photo: photo, blur: 60));
    expect(again.path, shown.path);
    expect(again.lastModifiedSync(), modified);
  });

  test('крупное фото размывается уменьшенным до 720 в ширину', () async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 1600, 2400), Paint()..color = const Color(0xFF808080));
    final big = await recorder.endRecording().toImage(1600, 2400);
    final png = (await big.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    final photo = await store.keep(png, extension: 'png');
    final image = await _decode(await store.shown(Backdrop(photo: photo, blur: 40)));
    expect(image.width, BackdropStore.blurWidth);
    expect(image.height, 1080);
  });

  test('другое размытие стирает прежнее готовое', () async {
    final photo = await store.keep(await _halves(), extension: 'png');
    final soft = await store.shown(Backdrop(photo: photo, blur: 30));
    final strong = await store.shown(Backdrop(photo: photo, blur: 90));
    expect(strong.path, isNot(soft.path));
    expect(soft.existsSync(), isFalse);
    expect(store.fileOf(photo).existsSync(), isTrue);
  });

  test('убрали фото — стираются оно и его размытие, копии фонов заметок остаются', () async {
    final photo = await store.keep(await _halves(), extension: 'png');
    await store.shown(Backdrop(photo: photo, blur: 50));
    final note = File('${root.path}/note.png')..writeAsBytesSync(await _halves());
    final copy = await store.blurredCopy(note, 40, key: 'note-a');
    await store.clear();
    expect(Directory('${root.path}/backdrop').listSync().whereType<File>(), isEmpty);
    expect(copy.existsSync(), isTrue);
  });
}
