import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'paths.dart' as p;

/// Брошенное на окно: файлы (пути во временной папке приложения), текст и ссылки (из Safari,
/// Заметок) и точка броска в точках окна.
@immutable
class DroppedFiles {
  const DroppedFiles(this.paths, this.at, {this.texts = const []});

  final List<String> paths;
  final Offset at;

  /// Брошенный текст и ссылки: это заметка, а не файл.
  final List<String> texts;
}

/// Бросок не прочитался: сколько файлов и где отпустили.
@immutable
class DropFailure {
  const DropFailure(this.count, this.at);

  final int count;
  final Offset at;
}

/// Перетаскивание файлов на iPad: из «Файлов», Фото и других приложений при Split View.
/// `desktop_drop` iOS не умеет, поэтому Swift ловит бросок сам (`UIDropInteraction`,
/// `ios/Runner/DropChannel.swift`), копирует файлы в [folder] (файл из iCloud сперва
/// докачивается) и шлёт сюда по каналу `stowa/drop`:
/// - `over {x, y}` — файл над окном, `left` — ушёл;
/// - `drop {paths, texts, x, y}` — отпустили: файлы и брошенный текст;
/// - `failed {count, x, y}` — файлы не прочитались.
///
/// Неудачу, как и бросок, берёт зона, над которой отпустили; не взяла — главная (ревью
/// 04.12.2026: неудача сперва гасила подсветку, и плашки не было нигде).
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
  final _failed = StreamController<DropFailure>.broadcast();
  final _zones = <bool Function(DroppedFiles drop)>[];
  final _failZones = <bool Function(DropFailure failure)>[];

  /// Зона броска (холст): берёт бросок, если отпустили над ней, и отвечает true.
  /// Позже открытая спрашивается первой — она поверх.
  void addZone(bool Function(DroppedFiles drop) take) => _zones.add(take);

  void removeZone(bool Function(DroppedFiles drop) take) => _zones.remove(take);

  /// Зона берёт неудачный бросок, если отпустили над ней (своя плашка), и отвечает true.
  void addFailZone(bool Function(DropFailure failure) take) => _failZones.add(take);

  void removeFailZone(bool Function(DropFailure failure) take) => _failZones.remove(take);

  /// Брошенное мимо зон: главная сохраняет его заметкой, как присланное через «Поделиться».
  Stream<DroppedFiles> get loose => _loose.stream;

  /// Неудача мимо зон: плашку показывает главная.
  Stream<DropFailure> get failed => _failed.stream;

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
        final at = _point(arguments);
        final paths = [for (final path in arguments['paths'] as List? ?? const []) if (path is String) path];
        final texts = [for (final text in arguments['texts'] as List? ?? const []) if (text is String && text.trim().isNotEmpty) text];
        // текст и ссылка — заметкой с главной, как присланное через «Поделиться»
        if (texts.isNotEmpty) _loose.add(DroppedFiles(const [], at, texts: texts));
        if (paths.isEmpty) return;
        final drop = DroppedFiles(paths, at);
        if (!_zones.reversed.toList().any((take) => take(drop))) _loose.add(drop);
      case 'failed' when arguments is Map:
        final failure = DropFailure((arguments['count'] as num?)?.toInt() ?? 1, _point(arguments));
        if (!_failZones.reversed.toList().any((take) => take(failure))) _failed.add(failure);
        hovering.value = null;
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
