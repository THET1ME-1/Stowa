import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout, VaultMode;
import 'package:stowa/domain/known_vaults.dart' show KnownVault;
import 'package:stowa/domain/models.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld()..homeLayout = HomeLayout.chat);
  tearDown(() => world.dispose());

  Future<void> folder(String id, String name) => world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: 'work', shape: 'cookie9'));

  Future<void> note(String id, String title, {int minutesAgo = 0, String? folderId, SortedBy by = SortedBy.none, DateTime? pinnedAt, DateTime? remind}) async {
    final at = world.now.subtract(Duration(minutes: minutesAgo));
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(
        id: id,
        kind: ItemKind.note,
        title: title,
        body: Value(title),
        folderId: Value(folderId),
        sortedBy: Value(by),
        sortState: const Value(SortState.sorted),
        pinnedAt: Value(pinnedAt),
        reminderAt: Value(remind),
        createdAt: at,
        updatedAt: at,
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  testWidgets('чат с собой: новое ниже старого, у строки ввода; день пилюлей', (tester) async {
    await note('old', 'Старая мысль', minutesAgo: 60 * 24);
    await note('new', 'Свежая мысль');
    await open(tester);
    expect(tester.getTopLeft(find.text('Свежая мысль')).dy, greaterThan(tester.getTopLeft(find.text('Старая мысль')).dy));
    expect(find.textContaining('Сегодня, '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('под заметкой Stowa говорит, куда положила и когда напомнит; разложенное руками — молча', (tester) async {
    await folder('work', 'Работа');
    await note('rule', 'Отчёт по правилу', minutesAgo: 3, folderId: 'work', by: SortedBy.rule);
    await note('ai', 'Звонок от ИИ', minutesAgo: 2, folderId: 'work', by: SortedBy.ai);
    await note('hand', 'Положил сам', minutesAgo: 1, folderId: 'work', by: SortedBy.user);
    await note('remind', 'Позвонить маме', remind: world.now.add(const Duration(hours: 3)));
    await open(tester);
    expect(find.text('Положила в «Работа» по правилу'), findsOneWidget);
    expect(find.text('ИИ положил в «Работа»'), findsOneWidget);
    expect(find.textContaining('Напомню '), findsOneWidget);
    // ответов ровно два про папку: третью заметку человек разложил сам
    expect(find.textContaining('«Работа»'), findsNWidgets(2));
  });

  testWidgets('закреплённые — строкой сверху: касание счётчика показывает следующую', (tester) async {
    await note('a', 'Первая закреплённая', pinnedAt: world.now);
    await note('b', 'Вторая закреплённая', minutesAgo: 5, pinnedAt: world.now.subtract(const Duration(minutes: 1)));
    await note('c', 'Обычная заметка', minutesAgo: 10);
    await open(tester);
    final bar = find.byKey(const ValueKey('chat-pin-bar'));
    expect(bar, findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Первая закреплённая')), findsOneWidget);
    expect(find.text('1 из 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chat-pin-next')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Вторая закреплённая')), findsOneWidget);
    expect(find.text('2 из 2'), findsOneWidget);
    // блока «Закреплено» над лентой в чате нет
    expect(find.byKey(const ValueKey('pinned-header')), findsNothing);
  });

  testWidgets('шапка — имя открытого хранилища, как на сайте; касание ведёт к хранилищам', (tester) async {
    world.vaults = (current: 'stowa-a1', all: const [KnownVault(path: '/storage/emulated/0/Documents/College', mode: VaultMode.device, db: 'stowa-a1')]);
    await note('a', 'Заметка');
    await open(tester);
    expect(find.descendant(of: find.byKey(const ValueKey('home-vault')), matching: find.text('College')), findsOneWidget);
  });

  testWidgets('стикеры по умолчанию: мини-календарь над лентой', (tester) async {
    world.homeLayout = HomeLayout.stickers;
    await note('a', 'Заметка недели');
    await open(tester);
    expect(find.byKey(const ValueKey('week-strip')), findsOneWidget);
  });
}
