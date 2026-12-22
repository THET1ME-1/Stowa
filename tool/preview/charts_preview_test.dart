// Кадры графиков с настоящими шрифтами: вес, траты кольцом и столбцами, тренировки — на
// странице заметки, и все четыре карточками в ленте. 320, 360 и 412 точек, тёмная и светлая.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/charts_preview_test.dart
// Картинки — build/previews/charts/. Данные примерные, как в макете design/charts/.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';

import '../../test/helpers/test_app.dart';

Future<void> _loadFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/previews/charts').createSync(recursive: true);
    File(p.join('build/previews/charts', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Примерные записи: 14 месяцев веса, восемь месяцев трат, четыре месяца тренировок.
Future<void> fillCharts(AppDatabase db, DateTime now) async {
  final random = Random(7);
  var id = 0;
  final rows = <ItemsCompanion>[];
  void note(String text, DateTime at, {String? folder}) => rows.add(
    ItemsCompanion.insert(id: 'r${id++}', kind: ItemKind.note, title: text, body: Value(text), folderId: Value(folder), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at),
  );
  for (var back = 420; back >= 2; back -= 3) {
    final share = (420 - back) / 420;
    final value = (back > 380 ? 95.4 + share * 18 : 97.1 - (share - .095) * 13.8) + (random.nextDouble() - .5) * .9;
    note('вес ${value.toStringAsFixed(1).replaceAll('.', ',')}', now.subtract(Duration(days: back)), folder: 'health');
  }
  const spend = ['продукты 240 лей', 'кофе 45 лей', 'аренда 600 лей', 'такси 70 лей', 'подарок 150 лей', 'продукты 310 лей', 'обед 90 лей', 'продукты 180 лей'];
  for (var back = 230; back >= 0; back -= 2) {
    note(spend[random.nextInt(spend.length)], now.subtract(Duration(days: back, hours: 1)), folder: 'money');
  }
  const sport = ['бег 40', 'тренировка 60', 'пробежал 5 км', 'йога 30', 'тренировка 1 ч 30 мин'];
  for (var back = 110; back >= 0; back--) {
    if (random.nextInt(10) < 3) note(sport[random.nextInt(sport.length)], now.subtract(Duration(days: back, hours: 2)), folder: 'sport');
  }
  await db.batch((batch) => batch.insertAll(db.items, rows));
  for (final (at, (name, folder, spec)) in <(String, String, ChartSpec)>[
    ('Вес', 'health', const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg', goal: 80, lang: 'ru')),
    ('Траты', 'money', const ChartSpec(kind: ChartKind.ring, of: 'money', lang: 'ru')),
    ('Траты по месяцам', 'money', const ChartSpec(kind: ChartKind.bars, of: 'money', lang: 'ru')),
    ('Тренировки', 'sport', const ChartSpec(kind: ChartKind.days, of: 'workout', lang: 'ru')),
  ].indexed) {
    final when = now.add(Duration(minutes: at + 1));
    await db.into(db.items).insert(ItemsCompanion.insert(id: 'chart$at', kind: ItemKind.note, title: name, body: Value(chartBlock(spec)), folderId: Value(folder), sortState: const Value(SortState.sorted), createdAt: when, updatedAt: when));
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final width in [320.0, 412.0]) {
    testWidgets('связь под графиком $width', (tester) async {
      final world = TestWorld(now: DateTime(2026, 11, 22, 10));
      addTearDown(world.dispose);
      final random = Random(3);
      for (var day = 0; day < 60; day++) {
        final sleep = 5 + random.nextInt(7) / 2;
        final at = world.now.subtract(Duration(days: day + 1));
        final text = 'спал $sleep ч\nУжин ${1900 + (sleep < 6.5 ? 420 : 0) + random.nextInt(260)} ккал';
        await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'd$day', kind: ItemKind.note, title: 'День $day', body: Value(text), createdAt: at, updatedAt: at));
      }
      await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'c', kind: ItemKind.note, title: 'Калории', body: Value(chartBlock(const ChartSpec(kind: ChartKind.line, of: 'calories', lang: 'ru'))), createdAt: world.now, updatedAt: world.now));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 940);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Калории').first);
      await tester.pumpAndSettle();
      await _shot(tester, '${width.round()}-insight');
      expect(find.byKey(const ValueKey('chart-insight')), findsOneWidget);
    });
  }

  for (final width in [320.0, 360.0, 412.0]) {
    for (final light in [false, if (width == 412) true]) {
      testWidgets('графики $width ${light ? 'светлая' : 'тёмная'}', (tester) async {
        final world = TestWorld(now: DateTime(2026, 11, 22, 10))..appearance = Appearance(choice: light ? ThemeChoice.light : ThemeChoice.dark);
        addTearDown(world.dispose);
        for (final (id, name, icon, color) in [('health', 'Здоровье', 'monitor_weight', 'mint'), ('money', 'Деньги', 'payments', 'amber'), ('sport', 'Спорт', 'fitness_center', 'orchid')]) {
          await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: icon, shape: 'pill', color: Value(color)));
        }
        await fillCharts(world.db, world.now);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 940);
        addTearDown(tester.view.reset);
        final name = '${width.round()}${light ? '-light' : ''}';
        await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
        await tester.pumpAndSettle();
        await _shot(tester, '$name-feed');
        for (final (index, title) in ['Вес', 'Траты', 'Траты по месяцам', 'Тренировки'].indexed) {
          final card = find.text(title);
          await tester.ensureVisible(card.first);
          await tester.pumpAndSettle();
          await tester.tap(card.first);
          await tester.pumpAndSettle();
          await _shot(tester, '$name-note$index');
          tester.state<NavigatorState>(find.byType(Navigator).first).pop();
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
