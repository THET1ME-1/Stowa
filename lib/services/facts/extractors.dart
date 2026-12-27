import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../core/fs/paths.dart' as p;

import '../../core/platform.dart';
import '../../domain/contacts.dart';
import '../../domain/document_text.dart';
import '../../domain/image_colors.dart';
import '../../domain/image_fingerprint.dart';
import '../../domain/item_kind.dart';
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../../domain/note_blocks.dart' show embedLine;
import '../../domain/photo_facts.dart';
import '../../domain/qr.dart';
import '../../domain/text_places.dart';
import '../../domain/video_text.dart' show hashtagsIn;
import 'extractor.dart';

/// Местные извлекатели: работают без сети. Сетевые добавляет тот, кто знает, чем ходить в сеть.
List<Extractor> defaultExtractors() => [TextExtractor(), FileTextExtractor(), PhotoExtractor(), FingerprintExtractor(), ColorsExtractor(), QrExtractor(), LinkExtractor()];

/// Отметка разбора по вложениям — одна на всех устройствах: размеры файлов по порядку. Номер
/// вложения у каждого устройства свой (прочитав заметку, оно выдаёт новый), и по номерам
/// второе устройство считало пришедшие факты устаревшими, разбирало заново и слало свои —
/// факты ездили туда-обратно без конца (журнал сервера 06.12.2026)
const attachmentsStamp =
    "coalesce((SELECT group_concat(size) FROM (SELECT attachments.size AS size FROM attachments WHERE attachments.item_id = items.id ORDER BY attachments.size)), '')";

/// Отметка разбора по правке — одна на всех устройствах: время правки до секунды (у телефона в
/// базе микросекунды, а файл заметки везёт миллисекунды; пояс в записи времени тоже бывает
/// разный), длина заголовка и текста — правку в ту же секунду тоже видно
const editStamp =
    "coalesce(strftime('%s', replace(items.updated_at, ' ', '')), items.updated_at) || '|' || length(items.title) || '|' || length(items.body)";

const _attachmentsStamp = attachmentsStamp;

/// Деньги, телефоны, почта и ссылки из заголовка, текста и расшифровки голосового.
class TextExtractor extends Extractor {
  @override
  String get name => 'text';
  // 2: адрес, трек-номер, промокод, пароль, карта лояльности
  // 3: цены не из кода (в конспектах «$1» и «${…}» давали «Всего $362 719 378»)
  // 4: телефон не из имени файла и не из отметки времени, строки `![[файл]]` не читаются вовсе
  @override
  int get version => 4;
  @override
  String get stampSql => "$editStamp || '|' || coalesce(length(items.transcript), 0)";

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final item = input.item;
    // заголовок обычно повторяет первую строку текста: берём его, только если он свой
    // строка вставки — имя файла, а не слова человека
    final body = item.body.split('\n').where((line) => !embedLine.hasMatch(line)).join('\n');
    final text = [if (!item.body.startsWith(item.title)) item.title, body, ?item.transcript].join('\n');
    final facts = <FactDraft>[];
    // в коде конспектов «$1» и «${…}» — не цены: суммы ищутся в тексте без кода
    for (final money in findMoney(withoutCode(text))) {
      facts.add(FactDraft(FactKind.price, text.substring(money.start, money.end).trim(), detail: money.currency, number: money.amount));
    }
    final places = findTextPlaces(text);
    for (final place in places) {
      facts.add(switch (place.kind) {
        TextPlaceKind.address => FactDraft(FactKind.address, place.value, detail: 'text'),
        TextPlaceKind.tracking => FactDraft(FactKind.tracking, place.value),
        TextPlaceKind.promoCode => FactDraft(FactKind.promoCode, place.value),
        TextPlaceKind.password => FactDraft(FactKind.password, place.value, detail: place.label),
        TextPlaceKind.loyaltyCard => FactDraft(FactKind.loyaltyCard, place.value),
      });
    }
    final seen = <String>{};
    for (final phone in findPhones(text)) {
      // номер карты и трек — цифры подряд, телефоном они не становятся
      if (places.any((place) => phone.start < place.end && place.start < phone.end)) continue;
      if (seen.add(phone.dial)) facts.add(FactDraft(FactKind.phone, phone.text.trim(), detail: phone.dial));
    }
    for (final email in findEmails(text)) {
      if (seen.add(email.address.toLowerCase())) facts.add(FactDraft(FactKind.email, email.address));
    }
    final own = item.url?.toLowerCase();
    for (final link in findLinks(text)) {
      final url = link.url.toLowerCase();
      // адрес самой ссылки и так у вещи, в фактах он лишний
      if (url == own || !seen.add(url)) continue;
      facts.add(FactDraft(FactKind.link, link.url));
    }
    return facts;
  }
}

/// Больше документ не разбираем: телефону хватит и поиска по имени.
const _documentBytesLimit = 50 * 1024 * 1024;

/// Текст документов по листам, слайдам и главам. Разбор — в отдельном потоке.
class FileTextExtractor extends Extractor {
  @override
  String get name => 'file_text';
  @override
  int get version => 1;
  @override
  String get stampSql => _attachmentsStamp;
  @override
  String get appliesSql => 'EXISTS (SELECT 1 FROM attachments WHERE attachments.item_id = items.id)';

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final facts = <FactDraft>[];
    for (final attachment in input.files) {
      final name = input.nameOf(attachment);
      if (!hasDocumentText(name) || attachment.size > _documentBytesLimit) continue;
      final file = input.fileOf(attachment);
      if (!await file.exists()) continue;
      for (final part in await readDocument(file.path, name)) {
        facts.add(FactDraft(FactKind.fileText, part.text, detail: part.place));
      }
    }
    return facts;
  }
}

/// Документ читается в своём потоке: большой DOCX не подвешивает экран.
/// Функция верхнего уровня: замыкание метода потянуло бы в поток весь объект.
Future<List<DocumentPart>> readDocument(String path, String name) async {
  // в браузере крупный файл разом не читается: его байты лежат в хранилище браузера, а не в памяти
  if (isWeb) return documentText(await File(path).readAsBytes(), name: name);
  return aside(() => documentText(File(path).readAsBytesSync(), name: name));
}

/// Дата съёмки, камера, место съёмки из EXIF; скриншот это или фото.
class PhotoExtractor extends Extractor {
  @override
  String get name => 'photo';
  @override
  int get version => 1;
  @override
  String get stampSql => _attachmentsStamp;
  @override
  String get appliesSql => "EXISTS (SELECT 1 FROM attachments WHERE attachments.item_id = items.id AND attachments.mime IN ($shownImageMimes))";

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final facts = <FactDraft>[];
    for (final attachment in input.files.where((file) => showsAsImage(file.mime))) {
      final file = input.fileOf(attachment);
      if (!await file.exists()) continue;
      final head = await _head(file);
      final photo = photoFactsOf(head);
      if (photo?.takenAt case final taken?) facts.add(FactDraft(FactKind.takenAt, taken.toIso8601String(), at: taken));
      if (photo?.camera case final camera?) facts.add(FactDraft(FactKind.camera, camera));
      if (photo?.latitude case final latitude?) {
        facts.add(FactDraft(FactKind.takenPlace, '$latitude,${photo!.longitude}', number: latitude, detail: '${photo.longitude}'));
      }
      final screenshot = looksLikeScreenshot(fileName: input.nameOf(attachment), mime: attachment.mime, width: attachment.width, height: attachment.height, camera: photo?.camera);
      if (screenshot) facts.add(FactDraft(FactKind.screenshot, input.nameOf(attachment)));
    }
    return facts;
  }

  // EXIF лежит в начале файла: хватает первых 256 КБ
  Future<List<int>> _head(File file) async {
    final reader = await file.open();
    try {
      return await reader.read(256 * 1024);
    } finally {
      await reader.close();
    }
  }
}

/// Отпечаток каждой картинки: по нему страница заметки видит ту же картинку в другой заметке.
/// Картинку сжимает до 9×8 системный декодер, сама картинка в память целиком не разворачивается.
class FingerprintExtractor extends Extractor {
  @override
  String get name => 'fingerprint';
  @override
  int get version => 1;
  @override
  String get stampSql => _attachmentsStamp;
  @override
  String get appliesSql => "EXISTS (SELECT 1 FROM attachments WHERE attachments.item_id = items.id AND attachments.mime IN ($shownImageMimes))";

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final facts = <FactDraft>[];
    for (final attachment in input.files.where((file) => showsAsImage(file.mime))) {
      final file = input.fileOf(attachment);
      if (!await file.exists()) continue;
      try {
        final codec = await ui.instantiateImageCodec(await file.readAsBytes(), targetWidth: 9, targetHeight: 8);
        final frame = await codec.getNextFrame();
        final pixels = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
        frame.image.dispose();
        codec.dispose();
        if (pixels != null) facts.add(FactDraft(FactKind.fingerprint, fingerprintText(fingerprintOf(pixels.buffer.asUint8List()))));
      } on Exception {
        // битая или неизвестная декодеру картинка: отпечатка у неё просто нет
      }
    }
    return facts;
  }
}

/// Главные цвета картинок и обложки ссылки или ролика: «синее», «красная обложка»,
/// доска «по цвету». Картинку сжимает до 32×32 системный декодер.
class ColorsExtractor extends Extractor {
  @override
  String get name => 'colors';
  @override
  int get version => 1;
  @override
  String get stampSql => "$_attachmentsStamp || '|' || coalesce(items.cover_path, '')";
  @override
  String get appliesSql => "items.cover_path IS NOT NULL OR EXISTS (SELECT 1 FROM attachments WHERE attachments.item_id = items.id AND attachments.mime IN ($shownImageMimes))";

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final files = [
      for (final attachment in input.files.where((file) => showsAsImage(file.mime))) input.fileOf(attachment),
      if (input.item.coverPath case final cover?) File(p.join(input.filesRoot.path, cover)),
    ];
    // цвета заметки — по первой картинке, которая прочиталась: она и стоит крупно
    for (final file in files) {
      if (!await file.exists()) continue;
      final pixels = await smallPixels(file, 32, 32);
      if (pixels == null) continue;
      return [for (final color in mainColors(pixels)) FactDraft(FactKind.color, color.family.name, number: color.share, detail: color.hex)];
    }
    return const [];
  }
}

/// Точки RGBA картинки, сжатой системным декодером до [width]×[height]; не прочиталась — null.
Future<Uint8List?> smallPixels(File file, int width, int height) async => (await _decoded(file, width: width, height: height))?.rgba;

// картинка системным декодером: точки RGBA и её размер после сжатия
Future<({Uint8List rgba, int width, int height})?> _decoded(File file, {int? width, int? height}) async {
  try {
    final codec = await ui.instantiateImageCodec(await file.readAsBytes(), targetWidth: width, targetHeight: height);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final size = (width: image.width, height: image.height);
    image.dispose();
    codec.dispose();
    return pixels == null ? null : (rgba: pixels.buffer.asUint8List(), width: size.width, height: size.height);
  } on Exception {
    return null;
  }
}

/// QR-код на фото: билет, Wi-Fi, ссылка. Картинка сжимается до 1000 точек по длинной
/// стороне: мельче код теряется, крупнее — поиск долгий. Сам поиск — в своём потоке.
class QrExtractor extends Extractor {
  @override
  String get name => 'qr';
  @override
  int get version => 1;
  @override
  String get stampSql => _attachmentsStamp;
  @override
  String get appliesSql => "EXISTS (SELECT 1 FROM attachments WHERE attachments.item_id = items.id AND attachments.mime IN ($shownImageMimes))";

  static const _side = 1000;

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final facts = <FactDraft>[];
    for (final attachment in input.files.where((file) => showsAsImage(file.mime))) {
      final file = input.fileOf(attachment);
      if (!await file.exists()) continue;
      final width = attachment.width ?? _side;
      final height = attachment.height ?? _side;
      final wide = width >= height;
      final image = await _decoded(file, width: wide && width > _side ? _side : null, height: !wide && height > _side ? _side : null);
      if (image == null) continue;
      final text = await aside(() => scanQr(image.rgba, image.width, image.height));
      if (text == null || text.trim().isEmpty) continue;
      facts.add(FactDraft(FactKind.qr, text.trim(), detail: parseQr(text).kind.name));
    }
    return facts;
  }
}

/// Автор, сайт и описание страницы: превью уже их загрузило, искать по ним можно сразу.
/// Хэштеги из описания (Instagram, TikTok) — предложенные теги.
class LinkExtractor extends Extractor {
  @override
  String get name => 'link';
  @override
  int get version => 2;
  @override
  String get stampSql => "coalesce(items.preview_at, '') || '|' || coalesce(items.url, '')";
  @override
  String get appliesSql => 'items.url IS NOT NULL';

  @override
  Future<List<FactDraft>> extract(ExtractInput input) async {
    final item = input.item;
    final host = Uri.tryParse(item.url ?? '')?.host ?? '';
    final site = item.previewSite ?? (host.isEmpty ? null : sourceName(host));
    return [
      if (item.previewAuthor case final author? when author.trim().isNotEmpty) FactDraft(FactKind.author, author.trim()),
      if (site != null && site.trim().isNotEmpty) FactDraft(FactKind.site, site.trim()),
      if (item.previewText case final text? when text.trim().isNotEmpty) FactDraft(FactKind.description, text.trim()),
      for (final tag in hashtagsIn('${item.title}\n${item.previewText ?? ''}')) FactDraft(FactKind.hashtag, tag),
    ];
  }
}
