import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// «Напоминания могут опаздывать» — только пока впереди есть напоминание ко времени, а точные
/// будильники не разрешены (Android 14+ при установке их не даёт). Та же карточка, что
/// «Нужно место «всегда»»: появляется как следствие действия, а не при первом открытии.
class ExactAlarmCard extends ConsumerWidget {
  const ExactAlarmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(exactNeededProvider).value != true) return const SizedBox.shrink();
    final l = L.of(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
        decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(28)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(symbolIcon('alarm'), size: 20, color: Tokens.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(child: Text(l.exactCardTitle, style: text.titleMedium)),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.exactCardBody, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: ref.read(exactAlarmsProvider).ask, child: Text(l.placesPermissionAllow)),
            ),
          ],
        ),
      ),
    );
  }
}
