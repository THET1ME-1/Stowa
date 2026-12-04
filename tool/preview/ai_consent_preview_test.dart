// Кадры окна согласия на отправку заметок поставщику ИИ с настоящими шрифтами.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/ai_consent_preview_test.dart
// Картинки ложатся в build/previews/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/core/theme/palette.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/domain/ai_providers.dart';
import 'package:stowa/features/settings/ai_consent_sheet.dart';

import '../../test/helpers/test_app.dart';

final _out = Directory('build/previews');

Future<void> _loadFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// Пустой экран, который сразу открывает окно согласия.
class _Host extends StatefulWidget {
  const _Host(this.provider);

  final AiProvider provider;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => askAiConsent(context, widget.provider, widget.provider.baseUrl));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  setUpAll(_loadFonts);
  tearDown(() => Tokens.use(StowaPalette.graphiteDark));

  for (final (width, height) in [(360.0, 780.0), (320.0, 640.0)]) {
    for (final light in [false, true]) {
      for (final locale in ['ru', 'de']) {
        testWidgets('${width.toInt()} ${light ? 'светлая' : 'тёмная'} $locale', (tester) async {
          if (light) Tokens.use(StowaPalette.graphiteLight);
          final world = TestWorld();
          addTearDown(world.dispose);
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, height);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.wrap(_Host(openRouter), locale: Locale(locale))));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            _out.createSync(recursive: true);
            File(p.join(_out.path, 'ai-consent-${width.toInt()}-${light ? 'светлая' : 'тёмная'}-$locale.png')).writeAsBytesSync(png!.buffer.asUint8List());
          });
        });
      }
    }
  }
}
