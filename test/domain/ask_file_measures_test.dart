import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/document_text.dart';
import 'package:stowa/domain/measures.dart';

// Значения из файла в поручении: PDF с таблицей читается, а строки, которыми модель
// переносит их в заметку с графиком, становятся точками своих дней.
void main() {
  test('таблица в PDF читается с датами и числами', () async {
    final font = pw.Font.ttf((await File('assets/fonts/Onest.ttf').readAsBytes()).buffer.asByteData());
    final document = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.TableHelper.fromTextArray(
            cellStyle: pw.TextStyle(font: font),
            headerStyle: pw.TextStyle(font: font),
            data: const [
              ['Дата', 'Вес, кг'],
              ['01.12.2026', '70,4'],
              ['08.12.2026', '69,8'],
            ],
          ),
        ),
      );
    final text = documentText(await document.save(), name: 'вес.pdf').map((part) => part.text).join('\n');
    expect(text, contains('01.12.2026'));
    expect(text, contains('70,4'));
    expect(text.indexOf('70,4'), lessThan(text.indexOf('08.12.2026')));
  });

  // именно так модель просят писать строки: дата, название, двоеточие, число
  test('строки «дата название: число» под графиком — точки своих дней', () {
    final body =
        '${chartBlock(const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg'))}\n\n- 01.12.2026 Вес: 70,4 кг\n- 08.12.2026 Вес: 69,8 кг\n- 09.12.2026 Настроение: 7\n- 10.12.2026 Такси: 120 лей';
    final found = measuresOf(itemId: 'chart', title: 'Вес', body: body, written: DateTime(2026, 12, 22));
    final weight = found.where((one) => one.key == 'weight' && !one.goal).toList();
    expect([for (final one in weight) one.value], [70.4, 69.8]);
    expect([for (final one in weight) one.at], [DateTime(2026, 12), DateTime(2026, 12, 8)]);
    final mood = found.singleWhere((one) => one.key.startsWith('x:'));
    expect((mood.value, mood.at), (7, DateTime(2026, 12, 9)));
    final taxi = found.singleWhere((one) => one.key == 'money');
    expect((taxi.value, taxi.at), (120, DateTime(2026, 12, 10)));
  });
}
