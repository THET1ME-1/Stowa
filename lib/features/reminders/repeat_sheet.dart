import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format/reminder_format.dart';
import '../../core/format/repeat_format.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/number_pad.dart';
import '../../core/widgets/sheet_options.dart';
import '../../domain/recurrence.dart';
import '../../l10n/app_localizations.dart';

/// «Повтор»: дни недели сверху отмечаются по одному, поэтому лист не закрывается по касанию, а
/// каждый выбор уходит в [onChanged] тут же. [at] — время напоминания: от него «каждую неделю»
/// берёт день, «каждый месяц» — число. null в [onChanged] — не повторять.
Future<void> showRepeatSheet(BuildContext context, {required DateTime at, required Recurrence? repeat, required ValueChanged<Recurrence?> onChanged}) =>
    showOptionsSheetWith<void>(context, (sheet) => _RepeatSheet(at: at, repeat: repeat, onChanged: onChanged));

class _RepeatSheet extends StatefulWidget {
  const _RepeatSheet({required this.at, required this.repeat, required this.onChanged});

  final DateTime at;
  final Recurrence? repeat;
  final ValueChanged<Recurrence?> onChanged;

  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  late Recurrence? _rule = widget.repeat;

  void _set(Recurrence? rule) {
    HapticFeedback.selectionClick();
    setState(() => _rule = rule);
    widget.onChanged(rule);
  }

  Recurrence _weekly(Set<int> days, {int every = 1}) =>
      Recurrence(unit: RepeatUnit.week, every: every, weekdays: days, hour: widget.at.hour, minute: widget.at.minute);

  void _toggle(int day) {
    final rule = _rule;
    if (rule == null || rule.unit != RepeatUnit.week) return _set(_weekly({day}));
    final days = rule.weekdays.contains(day) ? ({...rule.weekdays}..remove(day)) : {...rule.weekdays, day};
    // последний день остаётся: снять повтор — «Не повторять»
    if (days.isNotEmpty) _set(_weekly(days, every: rule.every));
  }

  /// Свой период: сперва единица, потом число.
  Future<void> _custom() async {
    final l = L.of(context);
    final units = [
      (unit: RepeatUnit.hour, name: l.leadUnitHours, icon: 'schedule'),
      (unit: RepeatUnit.day, name: l.leadUnitDays, icon: 'today'),
      (unit: RepeatUnit.week, name: l.leadUnitWeeks, icon: 'date_range'),
      (unit: RepeatUnit.month, name: l.repeatUnitMonths, icon: 'calendar_month'),
      (unit: RepeatUnit.year, name: l.repeatUnitYears, icon: 'event_repeat'),
    ];
    final unit = await showOptionsSheet<RepeatUnit>(
      context,
      title: l.repeatCustom,
      options: [for (final one in units) SheetChoice(value: one.unit, title: one.name, icon: one.icon)],
    );
    if (unit == null || !mounted) return;
    final count = await showNumberPad(context, title: units.firstWhere((one) => one.unit == unit).name, min: 1, max: 99);
    if (count == null || !mounted) return;
    final rule = _rule;
    _set(unit == RepeatUnit.week && rule?.unit == RepeatUnit.week ? _weekly(rule!.weekdays, every: count) : Recurrence.from(widget.at, unit, every: count));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final at = widget.at;
    final presets = [
      (key: 'day', rule: Recurrence.from(at, RepeatUnit.day), icon: 'today'),
      (key: 'work', rule: _weekly(workdays), icon: 'work'),
      (key: 'week', rule: Recurrence.from(at, RepeatUnit.week), icon: 'date_range'),
      (key: 'month', rule: Recurrence.from(at, RepeatUnit.month), icon: 'calendar_month'),
      (key: 'year', rule: Recurrence.from(at, RepeatUnit.year), icon: 'event_repeat'),
    ];
    // выбранное, которого нет среди готовых: «каждые 2 недели: пн, чт»
    final own = _rule != null && presets.every((one) => one.rule != _rule);
    final days = _rule?.unit == RepeatUnit.week ? _rule!.weekdays : const <int>{};
    return SheetOptionsBody(
      title: l.repeatTitle,
      top: Row(
        children: [
          for (var day = 1; day <= 7; day++) ...[
            if (day > 1) const SizedBox(width: 4),
            Expanded(child: _DayButton(key: ValueKey('repeat-day-$day'), label: weekdayShort(l, day), on: days.contains(day), onTap: () => _toggle(day))),
          ],
        ],
      ),
      children: [
        SheetOption(key: const ValueKey('repeat-never'), title: l.repeatNever, icon: 'looks_one', selected: _rule == null, onTap: () => _set(null)),
        for (final one in presets)
          SheetOption(key: ValueKey('repeat-${one.key}'), title: sentence(repeatLabel(l, one.rule)), icon: one.icon, selected: one.rule == _rule, onTap: () => _set(one.rule)),
        SheetOption(
          key: const ValueKey('repeat-custom'),
          title: l.repeatCustom,
          subtitle: own ? sentence(repeatLabel(l, _rule!)) : null,
          icon: 'edit_calendar',
          selected: own,
          onTap: _custom,
        ),
      ],
    );
  }
}

/// День недели в строке из семи: выбранный — белый.
class _DayButton extends StatelessWidget {
  const _DayButton({super.key, required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    child: Material(
      color: on ? Tokens.accent : Tokens.containerHigh,
      borderRadius: BorderRadius.circular(on ? 16 : 24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: on ? Tokens.onAccent : Tokens.onSurface)),
            ),
          ),
        ),
      ),
    ),
  );
}
