// Кадры своего фото на фоне: главная, открытая заметка, папка и блок «Фон» в «Оформлении»,
// с настоящими шрифтами и настоящим фото.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/backdrop_preview_test.dart
// Картинки ложатся в build/previews/backdrop/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/core/theme/palette.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/backdrop.dart';
import 'package:stowa/services/backdrop_store.dart';
import 'package:stowa/services/note_backdrop.dart';
import 'package:stowa/features/settings/appearance_screen.dart';

import '../../test/helpers/test_app.dart';
import 'home_layout_preview_test.dart' show loadPreviewFonts, seedHomeLayout;

final _out = Directory('build/previews/backdrop');

Future<void> _shot(WidgetTester tester, String name) async {
  for (var round = 0; round < 30; round++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File(p.join(_out.path, '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadPreviewFonts);
  tearDown(() => Tokens.use(StowaPalette.graphiteDark));

  late TestWorld world;
  setUp(() => world = TestWorld(now: DateTime(2026, 12, 6, 15, 10)));
  tearDown(() => world.dispose());

  // море со скалами, свободное фото из макета
  void photo() {
    Directory(p.join(world.files.path, 'backdrop')).createSync(recursive: true);
    File('design/mockup/img/p16.webp').copySync(p.join(world.files.path, 'backdrop', 'photo-1.webp'));
  }

  Future<void> open(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: app));
    await tester.pumpAndSettle();
  }

  for (final (name, backdrop, light) in [
    ('главная-тёмная', const Backdrop(photo: 'photo-1.webp'), false),
    ('главная-размытие', const Backdrop(photo: 'photo-1.webp', blur: 50), false),
    ('главная-светлая', const Backdrop(photo: 'photo-1.webp', dim: 45), true),
  ]) {
    testWidgets(name, (tester) async {
      photo();
      if (light) {
        Tokens.use(StowaPalette.graphiteLight);
        world.appearance = const Appearance(choice: ThemeChoice.light);
      }
      world.backdrop = backdrop;
      // размытие считается видеокартой в настоящем времени: в поддельном времени теста оно
      // не дождётся конца, поэтому готовим его заранее
      await tester.runAsync(() => BackdropStore(world.files).shown(backdrop));
      await tester.runAsync(() => seedHomeLayout(world));
      await open(tester, world.app());
      await _shot(tester, '$name-1');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      await _shot(tester, '$name-2');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Купить к выходным').first);
      await tester.pumpAndSettle();
      await _shot(tester, '$name-заметка');
    });
  }

  // у главной море, у заметки «Купить к выходным» — свои цветы
  testWidgets('заметка со своим фоном', (tester) async {
    photo();
    world.backdrop = const Backdrop(photo: 'photo-1.webp');
    await tester.runAsync(() async {
      await seedHomeLayout(world);
      final notes = NoteBackdrops(vault: world.files, cache: BackdropStore(world.files));
      await notes.setPhoto('s1', File('design/mockup/img/p82.webp').readAsBytesSync());
      await notes.setLook('s1', dim: 45, blur: 0);
    });
    await open(tester, world.app());
    await tester.tap(find.text('Купить к выходным').first);
    await tester.pumpAndSettle();
    await _shot(tester, 'заметка-свой-фон');
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фон заметки'));
    await tester.pumpAndSettle();
    await _shot(tester, 'лист-фон-заметки');
  });

  testWidgets('широкое окно', (tester) async {
    photo();
    world.backdrop = const Backdrop(photo: 'photo-1.webp');
    await tester.runAsync(() => seedHomeLayout(world));
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
    await _shot(tester, 'широкое');
  });

  testWidgets('папка', (tester) async {
    photo();
    world.backdrop = const Backdrop(photo: 'photo-1.webp');
    await tester.runAsync(() => seedHomeLayout(world));
    await open(tester, world.app());
    await tester.tap(find.text('Работа').first);
    await tester.pumpAndSettle();
    await _shot(tester, 'папка');
  });

  testWidgets('настройки', (tester) async {
    photo();
    // кадры лежат в tool/, а не в test/: анализатор не узнаёт в них тест
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'backdrop_photo': 'photo-1.webp', 'backdrop_blur': 30});
    await tester.runAsync(() => BackdropStore(world.files).shown(const Backdrop(photo: 'photo-1.webp', blur: 30)));
    world.settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    tester.view.physicalSize = const Size(412, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.wrap(const AppearanceScreen())));
    await _shot(tester, 'настройки');
  });
}
