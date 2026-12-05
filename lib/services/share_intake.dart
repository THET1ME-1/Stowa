import '../core/fs/paths.dart' as p;
import '../features/composer/picked_files.dart';

/// Что прислали через «Поделиться».
enum SharedKind { text, url, image, video, file }

class SharedPiece {
  const SharedPiece({required this.value, required this.kind, this.mime});

  /// Текст, адрес или путь к файлу.
  final String value;
  final SharedKind kind;
  final String? mime;
}

/// Присланное без закрытых файлов самой Stowa. Чужое приложение может «поделиться» адресом
/// `file://` её базы, настроек или ключей — Stowa перенесла бы файл к себе и в хранилище,
/// а хранилище лежит в общей памяти и уезжает в синхронизацию (ревью безопасности
/// 04.12.2026). Внутри [privateRoot] годятся только свои временные папки [allowed]: туда
/// кладут присланное система и окно «Поделиться». Путь сравнивается после разбора «..».
List<SharedPiece> withoutPrivateFiles(List<SharedPiece> pieces, {required String privateRoot, required List<String> allowed}) {
  String clean(String path) => p.normalize(path.startsWith('file://') ? Uri.parse(path).toFilePath() : path);
  bool within(String path, String folder) => path == folder || p.isWithin(folder, path);
  final root = clean(privateRoot);
  final open = [for (final folder in allowed) clean(folder)];
  return [
    for (final piece in pieces)
      if (piece.kind == SharedKind.text || piece.kind == SharedKind.url) piece
      else if (!within(clean(piece.value), root) || open.any((folder) => within(clean(piece.value), folder))) piece,
  ];
}

/// Присланное в один заход становится одной вещью: текст и ссылки — её текстом,
/// всё остальное — вложениями.
({String text, List<({String path, String mime})> files, bool isEmpty}) sharedToCapture(List<SharedPiece> pieces) {
  final lines = <String>[];
  final files = <({String path, String mime})>[];
  for (final piece in pieces) {
    switch (piece.kind) {
      case SharedKind.text || SharedKind.url:
        if (piece.value.trim().isNotEmpty) lines.add(piece.value.trim());
      case SharedKind.image || SharedKind.video || SharedKind.file:
        files.add((path: piece.value, mime: mimeFor(piece.value, hint: piece.mime)));
    }
  }
  final text = lines.join('\n');
  return (text: text, files: files, isEmpty: text.isEmpty && files.isEmpty);
}
