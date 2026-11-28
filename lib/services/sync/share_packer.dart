/// Пакет «По ссылке», версия 2: заметка или папка → JSON → ключ ссылки; файлы — отдельно.
/// Формат читает страница `stowa.work/s/<id>` (stowa-sync, `web/share/assets/viewer.js`).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../core/theme/folder_palette.dart';
import '../../data/db/database.dart';
import '../../domain/item_title.dart';
import '../../domain/models.dart';
import '../../domain/note_links.dart';
import '../vault/vault_layout.dart';
import 'share_crypto.dart';
import 'sync_crypto.dart';

const shareBundleVersion = 2;

/// Фото уменьшаются до этой стороны, миниатюра карточки — до своей.
const _photoSide = 1600;
const _thumbSide = 480;

/// Файл больше 8 МБ по ссылке не идёт; вся ссылка — не больше 30 МБ (у сервера 32 МБ с пакетом).
const _maxFile = 8 * 1024 * 1024;
const _maxTotal = 30 * 1024 * 1024;
const _maxBundle = 2 * 1024 * 1024;

/// Картинки, которые страница показывает картинкой; остальное — файлом для скачивания.
const _shownImages = {'image/jpeg', 'image/png', 'image/gif', 'image/webp', 'image/avif', 'image/svg+xml'};
const _resizedImages = {'image/jpeg', 'image/png', 'image/webp', 'image/heic', 'image/heif', 'image/bmp'};

/// Заметка с тем, что идёт вместе с ней.
class ShareNote {
  const ShareNote({required this.item, required this.files, required this.tags, this.folder});

  final Item item;
  final List<Attachment> files;
  final List<String> tags;
  final Folder? folder;

  /// Отпечаток всего, что видно по ссылке: сменился — пакет собирается заново.
  String get stamp => [
    item.title,
    item.updatedAt.toIso8601String(),
    item.coverPath ?? '',
    for (final file in files) '${file.id}:${file.path}:${file.size}',
    ...tags,
    if (folder != null) '${folder!.name}:${folder!.color}',
  ].join('|');
}

/// Папка: заметки первого уровня, вложенные папки по ссылке не идут.
class ShareFolder {
  const ShareFolder({required this.folder, required this.notes});

  final Folder folder;
  final List<ShareNote> notes;

  String get stamp => sha256Hex(utf8.encode([folder.name, folder.color ?? '', folder.view.name, for (final note in notes) note.stamp].join('\n')));
}

/// Собранный файл: хеш зашифрованного, его длина и вышла ли пережатая картинка.
typedef PackedBlob = ({String hash, int length, bool picture});

/// Что уже собрано: путь, вид, размер и время файла → собранное. Живёт вместе со службой,
/// чтобы обновление не сжимало заново фото, которые уже лежат на сервере.
typedef BlobMemo = Map<String, PackedBlob>;

/// Собранная ссылка: пакет, новые файлы для загрузки и все файлы, на которые пакет ссылается.
class ShareBundle {
  const ShareBundle({required this.bundle, required this.upload, required this.keep, required this.skipped});

  final Uint8List bundle;

  /// Файлы, которых нет на сервере: хеш → зашифрованные байты.
  final Map<String, Uint8List> upload;

  /// Все файлы пакета: остальные сервер сотрёт при обновлении.
  final List<String> keep;

  /// Сколько файлов не вошло: больше 8 МБ или вся ссылка переросла 30 МБ.
  final int skipped;
}

class BundleTooLarge implements Exception {
  const BundleTooLarge();
}

class SharePacker {
  SharePacker({required this.key, required this.root, required this.memo, this.present = const {}});

  final ShareKey key;

  /// Корень хранилища: пути вложений — от него или полные (открытое скрытое).
  final String root;
  final BlobMemo memo;

  /// Файлы, уже лежащие на сервере у этой ссылки.
  final Set<String> present;

  final _upload = <String, Uint8List>{};
  final _keep = <String>{};
  var _total = 0;
  var _skipped = 0;

  Future<ShareBundle> note(ShareNote note) async => _finish({'v': shareBundleVersion, 'type': 'note', 'note': await _note(note, thumbs: false)});

  Future<ShareBundle> folder(ShareFolder folder) async {
    final notes = [for (final note in folder.notes) await _note(note, thumbs: true)];
    return _finish({
      'v': shareBundleVersion,
      'type': 'folder',
      'folder': {
        'name': folder.folder.name,
        'color': _hex(folder.folder),
        'view': folder.folder.view == FolderView.list ? 'list' : 'board',
        'notes': notes,
      },
    });
  }

  Future<ShareBundle> _finish(Map<String, Object?> json) async {
    final bundle = await key.sealBytes(utf8.encode(jsonEncode(json)));
    if (bundle.length > _maxBundle) throw const BundleTooLarge();
    return ShareBundle(bundle: bundle, upload: Map.of(_upload), keep: _keep.toList(), skipped: _skipped);
  }

  /// [thumbs] — карточке папки нужна миниатюра: первое фото, кадр ролика или обложка ссылки.
  Future<Map<String, Object?>> _note(ShareNote note, {required bool thumbs}) async {
    final item = note.item;
    final files = <Map<String, Object?>>[];
    String? thumb;
    for (final file in [...note.files]..sort((a, b) => a.position.compareTo(b.position))) {
      final packed = await _file(file);
      if (packed == null) continue;
      files.add(packed);
      if (!thumbs || thumb != null) continue;
      if (_resizedImages.contains(file.mime)) {
        thumb = await _image(vaultAbsolute(root, file.path), file.mime, _thumbSide);
      } else if (file.thumbPath != null) {
        thumb = await _image(vaultAbsolute(root, file.thumbPath!), 'image/jpeg', _thumbSide);
      }
    }
    String? cover;
    if (item.coverPath != null) {
      cover = await _image(vaultAbsolute(root, item.coverPath!), 'image/jpeg', _photoSide);
      if (thumbs) thumb ??= cover;
    }
    // заголовок из первой строки над текстом не повторяется — как на странице заметки
    final body = repeatsTitle(item.body, item.title)
        ? ''
        : titleIsFirstLine(item.body, item.title)
        ? item.body.trimLeft().split('\n').skip(1).join('\n')
        : item.body;
    return {
      'id': item.id,
      'title': shownTitle(item.title),
      'body': body,
      'kind': item.kind.name,
      'url': ?item.url,
      'tags': note.tags,
      'created_at': item.createdAt.millisecondsSinceEpoch,
      'updated_at': item.updatedAt.millisecondsSinceEpoch,
      if (note.folder != null) 'folder': {'name': note.folder!.name, 'color': _hex(note.folder!)},
      'cover': ?cover,
      'thumb': ?thumb,
      'files': files,
    };
  }

  Future<Map<String, Object?>?> _file(Attachment file) async {
    final path = vaultAbsolute(root, file.path);
    final name = path.split(RegExp(r'[/\\]')).last;
    if (_resizedImages.contains(file.mime)) {
      final photo = await _picture(path, file.mime, _photoSide);
      if (photo == null) return null;
      // не пережалось (HEIC в браузере) — браузер его не покажет, пусть скачают файлом
      return photo.picture
          ? {'name': name, 'mime': file.mime == 'image/png' ? 'image/png' : 'image/jpeg', 'blob': photo.hash}
          : {'name': name, 'mime': 'application/octet-stream', 'size': file.size, 'blob': photo.hash};
    }
    final blob = await _blob(path, 'original', (bytes) => bytes.length > _maxFile ? null : (bytes, false));
    if (blob == null) return null;
    final mime = file.mime.startsWith('image/') && !_shownImages.contains(file.mime) ? 'application/octet-stream' : file.mime;
    return {'name': name, 'mime': mime, 'size': file.size, 'blob': blob.hash};
  }

  Future<String?> _image(String path, String mime, int side) async {
    final picture = await _picture(path, mime, side);
    return picture != null && (picture.picture || _shownImages.contains(mime)) ? picture.hash : null;
  }

  /// Фото уменьшается и пережимается; не вышло — уходит как было, `picture` тогда ложь.
  Future<PackedBlob?> _picture(String path, String mime, int side) => _blob(path, '$side', (original) async {
    if (!_resizedImages.contains(mime)) return original.length > _maxFile ? null : (original, false);
    try {
      final resized = await FlutterImageCompress.compressWithList(
        original,
        minWidth: side,
        minHeight: side,
        quality: 84,
        format: mime == 'image/png' ? CompressFormat.png : CompressFormat.jpeg,
      );
      if (resized.isNotEmpty) return (resized, true);
    } catch (_) {
      // плагин не умеет этот вид (HEIC в браузере) или его нет вовсе (тесты)
    }
    return original.length > _maxFile ? null : (original, false);
  });

  Future<PackedBlob?> _blob(String path, String variant, FutureOr<(List<int>, bool)?> Function(Uint8List bytes) make) async {
    final FileStat stat;
    try {
      stat = await File(path).stat();
    } catch (_) {
      return null;
    }
    if (stat.type == FileSystemEntityType.notFound) return null;
    final memoKey = '$path|$variant|${stat.size}|${stat.modified.millisecondsSinceEpoch}';
    final known = memo[memoKey];
    if (known != null && (present.contains(known.hash) || _upload.containsKey(known.hash))) {
      if (_keep.add(known.hash)) _total += known.length;
      return known;
    }
    // ролик на гигабайт в память не читаем: он всё равно больше 8 МБ
    final made = stat.size > 64 * 1024 * 1024 ? null : await make(await File(path).readAsBytes());
    if (made == null) {
      _skipped++;
      return null;
    }
    final box = await key.sealBlob(made.$1);
    final packed = (hash: sha256Hex(box), length: box.length, picture: made.$2);
    if (_keep.contains(packed.hash)) return packed;
    if (_total + box.length > _maxTotal) {
      _skipped++;
      return null;
    }
    memo[memoKey] = packed;
    _keep.add(packed.hash);
    _total += box.length;
    if (!present.contains(packed.hash)) _upload[packed.hash] = box;
    return packed;
  }
}

String _hex(Folder folder) {
  final color = FolderPalette.of(folder.color, folder.sortOrder);
  return '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
