import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:stowa/features/share/share_receiver.dart';
import 'package:stowa/services/share_intake.dart';

void main() {
  // Плагин «Поделиться» считает текстом всё с типом text/*: CSV, TXT, Markdown, HTML.
  // Файл он копирует в кэш, а отдаёт путь к копии как строку текста — заметка получала
  // путь вместо вложения («Поделиться» и «Сохранить как» из других приложений, 06.12.2026).
  late Directory cache;
  setUp(() => cache = Directory.systemTemp.createTempSync('stowa_share'));
  tearDown(() => cache.deleteSync(recursive: true));

  test('файл text/csv, присланный «текстом», становится файлом с тем же типом', () {
    final csv = File('${cache.path}/export647517448920477409.csv')..writeAsStringSync('a;b\n1;2');
    final pieces = piecesFrom([SharedMediaFile(path: csv.path, type: SharedMediaType.text, mimeType: 'text/csv')]);
    expect(pieces.single.kind, SharedKind.file);
    expect(pieces.single.value, csv.path);
    expect(pieces.single.mime, 'text/csv');
    final captured = sharedToCapture(pieces);
    expect(captured.text, isEmpty);
    expect(captured.files.single.path, csv.path);
  });

  test('настоящий текст остаётся текстом, даже если похож на путь', () {
    final pieces = piecesFrom([
      SharedMediaFile(path: 'Купить молоко и хлеб', type: SharedMediaType.text, mimeType: 'text/plain'),
      SharedMediaFile(path: '/sdcard/нет/такого/файла.txt', type: SharedMediaType.text, mimeType: 'text/plain'),
    ]);
    expect(pieces.map((piece) => piece.kind), [SharedKind.text, SharedKind.text]);
  });
}
