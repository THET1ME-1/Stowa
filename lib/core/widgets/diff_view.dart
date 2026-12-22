import 'package:flutter/material.dart';

import '../../domain/note_blocks.dart' show embedLine;
import '../../domain/text_diff.dart';
import '../icons/icon_registry.dart';
import '../theme/folder_palette.dart';
import '../theme/tokens.dart';

final _check = RegExp(r'^\s*[-*+] \[([ xX])\] ');

/// Куски строки без первых [skip] знаков.
List<WordPiece> _after(List<WordPiece> pieces, int skip) {
  final rest = <WordPiece>[];
  for (final piece in pieces) {
    if (skip >= piece.text.length) {
      skip -= piece.text.length;
      continue;
    }
    rest.add(WordPiece(piece.text.substring(skip), changed: piece.changed));
    skip = 0;
  }
  return rest;
}

/// Разница строк: убранное зачёркнуто на красноватом, добавленное — на мятном, с отметкой
/// «−» и «+» слева, чтобы читалось и без цвета. В паре изменённых строк сами слова
/// подсвечены плотнее. null в [rows] — пропущенные одинаковые строки.
class DiffView extends StatelessWidget {
  const DiffView({super.key, required this.rows});

  final List<DiffRow?> rows;

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 15, height: 1.5, color: Tokens.onSurface);
    final mint = FolderPalette.colors['mint']!;
    final dark = Tokens.palette.isDark;
    Color? lineTint(DiffKind kind) => switch (kind) {
      DiffKind.same => null,
      DiffKind.added => mint.withValues(alpha: dark ? 0.16 : 0.32),
      DiffKind.removed => Tokens.error.withValues(alpha: 0.12),
    };
    Color wordTint(DiffKind kind) => kind == DiffKind.added ? mint.withValues(alpha: dark ? 0.42 : 0.7) : Tokens.error.withValues(alpha: 0.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          if (row == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Text('…', style: body.copyWith(color: Tokens.muted, height: 1.2)),
            )
          else
            Container(
              margin: const EdgeInsets.symmetric(vertical: 1),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: lineTint(row.kind), borderRadius: BorderRadius.circular(8)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 16,
                    child: Text(switch (row.kind) {
                      DiffKind.same => '',
                      DiffKind.added => '+',
                      DiffKind.removed => '−',
                    }, style: body.copyWith(fontWeight: FontWeight.w700, color: row.kind == DiffKind.added ? FolderPalette.ink(mint) : Tokens.error)),
                  ),
                  Expanded(
                    child: switch (embedLine.firstMatch(row.text)) {
                      // картинка — значком и именем файла, без скобок разметки
                      final embed? => Row(
                        children: [
                          Icon(symbolIcon('image'), size: 18, color: Tokens.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              embed.group(1)!.trim().split('/').last,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: body.copyWith(color: Tokens.muted, decoration: row.kind == DiffKind.removed ? TextDecoration.lineThrough : null, decorationColor: Tokens.muted),
                            ),
                          ),
                        ],
                      ),
                      _ => Text.rich(
                        TextSpan(
                          children: [
                            // пункт списка — галочкой, а не «- [ ]»
                            if (_check.firstMatch(row.text) case final check?)
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Icon(
                                    symbolIcon(check.group(1) == ' ' ? 'check_box_outline_blank' : 'check_box'),
                                    size: 19,
                                    color: row.kind == DiffKind.removed ? Tokens.onSurfaceVariant : Tokens.onSurface,
                                  ),
                                ),
                              ),
                            if (row.pieces case final pieces?)
                              for (final piece in _after(pieces, _check.firstMatch(row.text)?.end ?? 0))
                                TextSpan(
                                  text: piece.text,
                                  style: piece.changed
                                      ? body.copyWith(backgroundColor: wordTint(row.kind), decoration: row.kind == DiffKind.removed ? TextDecoration.lineThrough : null, decorationColor: Tokens.onSurface)
                                      : body.copyWith(color: row.kind == DiffKind.removed ? Tokens.onSurfaceVariant : null),
                                )
                            else
                              TextSpan(
                                text: row.text.substring(_check.firstMatch(row.text)?.end ?? 0),
                                style: row.kind == DiffKind.removed ? body.copyWith(color: Tokens.onSurfaceVariant, decoration: TextDecoration.lineThrough, decorationColor: Tokens.onSurfaceVariant) : body,
                              ),
                          ],
                        ),
                      ),
                    },
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
