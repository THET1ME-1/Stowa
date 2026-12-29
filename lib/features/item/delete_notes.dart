import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

export '../places/reminder_permissions.dart' show providersOf;

/// Можно ли удалять [count] заметок. С корзиной — сразу: оттуда их вернут. Корзина выключена —
/// сперва вопрос: стёртое не вернуть.
Future<bool> confirmDelete(BuildContext context, WidgetRef ref, int count) async {
  if (ref.read(trashOnNowProvider)()) return true;
  return askPurge(context, L.of(context).trashPurgeAllAsk(count), L.of(context).trashPurge);
}

/// Лист «Стереть насовсем?» с красной кнопкой.
Future<bool> askPurge(BuildContext context, String question, String action) async {
  final yes = await showStowaSheet<bool>(
    context,
    maxHeightFactor: null,
    builder: (sheet) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(question, style: Theme.of(sheet).textTheme.titleMedium),
            const SizedBox(height: 20),
            FilledButton(
              key: const ValueKey('purge-yes'),
              style: FilledButton.styleFrom(backgroundColor: Tokens.error, foregroundColor: Tokens.onError),
              onPressed: () => Navigator.pop(sheet, true),
              child: Text(action),
            ),
            TextButton(onPressed: () => Navigator.pop(sheet, false), child: Text(L.of(sheet).cancel)),
          ],
        ),
      ),
    ),
  );
  return yes ?? false;
}

/// Удалить заметки после [confirmDelete]: в корзину с «Отменить» или, когда она выключена,
/// насовсем. Экран заметки к концу удаления уже закрыт, поэтому здесь контейнер, а не `ref`.
Future<void> deleteNotes(ProviderContainer providers, ScaffoldMessengerState messenger, List<String> ids, {required String message, required String undo, bool overDock = false, Duration duration = const Duration(seconds: 5)}) async {
  final items = providers.read(itemsRepositoryProvider);
  final keep = providers.read(trashOnNowProvider)();
  (keep ? Haptics.delete() : Haptics.purge()).ignore();
  await discardNotes(providers, ids);
  if (!keep || !messenger.mounted) return;
  showUndo(
    messenger,
    message: message,
    label: undo,
    overDock: overDock,
    duration: duration,
    plain: true,
    onUndo: () async {
      for (final id in ids) {
        await items.restore(id);
      }
    },
  );
}

/// Удалить папки пачкой, с ними — выбранные заметки [noteIds]. Остальные заметки папок
/// поднимаются, как при удалении одной. Папки идут мимо корзины, поэтому плашка есть всегда.
Future<void> deleteFolders(ProviderContainer providers, ScaffoldMessengerState messenger, List<String> folderIds, {List<String> noteIds = const [], required String message, required String undo, bool overDock = false}) async {
  final folders = providers.read(foldersRepositoryProvider);
  final items = providers.read(itemsRepositoryProvider);
  final now = providers.read(clockProvider)();
  final keep = providers.read(trashOnNowProvider)();
  Haptics.delete().ignore();
  // заметки первыми: папка запоминает и удалённые, «Отменить» кладёт их обратно в неё
  await discardNotes(providers, noteIds);
  final folderRemovals = [for (final id in folderIds) (id, await folders.delete(id, now))];
  if (!messenger.mounted) return;
  showUndo(
    messenger,
    message: message,
    label: undo,
    overDock: overDock,
    onUndo: () async {
      for (final (id, removal) in folderRemovals.reversed) {
        await folders.restore(id, removal);
      }
      if (!keep) return;
      for (final id in noteIds) {
        await items.restore(id);
      }
    },
  );
}

/// Убрать заметки без вопроса и плашки («Отменить» у только что сохранённого): с выключенной
/// корзиной не остаются и в ней.
Future<void> discardNotes(ProviderContainer providers, List<String> ids) async {
  final items = providers.read(itemsRepositoryProvider);
  final now = providers.read(clockProvider)();
  final keep = providers.read(trashOnNowProvider)();
  final trash = keep ? null : providers.read(trashRepositoryProvider);
  // сперва все уходят из лент, потом стираются файлы: на пачке список не редеет по одной
  for (final id in ids) {
    await items.softDelete(id, now);
  }
  if (trash == null) return;
  for (final id in ids) {
    await trash.purge(id);
  }
}
