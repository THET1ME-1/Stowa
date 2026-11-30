import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/app_downloads.dart';
import 'package:stowa/features/settings/apps_sheet.dart';

import '../../helpers/test_app.dart';

void main() {
  group('downloads.json', () {
    test('пустые и чужие значения — «Скоро», https-ссылка — скачать', () {
      final downloads = AppDownloads.fromJson({
        'windows': 'https://github.com/THET1ME-1/Stowa/releases/download/v1/Stowa.exe',
        'macos': null,
        'linux': '',
        'android': 'http://example.com/a.apk',
        'iphone': 'не ссылка',
        'symbian': 'https://example.com',
      });
      expect(downloads.links.keys, [AppPlatform.windows]);
      expect(downloads.linkOf(AppPlatform.windows)!.host, 'github.com');
    });

    test('не словарь — все «Скоро»', () {
      expect(AppDownloads.fromJson(null).links, isEmpty);
      expect(AppDownloads.fromJson([1, 2]).links, isEmpty);
    });

    test('файл на сайте разбирается и пока без ссылок', () {
      final downloads = AppDownloads.fromJson({'windows': null, 'macos': null, 'linux': null, 'android': null, 'iphone': null});
      expect(downloads.links, isEmpty);
    });
  });

  group('окно', () {
    late TestWorld world;
    setUp(() => world = TestWorld());
    tearDown(() => world.dispose());

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 880);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(
        world.wrap(Builder(builder: (context) => Center(child: FilledButton(onPressed: () => showAppsSheet(context), child: const Text('открыть'))))),
      );
      await tester.tap(find.text('открыть'));
      await tester.pumpAndSettle();
    }

    testWidgets('все пять систем «Скоро», пока ссылок нет', (tester) async {
      await open(tester);
      expect(find.text('Приложения Stowa'), findsOneWidget);
      expect(find.text('На компьютер'), findsOneWidget);
      expect(find.text('На телефон'), findsOneWidget);
      for (final platform in AppPlatform.values) {
        expect(find.descendant(of: find.byKey(ValueKey('apps-${platform.name}')), matching: find.text('Скоро')), findsOneWidget);
      }
      expect(find.text('Скачать'), findsNothing);
      expect(find.text('stowa.work/download'), findsOneWidget);
    });

    testWidgets('вышла сборка — у её системы «Скачать»', (tester) async {
      world.appDownloads = AppDownloads({AppPlatform.android: Uri.parse('https://github.com/THET1ME-1/Stowa/releases/latest')});
      await open(tester);
      expect(find.descendant(of: find.byKey(const ValueKey('apps-android')), matching: find.text('Скачать')), findsOneWidget);
      expect(find.text('Скоро'), findsNWidgets(4));
    });
  });
}
