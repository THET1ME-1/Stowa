import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/format/reminder_format.dart';
import '../../core/format/repeat_format.dart';
import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../data/repositories/items_repository.dart';
import '../../domain/note_links.dart' show shownTitle;
import '../../domain/reminder_leads.dart' show unpackLeads;
import '../../l10n/app_localizations.dart';
import '../composer/panel_text.dart' show remindPlaceLabel;
import '../item/item_screen.dart';
import '../places/reminder_permissions.dart';
import 'move_sheet.dart';
import 'plan_days.dart';

Route<void> plansRoute() => MaterialPageRoute(builder: (_) => const PlansScreen());

/// Ширина ленты на мониторе: дальше галочка уезжает от своего заголовка.
const _maxWidth = 760.0;

/// «Планы»: все напоминания по дням. Касание открывает заметку, время — переносит, галочка —
/// «Готово» (у повтора закрывает один раз).
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  // «сегодня» и «просрочено» меняются сами, без правки базы
  late final Timer _minute = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  bool _earlierOpen = false;

  @override
  void initState() {
    super.initState();
    _minute;
  }

  @override
  void dispose() {
    _minute.cancel();
    super.dispose();
  }

  DateTime get _now => ref.read(clockProvider)();
  ItemsRepository get _items => ref.read(itemsRepositoryProvider);

  Future<void> _done(PlanEntry entry) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final id = entry.plan.card.id;
    Haptics.send().ignore();
    if (entry.at == null) {
      final place = entry.plan.place;
      await _items.setPlaceReminder(id, null);
      showUndo(messenger, message: l.reminderCleared, label: l.undo, plain: true, onUndo: () => _items.setPlaceReminder(id, place));
      return;
    }
    final before = await _items.completeReminder(id, _now, shown: entry.at);
    showUndo(messenger, message: l.reminderCleared, label: l.undo, plain: true, onUndo: () => _items.restoreReminder(id, before));
  }

  /// Снять все давние разом: вернуть их можно только здесь, поэтому плашка есть всегда.
  Future<void> _clear(List<PlanEntry> entries) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Haptics.delete().ignore();
    final before = <String, RemindState?>{};
    for (final entry in entries) {
      final id = entry.plan.card.id;
      before[id] = await _items.completeReminder(id, _now);
    }
    showUndo(
      messenger,
      message: l.plansCleared(before.length),
      label: l.undo,
      onUndo: () async {
        for (final MapEntry(key: id, value: state) in before.entries) {
          await _items.restoreReminder(id, state);
        }
      },
    );
  }

  Future<void> _move(PlanEntry entry) async {
    final id = entry.plan.card.id;
    final to = await showMoveSheet(context, at: entry.at!, now: _now, repeats: entry.plan.repeat != null);
    if (to == null || !mounted) return;
    Haptics.move().ignore();
    final state = await _items.remindState(id);
    await _items.setReminder(id, to, before: unpackLeads(state?.before));
    if (!mounted) return;
    await askTimeReminder(providersOf(context), ScaffoldMessenger.of(context), L.of(context));
  }

  String _dayTitle(L l, DateTime day, DateTime now) {
    final days = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    if (days == 0) return l.plansToday;
    if (days == 1) return l.plansTomorrow;
    return sentence(DateFormat(day.year == now.year ? 'EEEE, d MMMM' : 'd MMMM y', l.localeName).format(day));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final desk = DeskMode.of(context);
    final plans = ref.watch(plansProvider).value;
    final now = _now;
    final board = planBoard(plans ?? const [], now);

    List<Widget> section(String title, List<PlanEntry> entries, {Widget? action, bool open = true, VoidCallback? onTitle, bool showDate = false}) => [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 0, 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: InkWell(
                    onTap: onTitle,
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        Flexible(child: Text(title, style: text.titleMedium!.copyWith(fontSize: 16, color: Tokens.onSurface))),
                        if (onTitle != null) ...[
                          const SizedBox(width: 6),
                          Icon(symbolIcon(open ? 'expand_less' : 'expand_more'), size: 22, color: Tokens.onSurfaceVariant),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
      if (open)
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _PlanRow(
              key: ValueKey('plan-${entry.plan.card.id}-${entry.missed ? 'late' : entry.at?.millisecondsSinceEpoch}'),
              entry: entry,
              now: now,
              showDate: showDate,
              onOpen: () => openItem(context, entry.plan.card.id),
              onDone: () => _done(entry),
              onMove: entry.at == null ? null : () => _move(entry),
            ),
          ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: ListView(
              padding: desk ? const EdgeInsets.fromLTRB(24, 18, 24, 40) : const EdgeInsets.fromLTRB(Space.screen, 6, Space.screen, 40),
              children: [
                Row(
                  children: [
                    if (Navigator.of(context).canPop()) ...[
                      IconButton(
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () => Navigator.pop(context),
                        style: IconButton.styleFrom(backgroundColor: Tokens.containerHigh, fixedSize: const Size.square(44)),
                        icon: Icon(symbolIcon('arrow_back'), size: 20, color: Tokens.onSurface),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        l.plansTitle,
                        style: desk ? text.headlineMedium!.copyWith(fontSize: 32, height: 1.15, letterSpacing: -0.6) : text.titleLarge!.copyWith(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                if (plans != null && board.isEmpty) _EmptyPlans(message: l.plansEmpty),
                if (board.overdue.isNotEmpty) ...section(l.plansOverdue, board.overdue, showDate: true),
                if (board.earlier.isNotEmpty)
                  ...section(
                    '${l.plansEarlier} · ${board.earlier.length}',
                    board.earlier,
                    showDate: true,
                    open: _earlierOpen,
                    onTitle: () {
                      HapticFeedback.selectionClick();
                      setState(() => _earlierOpen = !_earlierOpen);
                    },
                    action: TextButton(
                      key: const ValueKey('plans-clear'),
                      onPressed: () => _clear(board.earlier),
                      style: TextButton.styleFrom(backgroundColor: Tokens.containerHigh, foregroundColor: Tokens.onSurface, minimumSize: const Size(48, 40)),
                      child: Text(l.plansClear),
                    ),
                  ),
                for (final day in board.days) ...section(_dayTitle(l, day.day, now), day.entries),
                if (board.byPlace.isNotEmpty) ...section(l.plansByPlace, board.byPlace),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Напоминание: время слева переносит, середина открывает заметку, галочка справа закрывает.
class _PlanRow extends StatelessWidget {
  const _PlanRow({super.key, required this.entry, required this.now, required this.showDate, required this.onOpen, required this.onDone, required this.onMove});

  final PlanEntry entry;
  final DateTime now;

  /// У просроченных день разный: он стоит под часом.
  final bool showDate;
  final VoidCallback onOpen;
  final VoidCallback onDone;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final card = entry.plan.card;
    final repeat = entry.plan.repeat;
    final place = entry.plan.place;
    final soft = text.bodySmall!.copyWith(color: Tokens.onSurfaceVariant, height: 1.3);
    final about = [
      if (entry.at == null && place != null) (icon: 'location_on', label: remindPlaceLabel(l, place.kind, name: place.name, day: place.day, now: now), color: Tokens.onSurfaceVariant),
      if (repeat != null) (icon: 'repeat', label: sentence(repeatLabel(l, repeat)), color: Tokens.onSurfaceVariant),
      if (card.folderName != null)
        (icon: card.folderIcon ?? 'folder', label: card.folderName!, color: card.folderColor == null ? Tokens.onSurfaceVariant : FolderPalette.ink(card.folderColor!)),
    ];
    return Material(
      color: Tokens.container,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Row(
            children: [
              if (entry.at case final at?) ...[
                Tooltip(
                  message: repeat == null ? l.plansMove : l.plansMoveOnce,
                  child: Material(
                    key: ValueKey('plan-move-${card.id}'),
                    color: entry.missed ? Tokens.error.withValues(alpha: 0.14) : Tokens.containerHighest,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onMove,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 68, minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                DateFormat.jm(l.localeName).format(at),
                                maxLines: 1,
                                style: text.labelLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: entry.missed ? Tokens.error : Tokens.onSurface),
                              ),
                              if (showDate)
                                Text(DateFormat.MMMd(l.localeName).format(at), maxLines: 1, style: text.labelSmall!.copyWith(color: entry.missed ? Tokens.error : Tokens.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ] else
                const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shownTitle(card.title), maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodyLarge!.copyWith(fontSize: 16, height: 1.25, fontWeight: FontWeight.w600)),
                    for (final one in about) ...[
                      const SizedBox(height: 3),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(symbolIcon(one.icon), size: 15, color: one.color)),
                          const SizedBox(width: 5),
                          Expanded(child: Text(one.label, maxLines: 2, overflow: TextOverflow.ellipsis, style: soft)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                key: ValueKey('plan-done-${card.id}'),
                tooltip: l.homeReminderDone,
                onPressed: onDone,
                style: IconButton.styleFrom(backgroundColor: Tokens.graphite, fixedSize: const Size.square(44)),
                icon: Icon(symbolIcon('check'), size: 22, color: Tokens.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPlans extends StatelessWidget {
  const _EmptyPlans({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 96, 24, 0),
    child: Column(
      children: [
        Icon(symbolIcon('event_repeat'), size: 44, color: Tokens.onSurfaceVariant),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
        ),
      ],
    ),
  );
}
