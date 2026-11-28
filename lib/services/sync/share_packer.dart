/// Собирает зашифрованный пакет для «По ссылке»: заметка или папка → JSON → ShareKey → байты.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../data/db/database.dart';
import '../../domain/models.dart';
import 'share_crypto.dart';
import 'sync_crypto.dart';

/// Максимальная сторона фото при шаринге.
const _max_photo_side = 1200;

/// Максимальная сторона миниатюры.
const _thumb_side = 400;

/// Файлы больше 8 МБ не включаются.
const _max_file_size = 8 * 1024 * 1024;

/// Результат упаковки: зашифрованный пакет JSON и blob-ы.
class ShareBundle {
  const ShareBundle({required this.bundle, required this.blobs});

  /// Зашифрованный JSON пакета.
  final Uint8List bundle;

  /// hash → зашифрованные байты.
  final Map<String, Uint8List> blobs;
}

/// Упаковать одну заметку.
Future<ShareBundle> pack_note(
  ShareKey key,
  Item item, {
  required List<Attachment> attachments,
  required List<String> tags,
  required Directory files_root,
}) async {
  final blobs = <String, Uint8List>{};

  final packed_attachments = <Map<String, Object?>>[];
  String? thumb_blob;

  for (final att in attachments) {
    final path = '${files_root.path}/${att.path}';
    final file = File(path);
    if (!await file.exists()) continue;
    final stat = await file.stat();
    if (stat.size > _max_file_size) continue;

    final is_photo = att.mime.startsWith('image/') && att.mime != 'image/svg+xml';
    Uint8List data;

    if (is_photo) {
      data = await _compress_photo(path, _max_photo_side);
      // первая картинка — миниатюра
      if (thumb_blob == null) {
        final thumb = await _compress_photo(path, _thumb_side);
        final enc_thumb = await key.sealBytes(thumb);
        final th = sha256Hex(enc_thumb);
        blobs[th] = enc_thumb;
        thumb_blob = th;
      }
    } else {
      data = await file.readAsBytes();
    }

    final encrypted = await key.sealBytes(data);
    final hash = sha256Hex(encrypted);
    blobs[hash] = encrypted;

    packed_attachments.add({
      'name_enc': await key.seal(att.path.split('/').last),
      'blob': hash,
      'mime': att.mime,
      'size': data.length,
    });
  }

  final bundle_json = {
    'v': 1,
    'type': 'note',
    'items': [
      {
        'id': item.id,
        'title_enc': await key.seal(item.title),
        'body_enc': await key.seal(item.body),
        'kind': item.kind.name,
        'tags': tags,
        if (thumb_blob != null) 'thumb_blob': thumb_blob,
        'created_at': item.createdAt.millisecondsSinceEpoch,
        'attachments': packed_attachments,
      },
    ],
  };

  final encrypted_bundle = await key.sealBytes(utf8.encode(jsonEncode(bundle_json)));
  return ShareBundle(bundle: encrypted_bundle, blobs: blobs);
}

/// Упаковать папку (или доску).
Future<ShareBundle> pack_folder(
  ShareKey key,
  Folder folder, {
  required List<(Item, List<Attachment>, List<String>)> items_with_meta,
  required Directory files_root,
}) async {
  final blobs = <String, Uint8List>{};
  final packed_items = <Map<String, Object?>>[];

  for (final (item, attachments, tags) in items_with_meta) {
    String? thumb_blob;
    final packed_attachments = <Map<String, Object?>>[];

    for (final att in attachments) {
      final path = '${files_root.path}/${att.path}';
      final file = File(path);
      if (!await file.exists()) continue;
      final stat = await file.stat();
      if (stat.size > _max_file_size) continue;

      final is_photo = att.mime.startsWith('image/') && att.mime != 'image/svg+xml';
      Uint8List data;

      if (is_photo) {
        data = await _compress_photo(path, _max_photo_side);
        if (thumb_blob == null) {
          final thumb = await _compress_photo(path, _thumb_side);
          final enc_thumb = await key.sealBytes(thumb);
          final th = sha256Hex(enc_thumb);
          blobs[th] = enc_thumb;
          thumb_blob = th;
        }
      } else {
        data = await file.readAsBytes();
      }

      final encrypted = await key.sealBytes(data);
      final hash = sha256Hex(encrypted);
      blobs[hash] = encrypted;

      packed_attachments.add({
        'name_enc': await key.seal(att.path.split('/').last),
        'blob': hash,
        'mime': att.mime,
        'size': data.length,
      });
    }

    packed_items.add({
      'id': item.id,
      'title_enc': await key.seal(item.title),
      'body_enc': await key.seal(item.body),
      'kind': item.kind.name,
      'tags': tags,
      if (thumb_blob != null) 'thumb_blob': thumb_blob,
      'created_at': item.createdAt.millisecondsSinceEpoch,
      'attachments': packed_attachments,
    });
  }

  final view = switch (folder.view) {
    FolderView.board || FolderView.canvas => 'board',
    _ => 'list',
  };

  final bundle_json = {
    'v': 1,
    'type': 'folder',
    'name': await key.seal(folder.name),
    'view': view,
    if (folder.color != null) 'accent': _color_hex(folder.color!),
    'items': packed_items,
  };

  final encrypted_bundle = await key.sealBytes(utf8.encode(jsonEncode(bundle_json)));
  return ShareBundle(bundle: encrypted_bundle, blobs: blobs);
}

// по байтам, а не по пути: в браузере файл лежит в OPFS, compressWithFile там не работает
Future<Uint8List> _compress_photo(String path, int max_side) async {
  final original = await File(path).readAsBytes();
  try {
    final result = await FlutterImageCompress.compressWithList(
      original,
      minWidth: max_side,
      minHeight: max_side,
      quality: 85,
      format: CompressFormat.jpeg,
    );
    return result.isEmpty ? original : result;
  } catch (_) {
    return original;
  }
}

String _color_hex(String color) {
  if (color.startsWith('#')) return color;
  const palette = {
    'coral': '#FFA098',
    'tangerine': '#F7A974',
    'amber': '#FEC766',
    'lemon': '#E1D569',
    'lime': '#B5E285',
    'mint': '#76D5A4',
    'teal': '#51D5CE',
    'sky': '#5FCDF5',
    'blue': '#92BFFF',
    'violet': '#BCB1FF',
    'orchid': '#DFA5EC',
    'rose': '#F89EC1',
  };
  return palette[color] ?? '#92BFFF';
}
