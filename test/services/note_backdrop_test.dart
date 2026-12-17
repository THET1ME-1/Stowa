import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/backdrop_store.dart';
import 'package:stowa/services/note_backdrop.dart';
import 'package:stowa/services/sync/sync_engine.dart' show syncable;
import 'package:stowa/services/vault/vault_layout.dart';

Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), Paint()..color = const Color(0xFF3F51B5));
  final image = await recorder.endRecording().toImage(width, height);
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

/// Хозяин 17.12.2026: «В каждой заметке свой фон, а не тот, что на фоне приложения».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory vault;
  late Directory app;
  late NoteBackdrops backdrops;

  setUp(() {
    vault = Directory.systemTemp.createTempSync('stowa_vault');
    app = Directory.systemTemp.createTempSync('stowa_app');
    backdrops = NoteBackdrops(vault: vault, cache: BackdropStore(app));
  });
  tearDown(() {
    vault.deleteSync(recursive: true);
    app.deleteSync(recursive: true);
  });

  test('у заметки без своего фона фона нет', () async {
    expect(await backdrops.read('a'), isNull);
  });

  test('фон заметки лежит в служебной папке хранилища и едет с синхронизацией', () async {
    await backdrops.setPhoto('a', await _png(40, 80));
    final look = await backdrops.read('a');
    expect(look, isNotNull);
    expect(look!.dim, 55);
    expect(look.blur, 0);
    expect(File(look.photo!).existsSync(), isTrue);
    final relative = File(look.photo!).path.substring(vault.path.length + 1);
    expect(relative, startsWith('$serviceFolder/backgrounds/a/'));
    expect(syncable(relative), isTrue);
    // переносится вместе с заметкой, когда её прячут в скрытую папку
    expect(derivedPaths('a'), contains('$serviceFolder/backgrounds/a'));
  });

  test('у каждой заметки своё фото и своё затемнение', () async {
    await backdrops.setPhoto('a', await _png(40, 80));
    await backdrops.setPhoto('b', await _png(60, 60));
    await backdrops.setLook('b', dim: 30, blur: 70);
    final a = (await backdrops.read('a'))!;
    final b = (await backdrops.read('b'))!;
    expect(a.photo, isNot(b.photo));
    expect((a.dim, a.blur), (55, 0));
    expect((b.dim, b.blur), (30, 70));
  });

  test('новое фото не сбрасывает затемнение и размытие', () async {
    await backdrops.setPhoto('a', await _png(40, 80));
    await backdrops.setLook('a', dim: 40, blur: 20);
    await backdrops.setPhoto('a', await _png(80, 40));
    final look = (await backdrops.read('a'))!;
    expect((look.dim, look.blur), (40, 20));
  });

  test('без размытия на экран идёт само фото, с размытием — готовая копия в папке приложения', () async {
    await backdrops.setPhoto('a', await _png(40, 80));
    final plain = await backdrops.shown('a', (await backdrops.read('a'))!);
    expect(plain.path, (await backdrops.read('a'))!.photo);
    await backdrops.setLook('a', dim: 55, blur: 50);
    final blurred = await backdrops.shown('a', (await backdrops.read('a'))!);
    expect(blurred.path, startsWith(app.path));
    expect(blurred.existsSync(), isTrue);
    // готовая копия не лезет в хранилище и в синхронизацию
    expect(blurred.path.startsWith(vault.path), isFalse);
  });

  test('сменили фото — прежняя размытая копия не показывается', () async {
    await backdrops.setPhoto('a', await _png(40, 80));
    await backdrops.setLook('a', dim: 55, blur: 50);
    final first = await backdrops.shown('a', (await backdrops.read('a'))!);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await backdrops.setPhoto('a', await _png(90, 30));
    final second = await backdrops.shown('a', (await backdrops.read('a'))!);
    expect(second.path, isNot(first.path));
    expect(first.existsSync(), isFalse);
  });

  test('«Убрать» стирает фон заметки целиком', () async {
    await backdrops.setPhoto('a', await _png(40, 80));
    await backdrops.setLook('a', dim: 55, blur: 50);
    await backdrops.shown('a', (await backdrops.read('a'))!);
    await backdrops.clear('a');
    expect(await backdrops.read('a'), isNull);
    expect(Directory('${vault.path}/$serviceFolder/backgrounds/a').existsSync(), isFalse);
  });
}
