import 'package:flutter/material.dart';

import '../../core/format/reminder_format.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../core/widgets/diff_view.dart';
import '../../core/widgets/sheet_options.dart' show SheetTitle;
import '../../domain/note_links.dart' show shownTitle;
import '../../domain/text_diff.dart';
import '../../l10n/app_localizations.dart';
import '../../services/ask_service.dart';

/// Одна строка о сделанном: «Готово: «План» · Изменено: «Покупки» · Удалено 2 заметки».
String askDoneText(L l, AskDone done) {
  final changed = done.changes.where((one) => !one.deleted).toList();
  final deleted = done.changes.where((one) => one.deleted).toList();
  String title(NoteChange one) => shownTitle(one.title);
  // сделано разного понемногу — счётом: названия всех заметок в плашку не влезут, они в листе
  final one = [done.ids, changed, deleted].where((part) => part.isNotEmpty).length == 1;
  return [
    if (one && done.ids.length == 1) l.askDoneOne(done.titles.single) else if (done.ids.isNotEmpty) l.askDoneMany(done.ids.length),
    if (one && changed.length == 1) l.askChangedOne(title(changed.single)) else if (changed.isNotEmpty) l.askChangedMany(changed.length),
    if (one && deleted.length == 1) l.askDeletedOne(title(deleted.single)) else if (deleted.isNotEmpty) l.askDeletedMany(deleted.length),
    if (done.missed > 0) l.askMissed(done.missed),
  ].join(' · ');
}

/// Что поручение сделало с заметками: разница по каждой и общая «Отменить». true — отменить.
/// Касание заметки открывает её через [onOpen].
Future<bool> showAskChanges(BuildContext context, AskDone done, {required DateTime now, required ValueChanged<String> onOpen}) async {
  final undo = await showStowaSheet<bool>(
    context,
    backgroundColor: Tokens.container,
    builder: (sheet) {
      final l = L.of(sheet);
      void open(String id) {
        Navigator.pop(sheet, false);
        onOpen(id);
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: SheetTitle(l.askChangesTitle)),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final change in done.changes) _ChangeCard(change: change, now: now, onTap: change.deleted ? null : () => open(change.id)),
                  for (final (index, id) in done.ids.indexed)
                    _Card(
                      title: done.titles[index],
                      onTap: () => open(id),
                      children: [_Fact(icon: 'add', text: l.askChangeCreated)],
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(sheet, true),
                style: FilledButton.styleFrom(backgroundColor: Tokens.accent, foregroundColor: Tokens.onAccent, shape: const StadiumBorder()),
                icon: Icon(symbolIcon('undo'), size: 20),
                label: Text(l.undo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      );
    },
  );
  return undo ?? false;
}

class _ChangeCard extends StatelessWidget {
  const _ChangeCard({required this.change, required this.now, this.onTap});

  final NoteChange change;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return _Card(
      title: shownTitle(change.title),
      onTap: onTap,
      children: [
        if (change.deleted) _Fact(icon: 'delete', text: l.askChangeDeleted),
        // заголовок из первой строки меняется вместе с ней: разница строк это уже показывает
        if (change.renamed && !change.rewritten) DiffView(rows: diffRows(change.titleBefore, change.title)),
        if (change.rewritten) DiffView(rows: changedRows(diffRows(change.before, change.after))),
        for (final file in change.attached) _Fact(icon: 'attach_file', text: file.name),
        if (change.moved) _Fact(icon: 'folder', text: '${change.folderFrom ?? l.folderNone} → ${change.folderTo ?? l.folderNone}'),
        if (change.addedTags.isNotEmpty || change.removedTags.isNotEmpty)
          _Fact(icon: 'tag', text: [for (final name in change.addedTags) '+ #$name', for (final name in change.removedTags) '− #$name'].join('   ')),
        if (change.reminded)
          _Fact(
            icon: 'notifications',
            text: switch (change.reminderTo) {
              null => l.reminderCleared,
              final at when change.leadsTo.length == 1 && change.leadsTo.single == 0 => formatReminder(l, at, now),
              final at => '${formatReminder(l, at, now)} · ${leadsLabel(l, change.leadsTo)}',
            },
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children, this.onTap});

  final String title;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.containerHigh,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600, color: Tokens.onSurface)),
                  ),
                  if (onTap != null) Icon(symbolIcon('chevron_right'), size: 20, color: Tokens.muted),
                ],
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon(symbolIcon(icon), size: 18, color: Tokens.muted)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(fontSize: 14, height: 1.4, color: Tokens.onSurfaceVariant))),
      ],
    );
  }
}

/// «Удалить 24 заметки?» со списком названий. Закрыли лист — ничего не удаляется.
Future<bool> confirmAskDelete(BuildContext context, List<String> titles) async {
  final yes = await showStowaSheet<bool>(
    context,
    backgroundColor: Tokens.container,
    builder: (sheet) {
      final l = L.of(sheet);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(l.askDeleteAsk(titles.length), style: Theme.of(sheet).textTheme.titleLarge),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final title in titles)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(shownTitle(title), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, color: Tokens.onSurface)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheet, false),
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: Tokens.containerHighest, foregroundColor: Tokens.onSurface),
                    child: Text(l.cancel, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheet, true),
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: Tokens.error, foregroundColor: Tokens.onError),
                    child: Text(l.askDeleteYes, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
  return yes ?? false;
}
