import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/data/repositories/tags_repository.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/ask_service.dart';
import 'package:stowa/services/capture_service.dart';

// Вопрос вместо поручения (22.12.2026): ответ словами, числа считает Stowa, заметка не заводится
void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late Directory home;
  final now = DateTime(2026, 12, 22, 12);
  late List<String> sent;
  late List<Map<String, Object?>> replies;

  setUpAll(initializeDateFormatting);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.memory();
    home = await Directory.systemTemp.createTemp('stowa_answer');
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-test');
    await settings.saveConsent('openrouter.ai');
    sent = [];
    replies = [];
  });
  tearDown(() async {
    await db.close();
    await home.delete(recursive: true);
  });

  AskService service() => AskService(
    db,
    settings: settings,
    http: MockClient((request) async {
      sent.add(request.body);
      return http.Response(
        jsonEncode({'choices': [{'message': {'content': jsonEncode({'notes': <Object?>[], 'edits': <Object?>[], 'delete': <String>[], 'search': <String>[], 'sources': <String>[], 'answer': null, 'count': <Object?>[], ...replies.removeAt(0)})}}]}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
    clock: () => now,
    timeZone: 'Europe/Chisinau',
    capture: CaptureService(db, tags: TagsRepository(db), filesRoot: home, clock: () => now),
    items: ItemsRepository(db, clock: () => now),
  );
  Future<void> add(String id, String text, {int daysAgo = 0, String? folder}) =>
      db.into(db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: text.split('\n').first, body: Value(text), folderId: Value(folder), createdAt: now.subtract(Duration(days: daysAgo)), updatedAt: now));
  Map<String, Object?> count(String of, String how, {String? word, String? group, String? from, String? to}) => {'of': of, 'word': word, 'group': group, 'from': from, 'to': to, 'how': how};
  Future<AskResult> ask(String text, {List<PickedFile> files = const []}) => service().run(AskRequest(text: text, sourceReason: 'Источник', lang: 'ru', files: files));
  Future<int> notes() async => (await db.select(db.items).get()).where((one) => one.deletedAt == null).length;

  test('число считает Stowa: модель описала счёт и дала фразу', () async {
    await add('a', 'такси 120 лей', daysAgo: 1);
    await add('b', 'такси 80 лей', daysAgo: 3);
    await add('c', 'кофе 45 лей', daysAgo: 2);
    await add('d', 'такси 500 лей', daysAgo: 40);
    replies.add({'answer': 'На такси ушло {1}, а всего {2}.', 'count': [count('money', 'sum', word: 'такси', group: 'transport', from: '2026-12-01', to: '2026-12-22'), count('money', 'sum', from: '2026-12-01')]});
    final got = await ask('Сколько ушло на такси по сравнению со всем остальным в декабре?') as AskAnswered;
    expect(got.text, 'На такси ушло 200\u00a0лей, а всего 245\u00a0лей.');
    expect([for (final one in got.sources) one.id], ['a', 'c', 'b']);
    expect(got.grounded, isTrue);
    expect(sent, hasLength(1));
    expect(await notes(), 4);
  });

  test('слова из заметок — вторым запросом, с источником; дата из заметки — не выдумка', () async {
    await add('oil', 'Поменял масло на 84500 км, залил 5W-30', daysAgo: 20);
    replies
      ..add({'search': ['масло']})
      ..add({'answer': 'Масло ты менял 2 декабря, на пробеге 84500 км.', 'sources': ['oil']});
    final got = await ask('Когда я менял масло?') as AskAnswered;
    expect(got.text, contains('84500'));
    expect((got.sources.single.id, got.grounded), ('oil', true));
    expect(await notes(), 1);
  });

  test('число, которого в заметках нет, — просьба проверить', () async {
    await add('oil', 'Поменял масло на 84500 км', daysAgo: 20);
    replies
      ..add({'search': ['масло']})
      ..add({'answer': 'Следующая замена на 94500 км.', 'sources': ['oil']});
    expect((await ask('Когда менять масло?') as AskAnswered).grounded, isFalse);
  });

  test('записей нет — сказано прямо, а не «потратил —»', () async {
    await add('a', 'вес 80');
    replies.add({'answer': 'На такси ушло {1}.', 'count': [count('money', 'sum', word: 'такси')]});
    expect((await ask('Сколько ушло на такси?') as AskAnswered).text, 'Записей об этом нет');
  });

  test('скрытое в ответ не попадает ни числом, ни заметкой', () async {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
    await add('open', 'такси 120 лей');
    await add('hidden', 'такси 900 лей', folder: 'secret');
    replies.add({'answer': '{1}', 'count': [count('money', 'sum')]});
    final got = await ask('Сколько всего?') as AskAnswered;
    expect((got.text, got.sources.single.id), ('120\u00a0лей', 'open'));
  });

  test('«В заметку»: вопрос, ответ и связь с источником; «Отменить» убирает', () async {
    await add('oil', 'Поменял масло на 84500 км', daysAgo: 20);
    final asked = service();
    final done = await asked.keepAnswer(AskAnswered(question: 'Когда менял масло?', text: '2 декабря.', sources: [(id: 'oil', title: 'Масло', at: now)]), sourceReason: 'Источник', lang: 'ru');
    final saved = await (db.select(db.items)..where((t) => t.id.equals(done.ids.single))).getSingle();
    expect(saved.body, 'Когда менял масло?\n\n2 декабря.');
    expect((await db.select(db.links).get()).single.toId, 'oil');
    await asked.undo(done);
    expect(await notes(), 1);
  });

  // хозяин 22.12.2026: «Пусть любой прикрепленное будет всегда»
  test('к вопросу приложен файл — он остаётся в заметке вместе с ответом', () async {
    final file = File('${home.path}/чек.txt')..writeAsStringSync('Итого 240');
    replies.add({'answer': 'Итого 240.'});
    final asked = service();
    final got = await asked.run(AskRequest(text: 'Сколько в чеке?', sourceReason: 'Источник', lang: 'ru', files: [PickedFile(path: file.path, mime: 'text/plain', size: 10)])) as AskAnswered;
    expect(got.grounded, isTrue);
    expect(got.saved!.ids, hasLength(1));
    final saved = await (db.select(db.items)..where((t) => t.id.equals(got.saved!.ids.single))).getSingle();
    expect(saved.body, contains('Итого 240.'));
    await asked.undo(got.saved!);
    expect(await notes(), 0);
  });

  test('сделано дело — это поручение, а не ответ', () async {
    replies.add({'notes': [{'title': 'Покупки', 'body': '- [ ] сыр', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null}], 'answer': 'Готово'});
    expect(await ask('Составь список'), isA<AskDone>());
  });
}
