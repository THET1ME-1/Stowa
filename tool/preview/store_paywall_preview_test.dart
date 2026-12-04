// Экран покупки сборки App Store для проверки подписок Apple (`asc_subscriptions.py скриншот()`):
// касса магазина, три тарифа в долларах, «Восстановить покупку», ссылки на условия и политику.
// iPhone 6.7" (430×932 точек, ×3), по-английски, настоящие шрифты.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/store_paywall_preview_test.dart
// Картинки: build/store/subscription.png (1290×2796, для Apple) и build/store/subscription-full.png (весь экран).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stowa/core/theme/app_theme.dart';
import 'package:stowa/core/theme/palette.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/features/subscription/paywall_screen.dart';
import 'package:stowa/l10n/app_localizations.dart';
import 'package:stowa/services/billing/store_channel.dart';
import 'package:stowa/services/sync/sync_crypto.dart';
import 'package:stowa/services/sync/sync_service.dart';

import '../../test/features/subscription/paywall_test.dart' show FakeStore;
import '../../test/helpers/test_app.dart';

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  // Apple принимает снимок только размера экрана (6.7" — 1290×2796): экран прокручен до
  // тарифов, чтобы целиком были видны тарифы, кнопка, условия продления и ссылки
  for (final (name, height, scroll) in [('subscription', 932.0, 200.0), ('subscription-full', 1120.0, 0.0)]) {
    testWidgets(name, (tester) async {
      final world = TestWorld()
        ..storeChannel = StoreChannel.appstore
        ..storeBilling = FakeStore();
      addTearDown(world.dispose);
      await world.syncAccount.write(SyncAccount(email: 'review@stowa.work', token: 't', key: VaultKey.generate().bytes, vaultDb: 'stowa').toJson());
      world.syncHttp = MockClient((request) async {
        if (request.url.path == '/v1/account') return http.Response(jsonEncode({'email': 'review@stowa.work', 'active': false}), 200);
        return http.Response('', 404);
      });
      Tokens.use(StowaPalette.graphiteDark);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(430, height);
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('shot'),
          child: ProviderScope(
            overrides: world.overrides,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(StowaPalette.graphiteDark),
              locale: const Locale('en'),
              localizationsDelegates: L.localizationsDelegates,
              supportedLocales: L.supportedLocales,
              home: const PaywallScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (scroll > 0) {
        await tester.drag(find.byType(Scrollable).first, Offset(0, -scroll));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      expect(find.textContaining('19.99').evaluate().isNotEmpty || find.textContaining('19,99').evaluate().isNotEmpty, isTrue);
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/store').createSync(recursive: true);
        File('build/store/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
