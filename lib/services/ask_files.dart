import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

import '../core/fs/paths.dart' as p;
import '../core/platform.dart';
import '../domain/ask_contract.dart' show AskFile;
import '../domain/document_text.dart';
import '../domain/item_kind.dart' show showsAsImage;
import 'ai_image.dart';
import 'capture_service.dart' show PickedFile;
import 'facts/extractors.dart' show readDocument;
import 'file_keeper.dart' show imageSizeOfFile;

/// Текста всех приложенных файлов — не больше: таблице веса за несколько лет хватает, а запрос
/// влезает и в небольшую модель.
const askTextLimit = 40000;

/// Картинок в одном поручении и страниц одного скана.
const askImageLimit = 10;
const askPageLimit = 8;

/// Крупнее, чем для раскладки: на чеке и в таблице надо разобрать цифры.
const _side = 1600;

/// Фото для поручения: JPEG в base64. Не вышло — null.
Future<String?> askImage(String path) async {
  final size = await imageSizeOfFile(path).catchError((_) => null);
  return imageForAi(path, width: size?.width, height: size?.height, side: _side);
}

/// Страницы PDF без текста (скан) картинками: рисует PDFium, жмёт отдельный поток.
Future<List<String>> askPdfPages(String path, int limit) async {
  await pdfrxFlutterInitialize();
  final document = await PdfDocument.openFile(path);
  try {
    final pages = <String>[];
    for (final page in document.pages.take(limit)) {
      final scale = _side / max(page.width, page.height);
      final drawn = await page.render(fullWidth: page.width * scale, fullHeight: page.height * scale, backgroundColor: 0xffffffff);
      if (drawn == null) continue;
      // точки лежат в памяти PDFium: своя копия — до dispose
      final width = drawn.width, height = drawn.height, pixels = Uint8List.fromList(drawn.pixels);
      drawn.dispose();
      pages.add(await _jpeg(width, height, pixels));
    }
    return pages;
  } finally {
    await document.dispose();
  }
}

// из функции верхнего уровня: замыкание не тянет за собой документ
Future<String> _jpeg(int width, int height, Uint8List pixels) =>
    aside(() => base64Encode(img.encodeJpg(img.Image.fromBytes(width: width, height: height, bytes: pixels.buffer, numChannels: 4, order: img.ChannelOrder.bgra), quality: 80)));

/// Читает приложенное к поручению: документ — текстом, фото и скан — картинками, запись —
/// расшифровкой. Что прочитать нельзя, уходит одним именем: приложить его к заметке всё равно можно.
class AskFileReader {
  const AskFileReader({this.image = askImage, this.pages = askPdfPages, this.document = readDocument});

  final Future<String?> Function(String path) image;
  final Future<List<String>> Function(String path, int limit) pages;
  final Future<List<DocumentPart>> Function(String path, String name) document;

  Future<List<AskFile>> read(List<PickedFile> files, {Future<String?> Function(String path)? transcribe}) async {
    final texts = <String?>[];
    final images = <List<String>>[];
    final whole = <bool>[];
    var pictures = 0;
    for (final file in files) {
      final name = _nameOf(file);
      String? text;
      var shown = const <String>[];
      var full = true;
      // битый файл не срывает поручение: он просто остаётся непрочитанным
      try {
        final left = askImageLimit - pictures;
        if (showsAsImage(file.mime)) {
          if (left > 0) shown = [?await image(file.path)];
        } else if (file.mime.startsWith('audio/')) {
          text = await transcribe?.call(file.path);
        } else if (hasDocumentText(name)) {
          text = (await document(file.path, name)).map((part) => part.text).join('\n\n');
          if (text.trim().isEmpty && p.extension(name).toLowerCase() == '.pdf' && left > 0) {
            // на страницу больше предела: по ней видно, что показано не всё
            final limit = min(left, askPageLimit);
            final drawn = await pages(file.path, limit + 1);
            full = drawn.length <= limit;
            shown = drawn.take(limit).toList();
          }
        }
      } on Object {
        text = null;
      }
      pictures += shown.length;
      texts.add(text);
      images.add(shown);
      whole.add(full);
    }
    final cut = _share([for (final text in texts) text?.trim().length ?? 0]);
    return [
      for (final (index, file) in files.indexed)
        AskFile(
          name: _nameOf(file),
          text: switch (texts[index]?.trim()) {
            null || '' => null,
            final text => text.length > cut[index] ? text.substring(0, cut[index]) : text,
          },
          whole: whole[index] && (texts[index]?.trim().length ?? 0) <= cut[index],
          images: images[index],
          onlyCopy: file.onlyCopy,
        ),
    ];
  }

  static String _nameOf(PickedFile file) => file.name ?? p.basename(file.path);

  /// Делит предел между файлами: короткие влезают целиком, их остаток достаётся длинным.
  static List<int> _share(List<int> lengths) {
    final shares = List.filled(lengths.length, 0);
    final order = [for (var index = 0; index < lengths.length; index++) index]..sort((a, b) => lengths[a].compareTo(lengths[b]));
    var left = askTextLimit;
    for (final (done, index) in order.indexed) {
      shares[index] = min(lengths[index], left ~/ (order.length - done));
      left -= shares[index];
    }
    return shares;
  }
}
