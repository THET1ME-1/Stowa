/// Записи, которые прочла модель по ключу человека: фразы, где число есть, а короткой записи
/// «что — сколько» нет («отдал Феде половину за пиццу, вышло 140»), и группа незнакомой траты.
///
/// Ответ помнится по отпечатку строки, а не всей заметки: правка соседней строки не заставляет
/// платить за прочитанное ещё раз, а сама изменённая строка читается заново.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'measures.dart';

/// Одна прочитанная запись, уже проверенная и в единицах [Measure].
class ReadMeasure {
  const ReadMeasure({required this.key, required this.value, this.unit, this.group, this.label = '', this.goal = false, this.day});

  final String key;
  final double value;
  final String? unit;
  final String? group;
  final String label;
  final bool goal;

  /// День, если во фразе назван другой: «вчера».
  final DateTime? day;

  Map<String, Object?> _toJson() => {
    'k': key,
    'v': value,
    'u': ?unit,
    'g': ?group,
    if (label.isNotEmpty) 'l': label,
    if (goal) 'goal': true,
    if (day case final day?) 'd': '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}',
  };

  static ReadMeasure? _fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final (key, value) = (json['k'], json['v']);
    if (key is! String || value is! num) return null;
    String? text(String name) => json[name] is String ? json[name] as String : null;
    return ReadMeasure(
      key: key,
      value: value.toDouble(),
      unit: text('u'),
      group: text('g'),
      label: text('l') ?? '',
      goal: json['goal'] == true,
      day: DateTime.tryParse(text('d') ?? ''),
    );
  }
}

/// Что модель сказала о строке.
class LineReading {
  const LineReading(this.records, {this.answered = true});

  /// Строку модель пропустила, или ответ не разобрался.
  static const silent = LineReading([], answered: false);

  final List<ReadMeasure> records;

  /// Ответила прямо, и ответ прошёл проверку целиком. Иначе её молчание ничего не значит:
  /// трата, которую увидел свой разбор, остаётся.
  final bool answered;
}

/// Строка, которую стоит показать модели.
class OpenLine {
  const OpenLine({required this.stamp, required this.text, required this.at, required this.kinds, this.label});

  final String stamp;
  final String text;
  final DateTime at;

  /// О чём она, судя по словам: `money`, `weight`… Нет графика об этом — нет и запроса.
  final Set<String> kinds;

  /// Незнакомая трата, у которой не хватает одной группы. null — не понята сама строка.
  final String? label;
}

/// Всё, что нашлось в заметке.
class NoteMeasures {
  const NoteMeasures({this.found = const [], this.open = const [], this.groups = const {}, this.used = const {}, this.bare});

  /// Вся заметка — «80 кг»: вес, если похоже на соседние записи ([settleBare]).
  final Measure? bare;

  /// Отпечатки прочитанных строк, которые в заметке ещё есть.
  final Set<String> used;

  final List<Measure> found;
  final List<OpenLine> open;

  /// Группы незнакомых трат, названные моделью, по [ownKey] слова: «кальян» спрашивается
  /// один раз, а не в каждой заметке.
  final Map<String, String> groups;
}

/// Отпечаток строки, одинаковый на телефоне и в браузере.
String lineStamp(String line) => '${sha1.convert(utf8.encode(line.trim().replaceAll(RegExp(r'\s+'), ' ')))}'.substring(0, 12);

String packReading(Map<String, LineReading> read) => jsonEncode({
  for (final stamp in read.keys.toList()..sort())
    stamp: {
      'r': [for (final one in read[stamp]!.records) one._toJson()],
      if (!read[stamp]!.answered) 'silent': true,
    },
});

Map<String, LineReading> unpackReading(String? text) {
  if (text == null || !text.startsWith('{')) return const {};
  try {
    final json = jsonDecode(text) as Map<String, Object?>;
    return {
      for (final entry in json.entries)
        if (entry.value case {'r': final List<Object?> records} && final Map<String, Object?> line)
          entry.key: LineReading([for (final one in records) ?ReadMeasure._fromJson(one)], answered: line['silent'] != true),
    };
  } on Object {
    return const {};
  }
}

/// Голые «80 кг» — вес, когда ближайшая по времени настоящая запись отличается не больше чем
/// на восьмую часть: при весе 75 «80 кг» — он, а «25 кг» — мешок.
List<Measure> settleBare(List<Measure> all, Iterable<Measure> bare) {
  final said = [for (final one in all) if (one.key == 'weight' && !one.goal) one];
  if (said.isEmpty) return const [];
  return [
    for (final one in bare)
      if ([...said.where((known) => known.unit == one.unit)]..sort((a, b) => a.at.difference(one.at).abs().compareTo(b.at.difference(one.at).abs())) case [final near, ...]
          when (near.value - one.value).abs() <= near.value / 8)
        one,
  ];
}

/// Траты без группы получают её из уже названных моделью.
List<Measure> withGroups(List<Measure> all, Map<String, String> groups) => groups.isEmpty
    ? all
    : [
        for (final one in all)
          if (one.key == 'money' && one.group == 'other' && groups[ownKey(one.label)] != null) one.regrouped(groups[ownKey(one.label)]!) else one,
      ];
