import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/known_vaults.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/settings/sync_screen.dart';
import 'package:stowa/services/sync/sync_service.dart';
import 'package:stowa/services/vault/vault_layout.dart' show readAttachmentSetting;

import '../../helpers/test_app.dart';

void main() {
  late TestWorld world;
  late SettingsRepository settings;
  late Directory obsidian;
  final monday = DateTime(2026, 11, 9, 10);

  setUp(() async {
    world = TestWorld();
    obsidian = Directory(p.join(world.files.path, 'Obsidian'))..createSync();
    SharedPreferences.setMockInitialValues({
      'known_vaults': KnownVault.encodeList([
        KnownVault(path: obsidian.path, mode: VaultMode.device, db: 'stowa-obs', notes: 12, opened: monday),
        KnownVault(path: p.join(world.files.path, 'Пропала'), mode: VaultMode.device, db: 'stowa-gone', notes: 3, opened: monday.subtract(const Duration(days: 1))),
      ]),
    });
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore(), clock: () => world.now);
    world.settings = settings;
  });
  tearDown(() => world.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var round = 0; round < 40; round++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester, {Size size = const Size(400, 880), double textScale = 1}) async {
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
  }

  Future<void> openCatalog(WidgetTester tester, {Size size = const Size(400, 880), double textScale = 1}) async {
    await openSettings(tester, size: size, textScale: textScale);
    await tester.tap(find.byKey(const ValueKey('settings-catalog')));
    await tester.pumpAndSettle();
  }

  double top(Finder finder) => finder.evaluate().isEmpty ? double.infinity : finder.evaluate().first.renderObject is RenderBox ? (finder.evaluate().first.renderObject! as RenderBox).localToGlobal(Offset.zero).dy : double.infinity;

  testWidgets('первым разделом «Хранилище»: имя открытого хранилища и число заметок, ниже «Внешний вид»', (tester) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Раз', body: const Value('Раз'), createdAt: world.now, updatedAt: world.now));
    await tester.runAsync(() async {});
    await openSettings(tester);
    expect(find.text('ХРАНИЛИЩЕ'), findsOneWidget);
    final row = find.byKey(const ValueKey('settings-catalog'));
    expect(find.descendant(of: row, matching: find.text('Внутри приложения')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('1 заметка')), findsOneWidget);
    expect(top(find.text('ХРАНИЛИЩЕ')), lessThan(top(find.text('ВНЕШНИЙ ВИД'))));
    expect(top(find.text('ВНЕШНИЙ ВИД')), lessThan(top(find.text('РАЗБОР И УВЕДОМЛЕНИЯ'))));
    // хранилище больше не повторяется строкой ниже, корзина уехала в «Данные»
    expect(find.text('Хранилище'), findsNothing);
    await tester.scrollUntilVisible(find.text('Корзина'), 200, scrollable: pageScroll.last);
    expect(top(find.text('ДАННЫЕ')), lessThan(top(find.text('Корзина'))));
  });

  testWidgets('экран: Stowa Sync «Платно · Выключена», открытое с пилюлей, прежние с числом заметок', (tester) async {
    await openCatalog(tester);
    // есть ли папка, строка узнаёт с диска
    await settle(tester);
    expect(find.text('Stowa Sync'), findsOneWidget);
    expect(find.text('Платно'), findsOneWidget);
    expect(find.text('Выключена'), findsOneWidget);
    final current = find.byKey(const ValueKey('vault-current'));
    expect(find.descendant(of: current, matching: find.text('Внутри приложения')), findsOneWidget);
    expect(find.descendant(of: current, matching: find.text('Открыто')), findsOneWidget);
    final other = find.byKey(const ValueKey('vault-stowa-obs'));
    expect(find.descendant(of: other, matching: find.text('Obsidian')), findsOneWidget);
    expect(find.descendant(of: other, matching: find.textContaining('12 заметок')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('vault-stowa-gone')), matching: find.text('Папка не найдена')), findsOneWidget);
    expect(top(current), lessThan(top(other)));
    expect(find.text('Добавить хранилище'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Восстановить из копии'), 200, scrollable: pageScroll.last);
    for (final label in ['Сохранить копию', 'Выгрузить в Markdown', 'Пересобрать указатель']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('прежнее хранилище внутри приложения называется «Внутри приложения», а не именем служебной папки', (tester) async {
    await settings.setVault(obsidian.path, VaultMode.device);
    final inside = await settings.rememberVault(p.join(world.files.path, 'vault'), VaultMode.app);
    await settings.openKnownVault(inside, notesHere: 0);
    await settings.openKnownVault(settings.vaults.firstWhere((one) => one.db == 'stowa-obs'), notesHere: 9);
    await openCatalog(tester);
    final row = find.byKey(ValueKey('vault-${inside.db}'));
    expect(find.descendant(of: row, matching: find.text('Внутри приложения')), findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('vault')), findsNothing);
    expect(find.descendant(of: row, matching: find.textContaining('9 заметок')), findsOneWidget);
  });

  testWidgets('Stowa Sync: касание открывает экран синхронизации', (tester) async {
    await openCatalog(tester);
    await tester.tap(find.text('Stowa Sync'));
    await tester.pumpAndSettle();
    expect(find.byType(SyncScreen), findsOneWidget);
  });

  testWidgets('Stowa Sync: вошли — под названием почта аккаунта', (tester) async {
    world.syncAccount.value = SyncAccount(email: 'me@x.io', token: 't', key: List.filled(32, 1), vaultDb: 'stowa').toJson();
    await openCatalog(tester);
    expect(find.descendant(of: find.byKey(const ValueKey('storage-sync')), matching: find.text('me@x.io')), findsOneWidget);
  });

  testWidgets('касание прежнего открывает его: настройки на нём, приложение пересобирается на его базе', (tester) async {
    await openCatalog(tester);
    await tester.tap(find.text('Obsidian'));
    await settle(tester);
    expect(settings.vaultDb, 'stowa-obs');
    expect(settings.vaultPath, obsidian.path);
    expect(world.reopened, hasLength(1));
    expect(identical(world.reopened.single, world.vaultDatabases['stowa-obs']), isTrue);
  });

  testWidgets('папки нет — плашка, хранилище не меняется', (tester) async {
    await openCatalog(tester);
    await tester.tap(find.byKey(const ValueKey('vault-stowa-gone')));
    await settle(tester);
    expect(find.text('Папка не найдена'), findsWidgets);
    expect(world.reopened, isEmpty);
    expect(settings.vaultDb, 'stowa');
  });

  testWidgets('«⋮» → «Убрать из списка», «Отменить» возвращает', (tester) async {
    await openCatalog(tester);
    await tester.tap(find.descendant(of: find.byKey(const ValueKey('vault-stowa-obs')), matching: find.byTooltip('Ещё')));
    await tester.pumpAndSettle();
    expect(find.text('Файлы останутся в папке'), findsOneWidget);
    await tester.tap(find.text('Убрать из списка'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('vault-stowa-obs')), findsNothing);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('vault-stowa-obs')), findsOneWidget);
  });

  testWidgets('«Добавить хранилище» → «Открыть папку»: папка с заметками собирается в свою базу и открывается', (tester) async {
    final picked = Directory(p.join(world.files.path, 'Работа'))..createSync();
    File(p.join(picked.path, 'План.md')).writeAsStringSync('План\nна неделю');
    world.pickedFolder = picked.path;
    await openCatalog(tester);
    await tester.tap(find.text('Добавить хранилище'));
    await tester.pumpAndSettle();
    expect(find.text('Создать новое'), findsOneWidget);
    await tester.tap(find.text('Открыть папку'));
    // база из папки собирается по-настоящему: на загруженной машине CI дольше 0,6 с — ждём итога, до 10 с
    for (var round = 0; round < 200 && world.reopened.isEmpty; round++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await settle(tester);
    expect(settings.vaultPath, picked.path);
    expect(settings.vaultDb, isNot('stowa'));
    final prepared = world.reopened.single!;
    expect([for (final item in await tester.runAsync(() => prepared.select(prepared.items).get()) ?? <Item>[]) item.title], ['План']);
  });

  // хозяин 22.11: «что делать, что отображать, если в качестве хранилища выбрана папка с
  // совершенно другим форматом файлов». Папку без заметок, но с файлами сверка превратила бы в
  // сотни заметок-файлов: сперва вопрос, сколько там файлов и что с ними станет
  testWidgets('«Открыть папку» с чужими файлами и без заметок: сперва вопрос; отказ ничего не меняет', (tester) async {
    final picked = Directory(p.join(world.files.path, 'Загрузки'))..createSync();
    for (final name in ['setup.exe', 'архив.zip', 'макет.psd']) {
      File(p.join(picked.path, name)).writeAsBytesSync([1, 2, 3]);
    }
    world.pickedFolder = picked.path;
    await openCatalog(tester);
    await tester.tap(find.text('Добавить хранилище'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть папку'));
    await settle(tester);
    expect(find.textContaining('3 файла'), findsOneWidget);
    expect(find.textContaining('заметок среди них нет'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await settle(tester);
    expect(settings.vaultDb, 'stowa');
    expect(world.reopened, isEmpty);

    // согласился — папка открывается, каждый файл станет заметкой
    await tester.tap(find.text('Добавить хранилище'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть папку'));
    await settle(tester);
    await tester.tap(find.text('Всё равно сделать хранилищем'));
    for (var round = 0; round < 200 && world.reopened.isEmpty; round++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await settle(tester);
    expect(settings.vaultPath, picked.path);
    expect(world.reopened, hasLength(1));
  });

  // хозяин 21.11 со снимков: при открытой клавиатуре «Создать» не нажималось — шторка и её
  // содержимое поднимались над клавиатурой оба, кнопка уезжала за край шторки
  testWidgets('«Создать хранилище» при открытой клавиатуре: «Создать» нажимается', (tester) async {
    Directory(p.join(world.files.path, 'Документы')).createSync();
    world.pickedFolder = p.join(world.files.path, 'Документы');
    await openCatalog(tester);
    await tester.tap(find.text('Добавить хранилище'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать новое'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Где создать'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).last);
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать'));
    await settle(tester);
    expect(find.text('Создать хранилище'), findsNothing, reason: 'шторка закрылась по «Создать»');
    expect(Directory(p.join(world.files.path, 'Документы', 'Stowa')).existsSync(), isTrue);
  });

  testWidgets('выбрали папку открытого — «уже открыто», без смены', (tester) async {
    await settings.setVault(obsidian.path, VaultMode.device);
    await settings.openKnownVault(settings.vaults.firstWhere((one) => one.db == 'stowa-obs'), notesHere: 0);
    world.pickedFolder = obsidian.path;
    await openCatalog(tester);
    await tester.tap(find.text('Добавить хранилище'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть папку'));
    await settle(tester);
    expect(find.text('Это хранилище уже открыто'), findsOneWidget);
    expect(world.reopened, isEmpty);
  });

  testWidgets('iPhone: место одно — без «Добавить» и без прежних', (tester) async {
    world.vaultHome = world.files;
    await openCatalog(tester);
    expect(find.text('Добавить хранилище'), findsNothing);
    expect(find.text('Obsidian'), findsNothing);
    expect(find.text('Stowa Sync'), findsOneWidget);
    final row = find.ancestor(of: find.text('«Файлы» → Stowa'), matching: find.byType(InkWell)).first;
    expect(tester.widget<InkWell>(row).onTap, isNull);
  });

  testWidgets('320 точек и крупный шрифт: экран влезает', (tester) async {
    await openCatalog(tester, size: const Size(320, 700), textScale: 1.3);
    expect(tester.takeException(), isNull);
    await tester.drag(pageScroll.last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('«Вложения»: рядом с заметкой, общая папка со своим именем, плохое имя не проходит', (tester) async {
    await openCatalog(tester);
    final row = find.byKey(const ValueKey('storage-attachments'));
    Future<void> openRow() async {
      await tester.scrollUntilVisible(row, 200, scrollable: pageScroll.last);
      await tester.tap(row);
      await tester.pumpAndSettle();
    }

    await openRow();
    // подпись есть и в строке, и в листе: касание — в листе, он сверху
    await tester.tap(find.text('Рядом с заметкой').last);
    await tester.pumpAndSettle();
    expect(readAttachmentSetting(world.files).setting, './');

    await openRow();
    await tester.tap(find.text('В общей папке'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Медиа');
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();
    expect(readAttachmentSetting(world.files).setting, 'Медиа');
    expect(find.descendant(of: row, matching: find.textContaining('Медиа')), findsOneWidget);

    await openRow();
    await tester.tap(find.text('В общей папке'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '.скрытая');
    await tester.tap(find.text('Сохранить').last);
    await tester.pumpAndSettle();
    expect(readAttachmentSetting(world.files).setting, 'Медиа');
    expect(find.text('Такое имя не подойдёт: без точки в начале и без «..».'), findsOneWidget);
  });
}
