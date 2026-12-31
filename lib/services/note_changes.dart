import 'package:drift/drift.dart';

import '../data/db/database.dart';
import '../data/repositories/history_repository.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/tags_repository.dart';
import '../domain/ask_contract.dart';
import '../domain/models.dart';
import '../domain/note_blocks.dart' show embedLine, embedPath;
import '../domain/note_edit.dart';
import '../domain/reminder_leads.dart' show packLeads, unpackLeads;
import 'ai_worker.dart' show createAiFolder;
import 'capture_service.dart';

/// Что поручение сделало с одной готовой заметкой: из этого рисуется «Что изменилось» и по этому
/// же «Отменить» возвращает как было.
class NoteChange {
  const NoteChange({
    required this.id,
    required this.title,
    this.deleted = false,
    this.titleBefore = '',
    this.before = '',
    this.after = '',
    this.moved = false,
    this.folderFrom,
    this.folderTo,
    this.folderToId,
    this.placed,
    this.addedTags = const [],
    this.removedTags = const [],
    this.reminded = false,
    this.reminderFrom,
    this.reminderTo,
    this.leadsTo = const [0],
    this.attached = const [],
  });

  NoteChange _with(List<({String id, String name})> attached) => NoteChange(
    id: id,
    title: title,
    titleBefore: titleBefore,
    before: before,
    after: after,
    moved: moved,
    folderFrom: folderFrom,
    folderTo: folderTo,
    folderToId: folderToId,
    placed: placed,
    addedTags: addedTags,
    removedTags: removedTags,
    reminded: reminded,
    reminderFrom: reminderFrom,
    reminderTo: reminderTo,
    leadsTo: leadsTo,
    attached: attached,
  );

  /// Файлы поручения, которые легли в заметку: номер вложения и имя.
  final List<({String id, String name})> attached;

  final String id;

  /// Название после правки.
  final String title;
  final bool deleted;
  final String titleBefore;
  final String before;
  final String after;

  final bool moved;
  final String? folderFrom;
  final String? folderTo;
  final String? folderToId;

  /// Где заметка лежала и кто её туда положил.
  final ({String? folderId, SortedBy by, SortState state})? placed;
  final List<String> addedTags;
  final List<String> removedTags;
  final bool reminded;

  /// Каким напоминание было целиком: «Отменить» возвращает и отметки «за сколько».
  final RemindState? reminderFrom;
  final DateTime? reminderTo;
  final List<int> leadsTo;

  bool get rewritten => !deleted && before != after;
  bool get renamed => !deleted && title != titleBefore;

  bool get _nothing => !deleted && !rewritten && !renamed && !moved && addedTags.isEmpty && removedTags.isEmpty && !reminded && attached.isEmpty;
}

/// Правит и удаляет заметки по ответу модели. Каждая заметка перечитывается перед записью: пока
/// модель думала, её могли поправить или удалить. Прежний текст всегда уходит в историю.
class NoteChanges {
  NoteChanges(this._db, this._items, this._capture) : _history = HistoryRepository(_db, _items), _tags = TagsRepository(_db);

  final CaptureService _capture;
  final AppDatabase _db;
  final ItemsRepository _items;
  final HistoryRepository _history;
  final TagsRepository _tags;

  Future<Item?> _alive(String id) => (_db.select(_db.items)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();

  /// Сделать, что просила модель. [seen] — время правки заметки, какой её видела модель.
  /// [missed] — сколько просьб не подошло: кусок текста уже другой, заметки больше нет.
  /// [files] — приложенное к поручению, на него указывают номера [AskEdit.attach].
  Future<({List<NoteChange> done, int missed, List<String> folderIds})> apply({
    required List<AskEdit> edits,
    required List<String> delete,
    required Map<String, DateTime> seen,
    required DateTime at,
    List<PickedFile> files = const [],
    // язык подписей новых графиков
    String? lang,
  }) async {
    final done = <NoteChange>[];
    final created = <String>[];
    var missed = 0;
    for (final edit in edits) {
      final result = await _db.transaction(() => _edit(edit, seen[edit.id], at, created, lang));
      missed += result.missed;
      var change = result.change;
      // файлы — после транзакции: хранитель переносит их сам и пишет в базу своими
      if (change != null && edit.attach.isNotEmpty) change = change._with(await _attach(edit.id, [for (final index in edit.attach) files[index]]));
      if (change != null && !change._nothing) done.add(change);
    }
    for (final id in delete) {
      final item = await _alive(id);
      // заметку правили после того, как модель её прочла: удалять уже другую нельзя
      if (item == null || item.updatedAt != seen[id]) {
        missed++;
        continue;
      }
      await _items.softDelete(id, at);
      done.add(NoteChange(id: id, title: item.title, titleBefore: item.title, before: item.body, deleted: true));
    }
    return (done: done, missed: missed, folderIds: created);
  }

  Future<List<({String id, String name})>> _attach(String id, List<PickedFile> files) async {
    final kept = await _capture.attach(id, [for (final file in files) await _capture.files.spare(file)]);
    final rows = await (_db.select(_db.attachments)..where((t) => t.id.isIn(kept))..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    return [for (final row in rows) (id: row.id, name: _nameOf(row.path))];
  }

  // во входящих файл лежит с номером порядка: «0_договор.pdf»
  static String _nameOf(String path) => path.split('/').last.replaceFirst(RegExp(r'^\d+_'), '');

  /// Убрать приложенное поручением и вставки, которые дописал в текст писатель хранилища.
  Future<void> _detach(NoteChange change, DateTime at) async {
    final ids = [for (final one in change.attached) one.id];
    final rows = await (_db.select(_db.attachments)..where((t) => t.id.isIn(ids))).get();
    await _capture.files.drop(ids);
    final item = await _alive(change.id);
    if (item == null || rows.isEmpty) return;
    final paths = [for (final row in rows) row.path];
    bool ours(String line) {
      final name = embedLine.firstMatch(line)?.group(1)?.trim();
      return name != null && embedPath(name, paths) != null;
    }

    final lines = item.body.split('\n');
    final left = [for (final line in lines) if (!ours(line)) line];
    if (left.length == lines.length) return;
    final body = left.join('\n').trimRight();
    await _items.setBody(change.id, body == change.after.trimRight() ? change.after : body, at);
  }

  /// [change] есть всегда, когда заметка жива, — и пустой: к нему ещё лягут файлы.
  Future<({NoteChange? change, int missed})> _edit(AskEdit edit, DateTime? seen, DateTime at, List<String> created, String? lang) async {
    final item = await _alive(edit.id);
    if (item == null) return (change: null, missed: 1);
    var missed = 0;
    // у старых коротких заметок весь текст — в заголовке
    final before = item.body.trim().isEmpty && !isDocumentKind(item.kind) ? item.title : item.body;
    var body = before;
    if (edit.body case final whole?) {
      if (item.updatedAt == seen) {
        body = keepBlocks(body, whole);
      } else {
        missed++;
      }
    }
    for (final change in edit.replace) {
      final next = changeText(body, change);
      if (next == null) {
        missed++;
      } else {
        body = next;
      }
    }
    if (edit.append case final added?) body = appendText(body, added);
    if (edit.charts.isNotEmpty) {
      body = addCharts(body, [for (final chart in edit.charts) chart.copyWith(lang: lang, goalAt: chart.goal == null ? null : at)], title: item.title);
    }
    final title = edit.title ?? (body == before ? item.title : titleAfter(title: item.title, before: before, after: body));
    final text = body == before ? item.body : body;
    if (title != item.title || text != item.body) await _history.restoreText(item.id, title: title, body: text, at: at);

    final folderTo = edit.folderId ?? (edit.newFolder == null ? null : await _folder(edit.newFolder!.name, edit.newFolder!.icon, created));
    final moved = folderTo != null && folderTo != item.folderId;
    if (moved) {
      // решение модели: папку оно меняет, а угадыватель на нём не учится
      await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(
        ItemsCompanion(folderId: Value(folderTo), sortedBy: const Value(SortedBy.ai), sortState: const Value(SortState.sorted), updatedAt: Value(at)),
      );
    }

    final own = {for (final tag in await _tagsOf(item.id)) tag};
    final added = [for (final name in edit.addTags) if (!own.contains(name)) name];
    final removed = [for (final name in edit.removeTags) if (own.contains(name)) name];
    for (final name in added) {
      await _db.into(_db.itemTags).insert(ItemTagsCompanion.insert(itemId: item.id, tagId: (await _tags.ensure(name)).id, source: TagSource.ai), mode: InsertMode.insertOrIgnore);
    }
    for (final name in removed) {
      await _tags.unlink(item.id, name);
    }

    final reminder = edit.clearReminder ? null : edit.reminder ?? item.reminderAt;
    // время перенесли, а «за сколько» не назвали — отметки остаются прежние
    final leads = edit.remindBefore ?? (item.reminderAt == null && reminder != null ? _capture.remindLeads : unpackLeads(item.remindBefore));
    final reminded = reminder != item.reminderAt || (reminder != null && packLeads(leads) != item.remindBefore);
    if (reminded) await _items.setReminder(item.id, reminder, before: leads);

    final change = NoteChange(
      id: item.id,
      title: title,
      titleBefore: item.title,
      before: item.body,
      after: text,
      moved: moved,
      folderFrom: moved ? await _folderName(item.folderId) : null,
      folderTo: moved ? await _folderName(folderTo) : null,
      folderToId: moved ? folderTo : null,
      placed: moved ? (folderId: item.folderId, by: item.sortedBy, state: item.sortState) : null,
      addedTags: added,
      removedTags: removed,
      reminded: reminded,
      reminderFrom: (at: item.reminderAt, before: item.remindBefore, again: item.remindAgain, repeat: item.remindRepeat),
      reminderTo: reminder,
      leadsTo: leads,
    );
    return (change: change, missed: missed);
  }

  Future<String> _folder(String name, String icon, List<String> created) async {
    final known = {for (final folder in await _db.select(_db.folders).get()) folder.id};
    final id = await createAiFolder(_db, name, icon);
    if (!known.contains(id)) created.add(id);
    return id;
  }

  Future<String?> _folderName(String? id) async => id == null ? null : (await (_db.select(_db.folders)..where((t) => t.id.equals(id))).getSingleOrNull())?.name;

  Future<List<String>> _tagsOf(String id) async => [
    for (final row in await _db.customSelect('SELECT tags.name AS name FROM item_tags JOIN tags ON tags.id = item_tags.tag_id WHERE item_tags.item_id = ?', variables: [Variable.withString(id)]).get())
      row.read<String>('name'),
  ];

  /// Вернуть как было. Чего человек коснулся после ИИ, то остаётся его.
  Future<void> undo(List<NoteChange> changes, DateTime at) async {
    for (final change in changes.reversed) {
      if (change.deleted) {
        await _items.restore(change.id);
        continue;
      }
      if (change.attached.isNotEmpty) await _detach(change, at);
      await _db.transaction(() async {
        final item = await _alive(change.id);
        if (item == null) return;
        if ((change.rewritten || change.renamed) && item.title == change.title && item.body == change.after) {
          await _history.restoreText(item.id, title: change.titleBefore, body: change.before, at: at);
        }
        if (change.placed case final placed? when item.folderId == change.folderToId) {
          await (_db.update(_db.items)..where((t) => t.id.equals(item.id))).write(
            ItemsCompanion(folderId: Value(placed.folderId), sortedBy: Value(placed.by), sortState: Value(placed.state), updatedAt: Value(at)),
          );
        }
        for (final name in change.addedTags) {
          await _tags.unlink(item.id, name);
        }
        for (final name in change.removedTags) {
          await _tags.link(item.id, name);
        }
        if (change.reminded && item.reminderAt == change.reminderTo) await _items.restoreReminder(item.id, change.reminderFrom);
      });
    }
  }
}
