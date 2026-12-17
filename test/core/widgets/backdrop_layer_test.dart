import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/widgets/backdrop.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/backdrop.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/item/note_swipe.dart';
import 'package:stowa/services/backdrop_store.dart';
import 'package:stowa/services/note_backdrop.dart';

import '../../helpers/test_app.dart';

/// Хозяин 17.12.2026: «сделать выбор кастомного фото на фон приложения и заметок».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  // настоящее фото в папке фона: 300×600, сверху красное, снизу синее
  Future<String> photo(WidgetTester tester) async {
    final bytes = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(const Rect.fromLTWH(0, 0, 300, 300), Paint()..color = const Color(0xFFE53935));
      canvas.drawRect(const Rect.fromLTWH(0, 300, 300, 300), Paint()..color = const Color(0xFF1E88E5));
      final image = await recorder.endRecording().toImage(300, 600);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    Directory('${world.files.path}/backdrop').createSync();
    File('${world.files.path}/backdrop/photo-1.png').writeAsBytesSync(bytes!);
    return 'photo-1.png';
  }

  // файл читается и декодируется в настоящем времени
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 60; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
    }
  }

  // слой фона заметки стоит внутри её экрана
  ui.Image? shownUnder(WidgetTester tester, Finder screen) =>
      tester.widget<BackdropScope>(find.descendant(of: screen, matching: find.byType(BackdropScope)).first).image;

  Future<void> note(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final at = world.now;
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Заметка a', body: const Value('текст'), createdAt: at, updatedAt: at));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(NoteSwiper(id: 'a', builder: (shown, first) => ItemScreen(id: shown, forReading: !first))));
    await settle(tester);
  }

  testWidgets('без своего фото экраны рисуют свой фон, как раньше', (tester) async {
    await note(tester);
    expect(shownUnder(tester, find.byType(ItemScreen)), isNull);
    final page = tester.widget<Scaffold>(find.descendant(of: find.byType(ItemScreen), matching: find.byType(Scaffold)).first);
    expect(page.backgroundColor, isNull);
  });

  testWidgets('свой фон заметки лежит под ней, экран заметки над ним прозрачный', (tester) async {
    final name = await photo(tester);
    await tester.runAsync(() async {
      final bytes = File('${world.files.path}/backdrop/$name').readAsBytesSync();
      await NoteBackdrops(vault: world.files, cache: BackdropStore(world.files)).setPhoto('a', bytes);
    });
    await note(tester);
    expect(shownUnder(tester, find.byType(ItemScreen)), isNotNull);
    final page = tester.widget<Scaffold>(find.descendant(of: find.byType(ItemScreen), matching: find.byType(Scaffold)).first);
    expect(page.backgroundColor, Colors.transparent);
  });

  testWidgets('своё фото лежит под главной', (tester) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    world.backdrop = Backdrop(photo: await photo(tester), dim: 40);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    await settle(tester);
    final scope = tester.widget<BackdropScope>(find.byType(BackdropScope).first);
    expect(scope.image, isNotNull);
    expect(scope.dim, 0.4);
  });

  testWidgets('размытое фото тоже лежит под главной', (tester) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    world.backdrop = Backdrop(photo: await photo(tester), blur: 50);
    // размытие считается видеокартой в настоящем времени
    await tester.runAsync(() => BackdropStore(world.files).shown(world.backdrop));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    await settle(tester);
    expect(tester.widget<BackdropScope>(find.byType(BackdropScope).first).image, isNotNull);
  });

  testWidgets('край в цвет фона над фото тает в то же фото, а не тёмной полосой', (tester) async {
    world.backdrop = Backdrop(photo: await photo(tester), dim: 20);
    tester.view.physicalSize = const Size(300, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    final shot = GlobalKey();
    await tester.pumpWidget(
      world.wrap(
        RepaintBoundary(
          key: shot,
          child: const BackdropLayer(
            // полоса во всю ширину внизу, на синей половине фото
            child: Stack(children: [Positioned(left: 0, right: 0, bottom: 0, height: 100, child: BackdropFill())]),
          ),
        ),
      ),
    );
    await settle(tester);
    final pixels = await tester.runAsync(() async {
      final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      return (await image.toByteData())!;
    });
    int blueAt(int y) => pixels!.getUint8((y * 300 + 150) * 4 + 2);
    int redAt(int y) => pixels!.getUint8((y * 300 + 150) * 4);
    // полоса (y 550) того же цвета, что фото над ней (y 450): синяя, не графит
    expect(blueAt(550), greaterThan(150));
    expect((blueAt(550) - blueAt(450)).abs(), lessThan(4));
    // а сверху фото красное
    expect(redAt(100), greaterThan(150));
  });
}
