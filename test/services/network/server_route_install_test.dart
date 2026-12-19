import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/services/network/server_route.dart';

// Обход для тех, кому провайдер режет сеть Timeweb (19.12.2026). Второй адрес
// в DNS у sync.stowa.work спасал не всех: Dart берёт следующий адрес, только
// если соединение не открылось, а часть сетей соединение пускает и молчит.
void main() {
  setUp(() {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => HttpOverrides.global = null);

  test('обход ставится и берёт наш сервер', () async {
    await ServerRoute.install();
    expect(HttpOverrides.current, isA<ServerRouteOverrides>());
  });

  test('наши имена — сервер синхронизации и сайт, запасной путь — своё имя', () {
    final route = ServerRoute();
    expect(route.serves('sync.stowa.work'), isTrue);
    expect(route.serves('SYNC.stowa.work'), isTrue);
    expect(route.serves('stowa.work'), isTrue);
    expect(route.serves('api.openai.com'), isFalse);
    expect(route.spareHost, 'edge.stowa.work');
    expect(route.directHostOf('sync.stowa.work'), 'origin.stowa.work');
  });

  test('запомненный запасной путь поднимается при установке', () async {
    ServerRoute.instance = ServerRoute(
      loadSpareSince: () async => 1,
      saveSpareSince: (_) async {},
    );
    addTearDown(() => ServerRoute.instance = ServerRoute());
    await ServerRoute.install();
    expect(ServerRoute.instance.onSpare, isTrue);
  });

  test('обход ставит каждая точка входа: у движков свои глобалы', () {
    String body(String path, String start) {
      final text = File(path).readAsStringSync();
      final at = text.indexOf(start);
      expect(at, isNot(-1), reason: '$start в $path');
      return text.substring(at, text.indexOf('\n}', at));
    }

    expect(body('lib/main.dart', 'Future<void> _run('), contains('await ServerRoute.install();'));
    expect(body('lib/services/background.dart', 'void backgroundDispatcher() {'),
        contains('await ServerRoute.install();'));
    expect(body('lib/services/reminder_actions.dart', 'Future<void> reminderActionInBackground('),
        contains('await ServerRoute.install();'));
  });
}
