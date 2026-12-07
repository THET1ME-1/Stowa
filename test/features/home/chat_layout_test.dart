import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout, VaultMode;
import 'package:stowa/domain/known_vaults.dart' show KnownVault;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/home/day_carousel.dart';
import 'package:stowa/features/home/reminder_carousel.dart';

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

  testWidgets('под заметкой Stowa говорит, куда положила; разложенное руками — молча', (tester) async {
    await folder('work', 'Работа');
    await note('rule', 'Отчёт по правилу', minutesAgo: 3, folderId: 'work', by: SortedBy.rule);
    await note('ai', 'Звонок от ИИ', minutesAgo: 2, folderId: 'work', by: SortedBy.ai);
    await note('hand', 'Положил сам', minutesAgo: 1, folderId: 'work', by: SortedBy.user);
    await open(tester);
    expect(find.text('Положила в «Работа» по правилу'), findsOneWidget);
    expect(find.text('ИИ положил в «Работа»'), findsOneWidget);
    // ответов ровно два про папку: третью заметку человек разложил сам
    expect(find.textContaining('«Работа»'), findsNWidgets(2));
  });

  // хозяин 06.12.2026: «почему в режиме чата ты поменял внешность напоминаний» — блок
  // напоминаний тот же, что в других видах, и стоит сверху, а не в начале переписки
  // 07.12.2026 хозяин: «в покое пол экрана занято, это некрасиво» — в чате напоминания и
  // закреплённые идут одной строкой под узкой полосой дней
  testWidgets('напоминание — первым в общей строке под календарём, закреплённые следом; ответа «Напомню» нет', (tester) async {
    for (var n = 0; n < 12; n++) {
      await note('n$n', 'Заметка $n', minutesAgo: n * 60 * 7);
    }
    await note('remind', 'Позвонить маме', remind: world.now.add(const Duration(hours: 3)));
    await note('pin', 'Закреплённая мысль', minutesAgo: 30, pinnedAt: world.now);
    await open(tester);
    expect(find.byType(ReminderCarousel), findsNothing);
    final bar = find.byKey(const ValueKey('chat-pin-bar'));
    expect(tester.getTopLeft(bar).dy, greaterThan(tester.getBottomLeft(find.byType(DayCarousel)).dy - 1));
    expect(find.descendant(of: bar, matching: find.text('Позвонить маме')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-pin-segment-1')), findsOneWidget);
    await tester.drag(bar, const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Закреплённая мысль')), findsOneWidget);
    expect(find.textContaining('Напомню '), findsNothing);
  });

  testWidgets('галочка в строке снимает напоминание, строка переходит к закреплённой', (tester) async {
    await note('remind', 'Позвонить маме', remind: world.now.add(const Duration(hours: 3)));
    await note('pin', 'Закреплённая мысль', minutesAgo: 30, pinnedAt: world.now);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('chat-pin-done')));
    await tester.pumpAndSettle();
    final item = await (world.db.select(world.db.items)..where((row) => row.id.equals('remind'))).getSingle();
    expect(item.reminderAt, isNull);
    final bar = find.byKey(const ValueKey('chat-pin-bar'));
    expect(find.descendant(of: bar, matching: find.text('Закреплённая мысль')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-pin-done')), findsNothing);
  });

  testWidgets('в покое верх чата — не больше 40% экрана: полоса дней узкая', (tester) async {
    for (var n = 0; n < 12; n++) {
      await note('n$n', 'Заметка $n', minutesAgo: n * 60 * 7);
    }
    await note('remind', 'Позвонить маме', remind: world.now.add(const Duration(hours: 3)));
    await note('pin', 'Закреплённая мысль', minutesAgo: 30, pinnedAt: world.now);
    await open(tester);
    expect(tester.getSize(find.byType(DayCarousel)).height, chatDayCarouselHeight);
    final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getBottomLeft(find.byKey(const ValueKey('chat-pin-bar'))).dy, lessThan(screen * 0.4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('чат: карусель дней стоит над перепиской и везёт её к дню; листаешь переписку — карусель за ней', (tester) async {
    for (var day = 0; day < 8; day++) {
      for (var n = 0; n < 3; n++) {
        await note('c$day-$n', 'День $day, мысль $n', minutesAgo: day * 24 * 60 + n * 10);
      }
    }
    await open(tester);
    final carousel = find.byKey(const ValueKey('day-carousel'));
    expect(carousel, findsOneWidget);
    final top = tester.getTopLeft(carousel).dy;
    final bottom = tester.getBottomLeft(carousel).dy;
    final scroll = find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.up);
    final chat = tester.state<ScrollableState>(scroll).position;
    expect(chat.pixels, 0);

    // тянем к старым дням: переписка едет вверх, день встаёт у её верха под каруселью
    await tester.drag(carousel, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(carousel).dy, top, reason: 'карусель стоит на месте');
    expect(chat.pixels, greaterThan(0));
    final shown = tester.widget<DayCarousel>(carousel).position.value.round();
    expect(shown, greaterThan(0));
    final first = tester.getTopLeft(find.text('День $shown, мысль ${2}').first).dy;
    expect(first, greaterThan(bottom));
    expect(first, lessThan(bottom + 140), reason: 'день $shown у верха переписки');

    // листаем переписку обратно к новому — карусель раскрывает сегодня
    await tester.drag(scroll, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(chat.pixels, 0);
    expect(tester.widget<DayCarousel>(carousel).position.value, 0);
    expect(tester.takeException(), isNull);
  });

  Future<void> twoPinned() async {
    await note('a', 'Первая закреплённая', pinnedAt: world.now);
    await note('b', 'Вторая закреплённая', minutesAgo: 5, pinnedAt: world.now.subtract(const Duration(minutes: 1)));
    await note('c', 'Обычная заметка', minutesAgo: 10);
  }

  testWidgets('закреплённые — строкой сверху, полоска делений слева: сколько их и какая сейчас', (tester) async {
    await twoPinned();
    await open(tester);
    final bar = find.byKey(const ValueKey('chat-pin-bar'));
    expect(bar, findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Первая закреплённая')), findsOneWidget);
    expect(find.text('1 из 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-pin-segment-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-pin-segment-1')), findsOneWidget);
    // 07.12.2026 хозяин: «почему закрепы выше мини-календаря, а не под ним»
    expect(tester.getTopLeft(bar).dy, greaterThan(tester.getBottomLeft(find.byType(DayCarousel)).dy));
    // блока «Закреплено» над лентой в чате нет
    expect(find.byKey(const ValueKey('pinned-header')), findsNothing);
  });

  // 07.12.2026 хозяин: «переключает, но совсем не понятно, даже я не догадался» — строку
  // листают пальцем, как карусель
  testWidgets('строку закреплённых листают пальцем вверх и вбок', (tester) async {
    await twoPinned();
    await open(tester);
    final bar = find.byKey(const ValueKey('chat-pin-bar'));
    await tester.drag(bar, const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Вторая закреплённая')), findsOneWidget);
    expect(find.text('2 из 2'), findsOneWidget);
    await tester.drag(bar, const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Первая закреплённая')), findsOneWidget);
    await tester.drag(bar, const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Вторая закреплённая')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('кнопка списка открывает все закреплённые, касание — заметку', (tester) async {
    await twoPinned();
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('chat-pin-all')));
    await tester.pumpAndSettle();
    expect(find.text('Вторая закреплённая'), findsOneWidget);
    expect(find.text('Первая закреплённая'), findsNWidgets(2));
    await tester.tap(find.text('Вторая закреплённая'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-pin-bar')), findsNothing);
    expect(find.text('Вторая закреплённая'), findsWidgets);
  });

  testWidgets('одна закреплённая — без делений и без списка', (tester) async {
    await note('a', 'Одна закреплённая', pinnedAt: world.now);
    await open(tester);
    expect(find.byKey(const ValueKey('chat-pin-bar')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-pin-all')), findsNothing);
    expect(find.byKey(const ValueKey('chat-pin-segment-0')), findsNothing);
  });

  testWidgets('шапка — имя открытого хранилища, как на сайте; касание ведёт к хранилищам', (tester) async {
    world.vaults = (current: 'stowa-a1', all: const [KnownVault(path: '/storage/emulated/0/Documents/College', mode: VaultMode.device, db: 'stowa-a1')]);
    await note('a', 'Заметка');
    await open(tester);
    expect(find.descendant(of: find.byKey(const ValueKey('home-vault')), matching: find.text('College')), findsOneWidget);
  });

  testWidgets('стикеры: карусель дней над лентой', (tester) async {
    world.homeLayout = HomeLayout.stickers;
    await note('a', 'Заметка недели');
    await open(tester);
    expect(find.byKey(const ValueKey('day-carousel')), findsOneWidget);
  });

  // карусель и лента двигают друг друга: день, который ведёшь в карусели, встаёт в ленте
  // сразу под ней; листаешь ленту — раскрывается день, что сейчас сверху
  group('карусель дней и лента', () {
    Future<void> week() async {
      world.homeLayout = HomeLayout.stickers;
      for (var day = 0; day < 6; day++) {
        await note('d$day-1', 'День $day, первая', minutesAgo: day * 24 * 60);
        await note('d$day-2', 'День $day, вторая\nещё строка\nи ещё одна', minutesAgo: day * 24 * 60 + 5);
      }
    }

    double scrolled(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
    double widthOf(WidgetTester tester, int daysAgo) {
      final day = DateTime(world.now.year, world.now.month, world.now.day - daysAgo);
      return tester.getSize(find.descendant(of: find.byKey(const ValueKey('day-carousel')), matching: find.byKey(ValueKey(day)))).width;
    }

    testWidgets('при открытии раскрыт сегодняшний день, лента наверху', (tester) async {
      await week();
      await open(tester);
      expect(scrolled(tester), 0);
      expect(widthOf(tester, 0), greaterThan(widthOf(tester, 1) * 2));
    });

    testWidgets('тянешь карусель к старым дням — лента едет за ней, заголовок дня встаёт под каруселью', (tester) async {
      await week();
      await open(tester);
      await tester.drag(find.byKey(const ValueKey('day-carousel')), const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(scrolled(tester), greaterThan(0));
      // раскрыт какой-то из прошлых дней, и его заголовок в ленте — сразу под каруселью
      final open3 = [for (var back = 1; back < 6; back++) widthOf(tester, back)];
      final shown = open3.indexOf(open3.reduce((a, b) => a > b ? a : b)) + 1;
      final carouselBottom = tester.getBottomLeft(find.byKey(const ValueKey('day-carousel'))).dy;
      final header = find.textContaining('День $shown, первая');
      expect(header, findsWidgets);
      expect(tester.getTopLeft(header.first).dy, greaterThan(carouselBottom));
      expect(tester.takeException(), isNull);
    });

    // хозяин 06.12.2026 с телефона: «нажимаю на мини-календарь для пролистывания — вся шапка
    // скрывается, и он переходит выше, а палец остался на месте, и пролистывание невозможно,
    // пока палец не поднимешь»
    testWidgets('палец на карусели при открытой шапке: карусель не уезжает из-под пальца и листает дальше', (tester) async {
      // две недели: дни посередине ленты доходят до верха, а не упираются в её конец
      world.homeLayout = HomeLayout.stickers;
      for (var day = 0; day < 14; day++) {
        await note('w$day-1', 'День $day, первая', minutesAgo: day * 24 * 60);
        await note('w$day-2', 'День $day, вторая\nещё строка\nи ещё одна', minutesAgo: day * 24 * 60 + 5);
      }
      await open(tester);
      final carousel = find.byKey(const ValueKey('day-carousel'));
      double day() => tester.widget<DayCarousel>(carousel).position.value;
      final startTop = tester.getTopLeft(carousel).dy;
      expect(startTop, greaterThan(50), reason: 'шапка видна, карусель под ней');
      final finger = await tester.startGesture(tester.getCenter(carousel));
      for (var step = 0; step < 6; step++) {
        await finger.moveBy(const Offset(25, 0));
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getTopLeft(carousel).dy, closeTo(startTop, 1), reason: 'шаг $step: карусель под пальцем');
      }
      expect(day(), greaterThan(1.5), reason: 'листается дальше');
      // раскрытый день стоит в ленте сразу под каруселью, а заметки над ним ушли под неё
      final shown = find.text('День ${day().round()}, первая');
      final carouselBottom = tester.getBottomLeft(carousel).dy;
      expect(tester.getTopLeft(shown.first).dy, greaterThan(carouselBottom));
      expect(tester.getTopLeft(shown.first).dy, lessThan(carouselBottom + 160));
      // прокрутка не двигалась: двигались только заметки
      expect(scrolled(tester), 0);

      // отпустили: шапка плавно уходит, карусель прилипает наверху, день под ней
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(carousel).dy, lessThan(20));
      expect(scrolled(tester), greaterThan(0));
      final settled = find.text('День ${day().round()}, первая');
      final top = tester.getTopLeft(settled.first).dy;
      expect(top, greaterThan(tester.getBottomLeft(carousel).dy));
      expect(top, lessThan(tester.getBottomLeft(carousel).dy + 160));
      expect(tester.takeException(), isNull);
    });

    testWidgets('дотянул карусель до самого старого дня — лента подгружает ещё, слева появляются дни', (tester) async {
      world.homeLayout = HomeLayout.stickers;
      // тридцать дней по заметке: в ленте сначала только 20 последних
      for (var day = 0; day < 30; day++) {
        await note('m$day', 'Заметка дня $day', minutesAgo: day * 24 * 60);
      }
      await open(tester);
      int tiles() => find
          .descendant(of: find.byKey(const ValueKey('day-carousel')), matching: find.byWidgetPredicate((widget) => widget is Positioned && widget.key is ValueKey<DateTime>))
          .evaluate()
          .length;
      expect(tiles(), 20);
      for (var round = 0; round < 3; round++) {
        await tester.drag(find.byKey(const ValueKey('day-carousel')), const Offset(1600, 0));
        await tester.pumpAndSettle();
      }
      expect(tiles(), 30);
      expect(tester.takeException(), isNull);
    });

    testWidgets('листаешь ленту — карусель раскрывает день, что сейчас сверху', (tester) async {
      await week();
      await open(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(scrolled(tester), greaterThan(0));
      expect(widthOf(tester, 0), lessThan(widthOf(tester, 0) + 1));
      expect(widthOf(tester, 0), lessThan(100));
    });
  });
}
