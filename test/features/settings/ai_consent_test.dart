import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/ai_providers.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/settings/settings_screen.dart' show AiPausedBanner;
import 'package:stowa/services/ai_worker.dart';

import '../../helpers/test_app.dart';

// Правило Apple 5.1.2(i): заметки уходят стороннему ИИ только после согласия,
// и согласие дано конкретному поставщику — по адресу, куда пойдут запросы.
void main() {
  late SettingsRepository settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
  });

  // ревью 04.12.2026: адрес без схемы давал пустой хост, и согласие на «ничто» годилось
  // для любого другого такого адреса; порт не учитывался
  group('свой адрес', () {
    test('адрес без схемы дописывается https, пустой и кривой не принимаются', () {
      expect(normalizeAiBaseUrl('myproxy.example/v1'), 'https://myproxy.example/v1');
      expect(normalizeAiBaseUrl(' http://localhost:11434/v1 '), 'http://localhost:11434/v1');
      expect(normalizeAiBaseUrl(''), isNull);
      expect(normalizeAiBaseUrl('/v1'), isNull);
      expect(normalizeAiBaseUrl('ftp://x.y/v1'), isNull);
    });

    test('согласие — на хост с портом, пустому хосту согласия нет', () {
      expect(const AiSettings(baseUrl: 'myproxy.example/v1', hasKey: true, consentHost: '').consented, isFalse);
      expect(const AiSettings(baseUrl: 'http://localhost:11434/v1', hasKey: true, consentHost: 'localhost:8080').consented, isFalse);
      expect(const AiSettings(baseUrl: 'http://localhost:11434/v1', hasKey: true, consentHost: 'localhost:11434').consented, isTrue);
      // у прежних согласий порта нет — для адресов без порта они в силе
      expect(const AiSettings(baseUrl: 'https://openrouter.ai/api/v1', hasKey: true, consentHost: 'openrouter.ai').consented, isTrue);
    });
  });

  group('настройки', () {
    test('согласие с OpenRouter не годится для Anthropic', () async {
      await settings.saveKey('sk-or-test');
      await settings.saveConsent(openRouter.host);
      expect(settings.ai.consented, isTrue);
      expect(settings.ai.active, isTrue);

      await settings.setProvider(anthropic);
      expect(settings.ai.consented, isFalse);
      expect(settings.ai.active, isFalse);
      expect(settings.ai.needsConsent, isTrue);
    });

    test('новый ключ того же поставщика согласия заново не просит', () async {
      await settings.saveKey('sk-or-old');
      await settings.saveConsent(openRouter.host);
      await settings.saveKey('sk-or-new');
      expect(settings.ai.consented, isTrue);
    });

    test('ключ можно сохранить выключенным: отказ не стирает ключ', () async {
      await settings.saveKey('sk-or-test', enable: false);
      expect(settings.ai.hasKey, isTrue);
      expect(settings.ai.enabled, isFalse);
      expect(settings.ai.needsConsent, isFalse);
    });
  });

  test('ключ без согласия разбор не запускает', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final now = DateTime(2026, 12, 4, 12);
    await settings.saveKey('sk-or-test');
    await db.into(db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Борщ', body: const Value('Борщ'), createdAt: now, updatedAt: now));
    await db.into(db.aiJobs).insert(AiJobsCompanion.insert(itemId: 'a', kind: 'sort', nextTryAt: now));
    var calls = 0;
    final worker = AiWorker(
      db,
      settings: settings,
      http: MockClient((request) async {
        calls++;
        return http.Response('{}', 500);
      }),
      clock: () => now,
      timeZone: 'Europe/Chisinau',
    );
    await worker.runOnce();
    expect(calls, 0);
    // задача ждёт ответа человека, а не снята
    expect(await db.select(db.aiJobs).get(), hasLength(1));
  });

  group('окно', () {
    late TestWorld world;

    setUp(() => world = TestWorld());
    tearDown(() => world.dispose());

    Future<void> start(WidgetTester tester, {Size size = const Size(400, 880)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      world
        ..settings = settings
        ..aiHttp = MockClient((request) async {
          if (request.url.path.endsWith('/models')) {
            return http.Response(jsonEncode({'data': [{'id': 'google/gemma-4:free', 'name': 'Gemma 4', 'pricing': {'prompt': '0'}, 'architecture': {'input_modalities': ['text', 'image']}}]}), 200);
          }
          return http.Response('{}', 200);
        });
      await tester.pumpWidget(world.app());
      await tester.pumpAndSettle();
    }

    Future<void> openAi(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Настройки'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Разбор ИИ'), 200, scrollable: pageScroll.last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Разбор ИИ'));
      await tester.pumpAndSettle();
    }

    Future<void> enterKey(WidgetTester tester, String key) async {
      await tester.tap(find.text('Ключ'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('ai-key-field')), key);
      await tester.tap(find.text('Сохранить и проверить'));
      // под окном согласия крутится проверка ключа: ждать окно, а не тишину
      for (var i = 0; i < 40 && find.byKey(const ValueKey('ai-consent')).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 600));
    }

    testWidgets('окно называет поставщика и адрес', (tester) async {
      await start(tester);
      await openAi(tester);
      await enterKey(tester, 'sk-or-good');
      expect(find.byKey(const ValueKey('ai-consent')), findsOneWidget);
      expect(find.textContaining('openrouter.ai'), findsWidgets);
      expect(find.textContaining('OpenRouter'), findsWidgets);
      // до ответа ничего не уходит
      expect(settings.ai.active, isFalse);
    });

    testWidgets('согласие включает разбор у этого поставщика', (tester) async {
      await start(tester);
      await openAi(tester);
      await enterKey(tester, 'sk-or-good');
      await tester.tap(find.byKey(const ValueKey('ai-consent-allow')));
      await tester.pumpAndSettle();
      expect(settings.ai.consented, isTrue);
      expect(settings.ai.active, isTrue);
      expect(find.byKey(const ValueKey('ai-consent')), findsNothing);
    });

    testWidgets('отказ в окне оставляет ключ и выключает разбор', (tester) async {
      await start(tester);
      await openAi(tester);
      await enterKey(tester, 'sk-or-good');
      await tester.tap(find.byKey(const ValueKey('ai-consent-later')));
      await tester.pumpAndSettle();
      expect(settings.ai.hasKey, isTrue);
      expect(settings.ai.enabled, isFalse);
      expect(settings.ai.active, isFalse);
      expect(find.text('Выключен'), findsOneWidget);
    });

    testWidgets('смена поставщика спрашивает заново, до ответа разбор стоит', (tester) async {
      await settings.saveKey('sk-or-good');
      await settings.saveConsent(openRouter.host);
      await start(tester);
      await openAi(tester);
      await tester.tap(find.text('Поставщик'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(anthropic.name), 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text(anthropic.name));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-consent')), findsOneWidget);
      expect(find.textContaining('api.anthropic.com'), findsWidgets);
      // до ответа адрес прежний: новому поставщику ничего не уходит
      expect(settings.ai.provider, openRouter);
      await tester.tap(find.byKey(const ValueKey('ai-consent-allow')));
      await tester.pumpAndSettle();
      expect(settings.ai.provider, anthropic);
      expect(settings.ai.active, isTrue);
    });

    testWidgets('включить разбор без согласия — сперва окно', (tester) async {
      await settings.saveKey('sk-or-good', enable: false);
      await start(tester);
      await openAi(tester);
      await tester.tap(find.byKey(const ValueKey('ai-switch')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-consent')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ai-consent-later')));
      await tester.pumpAndSettle();
      expect(settings.ai.enabled, isFalse);
    });

    testWidgets('старая установка: главная спрашивает один раз', (tester) async {
      // ключ вставлен до появления окна согласия
      await settings.saveKey('sk-or-good');
      await start(tester);
      expect(find.byKey(const ValueKey('ai-consent')), findsOneWidget);
      // плашки паузы нет: разбор ждёт ответа, а не сломался
      expect(find.byType(AiPausedBanner), findsNothing);
      await tester.tap(find.byKey(const ValueKey('ai-consent-later')));
      await tester.pumpAndSettle();
      expect(settings.ai.enabled, isFalse);

      // при следующем открытии окно не появляется
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(world.app());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-consent')), findsNothing);
    });

    testWidgets('320 точек: окно влезает', (tester) async {
      await settings.saveKey('sk-or-good');
      await start(tester, size: const Size(320, 640));
      expect(find.byKey(const ValueKey('ai-consent')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
