import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/fs/paths.dart' as p;

void main() {
  // в браузере package:path по умолчанию считает пути адресами: «Встреча: итоги.md»
  // там — адрес со схемой «Встреча:», и join выбрасывал папку. Сверка падала на таком
  // файле, и в базу не ложилась ни одна заметка (30.11.2026)
  test('имя с двоеточием остаётся в своей папке', () {
    expect(p.join('/vault/Work', 'Meeting: review.md'), '/vault/Work/Meeting: review.md');
    expect(p.join('/vault', 'Top: level.md'), '/vault/Top: level.md');
    expect(p.relative('/vault/Top: level.md', from: '/vault'), 'Top: level.md');
    expect(p.isAbsolute('Top: level.md'), isFalse);
    expect(p.isWithin('/vault', '/vault/Top: level.md'), isTrue);
  });

  test('приложение не берёт package:path мимо общего модуля путей', () {
    final direct = [
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') && file.path != 'lib/core/fs/paths.dart' && file.readAsStringSync().contains("'package:path/path.dart'")) file.path,
    ];
    expect(direct, isEmpty, reason: 'пути в Stowa — только через lib/core/fs/paths.dart: в браузере package:path работает в стиле адресов');
  });
}
