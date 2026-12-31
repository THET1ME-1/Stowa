import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/core/widgets/undo_snack.dart';
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/models.dart';

import '../../helpers/test_app.dart';

/// Выключатель корзины и сообщения о действиях (27.12.2026).
void main() {
  late TestWorld world;
  setUp(() => world = TestWorld());
  tearDown(() async {
    actionToastsOn = true;
    await world.dispose();
  });

  Future<void> note(String id, String title) => world.db.into(world.db.items).insert(
    ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(title), createdAt: world.now, updatedAt: world.now),
  );
  Future<List<Item>> rows() => world.db.select(world.db.items).get();

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.app());
    await tester.pumpAndSettle();
  }

  // долгое нажатие на карточку и пункт листа
  Future<void> act(WidgetTester tester, String title, String action) async {
    await tester.longPress(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  test('у приложения сообщения о действиях выключены, корзина включена', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    expect(settings.actionToasts, isFalse);
    expect(settings.trashOn, isTrue);
  });

  testWidgets('сообщения выключены: удалил — молча, заметка в корзине', (tester) async {
    world.actionToasts = false;
    await note('a', 'Старая мысль');
    await open(tester);
    await act(tester, 'Старая мысль', 'Удалить');
    expect(find.text('Старая мысль'), findsNothing);
    expect(find.text('Отменить'), findsNothing);
    expect((await rows()).single.deletedAt, isNotNull);
  });

  testWidgets('сообщения включены: удалил — «Отменить» возвращает', (tester) async {
    await note('a', 'Старая мысль');
    await open(tester);
    await act(tester, 'Старая мысль', 'Удалить');
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect((await rows()).single.deletedAt, isNull);
  });

  testWidgets('корзина выключена: сперва вопрос, отказ оставляет заметку, согласие стирает', (tester) async {
    world.trashOn = false;
    await note('a', 'Старая мысль');
    await open(tester);
    await act(tester, 'Старая мысль', 'Удалить');
    expect(find.textContaining('насовсем?'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect((await rows()).single.deletedAt, isNull);

    // отказ выбора не снимает
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('purge-yes')));
    // файлы стираются на настоящем диске
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(find.text('Отменить'), findsNothing);
    expect(await rows(), isEmpty);
  });

  testWidgets('сообщения выключены: закинул в строке — заметка в ленте, плашки нет', (tester) async {
    world.actionToasts = false;
    await open(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Купить лампу');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закинуть').last);
    await tester.pumpAndSettle();
    expect(await rows(), hasLength(1));
    expect(find.text('Отменить'), findsNothing);
    expect(find.text('Купить лампу'), findsWidgets);
  });

  testWidgets('ошибка и единственный путь назад показываются и без сообщений', (tester) async {
    actionToastsOn = false;
    late ScaffoldMessengerState messenger;
    await tester.pumpWidget(
      world.wrap(
        Builder(
          builder: (context) {
            messenger = ScaffoldMessenger.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    showUndo(messenger, message: 'Закрепил', label: 'Отменить', onUndo: () {}, plain: true);
    showNote(messenger, 'Скопировал', plain: true);
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
    showUndo(messenger, message: 'Удалил тег', label: 'Вернуть', onUndo: () {});
    await tester.pumpAndSettle();
    expect(find.text('Удалил тег'), findsOneWidget);
    showNote(messenger, 'Не сохранилось');
    await tester.pumpAndSettle();
    expect(find.text('Не сохранилось'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  // новая плашка с «Отменить» должна сама решить, можно ли её выключить: обычная — `plain: true`,
  // остальное — в этом списке, с причиной
  test('плашки без plain — только из списка', () {
    const kept = {
      // удалённое мимо корзины: другого пути назад нет
      'tagDeleted', 'ruleDeleted', 'folderDeleted', 'folderRemovals', 'smartDeleted', 'propertyRemoved', 'readerRemoved', 'canvasDeleted', 'canvasEdgeDeleted', 'vaultForgotten', 'relatedHidden',
      // ссылка стирается на сервере, только когда плашка ушла без отмены
      'shareLinkRemoved',
      // завела папку и разложила в неё пачку: руками не разобрать
      'suggestDone',
      // сняла разом десятки давних напоминаний: по одному не вернуть
      'plansCleared',
      // следующий шаг, а не сообщение
      'placesMissingKind', 'shoppingReady', 'linkMissing', 'remindPlaceNeedsAlways', 'reminderNeedsExact',
      // итог работы ИИ и его отказ
      'askDoneOne', 'askFailText',
    };
    final wrong = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.dart'))) {
      final text = file.readAsStringSync();
      for (final match in RegExp(r'\bshowUndo\(').allMatches(text)) {
        var depth = 0, end = match.end - 1;
        do {
          if (text[end] == '(') depth++;
          if (text[end] == ')') depth--;
          end++;
        } while (depth > 0);
        final call = text.substring(match.start, end);
        if (call.contains('ScaffoldMessengerState messenger, {') || call.contains('plain: true') || kept.any(call.contains)) continue;
        wrong.add('${file.path}: ${call.split('\n').take(4).join(' ')}');
      }
    }
    expect(wrong, isEmpty);
  });
}
