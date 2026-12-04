import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'paths.dart' as p;

/// Файлы, брошенные на окно: пути во временной папке приложения и точка броска в точках окна.
@immutable
class DroppedFiles {
  const DroppedFiles(this.paths, this.at);

  final List<String> paths;
  final Offset at;
}

/// Перетаскивание файлов на iPad: из «Файлов», Фото и других приложений при Split View.
/// `desktop_drop` iOS не умеет, поэтому Swift ловит бросок сам (`UIDropInteraction`,
/// `ios/Runner/DropChannel.swift`), копирует файлы в [folder] (файл из iCloud сперва
/// докачивается) и шлёт сюда по каналу `stowa/drop`:
/// - `over {x, y}` — файл над окном, `left` — ушёл;
/// - `drop {paths, x, y}` — отпустили;
/// - `failed {count}` — файлы не прочитались.
///
/// Папка — внутри `tmp` приложения: сохранение такие файлы переносит, а не копирует
/// (`ownTemporaryFolders`). Что осталось от прошлых бросков (холст-файл копирует байты
/// себе), убирается при запуске.
class DropSource {
  DropSource({required this.folder, MethodChannel? channel}) : _channel = channel ?? const MethodChannel('stowa/drop');

  final Directory folder;
  final MethodChannel _channel;

  /// Где сейчас файл над окном; null — не над окном.
  final hovering = ValueNotifier<Offset?>(null);
  final _loose = StreamController<DroppedFiles>.broadcast();
  final _failed = StreamController<int>.broadcast();
  final _zones = <bool Function(DroppedFiles drop)>[];

  /// Зона броска (холст): берёт бросок, если отпустили над ней, и отвечает true.
  /// Позже открытая спрашивается первой — она поверх.
  void addZone(bool Function(DroppedFiles drop) take) => _zones.add(take);

  void removeZone(bool Function(DroppedFiles drop) take) => _zones.remove(take);

  /// Брошенное мимо зон: главная сохраняет его заметкой, как присланное через «Поделиться».
  Stream<DroppedFiles> get loose => _loose.stream;

  /// Сколько файлов не удалось прочитать при последнем броске.
  Stream<int> get failed => _failed.stream;

  void start() {
    _channel.setMethodCallHandler(_handle);
    _cleanOld().ignore();
    // сказать Swift, куда класть файлы; в тестах и вне iPhone канала нет
    _channel.invokeMethod<void>('start', folder.path).catchError((Object _) {});
  }

  Future<void> _handle(MethodCall call) async {
    final arguments = call.arguments;
    switch (call.method) {
      case 'over' when arguments is Map:
        hovering.value = _point(arguments);
      case 'left':
        hovering.value = null;
      case 'drop' when arguments is Map:
        hovering.value = null;
        final paths = [for (final path in arguments['paths'] as List? ?? const []) if (path is String) path];
        if (paths.isEmpty) return;
        final drop = DroppedFiles(paths, _point(arguments));
        if (!_zones.reversed.toList().any((take) => take(drop))) _loose.add(drop);
      case 'failed' when arguments is Map:
        hovering.value = null;
        _failed.add((arguments['count'] as num?)?.toInt() ?? 1);
    }
  }

  static Offset _point(Map<Object?, Object?> arguments) => Offset((arguments['x'] as num?)?.toDouble() ?? 0, (arguments['y'] as num?)?.toDouble() ?? 0);

  /// Папки прошлых бросков старше суток: их файлы уже лежат во вложениях или холсте.
  Future<void> _cleanOld() async {
    try {
      if (!await folder.exists()) return;
      final day = DateTime.now().subtract(const Duration(days: 1));
      await for (final entry in folder.list(followLinks: false)) {
        if (entry is Directory && (await entry.stat()).modified.isBefore(day)) await entry.delete(recursive: true);
      }
    } on FileSystemException {
      // нет папки или заняты файлы — уберётся при следующем запуске
    }
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    hovering.dispose();
    _loose.close();
    _failed.close();
  }
}

/// Папка бросков внутри своей временной `tmp` (см. `ownTemporaryFolders`).
Directory dropFolderIn(Directory scratch) => Directory(p.join(scratch.path, 'tmp', 'drop'));
