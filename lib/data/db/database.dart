import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import '../../domain/item_title.dart';
import '../../domain/models.dart';
import '../../domain/recurrence.dart';
import '../../domain/reminder_leads.dart' show packLeads;
import '../../domain/vault_note.dart' show packVaultProperties, readRemindAgain, readRemindBefore, unpackVaultProperties;
import 'raw_open.dart' if (dart.library.js_interop) 'raw_open_web.dart';
import 'tables.dart';

part 'database.g.dart';

// поля, которые ищутся
const _ftsColumns = 'title, body, ai_description, transcript, url, place_name, facts_text';
const _ftsSource = ['title', 'body', 'ai_description', 'transcript', 'url', 'place_name', 'facts_text'];

// unicode61 снимает знаки с латиницы, но не трогает «ё» и польскую «ł»: их индекс
// получает уже заменёнными; NULL — пустая строка, одинаково при записи и при удалении
const _ftsSwaps = [('ё', 'е'), ('Ё', 'Е'), ('ł', 'l'), ('Ł', 'L')];

String _ftsValue(String expression) => _ftsSwaps.fold("coalesce($expression, '')", (value, swap) => "replace($value, '${swap.$1}', '${swap.$2}')");

String _ftsValues(String row) => _ftsSource.map((column) => _ftsValue('$row.$column')).join(', ');

final _ftsNew = _ftsValues('new');
final _ftsOld = _ftsValues('old');

/// Запрос к индексу с теми же заменами, что и в самом индексе.
String normalizeSearchText(String text) => _ftsSwaps.fold(text, (value, swap) => value.replaceAll(swap.$1, swap.$2));

// поля вещи, которые идут в файл хранилища: их правка ставит вещь в очередь записи
const _vaultItemColumns =
    'kind, title, body, url, folder_id, sorted_by, cover_path, preview_text, preview_site, preview_author, '
    'duration_seconds, latitude, longitude, place_name, reminder_at, remind_before, remind_again, remind_repeat, remind_place, remind_latitude, remind_longitude, remind_place_name, remind_place_ref, remind_place_day, properties, '
    'pinned_at, document, deleted_at, created_at, updated_at';

// всё, что пишется в .stowa/*.json: таблица → цель очереди
const _vaultMetaTables = {
  'folders': 'meta:folders',
  'smart_folders': 'meta:folders',
  'tags': 'meta:tags',
  'rules': 'meta:rules',
  'links': 'meta:links',
  'word_stats': 'meta:learned',
  'corrections': 'meta:learned',
  'canvas_positions': 'meta:canvas',
  'places': 'meta:places',
};

const _vaultMetaTargets = ['meta:folders', 'meta:tags', 'meta:rules', 'meta:links', 'meta:learned', 'meta:canvas', 'meta:places'];

const _notImporting = "NOT EXISTS (SELECT 1 FROM vault_flags WHERE name = 'importing')";

// новая просьба поверх старой поднимает версию; аренду не трогает: писатель, который пишет
// эту задачу, держит её до конца записи и отпускает сам. Снятая аренда прятала живого
// писателя от сверки (копия «(Stowa)») и отдавала задачу второму писателю («… 2.md»)
const _vaultUpsert = 'ON CONFLICT(target) DO UPDATE SET version = version + 1';

String _vaultEnqueue(String target) => 'INSERT INTO vault_queue (target) VALUES ($target) $_vaultUpsert;';

@DriftDatabase(
  tables: [
    Items,
    Attachments,
    FileJobs,
    Facts,
    ExtractorRuns,
    Folders,
    Tags,
    ItemTags,
    Rules,
    Links,
    AiJobs,
    AiLog,
    WordStats,
    Corrections,
    CanvasPositions,
    VaultQueue,
    VaultFiles,
    VaultFlags,
    Places,
    Highlights,
    NoteVersions,
    SmartFolders,
    RuleHits,
    SyncEntries,
    SyncShadows,
  ],
)
class AppDatabase extends _$AppDatabase {
  // одна база на процесс: кнопки уведомлений пишут из фонового Dart, и ленты приложения это видят
  // на iPhone «Документы» видны в «Файлах» и заняты хранилищем, на компьютере это «Документы»
  // человека: там база лежит в папке данных приложения (Linux — ~/.local/share/app.stowa).
  // На Android место прежнее: там живые установки
  // у каждого хранилища своя база: [name] — `vault_db` из настроек, у первого хранилища `stowa`
  AppDatabase([QueryExecutor? executor, String name = 'stowa'])
    : super(
        executor ??
            driftDatabase(
              name: name,
              native: DriftNativeOptions(shareAcrossIsolates: true, databaseDirectory: !kIsWeb && !Platform.isAndroid ? getApplicationSupportDirectory : null),
              // в браузере — SQLite на WebAssembly в личной папке сайта (OPFS); файлы
              // выпуска drift лежат в web/, их версия — в web/README.md
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
                onResult: (result) => webDatabaseMode = result.chosenImplementation.name,
              ),
            ),
      );

  /// Как браузер хранит базу: `opfsLocks` и `opfsShared` — надёжно на диске,
  /// `sharedIndexedDb` и `inMemory` — правка может потеряться. На телефоне пусто.
  static String? webDatabaseMode;

  /// База хранилища [name] на диске.
  AppDatabase.named(String name) : this(null, name);

  /// База в памяти для тестов. Стримы закрываются сразу: иначе drift ждёт
  /// оборот цикла событий, а часы теста поддельные, и закрытие виснет.
  AppDatabase.memory() : super(DatabaseConnection(memoryExecutor(), closeStreamsSynchronously: true));

  /// Версия схемы. Её же сверяют вкладка и боковая панель браузера: разные сборки к одной
  /// базе не подключаются.
  static const schema = 29;

  @override
  int get schemaVersion => schema;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createSearch();
      await _createFactIndexes();
      await _createVaultTriggers();
      await _createHistory();
    },
    onUpgrade: (migrator, from, to) async {
      // 2: превью ссылок и роликов
      if (from < 2) {
        for (final column in [items.coverPath, items.previewText, items.previewSite, items.previewAuthor, items.durationSeconds, items.previewAt]) {
          await migrator.addColumn(items, column);
        }
      }
      // 3: где вещь сохранена
      if (from < 3) {
        for (final column in [items.latitude, items.longitude, items.placeName]) {
          await migrator.addColumn(items, column);
        }
      }
      // 5: очередь файлов, которые ещё копируются
      if (from < 5) await migrator.createTable(fileJobs);
      // 6: факты извлекателей; их текст ищется вместе с вещью
      if (from < 6) {
        await migrator.addColumn(items, items.factsText);
        await migrator.createTable(facts);
        await migrator.createTable(extractorRuns);
        await _createFactIndexes();
      }
      // 4 и 6: индекс поиска строится заново — место, «ł» как «l», текст фактов
      if (from < 6) {
        for (final trigger in ['items_fts_insert', 'items_fts_delete', 'items_fts_update']) {
          await customStatement('DROP TRIGGER IF EXISTS $trigger');
        }
        await customStatement('DROP TABLE IF EXISTS items_fts');
        await _createSearch();
        await customStatement('INSERT INTO items_fts(rowid, $_ftsColumns) SELECT rowid, ${_ftsValues('items')} FROM items');
      }
      // 8: открыта ли заметка, напоминание по месту и места. До очереди хранилища: у базы
      // старше 7 её триггеры ставятся ниже и уже ссылаются на эти поля и таблицу
      if (from < 8) {
        for (final column in <GeneratedColumn<Object>>[items.openedAt, items.remindPlace, items.remindLatitude, items.remindLongitude, items.remindPlaceName]) {
          await migrator.addColumn(items, column);
        }
        await migrator.createTable(places);
      }
      // 17: свой вид места. Базе младше 8 таблицу уже создал переход на места — с этими полями
      if (from >= 8 && from < 17) {
        await migrator.addColumn(places, places.label);
        await migrator.addColumn(places, places.icon);
      }
      // 11: папка в папке. До очереди хранилища: её триггер переименования смотрит на parent_id
      if (from < 11) await migrator.addColumn(folders, folders.parentId);
      // 12: история правок. Таблица до очереди хранилища: та ставит в очередь и историю
      if (from < 12) await migrator.createTable(noteVersions);
      // 15: свойства заметки, которых Stowa не знает. До очереди хранилища: её триггер смотрит на поле
      if (from < 15) await migrator.addColumn(items, items.properties);
      // 16: напоминание у своего места и в свой день. До очереди хранилища: её триггер смотрит на поля
      if (from < 16) {
        await migrator.addColumn(items, items.remindPlaceRef);
        await migrator.addColumn(items, items.remindPlaceDay);
      }
      // 18: закреплённые заметки. До очереди хранилища: её триггер смотрит на поле
      if (from < 18) await migrator.addColumn(items, items.pinnedAt);
      if (from < 19) await migrator.addColumn(items, items.document);
      // 20: заголовок дало приложение — голый файл им не переименовывается
      if (from < 20) await migrator.addColumn(items, items.titleAuto);
      // заметка, закреплённая в уведомлениях (16.11.2026)
      if (from < 21) await migrator.addColumn(items, items.noticeAt);
      // синхронизация через сервер (17.11.2026)
      if (from < 22) {
        await migrator.createTable(syncEntries);
        await migrator.createTable(syncShadows);
      }
      // 23 заводила таблицу ключей «По ссылке» (28.11.2026); с 24 ключ живёт на сервере под ключом хранилища
      if (from < 24) await customStatement('DROP TABLE IF EXISTS share_links');
      // 25: новая просьба в очереди хранилища больше не снимает аренду писателя
      if (from >= 7 && from < 25) await _keepWriterLease();
      // 26: короткий заголовок придумало приложение — модель может его заменить. Старым заметкам
      // ложь: открытие не переименовывает файлы
      if (from < 26 && !await _hasColumn('items', 'title_short')) await migrator.addColumn(items, items.titleShort);
      // 27: отпечаток содержимого файла — время файла меняет не только правка
      if (from >= 7 && from < 27 && !await _hasColumn('vault_files', 'hash')) await migrator.addColumn(vaultFiles, vaultFiles.hash);
      // 28: напоминание заранее, 29: повтор. До очереди хранилища: её триггер смотрит на поля
      if (from < 29) {
        for (final column in <GeneratedColumn<Object>>[items.remindBefore, items.remindAgain, items.remindRepeat]) {
          if (!await _hasColumn('items', column.name)) await migrator.addColumn(items, column);
        }
      }
      // 7: хранилище файлами — очередь записи, карта файлов; всё уже накопленное ждёт выгрузки
      if (from < 7) {
        // до очереди: файлы хранилища сразу пишутся с целым текстом
        await _restoreTitleLines();
        await migrator.createTable(vaultQueue);
        await migrator.createTable(vaultFiles);
        await migrator.createTable(vaultFlags);
        // триггеры очереди ставятся и на цитаты (v10) и умные папки (v13): таблицы нужны до них
        await migrator.createTable(highlights);
        await migrator.createTable(smartFolders);
        await _createVaultTriggers();
        await enqueueWholeVault();
      }
      // 8, 15, 16, 18, 19, 28 и 29 у базы с очередью: триггер правки заметки знает новые поля
      if (from >= 7 && from < 29) {
        await customStatement('DROP TRIGGER IF EXISTS vault_items_update');
        await _liftRemindProperties();
        await customStatement("CREATE TRIGGER vault_items_update AFTER UPDATE OF $_vaultItemColumns ON items WHEN $_notImporting BEGIN ${_vaultEnqueue("'item:' || new.id")} END");
      }
      // 8 у базы с очередью: места — свой meta:places
      if (from == 7) {
        for (final event in ['INSERT', 'UPDATE', 'DELETE']) {
          await customStatement("CREATE TRIGGER vault_places_${event.toLowerCase()}_meta AFTER $event ON places WHEN $_notImporting BEGIN ${_vaultEnqueue("'meta:places'")} END");
        }
      }
      // 9: цвет папки
      if (from < 9) await migrator.addColumn(folders, folders.color);
      // 10: статьи — цитаты, жива ли ссылка, где остановился читать
      if (from < 10) {
        for (final column in <GeneratedColumn<Object>>[items.goneAt, items.goneKept, items.linkCheckedAt, items.readPosition]) {
          await migrator.addColumn(items, column);
        }
        // базе младше 7 таблицу и её триггеры уже поставил переход на очередь хранилища
        if (from >= 7) {
          await migrator.createTable(highlights);
          await _createChildTriggers('highlights', 'item:');
        }
      }
      // 11 у базы с очередью: переименование и перенос папки двигают и заметки вложенных
      if (from >= 7 && from < 11) {
        await customStatement('DROP TRIGGER IF EXISTS vault_folders_rename');
        await _createFolderMoveTrigger();
      }
      // 12: триггеры истории последними: они пишут в очередь хранилища
      if (from < 12) await _createHistory();
      // 13: умные папки и учёт правил по фактам; у базы с очередью — триггеры умных папок
      if (from < 13) {
        await migrator.createTable(ruleHits);
        // базе младше 7 таблицу и её триггеры уже поставил переход на очередь хранилища
        if (from >= 7) {
          await migrator.createTable(smartFolders);
          for (final event in ['INSERT', 'UPDATE', 'DELETE']) {
            await customStatement(
              "CREATE TRIGGER vault_smart_folders_${event.toLowerCase()}_meta AFTER $event ON smart_folders WHEN $_notImporting BEGIN ${_vaultEnqueue("'meta:folders'")} END",
            );
          }
        }
      }
      // 14: скрытые папки
      if (from < 14) await migrator.addColumn(folders, folders.hidden);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _createLookupIndexes();
    },
  );

  // частые выборки: первое вложение заметки (в каждой карточке ленты), заметки папки и заметки
  // тега (счётчики). Без индекса каждая перебирала всю таблицу на каждую строку: на хранилище
  // в две тысячи заметок запрос ленты обходил миллионы строк. Ставятся при каждом открытии
  // (`IF NOT EXISTS`), чтобы появиться и в уже стоящих базах без смены версии схемы
  Future<void> _createLookupIndexes() async {
    await customStatement('CREATE INDEX IF NOT EXISTS attachments_item ON attachments (item_id, position)');
    await customStatement('CREATE INDEX IF NOT EXISTS items_folder ON items (folder_id)');
    await customStatement('CREATE INDEX IF NOT EXISTS item_tags_tag ON item_tags (tag_id)');
  }

  // прежняя правка уносила первую строку заметки в заголовок и сохраняла текст без неё.
  // Заметки без файлов получают её обратно; у ссылок и файлов заголовок свой, их не трогаем
  Future<void> _restoreTitleLines() async {
    final rows = await customSelect(
      "SELECT id, title, body FROM items WHERE kind = 'note' AND NOT EXISTS (SELECT 1 FROM attachments WHERE attachments.item_id = items.id)",
    ).get();
    for (final row in rows) {
      final body = bodyWithTitleLine(row.readNullable<String>('body') ?? '', row.read<String>('title'));
      if (body == null) continue;
      await customUpdate('UPDATE items SET body = ? WHERE id = ?', variables: [Variable(body), Variable(row.read<String>('id'))], updates: {items});
    }
  }

  // факты вещи — по вещи; суммы для «до 500 лей» — по виду и числу
  Future<void> _createFactIndexes() async {
    await customStatement('CREATE INDEX IF NOT EXISTS facts_item ON facts (item_id, extractor)');
    await customStatement('CREATE INDEX IF NOT EXISTS facts_kind ON facts (kind, number)');
  }

  /// Всё в очередь записи хранилища: вещи, их факты и служебное. После переноса,
  /// восстановления копии и перехода со старой схемы файлы пишутся заново из базы.
  Future<void> enqueueWholeVault() async {
    await customStatement("INSERT INTO vault_queue (target) SELECT 'item:' || id FROM items WHERE true $_vaultUpsert");
    await customStatement("INSERT INTO vault_queue (target) SELECT 'facts:' || id FROM items WHERE true $_vaultUpsert");
    await customStatement("INSERT INTO vault_queue (target) SELECT DISTINCT 'history:' || item_id FROM note_versions WHERE true $_vaultUpsert");
    for (final target in _vaultMetaTargets) {
      await customStatement(_vaultEnqueue("'$target'"));
    }
  }

  /// Одна заметка в очередь записи: её файл устарел, хотя саму заметку не правили —
  /// у графика в ней появились новые числа.
  Future<void> enqueueVaultItem(String id) =>
      customInsert("INSERT INTO vault_queue (target) VALUES ('item:' || ?) $_vaultUpsert", variables: [Variable.withString(id)], updates: {vaultQueue});

  /// Очередь записи хранилища: сколько задач и сумма их версий. По одному числу задач писатель
  /// не просыпался, когда правка поднимала версию уже стоящей задачи: задач столько же, а файл старый.
  /// Очередь пишут триггеры, а о них drift не знает, поэтому запрос пересчитывается от записи
  /// в любую таблицу: он дешёвый, в очереди считанные строки.
  /// Сигнал «таблицы [tables] поменялись»: сразу при подписке и после каждой правки, пока
  /// подписчик считает — копится. `customSelect('SELECT 1').watch()` для этого не годится:
  /// поток drift не повторяет одинаковый ответ, и на телефоне, где базу делят окно, фон и
  /// «Поделиться», он молчал — связь ставилась, а «Связано» не менялось до переоткрытия.
  Stream<void> changesOf(Iterable<TableInfo> tables) {
    StreamSubscription<void>? updates;
    late final StreamController<void> out;
    out = StreamController<void>(
      onListen: () {
        out.add(null);
        updates = tableUpdates(TableUpdateQuery.onAllTables(tables)).listen((_) => out.add(null));
      },
      onCancel: () => updates?.cancel(),
    );
    return out.stream;
  }

  Stream<(int, int)> watchVaultQueue() => customSelect(
    'SELECT count(*) AS tasks, coalesce(sum(version), 0) AS versions FROM vault_queue',
    readsFrom: allTables.toSet(),
  ).watchSingle().map((row) => (row.read<int>('tasks'), row.read<int>('versions')));

  // снимок заметки — прежнее состояние, если прошлая правка была 10 минут назад и раньше:
  // автосохранение пишет каждую секунду, а версия нужна одна на сессию правки. Снимок
  // ставит историю в очередь хранилища и при чтении файлов: правка из Obsidian тоже версия.
  // Там же чистка: старше 30 дней и не среди 50 последних
  Future<void> _createHistory() async {
    await customStatement('CREATE INDEX IF NOT EXISTS note_versions_item ON note_versions (item_id, saved_at)');
    await customStatement(
      'CREATE TRIGGER items_history AFTER UPDATE OF title, body ON items '
      'WHEN (old.title IS NOT new.title OR old.body IS NOT new.body) AND julianday(new.updated_at) - julianday(old.updated_at) >= 10.0 / 1440 BEGIN '
      'INSERT INTO note_versions (id, item_id, title, body, saved_at) VALUES (lower(hex(randomblob(16))), old.id, old.title, old.body, old.updated_at); '
      'DELETE FROM note_versions WHERE item_id = old.id AND julianday(saved_at) < julianday(new.updated_at) - 30 '
      'AND id NOT IN (SELECT id FROM note_versions WHERE item_id = old.id ORDER BY saved_at DESC LIMIT 50); '
      "${_vaultEnqueue("'history:' || old.id")} END",
    );
    // свои снимки и чистка из приложения (возврат версии, стирание заметки)
    for (final (event, row) in [('INSERT', 'new'), ('DELETE', 'old')]) {
      await customStatement(
        'CREATE TRIGGER vault_note_versions_${event.toLowerCase()} AFTER $event ON note_versions WHEN $_notImporting BEGIN '
        "${_vaultEnqueue("'history:' || $row.item_id")} END",
      );
    }
    await customStatement('CREATE TRIGGER items_history_purge AFTER DELETE ON items BEGIN DELETE FROM note_versions WHERE item_id = old.id; END');
  }

  // переименованная или переложенная папка меняет путь вещей в ней и во всех вложенных.
  // WITH в триггере SQLite не умеет: вложенные перечислены подзапросами на восемь уровней
  Future<void> _createFolderMoveTrigger() async {
    var level = 'SELECT new.id';
    final levels = [level];
    for (var depth = 0; depth < 8; depth++) {
      level = 'SELECT id FROM folders WHERE parent_id IN ($level)';
      levels.add(level);
    }
    await customStatement(
      'CREATE TRIGGER vault_folders_rename AFTER UPDATE OF name, parent_id ON folders WHEN $_notImporting BEGIN '
      "INSERT INTO vault_queue (target) SELECT 'item:' || id FROM items WHERE folder_id IN (${levels.join(' UNION ')}) $_vaultUpsert; END",
    );
  }

  // строки таблицы при вещи: любая их правка ставит в очередь вещь или её факты
  Future<void> _createChildTriggers(String table, String target) async {
    Future<void> trigger(String name, String event, String body) =>
        customStatement('CREATE TRIGGER $name AFTER $event ON $table WHEN $_notImporting BEGIN $body END');
    await trigger('vault_${table}_insert', 'INSERT', _vaultEnqueue("'$target' || new.item_id"));
    await trigger('vault_${table}_update', 'UPDATE', '${_vaultEnqueue("'$target' || old.item_id")} ${_vaultEnqueue("'$target' || new.item_id")}');
    await trigger('vault_${table}_delete', 'DELETE', _vaultEnqueue("'$target' || old.item_id"));
  }

  // любую правку, кто бы её ни сделал, ловит сама база: семьдесят мест записи в коде не трогаются
  /// Триггеры очереди, снимавшие аренду при новой просьбе, — те же, только без этого.
  /// Текст берётся из самой базы: триггеров два десятка, и у старых баз они разные.
  /// Есть ли уже поле: тесты старых миграций собирают базу нынешней схемой и убирают только
  /// свои поля, новое поле в ней уже есть.
  Future<bool> _hasColumn(String table, String column) async =>
      (await customSelect("SELECT 1 FROM pragma_table_info('$table') WHERE name = ?", variables: [Variable.withString(column)]).get()).isNotEmpty;

  /// Заметка с напоминанием заранее или с повтором могла прийти с устройства поновее, пока здесь
  /// стояла прежняя версия: та записала `remind_before` чужим свойством. Поля забирают его себе,
  /// файл уже верный. Повтор без времени — прежняя версия нажала «Готово»: закрыт один раз,
  /// серия идёт дальше.
  Future<void> _liftRemindProperties() async {
    final rows = await customSelect("SELECT id, properties, reminder_at IS NOT NULL AS reminded FROM items WHERE properties LIKE '%\"remind_%'").get();
    for (final row in rows) {
      final properties = {...unpackVaultProperties(row.read<String>('properties'))};
      final before = readRemindBefore(properties['remind_before']);
      final again = readRemindAgain(properties['remind_again']);
      final repeat = Recurrence.parse(properties['remind_repeat']?.toString());
      if (before == null && again == null && repeat == null) continue;
      if (repeat != null) properties.remove('remind_repeat');
      if (before != null) properties.remove('remind_before');
      if (again != null) properties.remove('remind_again');
      await (update(items)..where((t) => t.id.equals(row.read<String>('id')))).write(
        ItemsCompanion(
          // поле уже своё (база с 28) — чужим свойством его не стираем
          remindBefore: before == null ? const Value.absent() : Value(packLeads(before)),
          remindAgain: again == null ? const Value.absent() : Value(again),
          remindRepeat: repeat == null ? const Value.absent() : Value('$repeat'),
          reminderAt: repeat == null || row.read<bool>('reminded') ? const Value.absent() : Value(repeat.first(DateTime.now())),
          properties: Value(packVaultProperties(properties)),
        ),
      );
    }
  }

  Future<void> _keepWriterLease() async {
    final rows = await customSelect("SELECT name, sql FROM sqlite_master WHERE type = 'trigger' AND sql LIKE '%claimed_until = NULL%'").get();
    for (final row in rows) {
      await customStatement('DROP TRIGGER IF EXISTS ${row.read<String>('name')}');
      await customStatement(row.read<String>('sql').replaceAll(', claimed_until = NULL', ''));
    }
  }

  Future<void> _createVaultTriggers() async {
    Future<void> trigger(String name, String event, String table, String body) =>
        customStatement('CREATE TRIGGER $name AFTER $event ON $table WHEN $_notImporting BEGIN $body END');

    await trigger('vault_items_insert', 'INSERT', 'items', _vaultEnqueue("'item:' || new.id"));
    await trigger('vault_items_update', 'UPDATE OF $_vaultItemColumns', 'items', _vaultEnqueue("'item:' || new.id"));
    await trigger('vault_items_delete', 'DELETE', 'items', _vaultEnqueue("'item:' || old.id"));
    // расшифровка и описание ИИ добыты платным ключом: лежат рядом с фактами
    await trigger('vault_items_derived', 'UPDATE OF transcript, ai_description', 'items', _vaultEnqueue("'facts:' || new.id"));

    // вложения, теги и цитаты — часть файла вещи; факты и прогоны — её .stowa/facts/<id>.json
    for (final (table, target) in [('attachments', 'item:'), ('item_tags', 'item:'), ('highlights', 'item:'), ('facts', 'facts:'), ('extractor_runs', 'facts:')]) {
      await _createChildTriggers(table, target);
    }

    // переименованная папка меняет путь всех своих вещей, тег — их свойство tags
    await _createFolderMoveTrigger();
    await trigger(
      'vault_tags_rename',
      'UPDATE OF name',
      'tags',
      "INSERT INTO vault_queue (target) SELECT 'item:' || item_id FROM item_tags WHERE tag_id = new.id $_vaultUpsert;",
    );

    for (final MapEntry(key: table, value: target) in _vaultMetaTables.entries) {
      for (final event in ['INSERT', 'UPDATE', 'DELETE']) {
        await trigger('vault_${table}_${event.toLowerCase()}_meta', event, table, _vaultEnqueue("'$target'"));
      }
    }
  }

  Future<void> _createSearch() async {
    // remove_diacritics 2 делает «ё» и «е» одной буквой
    await customStatement(
      "CREATE VIRTUAL TABLE items_fts USING fts5($_ftsColumns, content='items', content_rowid='rowid', "
      "tokenize='unicode61 remove_diacritics 2')",
    );
    await customStatement(
      'CREATE TRIGGER items_fts_insert AFTER INSERT ON items BEGIN '
      'INSERT INTO items_fts(rowid, $_ftsColumns) VALUES (new.rowid, $_ftsNew); END',
    );
    await customStatement(
      'CREATE TRIGGER items_fts_delete AFTER DELETE ON items BEGIN '
      "INSERT INTO items_fts(items_fts, rowid, $_ftsColumns) VALUES ('delete', old.rowid, $_ftsOld); END",
    );
    await customStatement(
      'CREATE TRIGGER items_fts_update AFTER UPDATE ON items BEGIN '
      "INSERT INTO items_fts(items_fts, rowid, $_ftsColumns) VALUES ('delete', old.rowid, $_ftsOld); "
      'INSERT INTO items_fts(rowid, $_ftsColumns) VALUES (new.rowid, $_ftsNew); END',
    );
  }

  /// Id живых вещей по запросу FTS5, лучшие первыми.
  /// [limit] — сколько лучших по индексу взять (без него — все).
  Future<List<String>> searchIds(String ftsMatch, {int? limit}) async {
    final rows = await customSelect(
      'SELECT items.id FROM items_fts JOIN items ON items.rowid = items_fts.rowid '
      'WHERE items_fts MATCH ? AND items.deleted_at IS NULL ORDER BY items_fts.rank${limit == null ? '' : ' LIMIT $limit'}',
      variables: [Variable.withString(normalizeSearchText(ftsMatch))],
      readsFrom: {items},
    ).get();
    return [for (final row in rows) row.read<String>('id')];
  }
}
