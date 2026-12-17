import 'dart:io';
import 'dart:typed_data';

import '../core/fs/paths.dart' as p;
import '../domain/backdrop.dart';
import 'backdrop_store.dart';
import 'vault/vault_layout.dart';

/// Свой фон у каждой заметки (хозяин 17.12.2026: «в каждой заметке свой фон, а не тот, что
/// на фоне приложения»). Лежит в хранилище, в `.stowa/backgrounds/<id>/`: `photo` — само фото
/// (формат читает декодер), `look` — затемнение и размытие строкой «55 30». Едет с
/// синхронизацией и переносится вместе со скрытой заметкой ([derivedPaths]); размытая копия —
/// своя у каждого устройства, в папке приложения ([BackdropStore.blurredCopy]).
class NoteBackdrops {
  NoteBackdrops({required this.vault, required this.cache});

  final Directory vault;
  final BackdropStore cache;

  Directory _folder(String id) => Directory(vaultAbsolute(vault.path, noteBackgroundDir(id)));

  File _photo(String id) => File(p.join(_folder(id).path, 'photo'));

  File _look(String id) => File(p.join(_folder(id).path, 'look'));

  /// Фон заметки: путь к фото, затемнение и размытие. Своего фона нет — null.
  Future<Backdrop?> read(String id) async {
    final photo = _photo(id);
    if (!await photo.exists()) return null;
    var dim = Backdrop.defaultDim;
    var blur = 0;
    final look = _look(id);
    if (await look.exists()) {
      final parts = (await look.readAsString()).trim().split(RegExp(r'\s+'));
      dim = int.tryParse(parts.first) ?? dim;
      if (parts.length > 1) blur = int.tryParse(parts[1]) ?? blur;
    }
    return Backdrop(photo: photo.path, dim: dim, blur: blur);
  }

  /// Новое фото; затемнение и размытие остаются прежними.
  Future<void> setPhoto(String id, Uint8List bytes) async {
    final photo = _photo(id);
    await photo.parent.create(recursive: true);
    final part = File('${photo.path}.tmp');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(photo.path);
  }

  Future<void> setLook(String id, {required int dim, required int blur}) async {
    final look = _look(id);
    await look.parent.create(recursive: true);
    await look.writeAsString('${dim.clamp(Backdrop.minDim, Backdrop.maxDim)} ${blur.clamp(0, 100)}', flush: true);
  }

  /// Файл, который рисуется под заметкой: само фото или его размытая копия.
  Future<File> shown(String id, Backdrop backdrop) async {
    final photo = File(backdrop.photo!);
    final strength = backdrop.blur.clamp(0, 100);
    if (strength == 0) {
      await cache.dropCopies(_key(id));
      return photo;
    }
    return cache.blurredCopy(photo, strength, key: _key(id));
  }

  Future<void> clear(String id) async {
    final folder = _folder(id);
    if (await folder.exists()) await folder.delete(recursive: true);
    await cache.dropCopies(_key(id));
  }

  static String _key(String id) => 'note-$id';
}
