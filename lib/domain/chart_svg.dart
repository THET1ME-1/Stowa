/// График рисунком SVG для печати в PDF: светлый лист, те же четыре вида, что на экране.
library;

import 'dart:math' as math;

import 'chart.dart';
import 'measures.dart';

const _ink = '#1B1C1E', _soft = '#46474C', _line = '#C6C6C2', _wide = 640.0;
// цвета папок светлой темы (`FolderPalette.ink`): показатель и части кольца
const _colors = {'weight': '#2A8858', 'money': '#A16701', 'income': '#A16701', 'workout': '#B540CF', 'sleep': '#2E6FD8', 'water': '#0A7DA6', 'calories': '#C7570B', 'protein': '#C23A77', 'fat': '#82781A', 'carbs': '#6D55FF'};
const _partColors = {
  'food': '#0A7DA6', 'run': '#0A7DA6', 'cafe': '#C7570B', 'gym': '#C7570B', 'home': '#6D55FF', 'yoga': '#6D55FF', 'transport': '#82781A', 'swim': '#82781A', //
  'health': '#2A8858', 'bike': '#2A8858', 'clothes': '#C23A77', 'walk': '#C23A77', 'fun': '#2E6FD8',
};

String _n(double value) => value.toStringAsFixed(1);
String _escape(String text) => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
String _text(double x, double y, String value, {String anchor = 'start', double size = 15, String color = _soft, int weight = 400, bool halo = false}) =>
    // белая кайма: пунктир среднего не перечёркивает число
    '<text${halo ? ' paint-order="stroke" stroke="#fff" stroke-width="5"' : ''} x="${_n(x)}" y="${_n(y)}" text-anchor="$anchor" font-size="$size" font-weight="$weight" fill="$color">${_escape(value)}</text>';

/// [number] пишет число на языке заметки. Записей нет — null: на бумаге пустому графику не место.
String? chartSvg(ChartSpec spec, Iterable<Measure> all, ChartWords words, {required String Function(double value) number, required DateTime now}) {
  final list = all.toList();
  final rows = rowsOf(spec, list).rows;
  if (rows.isEmpty) return null;
  final color = _colors[currentKey(spec.of)] ?? '#0E7C78';
  final unit = words.unit.isEmpty ? '' : ' ${words.unit}';
  String day(DateTime at) => '${at.day} ${words.months[at.month - 1]}${at.year == now.year ? '' : ' ${at.year}'}';
  final body = StringBuffer(_text(0, 22, words.title, size: 19, color: _ink, weight: 600));
  var height = 300.0;
  switch (spec.kind) {
    case ChartKind.line:
      final data = lineOf(spec, list, now: now);
      final values = [for (final one in data.points) one.value, ?data.goal];
      var low = values.reduce(math.min), high = values.reduce(math.max);
      final pad = high == low ? 1.0 : (high - low) * .06;
      (low, high) = (low - pad, high + pad);
      const above = 74.0, base = 264.0;
      final first = data.points.first.at, span = math.max(1, data.points.last.at.difference(first).inMinutes);
      double x(Measure one) => data.points.length == 1 ? _wide - 12 : 4 + one.at.difference(first).inMinutes / span * (_wide - 16);
      double y(double value) => above + (high - value) / (high - low) * (base - above);
      final path = [for (final (index, one) in data.points.indexed) '${index == 0 ? 'M' : 'L'}${_n(x(one))} ${_n(y(one.value))}'].join();
      final top = data.top!, last = data.points.last;
      body
        ..write(_text(_wide, 22, '${number(last.value)}$unit', anchor: 'end', size: 19, color: _ink, weight: 700))
        ..write('<path d="$path" fill="none" stroke="$color" stroke-width="2.5" stroke-linejoin="round"/>');
      if (data.goal case final goal?) {
        body
          ..write('<line x1="0" x2="$_wide" y1="${_n(y(goal))}" y2="${_n(y(goal))}" stroke="$_soft" stroke-width="1.5" stroke-dasharray="6 4"/>')
          ..write(_text(0, y(goal) - 7, '${words.goal} ${number(goal)}'));
      }
      if (data.points.length > 1) {
        body
          ..write('<circle cx="${_n(x(top))}" cy="${_n(y(top.value))}" r="5" fill="$_ink"/>')
          ..write(_text(math.max(0, x(top) - 6), y(top.value) - 12, '${words.top} ${number(top.value)}', anchor: x(top) > _wide - 140 ? 'end' : 'start'));
      }
      body
        ..write('<circle cx="${_n(x(last))}" cy="${_n(y(last.value))}" r="6" fill="$color"/>')
        ..write(_text(0, 292, day(first)))
        ..write(_text(_wide, 292, day(last.at), anchor: 'end'));
    case ChartKind.bars:
      final data = barsOf(spec, list, now: now);
      const above = 66.0, base = 264.0;
      final high = [for (final bar in data.bars) bar.value, data.average ?? 0, .0001].reduce(math.max), step = _wide / data.bars.length;
      if (data.average case final average?) {
        final y = base - (base - above) * average / high;
        body.write('<line x1="0" x2="$_wide" y1="${_n(y)}" y2="${_n(y)}" stroke="$_ink" stroke-width="1.5" stroke-dasharray="6 4"/>');
      }
      for (final (index, bar) in data.bars.indexed) {
        final middle = step * index + step / 2, tall = (base - above) * bar.value / high;
        if (bar.value > 0) {
          body
            ..write('<rect x="${_n(middle - 14)}" y="${_n(base - tall)}" width="28" height="${_n(tall)}" rx="5" fill="$color"/>')
            ..write(_text(middle, base - tall - 7, number(bar.value), anchor: 'middle', size: 14, color: _ink, halo: true));
        }
        body.write(_text(middle, 288, words.monthOf(bar.month), anchor: 'middle'));
      }
    case ChartKind.ring:
      final data = ringOf(spec, list, now: now, period: ChartPeriod.month);
      final shown = data.parts.isEmpty ? ringOf(spec, list, now: now, period: ChartPeriod.all) : data;
      height = math.max(230, 60.0 + shown.parts.length * 28);
      const radius = 72.0, around = 2 * math.pi * radius;
      var from = 0.0;
      for (final (index, part) in shown.parts.indexed) {
        final share = part.value / shown.total, paint = _partColors[part.key] ?? '#5F6066', y = 72.0 + index * 28;
        final arc = shown.parts.length == 1 ? around : math.max(1.0, share * around - 3);
        body
          ..write('<circle cx="100" cy="136" r="$radius" fill="none" stroke="$paint" stroke-width="30" stroke-dasharray="${_n(arc)} ${_n(around)}" stroke-dashoffset="${_n(-from * around)}" transform="rotate(-90 100 136)"/>')
          ..write('<rect x="240" y="${_n(y - 12)}" width="13" height="13" rx="4" fill="$paint"/>')
          ..write(_text(264, y, words.groups[part.key] ?? part.key, color: _ink))
          ..write(_text(530, y, number(part.value), anchor: 'end', color: _ink))
          ..write(_text(600, y, '${(share * 100).round()}%', anchor: 'end'));
        from += share;
      }
      body.write(_text(100, 142, number(shown.total), anchor: 'middle', size: 20, color: _ink, weight: 700));
    case ChartKind.days:
      final data = daysOf(spec, list, now: now);
      height = 220;
      final high = data.values.values.fold<double>(0, math.max);
      body.write(_text(_wide, 22, '${data.count}', anchor: 'end', size: 19, color: _ink, weight: 700));
      for (var index = 0; ; index++) {
        final date = DateTime(data.start.year, data.start.month, data.start.day + index);
        if (date.isAfter(data.end)) break;
        final value = data.valueOn(date), x = (index ~/ 7) * 26.0, y = 44 + (index % 7) * 24.0;
        body.write('<rect x="${_n(x)}" y="${_n(y)}" width="22" height="20" rx="6" fill="${value > 0 ? color : _line}" fill-opacity="${value > 0 ? _n((value / high).clamp(.4, 1)) : '.45'}"/>');
      }
  }
  return '<svg class="chart" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $_wide ${_n(height)}" width="100%" style="display:block;margin:0.6em 0 1em;page-break-inside:avoid;break-inside:avoid">$body</svg>';
}
