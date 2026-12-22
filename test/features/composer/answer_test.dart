import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';

import '../../helpers/test_app.dart';

// Ответ на вопрос прямо над строкой (22.12.2026)
void main() {
  late TestWorld world;
  late List<Map<String, Object?>> replies;
  late List<String> opened;

  setUp(() {
    world = TestWorld();
    replies = [];
    opened = [];
    world.aiHttp = MockClient(
      (request) async => http.Response(
        jsonEncode({'choices': [{'message': {'content': jsonEncode({'notes': <Object?>[], 'search': <String>[], 'sources': <String>[], 'answer': null, 'count': <Object?>[], ...replies.removeAt(0)})}}]}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
  });
  tearDown(() => world.dispose());

  Future<void> withAi() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-or-test');
    await settings.saveConsent('openrouter.ai');
    world.settings = settings;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> add(String id, String text, {int daysAgo = 0}) => world.db
      .into(world.db.items)
      .insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: text.split('\n').first, body: Value(text), createdAt: world.now.subtract(Duration(days: daysAgo)), updatedAt: world.now));

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 880), bool writeOnly = false}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(LineDock(onOpenItem: opened.add, writeOnly: writeOnly)));
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await settle(tester);
  }

  String field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;
  Future<int> notes() async => (await world.db.select(world.db.items).get()).where((one) => one.deletedAt == null).length;

  testWidgets('ответ стоит в панели, пока печатают; кнопка показывает записи, касание открывает заметку', (tester) async {
    await add('a', 'такси 120 лей', daysAgo: 1);
    await add('b', 'такси 80 лей', daysAgo: 3);
    await add('c', 'кофе 45 лей', daysAgo: 2);
    await open(tester);
    await type(tester, 'сколько потратил на такси за месяц');
    expect(find.text('200\u00a0лей'), findsOneWidget);
    expect(find.textContaining('Такси · '), findsOneWidget);
    expect(find.textContaining('2 записи'), findsOneWidget);
    await tester.tap(find.text('Показать'));
    await settle(tester);
    expect(find.text('120\u00a0лей'), findsOneWidget);
    expect(find.text('80\u00a0лей'), findsOneWidget);
    expect(find.text('45\u00a0лей'), findsNothing);
    // вопрос остался: следом спрашивают «за год»
    expect(field(tester), 'сколько потратил на такси за месяц');
    await tester.tap(find.text('80\u00a0лей'));
    await settle(tester);
    expect(opened, ['b']);
    expect(await notes(), 3);
  });

  testWidgets('вопрос можно и сохранить', (tester) async {
    await add('a', 'вес 80');
    await open(tester);
    await type(tester, 'какой у меня вес');
    expect(find.text('80\u00a0кг'), findsOneWidget);
    await tester.tap(find.textContaining('Закинуть').last);
    await settle(tester);
    expect(await notes(), 2);
  });

  testWidgets('записей нет — обычная панель, без ответа', (tester) async {
    await add('a', 'вес 80');
    await open(tester);
    await type(tester, 'сколько потратил на такси за месяц');
    expect(find.text('Показать'), findsNothing);
    expect(find.textContaining('Закинуть'), findsWidgets);
  });

  // окно виджета открывается без кода: ответ показал бы записи
  testWidgets('под замком ответа нет', (tester) async {
    await add('a', 'вес 80');
    await open(tester, writeOnly: true);
    await type(tester, 'какой у меня вес');
    expect(find.text('80\u00a0кг'), findsNothing);
    expect(find.text('Показать'), findsNothing);
  });

  testWidgets('ИИ: «Спросить ИИ», карточка с источниками, «В заметку» и крестик', (tester) async {
    await withAi();
    for (var index = 0; index < 6; index++) {
      await add('n$index', 'Поменял масло, запись $index', daysAgo: index + 1);
    }
    final reply = {'answer': 'Масло ты менял вчера.', 'sources': [for (var index = 0; index < 6; index++) 'n$index']};
    replies
      ..add({'search': ['масло']})
      ..add(reply);
    await open(tester);
    await type(tester, 'Когда я менял масло?');
    await tester.tap(find.text('Спросить ИИ'));
    await settle(tester);
    await settle(tester);
    expect(find.byKey(const ValueKey('answer-card')), findsOneWidget);
    expect(find.text('Масло ты менял вчера.'), findsOneWidget);
    expect(field(tester), isEmpty);
    expect(await notes(), 6);
    expect(find.text('Поменял масло, запись 2'), findsOneWidget);
    expect(find.text('Поменял масло, запись 5'), findsNothing);
    await tester.tap(find.text('Ещё 3'));
    await settle(tester);
    await tester.ensureVisible(find.text('Поменял масло, запись 5'));
    await settle(tester);
    // панель открыта — карточка прячется, закрылась — на месте
    await type(tester, 'вес');
    expect(find.byKey(const ValueKey('answer-card')), findsNothing);
    await type(tester, '');
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);
    expect(find.byKey(const ValueKey('answer-card')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('answer-keep')));
    await settle(tester);
    expect(await notes(), 7);
    expect(find.byKey(const ValueKey('answer-card')), findsNothing);
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    expect(await notes(), 6);
    await tester.tap(find.byKey(const ValueKey('answer-close')));
    await settle(tester);
    expect(find.byKey(const ValueKey('answer-card')), findsNothing);
  });

  testWidgets('320 точек, крупный шрифт и длинный ответ: карточка и лист влезают', (tester) async {
    await withAi();
    await add('n', 'Очень длинное название заметки про замену масла и всего остального');
    await add('m', 'такси 1234567,89 лей\nтакси 10 евро');
    replies.add({'answer': 'Длинный ответ. ' * 60, 'sources': ['n']});
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 640));
    await type(tester, 'сколько потратил на такси за месяц');
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('Такси · ').first);
    await settle(tester);
    expect(find.byType(ListView), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(160, 5));
    await settle(tester);
    await type(tester, 'Почему так вышло?');
    await tester.tap(find.text('Спросить ИИ'));
    await settle(tester);
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('answer-card')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('answer-card'))).height, lessThanOrEqualTo(320));
  });
}
