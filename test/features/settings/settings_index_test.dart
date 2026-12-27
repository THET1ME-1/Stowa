import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/settings_words.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/settings/appearance_screen.dart';
import 'package:stowa/features/settings/trash_screen.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

import '../../helpers/test_app.dart';

/// Поиск по настройкам на экране: находит, подводит к строке, на мониторе — тоже.
void main() {
  late TestWorld world;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'returns_asked': true});
    world = TestWorld()..settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
  });
  tearDown(() => world.dispose());

  final field = find.byKey(const ValueKey('settings-search'));

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 880)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester, {Size size = const Size(400, 880)}) async {
    await open(tester, size: size);
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
  }

  testWidgets('настройка на другом экране: открыт он, докручен до строки, «назад» — к найденному', (tester) async {
    await world.settings!.setHomeLayout(HomeLayout.chat);
    await openSettings(tester);
    await tester.enterText(field, 'убрать подписи в чате');
    await tester.pumpAndSettle();
    // под названием — где настройка лежит; прежних разделов в списке нет
    expect(find.text('Оформление'), findsWidgets);
    expect(find.text('Хранилище'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('found-chat-replies')));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceScreen), findsOneWidget);
    final row = find.byKey(const ValueKey('chat-replies'));
    expect(row.hitTestable(), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(world.settings!.chatReplies, isFalse);

    Navigator.of(tester.element(row)).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('found-chat-replies')), findsOneWidget);
  });

  testWidgets('строка самого экрана: поиск закрывается, список доезжает до неё', (tester) async {
    await openSettings(tester);
    final row = find.byKey(const ValueKey('settings-enter'));
    expect(row, findsNothing);
    await tester.enterText(field, 'энтер');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('found-enter')));
    await tester.pumpAndSettle();
    expect(row.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    // ушли наверх и вернулись почти до строки: второй раз список к ней не тянет
    final list = find.byType(ListView).last;
    final position = tester.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position;
    final there = position.pixels;
    position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(row, findsNothing);
    position.jumpTo(there - 300);
    await tester.pumpAndSettle();
    expect(position.pixels, there - 300);
  });

  testWidgets('экран — и есть настройка: корзина открывается сразу', (tester) async {
    await openSettings(tester);
    await tester.enterText(field, 'rjhpbyf');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('found-trash')));
    await tester.pumpAndSettle();
    expect(find.byType(TrashScreen), findsOneWidget);
  });

  testWidgets('ничего не нашлось — так и сказано; крестик возвращает разделы', (tester) async {
    await openSettings(tester, size: const Size(320, 700));
    await tester.enterText(field, 'борщ');
    await tester.pumpAndSettle();
    expect(find.text('Такой настройки нет'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('settings-search-clear')));
    await tester.pumpAndSettle();
    expect(find.text('Такой настройки нет'), findsNothing);
    expect(find.text('Хранилище'.toUpperCase()), findsOneWidget);
  });

  testWidgets('монитор: поле над разделами, находка открывает раздел и строку в нём', (tester) async {
    await world.settings!.setHomeLayout(HomeLayout.chat);
    await open(tester, size: const Size(1440, 900));
    final shell = WorkspaceScope.of(tester.element(find.byType(LineDock)));
    shell.open(const WsTab.settings());
    await tester.pumpAndSettle();
    await tester.enterText(field, 'подписи чат');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('found-chat-replies')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-replies')).hitTestable(), findsOneWidget);
    // корзина — свой экран внутри раздела «Данные»
    await tester.enterText(field, 'корзина');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('found-trash')));
    await tester.pumpAndSettle();
    expect(find.byType(TrashScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('вид главной и подписи чата — вместе в «Оформлении», подписи только у чата', (tester) async {
    await openSettings(tester);
    expect(find.text('Вид главной'), findsNothing);
    await tester.tap(find.text('Оформление'));
    await tester.pumpAndSettle();
    final chat = find.byKey(const ValueKey('home-layout-chat'));
    await tester.scrollUntilVisible(chat, 200, scrollable: pageScroll.last);
    expect(find.byKey(const ValueKey('chat-replies')), findsNothing);
    await tester.tap(chat);
    await tester.pumpAndSettle();
    expect(world.settings!.homeLayout, HomeLayout.chat);
    expect(find.byKey(const ValueKey('chat-replies')), findsOneWidget);
  });

  // новая строка настроек должна находиться поиском: забыли запись — тест её назовёт
  test('у каждой строки настроек есть запись в указателе и слова к ней', () {
    // не настройки: дела внутри экрана, числа, хранилища по именам, заголовок строки не из словаря
    const skipped = {
      'vaultAllCount', 'syncNow', 'syncSignOut', 'syncDevicesSignOutOthers', 'codeEnterTitle', 'accountSignIn', 'settingsAi', 'settingsReturns', 'appearanceTitle', 'edgeTitle', 'settingsTooltip',
      // включатели полки «Под рукой» и её разрешения находятся записями «edge», «edge-look», «edge-gestures»
      'edgeSwitch', 'edgeKeepAutostart', 'edgeKeepAlarms', 'edgeKeepBattery', 'edgeHideVideo', 'edgeGestureSwipe', 'edgeGestureHold', 'edgeGestureDouble',
    };
    final index = File('lib/features/settings/settings_index.dart').readAsStringSync();
    final missing = <String>[];
    for (final path in [
      for (final file in Directory('lib/features/settings').listSync().whereType<File>()) file.path,
      'lib/features/privacy/privacy_settings.dart',
    ]) {
      final text = File(path).readAsStringSync();
      for (final match in RegExp(r'Settings(?:Switch)?Row\((?:(?!Settings(?:Switch)?Row\()[\s\S])*?title: (?:open \? l\.\w+ : )?l\.(\w+)').allMatches(text)) {
        final name = match.group(1)!;
        if (!skipped.contains(name) && !index.contains('l.$name')) missing.add('$path: $name');
      }
    }
    expect(missing, isEmpty);
    // и слова: id записи без строки в словаре искался бы только по названию
    final ids = {for (final match in RegExp(r"(?:row\(|screen\(|id: )'([a-z-]+)'").allMatches(index)) match.group(1)!};
    expect(ids, isNotEmpty);
    expect(ids.difference(settingWords.keys.toSet()), isEmpty);
    expect(settingWords.keys.toSet().difference(ids), isEmpty);
  });
}
