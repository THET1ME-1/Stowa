import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path/path.dart' as p;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show PdfPageView;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/features/item/pdf_panel.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/services/vault/vault_layout.dart' show writeAttachmentSetting;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/json_canvas.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/canvas/canvas_file_screen.dart';
import 'package:stowa/features/canvas/canvas_kit.dart' show CanvasLinksPainter;
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> canvas(CanvasDoc doc) => world.db.into(world.db.items).insert(
    ItemsCompanion.insert(id: 'c', kind: ItemKind.canvas, title: 'План ремонта', document: Value(doc.encode()), body: Value(doc.plainText()), createdAt: world.now, updatedAt: world.now),
  );
  Future<CanvasDoc> stored() async => CanvasDoc.parse((await (world.db.select(world.db.items)..where((t) => t.id.equals('c'))).getSingle()).document!);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'c')));
    await tester.pumpAndSettle();
  }

  // у карточки есть двойное касание: одиночное срабатывает после его срока
  Future<void> tapNode(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey('node-$id')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  // правка уходит в файл через 0,6 с после последнего движения
  Future<void> saved(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  }

  testWidgets('карточка заметки со ссылкой на заголовок показывает только этот раздел', (tester) async {
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: 'n', kind: ItemKind.note, title: 'Ремонт', body: const Value('Вступление.\n\n## Покупки\n- молоко\n\n## Сроки\n- март'), createdAt: world.now, updatedAt: world.now),
    );
    await canvas(CanvasDoc.parse('{"nodes":[{"id":"f","type":"file","file":"Ремонт.md","subpath":"#Покупки","x":0,"y":0,"width":300,"height":200}],"edges":[]}'));
    await open(tester);
    expect(find.text('Ремонт › Покупки'), findsOneWidget);
    expect(find.textContaining('молоко', findRichText: true), findsOneWidget);
    expect(find.textContaining('Вступление', findRichText: true), findsNothing);
    expect(find.textContaining('март', findRichText: true), findsNothing);
  });

  testWidgets('заметка-холст открывается холстом: имя и число карточек в шапке', (tester) async {
    await canvas(CanvasDoc.empty().addText('купить плитку', x: 0, y: 0));
    await open(tester);
    expect(find.byType(CanvasFileScreen), findsOneWidget);
    expect(find.text('План ремонта'), findsOneWidget);
    // в шапке ещё и папка: «Холст · 1 карточка · Без папки»
    expect(find.textContaining('Холст · 1 карточка'), findsOneWidget);
    expect(find.text('купить плитку'), findsOneWidget);
  });

  testWidgets('«+» → «Текст»: карточка встаёт на холст и пишется в файл', (tester) async {
    await canvas(CanvasDoc.empty());
    await open(tester);
    expect(find.text('Пустой холст. Коснитесь дважды, чтобы добавить карточку.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('canvas-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Текст'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('canvas-text-field')), 'Позвонить электрику');
    await tester.tap(find.byKey(const ValueKey('canvas-text-done')));
    await tester.pumpAndSettle();
    expect(find.text('Позвонить электрику'), findsOneWidget);
    await saved(tester);
    final doc = await stored();
    expect(doc.nodes.single.text, 'Позвонить электрику');
    // текст карточки ищется
    expect(await world.db.searchIds('электрику'), ['c']);
  });

  testWidgets('выбрал карточку, «Связать», коснулся второй — стрелка в файле', (tester) async {
    final doc = CanvasDoc.empty().addText('Замер', x: -300, y: 0).addText('Заказ плитки', x: 100, y: 0);
    await canvas(doc);
    await open(tester);
    final [first, second] = doc.nodes;
    await tapNode(tester, first.id);
    await tester.tap(find.byKey(const ValueKey('node-connect')));
    await tester.pumpAndSettle();
    expect(find.text('Коснитесь карточки, к которой провести стрелку'), findsOneWidget);
    await tapNode(tester, second.id);
    await saved(tester);
    final edge = (await stored()).edges.single;
    expect((edge.fromNode, edge.toNode), (first.id, second.id));
  });

  testWidgets('удаление карточки убирает и её стрелки, «Отменить» возвращает всё', (tester) async {
    var doc = CanvasDoc.empty().addText('Замер', x: -300, y: 0).addText('Заказ', x: 100, y: 0);
    doc = doc.connect(doc.nodes.first.id, doc.nodes.last.id);
    await canvas(doc);
    await open(tester);
    await tapNode(tester, doc.nodes.first.id);
    await tester.tap(find.byKey(const ValueKey('node-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Замер'), findsNothing);
    await tester.tap(find.text('Отменить'));
    await saved(tester);
    final back = await stored();
    expect(back.nodes, hasLength(2));
    expect(back.edges, hasLength(1));
  });

  testWidgets('правка файла снаружи видна на открытом холсте', (tester) async {
    final doc = CanvasDoc.empty().addText('Было', x: 0, y: 0);
    await canvas(doc);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    final item = await (world.db.select(world.db.items)..where((t) => t.id.equals('c'))).getSingle();
    await tester.pumpWidget(world.wrap(CanvasFileScreen(item: item)));
    await tester.pumpAndSettle();
    expect(find.text('Было'), findsOneWidget);
    // экран заметки отдаёт холсту новую версию, когда файл правили в Obsidian
    final next = doc.updateNode(doc.nodes.single.id, {'text': 'Стало'});
    await tester.pumpWidget(world.wrap(CanvasFileScreen(item: item.copyWith(document: Value(next.encode())))));
    await tester.pumpAndSettle();
    expect(find.text('Стало'), findsOneWidget);
  });

  testWidgets('битый файл: пометка, кнопки добавить нет, файл не переписывается', (tester) async {
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: 'c', kind: ItemKind.canvas, title: 'Сломанный', document: const Value('{"nodes": ['), createdAt: world.now, updatedAt: world.now),
    );
    await open(tester);
    expect(find.text('Файл холста повреждён, Stowa его не меняет. Откройте его в Obsidian.'), findsOneWidget);
    expect(find.byKey(const ValueKey('canvas-add')), findsNothing);
  });

  // ——— мышь и клавиатура: то же управление, что у холста папки ———

  Future<void> openWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'c')));
    await tester.pumpAndSettle();
  }

  int percent(WidgetTester tester) {
    final label = tester.widgetList<Text>(find.byType(Text)).map((text) => text.data ?? '').firstWhere((data) => RegExp(r'^\d+%$').hasMatch(data));
    return int.parse(label.substring(0, label.length - 1));
  }

  Future<void> click(WidgetTester tester, Offset at) async {
    await tester.tapAt(at, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  Rect nodeRect(WidgetTester tester, String id) => tester.getRect(find.byKey(ValueKey('node-$id')));

  // точка мира холста (координаты файла) на экране — по настоящему прямоугольнику узла
  Offset onScreen(WidgetTester tester, CanvasNode node, Offset world) {
    final rect = nodeRect(tester, node.id);
    final scale = rect.width / node.width;
    return rect.topLeft + (world - Offset(node.x.toDouble(), node.y.toDouble())) * scale;
  }

  Future<void> drag(WidgetTester tester, Offset from, Offset to) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: from);
    await mouse.moveTo(from);
    await tester.pumpAndSettle();
    await mouse.down(from);
    for (var step = 1; step <= 10; step++) {
      await mouse.moveTo(Offset.lerp(from, to, step / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await tester.pumpAndSettle();
    await mouse.removePointer();
  }

  testWidgets('мышь: колесо листает, Ctrl+колесо масштабирует мягко', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0).addText('Заказ', x: 900, y: 600));
    await openWide(tester);
    final start = percent(tester);
    final card = CanvasDoc.parse((await stored()).encode()).nodes.first;
    final before = nodeRect(tester, card.id).topLeft;
    tester.binding.handlePointerEvent(PointerScrollEvent(position: const Offset(700, 450), scrollDelta: const Offset(0, 100), kind: PointerDeviceKind.mouse));
    await tester.pumpAndSettle();
    expect(percent(tester), start);
    expect(nodeRect(tester, card.id).top, closeTo(before.dy - 100, 1));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    tester.binding.handlePointerEvent(PointerScrollEvent(position: const Offset(700, 450), scrollDelta: const Offset(0, -100), kind: PointerDeviceKind.mouse));
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(percent(tester), greaterThan(start));
    expect(percent(tester), lessThanOrEqualTo((start * 1.19).ceil()));
  });

  testWidgets('мышь: щелчок и Shift+щелчок выбирают две, Delete убирает обе одним «Отменить», заметка за карточкой цела', (tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'n', kind: ItemKind.note, title: 'Ремонт', body: const Value('план'), createdAt: world.now, updatedAt: world.now));
    final doc = CanvasDoc.empty().addText('Замер', x: -300, y: 0).addFile('Ремонт.md', x: 100, y: 0);
    await canvas(doc);
    await openWide(tester);
    await click(tester, nodeRect(tester, doc.nodes.first.id).center);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await click(tester, nodeRect(tester, doc.nodes.last.id).center);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await saved(tester);
    expect((await stored()).nodes, isEmpty);
    final note = await (world.db.select(world.db.items)..where((t) => t.id.equals('n'))).getSingle();
    expect(note.deletedAt, isNull);
    await tester.tap(find.text('Отменить'));
    await saved(tester);
    expect((await stored()).nodes, hasLength(2));
  });

  testWidgets('мышь: стрелка клавиатуры двигает выбранную на 10, с Shift — на 50', (tester) async {
    final doc = CanvasDoc.empty().addText('Замер', x: 0, y: 0);
    await canvas(doc);
    await openWide(tester);
    await click(tester, nodeRect(tester, doc.nodes.single.id).center);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await saved(tester);
    final node = (await stored()).nodes.single;
    expect((node.x, node.y), (10, 50));
  });

  testWidgets('мышь: Shift+тянуть по пустому месту — рамка выбирает, тянуть выбранную — едут обе', (tester) async {
    final doc = CanvasDoc.empty().addText('Замер', x: 0, y: 0).addText('Заказ', x: 400, y: 0).addText('Далеко', x: 0, y: 900);
    await canvas(doc);
    await openWide(tester);
    final [first, second, far] = doc.nodes;
    final a = nodeRect(tester, first.id), b = nodeRect(tester, second.id);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await drag(tester, a.topLeft - const Offset(20, 20), b.bottomRight + const Offset(20, 20));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await drag(tester, a.center, a.center + const Offset(0, 60));
    await saved(tester);
    final moved = await stored();
    expect(moved.node(first.id)!.y, greaterThan(0));
    expect(moved.node(second.id)!.y, moved.node(first.id)!.y);
    expect(moved.node(far.id)!.y, 900);
  });

  testWidgets('мышь: провод из точки-выхода на другую карточку — стрелка в файле от этой стороны', (tester) async {
    final doc = CanvasDoc.empty().addText('Замер', x: 0, y: 0).addText('Заказ', x: 500, y: 300);
    await canvas(doc);
    await openWide(tester);
    final [first, second] = doc.nodes;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: nodeRect(tester, first.id).center);
    await mouse.moveTo(nodeRect(tester, first.id).center);
    await tester.pumpAndSettle();
    final socket = tester.getCenter(find.byKey(ValueKey('socket-${first.id}-bottom')));
    await mouse.down(socket);
    final target = nodeRect(tester, second.id).center;
    for (var step = 1; step <= 10; step++) {
      await mouse.moveTo(Offset.lerp(socket, target, step / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await saved(tester);
    final edge = (await stored()).edges.single;
    expect((edge.fromNode, edge.toNode, edge.fromSide), (first.id, second.id, CanvasSide.bottom));
    // карточка, из которой тянули, осталась на месте
    expect((await stored()).node(first.id)!.x, 0);
  });

  testWidgets('мышь: двойной щелчок по пустому месту — заметка, она ложится карточкой-файлом', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    final empty = nodeRect(tester, (await stored()).nodes.single.id).bottomRight + const Offset(200, 150);
    await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('canvas-note-field')), 'Купить затирку');
    await tester.tap(find.byKey(const ValueKey('canvas-note-done')));
    await tester.pump(const Duration(seconds: 4));
    await saved(tester);
    final note = (await world.db.select(world.db.items).get()).firstWhere((item) => item.kind == ItemKind.note);
    expect(note.body, 'Купить затирку');
    final file = (await stored()).nodes.where((node) => node.type == CanvasNodeType.file).single;
    expect(file.file, endsWith('.md'));
    expect(find.text('Купить затирку'), findsWidgets);
  });

  testWidgets('в записке и тексте карточки Enter продолжает список, как в заметке', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    final empty = nodeRect(tester, (await stored()).nodes.single.id).bottomRight + const Offset(200, 150);
    await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    final note = find.byKey(const ValueKey('canvas-note-field'));
    await tester.enterText(note, '- затирка');
    await tester.enterText(note, '- затирка\n');
    expect(tester.widget<TextField>(note).controller!.text, '- затирка\n- ');
    await tester.tap(find.byKey(const ValueKey('canvas-note-done')));
    await tester.pump(const Duration(seconds: 4));
    await saved(tester);

    await tester.tap(find.byKey(const ValueKey('canvas-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Текст'));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('canvas-text-field'));
    await tester.enterText(card, '1. плитка');
    await tester.enterText(card, '1. плитка\n');
    expect(tester.widget<TextField>(card).controller!.text, '1. плитка\n2. ');
  });

  testWidgets('мышь: щелчок по стрелке выбирает её, Delete убирает', (tester) async {
    var doc = CanvasDoc.empty().addText('Замер', x: 0, y: 0).addText('Заказ', x: 600, y: 0);
    doc = doc.connect(doc.nodes.first.id, doc.nodes.last.id);
    await canvas(doc);
    await openWide(tester);
    final painter = tester.widget<CustomPaint>(find.byKey(const ValueKey('canvas-links'))).painter! as CanvasLinksPainter;
    // мир рисовальщика сдвинут на середину холста (20000)
    final middle = painter.links.single.point(0.3) - const Offset(20000, 20000);
    await click(tester, onScreen(tester, doc.nodes.first, middle));
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await saved(tester);
    expect((await stored()).edges, isEmpty);
    expect((await stored()).nodes, hasLength(2));
  });

  testWidgets('строка холста: сохранённая заметка встаёт на холст карточкой-файлом', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await open(tester);
    final field = find.descendant(of: find.byType(LineDock), matching: find.byType(TextField));
    await tester.showKeyboard(field);
    await tester.enterText(field, 'Купить затирку для швов');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закинуть').last);
    await tester.pump(const Duration(seconds: 4));
    await saved(tester);
    final note = (await world.db.select(world.db.items).get()).firstWhere((item) => item.kind == ItemKind.note);
    expect(note.body, 'Купить затирку для швов');
    // заметку раскладывают по папкам как обычно: в холст она не заперта
    final file = (await stored()).nodes.where((node) => node.type == CanvasNodeType.file).single;
    expect(await world.db.searchIds('затирку'), contains(note.id));
    expect(file.file, endsWith('.md'));
  });

  testWidgets('широкий экран: холст во вкладке перед глазами — общая строка кладёт заметку на него', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    tester.view.physicalSize = const Size(1600, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    final line = find.byType(LineDock);
    expect(line, findsOneWidget);
    WorkspaceScope.maybeOf(tester.element(line))!.open(const WsTab.item('c'));
    await tester.pumpAndSettle();
    expect(find.byType(CanvasFileScreen), findsOneWidget);
    // своей строки у холста на широком экране нет: строка одна, общая
    expect(find.byType(LineDock), findsOneWidget);
    // в покое строка — капсула; щелчок раскрывает поле
    await tester.tap(find.descendant(of: line, matching: find.textContaining('Закинь')).first);
    await tester.pumpAndSettle();
    final field = find.descendant(of: line, matching: find.byType(TextField));
    await tester.showKeyboard(field);
    await tester.enterText(field, 'Позвонить плиточнику');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закинуть').last);
    await tester.pump(const Duration(seconds: 4));
    await saved(tester);
    expect((await stored()).nodes.where((node) => node.type == CanvasNodeType.file), hasLength(1));
  });

  testWidgets('широкий экран, мышь: при открытом холсте «Открыть» в общей строке открывает найденное', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'n', kind: ItemKind.note, title: 'Пересмешник', body: const Value('Пересмешник'), createdAt: world.now, updatedAt: world.now));
    tester.view.physicalSize = const Size(1600, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    final line = find.byType(LineDock);
    WorkspaceScope.maybeOf(tester.element(line))!.open(const WsTab.item('c'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: line, matching: find.textContaining('Закинь')).first, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: line, matching: find.byType(TextField)), 'Пересмешник');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    // в браузере между нажатием и отпусканием проходят кадры
    final press = await tester.startGesture(tester.getCenter(find.text('Открыть')), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await press.up();
    await tester.pumpAndSettle();
    expect(WorkspaceScope.maybeOf(tester.element(line))!.workspace.focusedPane.activeTab, const WsTab.item('n'));
    expect(await world.db.select(world.db.items).get(), hasLength(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  // файл из системы, брошенный мышью: так его отдаёт пакет перетаскивания
  Future<void> dropFile(WidgetTester tester, Offset at, String path) async {
    const codec = StandardMethodCodec();
    Future<void> send(String method, Object arguments) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage('desktop_drop', codec.encodeMethodCall(MethodCall(method, arguments)), (_) {});
    await send('entered', [at.dx, at.dy]);
    await tester.pump();
    await send('performOperation', [path]);
    // файл читается и пишется на настоящем диске в несколько шагов: настоящая пауза и кадр по очереди
    for (var step = 0; step < 20; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle();
  }

  // до 22.11 брошенный файл становился заметкой; хозяин: «мне не надо видеть всё, что я загрузил
  // в холст, а сам холст» — теперь как в Obsidian: файл — вложение холста, заметки нет
  testWidgets('файл, брошенный мышью на холст-файл, — вложение холста и карточка там, где отпустили', (tester) async {
    final folder = Directory.systemTemp.createTempSync('stowa_drop');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/смета.txt')..writeAsStringSync('затирка 2 кг');
    writeAttachmentSetting(world.files, 'Вложения');
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    await dropFile(tester, const Offset(900, 600), file.path);
    await saved(tester);
    expect((await world.db.select(world.db.items).get()).map((item) => item.kind), [ItemKind.canvas], reason: 'заметки из файла нет');
    final placed = (await stored()).nodes.where((node) => node.type == CanvasNodeType.file).single;
    expect(placed.file, 'Вложения/смета.txt');
    expect(File(p.join(world.files.path, 'Вложения', 'смета.txt')).readAsStringSync(), 'затирка 2 кг');
  });

  // в Chromium карточка вставленной картинки появлялась, на секунду пропадала и вставала снова:
  // база присылала холст без неё, пока свой холст ещё писался, и экран принимал это за правку снаружи
  testWidgets('вставленная картинка не пропадает с холста, пока заметка и холст сохраняются', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    // карточки холста (id узла — 16 знаков); «node-open», «node-color» — кнопки у выбранной
    final cards = find.byWidgetPredicate((widget) => widget.key is ValueKey<String> && RegExp(r'^node-[0-9a-f]{16}$').hasMatch((widget.key! as ValueKey<String>).value));
    expect(cards, findsOneWidget);
    world.pasted.add([
      XFile.fromData(base64.decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='), mimeType: 'image/png'),
    ]);
    var placed = false;
    for (var step = 0; step < 60; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
      final count = cards.evaluate().length;
      if (placed) expect(count, 2, reason: 'шаг $step: карточка пропала');
      placed = placed || count == 2;
    }
    expect(placed, isTrue);
  });

  // хозяин 22.11: «Почему шапка холста не такая как шапка заметки», «Как мне папку выбрать,
  // как название поменять? Холст — это не название, а тип заметки»
  Future<void> inFolder() async {
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'w', name: 'Работа', icon: 'work', shape: 'pill'));
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'h', name: 'Дом', icon: 'home', shape: 'pill', sortOrder: const Value(1)));
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await (world.db.update(world.db.items)..where((t) => t.id.equals('c'))).write(const ItemsCompanion(folderId: Value('w')));
  }

  Future<Item> canvasItem() => (world.db.select(world.db.items)..where((t) => t.id.equals('c'))).getSingle();

  testWidgets('монитор: шапка холста как у заметки — путь папки, название, переложить, переименовать, «⋮»', (tester) async {
    await inFolder();
    tester.view.physicalSize = const Size(1600, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!.open(const WsTab.item('c'));
    await tester.pumpAndSettle();
    final bar = find.byKey(const ValueKey('document-bar'));
    expect(find.descendant(of: bar, matching: find.text('Работа')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('План ремонта')), findsOneWidget);

    await tester.tap(find.descendant(of: bar, matching: find.byTooltip('Переложить в папку')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дом').last);
    await tester.pumpAndSettle();
    expect((await canvasItem()).folderId, 'h');

    // и название, и значок переименовывают: значок — последний
    expect(find.descendant(of: bar, matching: find.byTooltip('Переименовать')), findsNWidgets(2));
    await tester.tap(find.descendant(of: bar, matching: find.byTooltip('Переименовать')).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Мышки');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect((await canvasItem()).title, 'Мышки');

    await tester.tap(find.descendant(of: bar, matching: find.byTooltip('Ещё')));
    await tester.pumpAndSettle();
    for (final entry in ['Закрепить', 'Закрепить в уведомлениях', 'Изменить дату', 'Удалить']) {
      expect(find.text(entry), findsOneWidget, reason: entry);
    }
  });

  testWidgets('телефон: в шапке холста название, папка и «⋮»; «⋮» переименовывает и перекладывает', (tester) async {
    await inFolder();
    await open(tester);
    final bar = find.byKey(const ValueKey('document-bar'));
    expect(find.descendant(of: bar, matching: find.text('План ремонта')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.textContaining('Работа')), findsOneWidget);
    await tester.tap(find.descendant(of: bar, matching: find.byTooltip('Ещё')));
    await tester.pumpAndSettle();
    expect(find.text('Переименовать'), findsOneWidget);
    await tester.tap(find.text('Переложить в папку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дом').last);
    await tester.pumpAndSettle();
    expect((await canvasItem()).folderId, 'h');
  });

  // хозяин 22.11: «предосмотр и управление PDF, как в Obsidian» — на холсте PDF карточкой с
  // первой страницей, двойной щелчок открывает его на весь экран
  testWidgets('PDF на холсте — первая страница на карточке, двойной щелчок — просмотр на весь экран', (tester) async {
    await tester.runAsync(() async {
      final document = pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Slide 1')));
      final file = File(p.join(world.files.path, 'Вложения', 'Слайды.pdf'));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(await document.save());
    });
    await canvas(CanvasDoc.empty().addFile('Вложения/Слайды.pdf', x: 0, y: 0, width: 283, height: 400));
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'c')));
    for (var step = 0; step < 30; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.byType(PdfPageView), findsOneWidget);
    final id = (await stored()).nodes.single.id;
    await tester.tap(find.byKey(ValueKey('node-$id')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(ValueKey('node-$id')));
    for (var step = 0; step < 20; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PdfPanel), findsOneWidget);
    // pdfrx закрывает документ с задержкой: дать таймеру дойти ещё в тесте
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  // точки сетки холста-файла: шаг 24 от начала мира, а мир сдвинут на 20000
  bool onGrid(num value) => (value + 20000) % 24 == 0;

  Future<void> dragNode(WidgetTester tester, String id, Offset by) async {
    final mouse = await tester.startGesture(tester.getCenter(find.byKey(ValueKey('node-$id'))), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 50));
    for (var step = 0; step < 5; step++) {
      await mouse.moveBy(by / 5);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await saved(tester);
  }

  // хозяин 22.11: «Сделай на холсте функции привязки к сетке»
  testWidgets('привязка к сетке: отпущенная карточка стоит на точке сетки, с Alt — где отпустили, кнопкой выключается', (tester) async {
    SharedPreferences.setMockInitialValues({});
    world.settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    final id = (await stored()).nodes.single.id;

    await dragNode(tester, id, const Offset(53, 37));
    var node = (await stored()).node(id)!;
    expect(node.x, isNot(0));
    expect((onGrid(node.x), onGrid(node.y)), (true, true), reason: '${node.x}, ${node.y}');

    // Alt — свободно, мимо точек
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await dragNode(tester, id, const Offset(7, 5));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    node = (await stored()).node(id)!;
    expect((onGrid(node.x), onGrid(node.y)), (false, false), reason: '${node.x}, ${node.y}');

    // кнопка в столбике выключает привязку, и выбор помнится; на компьютере подсказка — и про Alt
    expect(find.byTooltip('Привязка к сетке. С Alt — свободно'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('canvas-snap')));
    await tester.pumpAndSettle();
    expect(world.settings!.canvasSnap, isFalse);
    final before = (await stored()).node(id)!;
    await dragNode(tester, id, const Offset(7, 5));
    node = (await stored()).node(id)!;
    expect(node.x, isNot(before.x));
    expect(onGrid(node.x), isFalse);
  });

  // хозяин 22.11: «пусть фото, документы вставляются в своём размере — вертикальное фото вставилось квадратом»
  testWidgets('вертикальная картинка встаёт на холст вертикальной карточкой, в своих пропорциях', (tester) async {
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    // PNG 54×117
    await world.paste(tester, [
      XFile.fromData(base64.decode('iVBORw0KGgoAAAANSUhEUgAAADYAAAB1AQAAAAAt8i+yAAAAEUlEQVR42mNgGAWjYBQMdgAAA6gAARikyiwAAAAASUVORK5CYII='), mimeType: 'image/png'),
    ]);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await saved(tester);
    final picture = (await stored()).nodes.where((node) => node.type == CanvasNodeType.file).single;
    expect(picture.height / picture.width, closeTo(117 / 54, 0.05));
    expect(picture.height, 160, reason: 'маленькая — длинная сторона 160');
  });

  // хозяин 22.11: «хочу вставить сразу в холст без инпута через Ctrl+V», потом «2 фото загрузил
  // в него… Мне не надо фото видеть всё, что я загрузил в холст, а сам холст» — картинка холста
  // ложится его вложением, как в Obsidian, а не заметкой на главной
  testWidgets('картинка из буфера (Ctrl+V) — вложение холста: файл в папке вложений, отдельной заметки нет', (tester) async {
    writeAttachmentSetting(world.files, 'Вложения');
    await canvas(CanvasDoc.empty().addText('Замер', x: 0, y: 0));
    await openWide(tester);
    await world.paste(tester, [
      XFile.fromData(
        base64.decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='),
        mimeType: 'image/png',
      ),
    ]);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await saved(tester);
    expect((await world.db.select(world.db.items).get()).map((item) => item.kind), [ItemKind.canvas], reason: 'заметки из картинки нет');
    final file = (await stored()).nodes.where((node) => node.type == CanvasNodeType.file).single;
    expect(file.file, matches(RegExp(r'^Вложения/IMG-\d{8}-\d{6}\.png$')));
    expect(File(p.join(world.files.path, file.file!)).existsSync(), isTrue);
  });
}
