import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/appearance.dart';
import 'package:stowa/domain/edge_settings.dart';
import 'package:stowa/domain/return_plan.dart';
import 'package:stowa/l10n/app_language.dart';
import 'package:stowa/services/ai_client.dart';

/// Защищённое хранилище, которое не отвечает.
class _BrokenKeyStore implements KeyStore {
  @override
  Future<String?> read() async => throw StateError('Keystore is busy');

  @override
  Future<void> write(String? value) async => throw StateError('Keystore is busy');
}

void main() {
  late SettingsRepository settings;
  late MemoryKeyStore keys;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    keys = MemoryKeyStore();
    settings = SettingsRepository(await SharedPreferences.getInstance(), keys);
    // поставщику по умолчанию уже разрешено; согласие отдельно — ai_consent_test.dart
    await settings.saveConsent('openrouter.ai');
  });

  test('по умолчанию OpenRouter, бесплатная модель, ключа нет, разбор не идёт', () {
    final ai = settings.ai;
    expect(ai.baseUrl, defaultAiBaseUrl);
    expect(ai.sortModel, defaultSortModel);
    expect(ai.hasKey, isFalse);
    expect(ai.active, isFalse);
  });

  test('ключ хранится отдельно, в настройках только отметка, что он есть', () async {
    await settings.saveKey('  sk-or-123  ');
    expect(await settings.readKey(), 'sk-or-123');
    expect(keys.value, 'sk-or-123');
    expect(settings.ai.hasKey, isTrue);
    await settings.saveKey('');
    expect(settings.ai.hasKey, isFalse);
    expect(keys.value, isNull);
  });

  test('пауза держится до смены ключа', () async {
    await settings.saveKey('sk-old');
    await settings.pause('401');
    expect(settings.ai.active, isFalse);
    await settings.saveKey('sk-new');
    expect(settings.ai.paused, isFalse);
    expect(settings.ai.active, isTrue);
  });

  test('ключ пропал с телефона: разбор на паузе и не «Задан»; нашёлся — пошёл сам', () async {
    await settings.saveKey('sk-ant-good');
    keys.value = null;
    expect(await settings.keyForRequest(), isNull);
    expect((settings.ai.keyLost, settings.ai.active, settings.ai.stalled), (true, false, true));

    keys.value = 'sk-ant-good';
    expect(await settings.keyForRequest(), 'sk-ant-good');
    expect((settings.ai.keyLost, settings.ai.active), (false, true));

    keys.value = null;
    await settings.keyForRequest();
    await settings.saveKey('sk-ant-new');
    expect((settings.ai.keyLost, settings.ai.active), (false, true));
  });

  test('хранилище не ответило — ключа сейчас нет, но пропавшим он не считается', () async {
    final prefs = await SharedPreferences.getInstance();
    await settings.saveKey('sk-ant-good');
    final broken = SettingsRepository(prefs, _BrokenKeyStore());
    expect(await broken.keyForRequest(), isNull);
    expect((broken.ai.keyLost, broken.ai.active), (false, true));
  });

  test('ключ не нужен: разбор выключен или на паузе — хранилище не спрашивают', () async {
    await settings.saveKey('sk-ant-good');
    keys.value = null;
    await settings.setAiEnabled(false);
    expect(await settings.keyForRequest(), isNull);
    expect(settings.ai.keyLost, isFalse);
    await settings.setAiEnabled(true);
    await settings.pause('payment');
    expect(await settings.keyForRequest(), isNull);
    expect(settings.ai.pauseReason, 'payment');
  });

  test('пополнил счёт — пауза снимается тем же ключом', () async {
    await settings.saveKey('sk-ant-good');
    await settings.pause('payment');
    await settings.retryAfter(DateTime.now().add(const Duration(minutes: 5)));
    await settings.resume();
    expect(settings.ai.paused, isFalse);
    expect(settings.ai.pauseReason, isNull);
    expect(settings.ai.retryAt, isNull);
    expect(settings.ai.active, isTrue);
    expect(await settings.readKey(), 'sk-ant-good');
  });

  test('разбор выключается без удаления ключа и включается обратно', () async {
    await settings.saveKey('sk-ant-good');
    await settings.setAiFirst(true);
    expect(settings.ai.enabled, isTrue);
    expect(settings.ai.checkGuesses, isTrue);

    await settings.setAiEnabled(false);
    expect(settings.ai.enabled, isFalse);
    expect(settings.ai.active, isFalse);
    // выключенный разбор не копит догадки угадывателя на перепроверку
    expect(settings.ai.checkGuesses, isFalse);
    expect(settings.ai.hasKey, isTrue);
    expect(await settings.readKey(), 'sk-ant-good');

    await settings.setAiEnabled(true);
    expect(settings.ai.active, isTrue);

    // новый ключ вставляют, чтобы разбирал: выключенный разбор включается сам
    await settings.setAiEnabled(false);
    await settings.saveKey('sk-ant-new');
    expect(settings.ai.active, isTrue);
  });

  test('язык: свой выбор или как в системе', () async {
    expect(settings.language, isNull);
    await settings.setLanguage(AppLanguage.de);
    expect(settings.language, AppLanguage.de);
    await settings.setLanguage(null);
    expect(settings.language, isNull);
  });

  test('возврат: по умолчанию всё включено, вечер в 20:00, тихо с 22 до 8, сводка в воскресенье; правка сохраняется', () async {
    final defaults = settings.returns;
    expect((defaults.watchLater, defaults.onThisDay, defaults.week, defaults.shopping), (true, true, true, true));
    expect((defaults.evening, defaults.quietStart, defaults.quietEnd, defaults.weekDay), (20 * 60, 22 * 60, 8 * 60, DateTime.sunday));
    final changes = <ReturnSettings>[];
    final watching = settings.watchReturns().listen(changes.add);
    addTearDown(watching.cancel);
    await settings.setReturns(const ReturnSettings(watchLater: false, evening: 21 * 60 + 30, weekDay: DateTime.saturday));
    await pumpEventQueue();
    final saved = settings.returns;
    expect((saved.watchLater, saved.onThisDay, saved.evening, saved.weekDay), (false, true, 21 * 60 + 30, DateTime.saturday));
    expect(changes.last, saved);
    expect(settings.returnsAsked, isFalse);
    await settings.setReturnsAsked();
    expect(settings.returnsAsked, isTrue);
  });

  test('при запуске по умолчанию главная; выбор сохраняется', () async {
    expect(settings.startScreen, StartScreen.home);
    await settings.setStartScreen(StartScreen.random);
    expect(settings.startScreen, StartScreen.random);
    expect(await settings.watchStartScreen().first, StartScreen.random);
  });

  test('оформление: по умолчанию тёмный графит; выбор и цвет сохраняются, цвет снимается', () async {
    expect(settings.appearance, const Appearance());
    const chosen = Appearance(choice: ThemeChoice.byTime, seed: 0xFF92BFFF, vibrant: false, wallpaper: true, amoled: true, darkFrom: 22 * 60 + 30, lightFrom: 6 * 60);
    await settings.setAppearance(chosen);
    expect(settings.appearance, chosen);
    expect(await settings.watchAppearance().first, chosen);
    await settings.setAppearance(chosen.copyWith(seed: () => null));
    expect(settings.appearance.seed, isNull);
    expect(settings.appearance.choice, ThemeChoice.byTime);
  });

  test('«Под рукой»: по умолчанию выключено; выбор пишется в prefs edge_* и приходит потоком', () async {
    expect(settings.edge, const EdgeSettings());
    const chosen = EdgeSettings(enabled: true, side: EdgeSide.left, height: 70, size: SpineSize.large, alpha: 60, hideInFullscreen: false);
    final seen = <EdgeSettings>[];
    final subscription = settings.watchEdge().listen(seen.add);
    await Future<void>.delayed(Duration.zero);
    await settings.setEdge(chosen);
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(settings.edge, chosen);
    expect(seen, [const EdgeSettings(), chosen]);
    // Kotlin читает те же ключи: целые и строки, без дробных
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('edge_height'), 70);
    expect(prefs.getString('edge_side'), 'left');
  });

  test('изменения приходят потоком', () async {
    final seen = <bool>[];
    final subscription = settings.watchAi().listen((ai) => seen.add(ai.hasKey));
    await Future<void>.delayed(Duration.zero);
    await settings.saveKey('sk');
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(seen, [false, true]);
  });
}
