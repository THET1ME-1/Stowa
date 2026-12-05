import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

/// Саня 05.12.2026: «нет возможности красить выделенный текст в разные цвета, выделить фон,
/// нет маркера на ==слово==».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester, String body) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Заметка', body: Value(body), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
  }

  TextSpan? spanOf(WidgetTester tester, String text) {
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      TextSpan? hit;
      rich.text.visitChildren((span) {
        if (span is TextSpan && span.text == text) {
          hit = span;
          return false;
        }
        return true;
      });
      if (hit != null) return hit;
    }
    return null;
  }

  testWidgets('в чтении: тегов не видно, цветной кусок цветом, маркер подложкой', (tester) async {
    await open(tester, 'Заметка\nКупить <span style="color:#FFA098">хлеб</span> и ==молоко==');
    expect(find.textContaining('<span', findRichText: true), findsNothing);
    expect(find.textContaining('==', findRichText: true), findsNothing);
    expect(spanOf(tester, 'хлеб')!.style!.color, const Color(0xFFFFA098));
    expect(spanOf(tester, 'молоко')!.style!.backgroundColor, isNotNull);
  });

  testWidgets('в правке: выделил слово, «Цвет текста» → круг цвета — слово в цвете', (tester) async {
    await open(tester, 'Заметка\nКупить хлеб');
    await tester.tap(find.byTooltip('Править'));
    await tester.pumpAndSettle();
    final body = tester.widget<TextField>(find.byType(TextField).last).controller!;
    final at = body.text.indexOf('хлеб');
    body.selection = TextSelection(baseOffset: at, extentOffset: at + 4);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Цвет текста'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('text-color-#92BFFF')));
    await tester.pumpAndSettle();
    expect(body.text, 'Заметка\nКупить <span style="color:#92BFFF">хлеб</span>');
    // маркер: жёлтый — простой ==…==
    final again = body.text.indexOf('хлеб');
    body.selection = TextSelection(baseOffset: again, extentOffset: again + 4);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Маркер'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('text-color-#FEC766')));
    await tester.pumpAndSettle();
    expect(body.text, 'Заметка\nКупить <span style="color:#92BFFF">==хлеб==</span>');
  });

  testWidgets('выравнивание: «По центру» оборачивает строку, в чтении она по центру', (tester) async {
    await open(tester, 'Заметка\nТитульный лист');
    await tester.tap(find.byTooltip('Править'));
    await tester.pumpAndSettle();
    final body = tester.widget<TextField>(find.byType(TextField).last).controller!;
    body.selection = TextSelection.collapsed(offset: body.text.length - 2);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Выравнивание'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Выравнивание'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('По центру'));
    await tester.pumpAndSettle();
    expect(body.text, 'Заметка\n<p align="center">Титульный лист</p>');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    final line = tester.widget<RichText>(find.byWidgetPredicate((widget) => widget is RichText && widget.text.toPlainText() == 'Титульный лист'));
    expect(line.textAlign, TextAlign.center);
  });
}
