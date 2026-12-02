import 'dart:io';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../fs/paths.dart' as p;
import 'file_url.dart' show FileUrl;

export 'file_url.dart' show FileUrl;

// вид звука по расширению: без него Safari не берёт m4a из blob
const _audioTypes = {'.webm': 'audio/webm', '.m4a': 'audio/mp4', '.mp4': 'audio/mp4', '.mp3': 'audio/mpeg', '.ogg': 'audio/ogg', '.opus': 'audio/ogg', '.wav': 'audio/wav', '.aac': 'audio/aac', '.flac': 'audio/flac'};

/// Файл сайта ссылкой `blob:`; не прочёлся — null.
Future<FileUrl?> openFileUrl(String path) async {
  try {
    final bytes = await File(path).readAsBytes();
    final type = _audioTypes[p.extension(path).toLowerCase()] ?? '';
    final url = web.URL.createObjectURL(web.Blob(<JSAny>[bytes.toJS].toJS, web.BlobPropertyBag(type: type)));
    return FileUrl(url, () => web.URL.revokeObjectURL(url));
  } on Object {
    return null;
  }
}
