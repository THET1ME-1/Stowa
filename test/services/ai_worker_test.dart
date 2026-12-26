import 'dart:async';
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
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/photo_reading.dart';
import 'package:stowa/l10n/app_language.dart';
import 'package:stowa/services/ai_worker.dart';
import 'package:stowa/services/photo_service.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  var now = DateTime(2026, 11, 3, 12);
  var calls = 0;
  late http.Response Function(Map<String, Object?> body) reply;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.memory();
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-test');
    // человек разрешил отправлять заметки OpenRouter (окно согласия)
    await settings.saveConsent('openrouter.ai');
    now = DateTime(2026, 11, 3, 12);
    calls = 0;
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'food', name: 'Еда', icon: 'restaurant', shape: 'pill'));
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'mine', name: 'Моё', icon: 'folder', shape: 'pill'));
  });
  tearDown(() => db.close());

  http.Response answer(Map<String, Object?> json) => http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {
            'content': jsonEncode({'folder_id': null, 'new_folder': null, 'tags': <String>[], 'new_tags': <Object?>[], 'title': null, 'description': 'описание', 'reminder': null, 'links': <Object?>[], ...json}),
          },
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  AiWorker worker() => AiWorker(
    db,
    settings: settings,
    http: MockClient((request) async {
      calls++;
      return reply(jsonDecode(request.body) as Map<String, Object?>);
    }),
    clock: () => now,
    timeZone: 'Europe/Chisinau',
  );

  Future<String> add(String text, {String? folder, SortedBy by = SortedBy.none}) async {
    final id = 'i${await db.items.count().getSingle()}';
    await db.into(db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: text, body: Value(text), folderId: Value(folder), sortedBy: Value(by), createdAt: now, updatedAt: now));
    await db.into(db.aiJobs).insert(AiJobsCompanion.insert(itemId: id, kind: 'sort', nextTryAt: now));
    return id;
  }

  Future<Item> item(String id) => (db.select(db.items)..where((t) => t.id.equals(id))).getSingle();

  test('после runOnce вещь в папке с sortedBy ai, теги и описание записаны, задача снята', () async {
    reply = (_) => answer({'folder_id': 'food', 'tags': ['рецепт']});
    final id = await add('Борщ постный');
    final report = await worker().runOnce();
    expect(report.sorted, 1);
    final saved = await item(id);
    expect(saved.folderId, 'food');
    expect(saved.sortedBy, SortedBy.ai);
    expect(saved.sortState, SortState.sorted);
    expect(saved.aiDescription, 'описание');
    final tags = await db.select(db.itemTags).get();
    expect(tags.single.source, TagSource.ai);
    expect(await db.select(db.aiJobs).get(), isEmpty);
  });

  test('время, которое нашла модель: событие — с отметками из настроек, «напомни» и день без часа — в срок', () async {
    await settings.setRemindLeads([1440, 60]);
    Future<String?> leads(String text, String reminder) async {
      reply = (_) => answer({'reminder': reminder});
      final id = await add(text);
      await worker().runOnce();
      expect((await item(id)).reminderAt, isNotNull);
      return (await item(id)).remindBefore;
    }

    expect(await leads('Стрижка ровно в полдень шестого', '2026-11-06T12:00:00'), '1440,60');
    expect(await leads('Напомни ровно в полдень шестого про стрижку', '2026-11-06T12:00:00'), isNull);
    expect(await leads('Сдать отчёт шестого числа', '2026-11-06T00:00:00'), isNull);
  });

  test('разложено до запроса — руками, правилом или по похожести — модель не зовётся, задача снята', () async {
    reply = (_) => answer({'folder_id': 'food', 'tags': ['рецепт']});
    final byHand = await add('Борщ', folder: 'mine', by: SortedBy.user);
    final bySimilar = await add('Плов', folder: 'food', by: SortedBy.similar);
    final byRule = await add('Котлеты', folder: 'food', by: SortedBy.rule);
    await worker().runOnce();
    expect(calls, 0);
    expect(await db.select(db.aiJobs).get(), isEmpty);
    expect(((await item(byHand)).folderId, (await item(bySimilar)).folderId, (await item(byRule)).folderId), ('mine', 'food', 'food'));
  });

  group('ИИ в приоритете', () {
    setUp(() => settings.setAiFirst(true));

    test('догадку угадывателя модель переложит, ручное и правило не тронет', () async {
      reply = (_) => answer({'folder_id': 'mine', 'tags': ['дом']});
      final bySimilar = await add('Плов', folder: 'food', by: SortedBy.similar);
      final byHand = await add('Борщ', folder: 'food', by: SortedBy.user);
      final byRule = await add('Котлеты', folder: 'food', by: SortedBy.rule);
      await worker().runOnce();
      expect(calls, 1);
      final moved = await item(bySimilar);
      expect((moved.folderId, moved.sortedBy), ('mine', SortedBy.ai));
      expect(((await item(byHand)).folderId, (await item(byRule)).folderId), ('food', 'food'));
    });

    test('модель не уверена — догадка остаётся, описание и теги дописаны', () async {
      reply = (_) => answer({'folder_id': null, 'tags': ['дом']});
      final id = await add('Плов', folder: 'food', by: SortedBy.similar);
      await worker().runOnce();
      final saved = await item(id);
      expect((saved.folderId, saved.sortedBy, saved.aiDescription), ('food', SortedBy.similar, 'описание'));
      expect((await db.select(db.itemTags).get()).single.source, TagSource.ai);
    });

    test('человек переложил догадку, пока модель думала, — его решение остаётся', () async {
      late String id;
      reply = (_) {
        db.customStatement("UPDATE items SET folder_id = 'food', sorted_by = 'user' WHERE id = '$id'");
        return answer({'folder_id': 'mine'});
      };
      id = await add('Плов', folder: 'food', by: SortedBy.similar);
      await worker().runOnce();
      expect((await item(id)).sortedBy, SortedBy.user);
    });

    test('режим выключили — догадки в очереди модели не уходят', () async {
      reply = (_) => answer({'folder_id': 'mine'});
      final id = await add('Плов', folder: 'food', by: SortedBy.similar);
      await settings.setAiFirst(false);
      await worker().runOnce();
      expect(calls, 0);
      expect((await item(id)).folderId, 'food');
    });
  });

  group('еда и числа на фото', () {
    const yogurt = {'name': 'Йогурт', 'served': false, 'grams': 350, 'kcal': 120, 'protein': 5, 'fat': 10, 'carbs': 4};
    const receipt = {'of': 'money', 'name': 'Linella', 'value': 240, 'low': null, 'unit': null, 'group': 'food', 'day': null};
    final seen = PhotoReading(food: parseFood([yogurt]));

    AiWorker seeing() => AiWorker(
      db,
      settings: settings,
      http: MockClient((request) async => reply(jsonDecode(request.body) as Map<String, Object?>)),
      clock: () => now,
      timeZone: 'Europe/Chisinau',
      filesRoot: Directory('/vault'),
      imageForAi: (path, {width, height}) async => 'QUJD',
    );
    Future<void> photo(String id, String item, int size, int position) =>
        db.into(db.attachments).insert(AttachmentsCompanion.insert(id: id, itemId: item, path: '$id.jpg', mime: 'image/jpeg', size: size, position: Value(position)));

    test('читается вместе с раскладкой; язык названий — язык приложения; на график само не идёт', () async {
      await settings.setLanguage(AppLanguage.en);
      late String asked;
      reply = (body) {
        asked = jsonEncode(body);
        return answer({'folder_id': 'food', 'food': [yogurt], 'records': [receipt]});
      };
      final id = await add('');
      await photo('p', id, 10, 0);
      await seeing().runOnce();
      expect(asked, contains('«en»'));
      final read = (await PhotoService.watch(db, id).first)!;
      expect((read.food.single.name, read.records.single.name), ('Йогурт', 'Linella'));
      expect(await MeasuresRepository(db).all(), isEmpty);
    });

    test('ничего нет — ничего не записано: модель без зрения ответила бы так же', () async {
      reply = (_) => answer({'folder_id': 'food', 'food': <Object?>[], 'records': <Object?>[]});
      final id = await add('Закат');
      await photo('p', id, 10, 0);
      await seeing().runOnce();
      expect(await PhotoService.watch(db, id).first, isNull);
      expect(await (db.select(db.extractorRuns)..where((t) => t.itemId.equals(id))).get(), isEmpty);
    });

    test('фото сменили — прежнего прочитанного нет, добавили ещё одно — остаётся', () async {
      final id = await add('Обед');
      await photo('p', id, 10, 0);
      await PhotoService.keep(db, id, seen);
      await photo('q', id, 20, 1);
      expect((await PhotoService.watch(db, id).first)!.food, hasLength(1));
      await (db.delete(db.attachments)..where((t) => t.id.equals('p'))).go();
      expect(await PhotoService.watch(db, id).first, isNull);
    });

    test('заметку спрятали — прочитанного не видно; стёрли, пока модель думала, — не падает', () async {
      await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайник', icon: 'lock', shape: 'pill', hidden: const Value(true)));
      final id = await add('Обед');
      await photo('p', id, 10, 0);
      await PhotoService.keep(db, id, seen);
      await (db.update(db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(folderId: Value('secret')));
      expect(await PhotoService.watch(db, id).first, isNull);
      await PhotoService.keep(db, 'нет такой', seen);
      expect(await db.select(db.extractorRuns).get(), hasLength(1));
    });
  });

  test('скрытая папка ИИ не видна: ни её имени в запросе, ни её заметок, ни их задач', () async {
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайник', icon: 'lock', shape: 'pill', hidden: const Value(true)));
    final hidden = await add('План побега', folder: 'secret');
    String? asked;
    reply = (body) {
      asked = jsonEncode(body);
      return answer({'folder_id': 'food'});
    };
    await add('Борщ постный');
    await worker().runOnce();
    expect(asked, isNot(contains('Тайник')));
    expect(asked, isNot(contains('побега')));
    expect(calls, 1);
    expect([for (final job in await db.select(db.aiJobs).get()) job.itemId], isNot(contains(hidden)));
  });

  test('в запросе — заголовки заметок, которые человек сам положил в папку; догадки ИИ туда не идут', () async {
    final placed = await add('Борщ бабушки', folder: 'food', by: SortedBy.user);
    final guessed = await add('Карбонара от модели', folder: 'food', by: SortedBy.ai);
    await (db.delete(db.aiJobs)..where((t) => t.itemId.isIn([placed, guessed]))).go();
    String? asked;
    reply = (body) {
      asked = jsonEncode(body);
      return answer({'folder_id': 'food'});
    };
    await add('Плов');
    await worker().runOnce();
    expect(asked, contains('food: Еда (заметки: «Борщ бабушки»)'));
    expect(asked, isNot(contains('Карбонара')));
  });

  // ревью 04.12.2026: у папки, которую наполнял ИИ, модель видела одно имя
  test('решение ИИ, подтверждённое тем, что заметку открыли, — образец папки', () async {
    final confirmed = await add('Лазанья', folder: 'food', by: SortedBy.ai);
    await (db.update(db.items)..where((t) => t.id.equals(confirmed))).write(ItemsCompanion(openedAt: Value(now)));
    await (db.delete(db.aiJobs)..where((t) => t.itemId.equals(confirmed))).go();
    String? asked;
    reply = (body) {
      asked = jsonEncode(body);
      return answer({'folder_id': 'food'});
    };
    await add('Плов');
    await worker().runOnce();
    expect(asked, contains('«Лазанья»'));
  });

  // ревью 04.12.2026: «не знаю» закрывало заметку навсегда — появилась подходящая папка,
  // а заметка так и лежала «Без папки»
  test('модель не знала, куда положить, — появилась новая папка, и заметку спрашивают снова', () async {
    reply = (_) => answer({'folder_id': null});
    final unsure = await add('Поменять масло в машине');
    await worker().runOnce();
    expect((await item(unsure)).folderId, isNull);
    expect(calls, 1);
    // без новых папок повторного вопроса нет
    await worker().runOnce();
    expect(calls, 1);
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'car', name: 'Машина', icon: 'directions_car', shape: 'pill'));
    reply = (_) => answer({'folder_id': 'car'});
    await worker().runOnce();
    expect(calls, 2);
    expect((await item(unsure)).folderId, 'car');
    expect((await item(unsure)).sortedBy, SortedBy.ai);
  });

  test('401 ставит очередь на паузу и больше не зовёт клиента', () async {
    reply = (_) => http.Response('{}', 401);
    await add('a');
    await add('b');
    await worker().runOnce();
    expect(calls, 1);
    expect(settings.ai.paused, isTrue);
    await worker().runOnce();
    expect(calls, 1);
  });

  test('смена ключа снимает паузу', () async {
    reply = (_) => http.Response('{}', 401);
    await add('a');
    await worker().runOnce();
    await settings.saveKey('sk-new');
    reply = (_) => answer({});
    await worker().runOnce();
    expect(calls, 2);
  });

  test('429 переносит задачу на retryAfter', () async {
    reply = (_) => http.Response('{}', 429, headers: {'retry-after': '30'});
    await add('a');
    await worker().runOnce();
    expect(settings.ai.retryAt, now.add(const Duration(seconds: 30)));
    await worker().runOnce();
    expect(calls, 1);
    now = now.add(const Duration(seconds: 31));
    await worker().runOnce();
    expect(calls, 2);
  });

  test('битый ответ: sortState failed, попытка +1, следующая через 2^n минут, не больше 6 часов', () async {
    reply = (_) => http.Response(jsonEncode({'choices': [{'message': {'content': 'не JSON'}}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    final id = await add('a');
    await worker().runOnce();
    final job = await db.select(db.aiJobs).getSingle();
    expect(job.attempts, 1);
    expect(job.nextTryAt, now.add(const Duration(minutes: 2)));
    expect((await item(id)).sortState, SortState.failed);
    expect(nextTryDelay(20), const Duration(hours: 6));
  });

  test('модель думала слишком долго — вещь ждёт повтора, а очередь идёт дальше', () async {
    reply = (body) {
      if (jsonEncode(body).contains('долгая')) throw TimeoutException('думает');
      return answer({'folder_id': 'food'});
    };
    final slow = await add('долгая мысль');
    final quick = await add('Борщ');
    final report = await worker().runOnce();
    expect(report.stopped, isNull);
    expect((await item(quick)).folderId, 'food');
    final job = await db.select(db.aiJobs).getSingle();
    expect(job.itemId, slow);
    expect(job.attempts, 1);
    expect(job.nextTryAt, now.add(const Duration(minutes: 2)));
  });

  test('новая папка от ИИ заводится с createdByAi', () async {
    reply = (_) => answer({'new_folder': {'name': 'Дача', 'icon': 'yard'}});
    final id = await add('Посадить чеснок');
    await worker().runOnce();
    final folder = await (db.select(db.folders)..where((t) => t.name.equals('Дача'))).getSingle();
    expect(folder.createdByAi, isTrue);
    expect((await item(id)).folderId, folder.id);
  });

  test('drain разбирает всю очередь, даже больше десяти вещей за раз', () async {
    reply = (_) => answer({'folder_id': 'food'});
    for (var index = 0; index < 12; index++) {
      await add('Рецепт $index');
    }
    await worker().drain();
    expect(await db.select(db.aiJobs).get(), isEmpty);
    final placed = await (db.select(db.items)..where((t) => t.folderId.equals('food'))).get();
    expect(placed, hasLength(12));
  });

  test('свежая ссылка без превью ждёт его, а не уходит модели голым адресом', () async {
    reply = (_) => answer({'folder_id': 'food'});
    final id = await add('https://example.com/borsch');
    await (db.update(db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(url: Value('https://example.com/borsch')));
    await worker().runOnce();
    expect(calls, 0);
    expect((await db.select(db.aiJobs).getSingle()).nextTryAt.isAfter(now), isTrue);
    now = now.add(const Duration(minutes: 3));
    await worker().runOnce();
    expect(calls, 1);
  });

  test('человек переложил вещь, пока модель думала, — его решение остаётся', () async {
    late String id;
    reply = (_) {
      // ответ ещё в пути, а человек уже перенёс вещь
      db.customStatement("UPDATE items SET folder_id = 'mine', sorted_by = 'user' WHERE id = '$id'");
      return answer({'folder_id': 'food'});
    };
    id = await add('Борщ');
    await worker().runOnce();
    final saved = await item(id);
    expect(saved.folderId, 'mine');
    expect(saved.sortedBy, SortedBy.user);
  });

  test('ИИ положил вещь в папку — об этом приходит событие для плашки', () async {
    reply = (_) => answer({'folder_id': 'food'});
    final id = await add('Борщ');
    final run = worker();
    final events = <AiSorted>[];
    final subscription = run.sorted.listen(events.add);
    await run.runOnce();
    await subscription.cancel();
    expect(events.single.itemId, id);
    expect(events.single.folderName, 'Еда');
  });

  group('голосовые', () {
    late Directory files;
    setUp(() => files = Directory.systemTemp.createTempSync('stowa_voice'));
    tearDown(() => files.deleteSync(recursive: true));

    Future<String> addVoice({String? folder, SortedBy by = SortedBy.none}) async {
      final id = await add('', folder: folder, by: by);
      await (db.update(db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(kind: Value(ItemKind.voice)));
      File('${files.path}/voice.m4a').writeAsBytesSync([1, 2, 3]);
      await db.into(db.attachments).insert(AttachmentsCompanion.insert(id: 'a$id', itemId: id, path: 'voice.m4a', mime: 'audio/mp4', size: 3));
      return id;
    }

    AiWorker voiceWorker(List<String> paths) => AiWorker(
      db,
      settings: settings,
      http: MockClient((request) async {
        calls++;
        paths.add(request.url.path);
        if (request.url.path.endsWith('/audio/transcriptions')) {
          return http.Response(jsonEncode({'text': 'купить рассаду томатов'}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
        }
        return reply(jsonDecode(request.body) as Map<String, Object?>);
      }),
      clock: () => now,
      timeZone: 'Europe/Chisinau',
      filesRoot: files,
    );

    test('с моделью речи голосовое сперва расшифровывается, потом раскладывается по тексту', () async {
      await settings.setSpeechModel('openai/whisper-1');
      String? sent;
      reply = (body) {
        sent = jsonEncode(body);
        return answer({'folder_id': 'food'});
      };
      final id = await addVoice();
      final paths = <String>[];
      await voiceWorker(paths).runOnce();
      expect(paths.first, endsWith('/audio/transcriptions'));
      final saved = await item(id);
      expect(saved.transcript, 'купить рассаду томатов');
      expect(saved.folderId, 'food');
      expect(sent, contains('рассаду томатов'));
    });

    test('разложенное голосовое с моделью речи только расшифровывается: разбор не нужен', () async {
      await settings.setSpeechModel('openai/whisper-1');
      reply = (_) => answer({'folder_id': 'food'});
      final id = await addVoice(folder: 'mine', by: SortedBy.similar);
      final paths = <String>[];
      await voiceWorker(paths).runOnce();
      expect(paths, [endsWith('/audio/transcriptions')]);
      expect(((await item(id)).transcript, (await item(id)).folderId), ('купить рассаду томатов', 'mine'));
      expect(await db.select(db.aiJobs).get(), isEmpty);
    });

    test('без модели речи разложенное голосовое не тратит запрос', () async {
      reply = (_) => answer({});
      await addVoice(folder: 'mine', by: SortedBy.similar);
      await voiceWorker([]).runOnce();
      expect(calls, 0);
      expect(await db.select(db.aiJobs).get(), isEmpty);
    });
  });

  test('выключенный разбор не зовёт модель, задачи ждут включения', () async {
    reply = (_) => answer({'folder_id': 'food'});
    await add('a');
    await settings.setAiEnabled(false);
    await worker().drain();
    expect(calls, 0);
    expect(await db.select(db.aiJobs).get(), hasLength(1));

    await settings.setAiEnabled(true);
    await worker().drain();
    expect(calls, 1);
    expect(await db.select(db.aiJobs).get(), isEmpty);
  });

  test('выключили посреди прохода — следующая заметка модели уже не уходит', () async {
    reply = (_) {
      // человек выключил разбор, пока модель отвечала на первую заметку
      settings.setAiEnabled(false);
      return answer({'folder_id': 'food'});
    };
    await add('a');
    await add('b');
    await worker().runOnce();
    expect(calls, 1);
  });

  test('без ключа очередь не идёт вовсе', () async {
    await settings.saveKey(null);
    reply = (_) => answer({});
    await add('a');
    await worker().runOnce();
    expect(calls, 0);
  });

  test('в «Без папки» стало 4 вещи — предлагаются новые папки', () async {
    final ids = [for (final text in ['Чеснок посадить', 'Полить огурцы', 'Купить семена', 'Позвонить маме']) await add(text, by: SortedBy.user)];
    await db.delete(db.aiJobs).go();
    reply = (body) => jsonEncode(body).contains('stowa_sort')
        ? answer({})
        : http.Response(jsonEncode({'choices': [{'message': {'content': jsonEncode({'folders': [{'name': 'Огород', 'icon': 'yard', 'item_ids': ids.take(3).toList()}]})}}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    await (db.update(db.items)).write(const ItemsCompanion(sortedBy: Value(SortedBy.none)));
    final report = await worker().runCluster();
    expect(report, 1);
    final garden = await (db.select(db.folders)..where((t) => t.name.equals('Огород'))).getSingle();
    expect(garden.createdByAi, isTrue);
    expect((await item(ids[0])).folderId, garden.id);
    expect((await item(ids[3])).folderId, isNull);
  });

  group('короткий заголовок от модели', () {
    test('заголовок придумало приложение — модель пишет свой, в запросе об этом сказано', () async {
      final id = await add('Встреча с дизайнером. Обсудить новый логотип');
      await (db.update(db.items)..where((t) => t.id.equals(id))).write(const ItemsCompanion(title: Value('Встреча с дизайнером'), titleShort: Value(true)));
      String? sent;
      reply = (body) {
        sent = jsonEncode(body);
        return answer({'title': 'Логотип с дизайнером'});
      };
      await worker().runOnce();
      expect((await item(id)).title, 'Логотип с дизайнером');
      expect(sent, contains('(note): Нужен заголовок'));
    });

    test('заголовок дал человек — модель его не трогает и не просит', () async {
      final id = await add('Встреча с дизайнером');
      String? sent;
      reply = (body) {
        sent = jsonEncode(body);
        return answer({'title': 'Совсем другое'});
      };
      await worker().runOnce();
      expect((await item(id)).title, 'Встреча с дизайнером');
      expect(sent, isNot(contains('(note): Нужен заголовок')));
    });
  });
}
