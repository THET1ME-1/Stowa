import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/features/settings/appearance_screen.dart';

import '../../helpers/test_app.dart';

/// Хозяин 17.12.2026: «сделать выбор кастомного фото на фон приложения и заметок».
void main() {
  late TestWorld world;
  late SettingsRepository settings;

  setUp(() async {
    world = TestWorld();
    SharedPreferences.setMockInitialValues({});
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    world.settings = settings;
  });
  tearDown(() => world.dispose());

  Future<Uint8List> png(WidgetTester tester) async => (await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 60, 120), Paint()..color = const Color(0xFF43A047));
    final image = await recorder.endRecording().toImage(60, 120);
    return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }))!;

  // выбор фото читает файл и декодирует его в настоящем времени; под общей нагрузкой это
  // дольше, поэтому ждём с запасом
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 40; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const AppearanceScreen()));
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await settle(tester);
  }

  testWidgets('выбрал фото — оно легло в папку приложения, появились затемнение и размытие', (tester) async {
    world.backdropPick = (bytes: await png(tester), extension: 'png');
    await open(tester);
    expect(find.text('Без фото'), findsOneWidget);
    expect(find.text('Затемнение'), findsNothing);
    await tapText(tester, 'Выбрать фото');
    final photo = settings.backdrop.photo;
    expect(photo, isNotNull);
    expect(File('${world.files.path}/backdrop/$photo').existsSync(), isTrue);
    expect(find.text('Своё фото'), findsOneWidget);
    expect(find.text('Другое фото'), findsOneWidget);
    expect(find.text('Затемнение'), findsOneWidget);
    expect(find.text('Размытие'), findsOneWidget);
    expect(find.text('В заметках тоже'), findsOneWidget);
  });

  testWidgets('«Убрать» снимает фото и стирает его файл', (tester) async {
    world.backdropPick = (bytes: await png(tester), extension: 'png');
    await open(tester);
    await tapText(tester, 'Выбрать фото');
    await tapText(tester, 'Убрать');
    expect(settings.backdrop.photo, isNull);
    expect(Directory('${world.files.path}/backdrop').existsSync(), isFalse);
    expect(find.text('Без фото'), findsOneWidget);
  });

  testWidgets('«В заметках тоже» выключается и включается', (tester) async {
    world.backdropPick = (bytes: await png(tester), extension: 'png');
    await open(tester);
    await tapText(tester, 'Выбрать фото');
    expect(settings.backdrop.notes, isTrue);
    await tapText(tester, 'В заметках тоже');
    expect(settings.backdrop.notes, isFalse);
  });

  testWidgets('ползунок затемнения меняет настройку, когда палец отпустили', (tester) async {
    world.backdropPick = (bytes: await png(tester), extension: 'png');
    await open(tester);
    await tapText(tester, 'Выбрать фото');
    final slider = find.byKey(const ValueKey('backdrop-dim-slider'));
    await tester.ensureVisible(slider);
    await tester.drag(slider, const Offset(-400, 0));
    await settle(tester);
    expect(settings.backdrop.dim, 20);
  });

  testWidgets('не картинка — плашка «не открылось», фото не ставится', (tester) async {
    world.backdropPick = (bytes: Uint8List.fromList(List.filled(64, 7)), extension: 'heic');
    await open(tester);
    await tapText(tester, 'Выбрать фото');
    expect(settings.backdrop.photo, isNull);
    expect(find.text('Это фото не открылось, выберите другое'), findsOneWidget);
  });
}
