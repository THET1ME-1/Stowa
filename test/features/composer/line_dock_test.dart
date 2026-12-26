import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/composer/line_panel.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), text);
    // поиск ждёт паузу в наборе
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  Future<void> note(String id, String title, {String body = '', String? folder, int daysAgo = 3}) async {
    final at = world.now.subtract(Duration(days: daysAgo));
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(
          id: id,
          kind: ItemKind.note,
          title: title,
          body: Value(body.isEmpty ? title : body),
          folderId: Value(folder),
          sortState: const Value(SortState.sorted),
          createdAt: at,
          updatedAt: at,
        ));
  }

  testWidgets('голая решётка объясняет себя, «Закинуть» из одного знака заметку не делает', (tester) async {
    await open(tester);
    await type(tester, '#');
    expect(find.byKey(const ValueKey('line-explain-tag')), findsOneWidget);
    expect(find.text('Набери слово: #идея, #работа'), findsOneWidget);
    expect(find.text('Закинуть'), findsNothing);
    await type(tester, '@');
    expect(find.byKey(const ValueKey('line-explain-folder')), findsOneWidget);
    await type(tester, '# ');
    expect(find.text('Закинуть'), findsNothing);
  });

  testWidgets('«[[» в строке: «]]» дописывается, над полем заметки по словам, выбор ставит заголовок', (tester) async {
    await note('beer', 'Пиво я очень люблю', body: 'и обожаю светлое');
    await note('car', 'Замена масла');
    await open(tester);
    await type(tester, 'Купить к пятнице [');
    await type(tester, 'Купить к пятнице [[');
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(line.text, 'Купить к пятнице [[]]');
    // заметки читаются из базы при первом «[[»
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wiki-suggestions')), findsOneWidget);
    line.value = const TextEditingValue(text: 'Купить к пятнице [[свет]]', selection: TextSelection.collapsed(offset: 23));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wiki-car')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('wiki-beer')));
    await tester.pumpAndSettle();
    expect(line.text, 'Купить к пятнице [[Пиво я очень люблю]]');
    expect(find.byKey(const ValueKey('wiki-suggestions')), findsNothing);
  });

  testWidgets('строка была в фокусе, открыл заметку и вернулся — фокуса и клавиатуры нет, пока сам не нажмёшь', (tester) async {
    await note('beer', 'Пиво я очень люблю');
    await open(tester);
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    // клавиатуру спрятали «назад»: на Android фокус при этом остаётся у строки
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пиво я очень люблю'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Назад').last);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText).first).focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('«[[» в строке: заметки с набранным названием нет — «Создать заметку» заводит её', (tester) async {
    await note('beer', 'Пиво я очень люблю');
    await open(tester);
    await type(tester, 'Купить [');
    await type(tester, 'Купить [[');
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    line.value = const TextEditingValue(text: 'Купить [[Дача]]', selection: TextSelection.collapsed(offset: 13));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать заметку «Дача»'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(line.text, 'Купить [[Дача]]');
    expect(await (world.db.select(world.db.items)..where((t) => t.title.equals('Дача'))).get(), hasLength(1));
  });

  testWidgets('в строке << >> -- становятся « » —', (tester) async {
    await open(tester);
    await type(tester, 'Фильм <');
    await type(tester, 'Фильм <<');
    await type(tester, 'Фильм «Солярис>');
    await type(tester, 'Фильм «Солярис>>');
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(line.text, 'Фильм «Солярис»');
    await type(tester, 'Фильм «Солярис» -');
    await type(tester, 'Фильм «Солярис» --');
    expect(line.text, 'Фильм «Солярис» —');
  });

  // хозяин 09.12: в заметке Enter продолжал список, а в строке главной — нет, ни свёрнутой, ни на весь экран
  testWidgets('Enter в строке продолжает список, галочки и номера; на пустом пункте выходит из списка', (tester) async {
    await open(tester);
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    await type(tester, '- молоко');
    await type(tester, '- молоко\n');
    expect(line.text, '- молоко\n- ');
    expect(line.selection.baseOffset, line.text.length);
    await type(tester, '- молоко\n- \n');
    expect(line.text, '- молоко\n');

    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    await type(tester, '1. позвонить');
    await type(tester, '1. позвонить\n');
    expect(line.text, '1. позвонить\n2. ');
    await type(tester, '- [x] сделано');
    await type(tester, '- [x] сделано\n');
    expect(line.text, '- [x] сделано\n- [ ] ');
  });

  testWidgets('список из строки ложится в заметку как есть и показывается списком', (tester) async {
    await open(tester);
    await type(tester, 'Купить\n- [ ] молоко\n- [ ] хлеб\n1. первое\n2. второе');
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.body, contains('- [ ] молоко\n- [ ] хлеб\n1. первое\n2. второе'));
  });

  // хозяин 09.12: выбрана «Закинуть» — Enter перенос, Ctrl+Enter отправляет; стрелками выбрал
  // найденное («Открыть») — Enter сразу открывает его
  testWidgets('компьютер: стрелкой выбрал найденное — Enter открывает, на «Закинуть» Enter не отправляет', (tester) async {
    await note('plot', 'Сюжет', body: 'Идея про книги и героев');
    await note('series', 'Сериалы', body: 'Книги и сериалы, которые держатся на атмосфере');
    await open(tester);
    await type(tester, 'книга');
    expect(find.text('Закинуть'), findsWidgets);
    expect(find.text('Открыть'), findsNothing);
    // на «Закинуть» Enter заметку не делает
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(await world.db.select(world.db.items).get(), hasLength(2));
    expect(find.byType(ItemScreen), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(find.text('Открыть'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(ItemScreen), findsOneWidget);
    expect(await world.db.select(world.db.items).get(), hasLength(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('компьютер: точное совпадение — на кнопке «Открыть», Enter открывает сразу', (tester) async {
    await note('wifi', 'Пароль от Wi-Fi', body: 'Пароль от Wi-Fi\nСеть Keenetic');
    await open(tester);
    await type(tester, 'пароль');
    expect(find.text('Открыть'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(ItemScreen), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('компьютер: на «Закинуть» Ctrl+Enter закидывает', (tester) async {
    await note('plot', 'Сюжет', body: 'Идея про книги и героев');
    await open(tester);
    await type(tester, 'книга');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();
    expect(await world.db.select(world.db.items).get(), hasLength(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  // хозяин 09.12: «разрешение просится каждый раз на сайте» — браузер спрашивал доступ к буферу,
  // потому что строка сама читала его при открытии ради подсказки ссылки
  Future<List<String>> clipboardCalls(WidgetTester tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method.startsWith('Clipboard.')) calls.add(call.method);
      if (call.method == 'Clipboard.getData') return {'text': 'https://example.com/article'};
      if (call.method == 'Clipboard.hasStrings') return {'value': true};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    return calls;
  }

  testWidgets('сайт: строка сама буфер не читает — браузер не просит разрешения', (tester) async {
    world.inBrowser = true;
    final calls = await clipboardCalls(tester);
    await open(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    // `hasStrings` здесь зовёт само поле Flutter; в браузере оно его не зовёт (_WebClipboardStatusNotifier)
    expect(calls.where((call) => call != 'Clipboard.hasStrings'), isEmpty);
    expect(find.byKey(const ValueKey('sclip')), findsNothing);
  });

  testWidgets('телефон: открыл строку — скопированная ссылка подсказкой, как раньше', (tester) async {
    final calls = await clipboardCalls(tester);
    await open(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(calls, contains('Clipboard.getData'));
    expect(find.byKey(const ValueKey('sclip')), findsOneWidget);
  });

  testWidgets('на весь экран Ctrl+Enter закидывает, как в свёрнутой строке', (tester) async {
    await open(tester);
    await type(tester, 'мысль на весь экран');
    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();
    expect(await world.db.select(world.db.items).get(), hasLength(1));
  });

  testWidgets('в тексте из нескольких строк стрелки ходят по строкам, панель — только с края', (tester) async {
    await open(tester);
    await type(tester, '- молоко\n- хлеб');
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    // курсор поднялся на первую строку
    expect(line.selection.baseOffset, lessThanOrEqualTo(8));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(line.selection.baseOffset, greaterThan(9));
  });

  testWidgets('длинный абзац перенёсся сам — стрелка вверх ходит по его строкам, а не в панель', (tester) async {
    await open(tester);
    await type(tester, List.filled(30, 'длинная мысль').join(' '));
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    final end = line.selection.baseOffset;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(line.selection.baseOffset, lessThan(end));
  });

  testWidgets('из панели стрелка вниз возвращает в текст: курсор доходит до второй строки', (tester) async {
    await open(tester);
    await type(tester, '- молоко\n- хлеб');
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    line.selection = const TextSelection.collapsed(offset: 3);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(line.selection.baseOffset, 3);
    for (var press = 0; press < 6 && line.selection.baseOffset <= 9; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(line.selection.baseOffset, greaterThan(9));
    expect(line.text, '- молоко\n- хлеб');
    expect(await world.db.select(world.db.items).get(), isEmpty);
  });

  testWidgets('тег в конце пункта и Enter: тег уходит в чип, следующий пункт начат, курсор в нём', (tester) async {
    await open(tester);
    await type(tester, '- молоко #еда');
    await type(tester, '- молоко #еда\n');
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(line.text, '- молоко\n- ');
    expect(line.selection.baseOffset, line.text.length);
    expect(find.textContaining('еда'), findsWidgets);
  });

  testWidgets('Tab в формуле в строке ведёт к следующему полю, как в заметке', (tester) async {
    await open(tester);
    await tester.showKeyboard(find.byType(TextField));
    final line = tester.widget<TextField>(find.byType(TextField)).controller!;
    line.value = const TextEditingValue(text: r'дробь $\frac{a}{}$', selection: TextSelection.collapsed(offset: 14));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(line.text, r'дробь $\frac{a}{}$');
    expect(line.selection.baseOffset, 16);
  });

  testWidgets('под замком подсказки «[[» нет: строка ничего из базы не показывает', (tester) async {
    await note('beer', 'Пиво я очень люблю');
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(Scaffold(body: Align(alignment: Alignment.bottomCenter, child: LineDock(onOpenItem: (_) {}, writeOnly: true)))));
    await tester.pumpAndSettle();
    await type(tester, 'Купить [');
    await type(tester, 'Купить [[');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Купить [[]]');
    expect(find.byKey(const ValueKey('wiki-suggestions')), findsNothing);
  });

  testWidgets('компьютер: «Открыть» мышью открывает найденное, новой заметки нет', (tester) async {
    await note('n1', 'Схема курсовой работы', body: 'Скриншоты приложения');
    await open(tester);
    await type(tester, 'Схема курсовой работы');
    expect(find.text('Открыть'), findsOneWidget);
    await tester.tap(find.text('Открыть'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(await world.db.select(world.db.items).get(), hasLength(1));
    expect(find.byType(ItemScreen), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('широкий экран: «Открыть» мышью открывает найденное вкладкой, новой заметки нет', (tester) async {
    await note('n1', 'Схема курсовой работы', body: 'Скриншоты приложения');
    tester.view.physicalSize = const Size(1600, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    final line = find.byType(LineDock);
    await tester.tap(find.descendant(of: line, matching: find.textContaining('Закинь')).first, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    final field = find.descendant(of: line, matching: find.byType(TextField));
    await tester.enterText(field, 'Схема курсовой работы');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Открыть'), findsOneWidget);
    await tester.tap(find.text('Открыть'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(await world.db.select(world.db.items).get(), hasLength(1));
    expect(find.byType(ItemScreen), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  // 21.11 проход по сайту новичком: записал заметку, начал печатать вторую — а курсор уже
  // ушёл из строки, и набранное пропало
  testWidgets('широкий экран: после «Закинуть» курсор остаётся в строке, вторая заметка пишется сразу', (tester) async {
    tester.view.physicalSize = const Size(1600, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    final line = find.byType(LineDock);
    await tester.tap(find.descendant(of: line, matching: find.textContaining('Закинь')).first, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    final field = find.descendant(of: line, matching: find.byType(TextField));
    await tester.enterText(field, 'Купить молоко');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закинуть').last, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue, reason: 'курсор остался в строке');

    await tester.enterText(field, 'Позвонить маме');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закинуть').hitTestable().last, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect((await world.db.select(world.db.items).get()).map((item) => item.title), containsAll(['Купить молоко', 'Позвонить маме']));
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('новая мысль: строка «Закинуть» с причиной и напоминанием, сохраняет и чистит', (tester) async {
    await open(tester);
    await type(tester, '23 декабря 13:00 зубной');
    expect(find.text('Закинуть, папку подберу'), findsOneWidget);
    // событие в 13:00 напомнит за час: обещается ближайший звонок
    expect(find.text('напомню 23 декабря в 12:00'), findsOneWidget);
    expect(find.text('23 декабря в 13:00 · за час, в срок'), findsOneWidget);
    expect(find.text('без папки, разложу позже'), findsOneWidget);

    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.title, 'Зубной');
    expect((item.reminderAt, item.remindBefore), (DateTime(world.now.year, 12, 23, 13), '60,0'));
    expect(find.text('Закинул, напомню 23 декабря в 12:00'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  // тестировщик 22.11: длинный текст лагал, 10 FPS — его время и место разбираются на паузе в наборе
  testWidgets('длинный текст: «Закинуть» сразу после буквы берёт время из нынешнего текста, а не с прошлой паузы', (tester) async {
    await open(tester);
    final long = List.filled(40, 'мысль про ремонт в ванной и плитку на кухне').join(' ');
    await type(tester, long);
    expect(find.byKey(const ValueKey('reminder')), findsNothing);
    await tester.enterText(find.byType(TextField), '$long завтра в 9 позвонить мастеру');
    await tester.pump(const Duration(milliseconds: 30));
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.reminderAt?.hour, 9);
  });

  testWidgets('длинный текст: чип времени встаёт, когда набор стих', (tester) async {
    await open(tester);
    final long = List.filled(40, 'мысль про ремонт в ванной и плитку на кухне').join(' ');
    await type(tester, long);
    await tester.enterText(find.byType(TextField), '$long завтра в 9 позвонить мастеру');
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.byKey(const ValueKey('reminder')), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reminder')), findsOneWidget);
  });

  testWidgets('«напомни дома» — чип «Напомнить дома», сохраняется с местом; снял чип — без места', (tester) async {
    await open(tester);
    await type(tester, 'напомни дома купить хлеб');
    expect(find.text('Напомнить дома'), findsOneWidget);
    expect(world.notifications.asked, 0);
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    var item = await world.db.select(world.db.items).getSingle();
    expect((item.remindPlace, item.title), (PlaceReminderKind.home, 'Купить хлеб'));
    // разрешение на уведомления — в момент, когда напоминание поставлено, не при открытии
    expect(world.notifications.asked, 1);

    await world.db.delete(world.db.items).go();
    await type(tester, 'когда приду на работу отдать ключи');
    expect(find.text('Напомнить на работе'), findsOneWidget);
    await tester.tap(find.byTooltip('Без напоминания по месту'));
    await tester.pumpAndSettle();
    expect(find.text('Напомнить на работе'), findsNothing);
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    item = await world.db.select(world.db.items).getSingle();
    expect(item.remindPlace, isNull);
  });

  testWidgets('точное слово находит вещь, белая строка у неё, кнопка открывает', (tester) async {
    await note('wifi', 'Пароль от Wi-Fi', body: 'Пароль от Wi-Fi\nСеть Keenetic, пароль zelenyi-chai-77');
    await open(tester);
    await type(tester, 'пароль');
    expect(find.text('Нашлось 1'), findsOneWidget);
    expect(find.text('Открыть'), findsOneWidget);

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('Пароль от Wi-Fi\nСеть Keenetic, пароль zelenyi-chai-77'), findsOneWidget);
  });

  testWidgets('время в запросе отбирает найденное, над ним — что поиск понял', (tester) async {
    await note('old', 'Пароль от Wi-Fi', daysAgo: 3);
    await note('new', 'Пароль от почты', daysAgo: 1);
    await open(tester);
    Finder inPanel(String text) => find.descendant(of: find.byType(LinePanel), matching: find.text(text));
    await type(tester, 'пароль вчера');
    expect(inPanel('Ищу: вчера'), findsOneWidget);
    expect(inPanel('Пароль от почты'), findsOneWidget);
    expect(inPanel('Пароль от Wi-Fi'), findsNothing);

    // латиницей и в чужой раскладке находит то же
    await type(tester, 'parol');
    expect(inPanel('Пароль от почты'), findsOneWidget);
    expect(inPanel('Пароль от Wi-Fi'), findsOneWidget);
    expect(find.textContaining('Ищу:'), findsNothing);
    await type(tester, 'gfhjkm');
    expect(inPanel('Пароль от Wi-Fi'), findsOneWidget);
  });

  testWidgets('# показывает теги, «Вставить» делает чип', (tester) async {
    await world.db.into(world.db.tags).insert(TagsCompanion.insert(id: 't', name: 'свет', createdAt: world.now, iconValue: const Value('emoji_objects')));
    await open(tester);
    await type(tester, 'лампа над столом #св');
    expect(find.text('Теги'), findsOneWidget);
    expect(find.text('#свет'), findsOneWidget);

    await tester.tap(find.text('Вставить'));
    await tester.pumpAndSettle();
    expect(find.text('свет'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'лампа над столом ');
  });

  testWidgets('@ выбирает папку, вещь ложится в неё и строка говорит почему', (tester) async {
    await world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: 'car', name: 'Машина', icon: 'directions_car', shape: 'pill'));
    await open(tester);
    await type(tester, '@маш');
    await tester.tap(find.text('Вставить'));
    await tester.pumpAndSettle();
    await type(tester, 'летняя резина');
    expect(find.text('Закинуть в «Машина»'), findsOneWidget);
    expect(find.text('ты выбрал папку сам'), findsOneWidget);

    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.folderId, 'car');
    expect(find.text('Легло в «Машина»'), findsOneWidget);
  });

  testWidgets('папка с пробелом в имени создаётся из строки и встаёт чипом', (tester) async {
    await open(tester);
    await type(tester, '@Беспроводные возможности');
    expect(find.text('Создать папку «Беспроводные возможности»'), findsOneWidget);
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();

    final folder = await world.db.select(world.db.folders).getSingle();
    expect(folder.name, 'Беспроводные возможности');
    // чип над строкой и плитка новой папки в ленте
    expect(find.text('Беспроводные возможности'), findsNWidgets(2));
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('«@папка #тег текст» и «Закинуть»: новая папка, тег и текст без меток', (tester) async {
    await open(tester);
    await type(tester, '@референс #фото_груди Это фото женской груди');
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();

    final folder = await world.db.select(world.db.folders).getSingle();
    expect(folder.name, 'Референс');
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.folderId, folder.id);
    expect(item.body, 'Это фото женской груди');
    final tags = await world.db.select(world.db.tags).get();
    expect(tags.map((tag) => tag.name), ['фото_груди']);
    final links = await world.db.select(world.db.itemTags).get();
    expect(links.single.itemId, item.id);
  });

  const languageHint = 'Время словами на этом языке не пойму — пиши цифрами: 14:30';

  testWidgets('язык, где время словами не понять, — подсказка «пиши цифрами», крестик убирает; со временем цифрами её нет', (tester) async {
    await open(tester);
    // латынь: ни своих таблиц, ни CLDR
    await type(tester, 'cras ad mercatum ibo et panem emam quia nihil est domi');
    expect(find.text(languageHint), findsOneWidget);
    await tester.tap(find.byTooltip('Скрыть'));
    await tester.pumpAndSettle();
    expect(find.text(languageHint), findsNothing);

    // время цифрами понимается на любом языке — подсказка не нужна
    await type(tester, 'cras ad mercatum ibo et panem emam quia nihil est domi 14:30');
    expect(find.text(languageHint), findsNothing);
    expect(find.byKey(const ValueKey('reminder')), findsOneWidget);
  });

  testWidgets('французский понимается по CLDR: напоминание без подсказки', (tester) async {
    await open(tester);
    await type(tester, 'demain appeler la banque et le dentiste');
    expect(find.byKey(const ValueKey('reminder')), findsOneWidget);
    expect(find.text(languageHint), findsNothing);
  });

  testWidgets('свои языки подсказки не дают', (tester) async {
    await open(tester);
    await type(tester, 'mañana llamar al banco y al dentista');
    expect(find.text(languageHint), findsNothing);
  });

  testWidgets('/ показывает команды, «/задача» кладёт с галочкой', (tester) async {
    await open(tester);
    await type(tester, '/за');
    expect(find.text('/задача'), findsOneWidget);
    await tester.tap(find.text('Вставить'));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    expect(tester.widget<TextField>(field).controller!.text, '/задача ');

    await type(tester, '/задача купить батарейки');
    expect(find.text('Задача, папку подберу'), findsOneWidget);
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.body, '- [ ] купить батарейки');
    expect(item.title, 'Купить батарейки');
  });

  testWidgets('«/холст План ремонта» заводит холст с этим именем и сразу открывает его', (tester) async {
    await open(tester);
    await type(tester, '/хол');
    expect(find.text('/холст'), findsOneWidget);
    await type(tester, '/холст План ремонта');
    expect(find.text('Новый холст'), findsOneWidget);
    expect(find.text('План ремонта'), findsOneWidget);
    await tester.tap(find.text('Создать').last);
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect((item.kind, item.title, item.folderId), (ItemKind.canvas, 'План ремонта', null));
    expect(find.byKey(const ValueKey('canvas-board')), findsOneWidget);
  });

  // без имени — «Без названия», как Untitled в Obsidian (хозяин 22.11: «это не название, а тип»)
  testWidgets('«@Книги», потом «/база» без имени: база «Без названия» в этой папке', (tester) async {
    await open(tester);
    await type(tester, '@Книги');
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    // команда из подсказки встаёт с пробелом: дальше имя или сразу «Создать»
    await type(tester, '/база ');
    expect(find.text('Новая база в «Книги»'), findsOneWidget);
    await tester.tap(find.text('Создать').last);
    await tester.pumpAndSettle();
    final folder = await world.db.select(world.db.folders).getSingle();
    final item = await world.db.select(world.db.items).getSingle();
    expect((item.kind, item.title, item.folderId), (ItemKind.base, 'Без названия', folder.id));
    expect(item.document, contains('file.inFolder("Книги")'));
  });

  testWidgets('команда на другом языке приложения работает и в русском интерфейсе', (tester) async {
    await open(tester);
    await type(tester, '/auf');
    expect(find.text('/aufgabe'), findsOneWidget);
    await type(tester, '/aufgabe Milch kaufen');
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    expect((await world.db.select(world.db.items).getSingle()).body, '- [ ] Milch kaufen');
  });

  testWidgets('под замком холста и базы в строке нет', (tester) async {
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(Scaffold(body: Align(alignment: Alignment.bottomCenter, child: LineDock(onOpenItem: (_) {}, writeOnly: true)))));
    await tester.pumpAndSettle();
    await type(tester, '/хол');
    expect(find.text('/холст'), findsNothing);
  });

  testWidgets('похожая заметка: «Дописать» кладёт мысль в неё', (tester) async {
    await note('weather', 'Погода для пары', body: 'Погода для пары\nвиджет показывает погоду у второго');
    await open(tester);
    await type(tester, 'виджет погоды для пары чтобы видеть небо');
    expect(find.text('Дописать'), findsOneWidget);

    await tester.tap(find.text('Дописать'));
    await tester.pumpAndSettle();
    final item = await world.db.select(world.db.items).getSingle();
    expect(item.body, endsWith('Виджет погоды для пары чтобы видеть небо'));
    expect(find.text('Дописал в «Погода для пары»'), findsOneWidget);
  });

  testWidgets('«Отменить» убирает вещь и возвращает текст в строку', (tester) async {
    await open(tester);
    await type(tester, 'купить хлеб');
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'купить хлеб');
    final live = await (world.db.select(world.db.items)..where((t) => t.deletedAt.isNull())).get();
    expect(live, isEmpty);
  });

  testWidgets('на весь экран: панель разметки, заголовок встаёт в начало строки', (tester) async {
    await open(tester);
    await type(tester, 'Поездка в Грецию');
    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Заголовок'));
    await tester.pumpAndSettle();
    // уровень спрашивается
    await tester.tap(find.text('Заголовок 1'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '# Поездка в Грецию');
    expect(find.text('Папку подберу'), findsOneWidget);
  });

  testWidgets('раскрыл на весь экран и свернул — фокус и клавиатура на месте, поле то же', (tester) async {
    await open(tester);
    await type(tester, 'мысль');
    final field = tester.state(find.byType(EditableText));
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(EditableText)), same(field));
    expect(tester.testTextInput.isVisible, isTrue);
    expect(FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>(), same(field));

    await tester.tap(find.byTooltip('Свернуть'));
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(EditableText)), same(field));
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('строка сворачивается плавно, а не прыжком', (tester) async {
    await open(tester);
    await type(tester, 'мысль');
    final card = find.byKey(const ValueKey('composer'));
    final compact = tester.getSize(card).height;
    await tester.tap(find.byTooltip('На весь экран'));
    await tester.pumpAndSettle();
    final full = tester.getSize(card).height;

    await tester.tap(find.byTooltip('Свернуть'));
    await tester.pump();
    // сжимается сама карточка, кадр за кадром, пружинкой макета: на старте едет быстро,
    // но через 60 мс ещё в пути, а не уже внизу
    double progress() => (full - tester.getSize(card).height) / (full - compact);
    await tester.pump(const Duration(milliseconds: 60));
    expect(progress(), inExclusiveRange(0.1, 0.8));
    // панели подсказок нет, пока строка едет
    expect(find.text('Похожего нет, это новое'), findsNothing);
    await tester.pump(const Duration(milliseconds: 120));
    expect(progress(), inExclusiveRange(0.5, 1.1));
    await tester.pumpAndSettle();
    expect(tester.getSize(card).height, closeTo(compact, 1));
    expect(find.text('Похожего нет, это новое'), findsOneWidget);
  });

  testWidgets('касание закреплённого тега показывает вещи с ним', (tester) async {
    await world.db.into(world.db.tags).insert(TagsCompanion.insert(id: 't', name: 'код', createdAt: world.now, pinned: const Value(true)));
    await note('wifi', 'Пароль от Wi-Fi');
    await note('door', 'Код домофона');
    for (final id in ['wifi', 'door']) {
      await world.db.into(world.db.itemTags).insert(ItemTagsCompanion.insert(itemId: id, tagId: 't', source: TagSource.user));
    }
    await open(tester);
    await tester.tap(find.byTooltip('#код'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Нашлось 2'), findsOneWidget);
  });

  testWidgets('панель с находками влезает в 320 точек при крупном шрифте', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await note('a', 'Погода для пары в Togetherly');
    await note('b', 'Погода на выходные в горах');
    await open(tester);
    await type(tester, 'погода завтра в 10 #дом');
    expect(tester.takeException(), isNull);
  });

  // хозяин 16.11, снимок с телефона: «Ентер сразу отправляет заметку, сделать настройку чтобы
  // новая строка была»; «Ентер клавиатуру, а отправка на Закинуть в открытом и закрытом режиме»
  group('Enter на клавиатуре', () {
    TextField line(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField));

    testWidgets('по умолчанию — новая строка и в свёрнутой строке, отправка только «Закинуть»', (tester) async {
      await open(tester);
      await type(tester, 'Купить хлеб');
      expect(line(tester).textInputAction, TextInputAction.newline);
      await tester.testTextInput.receiveAction(TextInputAction.newline);
      await tester.pumpAndSettle();
      expect(await world.db.select(world.db.items).get(), isEmpty);
    });

    // эмулятор 16.11: клавиша Enter (физическая или клавиатура, что шлёт её клавишей) отправляла
    // заметку мимо настройки
    testWidgets('клавиша Enter по умолчанию тоже не отправляет; Ctrl+Enter — отправляет', (tester) async {
      await open(tester);
      await type(tester, 'Купить хлеб');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await world.db.select(world.db.items).get(), isEmpty);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(await world.db.select(world.db.items).get(), hasLength(1));
    });

    testWidgets('выбрано «Enter — Закинуть»: Enter отправляет, как раньше', (tester) async {
      SharedPreferences.setMockInitialValues({'enter_sends': true});
      world.settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
      await open(tester);
      await type(tester, 'Купить хлеб');
      expect(line(tester).textInputAction, TextInputAction.send);
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect((await world.db.select(world.db.items).get()).map((item) => item.title), ['Купить хлеб']);
    });
  });
}
