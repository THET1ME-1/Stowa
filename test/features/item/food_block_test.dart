import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/services/ask_service.dart';
import 'package:stowa/services/food_service.dart';

import '../../helpers/test_app.dart';

// Калории по фото (22.12.2026, идея хозяина со снимком холодильника)
void main() {
  late TestWorld world;
  late List<Map<String, Object?>> asked;
  late List<Map<String, Object?>> replies;

  setUp(() async {
    world = TestWorld()..foodImage = (_) async => 'QUJD';
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-or-test');
    await settings.saveConsent('openrouter.ai');
    world.settings = settings;
    asked = [];
    replies = [];
    world.aiHttp = MockClient((request) async {
      asked.add(jsonDecode(request.body) as Map<String, Object?>);
      return http.Response(jsonEncode({'choices': [{'message': {'content': jsonEncode(replies.removeAt(0))}}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'fridge', kind: ItemKind.image, title: 'Холодильник', body: const Value('Холодильник'), createdAt: world.now, updatedAt: world.now, sortedBy: const Value(SortedBy.user)));
    await world.db.into(world.db.attachments).insert(AttachmentsCompanion.insert(id: 'photo', itemId: 'fridge', path: 'fridge.jpg', mime: 'image/jpeg', size: 10));
  });
  tearDown(() => world.dispose());

  final yogurt = {'name': 'Йогурт греческий', 'served': false, 'grams': 350, 'kcal': 120, 'protein': 5, 'fat': 10, 'carbs': 4};
  final soup = {'name': 'Тарелка супа', 'served': true, 'grams': 300, 'kcal': 50, 'protein': 3, 'fat': 2, 'carbs': 5};

  // крутилка на экране: pumpAndSettle её не дождётся
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 1400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'fridge')));
    await settle(tester);
  }

  testWidgets('в меню фото — «Посчитать калории»: блок с упаковкой и порцией', (tester) async {
    replies.add({'food': [yogurt, soup]});
    await open(tester);
    expect(find.byKey(const ValueKey('food-block')), findsNothing);
    await tester.tap(find.byTooltip('Ещё').first);
    await settle(tester);
    await tester.ensureVisible(find.text('Посчитать калории'));
    await tester.tap(find.text('Посчитать калории'));
    await settle(tester);
    expect(jsonEncode(asked.single), contains('data:image/jpeg;base64,QUJD'));
    expect(find.text('Йогурт греческий'), findsOneWidget);
    expect(find.text('420 ккал'), findsOneWidget);
    expect(find.text('упаковка 350 г'), findsOneWidget);
    expect(find.text('≈ 150 ккал'), findsOneWidget);
    expect(find.text('Белки 5, жиры 10, углеводы 4 на 100 г'), findsOneWidget);
  });

  testWidgets('«Я это съел»: порция отмечена, упаковку решает человек; пишется в дневник', (tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'diary', kind: ItemKind.note, title: 'Дневник питания', body: const Value('Дневник питания\n- Обед:'), createdAt: world.now, updatedAt: world.now));
    await FoodService.keep(world.db, 'fridge', parseFood([yogurt, soup]));
    replies
      ..add({'notes': [{'title': 'Обед', 'body': 'суп'}], 'search': ['дневник питания']})
      ..add({'edits': [{'id': 'diary', 'replace': [{'find': '- Обед:', 'with': '- Обед: суп 300 г, 150 ккал', 'everywhere': false}]}]});
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('food-ate')));
    await settle(tester);
    expect(find.text('Записать · 150 ккал'), findsOneWidget);
    await tester.tap(find.text('Йогурт греческий').last);
    await settle(tester);
    // из упаковки в 350 г по умолчанию берётся порция
    expect(find.text('Записать · 330 ккал'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('food-save')));
    await settle(tester);
    expect(jsonEncode(asked.first), contains('Всего: 330 ккал'));
    expect(find.text('Изменено: «Дневник питания»'), findsOneWidget);
    Future<String> diary() async => (await (world.db.select(world.db.items)..where((t) => t.id.equals('diary'))).getSingle()).body;
    expect(await diary(), contains('суп 300 г'));
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    expect(await diary(), 'Дневник питания\n- Обед:');
  });

  test('фото из скрытой папки поставщику не уходит', () async {
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
    await (world.db.update(world.db.items)..where((t) => t.id.equals('fridge'))).write(const ItemsCompanion(folderId: Value('secret')));
    final service = FoodService(world.db, settings: world.settings!, http: world.aiHttp!, clock: () => world.now, filesRoot: world.files, image: world.foodImage!);
    expect(await service.count('fridge'), AskFailure.missed);
    expect(asked, isEmpty);
  });

  // живая модель нашла в холодильнике 15 продуктов, сыр и апельсины — «порциями» по 600–1000 г
  testWidgets('холодильник: блок свёрнут, съеденным само ничего не отмечено', (tester) async {
    final fridge = [for (var index = 1; index <= 12; index++) {...yogurt, 'name': 'Продукт $index', 'grams': null}];
    await FoodService.keep(world.db, 'fridge', parseFood([...fridge, soup]));
    await open(tester, size: const Size(400, 2400));
    // порция — первой, хотя модель назвала её последней
    expect(find.text('Тарелка супа'), findsOneWidget);
    expect(find.text('Продукт 4'), findsOneWidget);
    expect(find.text('Продукт 5'), findsNothing);
    await tester.tap(find.text('Ещё 8'));
    await settle(tester);
    expect(find.text('Продукт 12'), findsOneWidget);
    await tester.tap(find.text('Свернуть'));
    await settle(tester);
    expect(find.text('Продукт 12'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('food-ate')));
    await settle(tester);
    expect(find.text('Записать · 150 ккал'), findsOneWidget);
    expect(find.byKey(const ValueKey('food-picked-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('food-free-1')), findsOneWidget);
  });

  testWidgets('еды нет — сказано, блока нет', (tester) async {
    replies.add({'food': <Object?>[]});
    await open(tester);
    await tester.tap(find.byTooltip('Ещё').first);
    await settle(tester);
    await tester.ensureVisible(find.text('Посчитать калории'));
    await tester.tap(find.text('Посчитать калории'));
    await settle(tester);
    expect(find.text('Еды на фото не видно'), findsOneWidget);
    expect(find.byKey(const ValueKey('food-block')), findsNothing);
  });

  testWidgets('320 точек и крупный шрифт: блок и лист влезают', (tester) async {
    await FoodService.keep(world.db, 'fridge', parseFood([yogurt, soup, {...yogurt, 'name': 'Соус чесночный с травами и очень длинным названием', 'grams': null}]));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 1600));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('food-ate')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('food-ate')));
    await settle(tester);
    expect(find.byKey(const ValueKey('food-save')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
