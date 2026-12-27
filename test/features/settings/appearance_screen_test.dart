import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/core/theme/palette.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/appearance.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  late SettingsRepository settings;

  setUp(() async {
    world = TestWorld();
    SharedPreferences.setMockInitialValues({});
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    world.settings = settings;
  });
  tearDown(() {
    Tokens.use(StowaPalette.graphiteDark);
    return world.dispose();
  });

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 880), double textScale = 1, String summary = 'Тёмная · Графит'}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    // первыми стоят подписка и аккаунт: на узком экране с крупным шрифтом до «Оформления» листают
    await tester.scrollUntilVisible(find.text(summary), 200, scrollable: pageScroll.last);
    expect(find.text(summary), findsOneWidget);
    // строка могла встать у самого края экрана: касание попало бы мимо
    await tester.ensureVisible(find.text('Оформление'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оформление'));
    await tester.pumpAndSettle();
  }

  testWidgets('режим темы: выбор сохраняется и сразу перекрашивает', (tester) async {
    await open(tester);
    expect(find.text('Тёмная'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mode-light')));
    await tester.pumpAndSettle();
    expect(settings.appearance.choice, ThemeChoice.light);
    expect(Tokens.palette.brightness, Brightness.light);
    expect(find.text('Светлая'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mode-byTime')));
    await tester.pumpAndSettle();
    expect(settings.appearance.choice, ThemeChoice.byTime);
    expect(find.text('Тёмная с 20:00 до 07:00'), findsOneWidget);
  });

  testWidgets('по времени суток: часы тёмной и светлой выбираются и сохраняются', (tester) async {
    // окно времени Flutter принимает «22» в поле часа только при 24-часовом формате телефона
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
    addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('mode-byTime')));
    await tester.pumpAndSettle();
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);

    // выбор времени — полем: в часы и минуты печатают цифры
    Future<void> pick(String key, String hour, String minute) async {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
      for (final (index, value) in [hour, minute].indexed) {
        await tester.enterText(fields.at(index), value);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
      }
      final ok = MaterialLocalizations.of(tester.element(find.byType(Dialog))).okButtonLabel;
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    }

    await pick('theme-dark-from', '22', '30');
    expect(settings.appearance.darkFrom, 22 * 60 + 30);
    await pick('theme-light-from', '6', '15');
    expect(settings.appearance.lightFrom, 6 * 60 + 15);
    expect(find.text('Тёмная с 22:30 до 06:15'), findsOneWidget);
  });

  testWidgets('цвет и насыщенность; графит снимает цвет', (tester) async {
    await open(tester);
    expect(find.text('Насыщенность'.toUpperCase()), findsNothing);

    await tester.tap(find.byKey(const ValueKey('seed-0')));
    await tester.pumpAndSettle();
    expect(settings.appearance.seed, kThemeSeeds.first.toARGB32());
    expect(Tokens.accent, isNot(StowaPalette.graphiteDark.accent));
    expect(find.text('Коралл'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const ValueKey('intensity-faithful')), 100, scrollable: pageScroll.last);
    await tester.tap(find.byKey(const ValueKey('intensity-faithful')));
    await tester.pumpAndSettle();
    expect(settings.appearance.vibrant, isFalse);
    expect(Tokens.accent, kThemeSeeds.first);

    await tester.drag(pageScroll.last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('seed-graphite')));
    await tester.pumpAndSettle();
    expect(settings.appearance.seed, isNull);
    expect(Tokens.palette, StowaPalette.graphiteDark);
    expect(find.byKey(const ValueKey('intensity-faithful')), findsNothing);
  });

  testWidgets('чёрный фон есть только в тёмной теме, обоев без Android 12 нет', (tester) async {
    await open(tester);
    expect(find.text('Цвета из обоев'), findsNothing);
    await tester.scrollUntilVisible(find.text('Чёрный фон'), 100, scrollable: pageScroll.last);
    await tester.tap(find.text('Чёрный фон'));
    await tester.pumpAndSettle();
    expect(settings.appearance.amoled, isTrue);
    expect(Tokens.background, const Color(0xFF000000));

    await tester.drag(pageScroll.last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mode-light')));
    await tester.pumpAndSettle();
    expect(find.text('Чёрный фон'), findsNothing);
  });

  testWidgets('цвета из обоев прячут выбор цвета', (tester) async {
    world.wallpaper = (light: ColorScheme.fromSeed(seedColor: Colors.green), dark: ColorScheme.fromSeed(seedColor: Colors.green, brightness: Brightness.dark));
    await open(tester);
    await tester.scrollUntilVisible(find.text('Цвета из обоев'), 100, scrollable: pageScroll.last);
    await tester.tap(find.text('Цвета из обоев'));
    await tester.pumpAndSettle();
    expect(settings.appearance.wallpaper, isTrue);
    expect(Tokens.accent, world.wallpaper!.dark.primary);
    expect(find.byKey(const ValueKey('seed-0')), findsNothing);
  });

  Future<void> addFolder(String id, String name, {String? parentId}) =>
      world.db.into(world.db.folders).insert(FoldersCompanion.insert(id: id, name: name, icon: 'restaurant', shape: 'cookie9', parentId: Value(parentId)));

  Future<void> openFolders(WidgetTester tester, {Size size = const Size(400, 880), double textScale = 1}) async {
    await open(tester, size: size, textScale: textScale);
    final row = find.byKey(const ValueKey('appearance-folders'));
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
    // строка могла встать у самого края экрана: касание попало бы мимо
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  testWidgets('папки: название и вид меняются прямо из оформления, не заходя в папку', (tester) async {
    await addFolder('food', 'Рецепты');
    await addFolder('soup', 'Супы', parentId: 'food');
    await open(tester);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('appearance-folders')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('2 папки'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('appearance-folders')));
    await tester.pumpAndSettle();

    // все папки деревом: вложенная под своей, путь родителей под именем
    expect(find.byKey(const ValueKey('folder-looks')), findsOneWidget);
    expect(find.text('Супы'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const ValueKey('folder-look-soup'))).dy, greaterThan(tester.getTopLeft(find.byKey(const ValueKey('folder-look-food'))).dy));

    // тот же экран «Название и вид», что открывает «⋮» в самой папке
    await tester.tap(find.byKey(const ValueKey('folder-look-soup')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('folder-look')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('folder-name-field')), 'супчики');
    await tester.tap(find.byKey(const ValueKey('color-mint')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    // назад к списку, папка уже новая
    expect(find.byKey(const ValueKey('folder-looks')), findsOneWidget);
    expect(find.text('Супчики'), findsOneWidget);
    final soup = await (world.db.select(world.db.folders)..where((t) => t.id.equals('soup'))).getSingle();
    expect(soup.name, 'Супчики');
    expect(soup.color, 'mint');
  });

  testWidgets('без папок строки «Папки» в оформлении нет', (tester) async {
    await open(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Чёрный фон'), findsOneWidget);
    expect(find.byKey(const ValueKey('appearance-folders')), findsNothing);
  });

  testWidgets('папки на 320 точках с крупным шрифтом: длинные имя и путь влезают', (tester) async {
    await addFolder('a', 'Очень длинное название верхней папки для проверки');
    await addFolder('b', 'Вложенная папка с не менее длинным названием', parentId: 'a');
    await addFolder('c', 'Третий уровень вложенности с длинным именем', parentId: 'b');
    await openFolders(tester, size: const Size(320, 700), textScale: 1.3);
    expect(find.byKey(const ValueKey('folder-look-c')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 точек и крупный шрифт: часы «по времени суток» влезают', (tester) async {
    await settings.setAppearance(const Appearance(choice: ThemeChoice.byTime));
    await open(tester, size: const Size(320, 700), textScale: 1.3, summary: 'По времени суток · Графит');
    expect(find.byKey(const ValueKey('theme-dark-from')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final light in [false, true]) {
    testWidgets('320 точек и крупный шрифт: всё влезает (${light ? 'светлая' : 'тёмная'})', (tester) async {
      if (light) await settings.setAppearance(const Appearance(choice: ThemeChoice.light, seed: 0xFF92BFFF));
      await open(tester, size: const Size(320, 700), textScale: 1.3, summary: light ? 'Светлая · Синий' : 'Тёмная · Графит');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
