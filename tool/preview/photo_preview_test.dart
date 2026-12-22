// Кадры прочитанного с фото: «Числа на фото» и «Калории на фото» с их листами. 412, 320 и светлая тема.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/photo_preview_test.dart
// Картинки — build/previews/photo/. Данные придуманные.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/core/theme/palette.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/food.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/photo_reading.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/services/photo_service.dart';

import '../../test/helpers/test_app.dart';

const _food = PhotoReading(
  food: [
    Food(name: 'Йогурт греческий натуральный', kcal: 118, protein: 5.2, fat: 9, carbs: 4.1, grams: 350),
    Food(name: 'Молоко цельное', kcal: 62, protein: 3, fat: 3.5, carbs: 4.7, grams: 1000),
    Food(name: 'Морковь', kcal: 41, protein: .9, fat: .2, carbs: 9.6),
    Food(name: 'Сыр', kcal: 350, protein: 25, fat: 27, carbs: 1),
    Food(name: 'Апельсины', kcal: 47, protein: .9, fat: .1, carbs: 11.8),
    Food(name: 'Лимон', kcal: 29, protein: 1.1, fat: .3, carbs: 9.3),
    Food(name: 'Макароны с сыром', kcal: 164, protein: 6.4, fat: 6.1, carbs: 21, grams: 250, served: true),
  ],
);

final _numbers = PhotoReading(
  records: [
    const PhotoRecord(of: 'money', name: 'Linella', value: 1240.5, unit: 'MDL', group: 'food'),
    const PhotoRecord(of: 'money', name: 'Linella', value: 320, unit: 'MDL', group: 'clothes'),
    PhotoRecord(of: PhotoRecord.own, name: 'Общий холестерин', value: 5.2, unit: 'mmol/l', day: DateTime(2026, 10, 12)),
    PhotoRecord(of: PhotoRecord.own, name: 'Гемоглобин', value: 140, unit: 'g/l', day: DateTime(2026, 10, 12)),
    const PhotoRecord(of: PhotoRecord.own, name: 'Счётчик горячей воды', value: 1234.56, unit: 'm3'),
    const PhotoRecord(of: 'pressure', value: 124, low: 82),
    const PhotoRecord(of: 'pulse', value: 68),
  ],
);

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 14; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/previews/photo').createSync(recursive: true);
      File(p.join('build/previews/photo', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  for (final (what, reading, button) in [('food', _food, 'food-ate'), ('numbers', _numbers, 'photo-save')]) {
    for (final (name, size, scale, theme) in [
      ('412', const Size(412, 1250), 1.0, ThemeChoice.dark),
      ('320', const Size(320, 1250), 1.3, ThemeChoice.dark),
      ('light', const Size(412, 1250), 1.0, ThemeChoice.light),
    ]) {
      testWidgets('$what $name', (tester) async {
        final palette = paletteFor(Appearance(choice: theme), theme == ThemeChoice.light ? Brightness.light : Brightness.dark);
        Tokens.use(palette);
        addTearDown(() => Tokens.use(StowaPalette.graphiteDark));
        final world = TestWorld()..appearance = Appearance(choice: theme);
        addTearDown(world.dispose);
        // ignore: invalid_use_of_visible_for_testing_member
        SharedPreferences.setMockInitialValues({});
        final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
        await settings.saveKey('sk-or-test');
        await settings.saveConsent('openrouter.ai');
        world.settings = settings;
        final photo = img.fill(img.Image(width: 800, height: 420), color: img.ColorRgb8(196, 160, 96));
        File(p.join(world.files.path, 'photo.jpg')).writeAsBytesSync(img.encodeJpg(photo));
        final title = what == 'food' ? 'Продукты в холодильнике' : 'Чек и анализы';
        await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'n', kind: ItemKind.image, title: title, body: const Value(''), createdAt: world.now, updatedAt: world.now, sortedBy: const Value(SortedBy.user)));
        await world.db.into(world.db.attachments).insert(AttachmentsCompanion.insert(id: 'p', itemId: 'n', path: 'photo.jpg', mime: 'image/jpeg', size: 10, width: const Value(800), height: const Value(420)));
        await PhotoService.keep(world.db, 'n', reading);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(() => tester.pumpWidget(const SizedBox()));
        await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.wrap(const ItemScreen(id: 'n'))));
        await settle(tester);
        await shot(tester, '$what-block-$name');
        await tester.ensureVisible(find.byKey(ValueKey(button)));
        await settle(tester);
        await tester.tap(find.byKey(ValueKey(button)));
        await settle(tester);
        await shot(tester, '$what-sheet-$name');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
