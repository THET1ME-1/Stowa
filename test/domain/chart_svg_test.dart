import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/format/chart_words.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/note_blocks.dart';
import 'package:stowa/domain/note_pdf_html.dart';

// Графики на бумаге (22.12.2026): заметка с графиком печатается вместе с ним
void main() {
  final now = DateTime(2026, 12, 22);
  Measure one(DateTime at, String key, double value, {String? unit, String? group}) => Measure(itemId: 'n', key: key, value: value, unit: unit, group: group, at: at);
  final all = [
    for (var back = 300; back >= 0; back -= 6) one(now.subtract(Duration(days: back)), 'weight', 84 + back * .04 + (back % 4) * .2, unit: 'kg'),
    for (var back = 200; back >= 0; back -= 3) one(now.subtract(Duration(days: back)), 'money', 60.0 + back % 7 * 40, unit: 'MDL', group: moneyGroups[back % 5]),
    for (var back = 100; back >= 0; back -= 4) one(now.subtract(Duration(days: back)), 'workout', 30.0 + back % 5 * 12, unit: 'min', group: 'run'),
  ];

  test('четыре вида рисуются и попадают в документ PDF', () {
    final page = StringBuffer();
    for (final spec in const [
      ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg', goal: 80, lang: 'ru'),
      ChartSpec(kind: ChartKind.ring, of: 'money', lang: 'ru'),
      ChartSpec(kind: ChartKind.bars, of: 'money', lang: 'ru'),
      ChartSpec(kind: ChartKind.days, of: 'workout', lang: 'ru'),
    ]) {
      final html = notePdfBody('Отчёт', parseNoteBlocks('До\n\n${chartBlock(spec)}\n\nПосле'), image: (_) => null, chart: (spec) => chartForPrint(spec, all, now: now));
      expect(html, allOf(contains('<svg'), contains('До'), contains('После'), isNot(contains('mermaid')), isNot(contains('NaN'))), reason: spec.kind.name);
      page.write(html);
    }
    Directory('build/previews/charts').createSync(recursive: true);
    File('build/previews/charts/pdf.html').writeAsStringSync('<meta charset="utf-8"><body style="width:640px;font-family:Onest,sans-serif;background:#fff">$page');
  });

  test('записей нет — на бумаге пустого места не остаётся', () {
    expect(chartForPrint(const ChartSpec(kind: ChartKind.line, of: 'sleep', lang: 'en'), all, now: now), isNull);
  });
}
