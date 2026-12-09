import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/workspace/workspace_home.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

// хозяин 06.12.2026 со снимков сайта: «последний пункт настроек не видно за инпутом»,
// «календарь… закрывает обзор инпут». Низ нижних окон занят общей строкой: всё, что
// листается, должно докручиваться так, чтобы последнее вставало над ней.
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<WorkspaceController> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    return WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!;
  }

  /// Верх полосы общей строки: у нижних окон она занимает низ на 80 точек (`_lineSpace`).
  double lineTop(WidgetTester tester, Finder area) => tester.getRect(area).bottom - 80;

  /// Докрутить всё, что листается вертикально в окне вкладки, до конца.
  Future<void> scrollAllToEnd(WidgetTester tester, Finder area) async {
    for (var round = 0; round < 3; round++) {
      for (final state in tester.stateList<ScrollableState>(find.descendant(of: area, matching: find.byType(Scrollable)))) {
        if (state.position.axis != Axis.vertical) continue;
        state.position.jumpTo(state.position.maxScrollExtent);
      }
      await tester.pumpAndSettle();
    }
  }

  /// Надписи, которые видны в окне (их верх выше низа окна), но лежат под общей строкой.
  List<String> hiddenUnderLine(WidgetTester tester, Finder area) {
    final paneBottom = tester.getRect(area).bottom;
    final line = lineTop(tester, area);
    return [
      for (final element in find.descendant(of: area, matching: find.byType(Text)).evaluate())
        if (element.renderObject case final RenderBox box when box.hasSize && box.attached)
          if (box.localToGlobal(Offset.zero) case final top when top.dy < paneBottom && top.dy + box.size.height > line + 1) (element.widget as Text).data ?? '…',
    ];
  }

  testWidgets('каждый раздел настроек и список разделов докручиваются над общей строкой', (tester) async {
    final shell = await open(tester);
    const sections = ['account', 'vault', 'sync', 'look', 'ai', 'returns', 'outside', 'order', 'data', 'import', 'notes', 'line', 'keys', 'start', 'language', 'help'];
    for (final section in sections) {
      shell.update((ws) => ws.open(WsTab.settings(section)));
      await tester.pumpAndSettle();
      // слой вкладки настроек (ключ `tab-settings…`)
      final area = find.byWidgetPredicate((widget) => widget.key is ValueKey<String> && (widget.key! as ValueKey<String>).value.startsWith('tab-settings')).first;
      await scrollAllToEnd(tester, area);
      expect(hiddenUnderLine(tester, area), isEmpty, reason: 'раздел «$section»');
    }
  });

  // хозяин 09.12 со снимка: в строке «книга», она раскрыта, а последнее предложение заметки
  // прижато к ней. Окна оставляют под строкой её настоящую высоту, а не высоту капсулы в покое
  testWidgets('строка раскрыта текстом — конец заметки докручивается над ней с зазором', (tester) async {
    final body = [for (var line = 1; line <= 60; line++) 'строка $line', 'чувстве прогресса'].join('\n');
    final at = world.now.subtract(const Duration(days: 1));
    await world.db.into(world.db.items).insert(
      ItemsCompanion.insert(id: 'long', kind: ItemKind.note, title: 'Книги и сериалы', body: Value(body), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at),
    );
    final shell = await open(tester);
    shell.open(const WsTab.item('long'));
    await tester.pumpAndSettle();
    // в покое строка — капсула; щелчок раскрывает поле
    await tester.tap(find.byKey(const ValueKey('composer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(LineDock), matching: find.byType(TextField)), 'книга');
    // щелчок в окно заметки: строка с текстом остаётся раскрытой, панель находок уходит
    await tester.tapAt(tester.getRect(find.byType(ItemScreen)).topCenter + const Offset(0, 120));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    for (var round = 0; round < 3; round++) {
      for (final state in tester.stateList<ScrollableState>(find.descendant(of: find.byType(ItemScreen), matching: find.byType(Scrollable)))) {
        if (state.position.axis == Axis.vertical) state.position.jumpTo(state.position.maxScrollExtent);
      }
      await tester.pumpAndSettle();
    }
    final last = find.textContaining('чувстве прогресса', findRichText: true).last;
    final card = tester.getRect(find.byKey(const ValueKey('composer')));
    expect(card.height, greaterThan(90), reason: 'строка раскрыта');
    expect(tester.getRect(last).bottom, lessThanOrEqualTo(card.top - 16));
  });

  testWidgets('календарь столбиком кончается над общей строкой и листается колесом мыши', (tester) async {
    for (var day = 0; day < 14; day++) {
      final at = world.now.subtract(Duration(days: day));
      await world.db.into(world.db.items).insert(
        ItemsCompanion.insert(id: 'd$day', kind: ItemKind.note, title: 'День $day', body: Value('День $day\nстрока'), sortState: const Value(SortState.sorted), createdAt: at, updatedAt: at),
      );
    }
    final shell = await open(tester);
    shell.openBeside(const WsTab.calendar());
    await tester.pumpAndSettle();
    final calendar = find.byKey(const ValueKey('desk-calendar'));
    final pane = find.byWidgetPredicate((widget) => widget.key == const ValueKey('tab-calendar:') || (widget.key is ValueKey<String> && (widget.key! as ValueKey<String>).value.startsWith('tab-calendar'))).first;
    expect(tester.getRect(calendar).bottom, lessThanOrEqualTo(lineTop(tester, pane)));

    double feed() => tester.state<ScrollableState>(find.descendant(of: find.byType(WorkspaceHome), matching: find.byType(Scrollable)).first).position.pixels;
    expect(feed(), 0);
    // два щелчка колеса вниз — два дня назад, лента едет за календарём
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    final at = tester.getCenter(calendar);
    await tester.sendEventToBinding(mouse.hover(at));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    await tester.pumpAndSettle();
    final twoDays = feed();
    expect(twoDays, greaterThan(0));
    final day = DateTime(world.now.year, world.now.month, world.now.day - 2);
    final open2 = tester.getSize(find.descendant(of: calendar, matching: find.byKey(ValueKey(day)))).height;
    expect(open2, greaterThan(100), reason: 'раскрыт позавчерашний день');
    // вверх — обратно к сегодня
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
    await tester.pumpAndSettle();
    expect(feed(), lessThan(twoDays));
  });
}
