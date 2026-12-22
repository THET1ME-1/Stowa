import 'dart:ui' show Locale;

import 'package:intl/intl.dart';

import '../../domain/chart.dart';
import '../../domain/chart_svg.dart';
import '../../domain/insight.dart';
import '../../domain/measures.dart';
import '../../domain/money.dart' show currencyOf;
import '../../domain/note_numbers.dart' show noteKey, ownPart;
import '../../l10n/app_localizations.dart';

/// Название показателя: «Вес», «Траты»; своё — словом человека из записей.
String chartName(L l, String of, {Iterable<Measure> rows = const []}) => switch (currentKey(of)) {
  'calories' => l.chartOfCalories,
  'protein' => l.chartOfProtein,
  'fat' => l.chartOfFat,
  'carbs' => l.chartOfCarbs,
  'weight' => l.chartOfWeight,
  'sleep' => l.chartOfSleep,
  'steps' => l.chartOfSteps,
  'water' => l.chartOfWater,
  'pulse' => l.chartOfPulse,
  'pressure' => l.chartOfPressure,
  'pressure_low' => l.chartOfPressureLow,
  'mileage' => l.chartOfMileage,
  'fuel' => l.chartOfFuel,
  'consumption' => l.chartOfConsumption,
  'workout' => l.chartOfWorkout,
  'money' => l.chartOfMoney,
  'income' => l.chartOfIncome,
  noteKey => l.chartOfNote,
  _ => _capital(rows.where((one) => one.key == of && one.label.isNotEmpty).lastOrNull?.label ?? of.replaceFirst('x:', '')),
};

String _capital(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String chartTitle(L l, ChartSpec spec, {Iterable<Measure> rows = const []}) => spec.title ?? chartName(l, spec.of, rows: rows);

String chartUnit(L l, String? unit) => switch (unit) {
  null => '',
  'kg' => l.unitKg,
  'lb' => l.unitLb,
  'h' => l.unitH,
  'min' => l.unitMin,
  'km' => l.unitKm,
  'mi' => l.unitMi,
  'l' => l.unitL,
  'p' => l.unitP,
  'kcal' => l.unitKcal,
  'g' => l.unitG,
  'x' => l.unitX,
  // лей по-русски и по-украински — «лей», знаки остальных валют общие
  'MDL' => l.localeName.startsWith('ru') || l.localeName.startsWith('uk') ? 'лей' : 'lei',
  'RON' => 'lei',
  'USD' => r'$',
  'EUR' => '€',
  'GBP' => '£',
  'RUB' => '₽',
  'UAH' => '₴',
  'PLN' => 'zł',
  _ => compoundUnitText(unit, cyrillic: l.localeName.startsWith('ru') || l.localeName.startsWith('uk')),
};

/// Часть кольца: группа, «Белки», «Ноябрь 2026» или пределы «80–82 кг» ([unit] — их единица).
String chartPart(L l, String key, {String? unit}) => switch (key) {
  _ when nutrients.contains(key) => chartName(l, key),
  _ when ownPart(key) != null => ownPart(key)!,
  _ when monthOfPart(key) != null => _capital('${chartMonth(l, monthOfPart(key)!)} ${monthOfPart(key)!.year}'),
  _ when rangeOf(key) != null => _rangeText(l, rangeOf(key)!, unit),
  'food' => l.chartPartFood,
  'cafe' => l.chartPartCafe,
  'home' => l.chartPartHome,
  'transport' => l.chartPartTransport,
  'health' => l.chartPartHealth,
  'clothes' => l.chartPartClothes,
  'fun' => l.chartPartFun,
  'run' => l.chartPartRun,
  'gym' => l.chartPartGym,
  'yoga' => l.chartPartYoga,
  'swim' => l.chartPartSwim,
  'bike' => l.chartPartBike,
  'walk' => l.chartPartWalk,
  'earlier' => l.chartPartEarlier,
  _ => l.chartPartOther,
};

String _rangeText(L l, (double, double) range, String? unit) {
  final (low, high) = range;
  // пределы веса бывают по две десятых: `chartNumber` у сотен дробь срезает
  String number(double value) => NumberFormat('#,##0.##', l.localeName).format(value);
  final sign = chartUnit(l, unit);
  return '${low == high ? number(low) : '${number(low)}–${number(high)}'}${sign.isEmpty ? '' : (unit == '%' ? '%' : '\u00a0$sign')}';
}

/// «+1,2», «−0,9»: насколько изменилось.
String chartChange(L l, double value) => '${value > 0 ? '+' : (value < 0 ? '−' : '')}${chartNumber(l, value.abs())}';

/// «Когда сон меньше 6 ч, калории в среднем больше на 400 ккал». Фраза целиком — своя у каждого
/// языка. [of] — о чём график, [label] — его название, если показатель свой.
String insightText(L l, String of, Insight found, {String label = ''}) {
  // существительные немецкого — с заглавной
  String lower(String name) => l.localeName.startsWith('de') || name.isEmpty ? name : name[0].toLowerCase() + name.substring(1);
  String named(String key, String own) => lower(key.startsWith('x:') && own.isNotEmpty ? own : chartName(l, key));
  final cause = named(found.cause, found.label), effect = named(of, label);
  // две значащие цифры: «на 440», а не «на 439» — среднее по дням точнее и не бывает
  final diff = chartValue(l, double.parse(found.difference.abs().toStringAsPrecision(2)), found.effectUnit);
  final more = found.difference > 0;
  if (found.below case final below?) {
    final value = chartValue(l, below, found.unit);
    return more ? l.insightBelowMore(cause, value, effect, diff) : l.insightBelowLess(cause, value, effect, diff);
  }
  return more ? l.insightWithMore(cause, effect, diff) : l.insightWithLess(cause, effect, diff);
}

String chartExample(L l, ChartSpec spec, {Iterable<Measure> rows = const []}) => switch (currentKey(spec.of)) {
  'calories' => l.chartExampleCalories,
  'protein' || 'fat' || 'carbs' => '${chartTitle(l, spec, rows: rows)}: 30 ${l.unitG}',
  'weight' => l.chartExampleWeight,
  'money' => l.chartExampleMoney,
  'income' => l.chartExampleIncome,
  'workout' => l.chartExampleWorkout,
  'sleep' => l.chartExampleSleep,
  'steps' => l.chartExampleSteps,
  'water' => l.chartExampleWater,
  'pressure' || 'pressure_low' => '${l.chartOfPressure}: 120/80',
  noteKey => l.chartExampleNote,
  'mileage' => '${l.chartOfMileage}: 120500 ${l.unitKm}',
  // расход считается сам: ему нужны и литры, и пробег
  'fuel' || 'consumption' => '${l.chartOfFuel} 40 ${l.unitL}, ${l.chartOfMileage} 120500',
  _ => switch (rows.where((one) => one.key == spec.of && one.unit != null).lastOrNull) {
    // «жим лёжа 60x8x3», «ибупрофен 400 мг» — в том виде, в каком это пишут
    final last? when last.unit == 'kg' || last.unit == 'lb' => '${last.label} ${chartNumber(l, last.value)}x8x3',
    final last? => '${last.label}: ${chartNumber(l, last.value)} ${chartUnit(l, last.unit)}',
    null => '${chartTitle(l, spec, rows: rows)}: 7',
  },
};

/// Число графика: «84,6», «1 706». До сотни — с десятой, дальше целое.
String chartNumber(L l, double value) => NumberFormat(value.abs() < 100 ? '#,##0.#' : '#,##0', l.localeName).format(value);

String chartValue(L l, double value, String? unit) {
  final number = chartNumber(l, value);
  final sign = chartUnit(l, unit);
  if (sign.isEmpty) return number;
  if (const {'USD', 'EUR', 'GBP'}.contains(unit)) return '$sign$number';
  return unit == '%' ? '$number%' : '$number\u00a0$sign';
}

bool isCurrency(String? unit) => unit != null && currencyOf(unit) != null;

/// Название месяца само по себе: «декабрь», а не «декабря».
/// Коротко — три буквы: «июнь» и «июль» от intl под соседними столбцами слипались.
String chartMonth(L l, DateTime month, {bool short = false}) {
  if (!short) return DateFormat('LLLL', l.localeName).format(month);
  final name = (_shortMonths[l.localeName.split('_').first] ?? _shortMonths['en']!)[month.month - 1];
  return name == 'мая' ? 'май' : name;
}

/// Графики заметки рисунками для печати, по порядку в тексте; пустой — null.
String? chartForPrint(ChartSpec spec, List<Measure> all, {required DateTime now}) {
  final l = lookupL(L.supportedLocales.where((one) => one.languageCode == spec.lang).firstOrNull ?? const Locale('en'));
  return chartSvg(spec, all, chartWordsFor(spec, all), number: (value) => chartNumber(l, value), now: now);
}

/// Подписи для файла — на языке графика, а не устройства.
ChartWords chartWordsFor(ChartSpec spec, Iterable<Measure> all) {
  final code = spec.lang;
  final locale = L.supportedLocales.where((one) => one.languageCode == code).firstOrNull ?? const Locale('en');
  final l = lookupL(locale);
  return ChartWords(
    title: chartTitle(l, spec, rows: all),
    unit: chartUnit(l, shownUnit(spec, all)),
    goal: l.chartGoalWord,
    top: l.chartTopWord,
    low: l.chartLowWord,
    months: [for (var month = 1; month <= 12; month++) _shortMonths[locale.languageCode]![month - 1]],
    groups: {for (final key in [...moneyGroups, 'run', 'gym', 'yoga', 'swim', 'bike', 'walk', 'earlier', ...nutrients]) key: chartPart(l, key)},
  );
}

// месяцы файла — свои: у писателя в фоне данные дат intl могут быть не загружены
const _shortMonths = {
  'ru': ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'],
  'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
  'uk': ['січ', 'лют', 'бер', 'кві', 'тра', 'чер', 'лип', 'сер', 'вер', 'жов', 'лис', 'гру'],
  'ro': ['ian', 'feb', 'mar', 'apr', 'mai', 'iun', 'iul', 'aug', 'sep', 'oct', 'nov', 'dec'],
  'pl': ['sty', 'lut', 'mar', 'kwi', 'maj', 'cze', 'lip', 'sie', 'wrz', 'paź', 'lis', 'gru'],
  'de': ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'],
  'es': ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'],
};
