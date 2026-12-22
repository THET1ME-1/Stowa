import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/chart_cue.dart';
import 'package:stowa/domain/measures.dart';

void main() {
  (ChartKind, String)? cue(String text, {Set<String> own = const {}}) {
    final spec = chartCue(text, ownKeys: own);
    return spec == null ? null : (spec.kind, spec.of);
  }

  test('просьба о графике узнаётся без ИИ на языках приложения', () {
    expect(cue('составь график веса'), (ChartKind.line, 'weight'));
    expect(cue('Составь график веса всего'), (ChartKind.line, 'weight'));
    expect(cue('график сна'), (ChartKind.line, 'sleep'));
    expect(cue('диаграмма трат'), (ChartKind.ring, 'money'));
    expect(cue('покажи график расходов по месяцам'), (ChartKind.bars, 'money'));
    expect(cue('календарь тренировок'), (ChartKind.days, 'workout'));
    expect(cue('make a weight chart'), (ChartKind.line, 'weight'));
    expect(cue('spending chart by month'), (ChartKind.bars, 'money'));
    expect(cue('Diagramm Gewicht'), (ChartKind.line, 'weight'));
    expect(cue('wykres wagi'), (ChartKind.line, 'weight'));
    expect(cue('grafic greutate'), (ChartKind.line, 'weight'));
    expect(cue('gráfico de peso'), (ChartKind.line, 'weight'));
    expect(cue('графік ваги'), (ChartKind.line, 'weight'));
    expect(cue('график калорий'), (ChartKind.line, 'calories'));
    expect(cue('покажи калории по месяцам столбцы'), (ChartKind.bars, 'calories'));
    expect(cue('calorie chart'), (ChartKind.line, 'calories'));
    expect(cue('график белков'), (ChartKind.line, 'protein'));
  });

  test('цель из той же просьбы', () {
    expect(chartCue('график веса, цель 80')?.goal, 80);
    expect(chartCue('график веса до 78 кг')?.goal, 78);
  });

  test('свой показатель — только если такие записи есть', () {
    expect(cue('график настроения'), isNull);
    expect(cue('график настроения', own: {ownKey('Настроение')}), (ChartKind.line, ownKey('настроение')));
  });

  test('не просьба и сложная просьба — мимо', () {
    for (final text in ['график отпусков', 'график работы магазина 9 18', 'вес 84', 'составь список дел', 'купить календарь', 'график веса и сна за отпуск в сравнении с прошлым годом', '']) {
      expect(cue(text), isNull, reason: text);
    }
  });
}
