import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/domain/models.dart';

// листание заметок свайпом: соседи по времени, как в ленте
final _day = DateTime(2026, 12, 14, 12);

Future<void> _item(AppDatabase db, String id, int minutes, {String? folder, ItemKind kind = ItemKind.note, bool deleted = false}) async {
  final at = _day.add(Duration(minutes: minutes));
  await db.into(db.items).insert(ItemsCompanion.insert(
        id: id,
        kind: kind,
        title: 'Заметка $id',
        folderId: Value(folder),
        createdAt: at,
        updatedAt: at,
        deletedAt: Value(deleted ? at : null),
      ));
}

void main() {
  late AppDatabase db;
  late ItemsRepository items;
  setUp(() {
    db = AppDatabase.memory();
    items = ItemsRepository(db);
  });
  tearDown(() => db.close());

  test('прошлая — раньше по времени, следующая — позже; у крайних соседа нет', () async {
    await _item(db, 'a', 1);
    await _item(db, 'b', 2);
    await _item(db, 'c', 3);
    expect(await items.neighbor('b', const NoteScope.all(), older: true), 'a');
    expect(await items.neighbor('b', const NoteScope.all(), older: false), 'c');
    expect(await items.neighbor('a', const NoteScope.all(), older: true), isNull);
    expect(await items.neighbor('c', const NoteScope.all(), older: false), isNull);
  });

  test('заметки в одну минуту идут в порядке ленты, не перескакивая друг через друга', () async {
    await _item(db, 'x', 5);
    await _item(db, 'y', 5);
    await _item(db, 'z', 5);
    expect(await items.neighbor('y', const NoteScope.all(), older: true), 'x');
    expect(await items.neighbor('y', const NoteScope.all(), older: false), 'z');
  });

  test('корзина, холст, база и рисунок пропускаются', () async {
    await _item(db, 'a', 1);
    await _item(db, 'gone', 2, deleted: true);
    await _item(db, 'canvas', 3, kind: ItemKind.canvas);
    await _item(db, 'base', 4, kind: ItemKind.base);
    await _item(db, 'drawing', 5, kind: ItemKind.drawing);
    await _item(db, 'b', 6, kind: ItemKind.link);
    expect(await items.neighbor('a', const NoteScope.all(), older: false), 'b');
    expect(await items.neighbor('b', const NoteScope.all(), older: true), 'a');
  });

  test('из папки листаются только её заметки; «Без папки» — только без папки', () async {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'books', name: 'Книги', icon: 'book', shape: 'pill'));
    await _item(db, 'b1', 1, folder: 'books');
    await _item(db, 'loose1', 2);
    await _item(db, 'b2', 3, folder: 'books');
    await _item(db, 'loose2', 4);
    expect(await items.neighbor('b1', const NoteScope.folder('books'), older: false), 'b2');
    expect(await items.neighbor('b2', const NoteScope.folder('books'), older: false), isNull);
    expect(await items.neighbor('loose1', const NoteScope.folder(null), older: false), 'loose2');
    expect(await items.neighbor('loose2', const NoteScope.folder(null), older: true), 'loose1');
    // со всеми — подряд, папка не важна
    expect(await items.neighbor('b1', const NoteScope.all(), older: false), 'loose1');
  });

  test('видимый список (фильтр, сортировка по имени): листается по нему, удалённые и холст пропускаются', () async {
    await _item(db, 'k', 1);
    await _item(db, 'm', 2);
    await _item(db, 'gone', 3, deleted: true);
    await _item(db, 'canvas', 4, kind: ItemKind.canvas);
    await _item(db, 'z', 5);
    // порядок экрана: от прошлой к следующей
    const scope = NoteScope.list(['z', 'gone', 'canvas', 'k', 'm']);
    expect(await items.neighbor('k', scope, older: true), 'z');
    expect(await items.neighbor('z', scope, older: false), 'k');
    expect(await items.neighbor('k', scope, older: false), 'm');
    expect(await items.neighbor('m', scope, older: false), isNull);
    expect(await items.neighbor('z', scope, older: true), isNull);
    // заметки нет в списке (открыли не из него) — листать некуда
    expect(await items.neighbor('none', scope, older: true), isNull);
  });
}
