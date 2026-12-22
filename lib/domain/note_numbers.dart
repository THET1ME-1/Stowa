/// Числа, которые лежат прямо в заметке: «- Аренда: 300», «Еда — 200 лей», таблица. По ним
/// строится график [noteKey] этой заметки; в общие записи (вес, траты) они не попадают.
///
/// График по таким числам человек просит сам, поэтому разбор мягче, чем у `measures.dart`:
/// название — любое, но строка — только «что — сколько», без прозы вокруг.
library;

import 'chart.dart';
import 'measures.dart';
import 'money.dart' show currencyOf;
import 'note_blocks.dart' show tableCells, tableDivider;
import 'word_forms.dart' show foldText;

/// Ключ графика «по числам этой заметки».
const noteKey = 'note';

// строки без дат стоят на оси по порядку: каждой достаётся свой день далёкого года
const _listedYear = 2000;

/// Запись из строки без даты: вместо дня показывается её название.
bool isListed(Measure one) => one.key == noteKey && one.at.year >= _listedYear && one.at.year < _listedYear + 10;

const _ownMark = 'own:';

/// Название своей части кольца; null — часть не своя.
String? ownPart(String key) => key.startsWith(_ownMark) ? key.substring(_ownMark.length) : null;

final _marker = RegExp(r'^\s*(?:>\s*)*(?:(?:[-*+]|\d+[.)])\s+)?(?:\[[ xX]\]\s+)?');
final _marks = RegExp(r'\*\*|__|~~|==|`');
final _date = RegExp(r'^(?:(\d{4})-(\d{1,2})-(\d{1,2})|(\d{1,2})\.(\d{1,2})\.(\d{4}))\s*[:,—–-]?\s*');
const _figure = r'([-−]?\d{1,3}(?:[ \u00a0\u202f]\d{3})+(?:[.,]\d+)?|[-−]?\d+(?:[.,]\d+)?)';
const _unit = r'(?:[ \u00a0]?([\p{L}][\p{L}²³./]{0,11}|[$€£₽₴%]))?';
final _row = RegExp('^(.+?)(\\s*[:=]\\s*|\\s+[—–-]\\s*|\\s+)[≈~]?([\$€£₽₴])?$_figure$_unit[.;,]?\$', unicode: true);
final _value = RegExp('^[≈~]?([\$€£₽₴])?$_figure$_unit\$', unicode: true);
final _letter = RegExp(r'\p{L}', unicode: true);
final _year = RegExp(r'^(?:19|20)\d\d$');

Set<String> _set(String words) => {for (final word in words.split(' ')) foldText(word)};

// итог и цель — не часть целого
final _notPart = _set(
  'итого итог всего сумма цель разом усього підсумок ціль total sum goal target totalul suma obiectiv razem łącznie cel gesamt summe insgesamt ziel meta',
);

({double value, String? unit})? _read(String? sign, String figure, String? unit) {
  final value = double.tryParse(figure.replaceAll(RegExp(r'[ \u00a0\u202f]'), '').replaceAll('−', '-').replaceAll(',', '.'));
  final said = sign ?? unit;
  if (value == null) return null;
  if (said == null) return (value: value, unit: null);
  if (currencyOf(said) case final currency?) return (value: value, unit: currency);
  final known = unitOf(said);
  return known == null ? (value: value, unit: said) : (value: value * known.$2, unit: known.$1);
}

bool _named(String name) {
  if (!_letter.hasMatch(name) || name.contains('://')) return false;
  final first = foldText(name.split(RegExp(r'[\s:,(]')).first);
  return !_notPart.contains(first);
}

typedef _Found = ({DateTime? day, String name, double value, String? unit});

DateTime? _dayOf(RegExpMatch? match) {
  if (match == null) return null;
  int part(int iso, int plain) => int.parse(match.group(iso) ?? match.group(plain)!);
  final at = DateTime(part(1, 6), part(2, 5), part(3, 4));
  return at.month == part(2, 5) ? at : null;
}

_Found? _ofLine(String line) {
  final plain = line.replaceFirst(_marker, '').replaceAll(_marks, '').trim();
  final dated = _date.firstMatch(plain), day = _dayOf(dated);
  final text = day == null ? plain : plain.substring(dated!.end);
  if (day != null) {
    // «03.12.2026: 7» — названия нет, есть день
    if (_value.firstMatch(text) case final match?) {
      final read = _read(match.group(1), match.group(2)!, match.group(3));
      return read == null ? null : (day: day, name: '', value: read.value, unit: read.unit);
    }
  }
  final match = _row.firstMatch(text);
  if (match == null) return null;
  final name = match.group(1)!.trim(), between = match.group(2)!, figure = match.group(4)!;
  if (!_named(name)) return null;
  final words = name.split(RegExp(r'\s+')).length;
  if (between.trim().isEmpty) {
    // «яблоки 5» — запись, «потратили там в горах 300» и «План 2026» — нет
    if (words > 3 || (match.group(5) == null && _year.hasMatch(figure))) return null;
  } else {
    // «в 18:30» — час, а не «в 18» со значением 30
    if (words > 8 || (between == ':' && RegExp(r'\d$').hasMatch(name))) return null;
  }
  final read = _read(match.group(3), figure, match.group(5));
  return read == null ? null : (day: day, name: name, value: read.value, unit: read.unit);
}

/// Строки таблицы: название — первый столбец, число — первый столбец, где числа во всех строках.
List<_Found> _ofTable(List<String> header, List<List<String>> rows) {
  final filled = [for (final row in rows) if (row.isNotEmpty && _named(row.first) || _date.hasMatch(row.firstOrNull ?? '')) row];
  for (var column = 1; column < header.length; column++) {
    final found = <_Found>[];
    for (final row in filled) {
      final cell = column < row.length ? row[column].replaceAll(_marks, '').trim() : '';
      final match = _value.firstMatch(cell);
      final read = match == null ? null : _read(match.group(1), match.group(2)!, match.group(3));
      if (read == null) {
        if (cell.isEmpty) continue;
        found.clear();
        break;
      }
      final name = row.first.replaceAll(_marks, '').trim(), day = _dayOf(_date.firstMatch(name));
      found.add((day: day, name: day == null ? name : '', value: read.value, unit: read.unit));
    }
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// Числа заметки по порядку строк. Даты с годом есть у всех — это ряд по дням, иначе строки
/// просто идут одна за другой ([isListed]).
List<Measure> noteNumbers(String body, {String itemId = ''}) {
  final lines = withoutCharts(body).split('\n');
  final found = <_Found>[];
  var code = false;
  for (var at = 0; at < lines.length; at++) {
    final line = lines[at];
    if (line.trimLeft().startsWith('```')) {
      code = !code;
      continue;
    }
    if (code || line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    if (line.contains('|') && at + 1 < lines.length && tableDivider.hasMatch(lines[at + 1])) {
      final header = tableCells(line);
      final rows = <List<String>>[];
      at++;
      while (at + 1 < lines.length && lines[at + 1].contains('|')) {
        rows.add(tableCells(lines[++at]));
      }
      found.addAll(_ofTable(header, rows));
      continue;
    }
    if (_ofLine(line) case final one?) found.add(one);
  }
  final dated = found.isNotEmpty && found.every((one) => one.day != null);
  return [
    for (final (index, one) in found.indexed)
      Measure(
        itemId: itemId,
        key: noteKey,
        value: one.value,
        unit: one.unit,
        at: dated ? one.day! : DateTime(_listedYear, 1, 1 + index),
        group: one.name.isEmpty ? null : '$_ownMark${one.name}',
        label: one.name,
      ),
  ];
}

/// Записи для графиков заметки [body]: общие и, если есть график по её числам, — они сами.
List<Measure> withNumbers(List<Measure> all, String body, {String itemId = ''}) =>
    chartsIn(body).any((one) => one.of == noteKey) ? [...all, ...noteNumbers(body, itemId: itemId)] : all;
