import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

/// Саня 05.12.2026: «на кнопке только H1, нету выбора 1–6»; «выделить абзацы и сделать список».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<TextEditingController> edit(WidgetTester tester, String body) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Заметка', body: Value(body), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Править'));
    await tester.pumpAndSettle();
    return tester.widget<TextField>(find.byType(TextField).last).controller!;
  }

  testWidgets('кнопка заголовка спрашивает уровень: «Заголовок 3» делает строку ###', (tester) async {
    final body = await edit(tester, 'Заметка\nПоездка');
    body.selection = const TextSelection.collapsed(offset: 10);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Заголовок'));
    await tester.pumpAndSettle();
    for (var level = 1; level <= 6; level++) {
      expect(find.text('Заголовок $level'), findsOneWidget);
    }
    expect(find.text('Обычный текст'), findsOneWidget);
    await tester.tap(find.text('Заголовок 3'));
    await tester.pumpAndSettle();
    expect(body.text, 'Заметка\n### Поездка');
  });

  testWidgets('нумерованный список на выделенные строки', (tester) async {
    final body = await edit(tester, 'хлеб\nмолоко\nяйца');
    body.selection = const TextSelection(baseOffset: 0, extentOffset: 16);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Нумерованный список'));
    await tester.pumpAndSettle();
    expect(body.text, '1. хлеб\n2. молоко\n3. яйца');
  });
}
