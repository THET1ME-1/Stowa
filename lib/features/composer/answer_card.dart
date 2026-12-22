import 'package:flutter/material.dart';

import '../../core/format/chart_words.dart';
import '../../core/format/tally_words.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/sheet_options.dart';
import '../../domain/note_links.dart' show shownTitle;
import '../../domain/tally.dart';
import '../../l10n/app_localizations.dart';
import '../../services/ask_service.dart';

/// Ответ ИИ над строкой: слова, заметки, откуда он взят, «В заметку» и крестик. Сам не исчезает:
/// его читают, а не замечают.
class AnswerCard extends StatefulWidget {
  const AnswerCard({super.key, required this.answer, required this.now, required this.onOpen, required this.onKeep, required this.onUndo, required this.onClose});

  final AskAnswered answer;
  final DateTime now;
  final ValueChanged<String> onOpen;
  final VoidCallback onKeep;

  /// К вопросу был приложен файл, и он с ответом уже лежит заметкой: вместо «В заметку».
  final VoidCallback onUndo;
  final VoidCallback onClose;

  @override
  State<AnswerCard> createState() => _AnswerCardState();
}

class _AnswerCardState extends State<AnswerCard> {
  static const _shown = 3;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final answer = widget.answer;
    final sources = answer.sources;
    final hidden = sources.length > _shown + 1 ? sources.length - _shown : 0;
    final muted = text.bodySmall!.copyWith(color: Tokens.muted, height: 1.35);
    return Container(
      key: const ValueKey('answer-card'),
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .5),
      decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.card)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(answer.question, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
                  const SizedBox(height: 6),
                  SelectableText(answer.text, style: text.bodyLarge!.copyWith(fontSize: 17, fontWeight: FontWeight.w500, height: 1.4, color: Tokens.onSurface)),
                  if (!answer.grounded) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.answerCheck, style: muted)),
                  if (sources.isNotEmpty) const SizedBox(height: 10),
                  AnimatedSize(
                    duration: Motion.medium,
                    curve: Motion.emphasized,
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final one in hidden > 0 && !_open ? sources.take(_shown) : sources)
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => widget.onOpen(one.id),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  Icon(symbolIcon('description'), size: 18, color: Tokens.onSurfaceVariant),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(shownTitle(one.title), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w500))),
                                  const SizedBox(width: 10),
                                  Text(tallyDay(l, one.at, now: widget.now), style: muted),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (hidden > 0)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setState(() => _open = !_open),
                        icon: Icon(symbolIcon(_open ? 'expand_less' : 'expand_more'), size: 18),
                        label: Text(_open ? l.propertiesLess : l.propertiesMore(hidden)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('answer-keep'),
                    onPressed: answer.saved == null ? widget.onKeep : widget.onUndo,
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: Tokens.containerHighest, foregroundColor: Tokens.onSurface),
                    child: Text(answer.saved == null ? l.answerKeep : l.undo),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  key: const ValueKey('answer-close'),
                  onPressed: widget.onClose,
                  tooltip: l.photoClose,
                  style: IconButton.styleFrom(minimumSize: const Size(44, 44), backgroundColor: Tokens.containerHighest, foregroundColor: Tokens.onSurface),
                  icon: Icon(symbolIcon('close'), size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Записи, из которых сложен ответ строки: день, число, заметка. Касание открывает заметку.
Future<void> showTallyRecords(
  BuildContext context, {
  required Tally asked,
  required TallyResult got,
  required Map<String, String> titles,
  required DateTime now,
  required ValueChanged<String> onOpen,
}) => showStowaSheet<void>(
  context,
  backgroundColor: Tokens.container,
  builder: (sheet) {
    final l = L.of(sheet);
    final text = Theme.of(sheet).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tallyValue(l, asked, got, now: now), style: TextStyle(fontFamily: 'Unbounded', fontSize: 24, fontWeight: FontWeight.w700, height: 1.25, color: Tokens.onSurface)),
              const SizedBox(height: 4),
              Text(tallyNote(l, asked, got, now: now), style: text.bodyMedium!.copyWith(color: Tokens.muted)),
            ],
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            itemCount: got.rows.length,
            itemBuilder: (context, index) {
              final one = got.rows[index];
              final title = shownTitle(titles[one.itemId] ?? '');
              final said = one.label.isEmpty ? '' : one.label[0].toUpperCase() + one.label.substring(1);
              return Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 4),
                child: SheetOption(
                  title: chartValue(l, one.value, one.unit),
                  icon: 'description',
                  subtitle: [tallyDay(l, one.at, now: now), if (said.isNotEmpty && !title.toLowerCase().contains(one.label.toLowerCase())) said, if (title.isNotEmpty) title].join(' · '),
                  radius: sheetRowRadius(index, got.rows.length),
                  onTap: () {
                    Navigator.pop(sheet);
                    onOpen(one.itemId);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  },
);
