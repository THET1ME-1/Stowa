import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart';
import 'package:stowa/data/providers.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';

import '../../helpers/test_app.dart';

// Режим «Попросить ИИ» (21.12.2026): поручение в строке становится готовыми заметками.
void main() {
  late TestWorld world;
  late Completer<http.Response> reply;
  late List<String> asked;

  setUp(() async {
    world = TestWorld();
    reply = Completer();
    asked = [];
    world.aiHttp = MockClient((request) async {
      asked.add(request.body);
      return reply.future;
    });
  });
  tearDown(() => world.dispose());

  Future<void> withAi() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-or-test');
    await settings.saveConsent('openrouter.ai');
    world.settings = settings;
  }

  http.Response notes(List<Map<String, Object?>> notes) => http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {'content': jsonEncode({'notes': notes, 'search': <String>[], 'sources': <String>[]})},
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  // крутилка плашки крутится, пока модель думает: pumpAndSettle её не дождётся; база и разбор
  // ответа идут в настоящем времени — между кадрами ждём его
  Future<void> settle(WidgetTester tester) async {
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  String field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> open(WidgetTester tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
  }

  testWidgets('без ключа искорки нет', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('line-ask')), findsNothing);
  });

  testWidgets('под замком искорки нет: строка только закидывает', (tester) async {
    await withAi();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(Scaffold(body: Stack(children: [Positioned.fill(child: LineDock(onOpenItem: (_) {}, writeOnly: true))]))));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('line-ask')), findsNothing);
    await tester.enterText(find.byType(TextField), 'составь план');
    await tester.pumpAndSettle();
    expect(find.text('Сделать через ИИ'), findsNothing);
  });

  testWidgets('в боковой панели браузера поручений нет', (tester) async {
    await withAi();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(ProviderScope(overrides: [...world.overrides, askWindowProvider.overrideWithValue(false)], child: const StowaApp(locale: Locale('ru'))));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('line-ask')), findsNothing);
  });

  testWidgets('Enter в режиме переносит строку, платный запрос уходит только кнопкой', (tester) async {
    await withAi();
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('line-ask')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Распиши дела');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(asked, isEmpty);
    expect(find.text('Попросить ИИ'), findsWidgets);
  });

  testWidgets('искорка включает режим: чип, подсказка поручения, «Сделать» уносит поручение и кладёт заметку', (tester) async {
    await withAi();
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('line-ask')));
    await tester.pumpAndSettle();
    expect(find.text('Попросить ИИ'), findsWidgets);
    expect(find.text('Составь список покупок'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Составь список покупок на неделю в пятницу');
    await tester.pumpAndSettle();
    // дата в поручении — часть задания, не чип напоминания
    expect(find.textContaining('Напомнить'), findsNothing);
    expect(find.text('Сделать через ИИ'), findsOneWidget);
    await tester.tap(find.text('Сделать'));
    await settle(tester);
    expect(find.textContaining('Делаю'), findsOneWidget);
    expect(asked, hasLength(1));
    expect(asked.single, contains('Составь список покупок на неделю в пятницу'));

    reply.complete(notes([
      {'title': 'Покупки на неделю', 'body': '- [ ] молоко\n- [ ] хлеб', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null},
    ]));
    await settle(tester);
    expect(find.text('Готово: «Покупки на неделю»'), findsOneWidget);
    final saved = await world.db.select(world.db.items).getSingle();
    expect(saved.title, 'Покупки на неделю');
    expect(saved.body, '- [ ] молоко\n- [ ] хлеб');
    expect(saved.reminderAt, isNull);

    // «Отменить» уносит созданное в корзину и возвращает поручение в строку
    await tester.tap(find.text('Отменить'));
    await settle(tester);
    final gone = await world.db.select(world.db.items).getSingle();
    expect(gone.deletedAt, isNotNull);
    expect(field(tester), 'Составь список покупок на неделю в пятницу');
  });

  testWidgets('ключ не принят — поручение снова в строке, в режиме', (tester) async {
    await withAi();
    await open(tester);
    await tester.enterText(find.byType(TextField), '/попроси ');
    await tester.pumpAndSettle();
    // команда ушла из текста, строка в режиме
    expect(field(tester), isEmpty);
    expect(find.text('Составь список покупок'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Распиши дела на завтра');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сделать'));
    await settle(tester);
    reply.complete(http.Response('{"error":{"message":"invalid api key"}}', 401));
    await settle(tester);
    expect(find.text('Поставщик не принял ключ ИИ'), findsOneWidget);
    expect(field(tester), 'Распиши дела на завтра');
    expect(find.text('Попросить ИИ'), findsWidgets);
    expect(await world.db.select(world.db.items).get(), isEmpty);
  });

  testWidgets('вне режима «составь…» предлагает ИИ, но кнопка по-прежнему закидывает', (tester) async {
    await withAi();
    await open(tester);
    await tester.enterText(find.byType(TextField), 'составь план ремонта');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Сделать через ИИ'), findsOneWidget);
    expect(find.text('Закинуть'), findsOneWidget);
    await tester.tap(find.text('Сделать через ИИ'));
    await settle(tester);
    expect(asked, hasLength(1));
    reply.complete(notes([
      {'title': 'План ремонта', 'body': '## Кухня\n- [ ] плитка', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null},
    ]));
    await settle(tester);
    final saved = await world.db.select(world.db.items).getSingle();
    expect(saved.title, 'План ремонта');
    expect(saved.sortedBy, isNot(SortedBy.user));
  });
}
