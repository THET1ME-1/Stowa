import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/data/repositories/tags_repository.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/ask_service.dart';
import 'package:stowa/services/capture_service.dart';

// Поручение правит, раскладывает и удаляет готовые заметки (22.12.2026).
void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late Directory home;
  final now = DateTime(2026, 12, 22, 12);
  late List<Map<String, Object?>> sent;
  late List<Future<http.Response> Function()> replies;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.memory();
    home = await Directory.systemTemp.createTemp('stowa_ask_edit');
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-test');
    await settings.saveConsent('openrouter.ai');
    sent = [];
    replies = [];
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'food', name: 'Еда', icon: 'restaurant', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
  });
  tearDown(() async {
    await db.close();
    await home.delete(recursive: true);
  });

  void reply(Map<String, Object?> json, {Future<void> Function()? before}) => replies.add(() async {
    await before?.call();
    return http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {'content': jsonEncode({'notes': <Object?>[], 'edits': <Object?>[], 'delete': <Object?>[], 'search': <Object?>[], 'sources': <Object?>[], ...json})},
          },
        ],
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });

  Map<String, Object?> edit(String id, Map<String, Object?> json) => {
    'id': id, 'title': null, 'body': null, 'replace': <Object?>[], 'append': null, 'folder_id': null, 'new_folder': null, //
    'add_tags': <String>[], 'remove_tags': <String>[], 'reminder': null, ...json,
  };
  Map<String, Object?> swap(String find, String text) => {'find': find, 'with': text, 'everywhere': false};

  AskService service() => AskService(
    db,
    settings: settings,
    http: MockClient((request) async {
      sent.add(jsonDecode(request.body) as Map<String, Object?>);
      return replies.removeAt(0)();
    }),
    clock: () => now,
    timeZone: 'Europe/Chisinau',
    capture: CaptureService(db, tags: TagsRepository(db), filesRoot: home, clock: () => now),
    items: ItemsRepository(db, clock: () => now),
  );

  Future<void> add(String id, String text, {String? folder, String? title, ItemKind kind = ItemKind.note, DateTime? at}) async {
    final written = at ?? now.subtract(const Duration(minutes: 2));
    await db.into(db.items).insert(ItemsCompanion.insert(id: id, kind: kind, title: title ?? text.split('\n').first, body: Value(text), folderId: Value(folder), createdAt: written, updatedAt: written));
  }

  Future<Item> item(String id) => (db.select(db.items)..where((t) => t.id.equals(id))).getSingle();
  Future<List<NoteVersion>> versions(String id) => (db.select(db.noteVersions)..where((t) => t.itemId.equals(id))).get();
  String userText(int index) => ((sent[index]['messages'] as List).last as Map)['content'] as String;
  Future<AskResult> ask(String text, {bool Function()? cancelled}) => service().run(AskRequest(text: text, sourceReason: 'Источник'), cancelled: cancelled);

  test('«добавь круговую диаграмму в заметку»: график встаёт под заголовок, слова целы, «Отменить» убирает', () async {
    const text = 'Бюджет на месяц\nАренда: 300\nЕда: 200';
    await add('budget', text);
    reply({'search': ['бюджет']});
    reply({'edits': [edit('budget', {'charts': [{'kind': 'ring', 'of': 'note', 'goal': null}]})]});
    final done = await ask('Добавь круговую диаграмму в бюджет') as AskDone;
    final body = (await item('budget')).body;
    expect((chartsIn(body).single.kind, chartsIn(body).single.of), (ChartKind.ring, 'note'));
    expect(body, allOf(startsWith('Бюджет на месяц\n\n```mermaid'), endsWith('Аренда: 300\nЕда: 200')));
    expect((await item('budget')).title, 'Бюджет на месяц');
    await service().undo(done);
    expect((await item('budget')).body, text);
  });

  test('отметить пункт: меняется одна строка, прежний текст — в истории, «Отменить» возвращает', () async {
    await add('list', '- [ ] молоко\n- [ ] хлеб', title: 'Покупки', folder: 'food');
    reply({'search': ['молоко']});
    reply({'edits': [edit('list', {'replace': [swap('- [ ] молоко', '- [x] молоко')]})]});
    final done = await ask('Отметь купленным молоко') as AskDone;
    expect((await item('list')).body, '- [x] молоко\n- [ ] хлеб');
    expect((await item('list')).title, 'Покупки');
    expect(done.ids, isEmpty);
    final change = done.changes.single;
    expect((change.title, change.deleted, change.before, change.after), ('Покупки', false, '- [ ] молоко\n- [ ] хлеб', '- [x] молоко\n- [ ] хлеб'));
    // правили две минуты назад: триггер истории молчит, снимок кладём сами
    expect((await versions('list')).single.body, '- [ ] молоко\n- [ ] хлеб');
    await service().undo(done);
    expect((await item('list')).body, '- [ ] молоко\n- [ ] хлеб');
  });

  test('«Отменить» не затирает то, что человек дописал после ИИ', () async {
    await add('list', '- [ ] молоко', title: 'Покупки');
    reply({'search': ['молоко']});
    reply({'edits': [edit('list', {'append': '- [ ] сыр', 'folder_id': 'food'})]});
    final done = await ask('Добавь сыр в покупки') as AskDone;
    expect((await item('list')).body, '- [ ] молоко\n- [ ] сыр');
    await ItemsRepository(db).setBody('list', '- [ ] молоко\n- [ ] сыр\n- [ ] вино', now);
    await service().undo(done);
    expect((await item('list')).body, '- [ ] молоко\n- [ ] сыр\n- [ ] вино');
    // остальное, чего человек не трогал, возвращается
    expect((await item('list')).folderId, isNull);
  });

  test('удаление — в корзину, «Отменить» достаёт', () async {
    await add('old', 'Старый список дел');
    await add('keep', 'Новый список дел');
    reply({'search': ['список дел']});
    reply({'delete': ['old']});
    final done = await ask('Удали старый список дел') as AskDone;
    expect((await item('old')).deletedAt, isNotNull);
    expect((await item('keep')).deletedAt, isNull);
    expect((done.changes.single.deleted, done.changes.single.title), (true, 'Старый список дел'));
    await service().undo(done);
    expect((await item('old')).deletedAt, isNull);
  });

  test('больше десяти удалений — сперва вопрос, без ответа ничего не удалено', () async {
    for (var index = 0; index < 12; index++) {
      await add('n$index', 'Черновик номер $index');
    }
    reply({'search': ['черновик']});
    reply({'delete': [for (var index = 0; index < 12; index++) 'n$index']});
    final asked = await ask('Удали черновики');
    expect(asked, isA<AskConfirm>());
    expect((asked as AskConfirm).deleting, hasLength(12));
    expect((await db.select(db.items).get()).where((one) => one.deletedAt != null), isEmpty);
    final done = await service().confirm(asked) as AskDone;
    expect(done.changes, hasLength(12));
    expect((await db.select(db.items).get()).where((one) => one.deletedAt == null), isEmpty);
  });

  test('заметку поменяли, пока модель думала: несошедшийся кусок и удаление пропускаются', () async {
    await add('list', '- [ ] молоко\n- [ ] хлеб', title: 'Покупки');
    await add('draft', 'Черновик покупок');
    reply({'search': ['молоко', 'черновик']});
    reply(
      {'edits': [edit('list', {'replace': [swap('- [ ] молоко', '- [x] молоко'), swap('- [ ] хлеб', '- [x] хлеб')]})], 'delete': ['draft']},
      before: () async {
        await ItemsRepository(db).setBody('list', '- [ ] хлеб', now);
        await ItemsRepository(db).setBody('draft', 'Черновик покупок, уже нужный', now);
      },
    );
    final done = await ask('Отметь всё и удали черновик') as AskDone;
    expect((await item('list')).body, '- [x] хлеб');
    expect((await item('draft')).deletedAt, isNull);
    expect(done.missed, 2);
  });

  test('ни одна правка не подошла — сказано, что менять нечего', () async {
    await add('list', '- [ ] хлеб', title: 'Покупки');
    reply({'search': ['хлеб']});
    reply({'edits': [edit('list', {'replace': [swap('кефир', 'сыр')]})]});
    final failed = await ask('Замени кефир на сыр') as AskFailed;
    expect(failed.reason, AskFailure.missed);
    expect(await versions('list'), isEmpty);
  });

  test('скрытое не показано, не правится и не удаляется', () async {
    await add('hidden', 'Тайный список молока', folder: 'secret');
    await add('list', 'Список молока');
    reply({'search': ['молока', '@recent', '@folder:secret']});
    reply({'edits': [edit('hidden', {'append': 'x'})], 'delete': ['hidden', 'list']});
    await ask('Удали списки молока');
    expect(userText(1), isNot(contains('Тайный')));
    expect((await item('hidden')).deletedAt, isNull);
    expect((await item('hidden')).body, 'Тайный список молока');
    expect((await item('list')).deletedAt, isNotNull);
  });

  test('последние заметки и вся папка — запросами @recent и @folder', () async {
    await add('a', 'Борщ', folder: 'food');
    await add('b', 'Мысль');
    reply({'search': ['@folder:food']});
    reply({'delete': ['a']});
    await ask('Удали всё из папки Еда');
    expect(userText(1), allOf(contains('Борщ'), isNot(contains('Мысль'))));
    reply({'search': ['@recent']});
    reply({'delete': ['b']});
    await ask('Удали последнюю заметку');
    expect(userText(3), contains('Мысль'));
    expect((await item('b')).deletedAt, isNotNull);
  });

  test('папка, метки, напоминание, название — и всё назад по «Отменить»', () async {
    await add('n', 'Рецепт борща');
    await TagsRepository(db).link('n', 'старое');
    reply({'search': ['борщ']});
    reply({
      'edits': [
        edit('n', {'title': 'Борщ', 'new_folder': {'name': 'Супы', 'icon': 'soup'}, 'add_tags': ['ужин'], 'remove_tags': ['старое'], 'reminder': '2026-12-23T18:00:00'}),
      ],
    });
    final done = await ask('Переложи борщ в новую папку Супы и напомни завтра в 18') as AskDone;
    var one = await item('n');
    final soups = await (db.select(db.folders)..where((t) => t.name.equals('Супы'))).getSingle();
    expect((one.title, one.folderId, one.sortedBy, one.reminderAt), ('Борщ', soups.id, SortedBy.ai, DateTime(2026, 12, 23, 18)));
    Future<List<String>> tags() async => [for (final row in await db.customSelect("SELECT tags.name FROM item_tags JOIN tags ON tags.id = item_tags.tag_id WHERE item_id = 'n'").get()) row.read<String>('name')];
    expect(await tags(), ['ужин']);
    final change = done.changes.single;
    expect((change.folderTo, change.reminderTo), ('Супы', DateTime(2026, 12, 23, 18)));
    expect([change.addedTags, change.removedTags], [['ужин'], ['старое']]);
    // решение модели не учит угадыватель
    expect(await db.select(db.corrections).get(), isEmpty);
    await service().undo(done);
    one = await item('n');
    expect((one.title, one.folderId, one.reminderAt), ('Рецепт борща', null, null));
    expect(await tags(), ['старое']);
    expect((await (db.select(db.folders)..where((t) => t.id.equals(soups.id))).getSingle()).deletedAt, isNotNull);
  });

  test('перенести время — отметки прежние, сменить отметки — время прежнее, «Отменить» возвращает оба', () async {
    await add('cut', 'Стрижка');
    final noon = DateTime(2026, 12, 25, 12);
    await db.update(db.items).write(ItemsCompanion(reminderAt: Value(noon), remindBefore: const Value('1440,60')));
    reply({'search': ['стрижка']});
    reply({'edits': [edit('cut', {'reminder': '2026-12-25T15:00:00'})]});
    final moved = await ask('Перенеси стрижку на 15:00') as AskDone;
    expect(((await item('cut')).reminderAt, (await item('cut')).remindBefore), (DateTime(2026, 12, 25, 15), '1440,60'));
    // модель видит, за сколько напомнят
    expect(userText(1), contains('за минут: 1440, 60'));

    reply({'search': ['стрижка']});
    reply({'edits': [edit('cut', {'remind_before': [30]})]});
    final leads = await ask('Напомни о стрижке за полчаса') as AskDone;
    expect(((await item('cut')).reminderAt, (await item('cut')).remindBefore), (DateTime(2026, 12, 25, 15), '30'));
    await service().undo(leads);
    expect((await item('cut')).remindBefore, '1440,60');
    await service().undo(moved);
    expect(((await item('cut')).reminderAt, (await item('cut')).remindBefore), (noon, '1440,60'));
  });

  test('объединить: новая заметка и удалённые старые одним поручением', () async {
    await add('a', 'Ремонт: плитка');
    await add('b', 'Ремонт: краска');
    reply({'search': ['ремонт']});
    reply({
      'notes': [{'title': 'Ремонт', 'body': 'плитка\nкраска', 'charts': <Object?>[], 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null}],
      'delete': ['a', 'b'],
      'sources': ['a', 'b'],
    });
    final done = await ask('Объедини заметки о ремонте') as AskDone;
    expect(done.ids, hasLength(1));
    expect(done.changes.where((one) => one.deleted), hasLength(2));
    await service().undo(done);
    expect([(await item('a')).deletedAt, (await item('b')).deletedAt], [null, null]);
    expect((await item(done.ids.single)).deletedAt, isNotNull);
  });

  test('переписанная целиком заметка не теряет график, холст текстом не правится', () async {
    const chart = '```mermaid\n%% stowa: {"kind":"line","of":"weight"}\n```';
    await add('n', '$chart\n\nДлинный рассказ про вес', title: 'Про вес');
    await add('board', '', title: 'Вес на холсте', kind: ItemKind.canvas);
    reply({'search': ['вес']});
    reply({'edits': [edit('n', {'body': 'Коротко про вес'}), edit('board', {'append': 'x', 'folder_id': 'food'})]});
    await ask('Сократи заметку про вес');
    expect((await item('n')).body, 'Коротко про вес\n\n$chart');
    final board = await item('board');
    expect((board.body, board.folderId), ('', 'food'));
  });

  test('отменённое, пока модель думала, ничего не меняет', () async {
    await add('list', '- [ ] молоко', title: 'Покупки');
    var stop = false;
    reply({'search': ['молоко']});
    reply({'delete': ['list']}, before: () async => stop = true);
    expect(await ask('Удали покупки', cancelled: () => stop), isA<AskCancelled>());
    expect((await item('list')).deletedAt, isNull);
  });

  test('много найденного: первые с текстом, дальние заголовком', () async {
    for (var index = 0; index < 45; index++) {
      await add('n$index', 'Отпуск день $index\nподробности $index', folder: 'food', at: now.subtract(Duration(hours: index + 1)));
    }
    reply({'search': ['@folder:food']});
    reply({'delete': <String>['n44']});
    await ask('Удали самый старый день отпуска');
    expect(userText(1), contains('подробности 0'));
    expect(userText(1), isNot(contains('подробности 44')));
    expect(userText(1), contains('Отпуск день 44'));
    expect((await item('n44')).deletedAt, isNotNull);
  });
}
