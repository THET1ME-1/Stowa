import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/home/note_timeline.dart';
import 'package:stowa/features/home/week_strip.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  ItemCard note(String id, {String body = '', int minutes = 0, ItemKind kind = ItemKind.note, String? url, String? thumb, String? file, String? mime}) => ItemCard(
    id: id,
    title: id,
    body: body,
    kind: kind,
    url: url,
    thumbPath: thumb,
    thumbRatio: thumb == null ? null : 0.75,
    filePath: file,
    fileMime: mime,
    folderId: null,
    sortState: SortState.sorted,
    createdAt: world.now.subtract(Duration(minutes: minutes)),
  );

  final timeline = GlobalKey<NoteTimelineState>();

  Future<ScrollController> open(WidgetTester tester, List<ItemCard> items, {double width = 360}) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      world.wrap(
        Scaffold(
          body: CustomScrollView(
            controller: scroll,
            slivers: [
              SliverToBoxAdapter(
                child: NoteTimeline(
                  key: timeline,
                  layout: HomeLayout.stickers,
                  items: items,
                  filesRoot: Directory.systemTemp,
                  now: world.now,
                  bottomInset: 150,
                  onOpen: (_) {},
                  onMove: (_) {},
                  onAct: (_) {},
                  onToggle: (_, _) {},
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 1200)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return scroll;
  }

  double leftOf(WidgetTester tester, String id) => tester.getTopLeft(find.byKey(ValueKey(id))).dx;

  testWidgets('стикеры идут в две колонки, у каждой своя высота', (tester) async {
    await open(tester, [
      note('a', body: 'коротко'),
      note('b', body: List.filled(8, 'длинная строка заметки').join('\n'), minutes: 1),
      note('c', body: 'тоже коротко', minutes: 2),
      note('d', minutes: 3),
    ]);
    final columns = {for (final id in ['a', 'b', 'c', 'd']) leftOf(tester, id)};
    expect(columns, hasLength(2));
  });

  testWidgets('одна заметка за день — во всю ширину, на обе колонки', (tester) async {
    await open(tester, [note('one', body: 'единственная за сегодня'), note('old', minutes: 2 * 24 * 60), note('older', minutes: 2 * 24 * 60 + 5)]);
    final one = tester.getSize(find.byKey(const ValueKey('one'))).width;
    final pair = tester.getSize(find.byKey(const ValueKey('old'))).width;
    expect(one, greaterThan(pair * 1.9));
  });

  testWidgets('новая заметка не перекладывает старые из колонки в колонку', (tester) async {
    final old = [
      note('b', body: List.filled(6, 'строка').join('\n'), minutes: 1),
      note('c', minutes: 2),
      note('d', body: 'текст\nещё', minutes: 3),
    ];
    await open(tester, old);
    final before = {for (final card in old) card.id: leftOf(tester, card.id)};
    await open(tester, [note('a', body: 'свежая'), ...old]);
    for (final card in old) {
      expect(leftOf(tester, card.id), before[card.id], reason: card.id);
    }
  });

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets('$width точек: ссылка, файл, голосовое, фото и длинный текст помещаются', (tester) async {
      await open(tester, width: width, [
        note('Ссылка с очень длинным названием страницы', kind: ItemKind.link, url: 'https://example.com/a/very/long/path'),
        note('Отчёт за квартал.pdf', kind: ItemKind.file, file: 'files/report.pdf', mime: 'application/pdf', minutes: 1),
        note('Голосовое', kind: ItemKind.voice, file: 'files/voice.m4a', mime: 'audio/mp4', minutes: 2),
        note('Фото', thumb: 'files/none.jpg', minutes: 3),
        note('Длинная', body: List.filled(12, 'строка длинной заметки про всё на свете').join('\n'), minutes: 4),
        note('- [ ] молоко\n- [x] хлеб\n- [ ] сыр', body: '- [ ] молоко\n- [x] хлеб\n- [ ] сыр', minutes: 5),
      ]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ось прокрутки справа: удержание у правого края — полоса, у левого — ничего', (tester) async {
    await open(tester, [for (var day = 0; day < 12; day++) note('n$day', body: 'строка\nещё', minutes: day * 24 * 60)]);
    final left = await tester.startGesture(const Offset(20, 300));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('timeline-scrubber')), findsNothing);
    await left.up();
    await tester.pumpAndSettle();

    final right = await tester.startGesture(const Offset(360 - 12, 300));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('timeline-scrubber')), findsOneWidget);
    await right.up();
    await tester.pumpAndSettle();
  });

  testWidgets('день из ленты: showDay прокручивает к нему; дня нет в ленте — false', (tester) async {
    final scroll = await open(tester, [for (var day = 0; day < 10; day++) note('n$day', body: 'строка\nещё\nи ещё', minutes: day * 24 * 60)]);
    final far = DateTime(world.now.year, world.now.month, world.now.day - 8);
    expect(timeline.currentState!.showDay(far), isTrue);
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(timeline.currentState!.showDay(DateTime(2020)), isFalse);
  });

  testWidgets('мини-календарь: семь дней, сегодня последним, капсулы по заметкам и «+N», касание называет день', (tester) async {
    tester.view.physicalSize = const Size(360, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = world.now;
    DateTime? tapped;
    await tester.pumpWidget(
      world.wrap(
        Scaffold(
          body: WeekStrip(
            now: now,
            filesRoot: Directory.systemTemp,
            onDay: (day) => tapped = day,
            marks: [
              for (var i = 0; i < 6; i++) (at: now.subtract(Duration(minutes: i)), color: const Color(0xFFF89EC1), photo: null),
              (at: now.subtract(const Duration(days: 2)), color: null, photo: null),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('+2'), findsOneWidget);
    final twoDaysAgo = DateTime(now.year, now.month, now.day - 2);
    await tester.tap(find.byKey(ValueKey('week-day-${twoDaysAgo.day}')));
    expect(tapped, twoDaysAgo);
  });
}
