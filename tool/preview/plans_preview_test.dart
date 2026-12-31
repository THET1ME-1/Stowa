// Кадры «Планов», листа повтора и входов на главной с настоящими шрифтами.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/plans_preview_test.dart
// Картинки ложатся в build/previews/plans/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/plans/plans_screen.dart';

import '../../test/helpers/test_app.dart';

final _out = Directory('build/previews/plans');

Future<void> _loadFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File(p.join(_out.path, '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  for (final width in [320.0, 412.0, 1280.0]) {
    final size = width.toInt();
    Future<TestWorld> prepare(WidgetTester tester) async {
      final world = TestWorld();
      addTearDown(world.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      final now = world.now;
      DateTime day(int shift, int hour) => DateTime(now.year, now.month, now.day + shift, hour);
      await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'home', name: 'Дом', icon: 'home', shape: 'pill'));
      for (final (id, title, at, repeat, place) in <(String, String, DateTime?, String?, PlaceReminderKind?)>[
        ('late', 'Оплатить интернет', day(-2, 9), 'FREQ=MONTHLY;BYMONTHDAY=${day(-2, 9).day};BYHOUR=9;BYMINUTE=0', null),
        ('old', 'Забрать посылку', day(-40, 9), null, null),
        ('trash', 'Вынести мусор', day(1, 9), 'FREQ=WEEKLY;BYDAY=MO,TH;BYHOUR=9;BYMINUTE=0', null),
        ('cut', 'Стрижка у Андрея, взять карту и показать фотографию', day(1, 12), null, null),
        ('swim', 'Бассейн', day(3, 19), null, null),
        ('bread', 'Купить хлеб', null, null, PlaceReminderKind.shop),
      ]) {
        await world.db.into(world.db.items).insert(ItemsCompanion.insert(
              id: id,
              kind: ItemKind.note,
              title: title,
              body: Value(title),
              folderId: Value(id == 'trash' ? 'home' : null),
              sortState: const Value(SortState.sorted),
              reminderAt: Value(at),
              remindRepeat: Value(repeat),
              remindPlace: Value(place),
              createdAt: now.subtract(const Duration(hours: 2)),
              updatedAt: now.subtract(const Duration(hours: 2)),
            ));
      }
      return world;
    }

    Future<void> open(WidgetTester tester, Widget app) async {
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: app));
      await tester.pumpAndSettle();
    }

    if (width > 1000) {
      testWidgets('монитор', (tester) async {
        final world = await prepare(tester);
        await open(tester, world.app());
        await tester.tap(find.text('Планы').first);
        await tester.pumpAndSettle();
        await _shot(tester, '$size-монитор');
      });
      continue;
    }

    testWidgets('планы $size', (tester) async {
      final world = await prepare(tester);
      await open(tester, world.wrap(const PlansScreen()));
      await _shot(tester, '$size-планы');
      await tester.tap(find.byKey(const ValueKey('plan-move-trash')).first);
      await tester.pumpAndSettle();
      await _shot(tester, '$size-перенос');
    });

    testWidgets('повтор $size', (tester) async {
      final world = await prepare(tester);
      await open(tester, world.wrap(const ItemScreen(id: 'trash')));
      await _shot(tester, '$size-заметка');
      await tester.tap(find.byKey(const ValueKey('item-repeat')));
      await tester.pumpAndSettle();
      await _shot(tester, '$size-повтор');
    });

    for (final layout in [HomeLayout.stickers, HomeLayout.chat]) {
      testWidgets('главная ${layout.name} $size', (tester) async {
        final world = await prepare(tester);
        world.homeLayout = layout;
        await open(tester, world.app());
        await _shot(tester, '$size-главная-${layout.name}');
        await tester.showKeyboard(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'каждый понедельник в 8 зарядка');
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        await _shot(tester, '$size-строка-${layout.name}');
      });
    }
  }
}
