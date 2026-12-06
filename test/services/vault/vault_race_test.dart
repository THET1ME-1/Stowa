import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/vault/vault_reader.dart';
import 'package:stowa/services/vault/vault_writer.dart';

/// Сверка папки и запись файлов идут в одном приложении разом. 24.11.2026 с быстрым ИИ
/// заметки двоились «Приложение Kadr (Stowa)»: правка модели ложилась посреди сверки,
/// писатель записывал файл, а сверка принимала эту запись за правку снаружи.
void main() {
  late AppDatabase db;
  late Directory root;
  late VaultReader reader;
  late VaultWriter writer;
  final now = DateTime(2026, 11, 24, 12, 31);

  setUp(() async {
    db = AppDatabase.memory();
    root = Directory.systemTemp.createTempSync('stowa_race');
    reader = VaultReader(db, root: root, clock: () => now);
    writer = VaultWriter(db, root: root, clock: () => now);
    await db.into(db.items).insert(
      ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Приложение Kadr', body: const Value('Приложение Kadr.\nСделать адаптив'), createdAt: now, updatedAt: now),
    );
    await reader.reconcile();
    await writer.drain();
  });

  tearDown(() async {
    writer.dispose();
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<List<String>> titles() async => [for (final item in await (db.select(db.items)..where((t) => t.deletedAt.isNull())).get()) item.title]..sort();

  test('писатель держит заметку, сверка ждёт его, а не делает копию «(Stowa)»', () async {
    // модель разложила заметку: правка в базе ждёт записи
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Приложение Kadr.\nСделать адаптив под телефон')));
    // писатель другой копии приложения взял задачу и уже положил файл, но карту файлов
    // ещё не обновил — ровно этот миг видела сверка
    await db.customStatement("UPDATE vault_queue SET claimed_until = ${now.add(const Duration(seconds: 15)).millisecondsSinceEpoch} WHERE target = 'item:a'");
    final file = File(p.join(root.path, 'Приложение Kadr.md'));
    final ours = file.readAsStringSync().replaceFirst('Сделать адаптив', 'Сделать адаптив под телефон');
    file.writeAsStringSync(ours);
    file.setLastModifiedSync(now.add(const Duration(seconds: 2)));

    final scan = reader.reconcile();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    // писатель дописал: карта файлов знает его файл, задача снята
    final stat = file.statSync();
    await db.customStatement("UPDATE vault_files SET modified = ${stat.modified.millisecondsSinceEpoch}, size = ${stat.size} WHERE item_id = 'a'");
    await db.customStatement("DELETE FROM vault_queue WHERE target = 'item:a'");
    final result = await scan;

    expect(result.conflicts, 0);
    expect(await titles(), ['Приложение Kadr']);
  });

  // хозяин 06.12.2026 со снимка: «Still» и «Still (Stowa)» с одним текстом, «дублируется
  // постоянно, при редактировании, при создании». Журнал сервера: файл писал только телефон,
  // скачиваний и отказов не было — у файла сменилось время, а не содержимое
  test('у файла сдвинулось только время, содержимое то же — не правка снаружи, копии нет', () async {
    final file = File(p.join(root.path, 'Приложение Kadr.md'));
    final before = file.readAsStringSync();
    // система хранения переставила время файла (или его переписали теми же байтами)
    file.setLastModifiedSync(now.add(const Duration(seconds: 7)));
    // а в приложении в это время ждёт правка
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Приложение Kadr.\nСделать адаптив и тёмную тему')));
    final scan = await reader.reconcile();
    expect(scan.conflicts, 0);
    expect(await titles(), ['Приложение Kadr']);
    // правку из приложения сверка не затёрла старым текстом файла, писатель её кладёт
    await writer.drain();
    expect(file.readAsStringSync(), isNot(before));
    expect(file.readAsStringSync(), contains('тёмную тему'));
  });

  test('файл переписан с тем же текстом, что в приложении, — копии нет', () async {
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Приложение Kadr.\nСделать адаптив под телефон')));
    final file = File(p.join(root.path, 'Приложение Kadr.md'));
    // в файле уже тот же текст, что в базе, но байты другие (порядок свойств, перевод строки)
    file.writeAsStringSync('${file.readAsStringSync().replaceFirst('Сделать адаптив', 'Сделать адаптив под телефон')}\n');
    file.setLastModifiedSync(now.add(const Duration(seconds: 3)));
    final scan = await reader.reconcile();
    expect(scan.conflicts, 0);
    expect(await titles(), ['Приложение Kadr']);
  });

  test('пока идёт сверка, писатель заметки не пишет и возвращается после неё', () async {
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Приложение Kadr.\nправка модели')));
    final file = File(p.join(root.path, 'Приложение Kadr.md'));
    final opened = Completer<void>();
    final release = Completer<void>();
    final scan = reader.withoutScans((keep) async {
      opened.complete();
      await release.future;
    });
    await opened.future;
    await writer.drain();
    expect(file.readAsStringSync(), isNot(contains('правка модели')));
    release.complete();
    await scan;
    // писатель вернулся сам, без нового вызова
    for (var tries = 0; tries < 40 && !file.readAsStringSync().contains('правка модели'); tries++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(file.readAsStringSync(), contains('правка модели'));
    expect(await titles(), ['Приложение Kadr']);
  });

  // путь 4 ревью 04.12.2026: новая правка посреди записи обнуляла аренду задачи, и сверка
  // не видела живого писателя
  test('вторая правка посреди записи не снимает защиту: сверка ждёт писателя', () async {
    Future<VaultScan>? scan;
    var hooked = false;
    final slow = VaultWriter(db, root: root, clock: () => now, commit: (temp, target) async {
      await temp.rename(target.path);
      if (hooked || !target.path.endsWith('.md')) return;
      hooked = true;
      await (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Приложение Kadr.\nСделать адаптив под телефон и планшет')));
      scan = reader.reconcile();
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    addTearDown(slow.dispose);
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Приложение Kadr.\nСделать адаптив под телефон')));
    await slow.drain();
    expect((await scan!).conflicts, 0);
    await slow.drain();
    expect(await titles(), ['Приложение Kadr']);
    expect(File(p.join(root.path, 'Приложение Kadr.md')).readAsStringSync(), contains('и планшет'));
  });

  // путь 5: так приходит переезд из синхронизации — заметка не должна побывать в корзине
  test('файл с id переложили снаружи — заметка не в корзине', () async {
    Directory(p.join(root.path, 'Работа')).createSync();
    File(p.join(root.path, 'Приложение Kadr.md')).renameSync(p.join(root.path, 'Работа', 'Приложение Kadr.md'));
    final scan = await reader.reconcile();
    expect(scan.removed, 0);
    expect(await titles(), ['Приложение Kadr']);
  });

  // жалоба хозяина 04.12.2026: «при включённом ИИ правка заметки создаёт её копию». Человек
  // правит заметку, модель тем временем кладёт её в папку; писатель и сверка идут вперемешку,
  // как у окна, «Поделиться» и фоновой задачи
  test('правка и переезд в папку от ИИ разом, писатель и сверка вперемешку — заметка одна', () async {
    final second = VaultWriter(db, root: root, clock: () => now);
    addTearDown(second.dispose);
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'f', name: 'Работа', icon: 'work', shape: 'pill'));
    for (var step = 0; step < 12; step++) {
      final body = 'Приложение Kadr.\nСделать адаптив, шаг $step';
      final edits = [
        (db.update(db.items)..where((t) => t.id.equals('a'))).write(ItemsCompanion(body: Value(body), updatedAt: Value(now.add(Duration(seconds: step))))),
        if (step == 3) (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(folderId: Value('f'), sortedBy: Value(SortedBy.ai))),
        if (step == 7) (db.update(db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(title: Value('Kadr: адаптив'), titleAuto: Value(true))),
      ];
      await Future.wait([...edits, writer.drain(), second.drain(), reader.reconcile(), reader.reconcile()]);
    }
    await writer.drain();
    await reader.reconcile();
    final alive = await (db.select(db.items)..where((t) => t.deletedAt.isNull())).get();
    expect([for (final item in alive) '${item.title} ${item.folderId}'], hasLength(1));
    final files = root.listSync(recursive: true).whereType<File>().map((file) => p.relative(file.path, from: root.path)).where((path) => path.endsWith('.md') && !path.startsWith('.'));
    expect(files, hasLength(1), reason: '$files');
  });
}
