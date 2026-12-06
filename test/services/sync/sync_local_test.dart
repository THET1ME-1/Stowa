import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/facts/extractors.dart';
import 'package:stowa/services/facts/facts_pipeline.dart';
import 'package:stowa/services/sync/sync_crypto.dart';
import 'package:stowa/services/sync/sync_db_state.dart';
import 'package:stowa/services/sync/sync_disk.dart';
import 'package:stowa/services/sync/sync_engine.dart';
import 'package:stowa/services/sync/sync_progress.dart';
import 'package:stowa/services/vault/vault_reader.dart';
import 'package:stowa/services/vault/vault_sync.dart';
import 'package:stowa/services/vault/vault_writer.dart';

import 'fakes.dart';

/// Телефон: своя база, своя папка хранилища, общий сервер и ключ.
class Phone {
  Phone(FakeRemote remote, VaultKey key) {
    reader = VaultReader(db, root: root, clock: DateTime.now);
    // как в SyncService: незаписанная правка не затирается, пришедшее — в базу до отправки
    engine = SyncEngine(
      vault: DiskSyncFiles(root),
      remote: remote,
      state: DbSyncState(db),
      key: key,
      exclusive: reader.exclusively,
      unsaved: reader.hasUnsavedEdit,
      afterPull: (received) async {
        await reader.restoreSynced(received, meta: true);
        await reader.reconcile();
        await reader.restoreSynced(received, meta: false);
      },
      onProgress: steps.add,
    );
    vault = VaultSync(
      reader: reader,
      writer: VaultWriter(db, root: root, clock: DateTime.now),
      remote: () async {
        last = await engine.sync();
        return last!.received;
      },
      onProgress: steps.add,
    );
  }

  final db = AppDatabase.memory();
  final root = Directory.systemTemp.createTempSync('stowa_sync_phone');
  late final VaultReader reader;
  late final SyncEngine engine;
  late final VaultSync vault;
  SyncReport? last;

  /// Ход полного прохода, как его видит экран; null — проход кончился.
  final steps = <SyncProgress?>[];

  Future<Item?> byTitle(String title) => (db.select(db.items)..where((t) => t.title.equals(title))).getSingleOrNull();

  Future<void> dispose() async {
    await db.close();
    root.deleteSync(recursive: true);
  }
}

void main() {
  late FakeRemote remote;
  late VaultKey key;
  late Phone a, b;

  setUp(() {
    remote = FakeRemote();
    key = VaultKey.generate();
    a = Phone(remote, key);
    b = Phone(remote, key);
  });

  tearDown(() async {
    await a.dispose();
    await b.dispose();
  });

  test('полный проход идёт этапами: папка, приём, отправка, заметки — и гаснет в конце', () async {
    final now = DateTime.now();
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Идеи', body: const Value('Идеи\nс первого телефона'), createdAt: now, updatedAt: now));
    await a.vault.run();
    await b.vault.run();
    final stages = <SyncStage>[];
    for (final step in b.steps.whereType<SyncProgress>()) {
      if (stages.isEmpty || stages.last != step.stage) stages.add(step.stage);
    }
    expect(stages, [SyncStage.folder, SyncStage.receive, SyncStage.send, SyncStage.place]);
    final placed = b.steps.whereType<SyncProgress>().lastWhere((step) => step.stage == SyncStage.place);
    expect(placed.done, placed.total);
    expect(b.steps.last, isNull);
    // своё ушло, а принимать на первом телефоне нечего: раскладки нет
    expect(a.steps.whereType<SyncProgress>().map((step) => step.stage).toSet(), {SyncStage.folder, SyncStage.receive, SyncStage.send});
  });

  test('заметка с одного телефона появляется в базе другого, правка возвращается', () async {
    final now = DateTime.now();
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Идеи', body: const Value('Идеи\nс первого телефона'), createdAt: now, updatedAt: now));
    await a.vault.run();
    expect(a.last!.error, isNull);
    expect(a.last!.pushed, greaterThan(0));

    await b.vault.run();
    final there = await b.byTitle('Идеи');
    expect(there, isNotNull);
    expect(there!.body, contains('с первого телефона'));
    expect(File(p.join(b.root.path, 'Идеи.md')).existsSync(), isTrue);

    // правка на втором телефоне: в базе, писатель кладёт в файл, движок отправляет
    await (b.db.update(b.db.items)..where((t) => t.id.equals(there.id))).write(ItemsCompanion(body: const Value('Идеи\nправка со второго'), updatedAt: Value(DateTime.now())));
    await b.vault.run();
    await a.vault.run();
    expect((await a.byTitle('Идеи'))!.body, contains('правка со второго'));
    expect(File(p.join(a.root.path, 'Идеи.md')).readAsStringSync(), contains('правка со второго'));
  });

  // жалоба хозяина 04.12.2026: «при включённом ИИ правка заметки создаёт её копию»
  for (final (name, change) in [
    ('ИИ переложил заметку в папку', (Phone phone, String id) async {
      final now = DateTime.now();
      await phone.db.into(phone.db.folders).insert(FoldersCompanion.insert(id: 'f1', name: 'Покупки', icon: 'shopping_cart', shape: 'pill'));
      await (phone.db.update(phone.db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(folderId: const Value('f1'), sortedBy: const Value(SortedBy.ai), updatedAt: Value(now)));
    }),
    ('правка первой строки сменила заголовок', (Phone phone, String id) async {
      await (phone.db.update(phone.db.items)..where((t) => t.id.equals(id))).write(ItemsCompanion(title: const Value('Купить молоко и хлеб'), body: const Value('Купить молоко и хлеб\nпо дороге'), updatedAt: Value(DateTime.now())));
    }),
  ]) {
    test('$name на одном телефоне — на другом та же одна заметка, без копии', () async {
      final now = DateTime.now();
      await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Купить молоко', body: const Value('Купить молоко\nпо дороге'), createdAt: now, updatedAt: now));
      await a.vault.run();
      await b.vault.run();
      await change(a, 'n1');
      await a.vault.run();
      // на втором телефоне приём идёт фоновой задачей, а окно в это время сверяет папку
      final receiving = b.engine.sync();
      var done = false;
      receiving.whenComplete(() => done = true).ignore();
      while (!done) {
        await b.reader.reconcile();
      }
      await receiving;
      for (var round = 0; round < 3; round++) {
        await a.vault.run();
        await b.vault.run();
      }
      for (final phone in [a, b]) {
        final alive = await (phone.db.select(phone.db.items)..where((t) => t.deletedAt.isNull())).get();
        expect([for (final item in alive) '${item.id} ${item.title} ${item.folderId}'], hasLength(1), reason: phone == a ? 'первый' : 'второй');
        final files = Directory(phone.root.path).listSync(recursive: true).whereType<File>().map((file) => p.relative(file.path, from: phone.root.path)).where((path) => path.endsWith('.md') && !path.startsWith('.'));
        expect(files, hasLength(1), reason: '${phone == a ? 'первый' : 'второй'}: $files');
      }
    });
  }

  // путь копий, найденный 04.12.2026: переезд файла на одном телефоне и правка той же заметки
  // на другом — запоздалая ревизия старого пути ложилась рядом, сверка заводила вторую заметку
  for (final first in ['правка', 'переезд']) {
    test('ИИ переложил заметку на одном телефоне, на другом её правили ($first уходит первой) — заметка одна', () async {
      final now = DateTime.now();
      await a.db.into(a.db.folders).insert(FoldersCompanion.insert(id: 'f1', name: 'Покупки', icon: 'shopping_cart', shape: 'pill'));
      await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Купить молоко', body: const Value('Купить молоко\nпо дороге'), createdAt: now, updatedAt: now));
      for (var round = 0; round < 2; round++) {
        await a.vault.run();
        await b.vault.run();
      }
      await (b.db.update(b.db.items)..where((t) => t.id.equals('n1'))).write(ItemsCompanion(body: const Value('Купить молоко\nпо дороге\nи хлеб'), updatedAt: Value(DateTime.now())));
      await (a.db.update(a.db.items)..where((t) => t.id.equals('n1'))).write(const ItemsCompanion(folderId: Value('f1'), sortedBy: Value(SortedBy.ai), sortState: Value(SortState.sorted)));
      for (final phone in first == 'правка' ? [b, a] : [a, b]) {
        await phone.vault.run();
      }
      for (var round = 0; round < 4; round++) {
        await a.vault.run();
        await b.vault.run();
      }
      for (final phone in [a, b]) {
        final who = phone == a ? 'первый' : 'второй';
        final alive = await (phone.db.select(phone.db.items)..where((t) => t.deletedAt.isNull())).get();
        expect([for (final item in alive) '${item.id} ${item.folderId}'], ['n1 f1'], reason: who);
        expect(alive.single.body, contains('и хлеб'), reason: who);
        final files = Directory(phone.root.path).listSync(recursive: true).whereType<File>().map((file) => p.relative(file.path, from: phone.root.path)).where((path) => path.endsWith('.md') && !path.startsWith('.'));
        expect(files, ['Покупки/Купить молоко.md'], reason: who);
      }
    });
  }

  test('правка легла в базу, пока проход нёс ту же заметку, — копии «(Stowa)» нет, правка цела', () async {
    final now = DateTime.now();
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Купить молоко', body: const Value('Купить молоко\nпо дороге'), createdAt: now, updatedAt: now));
    await a.vault.run();
    await b.vault.run();
    await a.db.into(a.db.tags).insert(TagsCompanion.insert(id: 't1', name: 'покупки', createdAt: now));
    await a.db.into(a.db.itemTags).insert(ItemTagsCompanion.insert(itemId: 'n1', tagId: 't1', source: TagSource.ai));
    await a.vault.run();
    expect((await b.engine.sync()).received, isNotEmpty);
    await (b.db.update(b.db.items)..where((t) => t.id.equals('n1'))).write(ItemsCompanion(body: const Value('Купить молоко\nпо дороге\nи хлеб'), updatedAt: Value(DateTime.now())));
    for (var round = 0; round < 4; round++) {
      await b.vault.run();
      await a.vault.run();
    }
    for (final phone in [a, b]) {
      final who = phone == a ? 'первый' : 'второй';
      final alive = await (phone.db.select(phone.db.items)..where((t) => t.deletedAt.isNull())).get();
      expect(alive, hasLength(1), reason: who);
      expect(alive.single.body, contains('и хлеб'), reason: who);
      expect(await (phone.db.select(phone.db.tags)..where((t) => t.name.equals('конфликт'))).get(), isEmpty, reason: who);
    }
  });

  test('два телефона: метки и заметка из Obsidian доезжают до баз, потом телефоны затихают', () async {
    final now = DateTime.now();
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Список', body: const Value('Список'), createdAt: now, updatedAt: now));
    await a.db.into(a.db.tags).insert(TagsCompanion.insert(id: 't-a', name: 'дом', createdAt: now));
    await a.vault.run();
    await b.vault.run();
    // метка первого — в базе второго; второй заводит свою и кладёт заметку из Obsidian
    expect((await b.db.select(b.db.tags).get()).map((t) => t.name), contains('дом'));
    await b.db.into(b.db.tags).insert(TagsCompanion.insert(id: 't-b', name: 'работа', createdAt: now));
    File(p.join(b.root.path, 'Из Obsidian.md')).writeAsStringSync('Купить хлеб\n');
    await b.vault.run();
    await a.vault.run();
    expect((await a.db.select(a.db.tags).get()).map((t) => t.name).toSet(), {'дом', 'работа'});
    expect(await a.byTitle('Из Obsidian'), isNotNull);
    expect((await b.db.select(b.db.tags).get()).map((t) => t.name).toSet(), {'дом', 'работа'});

    // ещё круги, пока всё не разойдётся, и два последних — без единого файла туда и обратно
    for (var round = 0; round < 3; round++) {
      await a.vault.run();
      await b.vault.run();
    }
    for (var round = 0; round < 2; round++) {
      for (final phone in [a, b]) {
        await phone.vault.run();
        expect(phone.last!.pushed + phone.last!.received.length, 0, reason: 'круг $round: ${phone.last}');
      }
    }
    // временные файлы движка и писателя не уезжают и не остаются
    for (final phone in [a, b]) {
      final names = Directory(phone.root.path).listSync(recursive: true).map((e) => p.basename(e.path));
      expect(names.where((n) => n.endsWith('.tmp')), isEmpty);
    }
  });

  // журнал сервера 06.12.2026: при каждом открытии сайта 12 файлов перезаписывались сайтом и
  // тут же телефоном, версии телефона длиннее на 3–6 байт. Пришедшие факты второе устройство
  // считало устаревшими и разбирало заметку заново: отметка разбора у устройств своя
  // (время правки с микросекундами против миллисекунд в файле, номера вложений)
  test('два телефона разбирают заметки — факты не ездят туда-обратно', () async {
    final now = DateTime(2026, 12, 6, 20, 15, 42, 615, 123);
    // заметка с номером телефона в тексте: правило текста добывает факт
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Сантехник', body: const Value('Сантехник\n+373 69 123 456'), createdAt: now, updatedAt: now));
    // заметка с текстовым вложением: правило файлов добывает его текст
    Directory(p.join(a.root.path, 'Список')).createSync(recursive: true);
    final list = File(p.join(a.root.path, 'Список', 'покупки.txt'))..writeAsStringSync('молоко хлеб сыр');
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n2', kind: ItemKind.note, title: 'Список', body: const Value('Список\nна выходные'), createdAt: now, updatedAt: now));
    await a.db.into(a.db.attachments).insert(AttachmentsCompanion.insert(id: 'att-a', itemId: 'n2', path: 'Список/покупки.txt', mime: 'text/plain', size: list.lengthSync()));

    FactsPipeline pipeline(Phone phone) => FactsPipeline(phone.db, filesRoot: phone.root, clock: DateTime.now, extractors: [TextExtractor(), FileTextExtractor()]);
    // каждый телефон: разбор, потом проход синхронизации — как приложение
    Future<void> turn(Phone phone) async {
      await pipeline(phone).sweep();
      await phone.vault.run();
    }

    for (var round = 0; round < 3; round++) {
      await turn(a);
      await turn(b);
    }
    expect(await b.db.select(b.db.facts).get(), isNotEmpty, reason: 'факты дошли до второго');
    // дальше — тишина: никто не разбирает заново и не шлёт факты обратно
    for (var round = 0; round < 2; round++) {
      for (final phone in [a, b]) {
        await turn(phone);
        expect(phone.last!.pushed + phone.last!.received.length, 0, reason: 'круг $round: ${phone.last}');
      }
    }
  });

  test('файл с именем в 248 байт доезжает: временный файл приёма не длиннее предела', () async {
    const name = 'Семинар №1. Морально-этические основы профессиональной деятельности. Предпосылки возникновения этики. Моральная концепция буддизма.md';
    File(p.join(a.root.path, name)).writeAsStringSync('конспект\n');
    await a.vault.run();
    await b.vault.run();
    expect(b.last!.error, isNull);
    expect(File(p.join(b.root.path, name)).readAsStringSync(), contains('конспект'));
  });

  test('схема 21 → 22: таблицы синхронизации появляются, данные на месте', () async {
    final file = File(p.join(a.root.path, '..', 'migrate_${DateTime.now().microsecondsSinceEpoch}.db'));
    addTearDown(() {
      if (file.existsSync()) file.deleteSync();
    });
    final old = AppDatabase(NativeDatabase(file));
    final now = DateTime.now();
    await old.into(old.items).insert(ItemsCompanion.insert(id: 'x', kind: ItemKind.note, title: 'Старая', body: const Value('Старая'), createdAt: now, updatedAt: now));
    // как будто база осталась от версии со схемой 21
    await old.customStatement('DROP TABLE sync_entries');
    await old.customStatement('DROP TABLE sync_shadows');
    await old.customStatement('PRAGMA user_version = 21');
    await old.close();
    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect((await upgraded.select(upgraded.items).getSingle()).title, 'Старая');
    await upgraded.into(upgraded.syncEntries).insert(SyncEntriesCompanion.insert(file: 'f', path: 'a.md', rev: 1, hash: 'h', size: 1, mtime: 1));
    await upgraded.into(upgraded.syncShadows).insert(SyncShadowsCompanion.insert(file: 'f', body: 'текст'));
    expect(await upgraded.select(upgraded.syncEntries).get(), hasLength(1));
  });

  test('после выхода память синхронизации стирается: следующий вход идёт как первый', () async {
    final now = DateTime.now();
    await a.db.into(a.db.items).insert(ItemsCompanion.insert(id: 'n1', kind: ItemKind.note, title: 'Идеи', body: const Value('Идеи'), createdAt: now, updatedAt: now));
    // курсор сдвигается при приёме: второй проход забирает своё же эхо
    await a.vault.run();
    await a.vault.run();
    final state = DbSyncState(a.db);
    expect(await state.cursor(), greaterThan(0));
    expect(await state.files(), isNotEmpty);
    await state.clear();
    expect(await state.cursor(), 0);
    expect(await state.files(), isEmpty);
  });
}
