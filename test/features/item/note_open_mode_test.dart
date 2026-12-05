import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart' show NoteOpenMode;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';

import '../../helpers/test_app.dart';

/// Саня 05.12.2026: «на пустой заметке пусть открывается редактирование, а когда заполненная
/// пусть уже как надо»; хозяин: «пункт выбора открывать все заметки в редакторе или чтении,
/// не зависимо новая или нет».
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester, {required String body, String title = 'Заметка'}) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: title, body: Value(body), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
  }

  // в правке у заметки кнопка «Готово»
  bool editing() => find.text('Готово').evaluate().isNotEmpty;

  group('по умолчанию: пустые — в правке', () {
    testWidgets('пустая заметка открывается в правке', (tester) async {
      await open(tester, body: '');
      expect(editing(), isTrue);
    });

    testWidgets('заполненная — для чтения', (tester) async {
      await open(tester, body: 'Купить хлеб');
      expect(editing(), isFalse);
    });
  });

  testWidgets('«Всегда в правке»: и заполненная открывается в правке', (tester) async {
    world.noteOpenMode = NoteOpenMode.edit;
    await open(tester, body: 'Купить хлеб');
    expect(editing(), isTrue);
  });

  testWidgets('«Всегда для чтения»: и пустая открывается для чтения', (tester) async {
    world.noteOpenMode = NoteOpenMode.read;
    await open(tester, body: '');
    expect(editing(), isFalse);
  });

  testWidgets('открыта для правки явно (заметка из связи) — в правке при любом выборе', (tester) async {
    world.noteOpenMode = NoteOpenMode.read;
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Новая', body: const Value(''), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a', startEditing: true)));
    await tester.pumpAndSettle();
    expect(editing(), isTrue);
  });
}
