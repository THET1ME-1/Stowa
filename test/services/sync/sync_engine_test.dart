import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/sync/sync_crypto.dart';
import 'package:stowa/services/sync/sync_engine.dart';
import 'package:stowa/services/sync/sync_progress.dart';

import 'fakes.dart';

var _now = 1700000000000;
int _clock() => _now += 1000;

class Device {
  Device(this.remote, this.key, {int chunk = 64, void Function(SyncProgress progress)? progress}) {
    engine = SyncEngine(vault: vault, remote: remote, state: state, key: key, chunk: chunk, loser: (path, text) => losers.add((path, text)), onProgress: progress);
  }

  final FakeRemote remote;
  final VaultKey key;
  final vault = MemoryVault(_clock);
  final state = MemoryState();
  final losers = <(String, String)>[];
  late final SyncEngine engine;

  Future<SyncReport> sync() => engine.sync();
}

void main() {
  late FakeRemote remote;
  late VaultKey key;
  setUp(() {
    remote = FakeRemote();
    key = VaultKey.generate();
  });

  test('правка уходит и приходит', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('Заметка.md', 'привет\n');
    a.vault.put('Вложения/фото.jpg', List.generate(300, (i) => i % 256));
    expect((await a.sync()).pushed, 2);
    expect((await b.sync()).pulled, 2);
    expect(b.vault.text('Заметка.md'), 'привет\n');
    expect(b.vault.files['Вложения/фото.jpg']!.$1, a.vault.files['Вложения/фото.jpg']!.$1);
    // повторный проход ничего не гоняет
    final again = await a.sync();
    expect(again.pushed + again.pulled, 0);
  });

  // хозяин 21.11: вместо «Синхронизация…» — весь ход. Сколько придёт и уйдёт, известно
  // до первого файла; счёт не пятится и доходит до конца, большой файл двигает байты частями
  test('ход прохода: приём и отправка знают итог заранее и доходят до конца', () async {
    final sent = <SyncProgress>[], got = <SyncProgress>[];
    final a = Device(remote, key, progress: sent.add), b = Device(remote, key, progress: got.add);
    for (var i = 0; i < 120; i++) {
      a.vault.putText('Заметки/$i.md', 'заметка $i\n');
    }
    a.vault.put('Вложения/фото.jpg', List.generate(1000, (i) => i % 256));
    await a.sync();
    final send = sent.where((step) => step.stage == SyncStage.send).toList();
    expect(send.first.total, 121);
    expect(send.last.done, 121);
    expect(send.last.bytesTotal, greaterThan(1000));
    expect(send.last.bytesDone, send.last.bytesTotal);
    _steady(send);

    await b.sync();
    final receive = got.where((step) => step.stage == SyncStage.receive).toList();
    // сервер отдаёт по 50, а итог известен с первого же отчёта
    expect(receive.first.total, 121);
    expect(receive.last.done, 121);
    expect(receive.last.bytesDone, receive.last.bytesTotal);
    _steady(receive);
    // фото идёт 16 частями: байты растут и внутри одного файла
    expect(receive.map((step) => step.bytesDone).toSet().length, greaterThan(121 + 10));
  });

  test('свои правки, вернувшиеся с сервера, в приём не считаются', () async {
    final seen = <SyncProgress>[];
    final a = Device(remote, key, progress: seen.add);
    a.vault.putText('a.md', 'a\n');
    await a.sync();
    seen.clear();
    await a.sync();
    final receive = seen.where((step) => step.stage == SyncStage.receive);
    expect(receive, isNotEmpty);
    expect(receive.map((step) => step.total).toSet(), {0});
  });

  test('удаление уходит и приходит, переименование — удаление и новый файл', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('a.md', 'a\n');
    a.vault.putText('b.md', 'b\n');
    await a.sync();
    await b.sync();
    a.vault.files.remove('a.md');
    a.vault.files['c.md'] = a.vault.files.remove('b.md')!;
    await a.sync();
    await b.sync();
    expect(b.vault.files.keys.toSet(), {'c.md'});
    expect(b.vault.text('c.md'), 'b\n');
  });

  test('одну заметку правили на двух телефонах — обе правки в файле', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('n.md', 'один\nдва\nтри\n');
    await a.sync();
    await b.sync();
    a.vault.putText('n.md', 'ОДИН\nдва\nтри\n');
    b.vault.putText('n.md', 'один\nдва\nТРИ\n');
    await a.sync();
    await b.sync();
    await a.sync();
    expect(a.vault.text('n.md'), 'ОДИН\nдва\nТРИ\n');
    expect(b.vault.text('n.md'), 'ОДИН\nдва\nТРИ\n');
    expect(a.losers.isEmpty && b.losers.isEmpty, isTrue);
  });

  test('одну строку правили оба — свежая в файле, другая в истории', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('n.md', 'строка\n');
    await a.sync();
    await b.sync();
    a.vault.putText('n.md', 'строка A\n');
    b.vault.putText('n.md', 'строка B\n');
    await a.sync();
    await b.sync();
    await a.sync();
    expect(a.vault.text('n.md'), 'строка B\n');
    expect(b.vault.text('n.md'), 'строка B\n');
    expect(b.losers, [('n.md', 'строка A\n')]);
  });

  test('второе непустое хранилище при первом проходе ничего не удаляет', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('a.md', 'из A\n');
    a.vault.putText('общая.md', 'общая\nиз A\n');
    await a.sync();
    b.vault.putText('b.md', 'из B\n');
    b.vault.putText('общая.md', 'общая\nиз B\n');
    await b.sync();
    await a.sync();
    for (final d in [a, b]) {
      expect(d.vault.files.keys.toSet(), {'a.md', 'b.md', 'общая.md'});
      expect(d.vault.text('общая.md'), allOf(contains('из A'), contains('из B')));
    }
  });

  test('правка побеждает удаление с другого телефона', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('n.md', 'x\n');
    await a.sync();
    await b.sync();
    a.vault.files.remove('n.md');
    b.vault.putText('n.md', 'x\nправка\n');
    await a.sync();
    await b.sync();
    await a.sync();
    expect(a.vault.text('n.md'), 'x\nправка\n');
    expect(b.vault.text('n.md'), 'x\nправка\n');
  });

  test('пропала треть файлов — удаления не уходят', () async {
    final a = Device(remote, key), b = Device(remote, key);
    for (var i = 0; i < 100; i++) {
      a.vault.putText('n$i.md', '$i\n');
    }
    await a.sync();
    await b.sync();
    for (var i = 0; i < 50; i++) {
      a.vault.files.remove('n$i.md');
    }
    final report = await a.sync();
    expect(report.error, SyncError.massDelete);
    await b.sync();
    expect(b.vault.files.length, 100);
  });

  test('обход папки упал — удалений нет', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('n.md', 'x\n');
    await a.sync();
    await b.sync();
    a.vault.listFails = true;
    final report = await a.sync();
    expect(report.error, SyncError.vaultUnreadable);
    await b.sync();
    expect(b.vault.text('n.md'), 'x\n');
  });

  // хозяин 21.11 со снимка сайта: «ни одна заметка на сайте не имеет превью от ссылок, а на
  // телефоне есть». Заметка приходит с `cover:`, а файла нет: браузер скачать обложку не может
  // (сеть dart:io в нём не работает), второй телефон считает превью готовым и тоже не качает
  test('обложки ссылок ездят, входящие и раскладка окон Obsidian — нет', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('.stowa/covers/1.jpg', 'обложка');
    a.vault.putText('.stowa/incoming/x.md', 'входящее');
    a.vault.putText('.stowa/tags.json', '{"tags": []}');
    a.vault.putText('.obsidian/workspace.json', '{}');
    await a.sync();
    await b.sync();
    expect(b.vault.files.keys.toSet(), {'.stowa/tags.json', '.stowa/covers/1.jpg'});
    expect(b.vault.text('.stowa/covers/1.jpg'), 'обложка');
  });

  test('обрыв на третьей части — докачка без повторной отправки готовых', () async {
    final a = Device(remote, key, chunk: 1000), b = Device(remote, key, chunk: 1000);
    a.vault.put('видео.mp4', List.generate(4500, (i) => (i * 7) % 256));
    var puts = 0;
    remote.failWhen = (call) => call == 'putBlob' && ++puts == 3;
    expect((await a.sync()).error, SyncError.network);
    expect(remote.putCount, 2);
    remote.failWhen = null;
    await a.sync();
    expect(remote.putCount, 5);
    await b.sync();
    expect(b.vault.files['видео.mp4']!.$1, a.vault.files['видео.mp4']!.$1);
  });

  test('правку положили после обхода папки — пришедшая её не затирает, а склеивается', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('n.md', 'один\nдва\nтри\n');
    await a.sync();
    await b.sync();
    a.vault.putText('n.md', 'ОДИН\nдва\nтри\n');
    await a.sync();
    // писатель телефона B кладёт правку уже после того, как движок обошёл папку
    var once = true;
    remote.onChanges = () {
      if (!once) return;
      once = false;
      b.vault.putText('n.md', 'один\nдва\nТРИ\n');
    };
    await b.sync();
    remote.onChanges = null;
    await a.sync();
    expect(b.vault.text('n.md'), 'ОДИН\nдва\nТРИ\n');
    expect(a.vault.text('n.md'), 'ОДИН\nдва\nТРИ\n');
  });

  test('правку положили посреди скачивания — файл не затёрт, изменение отложено и склеено', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('n.md', 'один\nдва\nтри\n');
    await a.sync();
    await b.sync();
    a.vault.putText('n.md', 'ОДИН\nдва\nтри\n');
    await a.sync();
    var once = true;
    remote.failWhen = (call) {
      if (call == 'getBlob' && once) {
        once = false;
        b.vault.putText('n.md', 'один\nдва\nТРИ\n');
      }
      return false;
    };
    final first = await b.sync();
    remote.failWhen = null;
    expect(b.vault.text('n.md'), 'один\nдва\nТРИ\n');
    expect(first.waiting, 1);
    await b.sync();
    await a.sync();
    expect(b.vault.text('n.md'), 'ОДИН\nдва\nТРИ\n');
    expect(a.vault.text('n.md'), 'ОДИН\nдва\nТРИ\n');
  });

  test('файл застрял в бакете — остальные ложатся, курсор идёт дальше, застрявший приходит потом', () async {
    final a = Device(remote, key), b = Device(remote, key);
    for (var i = 0; i < 120; i++) {
      a.vault.putText('n$i.md', '$i\n');
    }
    await a.sync();
    var gets = 0;
    remote.failWhen = (call) => call == 'getBlob' && ++gets == 3;
    final first = await b.sync();
    expect(first.error, SyncError.network);
    expect(b.vault.files.length, 119);
    // страниц по 50: курсор прошёл все три, а не застрял на первой
    expect(await b.state.cursor(), remote.lastSeq);
    remote.failWhen = null;
    final second = await b.sync();
    expect(second.error, isNull);
    expect(b.vault.files.length, 120);
  });

  test('имя в другой записи кириллицы — тот же файл', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('Учёба.md', 'x\n');
    await a.sync();
    b.vault.putText('Учёба.md'.replaceAll('ё', 'ё'), 'x\n');
    await b.sync();
    expect(b.vault.files.length, 1);
  });

  // подписки не было дольше 30 дней: сервер стёр копию и поднял эпоху. После продления
  // телефон забывает, что уже отправлял, и собирает копию заново, ничего не удаляя
  test('копию стёрли за неуплату — после продления всё уходит заново, на телефоне ничего не пропадает', () async {
    final a = Device(remote, key), b = Device(remote, key);
    a.vault.putText('a.md', 'a\n');
    a.vault.put('фото.jpg', [1, 2, 3]);
    await a.sync();
    await b.sync();
    remote.wipe();
    final again = await a.sync();
    expect(again.error, isNull);
    expect(again.pushed, 2);
    expect(a.vault.files.keys.toSet(), {'a.md', 'фото.jpg'});
    // второй телефон с той же копией: свои файлы совпали с пришедшими, не задвоились
    final second = await b.sync();
    expect(second.error, isNull);
    expect(b.vault.files.keys.toSet(), {'a.md', 'фото.jpg'});
    expect(b.vault.text('a.md'), 'a\n');
    // эпоха запомнилась: следующий проход ничего не гоняет
    final calm = await a.sync();
    expect(calm.pushed + calm.pulled, 0);
  });

  test('старая память без эпохи и сервер, ни разу не стиравший копию, — ничего не сбрасывается', () async {
    final a = Device(remote, key);
    a.vault.putText('a.md', 'a\n');
    await a.sync();
    final calm = await a.sync();
    expect(calm.pushed, 0);
  });

  // история идёт по номеру файла, а он считается от пути: переезд связывается в заголовках
  group('переезд файла не рвёт историю', () {
    Future<FileMeta> metaOf(String path) async => key.openMeta((await remote.file(key.fileId(path)))!.meta);

    test('переименованная заметка несёт номер прежнего пути, надгробие — нового', () async {
      final a = Device(remote, key);
      a.vault.putText('Старое.md', '---\nid: n1\n---\nтекст\n');
      await a.sync();
      a.vault.files['Новое.md'] = a.vault.files.remove('Старое.md')!;
      await a.sync();
      expect((await metaOf('Новое.md')).prev, key.fileId('Старое.md'));
      final tomb = await metaOf('Старое.md');
      expect(tomb.deleted, true);
      expect(tomb.to, key.fileId('Новое.md'));
    });

    test('переехала и поправлена в одном проходе — узнаётся по id в шапке', () async {
      final a = Device(remote, key);
      a.vault.putText('Папка/План.md', '---\nid: n2\ntags: [дом]\n---\nпервая строка\n');
      a.vault.putText('Другая.md', '---\nid: n3\n---\nчужая\n');
      await a.sync();
      a.vault.files.remove('Папка/План.md');
      a.vault.putText('Дом/План ремонта.md', '---\nid: n2\ntags: [дом]\n---\nпервая строка\nвторая\n');
      await a.sync();
      expect((await metaOf('Дом/План ремонта.md')).prev, key.fileId('Папка/План.md'));
      expect((await metaOf('Другая.md')).prev, isNull);
    });

    test('вложение переехало — узнаётся по содержимому', () async {
      final a = Device(remote, key);
      final photo = List.generate(500, (i) => i * 7 % 256);
      a.vault.put('План/фото.jpg', photo);
      await a.sync();
      a.vault.files['План ремонта/фото.jpg'] = a.vault.files.remove('План/фото.jpg')!;
      await a.sync();
      expect((await metaOf('План ремонта/фото.jpg')).prev, key.fileId('План/фото.jpg'));
    });

    test('копия файла не крадёт переезд у оригинала, двум копиям достаётся один переезд', () async {
      final a = Device(remote, key);
      a.vault.putText('a.md', 'одинаковое\n');
      a.vault.putText('b.md', 'другое\n');
      await a.sync();
      // a.md на месте: новый файл с тем же текстом — просто копия
      a.vault.putText('копия.md', 'одинаковое\n');
      await a.sync();
      expect((await metaOf('копия.md')).prev, isNull);
      // b.md пропал, появились два файла с его текстом: переезд у одного
      a.vault.files.remove('b.md');
      a.vault.putText('b1.md', 'другое\n');
      a.vault.putText('b2.md', 'другое\n');
      await a.sync();
      final prevs = [(await metaOf('b1.md')).prev, (await metaOf('b2.md')).prev];
      expect(prevs.where((p) => p == key.fileId('b.md')).length, 1);
      expect(prevs.where((p) => p == null).length, 1);
    });

    test('второй телефон принимает переезд как удаление и новый файл', () async {
      final a = Device(remote, key), b = Device(remote, key);
      a.vault.putText('Старое.md', '---\nid: n1\n---\nтекст\n');
      await a.sync();
      await b.sync();
      a.vault.files['Новое.md'] = a.vault.files.remove('Старое.md')!;
      await a.sync();
      await b.sync();
      expect(b.vault.files.keys.toSet(), {'Новое.md'});
    });
  });

  // ревью безопасности 04.12.2026: заголовок ревизии и части приходят с сервера, а сервер
  // мог быть взломан или ключ хранилища — угнан
  group('подделанная ревизия', () {
    Future<void> forge(String path, List<int> plain, {String? file, List<int>? actual}) async {
      final box = await key.sealChunk(actual ?? plain);
      final blob = sha256Hex(box);
      await remote.putBlob(blob, box);
      final meta = FileMeta(path: path, mtime: _clock(), size: plain.length, hash: sha256Hex(plain));
      await remote.commit(file ?? key.fileId(path), baseRev: 0, meta: await key.sealMeta(meta), blobs: [blob], size: plain.length);
    }

    test('путь мимо хранилища не пишется', () async {
      final b = Device(remote, key);
      await forge('../../evil.md', 'взлом\n'.codeUnits);
      await forge('Папка/../../evil2.md', 'взлом\n'.codeUnits);
      await forge('/etc/evil3.md', 'взлом\n'.codeUnits);
      await b.sync();
      expect(b.vault.files, isEmpty);
    });

    test('путь не того номера файла не пишется', () async {
      final b = Device(remote, key);
      await forge('Чужое.md', 'подмена\n'.codeUnits, file: key.fileId('Своё.md'));
      await b.sync();
      expect(b.vault.files, isEmpty);
    });

    test('части другого файла не ложатся: собранное сверяется с заголовком', () async {
      final b = Device(remote, key);
      await forge('Список.md', 'молоко\n'.codeUnits, actual: 'секрет из другой заметки\n'.codeUnits);
      await forge('Фото.jpg', List.filled(40, 1), actual: List.filled(40, 2));
      final report = await b.sync();
      expect(b.vault.files, isEmpty);
      expect(report.waiting, 2);
    });
  });

  for (var seed = 1; seed <= 25; seed++) {
    test('симуляция $seed: три телефона, правки, удаления, обрывы и падения', () => _simulate(seed), tags: 'heavy');
  }
}

/// Ход одного этапа: сделанное не убывает и не больше итога.
void _steady(List<SyncProgress> steps) {
  for (var i = 1; i < steps.length; i++) {
    expect(steps[i].done, greaterThanOrEqualTo(steps[i - 1].done));
    expect(steps[i].bytesDone, greaterThanOrEqualTo(steps[i - 1].bytesDone));
  }
  for (final step in steps) {
    expect(step.done, lessThanOrEqualTo(step.total!));
  }
}

Future<void> _simulate(int seed) async {
  final remote = FakeRemote();
  final key = VaultKey.generate();
  final random = Random(seed);
  final devices = [for (var i = 0; i < 3; i++) Device(remote, key, chunk: 50)];
  final tokens = <String, String>{}; // строка → файл
  final deletedFiles = <String>{};
  var token = 0;
  for (var step = 0; step < 300; step++) {
    final d = devices[random.nextInt(3)];
    final roll = random.nextInt(10);
    final names = d.vault.files.keys.where((p) => p.endsWith('.md')).toList();
    if (roll < 4) {
      // дописать строку в заметку
      final name = names.isNotEmpty && random.nextBool() ? names[random.nextInt(names.length)] : 'n${random.nextInt(8)}.md';
      final line = 't${token++}';
      tokens[line] = name;
      final at = random.nextBool();
      final old = d.vault.text(name) ?? '';
      d.vault.putText(name, at ? '$line\n$old' : '$old$line\n');
    } else if (roll < 5 && names.isNotEmpty) {
      final name = names[random.nextInt(names.length)];
      deletedFiles.add(name);
      d.vault.files.remove(name);
    } else if (roll < 6) {
      d.vault.put('b${random.nextInt(4)}.bin', List.generate(random.nextInt(200), (_) => random.nextInt(256)));
    } else {
      remote.failWhen = random.nextInt(3) == 0 ? (_) => random.nextInt(6) == 0 : null;
      await d.sync();
      remote.failWhen = null;
    }
  }
  remote.failWhen = null;
  for (var round = 0; round < 4; round++) {
    for (final d in devices) {
      final report = await d.sync();
      expect(report.error, isNull);
    }
  }
  final first = devices.first.vault.files;
  Future<String> explain(Set<String> paths) async {
    final lines = <String>['сервер: последний seq ${remote.lastSeq}'];
    for (final path in paths) {
      final id = key.fileId(path);
      lines.add('$path: сервер ${remote.describe(id)}');
      for (var i = 0; i < devices.length; i++) {
        final s = (await devices[i].state.files())[id];
        lines.add(
          '  телефон $i: файл ${devices[i].vault.files.containsKey(path)}, помнит ${s == null ? 'нет' : 'rev ${s.rev} hash ${s.hash.isEmpty ? 'пусто' : 'есть'} size ${s.size}'}, курсор ${await devices[i].state.cursor()}',
        );
      }
    }
    return lines.join('\n');
  }

  for (final d in devices.skip(1)) {
    final diff = d.vault.files.keys.toSet().difference(first.keys.toSet()).union(first.keys.toSet().difference(d.vault.files.keys.toSet()));
    expect(d.vault.files.keys.toSet(), first.keys.toSet(), reason: await explain(diff));
    for (final path in first.keys) {
      expect(d.vault.files[path]!.$1, first[path]!.$1, reason: path);
    }
  }
  final losers = [for (final d in devices) ...d.losers.map((l) => l.$2)].join('\n');
  final all = [for (final p in first.keys.where((p) => p.endsWith('.md'))) devices.first.vault.text(p)].join('\n');
  for (final e in tokens.entries) {
    if (deletedFiles.contains(e.value)) continue;
    expect(all.contains('${e.key}\n') || losers.contains(e.key), isTrue, reason: 'пропала строка ${e.key} из ${e.value}');
  }
  for (final path in first.keys) {
    expect(path.startsWith('n') || path.startsWith('b'), isTrue);
  }
}
