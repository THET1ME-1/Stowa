// Живая проверка обхода на настоящей сети, без телефона.
//
//   flutter test test/services/network/server_route_live_probe.dart
//
// Имя без `_test`: в общий прогон не входит, ходит на боевой сервер.
// Основной адрес подменяется «чёрной дырой» (провайдер, который режет сервер,
// выглядит для приложения именно так: соединение молчит), запасной —
// настоящий edge.stowa.work.
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/network/server_route.dart';

/// Ответ сервера синхронизации без входа: 401 значит, что дошли до самой службы.
Future<int> _account() async {
  final client = HttpClient();
  try {
    final req = await client
        .getUrl(Uri.parse('https://sync.stowa.work/v1/account'))
        .timeout(const Duration(seconds: 30));
    final res = await req.close().timeout(const Duration(seconds: 30));
    await res.drain<void>();
    return res.statusCode;
  } finally {
    client.close(force: true);
  }
}

void _install(ServerRoute route) {
  ServerRoute.instance = route;
  HttpOverrides.global = ServerRouteOverrides();
}

void main() {
  tearDown(() => HttpOverrides.global = null);

  test('основной путь: origin.stowa.work', () async {
    final route = ServerRoute(loadSpareSince: () async => 0, saveSpareSince: (_) async {});
    _install(route);
    final watch = Stopwatch()..start();
    expect(await _account(), 401);
    debugPrint('основной: ${watch.elapsedMilliseconds} мс, onSpare=${route.onSpare}');
    expect(route.onSpare, isFalse);
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('основной заблокирован: запрос уходит на edge.stowa.work', () async {
    final route = ServerRoute(
      directHostFor: (_) => '10.255.255.1',
      loadSpareSince: () async => 0,
      saveSpareSince: (_) async {},
    );
    _install(route);
    final watch = Stopwatch()..start();
    expect(await _account(), 401);
    debugPrint('через запасной: ${watch.elapsedMilliseconds} мс, onSpare=${route.onSpare}');
    expect(route.onSpare, isTrue);
    watch.reset();
    expect(await _account(), 401);
    debugPrint('второй запрос сразу запасным: ${watch.elapsedMilliseconds} мс');
  }, timeout: const Timeout(Duration(minutes: 1)));
}
