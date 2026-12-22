import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/format/chart_words.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/number_pad.dart';
import '../../core/widgets/sheet_options.dart';
import '../../data/providers.dart';
import '../../domain/chart.dart';
import '../../domain/measures.dart';
import '../../domain/note_numbers.dart';
import '../../l10n/app_localizations.dart';
import 'chart_paint.dart';

String _capital(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// «Сегодня» или «17 дек.», у прошлых лет — с годом.
String _dayOf(L l, DateTime at, DateTime now) {
  if (DateUtils.isSameDay(at, now)) return _capital(l.dateToday);
  return at.year == now.year ? DateFormat.MMMd(l.localeName).format(at) : DateFormat.yMMMd(l.localeName).format(at);
}

/// Когда запись сделана, а у строки заметки без даты — её название.
String _whenOf(L l, Measure one, DateTime now) => isListed(one) ? one.label : _dayOf(l, one.at, now);

/// Больше точек на экране телефона не различить: длинный ряд сводится к ним, а первая,
/// последняя и наибольшая остаются.
const _maxPoints = 240;

List<Measure> _thinned(List<Measure> rows, Measure? top) {
  if (rows.length <= _maxPoints) return rows;
  final step = rows.length / _maxPoints;
  final keep = <int>{for (var at = 0; at < _maxPoints; at++) (at * step).floor(), rows.length - 1};
  if (top != null && rows.contains(top)) keep.add(rows.indexOf(top));
  return [for (final index in keep.toList()..sort()) rows[index]];
}

(double, double) _range(List<double> values) {
  final low = values.reduce(math.min), high = values.reduce(math.max);
  final pad = high == low ? math.max(1.0, high.abs() * .02) : (high - low) * .06;
  return (low - pad, high + pad);
}

/// Живой график на странице заметки: сам следит за записями во всех заметках.
class ChartView extends ConsumerStatefulWidget {
  const ChartView({super.key, required this.spec, this.note = '', this.color, this.surface, this.titled = true, this.onChange, this.onOpen});

  final ChartSpec spec;

  /// Текст заметки, в которой стоит график: он бывает и по её собственным числам.
  final String note;

  /// Цвет папки заметки; нет — свой у показателя.
  final Color? color;
  final Color? surface;

  /// Подписать график его названием. Заметка сама называется «Вес» — второй раз не нужно.
  final bool titled;

  /// Вид или цель сменили на самом графике. Нет — график только показывается.
  final ValueChanged<ChartSpec>? onChange;

  /// Открыть заметку, из которой взята запись.
  final ValueChanged<String>? onOpen;

  @override
  ConsumerState<ChartView> createState() => _ChartViewState();
}

class _ChartViewState extends ConsumerState<ChartView> with SingleTickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _curve = CurvedAnimation(parent: _grow, curve: Curves.easeOutCubic);
  ChartPeriod? _period;
  String? _part;
  int? _bar;
  DateTime? _day;
  int? _point;

  ChartSpec get _spec => widget.spec;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _grow.value = 1;
    } else if (_grow.isDismissed) {
      _grow.forward();
    }
  }

  @override
  void didUpdateWidget(ChartView old) {
    super.didUpdateWidget(old);
    if (old.spec.kind != _spec.kind) {
      _period = _part = _bar = _day = _point = null;
      if (!MediaQuery.disableAnimationsOf(context)) _grow.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  Color get _color => FolderPalette.ink(widget.color ?? chartColorOf(_spec.of));
  Color get _surface => widget.surface ?? Tokens.container;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final known = ref.watch(measuresProvider).value;
    // записи ещё читаются: место занято сразу, страница потом не прыгает
    if (known == null) return const SizedBox(height: 300);
    final all = _spec.of == noteKey ? withNumbers(known, widget.note) : known;
    final now = ref.watch(clockProvider)();
    return ConstrainedBox(
      key: ValueKey('chart-${_spec.kind.name}-${_spec.of}'),
      constraints: const BoxConstraints(maxWidth: 620),
      child: switch (_spec.kind) {
        ChartKind.line => _line(l, all, now),
        ChartKind.path => _path(l, all, now),
        ChartKind.levels => _levels(l, all, now),
        ChartKind.ring => _ring(l, all, now),
        ChartKind.bars => _bars(l, all, now),
        ChartKind.days => _days(l, all, now),
      },
    );
  }

  // ———————————————— общее

  TextStyle get _quiet => Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 15, color: Tokens.onSurfaceVariant);

  /// Число крупно, строка под ним и кнопка настройки в углу.
  Widget _head(L l, {String? figure, String unit = '', String? under, String? instead, required List<Measure> all}) {
    final title = Text(widget.titled ? chartTitle(l, _spec, rows: all) : instead ?? chartTitle(l, _spec, rows: all), maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Tokens.onSurfaceVariant));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.titled || figure == null && under == null) Padding(padding: const EdgeInsets.only(top: 11), child: title),
              if (figure != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(figure, key: const ValueKey('chart-figure'), style: chartFigure(48)),
                      if (unit.isNotEmpty) Text('\u00a0$unit', style: _quiet.copyWith(fontSize: 18, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              if (under != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(under, key: const ValueKey('chart-under'), style: _quiet)),
            ],
          ),
        ),
        if (widget.onChange != null)
          IconButton(
            key: const ValueKey('chart-menu'),
            tooltip: l.chartMenu,
            onPressed: () => _menu(l, all),
            style: IconButton.styleFrom(fixedSize: const Size.square(44), foregroundColor: Tokens.onSurface, backgroundColor: Tokens.containerHigh),
            icon: Icon(symbolIcon('tune'), size: 20),
          ),
      ],
    );
  }

  Widget _empty(L l, List<Measure> all, {bool other = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Icon(symbolIcon(chartIcon(_spec.kind)), size: 40, color: _color),
        const SizedBox(height: 12),
        Text(
          _spec.of == noteKey
              ? (rowsOf(_spec, all).rows.any(isListed) ? l.chartNeedDates : l.chartEmptyNote(l.chartExampleNote))
              : (other ? l.chartEmptyMonth : l.chartEmpty(chartExample(l, _spec, rows: all))),
          textAlign: TextAlign.center,
          style: _quiet,
        ),
      ],
    ),
  );

  Widget _periods(L l, List<ChartPeriod> options, ChartPeriod selected) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        for (final (index, one) in options.indexed) ...[
          if (index > 0) const SizedBox(width: 4),
          Expanded(
            // ширина — по длине подписи: «3 месяца» шире, чем «Всё»
            flex: _periodName(l, one).length + 4,
            child: Semantics(
              button: true,
              selected: one == selected,
              child: GestureDetector(
                key: ValueKey('chart-period-${one.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _period = one;
                    _point = null;
                  });
                },
                child: AnimatedContainer(
                  duration: Motion.short,
                  curve: Motion.emphasized,
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: one == selected ? Tokens.accent : Tokens.containerHighest,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(one == selected || index == 0 ? 22 : 12),
                      right: Radius.circular(one == selected || index == options.length - 1 ? 22 : 12),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _periodName(l, one),
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(color: one == selected ? Tokens.onAccent : Tokens.onSurface),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  String _periodName(L l, ChartPeriod one) => switch (one) {
    ChartPeriod.month => l.chartPeriodMonth,
    ChartPeriod.quarter => l.chartPeriodQuarter,
    ChartPeriod.year => l.chartPeriodYear,
    ChartPeriod.all => l.chartPeriodAll,
  };

  /// Записи под графиком: касание открывает заметку, откуда число.
  /// С чем показатель заметно связан; не связан или дней мало — ничего.
  Widget? _insight(L l) {
    final found = ref.watch(insightProvider(_spec.of)).value;
    if (found == null) return null;
    return Padding(
      key: const ValueKey('chart-insight'),
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(symbolIcon('insights'), size: 20, color: _color)),
          const SizedBox(width: 10),
          Expanded(child: Text(insightText(l, _spec.of, found, label: chartTitle(l, _spec, rows: ref.watch(measuresProvider).value ?? const [])), style: _quiet.copyWith(height: 1.4, color: Tokens.onSurface))),
        ],
      ),
    );
  }

  Widget _latest(L l, Iterable<Measure> rows, DateTime now, {String? title, int count = 3}) {
    // числа самой заметки стоят под графиком и так
    final shown = rows.where((one) => !isListed(one)).toList().reversed.take(count).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // у доли кольца своя подпись: там речь об одной группе, а связь — о показателе целиком
        if (title == null) ?_insight(l),
        const SizedBox(height: 18),
        Text(title ?? l.chartLatest, style: _quiet.copyWith(fontSize: 14)),
        const SizedBox(height: 2),
        for (final one in shown)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onOpen == null ? null : () => widget.onOpen!(one.itemId),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      [if (one.group != null && one.label.isNotEmpty) _capital(one.label), chartValue(l, one.value, one.unit)].join('  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(_dayOf(l, one.at, now), style: _quiet.copyWith(color: Tokens.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _paint(double height, CustomPainter Function(double reveal) painter, {void Function(Offset spot, Size size)? onTap, void Function(Offset spot, Size size)? onDrag, required String label}) => LayoutBuilder(
    builder: (context, box) {
      final size = Size(box.maxWidth, height);
      return Semantics(
        image: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: onTap == null ? null : (details) => onTap(details.localPosition, size),
          onHorizontalDragStart: onDrag == null ? null : (details) => onDrag(details.localPosition, size),
          onHorizontalDragUpdate: onDrag == null ? null : (details) => onDrag(details.localPosition, size),
          child: AnimatedBuilder(
            animation: _curve,
            builder: (context, _) => CustomPaint(size: size, painter: painter(_curve.value)),
          ),
        ),
      );
    },
  );

  // ———————————————— виды

  Widget _line(L l, List<Measure> all, DateTime now) {
    final period = _period ?? ChartPeriod.all;
    final data = lineOf(_spec, all, now: now, period: period);
    final current = data.current;
    if (current == null) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_head(l, all: all), _empty(l, all)]);
    final goal = data.goal;
    // у строки заметки без даты «нынешнее» — последняя строка: чьё это число, сказано под ним
    final under = goal != null ? _leftText(l, data.left, data.unit) : (isListed(current) ? current.label : null);
    final rows = _thinned(data.points, data.top);
    final top = data.top!;
    Widget plot;
    if (rows.isEmpty) {
      plot = _empty(l, all, other: true);
    } else {
      final listed = isListed(rows.first);
      final first = rows.first.at, span = math.max(1, (listed ? rows.last.at : now).difference(first).inMinutes);
      final points = [for (final one in rows) LinePoint(rows.length == 1 ? 1 : (one.at.difference(first).inMinutes / span).clamp(0.0, 1.0), one.value)];
      final (low, high) = _range([for (final one in points) one.value, top.value, ?goal]);
      final at = rows.indexOf(top);
      final picked = _point != null && _point! < rows.length ? _point : null;
      LineChartPainter painter(double reveal) => LineChartPainter(
        scaler: MediaQuery.textScalerOf(context),
        palette: Tokens.palette,
        points: points,
        low: low,
        high: high,
        color: _color,
        surface: _surface,
        goal: goal,
        goalText: goal == null ? null : (l.chartGoalWord, chartNumber(l, goal)),
        top: rows.length > 1 ? top.value : null,
        topAt: at < 0 ? null : at,
        topText: (l.chartTopWord, chartNumber(l, top.value)),
        from: rows.length > 1 ? _whenOf(l, rows.first, now) : '',
        to: listed ? rows.last.label : _capital(l.dateToday),
        reveal: reveal,
        picked: picked,
        pickedText: picked == null ? null : (chartValue(l, rows[picked].value, data.unit), _whenOf(l, rows[picked], now)),
      );
      void pick(Offset spot, Size size) {
        final draft = painter(1);
        var nearest = 0;
        for (var index = 1; index < points.length; index++) {
          if ((draft.place(size, points[index]).dx - spot.dx).abs() <= (draft.place(size, points[nearest]).dx - spot.dx).abs()) nearest = index;
        }
        if (nearest == _point) return;
        HapticFeedback.selectionClick();
        setState(() => _point = nearest);
      }

      plot = _paint(
        236,
        painter,
        label: '${chartTitle(l, _spec, rows: all)}: ${chartValue(l, current.value, data.unit)}. ${l.chartTopWord} ${chartNumber(l, top.value)}${goal == null ? '' : '. ${l.chartGoalWord} ${chartNumber(l, goal)}'}',
        onDrag: pick,
        onTap: (spot, size) {
          // касание подсказки открывает заметку, касание мимо выбирает другую точку
          if (picked != null && (painter(1).bubble(size)?.contains(spot) ?? false)) {
            widget.onOpen?.call(rows[picked].itemId);
          } else {
            pick(spot, size);
          }
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l, all: all, figure: chartNumber(l, current.value), unit: chartUnit(l, data.unit), under: under),
        plot,
        if (!isListed(current)) _periods(l, ChartPeriod.values, period),
        _latest(l, rowsOf(_spec, all).rows, now),
      ],
    );
  }

  /// Подпись под пилюлей: число крупнее, что это — под ним.
  Widget _edge(String figure, String name, {bool end = false}) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      FittedBox(fit: BoxFit.scaleDown, child: Text(figure, style: chartFigure(19))),
      Text(name, style: _quiet.copyWith(fontSize: 13)),
    ],
  );

  Widget _path(L l, List<Measure> all, DateTime now) {
    final data = pathOf(_spec, all, now: now);
    if (data == null) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_head(l, all: all), _empty(l, all)]);
    final unit = chartUnit(l, data.unit);
    final figure = chartNumber(l, data.current);
    final from = data.fromTop ? l.chartTopWord : l.chartLowWord, to = data.toGoal ? l.chartGoalWord : l.chartTopWord;
    final last = rowsOf(_spec, all).rows.last;
    final month = data.byMonths ? _capital(chartMonth(l, now)) : (isListed(last) ? last.label : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // траты и шаги сравниваются месяцами: чей это итог, сказано над пилюлей
        _head(l, all: all, instead: month),
        if (widget.titled && month != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(month, style: _quiet)),
        const SizedBox(height: 10),
        _paint(
          66,
          (reveal) => PathPainter(scaler: MediaQuery.textScalerOf(context), palette: Tokens.palette, share: data.share, figure: figure, color: _color, surface: _surface, reveal: reveal),
          label: '${chartTitle(l, _spec, rows: all)}: ${chartValue(l, data.current, data.unit)}. $from ${chartNumber(l, data.from)}. $to ${chartNumber(l, data.to)}',
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // месяц набирается с нуля, подписывать ноль незачем
            Expanded(child: data.byMonths ? const SizedBox.shrink() : _edge(chartNumber(l, data.from), from)),
            const SizedBox(width: 12),
            Expanded(child: _edge(chartNumber(l, data.to), to, end: true)),
          ],
        ),
        if (data.toGoal)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_leftText(l, data.left, data.unit), key: const ValueKey('chart-under'), style: _quiet),
          ),
        if (data.changes.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text([data.changes.first.label == null ? l.chartChanges : l.chartChangesRows, if (unit.isNotEmpty) unit].join(', '), style: _quiet.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          _paint(
            180,
            (reveal) => ChangesPainter(
              scaler: MediaQuery.textScalerOf(context),
              palette: Tokens.palette,
              values: [for (final one in data.changes) one.value],
              figures: [for (final one in data.changes) chartChange(l, one.value)],
              labels: [for (final one in data.changes) one.label ?? chartMonth(l, one.month, short: true)],
              color: _color,
              good: (value) => !data.toGoal || (data.fromTop ? value <= 0 : value >= 0),
              reveal: reveal,
            ),
            label: [for (final one in data.changes) '${one.label ?? chartMonth(l, one.month)} ${chartChange(l, one.value)}'].join(', '),
          ),
        ],
        _latest(l, rowsOf(_spec, all).rows, now),
      ],
    );
  }

  Widget _levels(L l, List<Measure> all, DateTime now) {
    final period = _period ?? ChartPeriod.all;
    final data = lineOf(_spec, all, now: now, period: period);
    final current = data.current;
    if (current == null) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_head(l, all: all), _empty(l, all)]);
    final levels = levelsOf(_spec, all, now: now, period: period);
    final marks = _marksOf(l, data);
    final (low, high) = _range([for (final one in levels) ...[one.low, one.high], for (final one in marks) one.value]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l, all: all, instead: chartUnit(l, data.unit).isEmpty ? null : _capital(chartUnit(l, data.unit))),
        if (levels.isEmpty)
          _empty(l, all, other: true)
        else
          _paint(
            250,
            (reveal) => LevelsPainter(
              scaler: MediaQuery.textScalerOf(context),
              palette: Tokens.palette,
              levels: [for (final one in levels) (one.low, one.high)],
              low: low,
              high: high,
              marks: marks,
              color: _color,
              surface: _surface,
              from: data.points.length > 1 ? _whenOf(l, data.points.first, now) : '',
              to: _whenOf(l, data.points.last, now),
              reveal: reveal,
            ),
            label: '${chartTitle(l, _spec, rows: all)}: ${[for (final one in marks) '${one.name} ${one.figure}'].join(', ')}',
          ),
        if (!isListed(current)) _periods(l, ChartPeriod.values, period),
        _latest(l, rowsOf(_spec, all).rows, now),
      ],
    );
  }

  Widget _ring(L l, List<Measure> all, DateTime now) {
    final period = _period ?? ringPeriod(_spec, all);
    final data = ringOf(_spec, all, now: now, period: period);
    final nothing = rowsOf(_spec, all).rows.isEmpty;
    final parts = [for (final one in data.parts) (one.key, one.value)];
    final picked = parts.any((one) => one.$1 == _part) ? _part : null;
    final value = picked == null ? data.total : parts.firstWhere((one) => one.$1 == picked).$2;
    // дни по значениям: в кольце число дней, а единица — у пределов
    final unit = data.byDays ? _daysWord(l, value) : chartUnit(l, data.unit);
    String named(String key) => chartPart(l, key, unit: data.unit);
    void pick(String? key) {
      HapticFeedback.selectionClick();
      setState(() => _part = key == _part ? null : key);
    }

    RingPainter painter(double reveal) => RingPainter(
      scaler: MediaQuery.textScalerOf(context),
      palette: Tokens.palette,
      parts: parts,
      picked: picked,
      figure: chartNumber(l, value),
      caption: picked == null ? [if (unit.isNotEmpty) unit, if (!data.byDays) l.chartTotalWord].join(' ') : named(picked),
      reveal: reveal,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // заметка сама называется «Траты»: над кольцом — за какое время
        _head(l, all: all, instead: period == ChartPeriod.month ? _capital(chartMonth(l, now)) : _periodName(l, period)),
        if (nothing) _empty(l, all) else ...[
          const SizedBox(height: 4),
          _paint(
            200,
            painter,
            label: '${chartTitle(l, _spec, rows: all)}: ${[for (final (key, amount) in parts) '${named(key)} ${data.byDays ? l.chartDaysTotal(amount.round()) : chartValue(l, amount, data.unit)}'].join(', ')}',
            onTap: (spot, size) {
              if (painter(1).hit(size, spot) case final key?) pick(key);
            },
          ),
          const SizedBox(height: 12),
          if (parts.isEmpty) Center(child: Text(l.chartEmptyMonth, style: _quiet)),
          for (final (index, (key, amount)) in parts.indexed)
            _PartRow(
              key: ValueKey('chart-part-$key'),
              color: chartPartColor(key, index),
              name: named(key),
              value: data.byDays ? l.chartDaysTotal(amount.round()) : chartNumber(l, amount),
              share: '${(amount / data.total * 100).round()}%',
              selected: key == picked,
              onTap: () => pick(key),
            ),
          if (!rowsOf(_spec, all).rows.any(isListed)) _periods(l, ChartPeriod.values, period),
          // из чего сложилась выбранная часть
          if (picked != null) _latest(l, rowsOfPart(_spec, all, picked), now, title: named(picked), count: 5),
        ],
      ],
    );
  }

  Widget _bars(L l, List<Measure> all, DateTime now) {
    final data = barsOf(_spec, all, now: now);
    final rows = rowsOf(_spec, all).rows;
    if (rows.isEmpty) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_head(l, all: all), _empty(l, all)]);
    final last = data.bars.length - 1;
    // строку из заметки могли стереть, пока столбец выбран
    final index = math.min(_bar ?? last, last);
    final bar = data.bars[index];
    final average = data.average;
    final month = bar.label ?? chartMonth(l, bar.month), titled = _capital(month);
    final off = average == null ? 0.0 : bar.value - average;
    final amount = chartNumber(l, off.abs());
    final under = average == null
        ? titled
        : off >= 0
        ? l.chartAbove(titled, amount)
        : index == last && sumsUp(_spec.of, unit: data.unit)
        ? l.chartBelowYet(titled, amount)
        : l.chartBelow(titled, amount);
    BarsPainter painter(double reveal) => BarsPainter(
      scaler: MediaQuery.textScalerOf(context),
      palette: Tokens.palette,
      values: [for (final one in data.bars) one.value],
      labels: [for (final one in data.bars) one.label ?? chartMonth(l, one.month, short: true)],
      color: _color,
      surface: _surface,
      picked: index,
      pickedText: chartNumber(l, bar.value),
      average: average,
      averageText: average == null ? null : (l.chartAverageWord, chartNumber(l, average)),
      reveal: reveal,
    );
    final parted = bar.parts.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l, all: all, figure: chartNumber(l, bar.value), unit: chartUnit(l, data.unit), under: under),
        const SizedBox(height: 8),
        _paint(
          286,
          painter,
          label: '${chartTitle(l, _spec, rows: all)}: ${[for (final one in data.bars) '${one.label ?? chartMonth(l, one.month)} ${chartNumber(l, one.value)}'].join(', ')}',
          onTap: (spot, size) {
            HapticFeedback.selectionClick();
            setState(() => _bar = painter(1).at(size, spot));
          },
        ),
        if (parted) ...[
          const SizedBox(height: 18),
          Text(l.chartMadeOf(month), style: _quiet.copyWith(fontSize: 14)),
          const SizedBox(height: 2),
          for (final part in bar.parts.take(4))
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                children: [
                  Expanded(child: Text(chartPart(l, part.key), style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w500))),
                  Text(chartNumber(l, part.value), style: _quiet.copyWith(color: Tokens.muted)),
                ],
              ),
            ),
        ] else
          _latest(l, rows.where((one) => one.at.year == bar.month.year && one.at.month == bar.month.month), now),
      ],
    );
  }

  Widget _days(L l, List<Measure> all, DateTime now) {
    final data = daysOf(_spec, all, now: now);
    final picked = _day;
    String? under;
    if (picked != null) {
      final value = data.valueOn(picked), day = DateFormat.MMMMd(l.localeName).format(picked);
      final rows = data.rows.where((one) => DateUtils.isSameDay(one.at, picked));
      under = value <= 0 ? l.chartDayEmpty(day) : '$day: ${rows.map((one) => chartValue(l, one.value, one.unit)).join(' + ')}';
    } else if (data.rows.isNotEmpty) {
      under = _spec.of == 'workout' ? l.chartWorkoutDays(data.count, data.thisWeek) : l.chartRecordDays(data.count, data.thisWeek);
    }
    final months = <int, String>{};
    var seen = -1;
    for (var week = 0; week < chartWeeks - 1; week++) {
      final at = DateTime(data.start.year, data.start.month, data.start.day + week * 7);
      if (at.month == seen) continue;
      // первый месяц, от которого осталась неделя, соседу подписью мешает
      if (week == 0 && DateTime(at.year, at.month, at.day + 14).month != at.month) {
        seen = at.month;
        continue;
      }
      seen = at.month;
      months[week] = chartMonth(l, at, short: true);
    }
    final names = DateFormat.E(l.localeName);
    DaysPainter painter(double reveal) => DaysPainter(
      scaler: MediaQuery.textScalerOf(context),
      palette: Tokens.palette,
      start: data.start,
      end: data.end,
      weeks: chartWeeks,
      levelOf: data.levelOn,
      color: _color,
      months: months,
      weekdays: [for (var day = 0; day < 7; day++) _capital(names.format(DateTime(2026, 6, 1 + day)))],
      picked: picked,
      reveal: reveal,
    );
    if (data.rows.isEmpty) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_head(l, all: all), _empty(l, all)]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l, all: all, figure: '${data.count}', under: under),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) => _paint(
            painter(1).heightFor(box.maxWidth),
            painter,
            label: '${chartTitle(l, _spec, rows: all)}: ${data.count}',
            onTap: (spot, size) {
              final day = painter(1).dayAt(size, spot);
              if (day == null) return;
              HapticFeedback.selectionClick();
              setState(() => _day = day == _day ? null : day);
            },
          ),
        ),
        _latest(l, picked == null ? data.rows : data.rows.where((one) => DateUtils.isSameDay(one.at, picked)), now, count: 6),
      ],
    );
  }

  // ———————————————— настройка

  Future<void> _menu(L l, List<Measure> all) async {
    final line = lineOf(_spec, all, now: ref.read(clockProvider)());
    final picked = await showOptionsSheet<Object>(
      context,
      title: chartTitle(l, _spec, rows: all),
      selected: _spec.kind,
      options: [
        // любой вид — любым данным (хозяин 23.12.2026)
        for (final kind in ChartKind.values) SheetChoice(value: kind, title: _kindName(l, kind), icon: chartIcon(kind)),
        if (_spec.kind.hasGoal) SheetChoice(value: 'goal', title: l.chartGoalWord, icon: 'flag', subtitle: line.goal == null ? null : chartValue(l, line.goal!, line.unit)),
        if (_spec.kind.hasGoal && _spec.goal != null)SheetChoice(value: 'nogoal', title: l.chartNoGoal, icon: 'close'),
      ],
    );
    if (picked == null || !mounted) return;
    if (picked is ChartKind) {
      if (picked != _spec.kind) widget.onChange?.call(_spec.copyWith(kind: picked));
    } else if (picked == 'nogoal') {
      widget.onChange?.call(_spec.copyWith(noGoal: true));
    } else {
      final goal = await showNumberPad(context, title: l.chartGoalWord, min: 1, max: 1000000, unit: chartUnit(l, line.unit));
      if (goal != null && mounted) widget.onChange?.call(_spec.copyWith(goal: goal.toDouble(), goalAt: ref.read(clockProvider)()));
    }
  }
}

/// «дней» под числом в середине кольца: само число уже стоит крупно.
String _daysWord(L l, double days) => l.chartDaysTotal(days.round()).replaceFirst(RegExp(r'^\d+\s*'), '');

String _leftText(L l, double left, String? unit) => left <= .04 ? l.chartGoalReached : l.chartToGoal(chartValue(l, left, unit));

/// Максимум, нынешнее и цель; цели нет — минимум. Совпавшее с нынешним не повторяется.
List<LevelMark> _marksOf(L l, LineData data) {
  final current = data.current!.value, top = data.top!.value;
  final low = data.points.isEmpty ? current : [for (final one in data.points) one.value].reduce(math.min);
  LevelMark mark(double value, String name, {bool now = false, bool goal = false}) => LevelMark(value: value, figure: chartNumber(l, value), name: name, now: now, goal: goal);
  return [
    if (top != current) mark(top, l.chartTopWord),
    mark(current, isListed(data.current!) ? data.current!.label : l.chartNowWord, now: true),
    if (data.goal case final goal?) mark(goal, l.chartGoalWord, goal: true) else if (low != current && low != top) mark(low, l.chartLowWord),
  ];
}

String _kindName(L l, ChartKind kind) => switch (kind) {
  ChartKind.line => l.chartKindLine,
  ChartKind.path => l.chartKindPath,
  ChartKind.levels => l.chartKindLevels,
  ChartKind.ring => l.chartKindRing,
  ChartKind.bars => l.chartKindBars,
  ChartKind.days => l.chartKindDays,
};

String chartIcon(ChartKind kind) => switch (kind) {
  ChartKind.line => 'show_chart',
  ChartKind.path => 'linear_scale',
  ChartKind.levels => 'candlestick_chart',
  ChartKind.ring => 'donut_large',
  ChartKind.bars => 'bar_chart',
  ChartKind.days => 'calendar_view_month',
};

class _PartRow extends StatelessWidget {
  const _PartRow({super.key, required this.color, required this.name, required this.value, required this.share, required this.selected, required this.onTap});

  final Color color;
  final String name;
  final String value;
  final String share;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w500);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.short,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: selected ? Tokens.containerHighest : Colors.transparent, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5))),
              const SizedBox(width: 12),
              Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
              Text(value, style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              SizedBox(width: 48, child: Text(share, textAlign: TextAlign.end, style: style.copyWith(color: Tokens.onSurfaceVariant))),
            ],
          ),
        ),
      ),
    );
  }
}

/// График на карточке ленты: то же число и тот же рисунок, без касаний.
class ChartMini extends ConsumerWidget {
  const ChartMini({super.key, required this.spec, this.note = '', this.color, required this.surface});

  final ChartSpec spec;
  final String note;
  final Color? color;
  final Color surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final known = ref.watch(measuresProvider).value;
    if (known == null) return const SizedBox(height: 84);
    final all = spec.of == noteKey ? withNumbers(known, note) : known;
    final now = ref.watch(clockProvider)();
    final scaler = MediaQuery.textScalerOf(context);
    final ink = FolderPalette.ink(color ?? chartColorOf(spec.of));
    final quiet = Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 13, color: Tokens.onSurfaceVariant);
    final rows = rowsOf(spec, all).rows;
    if (rows.isEmpty) return Text(spec.of == noteKey ? l.chartEmptyNote(l.chartExampleNote) : l.chartEmpty(chartExample(l, spec, rows: all)), maxLines: 3, overflow: TextOverflow.ellipsis, style: quiet);
    Widget sheet(double height, CustomPainter painter) => CustomPaint(size: Size(double.infinity, height), painter: painter);
    switch (spec.kind) {
      case ChartKind.line:
        final data = lineOf(spec, all, now: now);
        final shown = rows.length > 46 ? rows.sublist(rows.length - 46) : rows;
        final (low, high) = _range([for (final one in shown) one.value, ?data.goal]);
        final goal = data.goal, current = data.current!.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(chartNumber(l, current), style: chartFigure(28))),
            sheet(
              54,
              LineChartPainter(
                scaler: scaler,
                palette: Tokens.palette,
                points: [for (final (index, one) in shown.indexed) LinePoint(shown.length == 1 ? 1 : index / (shown.length - 1), one.value)],
                low: low,
                high: high,
                color: ink,
                surface: surface,
                goal: goal,
                mini: true,
              ),
            ),
            if (goal != null) Text(_leftText(l, data.left, data.unit), maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet),
          ],
        );
      case ChartKind.path:
        final data = pathOf(spec, all, now: now)!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            sheet(40, PathPainter(scaler: scaler, palette: Tokens.palette, share: data.share, figure: chartNumber(l, data.current), color: ink, surface: surface, mini: true)),
            const SizedBox(height: 8),
            Text(
              data.toGoal ? _leftText(l, data.left, data.unit) : '${l.chartTopWord} ${chartNumber(l, data.to)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: quiet,
            ),
          ],
        );
      case ChartKind.levels:
        final data = lineOf(spec, all, now: now);
        final levels = levelsOf(spec, all, now: now);
        final marks = _marksOf(l, data);
        final (low, high) = _range([for (final one in levels) ...[one.low, one.high], for (final one in marks) one.value]);
        return sheet(
          90,
          LevelsPainter(scaler: scaler, palette: Tokens.palette, levels: [for (final one in levels) (one.low, one.high)], low: low, high: high, marks: marks, color: ink, surface: surface, mini: true),
        );
      case ChartKind.ring:
        final data = ringOf(spec, all, now: now);
        final caption = data.byDays ? _daysWord(l, data.total) : chartUnit(l, data.unit);
        return sheet(80, RingPainter(scaler: scaler, palette: Tokens.palette, parts: [for (final one in data.parts) (one.key, one.value)], figure: chartNumber(l, data.total), caption: caption, mini: true));
      case ChartKind.bars:
        final data = barsOf(spec, all, now: now);
        return sheet(
          84,
          BarsPainter(scaler: scaler, palette: Tokens.palette, values: [for (final one in data.bars) one.value], labels: const [], color: ink, surface: surface, picked: data.bars.length - 1, average: data.average, mini: true),
        );
      case ChartKind.days:
        final data = daysOf(spec, all, now: now, weeks: 11);
        return sheet(
          84,
          DaysPainter(
            scaler: scaler,
            palette: Tokens.palette,
            start: data.start,
            end: data.end,
            weeks: 11,
            color: ink,
            blank: Color.lerp(surface, Tokens.onSurface, .09)!,
            levelOf: data.levelOn,
            mini: true,
          ),
        );
    }
  }
}
