import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/measures_repository.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/photo_reading.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/services/ask_service.dart';
import 'package:stowa/services/photo_service.dart';

import '../../helpers/test_app.dart';

// Прочитанное с фото (22.12.2026): еда — идея хозяина со снимком холодильника, числа — «сделать
// универсальнее»
void main() {
  late TestWorld world;
  late List<Map<String, Object?>> asked;
  late List<Map<String, Object?>> replies;

  setUp(() async {
    world = TestWorld()
      ..photoImage = ((_) async => 'QUJD')
      ..deviceCountry = 'MD';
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
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'photo', kind: ItemKind.image, title: 'Снимок', body: const Value('Снимок'), createdAt: world.now, updatedAt: world.now, sortedBy: const Value(SortedBy.user)));
    await world.db.into(world.db.attachments).insert(AttachmentsCompanion.insert(id: 'p', itemId: 'photo', path: 'photo.jpg', mime: 'image/jpeg', size: 10));
  });
  tearDown(() => world.dispose());

  final yogurt = {'name': 'Йогурт греческий', 'served': false, 'label': true, 'grams': 350, 'kcal': 120, 'protein': 5, 'fat': 10, 'carbs': 4};
  final soup = {'name': 'Тарелка супа', 'served': true, 'label': false, 'grams': 300, 'kcal': 50, 'protein': 3, 'fat': 2, 'carbs': 5};
  Map<String, Object?> record(String of, num value, {String name = '', num? low, String? unit, String? group, String? day}) =>
      {'of': of, 'name': name, 'value': value, 'low': low, 'unit': unit, 'group': group, 'day': day};

  Future<void> keep({List<Object?> food = const [], List<Object?> records = const []}) =>
      PhotoService.keep(world.db, 'photo', parsePhoto({'food': food, 'records': records}, now: world.now)!);

  // крутилка на экране: pumpAndSettle её не дождётся
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 1600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    // после записи в заметку её факты разбираются заново, а пропавшее фото разбор ждёт
    world.files.createSync(recursive: true);
    File('${world.files.path}/photo.jpg').writeAsBytesSync(img.encodeJpg(img.Image(width: 8, height: 8)));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'photo')));
    await settle(tester);
  }

  Future<void> readFromMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ещё').first);
    await settle(tester);
    await tester.ensureVisible(find.text('Прочитать фото'));
    await tester.tap(find.text('Прочитать фото'));
    await settle(tester);
  }

  Future<String> body(String id) async => (await (world.db.select(world.db.items)..where((t) => t.id.equals(id))).getSingle()).body;

  testWidgets('в меню фото — «Прочитать фото»: еда с упаковкой и порцией', (tester) async {
    replies.add({'food': [yogurt, soup], 'records': <Object?>[]});
    await open(tester);
    expect(find.byKey(const ValueKey('food-block')), findsNothing);
    await readFromMenu(tester);
    expect(jsonEncode(asked.single), contains('data:image/jpeg;base64,QUJD'));
    expect(find.byKey(const ValueKey('photo-numbers')), findsNothing);
    expect(find.text('Йогурт греческий'), findsOneWidget);
    expect(find.text('420 ккал'), findsOneWidget);
    expect(find.text('упаковка 350 г'), findsOneWidget);
    expect(find.text('≈ 150 ккал'), findsOneWidget);
    expect(find.text('Белки 5, жиры 10, углеводы 4 на 100 г'), findsOneWidget);
  });

  testWidgets('чек и анализы: проверил, поправил, записал в эту же заметку; «Отменить» возвращает', (tester) async {
    replies.add({
      'food': <Object?>[],
      'records': [
        record('money', 240.5, name: 'Linella', group: 'food'),
        record('own', 140, name: 'Гемоглобин', unit: 'г/л', day: '2026-10-12'),
        record('weight', 80.4, unit: 'кг'),
      ],
    });
    await open(tester);
    await readFromMenu(tester);
    expect(find.text('Числа на фото'), findsOneWidget);
    // валюты на чеке нет — страна человека
    expect(find.text('240,5\u00a0лей'), findsOneWidget);
    expect(find.text('Linella'), findsOneWidget);
    expect(find.text('140\u00a0г/л'), findsOneWidget);
    expect(find.textContaining('12 октября 2026'), findsOneWidget);
    // само в заметку ничего не попало
    expect(await body('photo'), 'Снимок');
    expect(await MeasuresRepository(world.db).all(), isEmpty);

    await tester.tap(find.byKey(const ValueKey('photo-save')));
    await settle(tester);
    await tester.tap(find.text('Вес').last);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('photo-value-1')));
    await settle(tester);
    for (final key in ['1', '3', '8', ',', '5']) {
      await tester.tap(find.byKey(ValueKey('pad-$key')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('pad-done')));
    await settle(tester);
    expect(find.text('138,5\u00a0г/л'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('photo-write')));
    await settle(tester);
    expect(await body('photo'), 'Снимок\n\nЕда: 240,5 лей, Linella\n12.10.2026 Гемоглобин: 138,5 г/л');
    expect(find.text('Записано в заметку'), findsOneWidget);
    expect(await MeasuresRepository(world.db).all(), hasLength(2));
    // записанное ушло в текст; снятый вес и прочитанное иначе число ещё предлагаются
    expect(find.byKey(const ValueKey('photo-numbers')), findsOneWidget);
    expect(find.text('240,5\u00a0лей'), findsNothing);

    await tester.tap(find.text('Отменить'));
    await settle(tester);
    expect(await body('photo'), 'Снимок');
    expect(find.text('240,5\u00a0лей'), findsOneWidget);
  });

  testWidgets('всё записано — блока нет', (tester) async {
    await keep(records: [record('weight', 80.4, unit: 'кг'), record('pressure', 120, low: 80)]);
    await open(tester);
    expect(find.text('120/80'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('photo-save')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('photo-write')));
    await settle(tester);
    expect(await body('photo'), 'Снимок\n\nВес: 80,4 кг\nДавление: 120/80');
    expect(find.byKey(const ValueKey('photo-numbers')), findsNothing);
  });

  testWidgets('невозможное число калькулятора не принимается', (tester) async {
    await keep(records: [record('weight', 80.4, unit: 'кг')]);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('photo-save')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('photo-value-0')));
    await settle(tester);
    for (final key in ['9', '0', '0']) {
      await tester.tap(find.byKey(ValueKey('pad-$key')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('pad-done')));
    await settle(tester);
    expect(find.text('80,4\u00a0кг'), findsWidgets);
  });

  testWidgets('«Я это съел»: порция отмечена, упаковку решает человек; пишется в дневник', (tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'diary', kind: ItemKind.note, title: 'Дневник питания', body: const Value('Дневник питания\n- Обед:'), createdAt: world.now, updatedAt: world.now));
    await keep(food: [yogurt, soup]);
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
    expect(await body('diary'), contains('суп 300 г'));
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    expect(await body('diary'), 'Дневник питания\n- Обед:');
  });

  test('фото из скрытой папки поставщику не уходит', () async {
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
    await (world.db.update(world.db.items)..where((t) => t.id.equals('photo'))).write(const ItemsCompanion(folderId: Value('secret')));
    final service = PhotoService(world.db, settings: world.settings!, http: world.aiHttp!, clock: () => world.now, filesRoot: world.files, image: world.photoImage!);
    expect((await service.read('photo')).failure, AskFailure.missed);
    expect(asked, isEmpty);
  });

  // живая модель нашла в холодильнике 15 продуктов, сыр и апельсины — «порциями» по 600–1000 г
  testWidgets('холодильник: блок свёрнут, съеденным само ничего не отмечено', (tester) async {
    await keep(food: [for (var index = 1; index <= 12; index++) {...yogurt, 'name': 'Продукт $index', 'grams': null}, soup]);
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
    expect(find.byKey(const ValueKey('photo-picked-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('photo-free-1')), findsOneWidget);
  });

  testWidgets('на фото ничего — сказано, блоков нет', (tester) async {
    replies.add({'food': <Object?>[], 'records': <Object?>[]});
    await open(tester);
    await readFromMenu(tester);
    expect(find.text('Ни еды, ни чисел на фото не видно'), findsOneWidget);
    expect(find.byKey(const ValueKey('food-block')), findsNothing);
  });

  testWidgets('320 точек и крупный шрифт: блоки и листы влезают', (tester) async {
    await keep(
      food: [yogurt, soup, {...yogurt, 'name': 'Соус чесночный с травами и очень длинным названием', 'grams': null}],
      records: [record('own', 1234567.89, name: 'Счётчик горячей воды', unit: 'м³', day: '2026-10-12'), record('money', 123456.5, name: 'Очень длинное название магазина у дома', group: 'transport')],
    );
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 2200));
    expect(tester.takeException(), isNull);
    for (final (button, done) in [('photo-save', 'photo-write'), ('food-ate', 'food-save')]) {
      await tester.ensureVisible(find.byKey(ValueKey(button)));
      await settle(tester);
      await tester.tap(find.byKey(ValueKey(button)));
      await settle(tester);
      expect(find.byKey(ValueKey(done)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(160, 5));
      await settle(tester);
    }
  });

  test('«не читали» и «пусто» — разное', () async {
    expect(await PhotoService.watch(world.db, 'photo').first, isNull);
    await keep();
    expect((await PhotoService.watch(world.db, 'photo').first)!.isEmpty, isTrue);
    expect(const Food(name: 'x', kcal: 1, protein: 0, fat: 0, carbs: 0).label, isFalse);
  });
}
