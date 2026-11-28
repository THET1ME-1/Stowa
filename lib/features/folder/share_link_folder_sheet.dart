/// Лист «По ссылке» для папки: создаёт или показывает существующую ссылку.
library;

import 'dart:io';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sync/share_crypto.dart';
import '../../services/sync/share_packer.dart';
import '../../services/sync/share_service.dart';
import '../../services/sync/sync_http.dart';

Future<void> showShareLinkFolderSheet(BuildContext context, WidgetRef ref, {required String folder_id}) async {
  final l = L.of(context);
  final messenger = ScaffoldMessenger.of(context);

  final service = ref.read(shareServiceProvider).value;
  if (service == null) {
    messenger.showSnackBar(SnackBar(content: Text(l.shareLinkNeedSync)));
    return;
  }

  return showStowaSheet<void>(
    context,
    builder: (sheet) => _ShareLinkFolderSheet(folder_id: folder_id, service: service),
  );
}

class _ShareLinkFolderSheet extends ConsumerStatefulWidget {
  const _ShareLinkFolderSheet({required this.folder_id, required this.service});

  final String folder_id;
  final ShareService service;

  @override
  ConsumerState<_ShareLinkFolderSheet> createState() => _ShareLinkFolderSheetState();
}

class _ShareLinkFolderSheetState extends ConsumerState<_ShareLinkFolderSheet> {
  String? _url;
  String? _share_id;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final path = 'folder:${widget.folder_id}';
    final locals = await widget.service.local_shares();
    final existing = locals.where((s) => s.path == path).firstOrNull;
    if (existing != null) {
      final url = await widget.service.url_of(existing.share_id);
      if (mounted) {
        setState(() {
          _url = url;
          _share_id = existing.share_id;
          _loading = false;
        });
      }
      return;
    }

    await _create();
  }

  Future<void> _create() async {
    final root = ref.read(vaultRootProvider);
    if (root == null) return;

    final db = ref.read(databaseProvider);
    final folder = await (db.select(db.folders)..where((f) => f.id.equals(widget.folder_id))).getSingleOrNull();
    if (folder == null) return;

    // собираем заметки папки
    final items_rows = await (db.select(db.items)..where((i) => i.folderId.equals(widget.folder_id) & i.deletedAt.isNull())).get();
    final items_with_meta = <(Item, List<Attachment>, List<String>)>[];

    for (final item in items_rows) {
      final attachments = await (db.select(db.attachments)..where((a) => a.itemId.equals(item.id))).get();
      final tag_rows = await (db.select(db.itemTags)..where((t) => t.itemId.equals(item.id))).get();
      items_with_meta.add((item, attachments, tag_rows.map((r) => r.tagId).toList()));
    }

    final key = ShareKey.generate();
    try {
      final bundle = await pack_folder(
        key,
        folder,
        items_with_meta: items_with_meta,
        files_root: Directory(root.path),
      );
      final url = await widget.service.create_from_key(bundle, key, path: 'folder:${widget.folder_id}');
      if (mounted) {
        setState(() {
          _url = url;
          _share_id = url.split('/s/').last.split('#').first;
          _loading = false;
        });
      }
    } on SyncHttpError catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.status == 402 ? L.of(context).shareLinkNeedSync : e.status == 409 ? L.of(context).shareLinkLimit : e.body;
        });
      }
    }
  }

  Future<void> _copy() async {
    if (_url == null) return;
    await Clipboard.setData(ClipboardData(text: _url!));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).shareLinkCopied)));
      Navigator.pop(context);
    }
  }

  Future<void> _remove() async {
    if (_share_id == null) return;
    await widget.service.delete(_share_id!);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).shareLinkRemoved)));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _loading ? l.shareLinkCreating : _error != null ? _error! : l.shareLinkReady,
            style: text.titleMedium,
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator.adaptive()))
          else if (_error != null)
            const SizedBox.shrink()
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Tokens.container,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                _url ?? '',
                style: text.bodyMedium?.copyWith(color: Tokens.accent),
                maxLines: 2,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _copy,
                    icon: Icon(symbolIcon('content_copy')),
                    label: Text(l.shareLinkCopyUrl),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.outlined(
                  onPressed: _remove,
                  icon: Icon(symbolIcon('link_off')),
                  tooltip: l.shareLinkRemove,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
