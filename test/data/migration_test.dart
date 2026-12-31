import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';

void main() {
  test('база версии 1 открывается: поля превью добавлены, вещи на месте', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 3);

    // новая база, из которой убраны поля версии 2 — так выглядит база с телефона до обновления
    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.link, title: 'Старая', url: const Value('https://a.b'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropSearch(raw);
    for (final column in ['cover_path', 'preview_text', 'preview_site', 'preview_author', 'duration_seconds', 'preview_at']) {
      raw.execute('ALTER TABLE items DROP COLUMN $column');
    }
    for (final column in ['latitude', 'longitude', 'place_name']) {
      raw.execute('ALTER TABLE items DROP COLUMN $column');
    }
    raw.execute('PRAGMA user_version = 1');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final old = await upgraded.select(upgraded.items).getSingle();
    expect(old.title, 'Старая');
    expect(old.previewAt, isNull);
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(const ItemsCompanion(previewSite: Value('a.b')));
    expect((await upgraded.select(upgraded.items).getSingle()).previewSite, 'a.b');
  });

  test('база версии 2 открывается: у вещей появилось место', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 3);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Старая', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropSearch(raw);
    for (final column in ['latitude', 'longitude', 'place_name']) {
      raw.execute('ALTER TABLE items DROP COLUMN $column');
    }
    raw.execute('PRAGMA user_version = 2');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(
      const ItemsCompanion(latitude: Value(47.02), longitude: Value(28.83), placeName: Value('Кишинёв')),
    );
    final old = await upgraded.select(upgraded.items).getSingle();
    expect(old.title, 'Старая');
    expect(old.placeName, 'Кишинёв');
  });

  test('база версии 3: индекс строится заново, ищется по месту и по «ł»', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 3);

    // индекс версии 3: без места и без замены «ł»
    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.customSelect('SELECT 1').get();
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropSearch(raw);
    const columns = 'title, body, ai_description, transcript, url';
    String values(String row) => columns.split(', ').map((column) => "replace(replace(coalesce($row.$column, ''), 'ё', 'е'), 'Ё', 'Е')").join(', ');
    raw.execute("CREATE VIRTUAL TABLE items_fts USING fts5($columns, content='items', content_rowid='rowid', tokenize='unicode61 remove_diacritics 2')");
    raw.execute('CREATE TRIGGER items_fts_insert AFTER INSERT ON items BEGIN INSERT INTO items_fts(rowid, $columns) VALUES (new.rowid, ${values('new')}); END');
    raw.execute(
      "INSERT INTO items (id, kind, title, body, place_name, sort_state, sorted_by, created_at, updated_at) VALUES "
      "('old', 'note', 'Łódź', '', 'Кишинёв', 'pending', 'none', '${now.toIso8601String()}', '${now.toIso8601String()}')",
    );
    raw.execute('PRAGMA user_version = 3');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect(await upgraded.searchIds('"кишинев"*'), ['old']);
    expect(await upgraded.searchIds('"lodz"*'), ['old']);
    // текст фактов ищется вместе с вещью
    await upgraded.customStatement("UPDATE items SET facts_text = 'договор аренды квартиры' WHERE id = 'old'");
    expect(await upgraded.searchIds('"аренд"*'), ['old']);
    expect(await upgraded.select(upgraded.facts).get(), isEmpty);
  });

  test('v6 → v7: вещи на месте, все вещи и meta:* стоят в очереди записи', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 6);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.folders).insert(FoldersCompanion.insert(id: 'f', name: 'Рецепты', icon: 'folder', shape: 'pill'));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Старая', folderId: const Value('f'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropVault(raw);
    raw.execute('PRAGMA user_version = 6');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect((await upgraded.select(upgraded.items).getSingle()).title, 'Старая');
    final queued = {for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target};
    expect(queued, containsAll(['item:old', 'facts:old', 'meta:folders', 'meta:tags', 'meta:rules', 'meta:links', 'meta:learned', 'meta:canvas']));
  });

  test('v7 → v8: заметки на месте, есть места и напоминание по месту, правка места ставит заметку в очередь', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 6);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Кофе', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropPlaces(raw);
    raw.execute('PRAGMA user_version = 7');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect((await upgraded.select(upgraded.items).getSingle()).title, 'Кофе');
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(const ItemsCompanion(remindPlace: Value(PlaceReminderKind.work)));
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['item:old']);
    await upgraded.into(upgraded.places).insert(PlacesCompanion.insert(id: 'h', kind: PlaceKind.home, name: 'Дом', latitude: 47, longitude: 28, createdAt: now));
    expect(await upgraded.select(upgraded.places).get(), hasLength(1));
  });

  test('v8 → v9: папки на месте без цвета, выбранный цвет пишется и уходит в хранилище', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.folders).insert(FoldersCompanion.insert(id: 'f', name: 'Рецепты', icon: 'folder', shape: 'pill'));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropFolderColor(raw);
    raw.execute('PRAGMA user_version = 8');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final folder = await upgraded.select(upgraded.folders).getSingle();
    expect(folder.name, 'Рецепты');
    expect(folder.color, isNull);
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.folders)..where((t) => t.id.equals('f'))).write(const FoldersCompanion(color: Value('mint')));
    expect((await upgraded.select(upgraded.folders).getSingle()).color, 'mint');
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['meta:folders']);
  });

  test('v9 → v10: ссылки на месте, цитата ставит заметку в очередь, след чтения и проверки — нет', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 7);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.link, title: 'Статья', url: const Value('https://blog.example.com/a'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropArticles(raw);
    raw.execute('PRAGMA user_version = 9');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect(item.goneAt, isNull);
    expect(item.goneKept, isFalse);
    expect(item.readPosition, isNull);
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('a'))).write(ItemsCompanion(readPosition: const Value(0.4), goneAt: Value(now), linkCheckedAt: Value(now)));
    expect(await upgraded.select(upgraded.vaultQueue).get(), isEmpty);
    await upgraded.into(upgraded.highlights).insert(HighlightsCompanion.insert(id: 'h', itemId: 'a', quote: 'вода важнее зёрен', createdAt: now));
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['item:a']);
  });

  test('v10 → v11: папки верхние, перенос папки ставит в очередь заметки её и вложенных', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 8);

    final fresh = AppDatabase(NativeDatabase(file));
    for (final (id, name) in [('home', 'Дом'), ('fix', 'Ремонт'), ('kitchen', 'Кухня')]) {
      await fresh.into(fresh.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: 'folder', shape: 'pill'));
    }
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'tile', kind: ItemKind.note, title: 'Плитка', folderId: const Value('kitchen'), createdAt: now, updatedAt: now));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'other', kind: ItemKind.note, title: 'Другое', folderId: const Value('home'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropNesting(raw);
    raw.execute("CREATE TRIGGER vault_folders_rename AFTER UPDATE OF name ON folders BEGIN SELECT 1; END");
    raw.execute('PRAGMA user_version = 10');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect([for (final folder in await upgraded.select(upgraded.folders).get()) folder.parentId], [null, null, null]);
    await (upgraded.update(upgraded.folders)..where((t) => t.id.equals('kitchen'))).write(const FoldersCompanion(parentId: Value('fix')));
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.folders)..where((t) => t.id.equals('fix'))).write(const FoldersCompanion(parentId: Value('home')));
    expect({for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target}, {'item:tile', 'meta:folders'});
  });

  test('v11 → v12: заметки на месте, правка после перерыва даёт снимок', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 8);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Плитка', body: const Value('Плитка\n20×20'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropHistory(raw);
    raw.execute('PRAGMA user_version = 11');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('a'))).write(ItemsCompanion(body: const Value('Плитка\n30×30'), updatedAt: Value(now.add(const Duration(hours: 1)))));
    expect((await upgraded.select(upgraded.noteVersions).getSingle()).body, 'Плитка\n20×20');
  });

  test('v12 → v13: умные папки идут в .stowa/folders.json, учёт правил по фактам на месте', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 9);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Плитка', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropSmart(raw);
    raw.execute('PRAGMA user_version = 12');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    await upgraded.delete(upgraded.vaultQueue).go();
    await upgraded.into(upgraded.smartFolders).insert(SmartFoldersCompanion.insert(id: 's', name: 'Скрины за неделю', query: 'скрины за неделю', createdAt: now));
    expect({for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target}, {'meta:folders'});
    await upgraded.into(upgraded.ruleHits).insert(RuleHitsCompanion.insert(itemId: 'a', ruleId: 'r'));
    expect(await upgraded.select(upgraded.ruleHits).get(), hasLength(1));
  });

  test('v13 → v14: папки на месте и не скрыты', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.folders).insert(FoldersCompanion.insert(id: 'f', name: 'Дом', icon: 'home', shape: 'gem'));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropHidden(raw);
    raw.execute('PRAGMA user_version = 13');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final folder = await upgraded.select(upgraded.folders).getSingle();
    expect(folder.name, 'Дом');
    expect(folder.hidden, isFalse);
  });

  test('v17 → v18: заметки на месте и не закреплены, закрепление ставит заметку в очередь', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 14);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Пароли', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropPinned(raw);
    raw.execute('PRAGMA user_version = 17');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect((item.title, item.pinnedAt), ('Пароли', null));
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(ItemsCompanion(pinnedAt: Value(now)));
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['item:old']);
  });

  test('v20 → v21: заметки на месте, в уведомлениях ничего не закреплено', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 16);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Сказать маме', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    raw.execute('ALTER TABLE items DROP COLUMN notice_at');
    raw.execute('PRAGMA user_version = 20');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect((item.title, item.noticeAt), ('Сказать маме', null));
  });

  test('v19 → v20: заметки на месте, заголовок считается своим, пока приложение не скажет иначе', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 16);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.image, title: 'закат', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    raw.execute('ALTER TABLE items DROP COLUMN notice_at');
    raw.execute('ALTER TABLE items DROP COLUMN title_auto');
    raw.execute('PRAGMA user_version = 19');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect((item.title, item.titleAuto), ('закат', false));
  });

  test('v25 → v26: заметки на месте, короткого заголовка у старых нет — их файлы не переименуются', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 12, 5);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Купить хлеб', body: const Value('Купить хлеб'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    raw.execute('ALTER TABLE items DROP COLUMN title_short');
    raw.execute('PRAGMA user_version = 25');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect((item.title, item.titleShort), ('Купить хлеб', false));
  });

  test('v27 → v28: прежнее напоминание звенит ровно в срок, отметка с другого устройства подхвачена', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 12, 26);
    final at = DateTime(2026, 12, 28, 12);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Позвонить', createdAt: now, updatedAt: now, reminderAt: Value(at)));
    // телефон поновее уже прислал отметки, а эта версия записала их чужим свойством
    await fresh.into(fresh.items).insert(
      ItemsCompanion.insert(
        id: 'cut',
        kind: ItemKind.note,
        title: 'Стрижка',
        createdAt: now,
        updatedAt: now,
        reminderAt: Value(at),
        properties: const Value('{"Тип":"Дело","remind_before":[60,0]}'),
      ),
    );
    await fresh.customStatement('DELETE FROM vault_queue');
    await fresh.close();
    final raw = sqlite3.open(file.path);
    final trigger = raw.select("SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'vault_items_update'").single['sql'] as String;
    raw.execute('DROP TRIGGER vault_items_update');
    raw.execute('ALTER TABLE items DROP COLUMN remind_before');
    raw.execute('ALTER TABLE items DROP COLUMN remind_again');
    raw.execute(trigger.replaceFirst(' remind_before, remind_again,', ''));
    raw.execute('PRAGMA user_version = 27');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    Future<Item> item(String id) => (upgraded.select(upgraded.items)..where((t) => t.id.equals(id))).getSingle();
    expect(((await item('old')).reminderAt, (await item('old')).remindBefore), (at, null));
    expect(((await item('cut')).remindBefore, (await item('cut')).properties), ('60,0', '{"Тип":"Дело"}'));
    // обновление само файлы не переписывает, а правка отметок ставит заметку в очередь
    expect(await upgraded.select(upgraded.vaultQueue).get(), isEmpty);
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(const ItemsCompanion(remindBefore: Value('60')));
    expect((await upgraded.select(upgraded.vaultQueue).getSingle()).target, 'item:old');
  });

  test('v28 → v29: повтор с другого устройства подхвачен, отметки на месте, правка повтора — в очередь', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 12, 31);
    final at = DateTime(2027, 1, 4, 9);
    const rule = 'FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0';

    final fresh = AppDatabase(NativeDatabase(file));
    ItemsCompanion note(String id, DateTime? at) => ItemsCompanion.insert(
      id: id, kind: ItemKind.note, title: 'Мусор', createdAt: now, updatedAt: now,
      reminderAt: Value(at), remindBefore: const Value('60,0'), properties: const Value('{"remind_repeat":"$rule"}'),
    );
    await fresh.into(fresh.items).insert(note('a', at));
    await fresh.into(fresh.items).insert(note('closed', null));
    await fresh.customStatement('DELETE FROM vault_queue');
    await fresh.close();
    final raw = sqlite3.open(file.path);
    final trigger = raw.select("SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'vault_items_update'").single['sql'] as String;
    raw.execute('DROP TRIGGER vault_items_update');
    raw.execute('ALTER TABLE items DROP COLUMN remind_repeat');
    raw.execute(trigger.replaceFirst(' remind_repeat,', ''));
    raw.execute('PRAGMA user_version = 28');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    Future<Item> item(String id) => (upgraded.select(upgraded.items)..where((t) => t.id.equals(id))).getSingle();
    final a = await item('a');
    expect((a.remindRepeat, a.remindBefore, a.reminderAt), (rule, '60,0', at));
    expect(a.properties, isNot(contains('remind_repeat')));
    // прежняя версия нажала «Готово»: закрыт один раз, дальше — ближайший понедельник
    final closed = await item('closed');
    expect((closed.remindRepeat, closed.reminderAt!.weekday, closed.reminderAt!.isAfter(DateTime.now())), (rule, 1, true));
    expect(await upgraded.select(upgraded.vaultQueue).get(), isEmpty);
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(remindRepeat: Value(null)));
    expect((await upgraded.select(upgraded.vaultQueue).getSingle()).target, 'item:a');
  });

  test('v18 → v19: заметки на месте без файла-холста, правка холста ставит заметку в очередь', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 15);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'План', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropDocument(raw);
    raw.execute('PRAGMA user_version = 18');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect((item.title, item.document), ('План', null));
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(const ItemsCompanion(kind: Value(ItemKind.canvas), document: Value('{"nodes":[],"edges":[]}')));
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['item:old']);
  });

  test('v16 → v17: места на месте без своего вида, свой вид пишется', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 13);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.places).insert(PlacesCompanion.insert(id: 'h', kind: PlaceKind.home, name: 'Дом', latitude: 47.0, longitude: 28.8, createdAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropPlaceLabel(raw);
    raw.execute('PRAGMA user_version = 16');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final home = await upgraded.select(upgraded.places).getSingle();
    expect((home.name, home.kind, home.label, home.icon), ('Дом', PlaceKind.home, null, null));
    await upgraded.into(upgraded.places).insert(
      PlacesCompanion.insert(id: 'c', kind: PlaceKind.other, name: 'English Time', label: const Value('Курсы'), icon: const Value('school'), latitude: 47.0, longitude: 28.8, createdAt: now),
    );
    final course = await (upgraded.select(upgraded.places)..where((t) => t.id.equals('c'))).getSingle();
    expect((course.label, course.icon), ('Курсы', 'school'));
  });

  test('v15 → v16: напоминание дома на месте, своё место и день пишутся и ставят заметку в очередь', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 13);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(
      ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Цветы', remindPlace: const Value(PlaceReminderKind.home), createdAt: now, updatedAt: now),
    );
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropPlaceRef(raw);
    raw.execute('PRAGMA user_version = 15');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect((item.title, item.remindPlace, item.remindPlaceRef, item.remindPlaceDay), ('Цветы', PlaceReminderKind.home, null, null));
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(
      ItemsCompanion(remindPlace: const Value(PlaceReminderKind.place), remindPlaceRef: const Value('sasha'), remindPlaceDay: Value(DateTime(2026, 11, 14))),
    );
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['item:old']);
  });

  test('v14 → v15: заметки на месте, чужих свойств нет, их правка ставит заметку в очередь', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 6);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'old', kind: ItemKind.note, title: 'Дюна', createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropProperties(raw);
    raw.execute('PRAGMA user_version = 14');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final item = await upgraded.select(upgraded.items).getSingle();
    expect(item.title, 'Дюна');
    expect(item.properties, isNull);
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(const ItemsCompanion(properties: Value('{"rating":5}')));
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], ['item:old']);
    // правка другого поля по-прежнему ставит в очередь: триггер пересоздан целым
    await upgraded.delete(upgraded.vaultQueue).go();
    await (upgraded.update(upgraded.items)..where((t) => t.id.equals('old'))).write(const ItemsCompanion(title: Value('Дюна 2')));
    expect([for (final row in await upgraded.select(upgraded.vaultQueue).get()) row.target], contains('item:old'));
  });

  test('v6 → v7: первая строка, которую правка унесла в заголовок, вернулась в текст заметки', () async {
    final dir = Directory.systemTemp.createTempSync('stowa_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stowa.sqlite');
    final now = DateTime(2026, 11, 6);

    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'recipe', kind: ItemKind.note, title: 'Борщ', body: const Value('Свёкла 2 шт'), createdAt: now, updatedAt: now));
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'whole', kind: ItemKind.note, title: 'Плов', body: const Value('Плов\nРис 300 г'), createdAt: now, updatedAt: now));
    // у ссылки заголовок от сайта, в тексте его и не было
    await fresh.into(fresh.items).insert(ItemsCompanion.insert(id: 'link', kind: ItemKind.link, title: 'Кофе в турке', body: const Value('https://coffee.ru/turka'), createdAt: now, updatedAt: now));
    await fresh.close();
    final raw = sqlite3.open(file.path);
    _dropVault(raw);
    raw.execute('PRAGMA user_version = 6');
    raw.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final bodies = {for (final item in await upgraded.select(upgraded.items).get()) item.id: item.body};
    expect(bodies, {'recipe': 'Борщ\nСвёкла 2 шт', 'whole': 'Плов\nРис 300 г', 'link': 'https://coffee.ru/turka'});
  });
}

// версия 10: статьи — цитаты, жива ли ссылка, где остановился читать
// версия 11: папка в папке. Триггер переименования смотрит на parent_id, уходит первым
// версия 15: свойства заметки, которых Stowa не знает. Триггер правки заметки ссылается
// на поле: он снимается и встаёт обратно без него, как стоял в версии 14
// версия 17: заметки ещё не закрепляются. Триггер правки заметки ссылается на поле
void _dropPinned(Database raw) {
  _dropDocument(raw);
  final trigger = raw.select("SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'vault_items_update'").single['sql'] as String;
  raw.execute('DROP TRIGGER vault_items_update');
  raw.execute('ALTER TABLE items DROP COLUMN pinned_at');
  raw.execute(trigger.replaceFirst(' pinned_at,', ''));
}

// версия 18: холстов и баз файлами ещё нет. Триггер правки заметки ссылается на поле
void _dropDocument(Database raw) {
  // версии 19–20: признаков «заголовок дало приложение» и «в уведомлениях» ещё нет; триггеры на них не смотрят
  raw.execute('ALTER TABLE items DROP COLUMN notice_at');
  raw.execute('ALTER TABLE items DROP COLUMN title_auto');
  final trigger = raw.select("SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'vault_items_update'").single['sql'] as String;
  raw.execute('DROP TRIGGER vault_items_update');
  raw.execute('ALTER TABLE items DROP COLUMN document');
  raw.execute(trigger.replaceFirst(' document,', ''));
}

// версия 16: у места ещё нет своего вида
void _dropPlaceLabel(Database raw) {
  _dropPinned(raw);
  raw.execute('ALTER TABLE places DROP COLUMN label');
  raw.execute('ALTER TABLE places DROP COLUMN icon');
}

// версия 15: у напоминания по месту ещё нет своего места и дня
void _dropPlaceRef(Database raw) {
  _dropPlaceLabel(raw);
  final trigger = raw.select("SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'vault_items_update'").single['sql'] as String;
  raw.execute('DROP TRIGGER vault_items_update');
  raw.execute('ALTER TABLE items DROP COLUMN remind_place_ref');
  raw.execute('ALTER TABLE items DROP COLUMN remind_place_day');
  raw.execute(trigger.replaceFirst(' remind_place_ref, remind_place_day,', ''));
}

void _dropProperties(Database raw) {
  _dropPlaceRef(raw);
  final trigger = raw.select("SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'vault_items_update'").single['sql'] as String;
  raw.execute('DROP TRIGGER vault_items_update');
  raw.execute('ALTER TABLE items DROP COLUMN properties');
  raw.execute(trigger.replaceFirst(' properties,', ''));
}

// версия 14: скрытые папки
void _dropHidden(Database raw) {
  _dropProperties(raw);
  raw.execute('ALTER TABLE folders DROP COLUMN hidden');
}

// версия 13: умные папки и учёт правил по фактам
void _dropSmart(Database raw) {
  _dropHidden(raw);
  for (final event in ['insert', 'update', 'delete']) {
    raw.execute('DROP TRIGGER IF EXISTS vault_smart_folders_${event}_meta');
  }
  raw.execute('DROP TABLE IF EXISTS smart_folders');
  raw.execute('DROP TABLE IF EXISTS rule_hits');
}

// версия 12: история правок
void _dropHistory(Database raw) {
  _dropSmart(raw);
  for (final trigger in ['items_history', 'items_history_purge', 'vault_note_versions_insert', 'vault_note_versions_delete']) {
    raw.execute('DROP TRIGGER IF EXISTS $trigger');
  }
  raw.execute('DROP TABLE IF EXISTS note_versions');
}

void _dropNesting(Database raw) {
  _dropHistory(raw);
  raw.execute('DROP TRIGGER IF EXISTS vault_folders_rename');
  raw.execute('ALTER TABLE folders DROP COLUMN parent_id');
}

void _dropArticles(Database raw) {
  _dropNesting(raw);
  for (final row in raw.select("SELECT name FROM sqlite_master WHERE type = 'trigger' AND name LIKE 'vault_highlights_%'")) {
    raw.execute('DROP TRIGGER ${row['name']}');
  }
  raw.execute('DROP TABLE IF EXISTS highlights');
  for (final column in ['gone_at', 'gone_kept', 'link_checked_at', 'read_position']) {
    raw.execute('ALTER TABLE items DROP COLUMN $column');
  }
}

// версия 9: цвет папки
void _dropFolderColor(Database raw) {
  _dropArticles(raw);
  raw.execute('ALTER TABLE folders DROP COLUMN color');
}

// версия 8: открыта ли заметка, напоминание по месту и места. Триггер правки заметки
// ссылается на поля — без него их можно убрать, миграция ставит его заново
void _dropPlaces(Database raw) {
  _dropFolderColor(raw);
  for (final row in raw.select("SELECT name FROM sqlite_master WHERE type = 'trigger' AND (name LIKE 'vault_places_%' OR name = 'vault_items_update')")) {
    raw.execute('DROP TRIGGER ${row['name']}');
  }
  for (final column in ['opened_at', 'remind_place', 'remind_latitude', 'remind_longitude', 'remind_place_name']) {
    raw.execute('ALTER TABLE items DROP COLUMN $column');
  }
  raw.execute('DROP TABLE IF EXISTS places');
}

// очередь хранилища и её триггеры появились в версии 7
void _dropVault(Database raw) {
  _dropPlaces(raw);
  for (final row in raw.select("SELECT name FROM sqlite_master WHERE type = 'trigger' AND name LIKE 'vault_%'")) {
    raw.execute('DROP TRIGGER ${row['name']}');
  }
  for (final table in ['vault_queue', 'vault_files', 'vault_flags']) {
    raw.execute('DROP TABLE IF EXISTS $table');
  }
}

// триггеры индекса ссылаются на поля: без них поля можно убрать, а миграция строит индекс заново.
// Заодно убирается то, чего до версии 6 не было: факты и их текст
void _dropSearch(Database raw) {
  _dropVault(raw);
  for (final trigger in ['items_fts_insert', 'items_fts_delete', 'items_fts_update']) {
    raw.execute('DROP TRIGGER IF EXISTS $trigger');
  }
  raw.execute('DROP TABLE IF EXISTS items_fts');
  raw.execute('DROP TABLE IF EXISTS facts');
  raw.execute('DROP TABLE IF EXISTS extractor_runs');
  raw.execute('ALTER TABLE items DROP COLUMN facts_text');

}
