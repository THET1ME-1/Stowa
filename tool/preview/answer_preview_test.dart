// Кадры ответов на вопрос: строка панели без ИИ, лист записей, «Спросить ИИ» и карточка ответа.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/answer_preview_test.dart
// Картинки — build/previews/answer/. Данные придуманные.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/models.dart';

import '../../test/helpers/test_app.dart';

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
      Directory('build/previews/answer').createSync(recursive: true);
      File(p.join('build/previews/answer', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  for (final (name, width, theme) in [('412', 412.0, ThemeChoice.dark), ('320', 320.0, ThemeChoice.dark), ('light', 412.0, ThemeChoice.light)]) {
    testWidgets('ответы $name', (tester) async {
      final world = TestWorld()..appearance = Appearance(choice: theme);
      addTearDown(world.dispose);
      final replies = [
        {'search': ['масло']},
        {'answer': 'Последний раз ты менял масло 12 октября, на пробеге 84 500 км. Залил 5W-30.', 'sources': ['oil', 'car', 'todo', 'sto', 'check']},
      ];
      world.aiHttp = MockClient(
        (request) async => http.Response(
          jsonEncode({'choices': [{'message': {'content': jsonEncode({'notes': <Object?>[], 'search': <String>[], 'sources': <String>[], 'answer': null, 'count': <Object?>[], ...replies.removeAt(0)})}}]}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
      await settings.saveKey('sk-or-test');
      await settings.saveConsent('openrouter.ai');
      world.settings = settings;
      for (final (id, text, days) in const [
        ('oil', 'Поменял масло, 84 500 км, залил 5W-30', 21), ('car', 'Масло для машины: 5W-30, 4 литра', 40), ('todo', 'Купить масло и фильтр', 45), ('sto', 'СТО на Измаильской, масло своё', 60), ('check', 'Чек за масло и фильтр', 61), //
        ('t1', 'такси 120 лей', 1), ('t2', 'такси до вокзала 85 лей', 4), ('t3', 'такси 95 лей', 9), ('t4', 'Такси из аэропорта 240 лей', 15),
      ]) {
        await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: text, body: Value(text), createdAt: world.now.subtract(Duration(days: days)), updatedAt: world.now));
      }
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 820);
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
      await settle(tester);
      await tester.showKeyboard(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'сколько потратил на такси за месяц');
      await settle(tester);
      await shot(tester, '$name-1-panel');
      await tester.tap(find.textContaining('Такси · ').first);
      await settle(tester);
      await shot(tester, '$name-2-records');
      await tester.tapAt(Offset(width / 2, 5));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'Когда я менял масло?');
      await settle(tester);
      await shot(tester, '$name-3-offer');
      await tester.tap(find.text('Спросить ИИ'));
      await settle(tester);
      await settle(tester);
      await shot(tester, '$name-4-card');
      expect(tester.takeException(), isNull);
    });
  }
}
