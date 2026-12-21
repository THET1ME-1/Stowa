/// Согласие на отправку заметок стороннему ИИ (правило Apple 5.1.2(i)).
///
/// Разбор идёт у поставщика по ключу человека, поэтому перед первой отправкой и при
/// смене поставщика Stowa говорит, кому и что уйдёт, и ждёт ответа. Согласие помнится
/// адресом (`AiSettings.consentHost`): ключ того же поставщика заново не спрашивает,
/// другой адрес — спрашивает. Без согласия разбор стоит, ключ остаётся на месте.
library;

import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../data/settings_repository.dart';
import '../../domain/ai_providers.dart';
import '../../l10n/app_localizations.dart';

/// Окно согласия. true — человек разрешил; «Не сейчас» и закрытое окно — false.
Future<bool> askAiConsent(BuildContext context, AiProvider? provider, String baseUrl) async {
  final host = aiHostOf(baseUrl);
  final allowed = await showStowaSheet<bool>(
    context,
    maxHeightFactor: null,
    builder: (sheet) => _ConsentBody(name: provider?.name ?? host, host: host, onAnswer: (yes) => Navigator.pop(sheet, yes)),
  );
  return allowed ?? false;
}

/// Спросить и записать ответ: да — согласие этому адресу, нет — разбор выключен, ключ лежит.
Future<bool> settleAiConsent(BuildContext context, SettingsRepository settings, {required AiProvider? provider, required String baseUrl}) async {
  final yes = await askAiConsent(context, provider, baseUrl);
  if (yes) {
    await settings.saveConsent(aiHostOf(baseUrl));
  } else {
    await settings.setAiEnabled(false);
  }
  return yes;
}

// поля кнопок уже обычных 24: на 320 точках «Разрешить» и «Nicht jetzt» влезают целиком
const _buttonPadding = EdgeInsets.symmetric(horizontal: 10);

class _ConsentBody extends StatelessWidget {
  const _ConsentBody({required this.name, required this.host, required this.onAnswer});

  final String name;
  final String host;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      key: const ValueKey('ai-consent'),
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.screen + 8, 0, Space.screen + 8, Space.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.aiConsentTitle(name), style: text.titleLarge),
            const SizedBox(height: 8),
            Text(l.aiConsentWhere(host), style: text.bodyMedium!.copyWith(color: Tokens.muted, height: 1.4)),
            const SizedBox(height: 18),
            // что уходит поставщику — карточкой, по строке на вид данных
            DecoratedBox(
              decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.tile)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.aiConsentWhat, style: text.labelLarge!.copyWith(color: Tokens.onSurfaceVariant)),
                    const SizedBox(height: 6),
                    _Line(icon: 'notes', label: l.aiConsentNotes),
                    _Line(icon: 'link', label: l.aiConsentLinks),
                    _Line(icon: 'image', label: l.aiConsentImages),
                    _Line(icon: 'auto_awesome', label: l.aiConsentAsks),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _Line(icon: 'lock', label: l.aiConsentKeep, muted: true),
            ),
            const SizedBox(height: 20),
            // ответы поровну на всю ширину, согласие залито
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    key: const ValueKey('ai-consent-later'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), padding: _buttonPadding, backgroundColor: Tokens.containerHighest, foregroundColor: Tokens.onSurface),
                    onPressed: () => onAnswer(false),
                    child: Text(l.aiConsentLater, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('ai-consent-allow'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), padding: _buttonPadding),
                    onPressed: () => onAnswer(true),
                    child: Text(l.aiConsentAllow, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.label, this.muted = false});

  final String icon;
  final String label;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final color = muted ? Tokens.muted : Tokens.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(symbolIcon(icon), size: 20, color: muted ? Tokens.muted : Tokens.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: color, height: 1.35))),
        ],
      ),
    );
  }
}
