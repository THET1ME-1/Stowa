import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stowa/core/theme/app_theme.dart';
import 'package:stowa/data/providers.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/note_numbers.dart';
import 'package:stowa/features/charts/chart_view.dart';
import 'package:stowa/l10n/app_localizations.dart';

/// Примерные записи всякого рода: группы, сумма, среднее, еда, счётчик, своё.
List<Measure> sampleMeasures(DateTime now) {
  final random = Random(5);
  final rows = <Measure>[];
  void add(int back, String key, double value, {String? unit, String? group, String label = ''}) =>
      rows.add(Measure(itemId: 'n', key: key, value: value, unit: unit, group: group, at: now.subtract(Duration(days: back, hours: 1)), label: label));
  for (var back = 420; back >= 0; back -= 3) {
    add(back, 'weight', 97 - (420 - back) / 420 * 12.4 + random.nextDouble() * .8, unit: 'kg');
  }
  const groups = ['food', 'home', 'cafe', 'transport', 'other'];
  for (var back = 230; back >= 0; back -= 2) {
    add(back, 'money', 60.0 + random.nextInt(300), unit: 'MDL', group: groups[random.nextInt(groups.length)], label: 'такси');
  }
  for (var back = 100; back >= 0; back--) {
    add(back, 'sleep', 5.5 + random.nextInt(8) / 2, unit: 'h');
    add(back, 'steps', 3000.0 + random.nextInt(9000));
    if (back.isEven) add(back, 'workout', 20.0 + random.nextInt(8) * 10, unit: 'min', group: const ['run', 'gym', 'yoga'][random.nextInt(3)], label: 'бег');
    add(back, 'calories', 1700.0 + random.nextInt(900), unit: 'kcal');
    add(back, 'protein', 70.0 + random.nextInt(50), unit: 'g');
    add(back, 'fat', 40.0 + random.nextInt(40), unit: 'g');
    add(back, 'carbs', 150.0 + random.nextInt(120), unit: 'g');
    add(back, 'x:настроен', 4.0 + random.nextInt(6), label: 'Настроение');
  }
  for (var month = 9; month >= 0; month--) {
    add(month * 30, 'mileage', 120500.0 + (9 - month) * 830 + random.nextInt(300), unit: 'km');
    add(month * 30 + 2, 'income', 15000.0 + random.nextInt(9000), unit: 'MDL');
  }
  return rows;
}

const sampleKeys = ['weight', 'money', 'income', 'steps', 'sleep', 'workout', 'calories', 'mileage', 'x:настроен'];

Widget chartStage(List<Measure> rows, DateTime now, Widget child, {double text = 1}) => ProviderScope(
  overrides: [
    measuresProvider.overrideWith((ref) => Stream.value(rows)),
    clockProvider.overrideWithValue(() => now),
    insightProvider.overrideWith((ref, of) => null),
  ],
  child: MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('ru'),
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    builder: (context, page) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)), child: page!),
    home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child)),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('ru'));
  final now = DateTime(2026, 12, 22, 12);

  // хозяин 23.12.2026: «Все 6 видов для всех данных должны быть доступны»
  for (final (width, text) in [(320.0, 1.0), (412.0, 1.0), (320.0, 1.3)]) {
    testWidgets('шесть видов на любых данных, экран $width, буквы $text', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      final rows = sampleMeasures(now);
      for (final of in sampleKeys) {
        for (final list in [rows, [rows.lastWhere((one) => one.key == of)], const <Measure>[]]) {
          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: chartStage(list, now, text: text, Column(
                children: [
                  for (final kind in ChartKind.values)
                    for (final goal in [null, if (kind.hasGoal) (list.lastOrNull?.value ?? 10) * .9]) ...[
                      ChartView(spec: ChartSpec(kind: kind, of: of, goal: goal), onChange: (_) {}),
                      // половина колонки стикеров
                      SizedBox(width: 118, child: ChartMini(spec: ChartSpec(kind: kind, of: of, goal: goal), surface: Colors.black)),
                    ],
                ],
              )),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$of, записей ${list.length}');
          expect(find.byType(ChartView), findsNWidgets(ChartKind.values.length + 3));
        }
      }
    });
  }

  testWidgets('шесть видов по числам заметки: длинные названия на узком экране не роняют вёрстку', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    addTearDown(tester.view.reset);
    for (final lines in ['- Аренда квартиры в центре города: 12 300 лей\n- Еда: 4 200 лей\n- Связь: 120 лей\n- Спорт: 45,5 лей', '- одна: 5', '']) {
      for (final kind in ChartKind.values) {
        final spec = ChartSpec(kind: kind, of: noteKey), body = '${chartBlock(spec)}\n$lines';
        await tester.pumpWidget(KeyedSubtree(
          key: UniqueKey(),
          child: chartStage(const [], now, Column(children: [ChartView(spec: spec, note: body, onChange: (_) {}), SizedBox(width: 118, child: ChartMini(spec: spec, note: body, surface: Colors.black))])),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${kind.name}: $lines');
        if (lines.isEmpty) expect(find.textContaining('Напиши в этой заметке'), findsWidgets);
        if (lines.isNotEmpty && kind == ChartKind.days) expect(find.textContaining('Календарю нужны даты'), findsOneWidget);
      }
    }
  });

  testWidgets('меню предлагает все шесть видов весу и тратам', (tester) async {
    for (final of in ['weight', 'money', 'sleep']) {
      await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: chartStage(sampleMeasures(now), now, ChartView(spec: ChartSpec(kind: ChartKind.line, of: of), onChange: (_) {}))));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('chart-menu')));
      await tester.pumpAndSettle();
      for (final name in ['Линия к цели', 'Путь к цели', 'Три высоты', 'Кольцо', 'Столбцы по месяцам', 'Календарь дней']) {
        expect(find.text(name), findsOneWidget, reason: '$of: $name');
      }
    }
  });

  testWidgets('кольцо сна: пределы с единицей и дни, касание показывает записи', (tester) async {
    await tester.pumpWidget(chartStage(sampleMeasures(now), now, const ChartView(spec: ChartSpec(kind: ChartKind.ring, of: 'sleep'))));
    await tester.pumpAndSettle();
    expect(find.textContaining('6–7\u00a0ч'), findsOneWidget);
    await tester.tap(find.textContaining('6–7\u00a0ч'));
    await tester.pumpAndSettle();
    expect(find.textContaining('6–7\u00a0ч'), findsNWidgets(2));
  });
}
