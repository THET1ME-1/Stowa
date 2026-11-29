/// «По ссылке»: создать, найти, снять ссылку и держать её свежей после правок.
/// Сервер хранит путь и ключ ссылки под ключом хранилища (meta), поэтому ссылку видит
/// и обновляет любое устройство аккаунта, а сам сервер не знает ни заметки, ни ключа.
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../data/db/database.dart';
import '../../data/repositories/items_repository.dart';
import '../../domain/models.dart';
import '../privacy/hidden_rows.dart';
import '../vault/vault_reader.dart' show conflictTag;
import 'share_api.dart';
import 'share_crypto.dart';
import 'share_packer.dart';
import 'sync_crypto.dart';
import 'sync_http.dart';

/// Что уходит по ссылке: заметка или папка, по id — он один на всех устройствах.
sealed class ShareTarget {
  const ShareTarget(this.id);

  final String id;
  String get path;

  static ShareTarget? parse(String path) => switch (path.split(':')) {
    ['item', final id] when id.isNotEmpty => NoteTarget(id),
    ['folder', final id] when id.isNotEmpty => FolderTarget(id),
    _ => null,
  };

  @override
  bool operator ==(Object other) => other is ShareTarget && other.path == path;

  @override
  int get hashCode => path.hashCode;
}

class NoteTarget extends ShareTarget {
  const NoteTarget(super.id);

  @override
  String get path => 'item:$id';
}

class FolderTarget extends ShareTarget {
  const FolderTarget(super.id);

  @override
  String get path => 'folder:$id';
}

/// Почему этим нельзя поделиться. [absent] — на этом устройстве такой нет (ещё не пришла
/// синхронизацией или лежит в закрытой скрытой папке): ссылку из-за этого не снимаем.
enum ShareBlock { absent, gone, hidden, document }

class ShareBlocked implements Exception {
  const ShareBlocked(this.reason);

  final ShareBlock reason;
}

/// Живая ссылка: то, что знает сервер, и то, что открыл ключ хранилища.
class ShareLink {
  const ShareLink({required this.info, required this.target, required this.key, required this.stamp});

  final ShareInfo info;
  final ShareTarget target;
  final ShareKey key;
  final String stamp;

  String get id => info.id;
  String get url => shareUrl(id, key);
}

String shareUrl(String id, ShareKey key) => 'https://stowa.work/s/$id#${key.toBase64Url()}';

/// Создали ссылку: сколько файлов не вошло (больше 8 МБ или вся ссылка переросла 30 МБ).
class ShareCreated {
  const ShareCreated(this.link, this.skipped);

  final ShareLink link;
  final int skipped;
}

/// Почему «По ссылке» сейчас недоступно.
enum ShareDenied { signedOut, otherVault }

/// Служба ссылок или причина, почему её нет; [canCreate] — подписка действует.
class ShareAccess {
  const ShareAccess(ShareService this.service, {required this.canCreate}) : denied = null;
  const ShareAccess.denied(ShareDenied this.denied) : service = null, canCreate = false;

  final ShareService? service;
  final ShareDenied? denied;
  final bool canCreate;
}

class ShareService {
  ShareService({
    required this._db,
    required this._items,
    required http.Client client,
    required String token,
    required this._vaultKey,
    required this._root,
    String base = syncServer,
  }) : _api = ShareApi(client, token, base: base);

  final AppDatabase _db;
  final ItemsRepository _items;
  final ShareApi _api;
  final VaultKey _vaultKey;
  final String Function() _root;
  final BlobMemo _memo = {};

  /// Свои ссылки; meta, которую ключ хранилища не открыл (чужой ключ, порча), пропускаются.
  Future<List<ShareLink>> links() async {
    final links = <ShareLink>[];
    for (final info in await _api.list()) {
      final link = await _open(info);
      if (link != null) links.add(link);
    }
    return links;
  }

  Future<ShareLink?> find(ShareTarget target) async {
    for (final link in await links()) {
      if (link.target == target) return link;
    }
    return null;
  }

  /// Новая ссылка на [days] дней. Сорвалось посреди загрузки файлов — недоделанная снимается.
  Future<ShareCreated> create(ShareTarget target, {required int days}) async {
    final key = ShareKey.generate();
    final content = await _content(target);
    final packed = await _pack(content, key, const {});
    final (id, expiresAt) = await _api.create(packed.bundle, await _meta(target, key, _stamp(content)), days);
    try {
      await _upload(id, packed.upload);
    } catch (_) {
      await _api.delete(id).catchError((_) {});
      rethrow;
    }
    final info = ShareInfo(id: id, createdAt: DateTime.now(), updatedAt: DateTime.now(), expiresAt: expiresAt, views: 0, size: 0, meta: Uint8List(0), blobs: packed.keep.toSet());
    return ShareCreated(ShareLink(info: info, target: target, key: key, stamp: _stamp(content)), packed.skipped);
  }

  /// Продлить на [days] дней от сегодня; та же ссылка с новым сроком.
  Future<ShareLink> extend(ShareLink link, int days) async =>
      ShareLink(info: link.info.withExpiry(await _api.term(link.id, days)), target: link.target, key: link.key, stamp: link.stamp);

  Future<void> remove(String id) => _api.delete(id);

  /// Пересобрать ссылки, у которых поменялось видимое; заметку удалили или спрятали — ссылка снимается.
  /// Зовётся после прохода синхронизации; два прохода разом не идут.
  Future<void> refresh() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  Future<void>? _refreshing;

  Future<void> _refresh() async {
    for (final link in await links()) {
      final Object content;
      try {
        content = await _content(link.target);
      } on ShareBlocked catch (blocked) {
        if (blocked.reason != ShareBlock.absent) await _api.delete(link.id);
        continue;
      }
      final stamp = _stamp(content);
      if (stamp == link.stamp) continue;
      await _update(link, content, stamp);
    }
  }

  Future<void> _update(ShareLink link, Object content, String stamp) async {
    final meta = await _meta(link.target, link.key, stamp);
    var present = link.info.blobs;
    for (var attempt = 0; attempt < 2; attempt++) {
      final packed = await _pack(content, link.key, present);
      await _upload(link.id, packed.upload);
      final missing = await _api.update(link.id, packed.bundle, meta, packed.keep);
      if (missing.isEmpty) return;
      // сервер потерял часть файлов (их стёрло другое устройство) — собрать их заново
      present = present.difference(missing.toSet());
    }
  }

  Future<void> _upload(String id, Map<String, Uint8List> blobs) async {
    for (final entry in blobs.entries) {
      await _api.putBlob(id, entry.key, entry.value);
    }
  }

  Future<ShareBundle> _pack(Object content, ShareKey key, Set<String> present) {
    final packer = SharePacker(key: key, root: _root(), memo: _memo, present: present);
    return switch (content) {
      ShareNote note => packer.note(note),
      ShareFolder folder => packer.folder(folder),
      _ => throw StateError('ссылка на $content'),
    };
  }

  String _stamp(Object content) => switch (content) {
    ShareNote note => sha256Hex(utf8.encode(note.stamp)),
    ShareFolder folder => folder.stamp,
    _ => '',
  };

  Future<Uint8List> _meta(ShareTarget target, ShareKey key, String stamp) async => Uint8List.fromList(
    await _vaultKey.sealChunk(utf8.encode(jsonEncode({'path': target.path, 'key': key.toBase64Url(), 'stamp': stamp}))),
  );

  Future<ShareLink?> _open(ShareInfo info) async {
    try {
      final json = jsonDecode(utf8.decode(await _vaultKey.openChunk(info.meta))) as Map;
      final target = ShareTarget.parse(json['path'] as String);
      if (target == null) return null;
      return ShareLink(info: info, target: target, key: ShareKey.fromBase64Url(json['key'] as String), stamp: json['stamp'] as String? ?? '');
    } catch (_) {
      return null;
    }
  }

  /// Заметка или папка из базы. Скрытое и всё внутри скрытой папки по ссылке не идёт.
  Future<Object> _content(ShareTarget target) async {
    final hidden = await hiddenFolderIds(_db);
    switch (target) {
      case NoteTarget(:final id):
        final note = await _note(id, hidden);
        if (note == null) throw const ShareBlocked(ShareBlock.absent);
        if (note.item.deletedAt != null) throw const ShareBlocked(ShareBlock.gone);
        if (isDocumentKind(note.item.kind)) throw const ShareBlocked(ShareBlock.document);
        return note;
      case FolderTarget(:final id):
        final folder = await (_db.select(_db.folders)..where((f) => f.id.equals(id))).getSingleOrNull();
        if (folder == null) throw const ShareBlocked(ShareBlock.absent);
        if (folder.deletedAt != null) throw const ShareBlocked(ShareBlock.gone);
        if (folder.hidden || hidden.contains(id)) throw const ShareBlocked(ShareBlock.hidden);
        final rows =
            await (_db.select(_db.items)
                  ..where((i) => i.folderId.equals(id) & i.deletedAt.isNull())
                  ..orderBy([(i) => OrderingTerm.desc(i.pinnedAt), (i) => OrderingTerm.desc(i.createdAt), (i) => OrderingTerm.asc(i.id)]))
                .get();
        final notes = <ShareNote>[];
        for (final row in rows) {
          if (isDocumentKind(row.kind)) continue;
          final note = await _note(row.id, hidden, folder: folder);
          if (note != null && note.item.deletedAt == null) notes.add(note);
        }
        return ShareFolder(folder: folder, notes: notes);
    }
  }

  Future<ShareNote?> _note(String id, Set<String> hidden, {Folder? folder}) async {
    final full = await _items.get(id);
    if (full == null) return null;
    final folderId = full.item.folderId;
    if (folderId != null && hidden.contains(folderId)) throw const ShareBlocked(ShareBlock.hidden);
    final ownFolder = folder ?? (folderId == null ? null : await (_db.select(_db.folders)..where((f) => f.id.equals(folderId))).getSingleOrNull());
    return ShareNote(
      item: full.item,
      files: full.attachments,
      tags: [for (final tag in full.tags.keys) if (tag != conflictTag) tag],
      folder: ownFolder,
    );
  }
}
