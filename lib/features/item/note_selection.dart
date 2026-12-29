import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../data/repositories/folders_repository.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/tags_repository.dart';
import '../../l10n/app_localizations.dart';
import '../composer/line_dock.dart' show FolderPickerSheet;
import '../folder/folder_sheets.dart';
import '../tags/tag_picker.dart';
import 'delete_notes.dart';
import 'item_actions.dart';

/// Что выбрано на главной: удержание начинает выбор, дальше касания добавляют и снимают.
/// Пусто — обычный режим, касание открывает.
class HomeSelection extends ChangeNotifier {
  final _notes = <String, ItemCard>{};
  final _folders = <String, FolderCard>{};

  bool get active => count > 0;
  int get count => _notes.length + _folders.length;
  List<ItemCard> get notes => [..._notes.values];
  List<FolderCard> get folders => [..._folders.values];
  bool hasNote(String id) => _notes.containsKey(id);
  bool hasFolder(String id) => _folders.containsKey(id);

  void toggleNote(ItemCard card) => _toggle(_notes, card.id, card);

  void toggleFolder(FolderCard folder) => _toggle(_folders, folder.id, folder);

  void _toggle<T>(Map<String, T> chosen, String id, T value) {
    if (!active) {
      Haptics.longPress().ignore();
      // строка ввода уступает место действиям: клавиатура ей больше не нужна
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (chosen.remove(id) == null) chosen[id] = value;
    notifyListeners();
  }

  void addNotes(Iterable<ItemCard> cards) {
    for (final card in cards) {
      _notes[card.id] = card;
    }
    notifyListeners();
  }

  void clear() {
    if (!active) return;
    _notes.clear();
    _folders.clear();
    notifyListeners();
  }
}

/// Отметка выбора поверх карточки: белый круг с галочкой, пустой — у невыбранных.
class ChoiceMark extends StatelessWidget {
  const ChoiceMark({super.key, required this.selecting, required this.selected, required this.child});

  final bool selecting;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      // ширина от ленты как есть: иначе короткие заметки сжимаются до текста
      fit: StackFit.passthrough,
      // на самом углу: внутри карточки отметка закрывала бы конец первой строки
      clipBehavior: Clip.none,
      children: [
        AnimatedScale(scale: selected ? 0.95 : 1, duration: Motion.short, curve: Motion.emphasized, child: child),
        Positioned(
          top: -6,
          right: -6,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: selecting ? 1 : 0,
              duration: Motion.short,
              child: AnimatedContainer(
                duration: Motion.short,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: selected ? Tokens.accent : Tokens.background,
                  shape: BoxShape.circle,
                  border: selected ? null : Border.all(color: Tokens.onSurfaceVariant, width: 2),
                ),
                child: selected ? Icon(symbolIcon('check'), size: 18, color: Tokens.onAccent) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Значок папки на полке: пока идёт выбор — галочка или пустой круг того же размера, поэтому
/// ширина пилюли не меняется. [selected] null — выбора нет.
String folderMark(String icon, bool? selected) => switch (selected) {
  null => icon,
  true => 'check_circle',
  false => 'radio_button_unchecked',
};

enum _More { pin, notice, untag }

/// Действия над выбранным: плавающая панель на месте строки ввода. С выбранными папками
/// остаётся только удаление: тегов и закрепления у папок нет.
class SelectionBar extends ConsumerWidget {
  const SelectionBar({super.key, required this.notes, this.folders = const [], required this.onDone, this.onAll, this.counted = false, this.overDock = false, this.fromFolder});

  final List<ItemCard> notes;
  final List<FolderCard> folders;

  /// Действие принято или выбор снят.
  final VoidCallback onDone;

  /// «Выбрать все»; null — выбирать больше нечего.
  final VoidCallback? onAll;

  /// Счёт, крестик и «Выбрать все» строкой над действиями: у экрана нет своей шапки выбора.
  final bool counted;

  /// После действия внизу снова строка ввода: плашка встаёт над ней.
  final bool overDock;

  /// Папка, в которой идёт выбор: переложить в неё же не предлагается.
  final String? fromFolder;

  Future<void> _move(BuildContext context, WidgetRef ref) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final items = ref.read(itemsRepositoryProvider);
    final clock = ref.read(clockProvider);
    final all = ref.read(foldersProvider).value ?? const <FolderCard>[];
    // все выбранные из одной папки — её в списке нет
    final from = {for (final card in notes) card.folderId};
    final own = fromFolder ?? (from.length == 1 ? from.single : null);
    final picked = await showOptionsSheetWith<FolderCard>(
      context,
      (sheet) => FolderPickerSheet(
        title: l.folderPickTitle,
        folders: [for (final folder in all) if (folder.id != own) folder],
        allowNone: from.any((id) => id != null),
        noneLabel: l.folderNone,
        onNew: () => askNewFolder(sheet, ref),
      ),
    );
    if (picked == null) return;
    final to = picked == FolderPickerSheet.none ? null : picked.id;
    Haptics.move().ignore();
    onDone();
    for (final card in notes) {
      await items.moveToFolder(card.id, to, clock());
    }
    if (!messenger.mounted) return;
    showUndo(
      messenger,
      message: l.selMoved(notes.length, to == null ? l.folderNone : picked.name),
      label: l.undo,
      overDock: overDock,
      plain: true,
      onUndo: () async {
        for (final card in notes) {
          await items.moveToFolder(card.id, card.folderId, clock());
        }
      },
    );
  }

  Future<void> _tag(BuildContext context, WidgetRef ref, {required bool remove}) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final tags = ref.read(tagsRepositoryProvider);
    final all = ref.read(allTagsProvider).value ?? const <TagCard>[];
    // снимать есть смысл только те теги, что стоят хоть у одной выбранной заметки
    final present = {for (final card in notes) ...card.tags};
    final name = await showTagPicker(
      context,
      tags: remove ? [for (final tag in all) if (present.contains(tag.name)) tag] : all,
      filesRoot: ref.read(filesRootProvider),
      allowNew: !remove,
    );
    if (name == null) return;
    onDone();
    for (final card in notes) {
      remove ? await tags.unlink(card.id, name) : await tags.link(card.id, name);
    }
    if (messenger.mounted) showNote(messenger, remove ? l.selUntagged(name) : l.selTagged(name), overDock: overDock, plain: true);
  }

  Future<void> _pin(BuildContext context, WidgetRef ref, {required bool on}) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final items = ref.read(itemsRepositoryProvider);
    final now = ref.read(clockProvider)();
    Haptics.pin(on).ignore();
    onDone();
    final before = {for (final card in notes) card.id: await items.pinnedAt(card.id)};
    for (final id in before.keys) {
      await items.setPinned(id, on ? now : null);
    }
    if (!messenger.mounted) return;
    showUndo(
      messenger,
      message: on ? l.itemPinned : l.itemUnpinned,
      label: l.undo,
      overDock: overDock,
      plain: true,
      onUndo: () async {
        for (final MapEntry(key: id, value: at) in before.entries) {
          await items.setPinned(id, at);
        }
      },
    );
  }

  Future<void> _more(BuildContext context, WidgetRef ref) async {
    final l = L.of(context);
    // в уведомления закрепляют одну: пачка заняла бы всю шторку
    final single = notes.length == 1 ? notes.single : null;
    final noticed = single != null && await ref.read(itemsRepositoryProvider).isNoticed(single.id);
    if (!context.mounted) return;
    final pinned = notes.every((card) => card.pinned);
    final action = await showOptionsSheet<_More>(
      context,
      options: [
        SheetChoice(value: _More.pin, title: pinned ? l.itemUnpin : l.itemPin, icon: 'keep'),
        if (single != null) SheetChoice(value: _More.notice, title: noticed ? l.noticeUnpin : l.noticePin, icon: noticed ? 'notifications_off' : 'notifications_active'),
        if (notes.any((card) => card.tags.isNotEmpty)) SheetChoice(value: _More.untag, title: l.selUntag, icon: 'label_off'),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _More.pin:
        await _pin(context, ref, on: !pinned);
      case _More.notice:
        await toggleNoticed(context, ref, id: single!.id, noticed: noticed, overDock: overDock);
        onDone();
      case _More.untag:
        await _tag(context, ref, remove: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final providers = providersOf(context);
    final ids = [for (final card in notes) card.id];
    // папку за это время могли удалить или закрыть с другого устройства
    final present = {for (final folder in ref.read(foldersProvider).value ?? const <FolderCard>[]) folder.id};
    final folderIds = [for (final folder in folders) if (present.contains(folder.id)) folder.id];
    if (folderIds.isEmpty) {
      if (ids.isEmpty) return onDone();
      if (!await confirmDelete(context, ref, ids.length)) return;
      onDone();
      return deleteNotes(providers, messenger, ids, message: ids.length == 1 ? l.itemDeleted : l.selDeleted(ids.length), undo: l.undo, overDock: overDock);
    }
    final question = [
      l.selFoldersAsk(folderIds.length),
      if (ids.isNotEmpty) ref.read(trashOnNowProvider)() ? l.selNotesToTrash(ids.length) : l.trashPurgeAllAsk(ids.length),
    ].join(' ');
    if (!await askPurge(context, question, l.selDelete)) return;
    onDone();
    await deleteFolders(
      providers,
      messenger,
      folderIds,
      noteIds: ids,
      message: [l.selFoldersDeleted(folderIds.length), if (ids.isNotEmpty) l.selDeleted(ids.length)].join(' · '),
      undo: l.undo,
      overDock: overDock,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    // теги нужны листу сразу: неслушаемый поток Riverpod держит на паузе
    ref.watch(allTagsProvider);
    Widget action(String icon, String label, VoidCallback onTap, {bool danger = false}) {
      final color = danger ? Tokens.error : Tokens.onSurface;
      return Expanded(
        child: Pressable(
          onTap: onTap,
          radius: BorderRadius.circular(24),
          child: SizedBox(
            height: counted ? 56 : 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(symbolIcon(icon), size: 22, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall!.copyWith(fontSize: 12, color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: Tokens.containerHighest,
      borderRadius: BorderRadius.circular(counted ? 28 : 100),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (counted)
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(onPressed: onDone, tooltip: l.selClear, icon: Icon(symbolIcon('close'), size: 22, color: Tokens.onSurface)),
                    Expanded(
                      child: Text(l.selCount(notes.length + folders.length), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium!.copyWith(fontSize: 16)),
                    ),
                    if (onAll case final onAll?) TextButton(onPressed: onAll, child: Text(l.selAll)),
                  ],
                ),
              ),
            Row(
              children: [
                if (folders.isEmpty) ...[
                  action('drive_file_move', l.selMove, () => _move(context, ref)),
                  action('sell', l.selTag, () => _tag(context, ref, remove: false)),
                  action('more_horiz', l.itemMore, () => _more(context, ref)),
                ],
                action('delete', l.selDelete, () => _delete(context, ref), danger: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Панель выбора главной, телефон и монитор: выезжает, когда что-то выбрано, и тает, когда
/// выбор снят. «Выбрать все» берёт заметки ленты; закреплённые отмечают только касанием.
class HomeSelectionDock extends ConsumerWidget {
  const HomeSelectionDock({super.key, required this.selection});

  final HomeSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentItemsProvider).value ?? const <ItemCard>[];
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => IgnorePointer(
        ignoring: !selection.active,
        child: AnimatedSwitcher(
          duration: Motion.medium,
          switchInCurve: Motion.emphasizedDecelerate,
          switchOutCurve: Curves.easeOut,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(position: Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(animation), child: child),
          ),
          child: !selection.active
              ? const SizedBox.shrink()
              : SelectionBar(
                  key: const ValueKey('home-selection'),
                  notes: selection.notes,
                  folders: selection.folders,
                  counted: true,
                  overDock: true,
                  onDone: selection.clear,
                  onAll: recent.every((card) => selection.hasNote(card.id)) ? null : () => selection.addNotes(recent),
                ),
        ),
      ),
    );
  }
}
