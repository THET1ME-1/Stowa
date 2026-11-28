/// Экран «Ссылки»: список всех активных ссылок с просмотрами и действиями.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sync/share_api.dart';

Route<void> shareLinksRoute() => MaterialPageRoute(builder: (_) => const ShareLinksScreen());

class ShareLinksScreen extends ConsumerStatefulWidget {
  const ShareLinksScreen({super.key});

  @override
  ConsumerState<ShareLinksScreen> createState() => _ShareLinksScreenState();
}

class _ShareLinksScreenState extends ConsumerState<ShareLinksScreen> {
  List<_LinkRow>? _rows;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = ref.read(shareServiceProvider).value;
    if (service == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    final server_list = await service.list();
    final locals = await service.local_shares();

    final rows = <_LinkRow>[];
    for (final info in server_list) {
      final local = locals.where((l) => l.share_id == info.id).firstOrNull;
      String? url;
      if (local != null) {
        url = await service.url_of(info.id);
      }
      rows.add(_LinkRow(
        info: info,
        path: local?.path ?? '',
        url: url,
      ));
    }

    if (mounted) {
      setState(() {
        _rows = rows;
        _loading = false;
      });
    }
  }

  Future<void> _delete(String share_id) async {
    final service = ref.read(shareServiceProvider).value;
    if (service == null) return;
    await service.delete(share_id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.shareLinks)),
      body: _loading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _rows == null || _rows!.isEmpty
              ? Center(child: Text(l.shareLinksEmpty, style: text.bodyLarge?.copyWith(color: Tokens.muted)))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _rows!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _LinkCard(
                    row: _rows![i],
                    onCopy: () async {
                      if (_rows![i].url != null) {
                        await Clipboard.setData(ClipboardData(text: _rows![i].url!));
                        if (mounted) showNote(ScaffoldMessenger.of(context), l.shareLinkCopied);
                      }
                    },
                    onDelete: () => _delete(_rows![i].info.id),
                  ),
                ),
    );
  }
}

class _LinkRow {
  const _LinkRow({required this.info, required this.path, this.url});

  final ShareInfo info;
  final String path;
  final String? url;

  String get label {
    if (path.startsWith('item:')) return path.substring(5);
    if (path.startsWith('folder:')) return path.substring(7);
    return path;
  }

  String get type_label {
    if (path.startsWith('item:')) return 'Заметка';
    if (path.startsWith('folder:')) return 'Папка';
    return '';
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.row, required this.onCopy, required this.onDelete});

  final _LinkRow row;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Tokens.container,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(symbolIcon(row.path.startsWith('folder:') ? 'folder' : 'description'), size: 18, color: Tokens.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  row.type_label,
                  style: text.labelMedium?.copyWith(color: Tokens.onSurfaceVariant),
                ),
              ),
              Text(
                l.shareLinkViews(row.info.views),
                style: text.labelSmall?.copyWith(color: Tokens.muted),
              ),
            ],
          ),
          if (row.url != null) ...[
            const SizedBox(height: 8),
            Text(
              row.url!,
              style: text.bodySmall?.copyWith(color: Tokens.accent),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (row.url != null)
                TextButton.icon(
                  onPressed: onCopy,
                  icon: Icon(symbolIcon('content_copy'), size: 16),
                  label: Text(l.shareLinkCopyUrl),
                ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onDelete,
                icon: Icon(symbolIcon('link_off'), size: 16),
                label: Text(l.shareLinkRemove),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
