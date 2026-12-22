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

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late Directory home;
  final now = DateTime(2026, 12, 21, 12);
  late List<Map<String, Object?>> sent;
  late List<http.Response Function()> replies;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.memory();
    home = await Directory.systemTemp.createTemp('stowa_ask');
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-test');
    await settings.saveConsent('openrouter.ai');
    sent = [];
    replies = [];
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'food', name: 'Еда', icon: 'restaurant', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'sales', name: 'Продажи', icon: 'sell', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
  });
  tearDown(() async {
    await db.close();
    await home.delete(recursive: true);
  });

  http.Response answer({List<Map<String, Object?>> notes = const [], List<String> search = const [], List<String> sources = const []}) => http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {'content': jsonEncode({'notes': notes, 'search': search, 'sources': sources})},
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Map<String, Object?> note(Map<String, Object?> json) => {'title': 'Покупки', 'body': '- [ ] молоко\n- [ ] хлеб', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null, ...json};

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

  Future<String> add(String id, String text, {String? folder}) async {
    await db.into(db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: text, body: Value(text), folderId: Value(folder), createdAt: now, updatedAt: now));
    return id;
  }

  String userText(Map<String, Object?> body) => ((body['messages'] as List).last as Map)['content'] as String;

  test('список покупок — одним запросом, папка модели, без очереди ИИ', () async {
    replies.add(() => answer(notes: [note({'folder_id': 'food', 'tags': ['покупки']})]));
    final result = await service().run(const AskRequest(text: 'Составь список покупок на неделю', sourceReason: 'Источник'));
    expect(result, isA<AskDone>());
    final done = result as AskDone;
    expect(done.ids, hasLength(1));
    expect(done.titles, ['Покупки']);
    expect(sent, hasLength(1));
    final saved = await (db.select(db.items)..where((t) => t.id.equals(done.ids.single))).getSingle();
    expect(saved.body, '- [ ] молоко\n- [ ] хлеб');
    expect(saved.folderId, 'food');
    expect(saved.sortedBy, SortedBy.ai);
    expect(saved.sortState, SortState.sorted);
    expect(await db.select(db.aiJobs).get(), isEmpty);
    final tag = await db.customSelect('SELECT tags.name, item_tags.source FROM item_tags JOIN tags ON tags.id = item_tags.tag_id').getSingle();
    expect(tag.read<String>('name'), 'покупки');
    expect(tag.read<String>('source'), TagSource.ai.name);
    expect(await db.select(db.aiLog).get(), hasLength(1));
  });

  test('в запросе нет скрытых папок', () async {
    replies.add(() => answer(notes: [note({})]));
    await service().run(const AskRequest(text: 'Список дел', sourceReason: 'Источник'));
    expect(userText(sent.single), contains('food: Еда'));
    expect(userText(sent.single), isNot(contains('Тайное')));
  });

  test('отчёт: модель просит поиск, второй запрос получает найденное, связи на источники', () async {
    await add('s1', 'Продал велосипед за 3000 лей', folder: 'sales');
    await add('s2', 'Продал диван за 5000 лей', folder: 'sales');
    await add('h1', 'Продал тайный рецепт за 100 лей', folder: 'secret');
    replies
      ..add(() => answer(search: ['продал']))
      ..add(() => answer(notes: [note({'title': 'Отчёт о продажах', 'body': 'Итого 8000 лей', 'folder_id': 'sales'})], sources: ['s1', 's2', 'h1']));
    final result = await service().run(const AskRequest(text: 'Собери отчёт о продажах из заметок', sourceReason: 'Источник'));
    expect(result, isA<AskDone>());
    expect(sent, hasLength(2));
    final second = userText(sent[1]);
    expect(second, contains('Продал велосипед за 3000 лей'));
    expect(second, contains('Продал диван за 5000 лей'));
    // открытая скрытая папка — обычные строки, но модель их не видит
    expect(second, isNot(contains('тайный рецепт')));
    final id = (result as AskDone).ids.single;
    final links = await (db.select(db.links)..where((t) => t.fromId.equals(id))).get();
    expect({for (final link in links) link.toId}, {'s1', 's2'});
    expect(links.first.source, LinkSource.ai);
    expect(links.first.reason, 'Источник');
  });

  // хозяин 22.12.2026: «я поел на завтрак макароны 150 г… он сам поймёт, куда писать?»
  group('человек сообщил, а не попросил: черновик и поиск дневника разом', () {
    Map<String, Object?> draft() => note({'title': 'Завтрак 21 декабря', 'body': '- макароны 150 г'});
    const said = AskRequest(text: 'Поел на завтрак макароны 150 г', sourceReason: 'Источник');
    http.Response edit() => http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {
              'content': jsonEncode({
                'notes': <Object?>[],
                'search': <Object?>[],
                'sources': <Object?>[],
                'edits': [
                  {'id': 'diary', 'replace': [{'find': '- Завтрак:', 'with': '- Завтрак: макароны 150 г', 'everywhere': false}]},
                ],
              }),
            },
          },
        ],
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

    test('дневник есть — запись ложится в него, новой заметки нет', () async {
      await add('diary', 'Дневник питания\n- Завтрак:\n- Обед:');
      replies.add(() => answer(notes: [draft()], search: ['дневник питания']));
      replies.add(edit);
      final done = await service().run(said) as AskDone;
      expect(done.ids, isEmpty);
      expect(done.changes.single.id, 'diary');
      expect(await db.select(db.items).get(), hasLength(1));
      expect(done.changes.single.after, contains('- Завтрак: макароны 150 г'));
    });

    test('дневника нет — новая заметка без второго запроса', () async {
      replies.add(() => answer(notes: [draft()], search: ['дневник питания']));
      final done = await service().run(said) as AskDone;
      expect(done.titles, ['Завтрак 21 декабря']);
      expect(sent, hasLength(1));
    });

    test('нашлось не то, и модель промолчала — сказанное не теряется', () async {
      await add('other', 'Дневник питания кота: корм утром');
      replies.add(() => answer(notes: [draft()], search: ['дневник питания']));
      replies.add(() => answer());
      final done = await service().run(said) as AskDone;
      expect(done.titles, ['Завтрак 21 декабря']);
    });
  });

  test('поиск ничего не нашёл — честный отказ, второго запроса нет', () async {
    replies.add(() => answer(search: ['выручка квартал']));
    final result = await service().run(const AskRequest(text: 'Отчёт о выручке из заметок', sourceReason: 'Источник'));
    expect(result, isA<AskFailed>());
    expect((result as AskFailed).reason, AskFailure.nothingFound);
    expect(result.detail, 'выручка квартал');
    expect(sent, hasLength(1));
    expect(await db.select(db.items).get(), isEmpty);
  });

  test('чип папки и теги из строки главнее модели', () async {
    replies.add(() => answer(notes: [note({'folder_id': 'food', 'tags': ['еда']})]));
    final result = await service().run(const AskRequest(text: 'Список продаж на завтра', chosenFolderId: 'sales', chosenTags: ['план'], sourceReason: 'Источник'));
    final saved = await (db.select(db.items)..where((t) => t.id.equals((result as AskDone).ids.single))).getSingle();
    expect(saved.folderId, 'sales');
    expect(saved.sortedBy, SortedBy.user);
    final names = (await db.customSelect('SELECT tags.name FROM item_tags JOIN tags ON tags.id = item_tags.tag_id').get()).map((row) => row.read<String>('name'));
    expect(names, containsAll(['план', 'еда']));
  });

  test('новая папка от модели заводится как папка ИИ, напоминание ставится', () async {
    replies.add(() => answer(notes: [note({'new_folder': {'name': 'дача', 'icon': 'yard'}, 'reminder': '2026-12-22T10:00:00'})]));
    final result = await service().run(const AskRequest(text: 'План на дачу, напомни завтра в 10', sourceReason: 'Источник'));
    final saved = await (db.select(db.items)..where((t) => t.id.equals((result as AskDone).ids.single))).getSingle();
    final folder = await (db.select(db.folders)..where((t) => t.id.equals(saved.folderId!))).getSingle();
    expect(folder.name, 'Дача');
    expect(folder.createdByAi, isTrue);
    expect(saved.sortedBy, SortedBy.ai);
    expect(saved.reminderAt, DateTime(2026, 12, 22, 10));
  });

  test('график от модели — настройкой в начале заметки, данные модель видит списком', () async {
    await add('w1', 'вес 85');
    await add('w2', 'вес 84,6');
    replies.add(() => answer(notes: [note({'title': 'Здоровье', 'body': 'Вес идёт вниз', 'charts': [{'kind': 'line', 'of': 'weight', 'goal': 80}]})]));
    final done = await service().run(const AskRequest(text: 'Сводка здоровья с графиком', sourceReason: 'Источник', lang: 'ru')) as AskDone;
    expect(userText(sent.single), contains('weight: Вес, кг (2'));
    final saved = await (db.select(db.items)..where((t) => t.id.equals(done.ids.single))).getSingle();
    expect(chartsIn(saved.body).single, const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg', goal: 80, lang: 'ru').copyWith(goalAt: now));
    expect(saved.body, endsWith('Вес идёт вниз'));
  });

  test('«Отменить» уносит заметки в корзину и стирает пустую папку, которую завела модель', () async {
    replies.add(() => answer(notes: [note({'new_folder': {'name': 'Дача', 'icon': 'yard'}}), note({'folder_id': 'food'})]));
    final asked = service();
    final done = await asked.run(const AskRequest(text: 'План на дачу и список еды', sourceReason: 'Источник')) as AskDone;
    expect(done.folderIds, hasLength(1));
    await asked.undo(done);
    final items = await db.select(db.items).get();
    expect(items.every((item) => item.deletedAt != null), isTrue);
    final dacha = await (db.select(db.folders)..where((t) => t.id.equals(done.folderIds.single))).getSingle();
    expect(dacha.deletedAt, isNotNull);
    // своя папка человека остаётся
    final food = await (db.select(db.folders)..where((t) => t.id.equals('food'))).getSingle();
    expect(food.deletedAt, isNull);
  });

  test('папка модели, куда человек уже положил своё, при отмене остаётся', () async {
    replies.add(() => answer(notes: [note({'new_folder': {'name': 'Дача', 'icon': 'yard'}})]));
    final asked = service();
    final done = await asked.run(const AskRequest(text: 'План на дачу', sourceReason: 'Источник')) as AskDone;
    await add('mine', 'Своя заметка про дачу', folder: done.folderIds.single);
    await asked.undo(done);
    final dacha = await (db.select(db.folders)..where((t) => t.id.equals(done.folderIds.single))).getSingle();
    expect(dacha.deletedAt, isNull);
  });

  test('голос: без модели речи — null, с ней — текст расшифровки', () async {
    expect(await service().transcribe('/нет/файла.m4a'), isNull);
    expect(sent, isEmpty);

    await settings.setSpeechModel('whisper-1');
    final audio = File('${home.path}/ask.m4a')..writeAsBytesSync([1, 2, 3]);
    var heard = '';
    final speaking = AskService(
      db,
      settings: settings,
      http: MockClient((request) async {
        heard = request.url.path;
        return http.Response(jsonEncode({'text': ' Распиши дела на завтра '}), 200, headers: {'content-type': 'application/json'});
      }),
      clock: () => now,
      timeZone: 'Europe/Chisinau',
      capture: CaptureService(db, tags: TagsRepository(db), filesRoot: home, clock: () => now),
      items: ItemsRepository(db, clock: () => now),
    );
    expect(await speaking.transcribe(audio.path), 'Распиши дела на завтра');
    expect(heard, endsWith('/audio/transcriptions'));
  });

  test('ключ не принят — пауза, как у очереди', () async {
    replies.add(() => http.Response('{"error":{"message":"invalid api key"}}', 401));
    final result = await service().run(const AskRequest(text: 'Список дел', sourceReason: 'Источник'));
    expect((result as AskFailed).reason, AskFailure.auth);
    expect(settings.ai.paused, isTrue);
    expect(await db.select(db.aiLog).get(), hasLength(1));
  });

  // хозяин 22.12.2026: в настройках «Работает», а поручение отвечало «ИИ выключен»
  test('ключ пропал из хранилища — сказано про ключ, а не «выключен»', () async {
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    expect(settings.ai.active, isTrue);
    for (var time = 0; time < 2; time++) {
      final result = await service().run(const AskRequest(text: 'Список дел', sourceReason: 'Источник'));
      expect((result as AskFailed).reason, AskFailure.noKey);
    }
    expect(settings.ai.keyLost, isTrue);
    expect(sent, isEmpty);
  });

  test('ответ не уместился — просим по частям, обрывок не записываем', () async {
    replies.add(() => http.Response(jsonEncode({'choices': [{'message': {'content': '{"notes": [{"title": "Дневник'}, 'finish_reason': 'length'}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'}));
    final result = await service().run(const AskRequest(text: 'Перенеси дневник', sourceReason: 'Источник'));
    expect((result as AskFailed).reason, AskFailure.tooLong);
    expect(sent.single['stream'], isTrue);
    expect(await db.select(db.items).get(), isEmpty);
  });

  test('без ключа или согласия — не зовёт поставщика', () async {
    await settings.saveConsent(null);
    final result = await service().run(const AskRequest(text: 'Список дел', sourceReason: 'Источник'));
    expect((result as AskFailed).reason, AskFailure.off);
    expect(sent, isEmpty);
  });

  test('ответ без заметок — пусто, ничего не создано', () async {
    replies.add(() => answer());
    final result = await service().run(const AskRequest(text: 'Что-нибудь', sourceReason: 'Источник'));
    expect((result as AskFailed).reason, AskFailure.empty);
    expect(await db.select(db.items).get(), isEmpty);
  });

  test('отменённое поручение заметок не создаёт', () async {
    replies.add(() => answer(notes: [note({})]));
    final result = await service().run(const AskRequest(text: 'Список дел', sourceReason: 'Источник'), cancelled: () => true);
    expect(result, isA<AskCancelled>());
    expect(await db.select(db.items).get(), isEmpty);
  });
}
