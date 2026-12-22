/// «Составь график веса», «диаграмма трат по месяцам» — без ИИ: слово «график» и показатель.
/// Сложнее этого (сравнить, отобрать, объяснить) — просьба к модели.
library;

import 'chart.dart';
import 'measures.dart';
import 'search_query.dart' show isServiceWord;
import 'word_forms.dart';

Set<String> _set(String words) => {for (final word in words.split(' ')) if (word.isNotEmpty) foldText(word)};

final _chart = _set('график графика графики графік графіка chart graph plot grafic graficul grafico gráfico gráfica wykres wykresu diagramm grafik');
final _ring = _set('диаграмма диаграмму кольцо кольцевая круговая діаграма діаграму кільце pie ring donut diagram diagrama inel pierścień kreisdiagramm anillo');
final _bars = _set('столбцы столбики гистограмма стовпці bars bar histogram coloane słupki balken barras');
final _days = _set('календарь календарём календар calendar kalendarz kalender calendario');
final _path = _set('путь прогресс шлях прогрес progress path progres postęp fortschritt progreso');
final _levels = _set('высоты высот уровни уровней висоти рівні levels heights niveluri poziomy stufen niveles');
final _months = _set('месяц месяцам месяцы місяцям місяць month months monthly luni lunar miesiącach miesiące monat monaten monaten meses mes mensual');
final _asks = _set(
  'составь составьте создай сделай построй нарисуй покажи собери хочу нужен склади створи зроби побудуй намалюй покажи make create build draw show plot want need '
  'fă creează desenează arată zrób stwórz utwórz narysuj pokaż erstelle mach zeichne zeig haz crea dibuja muestra',
);
final _money = _set('траты трат тратам расходы расходов деньги денег витрати витрат гроші spending expenses expense money cheltuieli cheltuielilor bani wydatki wydatków pieniądze ausgaben geld gastos dinero');
final _income = _set('доходы доходов доход продажи продаж зарплата зарплаты доходи доходів income sales revenue salary venituri vânzări przychody przychodów sprzedaż einnahmen einkommen verkäufe ingresos ventas');
// «график веса всего», «мой вес за всё время»: на смысл не влияют
final _light = _set('мой моя моего моей моих мои всего всё все весь время всему общий my all time overall total mein mi mis za от до цель целью goal target ціль obiectiv cel ziel meta кг kg lb моїй');
final _goal = RegExp(r'(?:цел\p{L}*|ціл\p{L}*|goal|target|obiectiv\p{L}*|cel|ziel|meta|до|to|до цели)\D{0,8}(\d{1,6}(?:[.,]\d+)?)', unicode: true, caseSensitive: false);

/// Настройка графика из просьбы; null — просьба не про график или простым словам не поддаётся.
/// [ownKeys] — свои показатели, по которым записи уже есть.
ChartSpec? chartCue(String text, {Set<String> ownKeys = const {}}) {
  if (text.length > 120) return null;
  final words = [for (final match in RegExp(r'\p{L}+', unicode: true).allMatches(text)) match.group(0)!];
  if (words.length < 2 || words.length > 9) return null;
  ChartKind? kind;
  var asked = false, monthly = false;
  final about = <String>{};
  final (own, rest) = ownNamed(words, ownKeys);
  final consumption = saysConsumption(text);
  if (own != null) about.add(own);
  if (consumption) about.add('consumption');
  for (final word in rest) {
    if (consumption && isConsumptionWord(word)) continue;
    final folded = foldText(word);
    if (_chart.contains(folded)) {
      asked = true;
    } else if (_ring.contains(folded)) {
      (asked, kind) = (true, ChartKind.ring);
    } else if (_bars.contains(folded)) {
      (asked, kind) = (true, ChartKind.bars);
    } else if (_days.contains(folded)) {
      (asked, kind) = (true, ChartKind.days);
    } else if (_path.contains(folded)) {
      (asked, kind) = (true, ChartKind.path);
    } else if (_levels.contains(folded)) {
      (asked, kind) = (true, ChartKind.levels);
    } else if (_months.contains(folded)) {
      monthly = true;
    } else if (_money.contains(folded)) {
      about.add('money');
    } else if (_income.contains(folded)) {
      about.add('income');
    } else if (metricOf(word) case final key?) {
      about.add(key);
    } else if (ownByWord(word, ownKeys) case final key?) {
      about.add(key);
    } else if (!_asks.contains(folded) && !_light.contains(folded) && !isServiceWord(folded)) {
      // незнакомое слово: «график отпусков», «график работы магазина»
      return null;
    }
  }
  if (!asked || about.length != 1) return null;
  final of = about.single;
  // «купить календарь» без показателя сюда не доходит
  final said = _goal.firstMatch(text)?.group(1);
  final goal = said == null ? null : double.tryParse(said.replaceAll(',', '.'));
  final picked = monthly ? ChartKind.bars : kind ?? kindFor(of);
  return ChartSpec(kind: picked, of: of, unit: of == 'weight' ? 'kg' : null, goal: picked.hasGoal ? goal : null);
}
