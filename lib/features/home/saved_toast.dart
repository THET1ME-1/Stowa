import 'package:flutter/material.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';

/// Белая плашка над строкой: что случилось и действие, пока не поздно.
class SavedToast extends StatelessWidget {
  const SavedToast({super.key, required this.icon, required this.message, this.actionLabel, this.onAction, this.detailLabel, this.onDetail, this.busy = false});

  /// Вторая строка, которая открывает подробности: «Что изменилось».
  final String? detailLabel;
  final VoidCallback? onDetail;

  /// Дело ещё идёт: в кружке крутилка вместо значка.
  final bool busy;
  final String icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(color: Tokens.accent, borderRadius: BorderRadius.circular(28)),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: Tokens.graphite, shape: BoxShape.circle),
            child: busy
                ? Padding(
                    padding: const EdgeInsets.all(9),
                    child: CircularProgressIndicator(strokeWidth: 2.4, strokeCap: StrokeCap.round, color: Tokens.onSurface),
                  )
                : Icon(symbolIcon(icon), size: 20, color: Tokens.onSurface),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: onDetail != null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDetail,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      // с подробностями в плашке бывает три дела разом: «Готово · Изменено · Удалено»
                      maxLines: onDetail == null ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium!.copyWith(fontSize: 14, fontWeight: FontWeight.w500, color: Tokens.onAccent),
                    ),
                    if (detailLabel case final label?)
                      Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 2),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium!.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Tokens.onAccent.withValues(alpha: 0.72),
                            decoration: TextDecoration.underline,
                            decorationColor: Tokens.onAccent.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                backgroundColor: Tokens.accentTonal,
                foregroundColor: Tokens.onAccent,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: const StadiumBorder(),
                textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
