import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart' show appNavigator;
import 'package:stowa/data/hints_repository.dart';
import 'package:stowa/domain/hints.dart';
import 'package:stowa/features/composer/start_card.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld()..hints = HintsRepository.memory());
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  Future<void> stow(WidgetTester tester, String text) async {
    await type(tester, text);
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    // плашка «Закинул» уходит сама
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('«Что где» с первой карточки: знаки объяснены сразу, строка памятки пробует их на деле', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('start-guide')));
    await tester.pumpAndSettle();
    expect(find.text('Знак # ставит метку, по ней заметку легко найти.'), findsOneWidget);
    expect(find.text('Знак @ кладёт заметку в папку, новую или готовую.'), findsOneWidget);
    await tester.tap(find.text('Знак / открывает команды: список, задача, холст.'));
    await tester.pumpAndSettle();
    expect(find.text('/задача'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // в памятке все шаги разом: карточки больше не нужны
    await type(tester, '');
    expect(find.byType(StartCard), findsNothing);
  });

  testWidgets('пустая главная — шаг 1; набор прячет карточку; закинул — шаг 2', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('start-stow')), findsOneWidget);
    expect(find.text('Напиши что угодно и нажми «Закинуть».'), findsOneWidget);
    expect(find.byKey(const ValueKey('start-try')), findsNothing);
    await type(tester, 'Купить молоко');
    expect(find.byKey(const ValueKey('start-stow')), findsNothing);
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('start-search')), findsOneWidget);
  });

  // хозяин 22.12.2026: «после каждого действия снова вылезают подсказки»
  testWidgets('записал ещё, не попробовав совет, — карточка не возвращается', (tester) async {
    await open(tester);
    await stow(tester, 'Купить молоко');
    expect(find.byType(StartCard), findsOneWidget);
    for (final text in ['Позвонить маме', 'Забрать посылку', 'Полить цветы']) {
      await stow(tester, text);
      expect(find.byType(StartCard), findsNothing, reason: text);
    }
  });

  testWidgets('«Попробовать» в поиске вставляет слово из заметки, найденное засчитывает шаг', (tester) async {
    await open(tester);
    await stow(tester, 'Купить молоко');
    await tester.tap(find.byKey(const ValueKey('start-try')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Купить');
    expect(world.hints.state.done, contains(StartEvent.found));
    // стёр пример — карточка своё уже сказала
    await type(tester, '');
    expect(find.byType(StartCard), findsNothing);
  });

  testWidgets('«×» убирает знакомство насовсем: назавтра и после новых заметок тишина', (tester) async {
    var today = DateTime(2026, 12, 21, 10);
    world.hints = HintsRepository.memory(HintsState.fresh, () => today);
    await open(tester);
    await stow(tester, 'Купить молоко');
    await tester.tap(find.byKey(const ValueKey('start-skip')));
    await tester.pumpAndSettle();
    expect(find.byType(StartCard), findsNothing);
    for (final text in ['Позвонить маме', 'Забрать посылку']) {
      today = today.add(const Duration(days: 1));
      await stow(tester, text);
      expect(find.byType(StartCard), findsNothing, reason: text);
    }
    expect(world.hints.state.closed, Tip.values.toSet());
  });

  testWidgets('не закрыл — следующая карточка на первой заметке другого дня', (tester) async {
    var today = DateTime(2026, 12, 21, 10);
    world.hints = HintsRepository.memory(HintsState.fresh, () => today);
    await open(tester);
    await stow(tester, 'Купить молоко');
    await stow(tester, 'Позвонить маме');
    expect(find.byType(StartCard), findsNothing);
    today = DateTime(2026, 12, 22, 9);
    await stow(tester, 'Забрать посылку');
    expect(find.byKey(const ValueKey('start-remind')), findsOneWidget);
  });

  testWidgets('напоминание, папка через @, тег и команда засчитываются при сохранении', (tester) async {
    await open(tester);
    await stow(tester, 'Позвонить маме завтра в 10');
    await stow(tester, '#идея приложение');
    await stow(tester, '/задача купить лампу');
    // имя папки после @ бывает с пробелами: сперва «Создать», потом текст
    await type(tester, '@Покупки');
    await tester.tap(find.text('Создать').last);
    await tester.pumpAndSettle();
    await stow(tester, 'хлеб');
    expect(world.hints.state.done, containsAll(StartEvent.values.where((event) => event != StartEvent.found)));
  });

  testWidgets('«Начать знакомство заново» в настройках возвращает шаг 1 на главную', (tester) async {
    world.hints = HintsRepository.memory(HintsState.finished);
    await open(tester);
    expect(find.byKey(const ValueKey('start-stow')), findsNothing);
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    final restart = find.byKey(const ValueKey('settings-hints-restart'));
    // под настройками лежит главная со своей прокруткой: листать сам экран настроек, он сверху
    await tester.scrollUntilVisible(restart, 300, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(restart);
    await tester.pumpAndSettle();
    expect(world.hints.state.step, StartStep.stow);
    appNavigator.currentState!.popUntil((route) => route.isFirst);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Настройки'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('start-stow')), findsOneWidget);
  });

  testWidgets('выключенные подсказки — карточки нет', (tester) async {
    world.hints = HintsRepository.memory(const HintsState(off: true));
    await open(tester);
    expect(find.byKey(const ValueKey('start-stow')), findsNothing);
  });
}
