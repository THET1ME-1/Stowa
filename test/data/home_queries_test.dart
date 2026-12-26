import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/theme/folder_palette.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/folders_repository.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/data/repositories/tags_repository.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/reminder_actions.dart';

final _day = DateTime(2026, 11, 2, 12);

Future<void> _item(AppDatabase db, String id, {String? folder, String? image, int minutes = 0, bool deleted = false}) async {
  final at = _day.add(Duration(minutes: minutes));
  await db.into(db.items).insert(ItemsCompanion.insert(
        id: id,
        kind: image == null ? ItemKind.note : ItemKind.image,
        title: 'Вещь $id',
        folderId: Value(folder),
        createdAt: at,
        updatedAt: at,
        deletedAt: Value(deleted ? at : null),
      ));
  if (image != null) {
    await db.into(db.attachments).insert(
          AttachmentsCompanion.insert(id: 'a$id', itemId: id, path: image, mime: 'image/jpeg', size: 1),
        );
  }
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  test('папки со счётом живых вещей, обложками и последними заголовками', () async {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'refs', name: 'Референсы', icon: 'palette', shape: 'squircle'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'car', name: 'Машина', icon: 'directions_car', shape: 'pill', sortOrder: const Value(1)));
    await _item(db, '1', folder: 'refs', image: 'p/1.jpg', minutes: 1);
    await _item(db, '2', folder: 'refs', image: 'p/2.jpg', minutes: 2);
    await _item(db, '3', folder: 'refs', minutes: 3);
    await _item(db, '4', folder: 'refs', image: 'p/4.jpg', minutes: 4, deleted: true);
    await _item(db, '5', folder: 'car', minutes: 5);

    final folders = await FoldersRepository(db).watchAll().first;
    expect(folders.map((folder) => folder.name), ['Референсы', 'Машина']);
    final refs = folders.first;
    expect(refs.count, 3);
    expect(refs.covers, ['p/2.jpg', 'p/1.jpg']);
    expect(refs.recentTitles.first, 'Вещь 3');
    expect(folders.last.count, 1);
  });

  // хозяин 22.11: «А где сам холст в главном меню?» — карточка холста была одним названием,
  // её не узнать среди картинок; обложка — первая картинка на холсте
  test('холст на главной: обложка — первая картинка на нём, пропорция — её карточки', () async {
    const document = '{"nodes":['
        '{"id":"t","type":"text","text":"Мышки","x":0,"y":0,"width":200,"height":100},'
        '{"id":"a","type":"file","file":"Вложения/мышь.pdf","x":0,"y":200,"width":300,"height":200},'
        '{"id":"b","type":"file","file":"Вложения/IMG-20261122-195200.png","x":400,"y":0,"width":320,"height":240},'
        '{"id":"c","type":"file","file":"Вложения/коврик.jpg","x":800,"y":0,"width":300,"height":300}'
        '],"edges":[]}';
    await db.into(db.items).insert(ItemsCompanion.insert(id: 'c', kind: ItemKind.canvas, title: 'Мышки', document: const Value(document), createdAt: _day, updatedAt: _day));
    await db.into(db.items).insert(ItemsCompanion.insert(id: 'e', kind: ItemKind.canvas, title: 'Пустой', document: const Value('{"nodes":[],"edges":[]}'), createdAt: _day, updatedAt: _day));
    final cards = {for (final card in await ItemsRepository(db).watchRecent().first) card.id: card};
    expect(cards['c']!.thumbPath, 'Вложения/IMG-20261122-195200.png');
    expect(cards['c']!.thumbRatio, closeTo(0.75, 0.001));
    expect(cards['e']!.thumbPath, isNull);
  });

  test('мёртвая ссылка на карточке: с копией статьи и без неё; живая — без пометки', () async {
    for (final id in ['copy', 'bare', 'alive']) {
      await db.into(db.items).insert(ItemsCompanion.insert(
            id: id,
            kind: ItemKind.link,
            title: id,
            url: Value('https://$id.md'),
            goneAt: Value(id == 'alive' ? null : _day),
            createdAt: _day,
            updatedAt: _day,
          ));
    }
    await db.into(db.facts).insert(FactsCompanion.insert(id: 'f', itemId: 'copy', extractor: 'article', kind: FactKind.articleText, value: 'текст'));
    final cards = {for (final card in await ItemsRepository(db).watchRecent().first) card.id: card};
    expect((cards['copy']!.gone, cards['copy']!.hasCopy), (true, true));
    expect((cards['bare']!.gone, cards['bare']!.hasCopy), (true, false));
    expect(cards['alive']!.gone, isFalse);
  });

  test('цвет папки: выбранный из палитры, без выбора — по месту в списке; заметка берёт цвет своей папки', () async {
    final folders = FoldersRepository(db);
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'a', name: 'Первая', icon: 'folder', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'b', name: 'Вторая', icon: 'folder', shape: 'pill', sortOrder: const Value(1)));
    await _item(db, 'n', folder: 'b');
    await _item(db, 'loose');

    var cards = {for (final card in await folders.watchAll().first) card.id: card};
    expect(cards['a']!.color, FolderPalette.colors['coral']);
    expect(cards['b']!.color, FolderPalette.colors['tangerine']);

    await folders.setLook('b', icon: 'eco', shape: 'gem', color: 'mint');
    cards = {for (final card in await folders.watchAll().first) card.id: card};
    expect(cards['b']!.colorKey, 'mint');
    expect(cards['b']!.color, FolderPalette.colors['mint']);

    final recent = {for (final card in await ItemsRepository(db).watchRecent().first) card.id: card};
    expect(recent['n']!.folderColor, FolderPalette.colors['mint']);
    expect(recent['loose']!.folderColor, isNull);
  });

  test('закреплённые: свежезакреплённая первой, в ленте последних их нет, открепление возвращает', () async {
    final items = ItemsRepository(db);
    for (final (id, minutes) in [('a', 1), ('b', 2), ('c', 3)]) {
      await _item(db, id, minutes: minutes);
    }
    await items.setPinned('a', _day.add(const Duration(hours: 1)));
    await items.setPinned('b', _day.add(const Duration(hours: 2)));
    final pinned = await items.watchPinned().first;
    expect([for (final card in pinned) card.id], ['b', 'a']);
    expect(pinned.first.pinned, isTrue);
    expect([for (final card in await items.watchRecent().first) card.id], ['c']);
    await items.setPinned('b', null);
    expect([for (final card in await items.watchPinned().first) card.id], ['a']);
    expect([for (final card in await items.watchRecent().first) card.id], ['c', 'b']);
    // удалённая из закреплённых пропадает
    await items.softDelete('a', _day);
    expect(await items.watchPinned().first, isEmpty);
  });

  test('порядок папок: выбранные встают первыми, вложенные и остальные — следом, цвет у папок без выбора прежний', () async {
    final folders = FoldersRepository(db);
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'a', name: 'Рецепты', icon: 'restaurant', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'b', name: 'Машина', icon: 'directions_car', shape: 'pill', sortOrder: const Value(1)));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'inner', name: 'Шины', icon: 'tire_repair', shape: 'pill', sortOrder: const Value(2), parentId: const Value('b')));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'c', name: 'Работа', icon: 'work', shape: 'pill', sortOrder: const Value(3), color: const Value('sky')));
    final before = {for (final card in await folders.watchAll().first) card.id: card.color};

    await folders.reorder(['c', 'b', 'a']);
    final after = await folders.watchAll().first;
    expect([for (final card in after) if (card.parentId == null) card.id], ['c', 'b', 'a']);
    expect({for (final card in after) card.id: card.color}, before);
    // вложенная осталась на месте внутри своей
    expect(after.singleWhere((card) => card.id == 'inner').parentId, 'b');
  });

  test('удалённая папка не показывается', () async {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'x', name: 'Старое', icon: 'folder', shape: 'gem', deletedAt: Value(_day)));
    expect(await FoldersRepository(db).watchAll().first, isEmpty);
  });

  test('закреплённые теги по порядку и с числом вещей', () async {
    final tags = TagsRepository(db, clock: () => _day);
    final car = await tags.ensure('машина');
    final food = await tags.ensure('рецепт');
    await tags.ensure('прочее');
    await (db.update(db.tags)..where((t) => t.id.equals(car.id))).write(const TagsCompanion(pinned: Value(true), pinOrder: Value(2), iconValue: Value('directions_car')));
    await (db.update(db.tags)..where((t) => t.id.equals(food.id))).write(const TagsCompanion(pinned: Value(true), pinOrder: Value(1)));
    await _item(db, '1');
    await _item(db, '2');
    await _item(db, '3', deleted: true);
    for (final id in ['1', '2', '3']) {
      await db.into(db.itemTags).insert(ItemTagsCompanion.insert(itemId: id, tagId: car.id, source: TagSource.inline));
    }

    final pinned = await tags.watchPinned().first;
    expect(pinned.map((tag) => tag.name), ['рецепт', 'машина']);
    expect(pinned.last.count, 2);
    expect(pinned.last.iconValue, 'directions_car');
    expect(pinned.first.count, 0);
  });

  test('новая папка из строки: имя с заглавной, своя форма, в конце списка', () async {
    final folders = FoldersRepository(db);
    await folders.create('книги');
    final created = await folders.create('беспроводные возможности');
    expect(created.name, 'Беспроводные возможности');
    final all = await folders.watchAll().first;
    expect(all.map((folder) => folder.name), ['Книги', 'Беспроводные возможности']);
    expect(all.first.shape, isNot(all.last.shape));
  });

  test('«Готово» у напоминания убирает его из ближайших, вещь остаётся', () async {
    await _item(db, '1');
    await (db.update(db.items)..where((t) => t.id.equals('1'))).write(ItemsCompanion(reminderAt: Value(_day.add(const Duration(hours: 1)))));
    final items = ItemsRepository(db);
    expect(await items.watchUpcoming(_day).first, hasLength(1));

    await items.clearReminder('1');
    expect(await items.watchUpcoming(_day).first, isEmpty);
    expect(await items.watchRecent().first, hasLength(1));
  });

  test('кнопки уведомления: «Через час» переносит, «Готово» снимает', () async {
    await _item(db, '1');
    await db.update(db.items).write(ItemsCompanion(body: const Value('Вещь 1\nвзять паспорт'), reminderAt: Value(_day)));
    final items = ItemsRepository(db);

    final again = await handleReminderAction(items, actionId: reminderSnooze, itemId: '1', now: _day);
    expect((again!.id, again.title, again.body, again.at), ('1', 'Вещь 1', 'взять паспорт', _day.add(const Duration(hours: 1))));
    expect((await items.watchReminders().first).single.at, _day.add(const Duration(hours: 1)));

    expect(await handleReminderAction(items, actionId: reminderDone, itemId: '1', now: _day), isNull);
    expect(await items.watchReminders().first, isEmpty);
  });

  group('напоминание заранее', () {
    final event = _day.add(const Duration(days: 1));
    late ItemsRepository items;
    setUp(() async {
      await _item(db, '1');
      items = ItemsRepository(db, clock: () => _day);
      await items.setReminder('1', event, before: [1440 ~/ 2, 60, 0]);
    });
    Future<Item> saved() => db.select(db.items).getSingle();
    Future<List<DateTime>> rings() async => [for (final one in await items.watchReminders().first) one.at];

    test('у заметки столько звонков, сколько отметок, а время события одно', () async {
      expect(await rings(), [event.subtract(const Duration(hours: 12)), event.subtract(const Duration(hours: 1)), event]);
      expect((await items.watchUpcoming(_day).first).single.reminderAt, event);
    });

    test('«Через час» на раннем не двигает событие и не стирает остальные отметки', () async {
      final early = event.subtract(const Duration(hours: 12));
      final again = await handleReminderAction(items, actionId: reminderSnooze, itemId: '1', now: early);
      expect(again!.at, early.add(const Duration(hours: 1)));
      expect((await saved()).reminderAt, event);
      expect(await rings(), [early, early.add(const Duration(hours: 1)), event.subtract(const Duration(hours: 1)), event]);
    });

    test('«Через час» позже начала не звенит', () async {
      final again = await handleReminderAction(items, actionId: reminderSnooze, itemId: '1', now: event.subtract(const Duration(minutes: 40)));
      expect(again!.at, event);
      expect(await rings(), hasLength(3));
    });

    test('«Через час» в срок переносит напоминание, прошедшие отметки уходят', () async {
      final again = await handleReminderAction(items, actionId: reminderSnooze, itemId: '1', now: event);
      expect(again!.at, event.add(const Duration(hours: 1)));
      expect(((await saved()).reminderAt, (await saved()).remindBefore), (event.add(const Duration(hours: 1)), null));
    });

    test('«Понятно» ничего не меняет', () async {
      expect(await handleReminderAction(items, actionId: reminderSeen, itemId: '1', now: _day), isNull);
      expect(await rings(), hasLength(3));
    });

    test('сняли и вернули — отметки на месте', () async {
      final before = await items.clearReminder('1');
      expect(await rings(), isEmpty);
      expect((await saved()).remindBefore, isNull);
      await items.restoreReminder('1', before);
      expect((await saved()).remindBefore, '720,60,0');
    });

    test('скрытая звенит столько же раз и без времени события', () async {
      await db.into(db.folders).insert(FoldersCompanion.insert(id: 'h', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
      await db.update(db.items).write(const ItemsCompanion(folderId: Value('h')));
      final hidden = await items.watchReminders(hiddenTitle: 'Скрыто', when: (event, from) => 'В ${event.hour}').first;
      expect(hidden, hasLength(3));
      expect(hidden.map((one) => (one.id, one.title, one.body)).toSet(), {('hidden:1', 'Скрыто', '')});
    });
  });

  test('заметка для запуска: последняя открытая живая, случайная только из живых', () async {
    final items = ItemsRepository(db);
    expect(await items.lastOpenedId(), isNull);
    expect(await items.randomId(), isNull);

    await _item(db, '1');
    await _item(db, '2');
    await _item(db, '3', deleted: true);
    await items.markOpened('1', _day.add(const Duration(hours: 2)));
    await items.markOpened('2', _day.add(const Duration(hours: 1)));
    await items.markOpened('3', _day.add(const Duration(hours: 3)));
    expect(await items.lastOpenedId(), '1');

    final seen = {for (var round = 0; round < 30; round++) await items.randomId()};
    expect(seen, {'1', '2'});
  });
}
