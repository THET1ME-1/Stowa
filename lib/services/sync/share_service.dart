/// Сервис «По ссылке»: создать, обновить, удалить, получить список.
library;

import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../data/db/database.dart';
import 'share_api.dart';
import 'share_crypto.dart';
import 'share_packer.dart';
import 'sync_crypto.dart';
import 'sync_http.dart';

/// Локальная запись ссылки: id, путь, расшифрованный ключ.
class LocalShare {
  const LocalShare({required this.share_id, required this.path, required this.key, required this.created_at});

  final String share_id;
  final String path;
  final ShareKey key;
  final DateTime created_at;
}

class ShareService {
  ShareService({
    required AppDatabase db,
    required http.Client client,
    required String token,
    required VaultKey vault_key,
    String base = syncServer,
  }) : _db = db,
       _api = ShareApi(client, token, base: base),
       _vault_key = vault_key;

  final AppDatabase _db;
  final ShareApi _api;
  final VaultKey _vault_key;

  /// Создать ссылку из готового пакета с известным ключом.
  Future<String> create_from_key(ShareBundle bundle, ShareKey share_key, {required String path}) async {
    final share_id = await _api.create(bundle.bundle);

    for (final entry in bundle.blobs.entries) {
      await _api.put_blob(share_id, entry.key, entry.value);
    }

    // зашифровать ключ ссылки ключом хранилища
    final enc = await _vault_key.sealChunk(share_key.bytes);

    await _db.into(_db.shareLinks).insert(ShareLinksCompanion.insert(
      shareId: share_id,
      path: path,
      shareKeyEnc: Uint8List.fromList(enc),
      createdAt: DateTime.now(),
    ));

    return 'https://stowa.work/s/$share_id#${share_key.toBase64Url()}';
  }

  /// Обновить пакет ссылки (при правке заметки).
  Future<void> update(String share_id, ShareBundle bundle) async {
    await _api.update(share_id, bundle.bundle);
    for (final entry in bundle.blobs.entries) {
      await _api.put_blob(share_id, entry.key, entry.value);
    }
  }

  /// Удалить ссылку.
  Future<void> delete(String share_id) async {
    await _api.delete(share_id);
    await (_db.delete(_db.shareLinks)..where((t) => t.shareId.equals(share_id))).go();
  }

  /// Список ссылок с сервера.
  Future<List<ShareInfo>> list() => _api.list();

  /// Локальные ссылки: share_id → путь, расшифрованный ключ.
  Future<List<LocalShare>> local_shares() async {
    final rows = await _db.select(_db.shareLinks).get();
    final result = <LocalShare>[];
    for (final row in rows) {
      try {
        final key_bytes = await _vault_key.openChunk(row.shareKeyEnc);
        result.add(LocalShare(
          share_id: row.shareId,
          path: row.path,
          key: ShareKey(key_bytes),
          created_at: row.createdAt,
        ));
      } on SyncSealBroken {
        // ключ хранилища сменился — ссылка недоступна
      }
    }
    return result;
  }

  /// URL ссылки по id (если есть локально).
  Future<String?> url_of(String share_id) async {
    final row = await (_db.select(_db.shareLinks)..where((t) => t.shareId.equals(share_id))).getSingleOrNull();
    if (row == null) return null;
    try {
      final key_bytes = await _vault_key.openChunk(row.shareKeyEnc);
      return 'https://stowa.work/s/$share_id#${ShareKey(key_bytes).toBase64Url()}';
    } on SyncSealBroken {
      return null;
    }
  }
}
