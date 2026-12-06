import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/home/day_carousel.dart';
import 'package:stowa/features/workspace/workspace_home.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

// хозяин 06.12.2026: карусель дней на сайте — «отдельным блоком, который тоже можно
// перемещать как все вкладки, ставить горизонтально и вертикально»
void main() {
  group('раскладка', () {
    test('календарь встаёт своим узким окном справа от окна с фокусом, второй раз — фокус туда', () {
      final ws = Workspace.initial();
      final home = ws.focusedId;
      ws.openBeside(const WsTab.calendar());
      final split = ws.root as WsSplit;
      expect(split.axis, WsAxis.row);
      expect(split.ratios.last, closeTo(0.24, 0.001));
      final calendar = ws.focusedId;
      expect(calendar, isNot(home));
      ws.focus(home);
      ws.openBeside(const WsTab.calendar());
      expect(ws.focusedId, calendar);
      expect(ws.panes, hasLength(2));
    });

    test('рядом с двумя окнами в ряд — берёт долю у того, рядом с которым встал', () {
      final ws = Workspace.initial();
      final first = ws.focusedId;
      ws.split(first, WsAxis.row);
      ws.focus(first);
      ws.openBeside(const WsTab.calendar());
      final split = ws.root as WsSplit;
      expect(split.children, hasLength(3));
      expect(split.ratios.reduce((a, b) => a + b), closeTo(1, 0.001));
      expect(split.ratios[1], closeTo(0.12, 0.001));
    });
  });

  group('вкладка «Календарь» и лента главной', () {
    late TestWorld world;
    setUp(() => world = TestWorld());
    tearDown(() => world.dispose());

    Future<void> week() async {
      for (var day = 0; day < 6; day++) {
        for (var n = 0; n < 3; n++) {
          final at = world.now.subtract(Duration(days: day, minutes: n));
          await world.db.into(world.db.items).insert(
            ItemsCompanion.insert(
              id: 'd$day-$n',
              kind: ItemKind.note,
              title: 'День $day, заметка $n',
              body: Value('День $day, заметка $n\nещё строка'),
              sortState: const Value(SortState.sorted),
              createdAt: at,
              updatedAt: at,
            ),
          );
        }
      }
    }

    Future<WorkspaceController> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(world.app());
      await tester.pumpAndSettle();
      return WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!;
    }

    double feedScroll(WidgetTester tester) =>
        tester.state<ScrollableState>(find.descendant(of: find.byType(WorkspaceHome), matching: find.byType(Scrollable)).first).position.pixels;

    double tileHeight(WidgetTester tester, int daysAgo) {
      final day = DateTime(world.now.year, world.now.month, world.now.day - daysAgo);
      return tester.getSize(find.descendant(of: find.byKey(const ValueKey('desk-calendar')), matching: find.byKey(ValueKey(day)))).height;
    }

    testWidgets('«Календарь» в разделах открывает его колонной рядом с лентой', (tester) async {
      await week();
      await open(tester);
      await tester.tap(find.text('Календарь').first);
      await tester.pumpAndSettle();
      final carousel = tester.widget<DayCarousel>(find.byKey(const ValueKey('desk-calendar')));
      expect(carousel.axis, Axis.vertical);
      // лента главной осталась на экране, календарь — справа от неё
      expect(find.byType(WorkspaceHome), findsOneWidget);
      expect(tester.getTopLeft(find.byKey(const ValueKey('desk-calendar'))).dx, greaterThan(tester.getTopRight(find.byType(WorkspaceHome)).dx - 1));
      // сверху раскрыт сегодняшний день
      expect(tileHeight(tester, 0), greaterThan(tileHeight(tester, 1) * 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('касание дня в календаре везёт ленту главной; лента листается — календарь за ней', (tester) async {
      await week();
      final shell = await open(tester);
      shell.openBeside(const WsTab.calendar());
      await tester.pumpAndSettle();
      expect(feedScroll(tester), 0);
      final day = DateTime(world.now.year, world.now.month, world.now.day - 3);
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('desk-calendar')), matching: find.byKey(ValueKey(day))));
      await tester.pumpAndSettle();
      expect(feedScroll(tester), greaterThan(0));
      expect(tileHeight(tester, 3), greaterThan(tileHeight(tester, 0) * 2));

      await tester.drag(find.descendant(of: find.byType(WorkspaceHome), matching: find.byType(Scrollable)).first, const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(feedScroll(tester), 0);
      expect(tileHeight(tester, 0), greaterThan(tileHeight(tester, 3) * 2));
    });

    testWidgets('у окна календаря нет полосы вкладок; крестик в плашке закрывает, «Календарь» в разделах возвращает', (tester) async {
      await week();
      final shell = await open(tester);
      shell.openBeside(const WsTab.calendar());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chip-calendar:')), findsNothing);
      expect(find.byKey(const ValueKey('chip-home:')), findsOneWidget);
      // карусель начинается у самого верха окна, где у соседей полоса вкладок
      final calendarTop = tester.getTopLeft(find.byKey(const ValueKey('desk-calendar'))).dy;
      expect(calendarTop, lessThan(tester.getTopLeft(find.byType(WorkspaceHome)).dy));

      final handle = find.byKey(const ValueKey('bare-handle'));
      await tester.tap(find.descendant(of: handle, matching: find.byTooltip('Закрыть вкладку')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('desk-calendar')), findsNothing);
      expect(shell.workspace.panes, hasLength(1));

      await tester.tap(find.text('Календарь').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('desk-calendar')), findsOneWidget);
    });

    testWidgets('широкое низкое окно — полосой', (tester) async {
      await week();
      final shell = await open(tester);
      // календарь вниз под ленту: окно во всю ширину, низкое
      shell.update((ws) {
        ws.split(ws.focusedId, WsAxis.column);
        ws.replace(ws.focusedId, const WsTab.calendar());
        final split = ws.root as WsSplit;
        split.ratios
          ..[0] = 0.78
          ..[1] = 0.22;
      });
      await tester.pumpAndSettle();
      final carousel = tester.widget<DayCarousel>(find.byKey(const ValueKey('desk-calendar')));
      expect(carousel.axis, Axis.horizontal);
      expect(tester.takeException(), isNull);
    });
  });
}
