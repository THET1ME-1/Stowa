import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/app.dart';
import 'package:stowa/core/icons/icon_registry.dart';
import 'package:stowa/features/privacy/privacy_flows.dart' show BiometricKind;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/providers.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/catalog/catalog_screen.dart';
import 'package:stowa/features/folder/folder_screen.dart';
import 'package:stowa/features/privacy/code_entry.dart';
import 'package:stowa/features/settings/settings_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  late Directory vault;

  setUp(() {
    world = TestWorld();
    vault = Directory(p.join(world.files.path, 'vault'))..createSync();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // экран телефона: клавиатура кода целиком на виду
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...world.overrides, vaultRootProvider.overrideWith(() => VaultRootNotifier(vault))],
        child: const StowaApp(locale: Locale('ru')),
      ),
    );
    await tester.pumpAndSettle();
  }

  // замок и скрытое пишут файлы: у виджет-теста время поддельное, диску нужно настоящее
  Future<void> settle(WidgetTester tester) async {
    // ключ из кода считается по-настоящему: на медленной машине это дольше восьмидесяти кругов, а
    // крутилка всё это время просит кадры, и pumpAndSettle её не дождётся
    for (var round = 0; round < 1200 && (round < 80 || tester.binding.hasScheduledFrame); round++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(round < 80 ? null : const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
  }

  /// Пока диск шифрует, кадров никто не просит, и [settle] вышел бы раньше: ждём само появление.
  Future<void> appears(WidgetTester tester, Finder finder) async {
    for (var round = 0; round < 1200 && finder.evaluate().isEmpty; round++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await settle(tester);
    expect(finder, findsOneWidget);
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    // цифры только с клавиатуры кода: на экране под ней тоже бывают «1» и «2»
    final pad = find.byType(CodeEntry).last;
    for (final digit in code.split('')) {
      await tester.tap(find.descendant(of: pad, matching: find.text(digit)));
      await tester.pump();
    }
    await tester.tap(find.descendant(of: pad, matching: find.text('Готово')));
    await settle(tester);
  }

  Future<void> leaveAndCome(WidgetTester tester) async {
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 10));
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await settle(tester);
  }

  testWidgets('завести код в настройках, включить код на вход «сразу»: после ухода — замок, снимается верным кодом', (tester) async {
    await pumpApp(tester);
    appNavigator.currentState!.push(settingsRoute());
    await tester.pumpAndSettle();
    final settings = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Завести код'), 300, scrollable: settings);
    // шаг прокрутки мог оставить пункт у нижнего края, где касание уходит мимо
    await tester.ensureVisible(find.text('Завести код'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Завести код'));
    await tester.pumpAndSettle();
    expect(find.text('Придумайте код'), findsOneWidget);
    await enterCode(tester, '123456');
    expect(find.text('Повторите код'), findsOneWidget);
    await enterCode(tester, '123456');

    await tester.scrollUntilVisible(find.text('Код на вход'), 300, scrollable: settings);
    await tester.tap(find.text('Код на вход'));
    await settle(tester);
    await tester.tap(find.text('Запирать снова'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сразу'));
    await settle(tester);

    // приложение само открыло окно выбора файла: вернулись — замка нет
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'stowa/window',
      const StandardMethodCodec().encodeMethodCall(const MethodCall('ownWindow')),
      (_) {},
    );
    await leaveAndCome(tester);
    expect(find.text('Введите код'), findsNothing);

    await leaveAndCome(tester);
    expect(find.text('Введите код'), findsOneWidget);
    await enterCode(tester, '000000');
    expect(find.text('Неверный код'), findsOneWidget);
    await enterCode(tester, '123456');
    expect(find.text('Введите код'), findsNothing);
    expect(find.text('Приватность'.toUpperCase()), findsOneWidget);
  });

  // iPhone: датчик называется так, как его зовёт Apple. Отпечаток на Face ID — неправда (2.3.1)
  for (final (kind, label, icon) in const [(BiometricKind.face, 'Face ID', 'face'), (BiometricKind.touch, 'Touch ID', 'fingerprint'), (BiometricKind.fingerprint, 'Отпечаток пальца', 'fingerprint')]) {
    testWidgets('строка датчика в приватности: $label', (tester) async {
      world.biometrics
        ..present = true
        ..kind = kind;
      await pumpApp(tester);
      appNavigator.currentState!.push(settingsRoute());
      await tester.pumpAndSettle();
      final settings = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Завести код'), 300, scrollable: settings);
      await tester.ensureVisible(find.text('Завести код'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Завести код'));
      await tester.pumpAndSettle();
      await enterCode(tester, '123456');
      await enterCode(tester, '123456');
      await tester.scrollUntilVisible(find.text(label), 300, scrollable: settings);
      expect(find.text(label), findsOneWidget);
      // значок строки настроек — залитый
      expect(find.byIcon(symbolIcon(icon, filled: true)), findsWidgets);
    });
  }

  testWidgets('скрыть папку из меню: код заводится, в каталоге замок; закрыть — папки нет, открыть кодом — снова есть', (tester) async {
    final db = world.db;
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Секрет', icon: 'lock', shape: 'pill'));
    await db.into(db.items).insert(
      ItemsCompanion.insert(id: 'b', kind: ItemKind.note, title: 'План', body: const Value('План побега'), folderId: const Value('secret'), createdAt: world.now, updatedAt: world.now),
    );
    await pumpApp(tester);
    appNavigator.currentState!.push(folderRoute('secret'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Скрыть папку'));
    await settle(tester);
    await enterCode(tester, '123456');
    await enterCode(tester, '123456');
    expect(find.text('Папка «Секрет» скрыта'), findsOneWidget);
    expect((await db.select(db.folders).getSingle()).hidden, isTrue);

    appNavigator.currentState!.push(catalogRoute());
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((widget) => widget is Icon && widget.semanticLabel == 'скрыта'), findsOneWidget);
    await tester.tap(find.text('Закрыть скрытые папки'));
    await appears(tester, find.text('Скрытые папки'));
    expect(find.text('Секрет'), findsNothing);
    expect(await db.select(db.items).get(), isEmpty);

    await tester.tap(find.text('Скрытые папки'));
    await settle(tester);
    expect(find.text('Код скрытых папок'), findsOneWidget);
    await enterCode(tester, '654321');
    expect(find.text('Неверный код'), findsOneWidget);
    await enterCode(tester, '123456');
    await appears(tester, find.text('Секрет'));
    expect((await db.select(db.items).getSingle()).body, 'План побега');
  });
}
