import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stowa/core/widgets/pointer_kind.dart' show hardwareKeyboardSeen;
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/workspace/workspace_keys.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

// Хозяин 03.12: iPad — полноценный. Палец там наравне с мышью: что делает правая кнопка,
// делает и долгое нажатие; что проявляется при наведении, без мыши видно всегда.
void main() {
  test('сторож: у каждой правой кнопки в файле есть долгое нажатие', () {
    final secondary = RegExp(r'onSecondaryTap');
    final long = RegExp(r'onLongPress');
    final missing = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.dart'))) {
      final source = file.readAsStringSync();
      final right = secondary.allMatches(source).length;
      if (right > long.allMatches(source).length) missing.add('${file.path}: правой кнопки $right, долгого нажатия ${long.allMatches(source).length}');
    }
    expect(missing, isEmpty, reason: 'действие правой кнопки без пальца недоступно на iPad');
  });

  test('на Apple подсказки клавиш значками Mac: ⌘K, а не Ctrl K', () {
    expect(shownChord('Ctrl+K', apple: true), '⌘+K');
    expect(shownChord('Ctrl+Shift+\\', apple: true), '⌘+⇧+\\');
    expect(shownChord('Ctrl+Alt+N', apple: true), '⌘+⌥+N');
    expect(shownChord('Ctrl+K', apple: false), 'Ctrl+K');
  });

  group('рабочее пространство iPad', () {
    late TestWorld world;
    setUp(() => world = TestWorld()..ios = true);
    tearDown(() => world.dispose());

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1180, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(world.app());
      await tester.pumpAndSettle();
    }

    testWidgets('подсказка «⌘K» на iPad — только после нажатия настоящей клавиши', (tester) async {
      await open(tester);
      expect(find.text('⌘K'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(find.text('⌘K'), findsWidgets);
      hardwareKeyboardSeen.value = false;
    });

    testWidgets('без мыши кнопки панели дока видны и нажимаются пальцем', (tester) async {
      await open(tester);
      final hide = find.byTooltip('Убрать панель');
      expect(hide.hitTestable(), findsWidgets);
    });

    testWidgets('цели касания мелких кнопок — от 44 точек', (tester) async {
      await open(tester);
      for (final tooltip in ['Убрать панель', 'Закрыть вкладку']) {
        final rect = tester.getRect(find.descendant(of: find.byTooltip(tooltip).first, matching: find.byType(InkResponse)).first);
        expect(rect.width, greaterThanOrEqualTo(44), reason: tooltip);
        expect(rect.height, greaterThanOrEqualTo(44), reason: tooltip);
      }
      // кнопки верхней полосы
      for (final tooltip in ['Левая панель', 'Правая панель']) {
        final rect = tester.getRect(find.descendant(of: find.byTooltip(tooltip).first, matching: find.byType(AnimatedContainer)).first);
        expect(rect.shortestSide, greaterThanOrEqualTo(44), reason: tooltip);
      }
    });

    // окно уже 2×320 точек не делится: в окне шириной 140 ничего не помещается (прогон iPad
    // 04.12 поделил 1032 точки на четыре окна, и в каждом всё вылезало за край)
    testWidgets('окно делится, только пока обе части не уже 320 точек', (tester) async {
      tester.view.physicalSize = const Size(1032, 1376);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(world.app());
      await tester.pumpAndSettle();
      final ws = WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!;
      // левый док стоит в строку: окну остаётся около 740 точек — делится один раз
      await tester.tap(find.byTooltip('Разделить вправо').first);
      await tester.pumpAndSettle();
      expect(ws.workspace.panes, hasLength(2));
      await tester.tap(find.byTooltip('Разделить вправо').last);
      await tester.pumpAndSettle();
      expect(ws.workspace.panes, hasLength(2), reason: 'третье окно было бы уже 320 точек');
      expect(find.text('Мало места для ещё одного окна'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('палец ловит границу окон полосой 24 точки, раскладка та же', (tester) async {
      await open(tester);
      final ws = WorkspaceScope.maybeOf(tester.element(find.byType(LineDock)))!;
      ws.update((workspace) => workspace.split(workspace.panes.first.id, WsAxis.row));
      await tester.pumpAndSettle();
      final band = tester.getRect(find.byKey(const ValueKey('gutter-0')));
      expect(band.width, 24);
      // тянем полосу пальцем — граница едет влево
      final before = (ws.workspace.root as WsSplit).ratios.first;
      await tester.drag(find.byKey(const ValueKey('gutter-0')), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect((ws.workspace.root as WsSplit).ratios.first, lessThan(before));
      expect(tester.takeException(), isNull);
    });

    testWidgets('долгое нажатие на заметке выбирает, правый щелчок открывает меню', (tester) async {
      final at = world.now;
      await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Купить хлеб', body: const Value('Купить хлеб'), createdAt: at, updatedAt: at));
      await open(tester);
      final card = find.byKey(const ValueKey('ws-card-a'));
      await tester.longPress(card);
      await tester.pumpAndSettle();
      expect(find.text('Выбрано: 1'), findsOneWidget);
      await tester.tap(find.byTooltip('Снять выбор'));
      await tester.pumpAndSettle();

      await tester.tap(card, buttons: kSecondaryButton, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Закрепить'), findsOneWidget);
    });
  });
}
