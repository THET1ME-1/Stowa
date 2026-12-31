import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show ErrorDescription, FlutterError, FlutterErrorDetails;
import 'package:mime/mime.dart';
import '../../core/fs/paths.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/user_first.dart';
import '../../data/db/database.dart';
import '../../domain/excalidraw.dart' show isExcalidrawText;
import '../../domain/folder_tree.dart';
import '../../domain/inline_tags.dart';
import '../../domain/item_kind.dart' show detectKind;
import '../../domain/note_blocks.dart' show embedNames;
import '../../domain/models.dart';
import '../../domain/reminder_leads.dart' show packLeads;
import '../../domain/tag_name.dart';
import '../../domain/vault_note.dart';
import '../crash_report.dart' show QuietReport;
import '../facts/facts_pipeline.dart' show refreshFactsText;
import '../file_keeper.dart' show imageSizeOfFile;
import 'vault_layout.dart';
import 'vault_meta.dart';

/// Шаг пересборки для окна хода: заметки, файлы без своей заметки, добытое о заметках
/// и история правок из `.stowa/`.
enum RebuildStep { notes, files, extras }

typedef RebuildProgress = void Function(RebuildStep step, int done, int total);

/// Что нашёл проход по хранилищу.
class VaultScan {
  int added = 0;
  int changed = 0;
  int removed = 0;
  int conflicts = 0;

  /// Файлы, которые не прочитались: их возьмёт следующая сверка.
  int skipped = 0;
}

/// Тег вещи, которую надо разобрать руками: две версии одной заметки.
const conflictTag = 'конфликт';

/// Забирает в базу то, что изменили в файлах снаружи (Obsidian, Syncthing, файловый
/// менеджер), и собирает базу из папки целиком после переустановки. Своё забранное
/// не ставит обратно в очередь записи: правки идут под флагом `importing`.
class VaultReader {
  VaultReader(this._db, {required Directory? root, required DateTime Function() clock, UserFirst? gate})
    : _root = root, // ignore: prefer_initializing_formals
      _clock = clock, // ignore: prefer_initializing_formals
      _gate = gate ?? userFirst;

  /// Занят ли человек: в браузере фоновая сверка ждёт, пока он не освободится.
  final UserFirst _gate;

  // пересборку человек ждёт, глядя на счётчик: она ему не уступает
  bool _yields = true;

  final AppDatabase _db;
  final Directory? _root;
  final DateTime Function() _clock;

  /// Сколько заметок ложится в базу одной транзакцией. На телефоне каждая транзакция —
  /// запись на диск: по одной на заметку тысяча собиралась минутами.
  static const _batch = 100;

  /// Сверить файлы с базой по времени и размеру и забрать изменённое. Сперва читаются
  /// файлы, потом всё прочитанное ложится в базу пачками.
  Future<VaultScan> reconcile({void Function(int done, int total)? progress}) => _exclusively(() => _reconcile(progress: progress));

  /// Работа под той же арендой, что сверка: синхронизация ставит пришедший файл на
  /// место, пока сверка его не читает.
  Future<T> exclusively<T>(Future<T> Function() work) => _exclusively(work);

  /// У заметки, чей файл лежит по [path], есть правка в базе, ещё не записанная в файл.
  /// Синхронизация не кладёт пришедшую версию поверх: сверка увидела бы правку с двух
  /// сторон и завела копию «(Stowa)».
  Future<bool> hasUnsavedEdit(String path) async {
    final row = await _db
        .customSelect(
          "SELECT 1 FROM vault_files f JOIN vault_queue q ON q.target = 'item:' || f.item_id WHERE f.path = ? LIMIT 1",
          variables: [Variable.withString(path)],
          readsFrom: {_db.vaultFiles, _db.vaultQueue},
        )
        .getSingleOrNull();
    return row != null;
  }

  /// Сверка одна на всю базу: окно, «Поделиться» и фоновая задача держат свою очередь,
  /// а читают одни файлы. Две сверки разом читали новый файл без id обе и заводили
  /// заметку и папку дважды. Метка `reading` в базе — аренда: оборвался проход —
  /// метка истекает сама, живой проход её продлевает.
  /// Работа с файлами хранилища, пока сверка стоит. Восстановление из копии пишет тысячи
  /// файлов: сверка, проснувшаяся посреди записи, видела вложения, чьи заметки ещё не
  /// легли, и заводила каждое отдельной заметкой. Долгая работа зовёт `keep` между
  /// файлами — так метка сверки не истекает и её не займёт другое окно приложения.
  Future<T> withoutScans<T>(Future<T> Function(Future<void> Function() keep) work) => _exclusively(() => work(_keepLease));

  Future<T> _exclusively<T>(Future<T> Function() work) async {
    final root = _root;
    if (root == null) return work();
    // в одном движке сверки той же папки встают друг за другом, без опроса базы
    final queue = _queues[_db] ??= {};
    final previous = queue[root.path] ?? Future<void>.value();
    final finished = Completer<void>();
    queue[root.path] = finished.future;
    await previous;
    final owner = const Uuid().v4();
    try {
      // метка чужого движка: ждать, пока тот закончит или его метка истечёт
      while (!await _claim(owner)) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      _owner = owner;
      _renewed.reset();
      _renewed.start();
      await _writersDone();
      return await work();
    } finally {
      _owner = null;
      await _db.customUpdate('DELETE FROM vault_flags WHERE name = ? AND value LIKE ?', variables: [Variable.withString(_flag), Variable.withString('%|$owner')], updates: {_db.vaultFlags});
      finished.complete();
    }
  }

  /// Писатель любого окна приложения пишет заметку прямо сейчас (держит её задачу): сверка
  /// ждёт, пока он допишет файл и карту файлов. Иначе своя запись выглядела правкой снаружи
  /// при незаписанной правке в базе, и заметка двоилась «(Stowa)» (24.11.2026, быстрый ИИ
  /// раскладывал заметку посреди сверки). Новых задач писатель, пока стоит метка, не берёт.
  /// Ждём не дольше аренды задачи: оборванный писатель её не продлит.
  Future<void> _writersDone() async {
    final until = DateTime.now().add(const Duration(seconds: 16));
    while (DateTime.now().isBefore(until)) {
      final now = _clock().millisecondsSinceEpoch;
      final busy = await (_db.selectOnly(_db.vaultQueue)
            ..addColumns([_db.vaultQueue.target])
            ..where(_db.vaultQueue.target.like('item:%') & _db.vaultQueue.claimedUntil.isBiggerThanValue(now))
            ..limit(1))
          .getSingleOrNull();
      if (busy == null) return;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Идёт ли сейчас сверка этой папки в каком-нибудь окне приложения: живая метка `reading`.
  static Future<bool> scanning(AppDatabase db, Directory root, {required DateTime now}) async {
    final row = await (db.select(db.vaultFlags)..where((t) => t.name.equals('reading:${root.path}'))).getSingleOrNull();
    final expires = int.tryParse(row?.value?.split('|').first ?? '');
    return expires != null && expires >= now.millisecondsSinceEpoch;
  }

  /// Хвосты очередей сверок этого движка: своя у каждой базы и папки хранилища.
  static final _queues = Expando<Map<String, Future<void>>>();

  /// Метка в базе — на папку: перенос читает новую папку, пока старая ещё сверяется.
  String get _flag => 'reading:${_root!.path}';

  String? _owner;
  final _renewed = Stopwatch();

  /// Долгий проход (тысяча заметок из Telegram) продлевает метку по ходу, раз в несколько секунд.
  Future<void> _keepLease() async {
    final owner = _owner;
    if (owner == null || _renewed.elapsed < const Duration(seconds: 5)) return;
    _renewed.reset();
    await _claim(owner);
  }

  static const _lease = Duration(seconds: 30);

  // метка «срок|хозяин»: занять свободную, истёкшую или свою
  Future<bool> _claim(String owner) async {
    final now = _clock().millisecondsSinceEpoch;
    final changed = await _db.customUpdate(
      'INSERT INTO vault_flags (name, value) VALUES (?, ?) ON CONFLICT(name) DO UPDATE SET value = excluded.value '
      "WHERE CAST(substr(vault_flags.value, 1, instr(vault_flags.value, '|') - 1) AS INTEGER) < ? OR vault_flags.value LIKE ?",
      variables: [Variable.withString(_flag), Variable.withString('${now + _lease.inMilliseconds}|$owner'), Variable.withInt(now), Variable.withString('%|$owner')],
      updates: {_db.vaultFlags},
    );
    return changed > 0;
  }

  /// [files] — ход разбора файлов без своей заметки (картинки, PDF), он идёт после заметок.
  Future<VaultScan> _reconcile({void Function(int done, int total)? progress, void Function(int done, int total)? files}) async {
    final scan = VaultScan();
    if (_root == null || !await _root.exists()) return scan;
    // настройка вложений Obsidian и указатель имён — свежие на каждый проход
    _attachmentSetting = readAttachmentSetting(_root);
    _byName = null;
    final known = await _db.select(_db.vaultFiles).get();
    final byPath = {for (final row in known) row.path: row};
    final byId = {for (final row in known) row.itemId: row.path};
    final notes = await _notes(trash: false);
    final pending = {for (final row in await _db.select(_db.vaultQueue).get()) row.target};
    final ids = {for (final row in await (_db.selectOnly(_db.items)..addColumns([_db.items.id])).get()) row.read(_db.items.id)!};
    final seen = notes.toSet();
    final incoming = <_Incoming>[];

    // сперва быстрый проход по времени и размеру: счётчик — только изменённые заметки, «340 из 1000»
    final changed = <(String, FileStat)>[];
    // рисунки Excalidraw, прочитанные прежней Stowa обычной заметкой: перечитать рисунком
    final stale = {
      for (final row in await _db
          .customSelect("SELECT vault_files.path FROM vault_files JOIN items ON items.id = vault_files.item_id WHERE vault_files.path LIKE '%.excalidraw.md' AND items.kind <> 'drawing'")
          .get())
        row.read<String>('path'),
    };
    for (final relative in notes) {
      final stat = await File(_absolute(relative)).stat();
      final before = byPath[relative];
      if (before != null && before.modified == stat.modified.millisecondsSinceEpoch && before.size == stat.size && !stale.contains(relative)) continue;
      changed.add((relative, stat));
    }
    // первая половина хода — чтение файлов, вторая — запись в базу
    final total = changed.length;

    for (final (index, (relative, stat)) in changed.indexed) {
      progress?.call(index ~/ 2, total);
      await _keepLease();
      final file = File(_absolute(relative));
      final before = byPath[relative];

      // файл, который не читается (нет доступа, сломалось имя), пропускается до следующего
      // прохода: в карте файлов он остаётся как был. Раньше на одном таком файле падала вся
      // сверка, и в базу не ложилась ни одна заметка (30.11.2026)
      final String text;
      final String hash;
      final bool document;
      final VaultNote note;
      final List<String> attachments;
      try {
        final bytes = await file.readAsBytes();
        hash = vaultHash(bytes);
        // сменилось только время файла, а байты те же, что мы записали или прочли: файл никто
        // не правил. Карта файлов узнаёт новое время, а заметка в базе остаётся как есть —
        // с правкой, которая ещё ждёт записи, без копии «(Stowa)» (хозяин 06.12.2026)
        if (before != null && before.hash == hash && !stale.contains(relative)) {
          await (_db.update(_db.vaultFiles)..where((t) => t.itemId.equals(before.itemId))).write(
            VaultFilesCompanion(modified: Value(stat.modified.millisecondsSinceEpoch), size: Value(stat.size)),
          );
          continue;
        }
        text = utf8.decode(bytes, allowMalformed: true);
        // холст, база и рисунок Excalidraw — файлом целиком, без шапки Stowa
        document = isDocumentPath(relative) || isExcalidrawText(text);
        note = document
            ? readVaultDocument(text, fileName: p.posix.basename(relative), fileModified: stat.modified)
            : readVaultNote(text, fileName: p.posix.basename(relative), fileModified: stat.modified);
        attachments = document ? const [] : await _attachments(relative, note);
      } on Object catch (error, stack) {
        // в отчёт об ошибке: сверку зовут через ignore(), и иначе ошибку не увидит никто
        FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack, library: 'vault reader', context: ErrorDescription('while reading a vault file')));
        scan.skipped++;
        continue;
      }
      // у холста и базы id в файле нет: своя заметка — та, чей это путь в карте файлов
      var id = document ? before?.itemId ?? note.id : note.id;
      var newId = id.isEmpty;
      // копия файла с тем же id (Syncthing-конфликт, копия руками) — отдельная вещь
      final twin = id.isEmpty ? null : byId[id];
      if (twin != null && twin != relative && await File(_absolute(twin)).exists()) newId = true;
      if (newId) id = const Uuid().v4();
      byId[id] = relative;
      final exists = ids.contains(id);
      final clash = !newId && before != null && exists && pending.contains('item:$id');
      // правка с двух сторон, но текст в файле тот же, что в приложении: делить нечего.
      // Остаётся версия приложения (её папку, метки, свойства писатель сейчас положит в
      // файл), карта файлов узнаёт этот файл — писатель не примет его за чужую правку
      if (clash && !document && await _sameText(id, note)) {
        await (_db.update(_db.vaultFiles)..where((t) => t.itemId.equals(id))).write(
          VaultFilesCompanion(path: Value(relative), modified: Value(stat.modified.millisecondsSinceEpoch), size: Value(stat.size), hash: Value(hash)),
        );
        continue;
      }
      incoming.add(
        _Incoming(
          id: id,
          relative: relative,
          place: relative,
          note: note,
          text: text,
          newId: newId,
          exists: exists,
          deleted: false,
          // файл правили снаружи, а в приложении есть незаписанная правка другого текста:
          // обе версии остаются
          clash: clash,
          conflict: newId && relative.contains('.sync-conflict-'),
          attachments: attachments,
        ),
      );
    }

    // версия из базы — отдельной вещью, пока файл её не переписал
    for (final one in incoming.where((one) => one.clash)) {
      await _keepOurs(await (_db.select(_db.items)..where((t) => t.id.equals(one.id))).getSingle());
      scan.conflicts++;
      // в отчёт об ошибках — только сам факт копии, без текста: копии «(Stowa)» трижды
      // возвращались (24.11, 04.12, 06.12.2026), и каждая настоящая должна быть видна
      FlutterError.reportError(FlutterErrorDetails(exception: const VaultClashCopy(), stack: StackTrace.current, library: 'vault reader', silent: true));
    }
    // в базу идут только изменённые: вторая половина хода — их доля
    // id в чужие заметки и карта файлов — вместе с каждой пачкой
    await _store(incoming, mapFiles: true, progress: (done) => progress?.call((total + total * done ~/ incoming.length) ~/ 2, total));
    for (final one in incoming) {
      one.exists ? scan.changed++ : scan.added++;
    }
    for (final one in incoming.where((one) => one.clash)) {
      await (_db.delete(_db.vaultQueue)..where((t) => t.target.equals('item:${one.id}'))).go();
    }
    progress?.call(total, total);
    final loose = await _looseFiles(byPath, seen, scan, progress: files);

    // файла нет ни среди заметок, ни на своём месте (корзина, служебное): удалили снаружи.
    // Заметка, чей id этот проход нашёл по другому пути, переехала (так приходит переезд из
    // синхронизации или перенос в Obsidian), а не удалена: в корзину на проход она не идёт
    final found = {for (final one in incoming) if (!one.newId) one.id};
    final gone = [...loose];
    for (final row in known) {
      if (seen.contains(row.path) || found.contains(row.itemId) || await File(_absolute(row.path)).exists()) continue;
      gone.add(row.itemId);
    }
    if (gone.isNotEmpty) {
      await _quietly(() async {
        await (_db.update(_db.items)..where((t) => t.id.isIn(gone) & t.deletedAt.isNull())).write(ItemsCompanion(deletedAt: Value(_clock())));
        await (_db.delete(_db.vaultFiles)..where((t) => t.itemId.isIn(gone))).go();
      });
      scan.removed += gone.length;
    }
    await _dropGhostFolders();

    // [[Заметка]] в тексте связью в таблицу не пишется: связь считается из текста (watchLinked)
    return scan;
  }

  /// Папки-призраки от прежней гонки с писателем: каталог вложений «Фото от 20 августа/» рядом
  /// с «Фото от 20 августа.md» сверка однажды приняла за папку. Призрак — только папка, в каталоге
  /// которой лежат вложения той самой соседней заметки, без вложенных папок и без заметок,
  /// разложенных человеком или прочитанных из файлов (`user`, `rule`). Заметка-папка Obsidian
  /// («Огневая.md» рядом с «Огневая/» с конспектами) и пустая своя папка под это не подходят.
  /// То, что угадыватель успел разложить в призрак, переезжает в родительскую папку (писатель
  /// перенесёт файлы), строка папки уходит.
  Future<void> _dropGhostFolders() async {
    final keys = await _folderKeys();
    if (keys.isEmpty) return;
    // каталог вложений живой заметки → её id
    final noteDirs = {
      for (final row in await _db
          .customSelect("SELECT vault_files.item_id AS id, vault_files.path AS path FROM vault_files JOIN items ON items.id = vault_files.item_id WHERE items.deleted_at IS NULL AND vault_files.path LIKE '%.md'")
          .get())
        attachmentsDir(row.read<String>('path')).toLowerCase(): row.read<String>('id'),
    };
    for (final MapEntry(key: path, value: id) in keys.entries) {
      final owner = noteDirs[path];
      if (owner == null) continue;
      final nested = await (_db.select(_db.folders)..where((t) => t.parentId.equals(id) & t.deletedAt.isNull())).get();
      if (nested.isNotEmpty) continue;
      // в каталоге лежат вложения соседней заметки — иначе это папка человека
      final ownFiles = await (_db.select(_db.attachments)..where((t) => t.itemId.equals(owner))).get();
      if (!ownFiles.any((file) => file.path.toLowerCase().startsWith('$path/'))) continue;
      final placed = await (_db.select(_db.items)
            ..where((t) => t.folderId.equals(id) & t.deletedAt.isNull() & t.sortedBy.isIn([SortedBy.user.name, SortedBy.rule.name]))
            ..limit(1))
          .get();
      if (placed.isNotEmpty) continue;
      final folder = await (_db.select(_db.folders)..where((t) => t.id.equals(id))).getSingle();
      // не под флагом: файлы разложенных заметок писатель уносит из каталога вложений в папку
      await (_db.update(_db.items)..where((t) => t.folderId.equals(id))).write(ItemsCompanion(folderId: Value(folder.parentId)));
      // под флагом: каталог на диске — вложения заметки, писатель его не трогает
      await _quietly(() => (_db.delete(_db.folders)..where((t) => t.id.equals(id))).go());
    }
  }

  /// Собрать базу из папки: служебное из `.stowa/`, заметки, корзину, добытое о вещах.
  /// [progress] называет шаг: окно хода не стоит на «N из N», пока доделывается остальное.
  Future<VaultScan> rebuild({RebuildProgress? progress}) => _exclusively(() async {
    _yields = false;
    try {
      return await _rebuild(progress: progress);
    } finally {
      _yields = true;
    }
  });

  Future<VaultScan> _rebuild({RebuildProgress? progress}) async {
    if (_root == null || !await _root.exists()) return VaultScan();
    // папки, теги и правила — до заметок: заметки ищут свою папку по имени
    for (final name in ['folders', 'tags', 'rules']) {
      await _restoreMeta(name);
    }
    final scan = await _reconcile(
      progress: progress == null ? null : (done, total) => progress(RebuildStep.notes, done, total),
      files: progress == null ? null : (done, total) => progress(RebuildStep.files, done, total),
    );
    final ids = {for (final row in await (_db.selectOnly(_db.items)..addColumns([_db.items.id])).get()) row.read(_db.items.id)!};
    final trashed = <_Incoming>[];
    for (final relative in await _notes(trash: true)) {
      await _keepLease();
      final file = File(_absolute(relative));
      final stat = await file.stat();
      final text = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      final note = isExcalidrawText(text)
          ? readVaultDocument(text, fileName: p.posix.basename(relative), fileModified: stat.modified)
          : readVaultNote(text, fileName: p.posix.basename(relative), fileModified: stat.modified);
      if (note.id.isEmpty) continue;
      trashed.add(
        _Incoming(
          id: note.id,
          relative: relative,
          // папка вещи — по пути без «.trash/»
          place: relative.substring(trashFolder.length + 1),
          note: note,
          text: text,
          newId: false,
          exists: ids.contains(note.id),
          deleted: true,
          clash: false,
          conflict: false,
          attachments: await _attachments(relative, note),
        ),
      );
    }
    await _store(trashed);
    final mapped = <VaultFilesCompanion>[];
    for (final one in trashed) {
      final stat = await File(_absolute(one.relative)).stat();
      mapped.add(VaultFilesCompanion.insert(itemId: one.id, path: one.relative, modified: stat.modified.millisecondsSinceEpoch, size: stat.size));
    }
    await _db.batch((batch) => batch.insertAllOnConflictUpdate(_db.vaultFiles, mapped));
    for (final name in ['links', 'learned', 'canvas']) {
      await _restoreMeta(name);
    }
    await _restoreExtras(progress);
    return scan;
  }

  /// Добытое о заметках (`.stowa/facts/<id>.json`) и снимки истории (`.stowa/history/<id>.json`)
  /// пачками по [_batch] файлов в транзакции. В браузере каждая транзакция — запись на диск:
  /// 1062 файла College по одному в транзакции шли 11 минут, и окно хода всё это время
  /// стояло на «1999 из 1999».
  Future<void> _restoreExtras(RebuildProgress? progress) async {
    final facts = await _jsonFiles('$serviceFolder/facts');
    final history = await _jsonFiles('$serviceFolder/history');
    final total = facts.length + history.length;
    progress?.call(RebuildStep.extras, 0, total);
    final ids = {for (final row in await (_db.selectOnly(_db.items)..addColumns([_db.items.id])).get()) row.read(_db.items.id)!};
    var done = 0;
    for (final (files, apply) in [(facts, _applyFacts), (history, _applyHistory)]) {
      for (var start = 0; start < files.length; start += _batch) {
        final chunk = files.sublist(start, min(start + _batch, files.length));
        await _keepLease();
        // файлы читаются до транзакции: битый файл пропускается, остальные из пачки ложатся
        final read = <(String, Map<String, Object?>)>[];
        for (final file in chunk) {
          final id = p.basenameWithoutExtension(file.path);
          if (!ids.contains(id)) continue;
          if (await _readJson(file) case final json?) read.add((id, json));
        }
        await _quietly(() async {
          for (final (id, json) in read) {
            await apply(id, json);
          }
        });
        done += chunk.length;
        progress?.call(RebuildStep.extras, done, total);
      }
    }
  }

  // файлы .json одного каталога служебной папки, по имени
  Future<List<File>> _jsonFiles(String relative) async {
    final dir = Directory(_absolute(relative));
    if (!await dir.exists()) return const [];
    final found = [
      await for (final entity in dir.list())
        if (entity is File && entity.path.endsWith('.json')) entity,
    ];
    return found..sort((a, b) => a.path.compareTo(b.path));
  }

  /// Текст, шапка и исходник (холст, база, рисунок) всех заметок одной строкой: в ней ищется
  /// упоминание файла. Нулевой знак между заметками не даёт совпасть стыку двух соседних.
  /// В браузере фоновая сверка сперва уступает человеку: выборка большая.
  Future<String> _allTexts() async {
    if (_yields) await _gate.calm();
    final rows = await _db.customSelect("SELECT body, coalesce(document, '') AS document, coalesce(properties, '') AS properties FROM items").get();
    final text = StringBuffer();
    for (final row in rows) {
      text
        ..write(row.read<String>('body'))
        ..write('\u0000')
        ..write(row.read<String>('document'))
        ..write('\u0000')
        ..write(row.read<String>('properties'))
        ..write('\u0000');
    }
    return text.toString();
  }

  // содержимое служебного файла; пропал или испорчен — null
  Future<Map<String, Object?>?> _readJson(File file) async {
    try {
      return jsonDecode(await file.readAsString()) as Map<String, Object?>;
    } on Object {
      return null;
    }
  }

  Future<void> _restoreHistoryFile(File file) async {
    final id = p.basenameWithoutExtension(file.path);
    if (!await file.exists() || await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull() == null) return;
    final json = await _readJson(file);
    if (json == null) return;
    await _quietly(() => _applyHistory(id, json));
  }

  // снимки заметки из её файла истории; зовётся внутри транзакции
  Future<void> _applyHistory(String id, Map<String, Object?> json) async {
    await (_db.delete(_db.noteVersions)..where((t) => t.itemId.equals(id))).go();
    for (final row in (json['versions'] as List? ?? const []).whereType<Map<String, Object?>>()) {
      await _insertRow('note_versions', row);
    }
  }

  /// Служебное, пришедшее синхронизацией с другого телефона. [meta] — метки, папки,
  /// правила и прочие таблицы: до сверки заметок, заметки ищут по ним свою папку.
  /// Иначе — история и добытое о вещах: после сверки, когда новые заметки уже в базе.
  /// Строки добавляются и обновляются; удалённое на другом телефоне здесь не удаляется.
  Future<void> restoreSynced(Iterable<String> paths, {required bool meta}) => _exclusively(() async {
    final received = paths.toSet();
    if (meta) {
      for (final name in vaultMetaTables.keys) {
        if (received.contains(metaFile(name))) await _restoreMeta(name);
      }
      return;
    }
    for (final path in received) {
      if (!path.endsWith('.json')) continue;
      if (path.startsWith('$serviceFolder/history/')) await _restoreHistoryFile(File(_absolute(path)));
      if (path.startsWith('$serviceFolder/facts/')) await _restoreFactsFile(File(_absolute(path)));
    }
  });

  /// Пути заметок от корня: без служебного, или только корзина.
  Future<List<String>> _notes({required bool trash}) async {
    final start = trash ? Directory(_absolute(trashFolder)) : _root!;
    if (!await start.exists()) return const [];
    final found = <String>[];
    await for (final entity in start.list(recursive: true, followLinks: false)) {
      if (entity is! File || !(entity.path.endsWith('.md') || isDocumentPath(entity.path))) continue;
      final relative = p.relative(entity.path, from: _root!.path).split(p.separator).join('/');
      if (trash ? relative.split('/').skip(1).any((part) => part.startsWith('.')) : isServicePath(relative)) continue;
      found.add(relative);
    }
    return found..sort();
  }

  /// Прочитанные заметки — в базу пачками, под флагом: вещь уже лежит в файле. Папки и
  /// теги берутся из памяти, новые заводятся по ходу, и их файлы просятся отдельно.
  /// Пачками по [_batch] в транзакции. С [mapFiles] пачка сразу получает и карту файлов,
  /// а новые заметки — id в файл: оборванный посреди проход (закрыли приложение, вкладку)
  /// не оставляет заметок без файла, и следующая сверка не заводит их второй раз.
  Future<void> _store(List<_Incoming> incoming, {void Function(int done)? progress, bool mapFiles = false}) async {
    if (incoming.isEmpty) return;
    final folders = await _folderKeys();
    final tags = {for (final tag in await _db.select(_db.tags).get()) tag.name: tag.id};
    final created = <String>{};
    for (var start = 0; start < incoming.length; start += _batch) {
      final chunk = incoming.sublist(start, min(start + _batch, incoming.length));
      await _keepLease();
      // id в файл — до записи в базу: оборвалось между ними — следующий проход прочтёт id из файла
      final mapped = <VaultFilesCompanion>[];
      if (mapFiles) {
        for (final one in chunk) {
          final file = File(_absolute(one.relative));
          if (one.newId && !isDocumentKind(one.note.kind)) await _writeId(file, one.text, one.id);
          final after = await file.stat();
          // отпечаток того, что легло в базу: по нему следующая сверка отличит правку от
          // сменившегося времени файла
          mapped.add(
            VaultFilesCompanion.insert(itemId: one.id, path: one.relative, modified: after.modified.millisecondsSinceEpoch, size: after.size, hash: Value(vaultHash(await file.readAsBytes()))),
          );
        }
      }
      await _quietly(() async {
        for (final one in chunk) {
          await _storeOne(one, folders, tags, created);
        }
        if (mapped.isNotEmpty) await _db.batch((batch) => batch.insertAllOnConflictUpdate(_db.vaultFiles, mapped));
      });
      progress?.call(start + chunk.length);
    }
    for (final target in created) {
      await _db.customStatement("INSERT INTO vault_queue (target) VALUES ('$target') ON CONFLICT(target) DO UPDATE SET version = version + 1");
    }
  }

  // ключ — путь каталога папки в нижнем регистре: «дом/ремонт» и «дача/ремонт» — разные папки
  Future<Map<String, String>> _folderKeys() async {
    final rows = await (_db.select(_db.folders)..where((t) => t.deletedAt.isNull())).get();
    final tree = FolderTree([for (final row in rows) FolderNode(id: row.id, name: row.name, parentId: row.parentId)]);
    return {
      for (final row in rows) [for (final name in tree.path(row.id)) vaultFileName(name)].join('/').toLowerCase(): row.id,
    };
  }

  /// Файлы сами по себе: картинка, PDF, запись в папке хранилища без заметки. Каждый —
  /// заметка без текста с этим файлом вложением; файл остаётся, где лежит. Не берутся
  /// вложения заметок (по пути и по имени: Obsidian ссылается коротким именем на файл в
  /// любой папке), папки вложений и служебное. Отдаёт заметки, чей файл стал вложением
  /// другой заметки: они уходят в корзину, файл не трогается.
  Future<List<String>> _looseFiles(Map<String, VaultFile> byPath, Set<String> notes, VaultScan scan, {void Function(int done, int total)? progress}) async {
    final attached = <String>{};
    final names = <String>{};
    final owners = <String, String>{};
    for (final row in await _db.select(_db.attachments).get()) {
      attached.add(row.path);
      // имя своего файла заметки-файла не в счёт: другой «фото.jpg» в другой папке — тоже заметка.
      // Во входящих файл лежит с номером порядка («0_IMG.jpg»), к заметке писатель кладёт его без
      // номера, а путь в базе меняет следом: сверка в этот миг видит «IMG.jpg» и сверяет без номера
      if (!byPath.containsKey(row.path)) names.add(p.posix.basename(row.path).replaceFirst(RegExp(r'^\d+_'), '').toLowerCase());
      // хозяин файла — живая заметка, у которой он вложение, а не заметка-файл на нём же
      if (byPath[row.path]?.itemId != row.itemId) owners[row.path] = row.itemId;
    }
    // каталоги вложений: «Дом/Плитка/» рядом с «Дом/Плитка.md»
    final noteDirs = {for (final note in notes) if (note.endsWith('.md')) attachmentsDir(note).toLowerCase()};
    final found = <String>[];
    await for (final entity in _root!.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final relative = p.relative(entity.path, from: _root.path).split(p.separator).join('/');
      if (!isLoosePath(relative) || isServicePath(relative) || relative.endsWith('.part')) continue;
      final lower = p.posix.basename(relative).toLowerCase();
      if (const {'thumbs.db', 'desktop.ini'}.contains(lower)) continue;
      // готовая картинка рисунка Excalidraw («Схема.excalidraw.svg») — часть рисунка
      if (lower.contains('.excalidraw.')) continue;
      found.add(relative);
    }
    found.sort();

    final trashed = <String>[];
    final fresh = <String>[];
    // файлы, которые не вложения и не по имени вложений: их ищем в тексте заметок
    final unknown = <String>[];
    for (final (index, relative) in found.indexed) {
      if (index % 25 == 0) progress?.call(index, found.length);
      final before = byPath[relative];
      if (before != null) {
        // файл стал вложением другой заметки: отдельная заметка больше не нужна
        final owner = owners[relative];
        if (owner != null && owner != before.itemId) {
          trashed.add(before.itemId);
          continue;
        }
        final stat = await File(_absolute(relative)).stat();
        if (before.modified == stat.modified.millisecondsSinceEpoch && before.size == stat.size) continue;
        await _quietly(() async {
          await (_db.update(_db.vaultFiles)..where((t) => t.itemId.equals(before.itemId))).write(
            VaultFilesCompanion(modified: Value(stat.modified.millisecondsSinceEpoch), size: Value(stat.size)),
          );
          await (_db.update(_db.attachments)..where((t) => t.itemId.equals(before.itemId) & t.path.equals(relative))).write(AttachmentsCompanion(size: Value(stat.size)));
        });
        continue;
      }
      if (attached.contains(relative)) continue;
      final name = p.posix.basename(relative);
      if (names.contains(name.toLowerCase()) || noteDirs.contains(p.posix.dirname(relative).toLowerCase())) continue;
      unknown.add(relative);
    }
    // на файл ссылается текст заметки (`![[фото.jpg]]`, `![](Вложения/фото.jpg)`), которую читатель не нашёл
    // рядом, свойство в шапке (обложка книги: `Обложка: "[[Обложки/1984.jpg]]"`), карточка холста или
    // картинка рисунка Excalidraw. Текст всех заметок читается один раз и только когда такие файлы
    // есть; запрос на каждый файл просматривал всю базу (222 файла College — 20 с)
    if (unknown.isNotEmpty) {
      final mentioned = mentionedNames(await _allTexts(), unknown.map(p.posix.basename));
      fresh.addAll(unknown.where((relative) => !mentioned.contains(p.posix.basename(relative))));
    }
    if (fresh.isEmpty) {
      progress?.call(found.length, found.length);
      return trashed;
    }

    final folders = await _folderKeys();
    final created = <String>{};
    for (var start = 0; start < fresh.length; start += _batch) {
      final chunk = fresh.sublist(start, min(start + _batch, fresh.length));
      await _keepLease();
      final mapped = <VaultFilesCompanion>[];
      await _quietly(() async {
        for (final relative in chunk) {
          final full = _absolute(relative);
          final stat = await File(full).stat();
          final mime = lookupMimeType(full) ?? 'application/octet-stream';
          final size = mime.startsWith('image/') ? await imageSizeOfFile(full).catchError((_) => null) : null;
          final id = const Uuid().v4();
          final folderId = await _folderFor(relative, folders, created);
          await _db.into(_db.items).insert(
            ItemsCompanion.insert(
              id: id,
              kind: _looseKind(mime),
              title: p.posix.basenameWithoutExtension(relative),
              // имя дал файл, не человек: подпись «Фото от …» его не переименует
              titleAuto: const Value(true),
              folderId: Value(folderId),
              // где лежит файл, решил человек: раскладка его не перекладывает
              sortedBy: const Value(SortedBy.user),
              sortState: const Value(SortState.sorted),
              createdAt: stat.modified,
              updatedAt: stat.modified,
            ),
          );
          await _db.into(_db.attachments).insert(
            AttachmentsCompanion.insert(
              id: const Uuid().v4(),
              itemId: id,
              path: relative,
              mime: mime,
              size: stat.size,
              width: Value(size?.width),
              height: Value(size?.height),
            ),
          );
          mapped.add(VaultFilesCompanion.insert(itemId: id, path: relative, modified: stat.modified.millisecondsSinceEpoch, size: stat.size));
        }
        await _db.batch((batch) => batch.insertAllOnConflictUpdate(_db.vaultFiles, mapped));
      });
      scan.added += chunk.length;
    }
    for (final target in created) {
      await _db.customStatement("INSERT INTO vault_queue (target) VALUES ('$target') ON CONFLICT(target) DO UPDATE SET version = version + 1");
    }
    progress?.call(found.length, found.length);
    return trashed;
  }

  Future<void> _storeOne(_Incoming one, Map<String, String> folders, Map<String, String> tags, Set<String> created) async {
    final id = one.id;
    final note = one.note;
    final attachments = one.attachments;
    final deleted = one.deleted;
    final exists = one.exists;
    final folderId = await _folderFor(one.place, folders, created);
    final inline = extractInlineTags(note.body);
    final tagIds = <String, String>{};
    for (final raw in [...note.tags, if (one.conflict) conflictTag]) {
      final name = normalizeTagName(raw);
      if (name.isEmpty) continue;
      tagIds[name] = tags[name] ??= await _newTag(name, created);
    }
    final now = _clock();
    // Obsidian свойство updated не трогает: правленный снаружи текст получает время файла,
    // иначе заметка выглядела бы старой и история не сняла бы прежнюю версию
    var updated = note.updated;
    if (exists && !deleted) {
      final current = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (current != null && (current.body != note.body || current.title != note.title)) {
        final modified = (await File(_absolute(one.relative)).stat()).modified;
        if (modified.isAfter(updated) && modified.isAfter(current.updatedAt)) updated = modified;
      }
    }
    {
      final fields = ItemsCompanion(
        kind: Value(note.kind),
        title: Value(note.title),
        body: Value(note.body),
        url: Value(note.url),
        folderId: Value(folderId),
        sortedBy: Value(note.sortedBy ?? (folderId == null && !one.newId ? SortedBy.none : SortedBy.user)),
        coverPath: Value(note.cover),
        previewText: Value(note.previewText),
        previewSite: Value(note.previewSite),
        previewAuthor: Value(note.previewAuthor),
        durationSeconds: Value(note.durationSeconds),
        latitude: Value(note.latitude),
        longitude: Value(note.longitude),
        placeName: Value(note.placeName),
        reminderAt: Value(note.reminder),
        remindBefore: Value(note.reminder == null ? null : packLeads(note.remindBefore)),
        remindAgain: Value(note.reminder == null ? null : note.remindAgain),
        remindRepeat: Value(note.remindRepeat?.toString()),
        remindPlace: Value(note.remindPlace?.kind),
        remindLatitude: Value(note.remindPlace?.latitude),
        remindLongitude: Value(note.remindPlace?.longitude),
        remindPlaceName: Value(note.remindPlace?.name),
        remindPlaceRef: Value(note.remindPlace?.ref),
        remindPlaceDay: Value(note.remindPlace?.day),
        properties: Value(packVaultProperties(note.extra)),
        pinnedAt: Value(note.pinned),
        document: Value(isDocumentKind(note.kind) ? one.text : null),
        createdAt: Value(note.created),
        updatedAt: Value(updated),
        deletedAt: Value(deleted ? now : null),
      );
      if (exists) {
        await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(fields);
      } else {
        await _db.into(_db.items).insert(
          fields.copyWith(
            id: Value(id),
            // у ссылки с превью из файла заново качать нечего
            previewAt: Value(note.previewSite != null || note.cover != null ? now : null),
            // заметку без id Stowa написал человек снаружи (Obsidian): где она лежит, решил он,
            // раскладка её не перекладывает и «разбираю» не показывается
            sortState: Value(folderId == null && !one.newId ? SortState.pending : SortState.sorted),
          ),
        );
      }

      await (_db.delete(_db.itemTags)..where((t) => t.itemId.equals(id))).go();
      for (final MapEntry(key: name, value: tagId) in tagIds.entries) {
        await _db.into(_db.itemTags).insertOnConflictUpdate(ItemTagsCompanion.insert(itemId: id, tagId: tagId, source: inline.contains(name) ? TagSource.inline : TagSource.user));
      }

      // цитаты статьи — целиком из файла, и сразу в поиск: файла фактов у них нет
      await (_db.delete(_db.highlights)..where((t) => t.itemId.equals(id))).go();
      for (final one in note.highlights) {
        await _db.into(_db.highlights).insert(
          HighlightsCompanion.insert(id: const Uuid().v4(), itemId: id, quote: one.quote, note: Value(one.note), position: Value(one.position), createdAt: one.at),
        );
      }
      await refreshFactsText(_db, id);

      final rows = await (_db.select(_db.attachments)..where((t) => t.itemId.equals(id))).get();
      final byPath = {for (final row in rows) row.path: row};
      for (final row in rows) {
        if (!attachments.contains(row.path)) await (_db.delete(_db.attachments)..where((t) => t.id.equals(row.id))).go();
      }
      for (final (position, path) in attachments.indexed) {
        final row = byPath[path];
        if (row != null) {
          await (_db.update(_db.attachments)..where((t) => t.id.equals(row.id))).write(AttachmentsCompanion(position: Value(position)));
          continue;
        }
        final full = _absolute(path);
        final mime = lookupMimeType(full) ?? 'application/octet-stream';
        final size = mime.startsWith('image/') ? await imageSizeOfFile(full).catchError((_) => null) : null;
        await _db.into(_db.attachments).insert(
          AttachmentsCompanion.insert(
            id: const Uuid().v4(),
            itemId: id,
            path: path,
            mime: mime,
            size: await File(full).length(),
            position: Value(position),
            width: Value(size?.width),
            height: Value(size?.height),
          ),
        );
      }
    }
  }

  ({bool obsidian, String? setting}) _attachmentSetting = (obsidian: false, setting: null);

  /// Файлы хранилища по имени в нижнем регистре, без служебного и корзины: короткое имя
  /// `![[закат.jpg]]` Obsidian ищет по всему хранилищу. Строится один раз за проход, по нужде.
  Map<String, List<String>>? _byName;

  Future<String?> _anywhere(String name) async {
    final index = _byName ??= await () async {
      final found = <String, List<String>>{};
      await for (final entity in _root!.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final relative = p.relative(entity.path, from: _root.path).split(p.separator).join('/');
        if (isServicePath(relative) || relative.split('/').any((part) => part.startsWith('.'))) continue;
        found.putIfAbsent(p.posix.basename(relative).toLowerCase(), () => []).add(relative);
      }
      return found;
    }();
    final hits = index[p.posix.basename(name).toLowerCase()];
    if (hits == null || hits.isEmpty) return null;
    // имя с частью пути («Где-то/d.jpg») — тот, чей путь им кончается; иначе самый короткий путь, как у Obsidian
    final suffix = name.toLowerCase();
    final fitting = hits.where((path) => path.toLowerCase().endsWith(suffix)).toList()..sort((a, b) => a.length.compareTo(b.length));
    return fitting.firstOrNull;
  }

  /// Вложения: строки `![[…]]` из хвоста (путь от корня, как пишет Stowa, или короткое
  /// имя, как пишет Obsidian) и файлы из папки вещи, которых в строках нет. Короткое имя
  /// ищется рядом, в своём каталоге, в папке вложений по настройке Obsidian и по всему хранилищу.
  Future<List<String>> _attachments(String relative, VaultNote note) async {
    final dir = attachmentsDir(relative);
    final near = p.posix.dirname(relative);
    final shared = attachmentFolderFor(relative, obsidian: _attachmentSetting.obsidian, setting: _attachmentSetting.setting);
    final found = <String>[];
    // хвост и картинки из текста: и те, и другие — вложения заметки
    for (final link in [...note.attachments, ...embedNames(note.body)]) {
      String? hit;
      for (final candidate in [link, '$dir/$link', if (near != '.') '$near/$link', if (shared.isNotEmpty) '$shared/$link']) {
        if (await File(_absolute(candidate)).exists()) {
          hit = candidate;
          break;
        }
      }
      hit ??= await _anywhere(link);
      if (hit != null && !found.contains(hit)) found.add(hit);
    }
    // каталог «Заметка/» — старое место вложений Stowa, только пока в нём одни простые файлы.
    // С заметками, холстами или базами внутри это папка Obsidian рядом с заметкой-папкой
    // («ЗОМП.md» и «ЗОМП/»): её конспекты и картинки не вложения, хвостом их не дописывать
    final folder = Directory(_absolute(dir));
    if (await folder.exists()) {
      final entries = await folder.list().toList();
      final notesInside = entries.any((entity) => entity is File && (entity.path.endsWith('.md') || isDocumentPath(entity.path)));
      final extra = [
        if (!notesInside)
          for (final entity in entries)
            if (entity is File && !p.basename(entity.path).startsWith('.')) '$dir/${p.basename(entity.path)}',
      ]..sort();
      for (final path in extra) {
        if (!found.contains(path)) found.add(path);
      }
    }
    return found;
  }

  /// Папка Stowa по каталогу заметки: каждый каталог пути — папка, подкаталог — вложенная.
  /// Нет такой — заводится вся цепочка. Глубина из файлов любая: чужое не перекладываем.
  Future<String?> _folderFor(String relative, Map<String, String> folders, Set<String> created) async {
    final parts = relative.split('/');
    String? parent;
    for (var level = 1; level < parts.length; level++) {
      final key = parts.sublist(0, level).join('/').toLowerCase();
      final known = folders[key];
      if (known != null) {
        parent = known;
        continue;
      }
      final id = const Uuid().v4();
      final count = await _db.folders.count().getSingle();
      const shapes = ['cookie9', 'squircle', 'gem', 'pill', 'cookie6'];
      await _db.into(_db.folders).insert(
        FoldersCompanion.insert(id: id, name: parts[level - 1], icon: 'folder', shape: shapes[count % shapes.length], sortOrder: Value(count), parentId: Value(parent)),
      );
      folders[key] = id;
      created.add('meta:folders');
      parent = id;
    }
    return parent;
  }

  Future<String> _newTag(String name, Set<String> created) async {
    final id = const Uuid().v4();
    await _db.into(_db.tags).insert(TagsCompanion.insert(id: id, name: name, createdAt: _clock()));
    created.add('meta:tags');
    return id;
  }

  Future<String> _tagFor(String raw) async {
    final name = normalizeTagName(raw);
    final tag = await (_db.select(_db.tags)..where((t) => t.name.equals(name))).getSingleOrNull();
    if (tag != null) return tag.id;
    final id = const Uuid().v4();
    await _db.into(_db.tags).insert(TagsCompanion.insert(id: id, name: name, createdAt: _clock()));
    return id;
  }

  /// Заголовок и текст заметки в базе те же, что в файле: правка с двух сторон текст не
  /// разошлась. Пустые строки по краям и перевод строки Windows не в счёт.
  Future<bool> _sameText(String id, VaultNote note) async {
    final ours = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (ours == null) return false;
    String plain(String text) => text.replaceAll('\r\n', '\n').trim();
    return ours.title.trim() == note.title.trim() && plain(ours.body) == plain(note.body);
  }

  /// Версия из базы при конфликте — новой вещью рядом, с тегом «конфликт»: её запишет писатель.
  Future<void> _keepOurs(Item ours) async {
    final id = const Uuid().v4();
    await _db.into(_db.items).insert(
      ItemsCompanion.insert(
        id: id,
        kind: ours.kind,
        title: '${ours.title} (Stowa)',
        body: Value(ours.body),
        url: Value(ours.url),
        folderId: Value(ours.folderId),
        sortedBy: Value(ours.sortedBy),
        sortState: Value(ours.sortState),
        createdAt: ours.createdAt,
        updatedAt: _clock(),
      ),
    );
    final tags = await (_db.select(_db.itemTags)..where((t) => t.itemId.equals(ours.id))).get();
    for (final tag in tags) {
      await _db.into(_db.itemTags).insertOnConflictUpdate(ItemTagsCompanion.insert(itemId: id, tagId: tag.tagId, source: tag.source));
    }
    await _db.into(_db.itemTags).insertOnConflictUpdate(ItemTagsCompanion.insert(itemId: id, tagId: await _tagFor(conflictTag), source: TagSource.user));
  }

  /// `id` в свойства чужой заметки — единственная правка её файла.
  Future<void> _writeId(File file, String text, String id) async {
    final line = vaultProperty('id', id).single;
    final normalized = text.replaceAll('\r\n', '\n');
    final String updated;
    if (normalized.startsWith('---\n')) {
      final rest = normalized.substring(4);
      final withoutOld = rest.replaceFirst(RegExp(r'^id:.*\n', multiLine: true), '');
      updated = '---\n$line\n$withoutOld';
    } else {
      updated = '---\n$line\n---\n$normalized';
    }
    final temp = File(p.join(file.parent.path, '.${p.basename(file.path)}.tmp'));
    await temp.writeAsString(updated, flush: true);
    await temp.rename(file.path);
  }

  Future<void> _restoreMeta(String name) async {
    final file = File(_absolute(metaFile(name)));
    if (!await file.exists()) return;
    final json = jsonDecode(await file.readAsString()) as Map<String, Object?>;
    await _quietly(() async {
      for (final table in vaultMetaTables[name]!) {
        for (final row in (json[table] as List? ?? const []).whereType<Map<String, Object?>>()) {
          await _insertRow(table, row);
        }
      }
    });
  }

  Future<void> _restoreFactsFile(File file) async {
    final id = p.basenameWithoutExtension(file.path);
    if (!await file.exists() || await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull() == null) return;
    final json = await _readJson(file);
    if (json == null) return;
    await _quietly(() => _applyFacts(id, json));
  }

  // добытое о заметке из её файла: факты, прогоны правил, расшифровка; зовётся внутри транзакции
  Future<void> _applyFacts(String id, Map<String, Object?> json) async {
    await (_db.delete(_db.facts)..where((t) => t.itemId.equals(id))).go();
    await (_db.delete(_db.extractorRuns)..where((t) => t.itemId.equals(id))).go();
    for (final row in (json['facts'] as List? ?? const []).whereType<Map<String, Object?>>()) {
      await _insertRow('facts', row);
    }
    for (final row in (json['runs'] as List? ?? const []).whereType<Map<String, Object?>>()) {
      await _insertRow('extractor_runs', row);
    }
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(transcript: Value(json['transcript'] as String?), aiDescription: Value(json['ai_description'] as String?)),
    );
    await refreshFactsText(_db, id);
  }

  // строка таблицы как её записал писатель: поля как есть
  Future<void> _insertRow(String table, Map<String, Object?> row) async {
    final columns = row.keys.toList();
    await _db.customStatement(
      'INSERT OR REPLACE INTO $table (${columns.join(', ')}) VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final column in columns) row[column]],
    );
  }

  /// Своя правка базы, которую не надо писать обратно в файлы: флаг глушит триггеры.
  Future<void> _quietly(Future<void> Function() change) => _db.transaction(() async {
    await _db.into(_db.vaultFlags).insertOnConflictUpdate(VaultFlagsCompanion.insert(name: 'importing'));
    try {
      await change();
    } finally {
      await (_db.delete(_db.vaultFlags)..where((t) => t.name.equals('importing'))).go();
    }
  });

  String _absolute(String relative) => vaultAbsolute(_root!.path, relative);
}

/// Прочитанная заметка, которая ждёт записи в базу.
// вид заметки-файла по типу файла
// тот же выбор, что у сохранения из приложения: картинка — только то, что умеем показать
ItemKind _looseKind(String mime) => detectKind(mime: mime);

/// Сверка завела копию «(Stowa)»: файл заметки и правка в приложении разошлись текстом.
/// Не падение — отметка для отчёта об ошибках, чтобы такие случаи было видно.
class VaultClashCopy implements Exception, QuietReport {
  const VaultClashCopy();

  @override
  String toString() => 'VaultClashCopy';
}

class _Incoming {
  const _Incoming({
    required this.id,
    required this.relative,
    required this.place,
    required this.note,
    required this.text,
    required this.newId,
    required this.exists,
    required this.deleted,
    required this.clash,
    required this.conflict,
    required this.attachments,
  });

  final String id;

  /// Где лежит файл.
  final String relative;

  /// Путь, по которому ищется папка: у корзины — без «.trash/».
  final String place;
  final VaultNote note;
  final String text;

  /// Заметка без своего id (Obsidian) или копия: id выдан здесь и дописывается в файл.
  final bool newId;
  final bool exists;
  final bool deleted;
  final bool clash;
  final bool conflict;
  final List<String> attachments;
}
