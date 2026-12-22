import 'package:intl/intl.dart';

import '../../domain/measures.dart';
import '../../domain/photo_reading.dart';
import '../../l10n/app_localizations.dart';
import 'chart_words.dart';

/// Запись с фото, готовая лечь в текст заметки: сама строка и то, что в ней прочтёт график.
class PhotoLine {
  const PhotoLine({required this.text, required this.found, required this.record});

  final String text;
  final List<Measure> found;
  final PhotoRecord record;
}

DateTime _day(DateTime at) => DateTime(at.year, at.month, at.day);

/// Число без разделителей тысяч: «0,012», «123,46».
String _number(L l, double value) => NumberFormat(value.abs() < 1 ? '0.####' : '0.##', l.localeName).format(value);

/// Прочитанное число на экране — без округления, как на графике: его сверяют с фото.
String exactNumber(L l, double value) => NumberFormat(value.abs() < 1 ? '0.####' : '#,##0.##', l.localeName).format(value);

String exactValue(L l, double value, String? unit) {
  final number = exactNumber(l, value), sign = chartUnit(l, unit);
  if (sign.isEmpty) return number;
  if (const {'USD', 'EUR', 'GBP'}.contains(unit)) return '$sign$number';
  return unit == '%' ? '$number%' : '$number\u00a0$sign';
}

/// Строка записи на языке приложения: «Вес: 80,4 кг», «Еда: 240 лей, Linella»,
/// «12.11.2026 Гемоглобин: 140 г/л». Дата — только если на фото не день заметки.
String _lineOf(L l, PhotoRecord one, {required double value, required DateTime written, required String currency}) {
  final day = one.day == null || _day(one.day!) == _day(written) ? '' : '${DateFormat('dd.MM.yyyy').format(one.day!)} ';
  final number = _number(l, value);
  // «фунт.» в строке прочиталось бы фунтом стерлингов, «миль» разбор не знает, а «lei» — это
  // для него молдавские
  String shown(String? unit) => const {'lb', 'mi', 'RON'}.contains(unit) ? unit! : chartUnit(l, unit);
  final unit = shown(one.unit);
  final amount = unit.isEmpty ? number : '$number $unit';
  final from = one.name.isEmpty || RegExp(r'\d').hasMatch(one.name) ? '' : ', ${one.name}';
  return day +
      switch (one.of) {
        'money' => '${chartPart(l, one.group ?? 'other')}: $number ${shown(one.unit ?? currency)}$from',
        'income' => '${chartName(l, 'income')}: $number ${shown(one.unit ?? currency)}$from',
        'pressure' => '${chartName(l, 'pressure')}: $number/${_number(l, one.low ?? 0)}',
        'workout' => '${chartPart(l, one.group ?? 'gym')}: $amount',
        PhotoRecord.own => '${one.name}: $amount',
        final key => '${chartName(l, key)}: $amount',
      };
}

/// Строка одной записи с числом [value]; null — график её обратно не прочтёт, и показывать
/// нечего. Проверяется тем же разбором, которым потом читается заметка.
PhotoLine? photoLine(L l, PhotoRecord one, {double? value, required DateTime written, required String currency}) {
  final said = value ?? one.value;
  final text = _lineOf(l, one, value: said, written: written, currency: currency);
  final found = measuresOf(itemId: '', title: '', body: text, written: written);
  final wanted = [said, if (one.of == 'pressure') one.low!];
  if (found.length != wanted.length) return null;
  for (final (index, measure) in found.indexed) {
    if ((measure.value - wanted[index]).abs() > .0051 || (one.of != PhotoRecord.own && index == 0 && measure.key != one.of)) return null;
    if (one.of == 'money' && measure.group != one.group) return null;
  }
  return PhotoLine(text: text, found: found, record: one);
}

/// Что с фото ещё не записано: прочитанное графиком и отсутствующее в тексте заметки
/// [already] — чек с подписью «продукты 240» второй раз не предлагается.
List<PhotoLine> photoLines(L l, PhotoReading reading, {required DateTime written, required String currency, required List<Measure> already}) {
  bool there(Measure one) => already.any((said) => said.key == one.key && (said.value - one.value).abs() < .0051 && _day(said.at) == _day(one.at));
  final lines = <PhotoLine>[];
  final texts = <String>{};
  for (final one in reading.records) {
    final line = photoLine(l, one, written: written, currency: currency);
    if (line != null && !line.found.every(there) && texts.add(line.text)) lines.add(line);
  }
  return lines;
}

/// Валюта для чека, где она не названа: та, в которой человек уже пишет траты, иначе — его
/// страны.
String currencyFor(Iterable<Measure> all, String? country) {
  final counts = <String, int>{};
  for (final one in all) {
    if ((one.key == 'money' || one.key == 'income') && one.unit != null) counts[one.unit!] = (counts[one.unit!] ?? 0) + 1;
  }
  if (counts.isNotEmpty) return (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  return switch (country?.toUpperCase()) {
    'MD' => 'MDL',
    'RO' => 'RON',
    'UA' => 'UAH',
    'RU' || 'BY' => 'RUB',
    'PL' => 'PLN',
    'GB' => 'GBP',
    'DE' || 'AT' || 'ES' || 'FR' || 'IT' || 'PT' || 'NL' || 'BE' || 'IE' || 'FI' || 'GR' || 'SK' || 'SI' || 'EE' || 'LV' || 'LT' || 'HR' || 'BG' || 'CY' || 'MT' || 'LU' => 'EUR',
    _ => 'USD',
  };
}
