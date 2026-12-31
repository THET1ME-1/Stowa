import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import 'plan_days.dart';
import 'plans_screen.dart';

/// Сколько просрочено за последнюю неделю: о давнем главная не напоминает.
int overdueCount(WidgetRef ref) => planBoard(ref.watch(plansProvider).value ?? const [], ref.watch(clockProvider)()).overdue.length;

void _open(BuildContext context) => Navigator.of(context).push(plansRoute());

/// Вход в «Планы» рядом с напоминаниями главной: точка — есть просроченные. Растягивается на
/// высоту карточки рядом.
class PlansButton extends ConsumerWidget {
  const PlansButton({super.key, this.radius = Radii.card});

  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final late = overdueCount(ref) > 0;
    return Tooltip(
      message: L.of(context).plansTitle,
      child: Material(
        key: const ValueKey('home-plans'),
        color: Tokens.containerHigh,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Center(
            child: Badge(
              isLabelVisible: late,
              smallSize: 9,
              backgroundColor: Tokens.error,
              child: Icon(symbolIcon('event_upcoming'), size: 24, color: Tokens.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

/// Уже этого карточке напоминания и кнопке рядом тесно: от «Завтра в 09:00» оставалось «Завтра в 0…».
const plansBesideFrom = 360.0;

/// «Планы» строкой. Впереди напоминаний нет, а просроченные есть — «Просрочено · 2» на их месте;
/// [always] — и без просроченных: на узком экране строка стоит под карточкой вместо кнопки.
class PlansBar extends ConsumerWidget {
  const PlansBar({super.key, this.always = false});

  final bool always;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final count = overdueCount(ref);
    if (count == 0 && !always) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, 16),
      child: Material(
        key: ValueKey(always ? 'home-plans' : 'home-overdue'),
        color: Tokens.containerHigh,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(symbolIcon('event_upcoming'), size: 22, color: count == 0 ? Tokens.onSurface : Tokens.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text([if (always) l.plansTitle, if (count > 0) '${always ? l.plansOverdue.toLowerCase() : l.plansOverdue} · $count'].join(', '), style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  Icon(symbolIcon('chevron_right'), size: 22, color: Tokens.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
