/// Ссылка на файл для проигрывателя: в браузере файлы лежат в его хранилище, и плеер
/// берёт их только по адресу `blob:`. Вне браузера плеер читает файл с диска сам.
class FileUrl {
  const FileUrl(this.url, this._release);

  final String url;
  final void Function() _release;

  /// Отпустить ссылку: пока она жива, браузер держит весь файл в памяти.
  void release() => _release();
}

/// Вне браузера ссылка не нужна.
Future<FileUrl?> openFileUrl(String path) async => null;
