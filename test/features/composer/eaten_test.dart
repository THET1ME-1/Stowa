import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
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
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/services/photo_service.dart';

import '../../helpers/test_app.dart';

// Знакомая еда пишется в дневник без ИИ (22.12.2026)
void main() {
  late TestWorld world;
  late List<Map<String, Object?>> replies;
  late List<String> asked;

  setUp(() async {
    world = TestWorld();
    SharedPreferences.setMockInitialValues({});
    world.settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    replies = [];
    asked = [];
    world.aiHttp = MockClient((request) async {
      asked.add(request.body);
      return http.Response(jsonEncode({'choices': [{'message': {'content': jsonEncode(replies.removeAt(0))}}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
  });
  tearDown(() => world.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> withAi() async {
    await world.settings!.saveKey('sk-or-test');
    await world.settings!.saveConsent('openrouter.ai');
  }

  // TestWorld живёт 2 ноября 2026
  Future<void> diary(String body) => world.db
      .into(world.db.items)
      .insert(ItemsCompanion.insert(id: 'diary', kind: ItemKind.note, title: 'Дневник питания', body: Value(body), createdAt: world.now.subtract(const Duration(days: 20)), updatedAt: world.now.subtract(const Duration(hours: 2))));
  const plain = '## 1 ноября\n- Овсянка 200 г: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г\nИтого: 180 ккал';

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 880), bool writeOnly = false}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(LineDock(onOpenItem: (_) {}, writeOnly: writeOnly)));
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await settle(tester);
  }

  String field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;
  Future<String> body(String id) async => (await (world.db.select(world.db.items)..where((t) => t.id.equals(id))).getSingle()).body;
  Future<List<Item>> notes() async => (await world.db.select(world.db.items).get()).where((one) => one.deletedAt == null).toList();
  Future<double> today() async => (await MeasuresRepository(world.db).all()).where((one) => one.key == 'calories' && one.at.day == 2 && one.at.month == 11).fold<double>(0, (sum, one) => sum + one.value);

  testWidgets('«съел овсянку» — с обычной порцией, новым днём в дневник; «Отменить» возвращает', (tester) async {
    await diary(plain);
    await open(tester);
    await type(tester, 'съел овсянку');
    expect(find.text('Овсянка 200 г'), findsOneWidget);
    expect(find.text('180 ккал · в дневник питания'), findsOneWidget);
    await tester.tap(find.text('Записать'));
    await settle(tester);
    expect(await body('diary'), '$plain\n\n## 2 ноября\n- Овсянка 200 г: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г\nИтого: 180 ккал, белки 6 г, жиры 3 г, углеводы 31 г');
    expect(await today(), 180);
    expect(field(tester), isEmpty);
    expect(await notes(), hasLength(1));
    expect(asked, isEmpty);
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    expect(await body('diary'), plain);
    expect(field(tester), 'съел овсянку');
  });

  testWidgets('продукт с этикетки фото; дневника нет — заводится, вторая еда ложится в него же', (tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'photo', kind: ItemKind.image, title: 'Йогурт', body: const Value(''), createdAt: world.now, updatedAt: world.now));
    await world.db.into(world.db.attachments).insert(AttachmentsCompanion.insert(id: 'p', itemId: 'photo', path: 'p.jpg', mime: 'image/jpeg', size: 10));
    await PhotoService.keep(world.db, 'photo', const PhotoReading(food: [Food(name: 'Йогурт греческий', kcal: 120, protein: 5, fat: 10, carbs: 4, grams: 350, label: true)]));
    await open(tester);
    await type(tester, 'съел йогурт 200 г');
    await tester.tap(find.text('Записать'));
    await settle(tester);
    expect((await notes()).map((one) => one.title), contains('Дневник питания'));
    expect(await today(), 240);
    await type(tester, 'на ужин йогурт');
    expect(find.text('Йогурт греческий 200 г'), findsOneWidget);
    await tester.tap(find.text('Записать'));
    await settle(tester);
    expect(await notes(), hasLength(2));
    expect(await today(), 480);
    expect(asked, isEmpty);
  });

  // «Дневник» — это и личный дневник: еду в него не пишем
  testWidgets('личный дневник не трогаем: заводится свой, для еды', (tester) async {
    const personal = '## 1 ноября\nВстретились с Федей, долго гуляли.';
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'mine', kind: ItemKind.note, title: 'Дневник', body: const Value(personal), createdAt: world.now, updatedAt: world.now));
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'cake', kind: ItemKind.note, title: 'Состав', body: const Value('Овсянка 200 г: 180 ккал'), createdAt: world.now, updatedAt: world.now));
    await open(tester);
    await type(tester, 'съел овсянку');
    await tester.tap(find.text('Записать'));
    await settle(tester);
    expect(await body('mine'), personal);
    expect((await notes()).map((one) => one.title), contains('Дневник питания'));
    expect(await today(), 180);
  });

  testWidgets('дневник таблицей правит модель — с готовыми числами; не вышло — слова человека назад', (tester) async {
    await withAi();
    await diary('| День | Продукт | Ккал |\n|---|---|---|\n| 1.11.2026 | Гречка 200 г | 220 |');
    replies.add({'notes': <Object?>[], 'search': <String>[], 'sources': <String>[]});
    await open(tester);
    await type(tester, 'съел гречку 100 г');
    await tester.tap(find.text('Записать'));
    await settle(tester);
    await settle(tester);
    expect(asked.single, contains('Гречка, 100 г: 110 ккал'));
    expect(field(tester), 'съел гречку 100 г');
  });

  testWidgets('та же таблица без ИИ — запись рядом, калории дня сходятся', (tester) async {
    await diary('| День | Продукт | Ккал |\n|---|---|---|\n| 1.11.2026 | Гречка 200 г | 220 |');
    await open(tester);
    await type(tester, 'съел гречку 100 г');
    await tester.tap(find.text('Записать'));
    await settle(tester);
    expect(await today(), 110);
    expect(await notes(), hasLength(2));
  });

  testWidgets('незнакомое, чужой день и замок — строки нет', (tester) async {
    await diary(plain);
    await open(tester);
    for (final text in ['съел пиццу', 'вчера съел овсянку', 'овсянка']) {
      await type(tester, text);
      expect(find.text('Записать'), findsNothing, reason: text);
    }
  });

  testWidgets('под замком свою еду не называем', (tester) async {
    await diary(plain);
    await open(tester, writeOnly: true);
    await type(tester, 'съел овсянку');
    expect(find.text('Записать'), findsNothing);
  });

  testWidgets('знакомая еда уходит модели с готовыми числами', (tester) async {
    await withAi();
    await diary(plain);
    replies.add({'notes': [{'title': 'x', 'body': 'y'}], 'search': <String>[], 'sources': <String>[]});
    await open(tester);
    await tester.tap(find.byType(TextField));
    await settle(tester);
    await type(tester, '/попроси ');
    await type(tester, 'съел овсянку и пиццу');
    await tester.tap(find.text('Сделать'));
    await settle(tester);
    await settle(tester);
    expect(asked.single, contains('Овсянка: 90.0 ккал'));
    expect(asked.single, contains('обычная порция 200 г'));
  });

  testWidgets('320 точек и крупный шрифт: длинный список влезает', (tester) async {
    await diary(plain);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 700));
    await type(tester, 'съел овсянку 100 г, овсянку 200 г, овсянку 300 г');
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Овсянка 100 г'), findsOneWidget);
  });
}
