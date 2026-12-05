import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/services/pdf_export.dart';

import '../../helpers/test_app.dart';

/// Хозяин 05.12.2026: «экспорт файла как PDF 1 в 1 как из Обсидиан… и поставить сочетание клавиш».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Отчёт', body: const Value('Отчёт\nтекст'), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
  }

  testWidgets('«⋮ → Экспорт в PDF» выгружает заметку и говорит, что сохранено', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Ещё').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Экспорт в PDF'));
    await tester.pumpAndSettle();
    expect(world.pdfExports, ['a']);
    expect(find.text('PDF сохранён'), findsOneWidget);
  });

  testWidgets('Ctrl+Shift+E — PDF, Ctrl+E по-прежнему правка', (tester) async {
    await open(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(world.pdfExports, ['a']);
    expect(find.text('Готово'), findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(world.pdfExports, ['a']);
    expect(find.text('Готово'), findsOneWidget);
  });

  testWidgets('Linux без WebKitGTK — подсказка, как поставить', (tester) async {
    world.pdfOutcome = PdfOutcome.needsWebkit;
    await open(tester);
    await tester.tap(find.byTooltip('Ещё').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Экспорт в PDF'));
    await tester.pumpAndSettle();
    expect(find.textContaining('libwebkit2gtk-4.1-0'), findsOneWidget);
  });
}
