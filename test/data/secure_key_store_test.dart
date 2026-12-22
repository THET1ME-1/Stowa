import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/settings_repository.dart';

// хозяин 22.12.2026: «почему каждое обновление мне надо заново входить в аккаунт и ИИ заполнять
// ключ?» — у flutter_secure_storage хранилище своё у каждого движка, и они стирали его друг другу
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('stowa/secrets');

  /// Своё хранилище Android: null — стёртый секрет.
  late Map<String, String?> own;
  late Set<String> legacy;
  late Map<String, PlatformException> broken;

  setUp(() {
    own = {};
    legacy = {};
    broken = {};
    FlutterSecureStorage.setMockInitialValues({});
    messenger.setMockMethodCallHandler(channel, (call) async {
      final name = (call.arguments as Map)['name'] as String;
      final value = (call.arguments as Map)['value'] as String?;
      if (broken[call.method] case final error?) throw error;
      switch (call.method) {
        case 'where':
          return own.containsKey(name) ? 'own' : (legacy.contains(name) ? 'legacy' : 'none');
        case 'read':
          return own[name];
        case 'adopt':
          return own.putIfAbsent(name, () => value);
        case 'write':
          own[name] = value;
          return null;
      }
      throw MissingPluginException();
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('на Android секрет лежит в своём хранилище, плагин не трогаем', () async {
    const store = SecureKeyStore('ai_key', true);
    expect(await store.read(), isNull);
    await store.write('sk-1');
    expect((own['ai_key'], await store.read()), ('sk-1', 'sk-1'));
    expect(await SecureKeyStore.plugin.read(key: 'ai_key'), isNull);
  });

  test('записанное прежними версиями забирается один раз; стёртое не воскресает', () async {
    FlutterSecureStorage.setMockInitialValues({'sync_account': 'вход'});
    legacy.add('sync_account');
    const store = SecureKeyStore('sync_account', true);
    expect(await store.read(), 'вход');
    expect(own['sync_account'], 'вход');
    await store.write(null);
    expect(await store.read(), isNull);
  });

  test('прежнее хранилище нельзя заставить стереть непрочитанное', () {
    final options = SecureKeyStore.plugin.aOptions.toMap();
    expect((options['resetOnError'], options['migrateOnAlgorithmChange']), ('false', 'false'));
  });

  test('Android потерял ключ: секрета нет, в отчёт — вид сбоя без содержимого', () async {
    final reports = <FlutterErrorDetails>[];
    final before = FlutterError.onError;
    FlutterError.onError = reports.add;
    addTearDown(() => FlutterError.onError = before);
    own['tg_token'] = '123:секрет';
    broken['read'] = PlatformException(code: 'lost', message: 'UnrecoverableKeyException');
    const store = SecureKeyStore('tg_token', true);
    expect(await store.read(), isNull);
    expect(await store.read(), isNull);
    FlutterError.onError = before;
    expect(reports.single.exception.toString(), 'Bad state: secret tg_token lost: UnrecoverableKeyException');
  });

  test('хранилище не ответило — ошибка, а не «секрета нет»', () async {
    own['ai_key'] = 'sk-1';
    broken['read'] = PlatformException(code: 'secrets', message: 'ProviderException');
    await expectLater(const SecureKeyStore('ai_key', true).read(), throwsA(isA<PlatformException>()));
  });

  test('на остальных системах — плагин', () async {
    const store = SecureKeyStore('ai_key', false);
    await store.write('sk-1');
    expect(await store.read(), 'sk-1');
    expect(own, isEmpty);
    await store.write(null);
    expect(await store.read(), isNull);
  });
}
