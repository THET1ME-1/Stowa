import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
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

/// Хозяин 17.12.2026: «В каждой заметке свой фон, а не тот, что на фоне приложения».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<Uint8List> png(WidgetTester tester, Color color) async => (await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 60, 120), Paint()..color = color);
    final image = await recorder.endRecording().toImage(60, 120);
    return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }))!;

  // файлы и картинки — в настоящем времени, под нагрузкой с запасом
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 40; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
    }
  }

  NoteBackdrops backdrops() => NoteBackdrops(vault: world.files, cache: BackdropStore(world.files));

  Future<void> open(WidgetTester tester, {List<String> notes = const ['a', 'b']}) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (index, id) in notes.indexed) {
      final at = world.now.subtract(Duration(minutes: 10 - index));
      await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: 'Заметка $id', body: Value('текст $id'), createdAt: at, updatedAt: at));
    }
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(NoteSwiper(id: notes.last, builder: (shown, first) => ItemScreen(id: shown, forReading: !first))));
    await settle(tester);
  }

  ui.Image? shown(WidgetTester tester) =>
      tester.widget<BackdropScope>(find.descendant(of: find.byType(ItemScreen), matching: find.byType(BackdropScope)).first).image;

  testWidgets('фон приложения под заметкой не лежит: у заметки без своего фона цвет темы', (tester) async {
    final app = await png(tester, const Color(0xFFE53935));
    await tester.runAsync(() async {
      Directory('${world.files.path}/backdrop').createSync();
      File('${world.files.path}/backdrop/photo-1.png').writeAsBytesSync(app);
    });
    world.backdrop = const Backdrop(photo: 'photo-1.png');
    await open(tester);
    expect(shown(tester), isNull);
  });

  testWidgets('⋮ → «Фон заметки» → фото: оно ложится под эту заметку', (tester) async {
    world.backdropPick = (bytes: await png(tester, const Color(0xFF43A047)), extension: 'png');
    await open(tester);
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фон заметки'));
    await tester.pumpAndSettle();
    expect(find.text('Без фото'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('note-backdrop-pick')));
    await settle(tester);
    expect(await tester.runAsync(() => backdrops().read('b')), isNotNull);
    expect(await tester.runAsync(() => backdrops().read('a')), isNull);
    expect(find.text('Своё фото'), findsOneWidget);
    // лист закрыли — под заметкой её фото
    Navigator.of(tester.element(find.text('Своё фото'))).pop();
    await settle(tester);
    expect(shown(tester), isNotNull);
  });

  testWidgets('у соседней заметки своего фона нет — перелистнул, и фото ушло вместе с той', (tester) async {
    await tester.runAsync(() async => backdrops().setPhoto('b', await _solid()));
    await open(tester);
    expect(shown(tester), isNotNull);
    await tester.dragFrom(const Offset(200, 520), const Offset(-260, 0));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.text('Заметка a'), findsWidgets);
    expect(shown(tester), isNull);
  });

  testWidgets('«Убрать» в листе стирает фон заметки', (tester) async {
    await tester.runAsync(() async => backdrops().setPhoto('b', await _solid()));
    await open(tester);
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фон заметки'));
    await settle(tester);
    // в тестовом шрифте буквы крупнее настоящих, и лист выходит выше экрана
    await tester.ensureVisible(find.byKey(const ValueKey('note-backdrop-remove')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('note-backdrop-remove')));
    await settle(tester);
    expect(await tester.runAsync(() => backdrops().read('b')), isNull);
    expect(find.text('Без фото'), findsOneWidget);
  });
}

Future<Uint8List> _solid() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 60, 120), Paint()..color = const Color(0xFF1E88E5));
  final image = await recorder.endRecording().toImage(60, 120);
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}
