// Кадры трёх видов главной (стикеры, чат с собой, лента по дням) с настоящими шрифтами.
// Запуск: TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/home_layout_preview_test.dart
// Картинки ложатся в build/previews/home-layout/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart' show HomeLayout, MemoryKeyStore, SettingsRepository, VaultMode;
import 'package:stowa/domain/known_vaults.dart' show KnownVault;
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/home/folder_shelf.dart' show FolderPill;
import 'package:stowa/features/home/note_timeline.dart' show NoteCard;

import '../../test/helpers/test_app.dart';

final _out = Directory('build/previews/home-layout');

Future<void> loadPreviewFonts() async {
  for (final family in ['Onest', 'Unbounded', 'StowaSymbols', 'StowaSymbolsFilled']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// Заглушка вместо фото: градиент и круг.
Future<void> _photo(String path, Color from, Color to, {int width = 240, int height = 240}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  canvas.drawRect(rect, Paint()..shader = LinearGradient(colors: [from, to], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(rect));
  canvas.drawCircle(Offset(width * 0.62, height * 0.4), width * 0.22, Paint()..color = Colors.white.withValues(alpha: 0.35));
  final image = await recorder.endRecording().toImage(width, height);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

/// Неделя заметок разного вида: фото, ссылка, список, длинный текст, напоминание, без папки.
/// Те же заметки берёт и кадр календаря на сайте (`desk_calendar_preview_test.dart`).
Future<void> seedHomeLayout(TestWorld world) async {
  final db = world.db;
  final now = world.now;
  await _photo(p.join(world.files.path, 'attachments/p1/0_photo.png'), const Color(0xFFB86B4B), const Color(0xFFE8B07A), height: 300);
  await _photo(p.join(world.files.path, 'attachments/p2/0_photo.png'), const Color(0xFF3F6F5A), const Color(0xFF9CC9A0), width: 320, height: 200);
  await _photo(p.join(world.files.path, 'attachments/p3/0_photo.png'), const Color(0xFF5B5F97), const Color(0xFFB8B5E8));

  await db.into(db.folders).insert(FoldersCompanion.insert(id: 'work', name: 'Работа', icon: 'work', shape: 'cookie9', color: const Value('rose')));
  await db.into(db.folders).insert(FoldersCompanion.insert(id: 'study', name: 'Учёба', icon: 'school', shape: 'pill', color: const Value('tangerine'), sortOrder: const Value(1)));
  await db.into(db.folders).insert(FoldersCompanion.insert(id: 'books', name: 'Литература', icon: 'menu_book', shape: 'gem', color: const Value('mint'), sortOrder: const Value(2)));
  await db.into(db.folders).insert(FoldersCompanion.insert(id: 'food', name: 'Рецепты', icon: 'restaurant', shape: 'squircle', color: const Value('amber'), sortOrder: const Value(3)));
  await db.into(db.folders).insert(FoldersCompanion.insert(id: 'shop', name: 'Покупки', icon: 'shopping_cart', shape: 'cookie6', color: const Value('lime'), sortOrder: const Value(4)));
  await db.into(db.folders).insert(FoldersCompanion.insert(id: 'ideas', name: 'Идеи', icon: 'lightbulb', shape: 'cookie9', color: const Value('violet'), sortOrder: const Value(5)));

  Future<void> item(String id, String title, Duration ago, {ItemKind kind = ItemKind.note, String body = '', String? url, String? folder, String? photo, DateTime? remind, SortedBy by = SortedBy.user}) async {
    await db.into(db.items).insert(ItemsCompanion.insert(
          id: id,
          kind: kind,
          title: title,
          body: Value(body.isEmpty ? title : body),
          url: Value(url),
          folderId: Value(folder),
          sortedBy: Value(by),
          reminderAt: Value(remind),
          createdAt: now.subtract(ago),
          updatedAt: now,
        ));
    if (photo != null) {
      await db.into(db.attachments).insert(AttachmentsCompanion.insert(id: 'a$id', itemId: id, path: 'attachments/$photo/0_photo.png', mime: 'image/png', size: 1));
    }
  }

  const h = Duration(hours: 1);
  await item('v1', 'Позвонить Сане насчёт сервера', h * 0.5, folder: 'work', by: SortedBy.ai, body: 'Позвонить Сане насчёт сервера\nспросить, когда посмотрит новые экраны главной');
  await item('l1', 'Как сделать суперобложку для книги своими руками', h * 1.5, kind: ItemKind.link, url: 'https://www.youtube.com/watch?v=1', folder: 'books', by: SortedBy.similar);
  await item('s1', 'Купить к выходным', h * 3, folder: 'shop', by: SortedBy.rule, body: '- [x] Молоко 3,2 %\n- [ ] Хлеб бородинский\n- [ ] Сыр\n- [ ] Яйца\n- [ ] Бананы');
  await item('p1', 'Пирог с малиной от бабушки', h * 4.5, folder: 'food', photo: 'p1', body: 'Пирог с малиной от бабушки\nТесто на кефире, ягоды не размораживать, 40 минут при 180°');
  await item('y1', 'Вишнёк — вишнёвый сок', h * 24, folder: 'work');
  await item('y2', 'Купить тетради к паре', h * 26, folder: 'study', by: SortedBy.rule);
  await item(
    'y3',
    'Вырубать лес в Сибири для Китая',
    h * 30,
    folder: 'ideas',
    body: 'Вырубать лес в Сибири для Китая\nНе вырубать, а брать ещё. Посчитать, сколько леса уходит за год и сколько успевает вырасти.\nПотом сравнить с Канадой и Финляндией.\nИ с тем, сколько сажают обратно.',
  );
  await item('t1', 'Как можно на книгу руками бумажную обложку поверх настоящей?', h * 72, folder: 'books', remind: now.add(const Duration(days: 4, hours: 2)));
  await item('t2', 'Виноградник у дяди в Кодрах', h * 74, photo: 'p2', body: 'Виноградник у дяди в Кодрах\nСорт фетяска, собирать в конце сентября');
  await item('w1', 'Подарить Сане столик, петлички, подставку для камеры', h * 96, folder: 'ideas');
  await item('w2', 'Сайт, где поиск по товарам показывает цены на всех маркетплейсах', h * 97, folder: 'work', photo: 'p3');
  await item('w3', 'Мысль без папки, просто записал', h * 98);
}

Future<void> _shot(WidgetTester tester, String name) async {
  final images = tester.widgetList<Image>(find.byType(Image)).toList();
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    imageCache.clear();
    for (final image in images) {
      await precacheImage(image.image, context).timeout(const Duration(seconds: 3), onTimeout: () => debugPrint('не дождался ${image.image}'));
    }
  });
  for (var round = 0; round < 6; round++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File(p.join(_out.path, '$name.png')).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadPreviewFonts);

  late TestWorld world;
  setUp(() => world = TestWorld(now: DateTime(2026, 12, 6, 15, 10)));
  tearDown(() => world.dispose());

  Future<void> open(WidgetTester tester, HomeLayout layout, double width) async {
    world.homeLayout = layout;
    // в шапке — имя открытого хранилища, как на сайте
    world.vaults = (current: 'stowa-a1', all: const [KnownVault(path: '/storage/emulated/0/Documents/College', mode: VaultMode.device, db: 'stowa-a1')]);
    tester.view.physicalSize = Size(width, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: world.app()));
    await tester.pumpAndSettle();
  }

  for (final layout in HomeLayout.values) {
    for (final width in [320.0, 360.0, 412.0]) {
      testWidgets('${layout.name} $width', (tester) async {
        await tester.runAsync(() => seedHomeLayout(world));
        await open(tester, layout, width);
        await _shot(tester, '${layout.name}-${width.round()}-1');
        // ниже по ленте (у чата — выше): старые дни
        await tester.drag(find.byType(Scrollable).first, Offset(0, layout == HomeLayout.chat ? 700 : -700));
        await tester.pumpAndSettle();
        await _shot(tester, '${layout.name}-${width.round()}-2');
      });
    }
  }

  // выбор удержанием: две заметки, потом ещё и папка. Имя кадров — «choosing»
  for (final layout in HomeLayout.values) {
    for (final width in [320.0, 392.0]) {
      testWidgets('choosing ${layout.name} $width', (tester) async {
        await tester.runAsync(() => seedHomeLayout(world));
        await open(tester, layout, width);
        await tester.longPress(find.byType(NoteCard).hitTestable().first);
        await tester.pumpAndSettle();
        await _shot(tester, 'choosing-${layout.name}-${width.round()}-1');
        await tester.longPress(find.byType(FolderPill).first);
        await tester.pumpAndSettle();
        await _shot(tester, 'choosing-${layout.name}-${width.round()}-2');
      });
    }
  }

  testWidgets('choosing desk', (tester) async {
    await tester.runAsync(() => seedHomeLayout(world));
    await open(tester, HomeLayout.stickers, 1440);
    await tester.longPress(find.byType(NoteCard).first);
    await tester.pumpAndSettle();
    await _shot(tester, 'choosing-desk');
  });

  // верх свёрнут: в чате остаётся строка закреплённых, в других видах — полоска возврата;
  // стрелка над строкой ввода после листания. Имя кадров — «folded»
  for (final layout in HomeLayout.values) {
    for (final width in [320.0, 392.0]) {
      testWidgets('folded ${layout.name} $width', (tester) async {
        await tester.runAsync(() => seedHomeLayout(world));
        await (world.db.update(world.db.items)..where((row) => row.id.equals('w1'))).write(ItemsCompanion(pinnedAt: Value(world.now)));
        world.chatReplies = width > 320;
        world.homeTopFolded = true;
        await open(tester, layout, width);
        await _shot(tester, 'folded-${layout.name}-${width.round()}-1');
        await tester.drag(find.byType(CustomScrollView), Offset(0, layout == HomeLayout.chat ? 900 : -900));
        await tester.pumpAndSettle();
        await _shot(tester, 'folded-${layout.name}-${width.round()}-2');
      });
    }
  }

  testWidgets('folding middle', (tester) async {
    // ignore: invalid_use_of_visible_for_testing_member — кадры снимает flutter test
    SharedPreferences.setMockInitialValues({'returns_asked': true, 'home_layout': 'chat'});
    world.settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await tester.runAsync(() => seedHomeLayout(world));
    await open(tester, HomeLayout.chat, 392);
    await _shot(tester, 'folding-0');
    await tester.tap(find.byTooltip('Свернуть верх'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
    await tester.runAsync(() async {
      final png = await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png);
      File(p.join(_out.path, 'folding-1.png')).writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpAndSettle();
  });

  // чат с закреплёнными: календарь, под ним строка «1 из 3» с делениями и кнопкой списка
  for (final width in [320.0, 412.0]) {
    testWidgets('chat pinned $width', (tester) async {
      await tester.runAsync(() async {
        await seedHomeLayout(world);
        for (final (index, id) in ['y1', 'w1', 'y2'].indexed) {
          await (world.db.update(world.db.items)..where((row) => row.id.equals(id))).write(ItemsCompanion(pinnedAt: Value(world.now.subtract(Duration(minutes: index)))));
        }
      });
      await open(tester, HomeLayout.chat, width);
      // первым в строке — напоминание, белое; палец вверх — закреплённая
      await _shot(tester, 'chat-pinned-${width.round()}-1');
      await tester.drag(find.byKey(const ValueKey('chat-pin-bar')), const Offset(0, -60));
      await tester.pumpAndSettle();
      await _shot(tester, 'chat-pinned-${width.round()}-2');
      await tester.drag(find.byKey(const ValueKey('chat-pin-bar')), const Offset(0, -60));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('chat-pin-all')));
      await tester.pumpAndSettle();
      await _shot(tester, 'chat-pinned-${width.round()}-3');
    });
  }
}
