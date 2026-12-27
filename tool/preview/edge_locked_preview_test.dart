// Кадр полки «Под рукой» под кодом на вход: вместо пустоты сказано, почему заметок нет.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/edge_locked_preview_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart';
import 'package:stowa/data/providers.dart';
import 'package:stowa/features/edge/edge_host.dart';
import 'package:stowa/services/edge_channel.dart';
import 'package:stowa/services/privacy/privacy_service.dart';
import 'package:stowa/services/privacy/seal_crypto.dart';

import '../../test/helpers/test_app.dart';

const _locked = PrivacyLock(
  keys: LockFile(salt: [], kdf: KdfSettings(memoryKib: 256, passes: 1), publicKey: [], wrapped: []),
  appLock: true,
);

void main() {
  setUpAll(() async {
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final (name, size) in [('edge-locked', const Size(392, 850)), ('edge-locked-320', const Size(320, 568))]) {
    testWidgets(name, (tester) async {
      final world = TestWorld();
      addTearDown(world.dispose);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('shot'),
          child: ProviderScope(
            overrides: [...world.overrides, startLockProvider.overrideWithValue(_locked)],
            child: const StowaApp(locale: Locale('ru'), lockable: false, home: EdgeHost()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      world.edge.send(const EdgeOpen());
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/previews').createSync(recursive: true);
        File('build/previews/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    });
  }
}
