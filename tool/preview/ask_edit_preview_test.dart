// Кадры правки и удаления готовых заметок поручением: плашка, «Что изменилось», вопрос перед
// большим удалением. 320, 412 и монитор.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/ask_edit_preview_test.dart
// Картинки — build/previews/ask-edit/.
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
    Directory('build/previews/ask-edit').createSync(recursive: true);
    File(p.join('build/previews/ask-edit', '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var step = 0; step < 14; step++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

http.Response _reply(Map<String, Object?> json) => http.Response(
  jsonEncode({
    'choices': [
      {
        'message': {'content': jsonEncode(json)},
      },
    ],
  }),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  setUpAll(_loadFonts);

  for (final width in [320.0, 412.0]) {
    testWidgets('правка и удаление, $width', (tester) async {
      final world = TestWorld();
      addTearDown(world.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      final replies = [
        _reply({'search': ['покупки', 'ремонт', 'черновик']}),
        _reply({
          'edits': [
            {
              'id': 'list',
              'replace': [
                {'find': '- [ ] молоко', 'with': '- [x] молоко'},
                {'find': '- [ ] хлеб белый', 'with': '- [ ] хлеб ржаной'},
              ],
              'append': '- [ ] сыр',
            },
            {'id': 'fix', 'new_folder': {'name': 'Ремонт', 'icon': 'construction'}, 'add_tags': ['кухня'], 'remove_tags': <String>[], 'reminder': '2099-12-24T10:00:00'},
          ],
          'delete': ['old'],
        }),
        _reply({'search': ['черновик']}),
        _reply({'delete': [for (var index = 0; index < 14; index++) 'n$index']}),
      ];
      world.aiHttp = MockClient((request) async => replies.removeAt(0));
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
      await settings.saveKey('sk-or-test');
      await settings.saveConsent('openrouter.ai');
      world.settings = settings;
      final at = DateTime.now().subtract(const Duration(hours: 1));
      Future<void> add(String id, String title, [String? body]) =>
          world.db.into(world.db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(body ?? title), createdAt: at, updatedAt: at));
      await add('list', 'Покупки на неделю', '- [ ] яйца\n- [ ] молоко\n- [ ] гречка\n- [ ] масло\n- [ ] рис\n- [ ] хлеб белый\n- [ ] чай');
      await add('fix', 'Плитка для ремонта кухни');
      await add('old', 'Старый черновик про ремонт');
      for (var index = 0; index < 14; index++) {
        await add('n$index', 'Черновик номер ${index + 1}');
      }
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.reset);
      final name = width.round();

      await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
      await _settle(tester);
      await tester.showKeyboard(find.byType(TextField));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'отметь молоко купленным');
      await _settle(tester);
      await _shot(tester, '$name-1-offer');
      await tester.tap(find.text('Сделать через ИИ'));
      await _settle(tester);
      await _shot(tester, '$name-2-toast');
      await tester.tap(find.text('Что изменилось'));
      await _settle(tester);
      await _shot(tester, '$name-3-changes');
      await tester.tapAt(const Offset(20, 20));
      await _settle(tester);

      await tester.showKeyboard(find.byType(TextField));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'удали черновики');
      await _settle(tester);
      await tester.tap(find.text('Сделать через ИИ'));
      await _settle(tester);
      await _shot(tester, '$name-4-confirm');
    });
  }
}
