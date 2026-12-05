import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/sync/share_crypto.dart';
import 'package:stowa/services/sync/share_packer.dart';
import 'package:stowa/services/sync/sync_crypto.dart';

Item _item(String body, {String title = 'Борщ'}) => Item(
  id: 'n1',
  kind: ItemKind.note,
  title: title,
  body: body,
  sortState: SortState.sorted,
  sortedBy: SortedBy.user,
  titleAuto: false,
  titleShort: false,
  goneKept: false,
  factsText: '',
  createdAt: DateTime(2026, 11, 28),
  updatedAt: DateTime(2026, 11, 29),
);

Attachment _file(String path, String mime, int size) =>
    Attachment(id: path, itemId: 'n1', path: path, mime: mime, size: size, position: 0);

void main() {
  late Directory root;
  setUp(() async => root = await Directory.systemTemp.createTemp('share-pack'));
  tearDown(() => root.delete(recursive: true));

  test('пакет v2 открывается ключом ссылки, файл — отдельным блобом с верным хешем', () async {
    await File('${root.path}/рецепт.pdf').writeAsBytes(utf8.encode('%PDF-1.4 тест'));
    final key = ShareKey.generate();
    final note = ShareNote(item: _item('Борщ\nСвёкла и **капуста**.\n![[рецепт.pdf]]'), files: [_file('рецепт.pdf', 'application/pdf', 15)], tags: ['кухня']);
    final packed = await SharePacker(key: key, root: root.path, memo: {}).note(note);

    final json = jsonDecode(utf8.decode(await key.openBytes(packed.bundle))) as Map;
    expect(json['v'], shareBundleVersion);
    expect(json['type'], 'note');
    final body = json['note'] as Map;
    expect(body['title'], 'Борщ');
    expect(body['body'], 'Свёкла и **капуста**.\n![[рецепт.pdf]]', reason: 'заголовок из первой строки не повторяется');
    expect(body['tags'], ['кухня']);
    final file = (body['files'] as List).single as Map;
    expect(file['name'], 'рецепт.pdf');
    expect(packed.keep, [file['blob']]);
    final box = packed.upload[file['blob']]!;
    expect(sha256Hex(box), file['blob']);
    expect(utf8.decode(await key.openBytes(box)), '%PDF-1.4 тест');
  });

  test('повтор узнаёт файлы на сервере: заново не грузит, но держит в keep', () async {
    await File('${root.path}/a.bin').writeAsBytes(List.filled(100, 7));
    final key = ShareKey.generate();
    final memo = <String, PackedBlob>{};
    final note = ShareNote(item: _item('текст'), files: [_file('a.bin', 'application/octet-stream', 100)], tags: const []);
    final first = await SharePacker(key: key, root: root.path, memo: memo).note(note);
    final again = await SharePacker(key: key, root: root.path, memo: {}, present: first.keep.toSet()).note(note);
    expect(again.keep, first.keep, reason: 'шифр файла одинаков при повторе');
    expect(again.upload, isEmpty);
  });

  test('файл больше 8 МБ не входит и считается', () async {
    await File('${root.path}/big.bin').writeAsBytes(List.filled(8 * 1024 * 1024 + 1, 1));
    final packed = await SharePacker(key: ShareKey.generate(), root: root.path, memo: {})
        .note(ShareNote(item: _item('x'), files: [_file('big.bin', 'application/zip', 8 * 1024 * 1024 + 1)], tags: const []));
    expect(packed.skipped, 1);
    expect(packed.keep, isEmpty);
  });
}
