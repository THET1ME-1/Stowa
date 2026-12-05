import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/share_intake.dart';

void main() {
  test('текст и ссылка из TikTok — одна вещь с текстом', () {
    final shared = sharedToCapture(const [
      SharedPiece(value: 'Паста с креветками за 15 минут', kind: SharedKind.text),
      SharedPiece(value: 'https://vt.tiktok.com/ZSpasta15/', kind: SharedKind.url),
    ]);
    expect(shared.text, 'Паста с креветками за 15 минут\nhttps://vt.tiktok.com/ZSpasta15/');
    expect(shared.files, isEmpty);
  });

  test('фото, видео и файлы идут вложениями, тип по расширению или от системы', () {
    final shared = sharedToCapture(const [
      SharedPiece(value: '/cache/IMG_1.jpg', kind: SharedKind.image),
      SharedPiece(value: '/cache/clip', kind: SharedKind.video, mime: 'video/mp4'),
      SharedPiece(value: '/cache/scan.pdf', kind: SharedKind.file),
    ]);
    expect(shared.text, isEmpty);
    expect(shared.files.map((file) => file.mime), ['image/jpeg', 'video/mp4', 'application/pdf']);
  });

  test('пустое и пробелы не сохраняются', () {
    expect(sharedToCapture(const [SharedPiece(value: '   ', kind: SharedKind.text)]).isEmpty, isTrue);
  });

  // ревью безопасности 04.12.2026: чужое приложение «делилось» адресом file:// закрытого
  // файла Stowa — базы, настроек, ключей; Stowa переносила его к себе и в хранилище
  group('закрытые файлы самой Stowa не принимаются', () {
    const root = '/data/user/0/app.stowa';
    const allowed = ['/data/user/0/app.stowa/files/tmp', '/data/user/0/app.stowa/cache'];
    SharedPiece file(String path) => SharedPiece(value: path, kind: SharedKind.file);

    test('база и настройки — нет, свои временные папки и чужие файлы — да', () {
      final kept = withoutPrivateFiles([
        file('$root/app_flutter/stowa.sqlite'),
        file('$root/shared_prefs/FlutterSharedPreferences.xml'),
        file('$root/cache/share/фото.jpg'),
        file('$root/files/tmp/drop/abc/0/план.pdf'),
        file('/storage/emulated/0/Download/чек.pdf'),
        const SharedPiece(value: 'просто текст', kind: SharedKind.text),
      ], privateRoot: root, allowed: allowed);
      expect([for (final piece in kept) piece.value], [
        '$root/cache/share/фото.jpg',
        '$root/files/tmp/drop/abc/0/план.pdf',
        '/storage/emulated/0/Download/чек.pdf',
        'просто текст',
      ]);
    });

    test('обход через «..», двойную косую и адрес file:// не помогает', () {
      final kept = withoutPrivateFiles([
        file('$root/cache/../app_flutter/stowa.sqlite'),
        file('/data/user/0//app.stowa/app_flutter/stowa.sqlite'),
        file('file://$root/app_flutter/stowa.sqlite'),
      ], privateRoot: root, allowed: allowed);
      expect(kept, isEmpty);
    });
  });
}
