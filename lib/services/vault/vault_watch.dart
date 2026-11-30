import 'dart:async';
import 'dart:io';

import '../../core/fs/paths.dart' as p;

import '../../data/db/database.dart';
import 'vault_layout.dart';

/// Пока приложение открыто, следит за папкой хранилища: заметку поправили в Obsidian
/// или её привёз Syncthing — сверка без перезапуска. Слежка без рекурсии (на Android
/// рекурсивной нет): корень и каждая папка на любой глубине отдельно, кроме каталогов
/// вложений (рядом лежит одноимённая заметка) — их тысячи, а заметок в них нет.
class VaultWatch {
  VaultWatch(
    this._db, {
    required Directory? root,
    required Future<void> Function() onChange,
    Duration settle = const Duration(milliseconds: 500),
    this.poll = const Duration(seconds: 20),
  }) : _root = root, // ignore: prefer_initializing_formals
       _onChange = onChange, // ignore: prefer_initializing_formals
       _settle = settle; // ignore: prefer_initializing_formals

  final AppDatabase _db;
  final Directory? _root;
  final Future<void> Function() _onChange;

  /// Сколько ждать тишины после событий: редактор пишет файл в несколько приёмов.
  final Duration _settle;

  /// Как часто обходить папку, если система следить не дала (на Linux кончились
  /// экземпляры inotify — их 128 на пользователя на все программы разом).
  final Duration poll;

  final _subscriptions = <String, StreamSubscription<FileSystemEvent>>{};
  final _touched = <String>{};
  Timer? _timer;
  Timer? _poll;
  String? _lastPrint;

  /// Слежка не удалась, и правки снаружи ловит обход папки раз в [poll].
  bool get polling => _poll != null;

  void start() {
    final root = _root;
    if (root == null || !root.existsSync() || _subscriptions.isNotEmpty) return;
    // на iPhone слежки за папками нет: остаётся сверка при открытии и возврате
    if (!FileSystemEntity.isWatchSupported) return;
    _watchTree(root);
  }

  /// Какие каталоги под слежкой — для тестов.
  Iterable<String> get watched => _subscriptions.keys;

  void _watchTree(Directory folder) {
    _watch(folder);
    for (final entity in folder.listSync(followLinks: false)) {
      if (entity is Directory && _isFolder(entity)) _watchTree(entity);
    }
  }

  static bool _isFolder(Directory dir) => !p.basename(dir.path).startsWith('.') && !File('${dir.path}.md').existsSync();

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    _poll?.cancel();
    _poll = null;
    _lastPrint = null;
    _touched.clear();
    for (final subscription in _subscriptions.values) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _watch(Directory folder) {
    if (_subscriptions.containsKey(folder.path) || _poll != null) return;
    // система может отказать в слежке (inotify на исходе): dart:io бросает это из onListen
    // мимо подписки, прямо в зону, — без своей зоны ошибка уходила бы падением приложения
    runZonedGuarded(() {
      _subscriptions[folder.path] = folder.watch().listen(_heard, onError: (_) => _fallBack());
    }, (error, stack) => _fallBack());
  }

  /// Следить не вышло: слежка снимается, папку обходит таймер. Обход сравнивает отпечаток
  /// заметок (путь, время, размер) и зовёт сверку, только когда он поменялся.
  void _fallBack() {
    if (_poll != null || _root == null) return;
    for (final subscription in _subscriptions.values) {
      subscription.cancel().ignore();
    }
    _subscriptions.clear();
    _poll = Timer.periodic(poll, (_) => _pollOnce().ignore());
    _pollOnce().ignore();
  }

  Future<void> _pollOnce() async {
    final print = await _fingerprint();
    final before = _lastPrint;
    _lastPrint = print;
    if (before != null && before != print) await _onChange();
  }

  Future<String> _fingerprint() async {
    final root = _root!;
    final parts = <String>[];
    await for (final entity in root.list(recursive: true, followLinks: false).handleError((Object _) {})) {
      if (entity is! File || !entity.path.endsWith('.md')) continue;
      final relative = p.relative(entity.path, from: root.path).split(p.separator).join('/');
      if (isServicePath(relative) || relative.split('/').any((part) => part.startsWith('.'))) continue;
      try {
        final stat = await entity.stat();
        parts.add('$relative|${stat.modified.millisecondsSinceEpoch}|${stat.size}');
      } on FileSystemException {
        // файл убрали посреди обхода — следующий обход увидит
      }
    }
    parts.sort();
    return parts.join('\n');
  }

  void _heard(FileSystemEvent event) {
    final relative = p.relative(event.path, from: _root!.path).split(p.separator).join('/');
    if (isServicePath(relative)) return;
    // новая папка на любой глубине — тоже под слежку, с тем, что в неё уже положили
    if (event.isDirectory) {
      final dir = Directory(event.path);
      if (event.type == FileSystemEvent.create && dir.existsSync() && _isFolder(dir)) _watchTree(dir);
      return;
    }
    if (!relative.endsWith('.md')) return;
    _touched.add(relative);
    _timer?.cancel();
    _timer = Timer(_settle, _check);
  }

  // своя запись совпадает с картой файлов по времени и размеру — сверка не нужна
  Future<void> _check() async {
    final touched = [..._touched];
    _touched.clear();
    for (final relative in touched) {
      final known = await (_db.select(_db.vaultFiles)..where((t) => t.path.equals(relative))).getSingleOrNull();
      final file = File(p.joinAll([_root!.path, ...relative.split('/')]));
      final exists = await file.exists();
      if (known == null && !exists) continue;
      if (known != null && exists) {
        final stat = await file.stat();
        if (stat.modified.millisecondsSinceEpoch == known.modified && stat.size == known.size) continue;
      }
      await _onChange();
      return;
    }
  }
}
