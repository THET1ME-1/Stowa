import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:drift/drift.dart' show Value;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/return_plan.dart';
import 'package:stowa/l10n/app_language.dart';
import 'package:stowa/features/settings/settings_screen.dart' show privacyPolicyUrl;
import 'package:stowa/features/subscription/paywall_screen.dart' show termsUrl;
import 'package:stowa/services/billing/store_channel.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  late SettingsRepository settings;
  final asked = <String>[];
  // свой ответ поставщика для одного теста: клиент подменяется при сборке приложения
  Future<http.Response> Function(http.Request request)? answer;

  setUp(() async {
    world = TestWorld();
    SharedPreferences.setMockInitialValues({});
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    // человек уже разрешил отправлять заметки OpenRouter; другой поставщик спросит заново
    // (окно согласия — ai_consent_test.dart)
    await settings.saveConsent('openrouter.ai');
    asked.clear();
    answer = null;
  });
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester, {required int keyStatus, bool ownLanguage = false, Size size = const Size(400, 880), double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    world
      ..settings = settings
      ..aiHttp = MockClient((request) async {
        if (answer case final answer?) return answer(request);
        asked.add(request.url.path);
        if (request.url.path.endsWith('/models')) {
          return http.Response(jsonEncode({'data': [{'id': 'google/gemma-4:free', 'name': 'Gemma 4', 'pricing': {'prompt': '0'}, 'architecture': {'input_modalities': ['text', 'image']}}]}), 200);
        }
        return http.Response('{}', keyStatus);
      });
    await tester.pumpWidget(ownLanguage ? world.app(locale: null) : world.app());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
  }

  /// Большой раздел живёт на своём экране: в настройках от него одна строка.
  Future<void> openSection(WidgetTester tester, String title, {int keyStatus = 200}) async {
    await open(tester, keyStatus: keyStatus);
    await tester.scrollUntilVisible(find.text(title), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  testWidgets('большие разделы — одной строкой с итогом: разбор, возврат, хранилище', (tester) async {
    await open(tester, keyStatus: 200);
    expect(find.text('Выключен'), findsOneWidget);
    expect(find.text('Посмотреть потом · В этот день · Сводка недели · Покупки у магазина'), findsOneWidget);
    expect(find.text('Внутри приложения'), findsOneWidget);
    // строк самих разделов на главном экране настроек нет
    expect(find.text('Ключ'), findsNothing);
    expect(find.text('Сводка недели'), findsNothing);
    expect(find.text('Перенести в другую папку'), findsNothing);
    // «Корзина» ниже: список строится по мере прокрутки
    await tester.scrollUntilVisible(find.text('Корзина'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Корзина'), findsOneWidget);
  });

  testWidgets('итог возврата: только включённое, без него — «Выключено»', (tester) async {
    await settings.setReturns(const ReturnSettings(onThisDay: false, shopping: false));
    await open(tester, keyStatus: 200);
    expect(find.text('Посмотреть потом · Сводка недели'), findsOneWidget);
    await settings.setReturns(const ReturnSettings(watchLater: false, onThisDay: false, week: false, shopping: false));
    await tester.pumpAndSettle();
    // «Выключено» есть и у «Под рукой»: смотрим строку уведомлений
    final returnsRow = find.ancestor(of: find.text('Уведомления'), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: returnsRow, matching: find.text('Выключено')), findsOneWidget);
  });

  testWidgets('итог разбора: с ключом — «Работает» и модель', (tester) async {
    await settings.saveKey('sk-or-good');
    await open(tester, keyStatus: 200);
    expect(find.textContaining('Работает · '), findsOneWidget);
  });

  for (final section in ['Разбор ИИ', 'Уведомления']) {
    testWidgets('320 точек и крупный шрифт: «$section» влезает', (tester) async {
      await open(tester, keyStatus: 200, size: const Size(320, 700), textScale: 1.3);
      expect(tester.takeException(), isNull);
      // сверху — подписка и аккаунт: на узком экране раздел ниже края, до него листают
      await tester.scrollUntilVisible(find.text(section), 200, scrollable: pageScroll.last);
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();
      await tester.drag(pageScroll.last, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('без ключа разбор выключен и сказано, зачем ключ', (tester) async {
    await openSection(tester, 'Разбор ИИ');
    expect(find.text('Выключен'), findsOneWidget);
    expect(find.textContaining('заметки без папки разложатся сами'), findsOneWidget);
  });

  testWidgets('выключатель разбора: ключ остаётся, разбор встаёт и включается обратно', (tester) async {
    await settings.saveKey('sk-ant-good');
    await openSection(tester, 'Разбор ИИ');
    expect(find.text('Работает'), findsOneWidget);
    expect(tester.widget<Switch>(find.descendant(of: find.byKey(const ValueKey('ai-switch')), matching: find.byType(Switch))).value, isTrue);

    await tester.tap(find.byKey(const ValueKey('ai-switch')));
    await tester.pumpAndSettle();
    expect(settings.ai.enabled, isFalse);
    expect(settings.ai.active, isFalse);
    expect(find.text('Выключен'), findsOneWidget);
    expect(find.text('Ключ сохранён, заметки раскладываются без ИИ.'), findsOneWidget);
    // ключ на месте: строка ключа так и говорит «Задан»
    expect(find.text('Задан'), findsOneWidget);
    expect(await settings.readKey(), 'sk-ant-good');

    // в общих настройках итог разбора — «Выключен», без модели
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    final aiRow = find.ancestor(of: find.text('Разбор ИИ'), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: aiRow, matching: find.text('Выключен')), findsOneWidget);

    await tester.tap(find.text('Разбор ИИ'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai-switch')));
    await tester.pumpAndSettle();
    expect(settings.ai.active, isTrue);
    expect(find.text('Работает'), findsOneWidget);
  });

  testWidgets('без ключа выключатель разбора открывает ввод ключа', (tester) async {
    await openSection(tester, 'Разбор ИИ');
    await tester.tap(find.byKey(const ValueKey('ai-switch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-key-field')), findsOneWidget);
    expect(settings.ai.active, isFalse);
  });

  testWidgets('пауза в «Разборе ИИ»: причина и совет плашкой во всю ширину, «Повторить» снимает паузу', (tester) async {
    await settings.saveKey('sk-ant-good');
    await settings.pause('payment');
    // шрифт тестов шире настоящего: две кнопки в ряд влезают от 600 точек
    await open(tester, keyStatus: 200, size: const Size(600, 900));
    await tester.tap(find.text('Разбор ИИ'));
    await tester.pumpAndSettle();
    expect(find.text('На паузе'), findsOneWidget);
    expect(find.text('На ключе кончились деньги'), findsOneWidget);
    expect(find.text('Пополни счёт у поставщика и повтори.'), findsOneWidget);
    // плашка продолжает выключатель: та же ширина, без своего отступа
    final state = tester.getRect(find.byKey(const ValueKey('ai-state')));
    final toggle = tester.getRect(find.byKey(const ValueKey('ai-switch')));
    expect(state.left, toggle.left);
    expect(state.width, toggle.width);
    // две кнопки поровну в один ряд
    Rect button(String label) => tester.getRect(find.ancestor(of: find.text(label), matching: find.byType(FilledButton)));
    expect(button('Повторить').width, button('Сменить ключ').width);
    expect(button('Повторить').top, button('Сменить ключ').top);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(settings.ai.paused, isFalse);
    expect(settings.ai.active, isTrue);
    expect(find.byKey(const ValueKey('ai-state')), findsNothing);
    expect(find.text('Работает'), findsOneWidget);
  });

  testWidgets('320 точек и крупный шрифт: кнопки паузы встают одна под другой во всю ширину', (tester) async {
    await settings.saveKey('sk-ant-good');
    await settings.pause('payment');
    await open(tester, keyStatus: 200, size: const Size(320, 700), textScale: 1.3);
    // главная с плашкой паузы прошла по дороге в настройки: и она влезает
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Разбор ИИ'), 200, scrollable: pageScroll.last);
    await tester.tap(find.text('Разбор ИИ'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Rect button(String label) => tester.getRect(find.ancestor(of: find.text(label), matching: find.byType(FilledButton)));
    expect(button('Повторить').width, button('Сменить ключ').width);
    expect(button('Сменить ключ').top, greaterThan(button('Повторить').bottom));
  });

  testWidgets('ключ не принят: плашка ведёт к новому ключу', (tester) async {
    await settings.saveKey('sk-ant-bad');
    await settings.pause('auth');
    await openSection(tester, 'Разбор ИИ');
    expect(find.text('Поставщик не принял ключ'), findsOneWidget);
    await tester.tap(find.text('Сменить ключ'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-key-field')), findsOneWidget);
  });

  testWidgets('разбор на паузе, но выключен человеком — плашки паузы на главной нет', (tester) async {
    await settings.saveKey('sk-ant-good');
    await settings.pause('auth');
    await open(tester, keyStatus: 200);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-paused')), findsOneWidget);

    await settings.setAiEnabled(false);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-paused')), findsNothing);
  });

  testWidgets('рабочий ключ сохраняется после проверки у поставщика', (tester) async {
    await openSection(tester, 'Разбор ИИ');
    await tester.tap(find.text('Ключ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ai-key-field')), 'sk-or-good');
    await tester.tap(find.text('Сохранить и проверить'));
    await tester.pumpAndSettle();
    expect(await settings.readKey(), 'sk-or-good');
    expect(asked, contains('/api/v1/key'));
    expect(find.text('Работает'), findsOneWidget);
  });

  testWidgets('ключ Claude при выбранном OpenRouter уходит к Anthropic, поставщик и модель меняются', (tester) async {
    answer = (request) async {
      asked.add('${request.url.host}${request.url.path}');
      expect(request.headers['x-api-key'], 'sk-ant-api03-good');
      return http.Response(jsonEncode({'data': [{'id': 'claude-opus-5-5', 'display_name': 'Claude Opus 5.5'}], 'has_more': false}), 200);
    };
    await openSection(tester, 'Разбор ИИ');
    await tester.tap(find.text('Ключ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ai-key-field')), 'sk-ant-api03-good');
    await tester.pump();
    expect(find.text('Поставщик: Anthropic (Claude)'), findsOneWidget);
    await tester.tap(find.text('Сохранить и проверить'));
    // новому поставщику — окно согласия, под ним крутится проверка ключа
    for (var i = 0; i < 40 && find.byKey(const ValueKey('ai-consent-allow')).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const ValueKey('ai-consent-allow')));
    await tester.pumpAndSettle();
    expect(settings.ai.consented, isTrue);
    expect(asked, contains('api.anthropic.com/v1/models'));
    expect(asked.where((path) => path.contains('openrouter')), isEmpty);
    expect(await settings.readKey(), 'sk-ant-api03-good');
    expect(settings.ai.baseUrl, 'https://api.anthropic.com/v1');
    expect(settings.ai.sortModel, 'claude-opus-5-5');
    expect(find.text('Anthropic (Claude)'), findsOneWidget);
    // расшифровки у Anthropic нет — строка говорит об этом и не открывается
    expect(find.text('Нет у этого поставщика'), findsOneWidget);
  });

  testWidgets('поставщик выбирается из списка, модель — его по умолчанию', (tester) async {
    await openSection(tester, 'Разбор ИИ');
    await tester.tap(find.text('Поставщик'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Groq'), 200, scrollable: pageScroll.last);
    await tester.tap(find.text('Groq'));
    await tester.pumpAndSettle();
    expect(settings.ai.baseUrl, 'https://api.groq.com/openai/v1');
    expect(settings.ai.sortModel, 'meta-llama/llama-4-scout-17b-16e-instruct');
  });

  testWidgets('ключ, который поставщик не принял, не сохраняется, лист говорит почему', (tester) async {
    await openSection(tester, 'Разбор ИИ', keyStatus: 401);
    await tester.tap(find.text('Ключ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ai-key-field')), 'sk-or-bad');
    await tester.tap(find.text('Сохранить и проверить'));
    await tester.pumpAndSettle();
    expect(await settings.readKey(), isNull);
    expect(find.text('Поставщик не принял ключ'), findsOneWidget);
  });

  testWidgets('модель разбора выбирается из живого списка поставщика', (tester) async {
    await settings.saveKey('sk-or-good');
    await openSection(tester, 'Разбор ИИ');
    await tester.tap(find.text('Модель разбора'));
    await tester.pumpAndSettle();
    expect(find.text('бесплатная'), findsOneWidget);
    expect(find.text('видит фото'), findsOneWidget);
    await tester.tap(find.text('Gemma 4'));
    await tester.pumpAndSettle();
    expect(settings.ai.sortModel, 'google/gemma-4:free');
  });

  testWidgets('показ 18+ выключен с начала и включается переключателем', (tester) async {
    await open(tester, keyStatus: 200);
    expect(settings.showAdult, isFalse);
    await tester.scrollUntilVisible(find.text('Показывать 18+'), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Показывать 18+'));
    await tester.pumpAndSettle();
    expect(settings.showAdult, isTrue);
  });

  testWidgets('отчёты об ошибках включены с начала и выключаются переключателем', (tester) async {
    await open(tester, keyStatus: 200);
    expect(settings.crashReports, isTrue);
    await tester.scrollUntilVisible(find.text('Отчёты об ошибках'), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отчёты об ошибках'));
    await tester.pumpAndSettle();
    expect(settings.crashReports, isFalse);
  });

  testWidgets('«Enter на клавиатуре»: по умолчанию новая строка, можно выбрать «Закинуть заметку»', (tester) async {
    await open(tester, keyStatus: 200);
    await tester.scrollUntilVisible(find.text('Enter на клавиатуре'), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    expect(find.text('Новая строка'), findsOneWidget);
    await tester.tap(find.text('Enter на клавиатуре'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закинуть заметку'));
    await tester.pumpAndSettle();
    expect(settings.enterSends, isTrue);
    expect(find.text('Закинуть заметку'), findsOneWidget);
  });

  testWidgets('«Открывать заметки»: по умолчанию пустые в правке, выбор сохраняется', (tester) async {
    await open(tester, keyStatus: 200);
    await tester.scrollUntilVisible(find.text('Открывать заметки'), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    expect(find.text('Пустые — в правке'), findsOneWidget);
    await tester.tap(find.text('Открывать заметки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Всегда для чтения'));
    await tester.pumpAndSettle();
    expect(settings.noteOpenMode, NoteOpenMode.read);
    expect(find.text('Всегда для чтения'), findsOneWidget);
  });

  testWidgets('«Запуск»: по умолчанию главная, выбор из листа сохраняется', (tester) async {
    await open(tester, keyStatus: 200);
    await tester.scrollUntilVisible(find.text('При запуске открывать'), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    expect(find.text('Главную'), findsOneWidget);
    await tester.tap(find.text('При запуске открывать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Случайную заметку'));
    await tester.pumpAndSettle();
    expect(settings.startScreen, StartScreen.random);
    expect(find.text('Случайную заметку'), findsOneWidget);
  });

  testWidgets('«Название фото и видео»: по умолчанию по дню съёмки, можно выбрать день сохранения', (tester) async {
    await open(tester, keyStatus: 200);
    await tester.scrollUntilVisible(find.text('Название фото и видео'), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    expect(find.text('По дню съёмки'), findsOneWidget);
    await tester.tap(find.text('Название фото и видео'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('По дню сохранения'));
    await tester.pumpAndSettle();
    expect(settings.titleDate, TitleDate.saved);
    expect(find.text('По дню сохранения'), findsOneWidget);
  });

  // экран «Хранилище» и iPhone — в catalog_test.dart

  testWidgets('«ИИ в приоритете» по умолчанию выключен, касание включает', (tester) async {
    await openSection(tester, 'Разбор ИИ');
    final row = find.ancestor(of: find.text('ИИ в приоритете'), matching: find.byType(InkWell)).first;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(settings.ai.aiFirst, isFalse);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(settings.ai.aiFirst, isTrue);
  });

  testWidgets('пояснение под переключателем видно целиком, без многоточия', (tester) async {
    await openSection(tester, 'Разбор ИИ');
    final hint = find.textContaining('Модель проверяет и то, что разложено без неё');
    await tester.scrollUntilVisible(hint, 100, scrollable: pageScroll.last);
    expect(tester.renderObject<RenderParagraph>(hint).didExceedMaxLines, isFalse);
  });

  testWidgets('«Запоминать, где сохранено» без разрешения выключено; включение спрашивает место', (tester) async {
    world.placeGranted = false;
    await open(tester, keyStatus: 200);
    await tester.scrollUntilVisible(find.text('Запоминать, где сохранено'), 100, scrollable: pageScroll.last);
    final toggle = find.ancestor(of: find.text('Запоминать, где сохранено'), matching: find.byType(InkWell)).first;
    Switch shown() => tester.widget<Switch>(find.descendant(of: find.ancestor(of: find.text('Запоминать, где сохранено'), matching: find.byType(Row)).first, matching: find.byType(Switch)));
    expect(shown().value, isFalse);
    // строка могла встать у нижнего края, где касание уходит мимо
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(world.placeAsked, 1);
    expect(shown().value, isTrue);
    expect(settings.placeEnabled, isTrue);
  });

  testWidgets('«О событиях»: сразу несколько отметок, последнюю снять нельзя', (tester) async {
    await openSection(tester, 'Уведомления');
    expect(find.text('за час, в срок'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('remind-leads')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lead-1440')));
    await tester.pumpAndSettle();
    expect(settings.remindLeads, [1440, 60, 0]);
    // лист не закрывается: отметок может быть сколько угодно
    for (final lead in [1440, 60]) {
      await tester.tap(find.byKey(ValueKey('lead-$lead')));
      await tester.pumpAndSettle();
    }
    expect(settings.remindLeads, [0]);
    await tester.tap(find.byKey(const ValueKey('lead-0')));
    await tester.pumpAndSettle();
    expect(settings.remindLeads, [0]);
  });

  testWidgets('экран «Уведомления»: виды включаются по одному, час вечера и день сводки видны', (tester) async {
    await openSection(tester, 'Уведомления');
    for (final label in ['Посмотреть потом', 'В этот день', 'Сводка недели', 'Покупки у магазина', '20:00', '22:00–08:00', 'Воскресенье', 'Работа до', '18:00', 'Места']) {
      await tester.scrollUntilVisible(find.text(label), 100, scrollable: pageScroll.last);
      expect(find.text(label), findsOneWidget);
    }

    // экран длиннее окна: уехавшие вверх строки список не строит, к ним листают обратно
    await tester.scrollUntilVisible(find.text('Сводка недели'), -100, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сводка недели'));
    await tester.pumpAndSettle();
    expect(settings.returns.week, isFalse);
    expect(settings.returns.watchLater, isTrue);
    // выключение не спрашивает, включение — спрашивает разрешение на уведомления
    expect(world.notifications.asked, 0);
    await tester.tap(find.text('Сводка недели'));
    await tester.pumpAndSettle();
    expect(settings.returns.week, isTrue);
    expect(world.notifications.asked, 1);

    await tester.scrollUntilVisible(find.text('День сводки'), 100, scrollable: pageScroll.last);
    await tester.tap(find.text('День сводки'));
    await tester.pumpAndSettle();
    // лист — блоками с кружком «Сб», дни с заглавной
    expect(find.text('Сб'), findsOneWidget);
    await tester.tap(find.text('Суббота').last);
    await tester.pumpAndSettle();
    expect(settings.returns.weekDay, DateTime.saturday);
    expect(find.text('Суббота'), findsOneWidget);

    // выключенный вид уходит из итога на главном экране настроек
    await tester.scrollUntilVisible(find.text('В этот день'), -100, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('В этот день'));
    await tester.pumpAndSettle();
    // шапка уезжает вместе со списком
    await tester.scrollUntilVisible(find.byTooltip('Назад'), -100, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Посмотреть потом · Сводка недели · Покупки у магазина'), findsOneWidget);
  });

  // перенос — своим экраном: строка «Перенос» в настройках с итогом, откуда можно
  Future<void> openImport(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.byKey(const ValueKey('settings-import')), 200, scrollable: pageScroll.last);
    await tester.pumpAndSettle();
    expect(find.text('Telegram, Google Keep, закладки, Obsidian, mymind'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-import')));
    await tester.pumpAndSettle();
  }

  testWidgets('«Из Telegram»: папка выгрузки становится заметками, итог плашкой', (tester) async {
    final export = Directory.systemTemp.createTempSync('stowa_tg');
    addTearDown(() => export.deleteSync(recursive: true));
    Map<String, Object?> message(int id, String text) => {'id': id, 'type': 'message', 'date_unixtime': '${1683885600 + id * 60}', 'text': text, 'text_entities': [{'type': 'plain', 'text': text}]};
    File('${export.path}/result.json').writeAsStringSync(jsonEncode({'name': 'Saved Messages', 'type': 'saved_messages', 'id': 1, 'messages': [message(1, 'Купить кофе'), message(2, 'Позвонить маме')]}));
    world.pickedFolder = export.path;

    await open(tester, keyStatus: 200);
    await openImport(tester);
    await tester.tap(find.text('Из Telegram'));
    // файл читается по-настоящему: время теста и время диска идут по очереди
    for (var step = 0; step < 20 && find.textContaining('Перенёс').evaluate().isEmpty; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Перенёс 2 заметки'), findsOneWidget);
    expect((await world.db.select(world.db.items).get()).map((item) => item.body), unorderedEquals(['Купить кофе', 'Позвонить маме']));
  });

  testWidgets('в папке нет выгрузки Telegram — так и сказано', (tester) async {
    final empty = Directory.systemTemp.createTempSync('stowa_tg');
    addTearDown(() => empty.deleteSync(recursive: true));
    world.pickedFolder = empty.path;

    await open(tester, keyStatus: 200);
    await openImport(tester);
    await tester.tap(find.text('Из Telegram'));
    for (var step = 0; step < 20 && find.textContaining('result.json').evaluate().isEmpty; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('В этой папке нет выгрузки Telegram: нужен messages.html или result.json'), findsOneWidget);
  });

  testWidgets('язык меняется сразу, без перезапуска', (tester) async {
    await settings.setLanguage(AppLanguage.ru);
    await open(tester, keyStatus: 200, ownLanguage: true);
    await tester.scrollUntilVisible(find.text('Русский'), 200, scrollable: pageScroll.last);
    await tester.ensureVisible(find.text('Русский'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.en);
    // экран прокручен к языку: заголовок раздела уже по-английски
    expect(find.text('Language'), findsWidgets);
    expect(find.text('Язык'), findsNothing);
  });

  testWidgets('журнал показывает, какой запрос упал и почему', (tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Борщ', createdAt: world.now, updatedAt: world.now));
    await world.db.into(world.db.aiLog).insert(AiLogCompanion.insert(at: world.now, itemId: const Value('a'), request: '{}', error: const Value('AiFailure(timeout): нет ответа за 90 секунд')));
    await openSection(tester, 'Разбор ИИ');
    await tester.ensureVisible(find.text('Журнал запросов'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Журнал запросов'));
    await tester.pumpAndSettle();
    expect(find.text('Борщ'), findsOneWidget);
    expect(find.textContaining('Модель не ответила вовремя · нет ответа за 90 секунд'), findsOneWidget);
  });

  testWidgets('пауза разбора видна на главной и ведёт прямо к ключу', (tester) async {
    await settings.saveKey('sk-or-good');
    await settings.pause('auth');
    await open(tester, keyStatus: 200);
    // в настройках пауза — итогом строки разбора
    expect(find.text('Разбор на паузе: ключ не принят'), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Разбор на паузе: ключ не принят'), findsOneWidget);
    await tester.tap(find.text('Проверить ключ'));
    await tester.pumpAndSettle();
    expect(find.text('Разбор ИИ'), findsOneWidget);
    expect(find.text('Ключ'), findsOneWidget);
  });

  test('политика конфиденциальности: русская для русского языка, английская для остальных', () {
    expect(privacyPolicyUrl(const Locale('ru')).toString(), 'https://stowa.work/ru/privacy');
    expect(privacyPolicyUrl(const Locale('uk')).toString(), 'https://stowa.work/privacy');
    expect(privacyPolicyUrl(const Locale('en')).toString(), 'https://stowa.work/privacy');
  });

  test('условия подписки: свои на stowa.work, в сборке App Store — соглашение Apple', () {
    expect(termsUrl(const Locale('ru'), StoreChannel.play).toString(), 'https://stowa.work/ru/terms');
    expect(termsUrl(const Locale('de'), StoreChannel.direct).toString(), 'https://stowa.work/terms');
    expect(termsUrl(const Locale('ru'), StoreChannel.appstore).host, 'www.apple.com');
  });
}
