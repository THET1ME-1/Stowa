import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';

import '../../helpers/test_app.dart';

/// Верх главной сворачивается, стрелка над лентой возвращает назад, подписи чата выключаются.
void main() {
  late TestWorld world;
  late SettingsRepository settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'returns_asked': true, 'action_toasts': true});
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    world = TestWorld()..settings = settings;
  });
  tearDown(() => world.dispose());

  Future<void> note(String id, String title, {int hoursAgo = 0, String? folderId, SortedBy by = SortedBy.user, DateTime? pinnedAt}) async {
    final at = world.now.subtract(Duration(hours: hoursAgo));
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(
        id: id,
        kind: ItemKind.note,
        title: title,
        body: Value('$title\nстрока\nещё строка'),
        folderId: Value(folderId),
        sortedBy: Value(by),
        sortState: const Value(SortState.sorted),
        pinnedAt: Value(pinnedAt),
        createdAt: at,
        updatedAt: at,
      ),
    );
  }

  Future<void> seed({int notes = 18, bool pinned = false}) async {
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'work', name: 'Работа', icon: 'work', shape: 'cookie9'));
    for (var n = 0; n < notes; n++) {
      await note('n$n', 'Заметка $n', hoursAgo: n * 7, folderId: 'work', by: SortedBy.similar);
    }
    if (pinned) await note('pin', 'Важное', hoursAgo: 1, folderId: 'work', pinnedAt: world.now);
  }

  Future<void> open(WidgetTester tester, HomeLayout layout, {double width = 1080}) async {
    await settings.setHomeLayout(layout);
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  final jump = find.byKey(const ValueKey('feed-jump')).hitTestable();
  // текст карточки лежит одним куском с заголовком
  Finder card(String title) => find.textContaining(title, findRichText: true, skipOffstage: false);
  final unfold = find.byKey(const ValueKey('home-unfold'));

  for (final layout in HomeLayout.values) {
    testWidgets('${layout.name}: верх сворачивается и возвращается, закреплённое на месте', (tester) async {
      await seed(pinned: true);
      await open(tester, layout);
      expect(find.byTooltip('Настройки'), findsOneWidget);
      expect(find.byKey(const ValueKey('day-carousel')), findsOneWidget);
      expect(unfold, findsNothing);

      await tester.tap(find.byTooltip('Свернуть верх'));
      await tester.pumpAndSettle();
      // ни имени, ни кнопок, ни папок, ни дней
      expect(find.byKey(const ValueKey('home-vault')), findsNothing);
      for (final button in ['Настройки', 'Свернуть верх']) {
        expect(find.byTooltip(button), findsNothing);
      }
      expect(find.byKey(const ValueKey('day-carousel')), findsNothing);
      expect(card('Важное').hitTestable(), findsWidgets);
      expect(settings.homeTopFolded, isTrue);
      expect(tester.takeException(), isNull);

      await tester.tap(unfold);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Настройки'), findsOneWidget);
      expect(find.byKey(const ValueKey('day-carousel')), findsOneWidget);
      expect(unfold, findsNothing);
      expect(settings.homeTopFolded, isFalse);
    });
  }

  testWidgets('свёрнутый верх помнится: при запуске он уже свёрнут, без хода', (tester) async {
    await seed();
    await settings.setHomeTopFolded(true);
    await open(tester, HomeLayout.chat);
    expect(find.byTooltip('Настройки'), findsNothing);
    // закреплённых нет — вернуть верх полоской
    expect(unfold.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('свёрнутый верх не мешает подгружать старые заметки', (tester) async {
    await seed(notes: 40);
    await settings.setHomeTopFolded(true);
    await open(tester, HomeLayout.chat);
    expect(card('Заметка 39'), findsNothing);
    for (var step = 0; step < 6; step++) {
      await tester.fling(find.byType(CustomScrollView), const Offset(0, 900), 4000);
      await tester.pumpAndSettle();
    }
    expect(card('Заметка 39'), findsWidgets);
  });

  testWidgets('узкий телефон: шапка со стрелкой помещается', (tester) async {
    await seed();
    await open(tester, HomeLayout.chat, width: 320 * 2.75);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Свернуть верх'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('чат: листаешь вверх — стрелка вниз ведёт к новым, листаешь вниз — вверх, к старым', (tester) async {
    await seed();
    await open(tester, HomeLayout.chat);
    expect(jump, findsNothing);

    final feed = find.byType(CustomScrollView);
    final position = tester.state<ScrollableState>(find.descendant(of: feed, matching: find.byType(Scrollable)).first).position;
    await tester.drag(feed, const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(jump, findsOneWidget);
    expect(find.byTooltip('К новым заметкам'), findsOneWidget);

    await tester.tap(jump);
    await tester.pumpAndSettle();
    expect(position.pixels, 0);
    expect(jump, findsNothing);

    // ушли далеко вверх и пошли обратно: стрелка поворачивается
    await tester.drag(feed, const Offset(0, 900));
    await tester.pumpAndSettle();
    await tester.drag(feed, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(find.byTooltip('К старым заметкам'), findsOneWidget);
    await tester.tap(jump);
    await tester.pumpAndSettle();
    expect(position.pixels, position.maxScrollExtent);
    expect(jump, findsNothing);
  });

  testWidgets('стикеры: листаешь вниз — стрелка вверх, к новым', (tester) async {
    await seed(notes: 20);
    await open(tester, HomeLayout.stickers);
    final feed = find.byType(CustomScrollView);
    final position = tester.state<ScrollableState>(find.descendant(of: feed, matching: find.byType(Scrollable)).first).position;
    await tester.drag(feed, const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.byTooltip('К новым заметкам'), findsOneWidget);
    await tester.tap(jump);
    await tester.pumpAndSettle();
    expect(position.pixels, 0);
  });

  testWidgets('подписи под заметками в чате выключаются', (tester) async {
    await seed(notes: 2);
    await open(tester, HomeLayout.chat);
    expect(find.text('Положила в «Работа»: похоже на прошлые'), findsNWidgets(2));
    await settings.setChatReplies(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Положила в'), findsNothing);
    // сами заметки и метка папки на них остаются
    expect(card('Заметка 0'), findsWidgets);
  });
}
