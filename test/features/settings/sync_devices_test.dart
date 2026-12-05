import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stowa/features/settings/sync_devices_screen.dart';
import 'package:stowa/l10n/app_localizations.dart';
import 'package:stowa/services/sync/sync_crypto.dart';
import 'package:stowa/services/sync/sync_service.dart';

import '../../helpers/test_app.dart';

/// Хозяин 05.12.2026: «у нас есть менеджер устройств?» — где вошли в Stowa Sync и выход там,
/// где больше не пользуются.
void main() {
  late TestWorld world;
  late List<Map<String, Object?>> sessions;
  late List<String> deleted;

  setUp(() async {
    world = TestWorld();
    deleted = [];
    sessions = [
      {'id': 'aaaaaaaaaaaaaaaa', 'device': 'Xiaomi 2510ERA8BG', 'created_at': '2026-11-20T10:00:00Z', 'last_seen': '2026-12-05T09:00:00Z', 'current': true},
      {'id': 'bbbbbbbbbbbbbbbb', 'device': 'Chrome, Linux', 'created_at': '2026-11-25T10:00:00Z', 'last_seen': '2026-12-01T09:00:00Z', 'current': false},
      {'id': 'cccccccccccccccc', 'device': 'iPad Pro', 'created_at': '2026-11-26T10:00:00Z', 'last_seen': '2026-11-28T09:00:00Z', 'current': false},
    ];
    await world.syncAccount.write(SyncAccount(email: 'me@x.io', token: 't1', key: VaultKey.generate().bytes, vaultDb: 'stowa').toJson());
    world.syncHttp = MockClient((request) async {
      final path = request.url.path;
      if (path == '/v1/sessions' && request.method == 'GET') {
        return http.Response(jsonEncode({'sessions': sessions}), 200, headers: {'content-type': 'application/json'});
      }
      if (path.startsWith('/v1/sessions/') && request.method == 'DELETE') {
        final id = path.split('/').last;
        deleted.add(id);
        sessions.removeWhere((one) => one['id'] == id);
        return http.Response('', 204);
      }
      if (path == '/v1/sessions' && request.method == 'DELETE') {
        deleted.add('others');
        sessions.removeWhere((one) => one['current'] != true);
        return http.Response('', 204);
      }
      if (path == '/v1/account') return http.Response('{"email":"me@x.io","active":true}', 200);
      return http.Response('', 404);
    });
  });

  tearDown(() => world.dispose());

  Future<L> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const SyncDevicesScreen()));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    return L.of(tester.element(find.byType(SyncDevicesScreen)));
  }

  testWidgets('входы списком: это устройство подписано, остальные — когда были в сети', (tester) async {
    final l = await open(tester);
    expect(find.text('Xiaomi 2510ERA8BG'), findsOneWidget);
    expect(find.text('Chrome, Linux'), findsOneWidget);
    expect(find.text('iPad Pro'), findsOneWidget);
    expect(find.text(l.syncDeviceThis), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('выйти на одном устройстве — уходит запрос на него, из списка оно пропадает', (tester) async {
    final l = await open(tester);
    await tester.tap(find.text('Chrome, Linux'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.syncDeviceSignOut));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(deleted, ['bbbbbbbbbbbbbbbb']);
    // заголовок листа уходит вместе с его анимацией
    await tester.pumpAndSettle();
    expect(find.text('Chrome, Linux'), findsNothing);
    expect(find.text('iPad Pro'), findsOneWidget);
  });

  testWidgets('на этом устройстве выйти отсюда нельзя — касание ничего не шлёт', (tester) async {
    await open(tester);
    await tester.tap(find.text('Xiaomi 2510ERA8BG'));
    await tester.pumpAndSettle();
    expect(deleted, isEmpty);
  });

  testWidgets('«выйти на всех, кроме этого» — после подтверждения остаётся только это устройство', (tester) async {
    final l = await open(tester);
    await tester.tap(find.text(l.syncDevicesSignOutOthers));
    await tester.pumpAndSettle();
    // подтверждение — тем же пунктом в листе
    await tester.tap(find.text(l.syncDevicesSignOutOthers).last);
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(deleted, ['others']);
    expect(find.text('Chrome, Linux'), findsNothing);
    expect(find.text('iPad Pro'), findsNothing);
    expect(find.text('Xiaomi 2510ERA8BG'), findsOneWidget);
  });
}
