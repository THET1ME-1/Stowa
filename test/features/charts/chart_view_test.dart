import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/charts/chart_view.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() async {
    world = TestWorld(now: DateTime(2026, 12, 22, 10));
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'health', name: 'Здоровье', icon: 'monitor_weight', shape: 'pill', color: const Value('mint')));
  });
  tearDown(() => world.dispose());

  Future<void> note(String id, String text, {String? title, int daysAgo = 0, String? folder}) async {
    final at = world.now.subtract(Duration(days: daysAgo));
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(
      id: id, kind: ItemKind.note, title: title ?? text, body: Value(text), folderId: Value(folder), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at));
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 1400);
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  Future<String> bodyOf(String title) async => (await (world.db.select(world.db.items)..where((t) => t.title.equals(title))).getSingle()).body;
  Finder figure(String text) => find.descendant(of: find.byKey(const ValueKey('chart-figure')), matching: find.text(text), matchRoot: true);
  // без ключа ИИ: просьбу понимает сама строка
  Future<void> ask(WidgetTester tester, String text) async {
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  testWidgets('«составь график веса» без ИИ заводит заметку с графиком в папке записей и открывает её', (tester) async {
    await note('a', 'вес 90', daysAgo: 60, folder: 'health');
    await note('b', 'вес 84,6', daysAgo: 1, folder: 'health');
    await open(tester);
    await ask(tester, 'составь график веса, цель 80');
    expect(find.text('Создать график: Вес'), findsOneWidget);
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemScreen), findsOneWidget);
    expect(figure('84,6'), findsOneWidget);
    expect(find.text('До цели 4,6\u00a0кг'), findsOneWidget);
    final saved = await (world.db.select(world.db.items)..where((t) => t.title.equals('Вес'))).getSingle();
    expect(saved.folderId, 'health');
    expect(chartsIn(saved.body).single.goal, 80);
    expect(await world.db.select(world.db.aiJobs).get(), isEmpty);
  });

  // пункт 5 «умных чисел»: связь — только на самом графике и только когда она заметна
  testWidgets('под графиком — с чем он связан; дней мало — строки нет', (tester) async {
    Future<void> days(int count) async {
      for (var day = 0; day < count; day++) {
        final short = day % 3 == 0;
        await note('d$day', 'спал ${short ? '5' : '8'} часов\nУжин ${(short ? 2500 : 2000) + day * 7 % 60} ккал', title: 'День $day', daysAgo: day + 1);
      }
    }

    await days(15);
    await note('c', chartBlock(const ChartSpec(kind: ChartKind.line, of: 'calories')), title: 'Мои калории');
    await open(tester);
    await tester.tap(find.text('Мои калории').first);
    await tester.pumpAndSettle();
    expect(find.byType(ChartView), findsOneWidget);
    expect(find.byKey(const ValueKey('chart-insight')), findsNothing);
    for (var day = 15; day < 45; day++) {
      final short = day % 3 == 0;
      await note('d$day', 'спал ${short ? '5' : '8'} часов\nУжин ${(short ? 2500 : 2000) + day * 7 % 60} ккал', title: 'День $day', daysAgo: day + 1);
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Когда сон меньше 8'), findsOneWidget);
    expect(find.textContaining('калории в среднем больше на'), findsOneWidget);
  });

  testWidgets('второй такой же график не заводится — открывается готовый', (tester) async {
    await note('a', 'вес 84,6');
    await note('c', chartBlock(const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg')), title: 'Мой вес');
    await open(tester);
    await ask(tester, 'график веса до 78 кг');
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemScreen), findsOneWidget);
    expect(await world.db.select(world.db.items).get(), hasLength(2));
    expect(chartsIn(await bodyOf('Мой вес')).single.goal, 78);
  });

  testWidgets('новая запись меняет открытый график сама', (tester) async {
    await note('a', 'вес 90', daysAgo: 30);
    await note('c', chartBlock(const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg', goal: 80)), title: 'Вес');
    await open(tester);
    await tester.tap(find.text('Вес').first);
    await tester.pumpAndSettle();
    expect(figure('90'), findsOneWidget);
    await note('b', 'вес 84,1');
    await tester.pumpAndSettle();
    expect(figure('84,1'), findsOneWidget);
    await note('g', 'цель 78');
    await tester.pumpAndSettle();
    expect(find.text('До цели 6,1\u00a0кг'), findsOneWidget);
  });

  testWidgets('палец по линии выбирает точку, а не листает заметки; касание подсказки открывает запись', (tester) async {
    await note('a', 'вес 90', daysAgo: 30);
    await note('b', 'вес 84,1', daysAgo: 1);
    await note('c', chartBlock(const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg')), title: 'Вес');
    await open(tester);
    await tester.tap(find.text('Вес').first);
    await tester.pumpAndSettle();
    final chart = find.byKey(const ValueKey('chart-line-weight'));
    final box = tester.getRect(chart);
    // рисунок начинается под числом: ведём по нему от правого края к левому
    await tester.dragFrom(Offset(box.right - 40, box.top + 180), const Offset(-280, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chart-line-weight')), findsOneWidget);
    // у левого края стоит первая запись: касание её подсказки открывает заметку с ней
    await tester.tapAt(Offset(box.left + 30, box.top + 130 + 55));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('кольцо: касание части показывает её сумму и записи, повторное снимает', (tester) async {
    await note('a', 'такси 120');
    await note('b', 'продукты 300 лей');
    await note('c', chartBlock(const ChartSpec(kind: ChartKind.ring, of: 'money')), title: 'Траты');
    await open(tester);
    await tester.tap(find.text('Траты').first);
    await tester.pumpAndSettle();
    expect(find.text('71%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chart-part-transport')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Такси'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chart-part-transport')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Такси'), findsNothing);
  });

  testWidgets('вид меняется на графике и ложится в заметку, слова вокруг целы', (tester) async {
    await note('a', 'такси 120');
    await note('c', 'До\n\n${chartBlock(const ChartSpec(kind: ChartKind.ring, of: 'money'))}\n\nПосле', title: 'Траты');
    await open(tester);
    await tester.tap(find.text('Траты').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chart-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Столбцы по месяцам'));
    await tester.pumpAndSettle();
    final body = await bodyOf('Траты');
    expect(chartsIn(body).single.kind, ChartKind.bars);
    expect(body, allOf(startsWith('До'), endsWith('После')));
    expect(find.byKey(const ValueKey('chart-bars-money')), findsOneWidget);
  });

  // хозяин 23.12.2026: «неоткуда брать данные» — числа лежат в самой заметке
  testWidgets('«График из чисел» в меню заметки строит кольцо по её строкам и живёт с ними', (tester) async {
    await note('b', '- Аренда: 300\n- Еда: 100', title: 'Бюджет');
    await open(tester);
    await tester.tap(find.text('Бюджет').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ещё').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('График из чисел'));
    await tester.tap(find.text('График из чисел'));
    await tester.pumpAndSettle();
    expect(find.byType(ChartView), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    final body = await bodyOf('Бюджет');
    expect(body, endsWith('- Аренда: 300\n- Еда: 100'));
    await (world.db.update(world.db.items)..where((t) => t.id.equals('b'))).write(ItemsCompanion(body: Value(body.replaceFirst('Еда: 100', 'Еда: 300'))));
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsNWidgets(2));
  });

  testWidgets('записей нет — подсказка, что написать, и ничего не падает ни в одном виде', (tester) async {
    for (final kind in ChartKind.values) {
      await note(kind.name, chartBlock(ChartSpec(kind: kind, of: kind == ChartKind.ring ? 'money' : 'workout')), title: 'График ${kind.name}');
    }
    await open(tester);
    expect(find.byType(ChartMini), findsWidgets);
    for (final kind in ChartKind.values) {
      await tester.ensureVisible(find.text('График ${kind.name}').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('График ${kind.name}').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Напиши в строке'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Назад').last);
      await tester.pumpAndSettle();
    }
  });

  // «отдал Феде половину за пиццу, вышло 140»: читает модель, и только когда ИИ работает
  testWidgets('новая заметка зовёт чтение чисел моделью, без ИИ — нет', (tester) async {
    Future<void> settle(Duration step) async {
      for (var index = 0; index < 10; index++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(step);
      }
    }

    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await note('a', 'вес 90');
    await tester.pumpWidget(world.app());
    await settle(const Duration(seconds: 1));
    expect(world.measuresAsked, 0);

    await tester.pumpWidget(const SizedBox());
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-or-test');
    await settings.saveConsent('openrouter.ai');
    world.settings = settings;
    await tester.pumpWidget(world.app());
    await settle(const Duration(milliseconds: 300));
    await note('b', 'отдал Феде половину за пиццу, вышло 140');
    final before = world.measuresAsked;
    await settle(const Duration(milliseconds: 300));
    expect(world.measuresAsked, before, reason: 'человек ещё может дописывать');
    await settle(const Duration(seconds: 1));
    expect(world.measuresAsked, before + 1);
  });

  testWidgets('Enter на «Создать график» делает написанное на кнопке', (tester) async {
    await note('a', 'вес 90');
    await open(tester);
    await ask(tester, 'график веса');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(ItemScreen), findsOneWidget);
  });
}
