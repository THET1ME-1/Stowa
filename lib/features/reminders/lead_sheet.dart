import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format/reminder_format.dart';
import '../../core/widgets/number_pad.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/format/repeat_format.dart';
import '../../domain/recurrence.dart';
import '../../domain/reminder_leads.dart';
import '../../l10n/app_localizations.dart';
import 'repeat_sheet.dart';

/// «Когда напомнить»: отметок сколько угодно сразу, поэтому лист не закрывается по касанию, а
/// каждая правка уходит в [onChanged] тут же. [at] — время события: под отметкой видно, когда
/// она прозвенит, а те, чьё время прошло, не предлагаются. null — выбор для настроек.
/// [onRepeat] — строка «Повтор» первой; без неё лист о повторе молчит.
Future<void> showLeadSheet(
  BuildContext context, {
  DateTime? at,
  required List<int> leads,
  required DateTime now,
  required ValueChanged<List<int>> onChanged,
  Recurrence? repeat,
  ValueChanged<Recurrence?>? onRepeat,
}) => showOptionsSheetWith<void>(context, (sheet) => _LeadSheet(at: at, leads: leads, now: now, onChanged: onChanged, repeat: repeat, onRepeat: onRepeat));

class _LeadSheet extends StatefulWidget {
  const _LeadSheet({required this.at, required this.leads, required this.now, required this.onChanged, this.repeat, this.onRepeat});

  final Recurrence? repeat;
  final ValueChanged<Recurrence?>? onRepeat;
  final DateTime? at;
  final List<int> leads;
  final DateTime now;
  final ValueChanged<List<int>> onChanged;

  @override
  State<_LeadSheet> createState() => _LeadSheetState();
}

class _LeadSheetState extends State<_LeadSheet> {
  late Set<int> _on = {...widget.leads};

  /// Готовые и свои; своя остаётся в листе и снятой, чтобы её можно было вернуть.
  late final Set<int> _all = {...leadPresets, ...widget.leads};

  late Recurrence? _repeat = widget.repeat;

  /// У повтора отметки не отпадают: к первому разу «за час» уже не успевает, к следующему успеет.
  DateTime? get _at => _repeat == null ? widget.at : null;

  DateTime? _ring(int lead) => _at == null ? null : ringsOf(_at!, [lead]).single.at;

  Future<void> _pickRepeat() => showRepeatSheet(
    context,
    at: widget.at!,
    repeat: _repeat,
    onChanged: (rule) {
      setState(() => _repeat = rule);
      widget.onRepeat!(rule);
    },
  );

  void _set(Set<int> next) {
    HapticFeedback.selectionClick();
    setState(() => _on = next);
    widget.onChanged(sortedLeads(next));
  }

  void _toggle(int lead) {
    // последняя отметка остаётся: напоминание без звонка — обман, снимают его отдельной кнопкой
    if (_on.length == 1 && _on.contains(lead)) return;
    _set(_on.contains(lead) ? ({..._on}..remove(lead)) : {..._on, lead});
  }

  /// Своя отметка: сперва единица, потом число калькулятором.
  Future<void> _custom() async {
    final l = L.of(context);
    final left = _at?.difference(widget.now).inMinutes;
    // больше, чем осталось до события, не набрать; единица, которая не влезает, не предлагается
    int most(int unit, int limit) => left == null ? limit : math.min(limit, (left - 1) ~/ unit);
    final units = [
      (unit: 1, name: l.leadUnitMinutes, icon: 'timer', most: most(1, 999)),
      (unit: 60, name: l.leadUnitHours, icon: 'schedule', most: most(60, 99)),
      (unit: 1440, name: l.leadUnitDays, icon: 'today', most: most(1440, 365)),
      (unit: 10080, name: l.leadUnitWeeks, icon: 'date_range', most: most(10080, 52)),
    ].where((one) => one.most > 0).toList();
    final unit = await showOptionsSheet<int>(
      context,
      title: l.leadCustom,
      options: [for (final one in units) SheetChoice(value: one.unit, title: one.name, icon: one.icon)],
    );
    if (unit == null || !mounted) return;
    final chosen = units.firstWhere((one) => one.unit == unit);
    final count = await showNumberPad(context, title: chosen.name, min: 1, max: chosen.most);
    if (count == null || !mounted) return;
    _all.add(count * unit);
    _set({..._on, count * unit});
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final shown = [
      for (final lead in _all.toList()..sort())
        if (_on.contains(lead) || (_ring(lead)?.isAfter(widget.now) ?? true)) lead,
    ];
    final minutes = _at?.difference(widget.now).inMinutes;
    return SheetOptionsBody(
      title: l.leadTitle,
      children: [
        if (widget.onRepeat != null)
          SheetOption(
            key: const ValueKey('lead-repeat'),
            title: l.repeatTitle,
            subtitle: _repeat == null ? l.repeatNever : sentence(repeatLabel(l, _repeat!)),
            icon: 'event_repeat',
            onTap: _pickRepeat,
          ),
        for (final lead in shown)
          SheetOption(
            key: ValueKey('lead-$lead'),
            title: sentence(leadLabel(l, lead)),
            subtitle: switch (_ring(lead)) {
              final ring? => sentence(formatReminder(l, ring, widget.now)),
              null => null,
            },
            icon: lead == 0 ? 'notifications_active' : 'schedule',
            selected: _on.contains(lead),
            onTap: () => _toggle(lead),
          ),
        if (minutes == null || minutes > 1) SheetOption(key: const ValueKey('lead-custom'), title: l.leadCustom, icon: 'more_time', onTap: _custom),
      ],
    );
  }
}
