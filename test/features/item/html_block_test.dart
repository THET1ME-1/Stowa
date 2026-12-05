import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/code_block_view.dart';
import 'package:stowa/features/item/html_block_view.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

/// Хозяин 05.12.2026: «лабораторные у меня в Obsidian используют HTML для титульного листа».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  testWidgets('блок HTML — своим блоком; где движка браузера нет (компьютер, стенд) — исходником', (tester) async {
    const body = 'Отчёт\n<div class="a4">\n  <h1>Работа в классе</h1>\n</div>\n\n## Swagger Petstore';
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Отчёт', body: const Value(body), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
    expect(find.byType(HtmlBlockView), findsOneWidget);
    final code = tester.widget<CodeBlockView>(find.descendant(of: find.byType(HtmlBlockView), matching: find.byType(CodeBlockView)));
    expect(code.code, '<div class="a4">\n  <h1>Работа в классе</h1>\n</div>');
    expect(find.text('Swagger Petstore', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
