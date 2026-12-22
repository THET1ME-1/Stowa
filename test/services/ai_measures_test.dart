import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/measures_repository.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/ai_worker.dart';
import 'package:stowa/services/vault/chart_files.dart';
import 'package:stowa/services/vault/vault_meta.dart';
import 'package:stowa/services/vault/vault_reader.dart';

// Фразы с числами читает модель, и они попадают в график (22.12.2026)
void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  var now = DateTime(2026, 12, 22, 12);
  // что ушло модели: строки каждого запроса
  final asked = <List<String>>[];
  late http.Response Function(List<String> lines) reply;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.memory();
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-test');
    await settings.saveConsent('openrouter.ai');
    now = DateTime(2026, 12, 22, 12);
    asked.clear();
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'f', name: 'Моё', icon: 'folder', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
  });
  tearDown(() => db.close());

  http.Response content(String text) => http.Response(
    jsonEncode({'choices': [{'message': {'content': text}}]}),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
  // запись по каждой строке: сумма — последнее число
  http.Response money(List<String> lines, {String group = 'cafe', String label = 'пицца'}) => content(
    jsonEncode({
      'lines': [
        for (final (index, line) in lines.indexed)
          {
            'n': index + 1,
            'records': [
              {'of': 'money', 'value': int.parse(RegExp(r'\d+').allMatches(line).last.group(0)!), 'unit': null, 'group': group, 'label': label, 'goal': false, 'day': null},
            ],
          },
      ],
    }),
  );

  AiWorker worker() => AiWorker(
    db,
    settings: settings,
    http: MockClient((request) async {
      final messages = (jsonDecode(request.body) as Map)['messages'] as List;
      final text = (messages.last as Map)['content'] as String;
      final lines = [for (final match in RegExp(r'^\d+ · [\d-]+ · (.*)$', multiLine: true).allMatches(text)) match.group(1)!];
      asked.add(lines);
      return reply(lines);
    }),
    clock: () => now,
    timeZone: 'Europe/Chisinau',
  );

  Future<void> note(String id, String text, {String folder = 'f'}) => db
      .into(db.items)
      .insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: text.split('\n').first, body: Value(text), folderId: Value(folder), sortedBy: const Value(SortedBy.user), createdAt: now, updatedAt: now));
  Future<void> chart([String of = 'money', ChartKind kind = ChartKind.ring]) => note('chart-$of', chartBlock(ChartSpec(kind: kind, of: of, lang: 'ru')));
  Future<List<String>> spent() async => [
    for (final one in await MeasuresRepository(db).all()) if (one.key == 'money') '${one.group} ${one.value.round()} ${one.label}',
  ]..sort();

  test('фраза попадает в график, второй раз не спрашивается, файл графика встаёт в очередь', () async {
    reply = money;
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    final files = ChartFiles(db);
    await files.refresh(await MeasuresRepository(db).all());
    await worker().drain();
    expect(asked, [['отдал Феде половину за пиццу, вышло 140']]);
    expect(await spent(), ['cafe 140 пицца']);
    expect(await files.refresh(await MeasuresRepository(db).all()), 1);
    await worker().drain();
    expect(asked, hasLength(1));
  });

  // хозяин 22.12.2026: «а если просто 80кг?»
  test('голое «80кг» — точка веса, только если за весом следят и число похоже', () async {
    Future<List<double>> weights() async => [for (final one in await MeasuresRepository(db).all()) if (one.key == 'weight') one.value]..sort();
    await note('known', 'вес 75');
    await note('bare', '80кг');
    await note('sack', '40 кг');
    expect(await weights(), [75]);
    await chart('weight', ChartKind.line);
    expect(await weights(), [75, 80]);
    await (db.delete(db.items)..where((t) => t.id.equals('known'))).go();
    expect(await weights(), isEmpty);
    // без ИИ: модель о таких строках не спрашивают
    expect(asked, isEmpty);
  });

  test('поток записей видит прочитанное, хотя заметку никто не правил', () async {
    reply = money;
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    final seen = <int>[];
    final sub = MeasuresRepository(db).watch().listen((all) => seen.add(all.length));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await worker().readMeasures();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await sub.cancel();
    expect(seen.first, 0);
    expect(seen.last, 1);
    expect((await (db.select(db.items)..where((t) => t.id.equals('a'))).getSingle()).updatedAt, now);
  });

  test('нет графика о деньгах — нет запроса; скрытое и удалённое не уходит', () async {
    reply = money;
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    await worker().readMeasures();
    await chart('weight', ChartKind.line);
    await worker().readMeasures();
    expect(asked, isEmpty);
    await chart();
    await note('h', 'отдал за тайное, вышло 900', folder: 'secret');
    await note('d', 'отдал за старое, вышло 800');
    await (db.update(db.items)..where((t) => t.id.equals('d'))).write(ItemsCompanion(deletedAt: Value(now)));
    await worker().readMeasures();
    expect(asked, [['отдал Феде половину за пиццу, вышло 140']]);
  });

  test('без ключа, согласия или на паузе ничего не уходит', () async {
    reply = money;
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    await settings.pause('payment');
    await worker().readMeasures();
    expect(asked, isEmpty);
  });

  test('группу незнакомой траты модель называет один раз на все заметки', () async {
    reply = (lines) => money(lines, group: 'fun', label: 'кальян');
    await chart();
    await note('a', 'кальян 200 лей');
    await worker().readMeasures();
    await note('b', 'кальян 350 лей');
    await worker().readMeasures();
    expect(asked, hasLength(1));
    expect(await spent(), ['fun 200 кальян', 'fun 350 кальян']);
  });

  test('трата, про которую модель промолчала, в других заметках не спрашивается', () async {
    reply = (_) => content('{"lines":[]}');
    await chart();
    await note('a', 'подарок 300 лей');
    await worker().readMeasures();
    await note('b', 'подарок 500 лей');
    await worker().readMeasures();
    expect(asked, hasLength(1));
    expect(await spent(), ['other 300 подарок', 'other 500 подарок']);
  });

  // отменить трату из фразы модель может только прямым ответом «записей нет»
  test('модель пропустила строку, ответила непонятно или мимо — трата остаётся на графике', () async {
    const line = 'купил подарок маме на юбилей 300 лей';
    await chart();
    await note('a', line);
    expect(await spent(), hasLength(1), reason: 'свой разбор её видит');
    final before = await spent();
    String answer(List<Object?> records) => jsonEncode({
      'lines': [
        {'n': 1, 'records': records},
      ],
    });
    final replies = {
      'пропустила': '{"lines":[]}',
      'непонятно': 'не знаю',
      'число не из строки': answer([
        {'of': 'money', 'value': 999, 'unit': 'MDL', 'group': 'shopping', 'label': 'подарок', 'goal': false, 'day': null},
      ]),
    };
    for (final entry in replies.entries) {
      asked.clear();
      reply = (_) => content(entry.value);
      await worker().readMeasures();
      expect(await spent(), before, reason: entry.key);
      await worker().readMeasures();
      expect(asked, hasLength(1), reason: '${entry.key}: второй раз не платим');
      await db.delete(db.extractorRuns).go();
      await db.delete(db.vaultFlags).go();
    }
    reply = (_) => content(answer(const []));
    await worker().readMeasures();
    expect(await spent(), isEmpty, reason: 'прямо сказала: записей нет');
  });

  test('одна фраза в заметках разных дней спрашивается раз и не двоится, «вчера» — у каждой своё', () async {
    reply = money;
    await chart();
    await note('a', 'отдал за обед с людьми, вышло 140');
    now = now.add(const Duration(days: 1));
    await note('b', 'отдал за обед с людьми, вышло 140');
    await worker().readMeasures();
    expect(asked, [['отдал за обед с людьми, вышло 140']]);
    expect(await spent(), ['cafe 140 пицца', 'cafe 140 пицца']);

    asked.clear();
    // модель отвечает днём раньше даты строки
    reply = (lines) => content(
      jsonEncode({
        'lines': [
          {
            'n': 1,
            'records': [
              {'of': 'money', 'value': 77, 'unit': null, 'group': 'cafe', 'label': 'обед', 'goal': false, 'day': asked.length == 1 ? '2026-12-22' : '2026-12-21'},
            ],
          },
        ],
      }),
    );
    await note('d', 'вчера отдал за обед с людьми, вышло 77');
    now = now.subtract(const Duration(days: 1));
    await note('c', 'вчера отдал за обед с людьми, вышло 77');
    await worker().readMeasures();
    expect(asked, hasLength(2));
    final days = [for (final one in await MeasuresRepository(db).all()) if (one.value == 77) one.at.day]..sort();
    expect(days, [21, 22]);
  });

  test('поправили соседнюю строку — прочитанная не спрашивается, новая спрашивается одна', () async {
    reply = money;
    await chart();
    await note('a', 'отдал Феде за пиццу, вышло 140\nпросто строка');
    await worker().readMeasures();
    now = now.add(const Duration(minutes: 5));
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(
      ItemsCompanion(body: const Value('отдал Феде за пиццу, вышло 140\nпотом скинулись на такси, вышло 60'), updatedAt: Value(now)),
    );
    await worker().readMeasures();
    expect(asked.last, ['потом скинулись на такси, вышло 60']);
    expect(await spent(), ['cafe 140 пицца', 'cafe 60 пицца']);
  });

  test('много строк идёт пачками, свежие первыми, за проход не больше трёх', () async {
    reply = money;
    await chart();
    for (var index = 0; index < 90; index++) {
      now = now.add(const Duration(minutes: 1));
      await note('n$index', 'отдал за обед с людьми, вышло ${100 + index}');
    }
    await worker().readMeasures();
    expect(asked.map((lines) => lines.length), [20, 20, 20]);
    expect(asked.first.first, contains('189'));
    // запись ответа будит график, и тот зовёт чтение снова: предел прохода это выдерживает
    await worker().readMeasures();
    expect(asked, hasLength(3));
    now = now.add(const Duration(minutes: 11));
    await worker().readMeasures();
    expect(asked.map((lines) => lines.length), [20, 20, 20, 20, 10]);
  });

  test('непонятный ответ не зовёт модель по кругу: пауза растёт, пачка сужается до виновной строки', () async {
    reply = (lines) => lines.any((line) => line.contains('666')) ? content('не могу') : money(lines);
    await chart();
    for (final sum in [101, 102, 666, 103]) {
      now = now.add(const Duration(minutes: 1));
      await note('n$sum', 'отдал за обед с людьми, вышло $sum');
    }
    await worker().readMeasures();
    await worker().readMeasures();
    expect(asked, hasLength(1));
    for (var step = 0; step < 14; step++) {
      now = now.add(const Duration(hours: 7));
      await worker().readMeasures();
    }
    expect(await spent(), ['cafe 101 пицца', 'cafe 102 пицца', 'cafe 103 пицца']);
    final calls = asked.length;
    now = now.add(const Duration(hours: 7));
    await worker().readMeasures();
    expect(asked, hasLength(calls));
  });

  test('деньги у поставщика кончились — разбор на паузе, прочитанного нет', () async {
    reply = (_) => http.Response('{"error":{"message":"no credits"}}', 402);
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    await worker().readMeasures();
    expect(settings.ai.active, isFalse);
    expect(await spent(), isEmpty);
  });

  test('заметку стёрли, пока модель думала, — прочитанное не остаётся', () async {
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    reply = money;
    final running = worker().readMeasures();
    await (db.delete(db.items)..where((t) => t.id.equals('a'))).go();
    await running;
    expect(await db.select(db.extractorRuns).get(), isEmpty);
  });

  test('прочитанное доезжает до второго устройства, и оно не платит за него снова', () async {
    reply = money;
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    await worker().readMeasures();
    final facts = (await factsJson(db, 'a'))!;
    final mine = await spent();

    final root = Directory.systemTemp.createTempSync('stowa_measures');
    addTearDown(() => root.deleteSync(recursive: true));
    final first = db;
    db = AppDatabase.memory();
    await first.close();
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'f', name: 'Моё', icon: 'folder', shape: 'pill'));
    await chart();
    await note('a', 'отдал Феде половину за пиццу, вышло 140');
    File('${root.path}/.stowa/facts/a.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(facts);
    final seen = <int>[];
    final sub = MeasuresRepository(db).watch().listen((all) => seen.add(all.length));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await VaultReader(db, root: root, clock: () => now).restoreSynced(['.stowa/facts/a.json'], meta: false);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await sub.cancel();
    expect(seen.last, 1);
    expect(await spent(), mine);
    asked.clear();
    await worker().readMeasures();
    expect(asked, isEmpty);
  });
}
