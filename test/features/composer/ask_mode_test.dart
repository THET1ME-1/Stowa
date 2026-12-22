import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/providers.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';

import '../../helpers/test_app.dart';

// Режим «Попросить ИИ» (21.12.2026): поручение в строке становится готовыми заметками.
void main() {
  late TestWorld world;
  late Completer<http.Response> reply;
  late List<String> asked;

  setUp(() async {
    world = TestWorld();
    reply = Completer();
    asked = [];
    world.aiHttp = MockClient((request) async {
      asked.add(request.body);
      return reply.future;
    });
  });
  tearDown(() => world.dispose());

  Future<void> withAi() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-or-test');
    await settings.saveConsent('openrouter.ai');
    world.settings = settings;
  }

  http.Response notes(List<Map<String, Object?>> notes) => http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {'content': jsonEncode({'notes': notes, 'search': <String>[], 'sources': <String>[]})},
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  // крутилка плашки крутится, пока модель думает: pumpAndSettle её не дождётся; база и разбор
  // ответа идут в настоящем времени — между кадрами ждём его
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  String field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> open(WidgetTester tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    // заметки ленты разбирают факты в настоящем времени: одних кадров мало
    await settle(tester);
    await tester.showKeyboard(find.byType(TextField));
    await settle(tester);
  }

  testWidgets('без ключа искорки нет', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('line-ask')), findsNothing);
  });

  testWidgets('под замком искорки нет: строка только закидывает', (tester) async {
    await withAi();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(Scaffold(body: Stack(children: [Positioned.fill(child: LineDock(onOpenItem: (_) {}, writeOnly: true))]))));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('line-ask')), findsNothing);
    await tester.enterText(find.byType(TextField), 'составь план');
    await tester.pumpAndSettle();
    expect(find.text('Сделать через ИИ'), findsNothing);
  });

  testWidgets('в боковой панели браузера поручений нет', (tester) async {
    await withAi();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(ProviderScope(overrides: [...world.overrides, askWindowProvider.overrideWithValue(false)], child: const StowaApp(locale: Locale('ru'))));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('line-ask')), findsNothing);
  });

  testWidgets('Enter в режиме переносит строку, платный запрос уходит только кнопкой', (tester) async {
    await withAi();
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('line-ask')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Распиши дела');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(asked, isEmpty);
    expect(find.text('Попросить ИИ'), findsWidgets);
  });

  testWidgets('искорка включает режим: чип, подсказка поручения, «Сделать» уносит поручение и кладёт заметку', (tester) async {
    await withAi();
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('line-ask')));
    await tester.pumpAndSettle();
    expect(find.text('Попросить ИИ'), findsWidgets);
    expect(find.text('Составь список покупок'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Составь список покупок на неделю в пятницу');
    await tester.pumpAndSettle();
    // дата в поручении — часть задания, не чип напоминания
    expect(find.textContaining('Напомнить'), findsNothing);
    expect(find.text('Сделать через ИИ'), findsOneWidget);
    await tester.tap(find.text('Сделать'));
    await settle(tester);
    expect(find.textContaining('Делаю'), findsOneWidget);
    expect(asked, hasLength(1));
    expect(asked.single, contains('Составь список покупок на неделю в пятницу'));

    reply.complete(notes([
      {'title': 'Покупки на неделю', 'body': '- [ ] молоко\n- [ ] хлеб', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null},
    ]));
    await settle(tester);
    expect(find.text('Готово: «Покупки на неделю»'), findsOneWidget);
    final saved = await world.db.select(world.db.items).getSingle();
    expect(saved.title, 'Покупки на неделю');
    expect(saved.body, '- [ ] молоко\n- [ ] хлеб');
    expect(saved.reminderAt, isNull);

    // «Отменить» уносит созданное в корзину и возвращает поручение в строку
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    final gone = await world.db.select(world.db.items).getSingle();
    expect(gone.deletedAt, isNotNull);
    expect(field(tester), 'Составь список покупок на неделю в пятницу');
  });

  http.Response changes({List<Map<String, Object?>> edits = const [], List<String> delete = const [], List<String> search = const []}) => http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {'content': jsonEncode({'notes': <Object?>[], 'edits': edits, 'delete': delete, 'search': search, 'sources': <String>[]})},
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Future<void> add(String id, String title, {String? body}) async {
    final at = DateTime.now().subtract(const Duration(hours: 1));
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(body ?? title), createdAt: at, updatedAt: at));
  }

  Future<void> give(WidgetTester tester, String text) async {
    await tester.tap(find.byKey(const ValueKey('line-ask')));
    await settle(tester);
    await tester.enterText(find.byType(TextField), text);
    await settle(tester);
    await tester.tap(find.text('Сделать'));
    await settle(tester);
  }

  testWidgets('готовая заметка поправлена: плашка, лист с разницей, «Отменить» в нём возвращает', (tester) async {
    await withAi();
    final replies = [
      changes(search: ['молоко']),
      changes(edits: [
        {'id': 'list', 'replace': [{'find': '- [ ] молоко', 'with': '- [x] молоко', 'everywhere': false}]},
      ]),
    ];
    world.aiHttp = MockClient((request) async => replies.removeAt(0));
    await add('list', 'Покупки',body: '- [ ] молоко\n- [ ] хлеб');
    await open(tester);
    await give(tester, 'Отметь молоко купленным');
    expect(find.text('Изменено: «Покупки»'), findsOneWidget);
    Future<String> body() async => (await world.db.select(world.db.items).getSingle()).body;
    expect(await body(), '- [x] молоко\n- [ ] хлеб');

    await tester.tap(find.text('Что изменилось'));
    await settle(tester);
    expect(find.textContaining('хлеб', findRichText: true), findsWidgets);
    expect(find.text('−'), findsOneWidget);
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    expect(await body(), '- [ ] молоко\n- [ ] хлеб');
    expect(field(tester), 'Отметь молоко купленным');
  });

  // хозяин 22.12.2026: «вставить фото или файл, ИИ не получается работать одновременно с промтом»
  testWidgets('приложенный файл уходит с поручением, при отказе и «Отменить» возвращается в строку', (tester) async {
    await withAi();
    final replies = [
      changes(),
      changes(search: ['вес']),
      changes(edits: [{'id': 'chart', 'append': '- 01.12.2026 Вес: 70,4 кг'}]),
    ];
    world.aiHttp = MockClient((request) async {
      asked.add(request.body);
      return replies.removeAt(0);
    });
    await add('chart', 'График веса', body: 'Вес по дням');
    await open(tester);
    // «Убрать» подписан и крестик чипа режима: плитку файла узнаём по ключу с путём
    final tile = find.byWidgetPredicate((widget) => widget.key is ValueKey<String> && (widget.key! as ValueKey<String>).value.startsWith('p/'));
    world.pasted.add([XFile.fromData(utf8.encode('01.12.2026 70,4'), name: 'вес.txt', mimeType: 'text/plain')]);
    // вставленное ложится на настоящий диск: на GitHub одного круга не хватило
    for (var round = 0; round < 10 && tile.evaluate().isEmpty; round++) {
      await settle(tester);
    }
    expect(tile, findsOneWidget);
    await give(tester, 'Обнови график веса из файла');
    // файл читается с диска перед запросом
    for (var round = 0; round < 10 && find.text('Модель ничего не сделала, скажи поручение иначе').evaluate().isEmpty; round++) {
      await settle(tester);
    }
    expect(asked.single, contains('01.12.2026 70,4'));
    expect(find.text('Модель ничего не сделала, скажи поручение иначе'), findsOneWidget);
    expect((field(tester), tile.evaluate().length), ('Обнови график веса из файла', 1));

    await tester.tap(find.text('Сделать'));
    await settle(tester);
    for (var round = 0; round < 10 && asked.length < 3; round++) {
      await settle(tester);
    }
    expect(asked, hasLength(3));
    expect(asked.last, contains('01.12.2026 70,4'));
    // приложенное ложится в заметку на настоящий диск: ждём, пока плашка сменится
    for (var round = 0; round < 10 && find.text('Изменено: «График веса»').evaluate().isEmpty; round++) {
      await settle(tester);
    }
    expect(find.text('Изменено: «График веса»'), findsOneWidget);
    expect(await world.db.select(world.db.attachments).get(), hasLength(1));
    expect(tile, findsNothing);
    Future<String> body() async => (await world.db.select(world.db.items).getSingle()).body;
    expect(await body(), contains('70,4'));
    await tester.tap(find.text('Отменить'));
    for (var round = 0; round < 10 && tile.evaluate().isEmpty; round++) {
      await settle(tester);
    }
    expect(await body(), 'Вес по дням');
    expect(tile, findsOneWidget);
  });

  testWidgets('много удалений — сперва вопрос; «Отмена» ничего не трогает', (tester) async {
    await withAi();
    for (var index = 0; index < 12; index++) {
      await add('n$index', 'Черновик $index');
    }
    final all = [for (var index = 0; index < 12; index++) 'n$index'];
    final replies = [changes(search: ['черновик']), changes(delete: all), changes(search: ['черновик']), changes(delete: all)];
    world.aiHttp = MockClient((request) async => replies.removeAt(0));
    await open(tester);
    await give(tester, 'Удали черновики');
    expect(find.text('Удалить 12 заметок?'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await settle(tester);
    Future<int> alive() async => (await world.db.select(world.db.items).get()).where((one) => one.deletedAt == null).length;
    expect(await alive(), 12);
    expect(field(tester), 'Удали черновики');

    await tester.tap(find.text('Сделать'));
    await settle(tester);
    await tester.tap(find.text('Удалить'));
    await settle(tester);
    expect(await alive(), 0);
    expect(find.text('Удалено 12 заметок'), findsOneWidget);
  });

  testWidgets('ключ не принят — поручение снова в строке, в режиме', (tester) async {
    await withAi();
    await open(tester);
    await tester.enterText(find.byType(TextField), '/попроси ');
    await tester.pumpAndSettle();
    // команда ушла из текста, строка в режиме
    expect(field(tester), isEmpty);
    expect(find.text('Составь список покупок'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Распиши дела на завтра');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сделать'));
    await settle(tester);
    reply.complete(http.Response('{"error":{"message":"invalid api key"}}', 401));
    await settle(tester);
    expect(find.text('Поставщик не принял ключ ИИ'), findsOneWidget);
    expect(field(tester), 'Распиши дела на завтра');
    expect(find.text('Попросить ИИ'), findsWidgets);
    expect(await world.db.select(world.db.items).get(), isEmpty);
  });

  testWidgets('ключ пропал с телефона: сказано прямо, «Настройки» ведут к ключу, поручение цело', (tester) async {
    await withAi();
    world.settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await open(tester);
    await give(tester, 'Распиши дела на завтра');
    expect(find.text('Ключ ИИ не читается, вставь его заново'), findsOneWidget);
    expect(field(tester), 'Распиши дела на завтра');
    expect(asked, isEmpty);
    await tester.tap(find.text('Настройки'));
    await settle(tester);
    expect(find.text('Ключ пропал с устройства'), findsOneWidget);
    expect(find.text('Не задан'), findsOneWidget);
    expect(find.text('Работает'), findsNothing);
  });

  testWidgets('вне режима «составь…» предлагает ИИ, но кнопка по-прежнему закидывает', (tester) async {
    await withAi();
    await open(tester);
    await tester.enterText(find.byType(TextField), 'составь план ремонта');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Сделать через ИИ'), findsOneWidget);
    expect(find.text('Закинуть'), findsOneWidget);
    await tester.tap(find.text('Сделать через ИИ'));
    await settle(tester);
    expect(asked, hasLength(1));
    reply.complete(notes([
      {'title': 'План ремонта', 'body': '## Кухня\n- [ ] плитка', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null},
    ]));
    await settle(tester);
    final saved = await world.db.select(world.db.items).getSingle();
    expect(saved.title, 'План ремонта');
    expect(saved.sortedBy, isNot(SortedBy.user));
  });
}
