// Все шесть видов графика на разных данных, с настоящими шрифтами, целиком и карточкой.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/charts_kinds_preview_test.dart
// Картинки — build/previews/chart-kinds/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stowa/core/theme/folder_palette.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/note_numbers.dart' show noteKey;
import 'package:stowa/features/charts/chart_view.dart';

import '../../test/features/charts/chart_kinds_view_test.dart' show chartStage, sampleMeasures;

// заметка со своими числами: график [noteKey] читает её строки
final _budget = '${chartBlock(const ChartSpec(kind: ChartKind.ring, of: noteKey))}\n- Аренда: 6 300 лей\n- Еда: 4 200 лей\n- Транспорт: 900 лей\n- Связь: 240 лей\n- Спорт: 650 лей';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru');
    for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
      final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  final now = DateTime(2026, 12, 22, 12);

  for (final width in [280.0, 372.0]) {
    for (final (of, color, goal) in [('weight', 'mint', 80.0), ('money', 'amber', null), ('sleep', 'blue', 8.0), ('calories', 'tangerine', null), ('mileage', 'lime', null), (noteKey, 'teal', null)]) {
      testWidgets('$of $width', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size((width + 16) * 6 + 40, 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('shot'),
            child: chartStage(
              sampleMeasures(now),
              now,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final kind in ChartKind.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: SizedBox(
                        width: width,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(28)),
                              child: ChartView(spec: ChartSpec(kind: kind, of: of, goal: goal), note: _budget, color: FolderPalette.colors[color], onChange: (_) {}),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: width / 2,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(22)),
                              child: ChartMini(spec: ChartSpec(kind: kind, of: of, goal: goal), note: _budget, color: FolderPalette.colors[color], surface: Tokens.container),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
        await tester.runAsync(() async {
          final png = await (await boundary.toImage()).toByteData(format: ui.ImageByteFormat.png);
          Directory('build/previews/chart-kinds').createSync(recursive: true);
          File('build/previews/chart-kinds/$of-${width.round()}.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  }
}
