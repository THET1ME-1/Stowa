/// Все ссылки «По ссылке» со всех устройств аккаунта: что открыто, сколько раз открыли.
/// Касание открывает лист ссылки: адрес, QR-код, отправить, снять.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../domain/note_links.dart' show shownTitle;
import '../../l10n/app_localizations.dart';
import '../../services/sync/share_api.dart' show shareLimit;
import '../../services/sync/share_service.dart';
import '../settings/settings_blocks.dart';
import 'share_link_sheet.dart';

Route<void> shareLinksRoute() => settingsPageRoute(const ShareLinksScreen());

class ShareLinksScreen extends ConsumerStatefulWidget {
  const ShareLinksScreen({super.key});

  @override
  ConsumerState<ShareLinksScreen> createState() => _ShareLinksScreenState();
}

class _Row {
  const _Row(this.link, this.title);

  final ShareLink link;

  /// null — заметки или папки нет на этом устройстве.
  final String? title;
}

class _ShareLinksScreenState extends ConsumerState<ShareLinksScreen> {
  ShareAccess? _access;
  List<_Row>? _rows;
  var _failed = false;
  final _removed = <String>{};
  Timer? _reload;

  @override
  void initState() {
    super.initState();
    // Riverpod 3 ставит на паузу провайдер без слушателей: экран слушает доступ, пока открыт
    ref.listenManual(shareAccessProvider, (previous, next) {
      final access = next.value;
      if (access != null && _access == null) {
        _access = access;
        _load().ignore();
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _reload?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final service = _access?.service;
    if (service == null) return;
    setState(() => _failed = false);
    try {
      final links = await service.links();
      final rows = [for (final link in links) _Row(link, await _title(link.target))];
      if (mounted) setState(() => _rows = rows);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<String?> _title(ShareTarget target) async {
    final db = ref.read(databaseProvider);
    switch (target) {
      case NoteTarget(:final id):
        final full = await ref.read(itemsRepositoryProvider).get(id);
        return full == null ? null : shownTitle(full.item.title);
      case FolderTarget(:final id):
        return (await (db.select(db.folders)..where((f) => f.id.equals(id))).getSingleOrNull())?.name;
    }
  }

  Future<void> _open(_Row row) async {
    final l = L.of(context);
    final removed = await showShareLinkSheet(context, row.link.target, title: row.title ?? l.shareLinkAbsent);
    if (!removed || !mounted) return;
    // снятие уходит на сервер, когда плашка ушла без «Отменить»: после неё список сверяется заново
    setState(() => _removed.add(row.link.id));
    _reload?.cancel();
    _reload = Timer(const Duration(seconds: 7), () {
      if (!mounted) return;
      _removed.clear();
      _load().ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final rows = _rows?.where((row) => !_removed.contains(row.link.id)).toList();
    final tint = settingsTint('teal');
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator.adaptive(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.screen, 6, Space.screen, 40),
            children: [
              SettingsHeader(l.shareLinks),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(l.shareLinksHint, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
              ),
              const SizedBox(height: 18),
              if (_access?.denied != null)
                Text(_access!.denied == ShareDenied.otherVault ? l.shareLinkOtherVault : l.shareLinkSignIn, style: text.bodyLarge)
              else if (_failed)
                Row(
                  children: [
                    Icon(symbolIcon('cloud_off'), size: 16, color: Tokens.muted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.shareLinkOffline, style: text.bodySmall!.copyWith(color: Tokens.muted))),
                    TextButton(onPressed: _load, child: Text(l.shareLinkRetry)),
                  ],
                )
              else if (rows == null)
                const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: CircularProgressIndicator.adaptive()))
              else if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Text(l.shareLinksEmpty, textAlign: TextAlign.center, style: text.titleMedium!.copyWith(color: Tokens.onSurfaceVariant)),
                )
              else ...[
                SettingsGroup(
                  tint: tint,
                  children: [
                    for (final row in rows)
                      SettingsRow(
                        key: ValueKey('share-link-${row.link.id}'),
                        icon: row.link.target is FolderTarget ? 'folder' : 'description',
                        title: row.title ?? l.shareLinkAbsent,
                        value: '${l.shareLinkViews(row.link.info.views)} · ${l.shareLinkUntil(shareLinkDate(context, row.link.info.expiresAt))}',
                        onTap: () => _open(row),
                      ),
                  ],
                ),
                SettingsHint(l.shareLinksValue(rows.length, shareLimit)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
