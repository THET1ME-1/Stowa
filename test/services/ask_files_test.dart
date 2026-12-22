import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/services.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_image_compress_common/flutter_image_compress_common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show Pdfrx;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/core/fs/paths.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/items_repository.dart';
import 'package:stowa/data/repositories/measures_repository.dart';
import 'package:stowa/data/repositories/tags_repository.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/services/ai_client.dart' show forgetPassedVariants;
import 'package:stowa/services/ask_files.dart';
import 'package:stowa/services/ask_service.dart';
import 'package:stowa/services/capture_service.dart';

// Поручение с приложенным файлом или фото (22.12.2026, жалоба на бету 29: «вставить фото или
// файл, ИИ не получается работать одновременно с промтом»).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late SettingsRepository settings;
  late Directory home;
  final now = DateTime(2026, 12, 22, 12);
  late List<Map<String, Object?>> sent;
  late List<http.Response Function()> replies;

  setUp(() async {
    forgetPassedVariants();
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.memory();
    home = await Directory.systemTemp.createTemp('stowa_ask_files');
    settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    await settings.saveKey('sk-test');
    await settings.saveConsent('openrouter.ai');
    sent = [];
    replies = [];
  });
  tearDown(() async {
    await db.close();
    await home.delete(recursive: true);
  });

  void reply(Map<String, Object?> json) => replies.add(
    () => http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {'content': jsonEncode({'notes': <Object?>[], 'edits': <Object?>[], 'delete': <Object?>[], 'search': <Object?>[], 'sources': <Object?>[], ...json})},
          },
        ],
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    ),
  );
  void refuse(int code, String message) => replies.add(() => http.Response(jsonEncode({'error': {'message': message}}), code));

  late CaptureService capture;
  AskService service({AskFileReader? reader}) => AskService(
    db,
    settings: settings,
    http: MockClient((request) async {
      sent.add(jsonDecode(request.body) as Map<String, Object?>);
      return replies.removeAt(0)();
    }),
    clock: () => now,
    timeZone: 'Europe/Chisinau',
    capture: capture = CaptureService(db, tags: TagsRepository(db), filesRoot: home, clock: () => now),
    items: ItemsRepository(db, clock: () => now),
    files: reader ?? AskFileReader(image: (path) async => base64Encode(await File(path).readAsBytes()), pages: (path, limit) async => const []),
  );

  /// Файл во временной папке приложения: оттуда хранитель его ПЕРЕНОСИТ.
  Future<PickedFile> picked(String name, List<int> bytes, String mime) async {
    final file = File(p.join(home.path, 'tmp', name));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
    return PickedFile(path: file.path, mime: mime, size: bytes.length);
  }

  Future<void> add(String id, String title, String body) => db.into(db.items).insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title, body: Value(body), createdAt: now, updatedAt: now));
  Future<Item> item(String id) => (db.select(db.items)..where((t) => t.id.equals(id))).getSingle();
  Future<List<Attachment>> attachments(String id) => (db.select(db.attachments)..where((t) => t.itemId.equals(id))).get();
  Object? content(int index) => ((sent[index]['messages'] as List).last as Map)['content'];
  Future<AskResult> ask(String text, List<PickedFile> files, {AskFileReader? reader}) => service(reader: reader).run(AskRequest(text: text, sourceReason: 'Источник', files: files));
  final chart = chartBlock(const ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg'));

  test('сценарий с беты: PDF с весом и «обнови график веса» — точки на готовом графике', () async {
    final font = pw.Font.ttf((await File('assets/fonts/Onest.ttf').readAsBytes()).buffer.asByteData());
    final document = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.TableHelper.fromTextArray(cellStyle: pw.TextStyle(font: font), headerStyle: pw.TextStyle(font: font), data: const [['Дата', 'Вес, кг'], ['01.12.2026', '70,4'], ['08.12.2026', '69,8']]),
        ),
      );
    final file = await picked('вес.pdf', await document.save(), 'application/pdf');
    await add('chart', 'График веса', chart);
    reply({'search': ['вес']});
    reply({'edits': [{'id': 'chart', 'append': '- 01.12.2026 Вес: 70,4 кг\n- 08.12.2026 Вес: 69,8 кг'}]});
    final done = await ask('Обнови график веса: вот значения в файле', [file]) as AskDone;
    // файл видят оба запроса: и тот, что ищет заметку, и тот, что её правит
    for (final index in [0, 1]) {
      expect(content(index), allOf(contains('--- файл 1: вес.pdf'), contains('01.12.2026'), contains('69,8')));
    }
    final points = [for (final one in await MeasuresRepository(db).all()) if (one.key == 'weight' && !one.goal) (one.at, one.value)];
    expect(points, unorderedEquals([(DateTime(2026, 12), 70.4), (DateTime(2026, 12, 8), 69.8)]));
    // сам файл — там же, где его числа
    expect(await attachments('chart'), hasLength(1));
    await service().undo(done);
    expect((await item('chart')).body, chart);
    expect(await attachments('chart'), isEmpty);
  });

  test('страницы скана рисует PDFium: JPEG на страницу, не больше запрошенного', () async {
    Pdfrx.cacheDirectoryPath ??= home.path;
    final document = pw.Document();
    for (var page = 0; page < 3; page++) {
      document.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Container(width: 200, height: 200, color: PdfColors.red)));
    }
    final file = await picked('скан.pdf', await document.save(), 'application/pdf');
    final pages = await askPdfPages(file.path, 2);
    expect(pages, hasLength(2));
    final first = img.decodeJpg(base64Decode(pages.first))!;
    expect(first.height, 1600);
    expect(first.width, closeTo(1131, 2));
    // красный квадрат красный, а поля белые: порядок каналов не перепутан
    final red = first.getPixel(250, 250), white = first.getPixel(first.width - 20, first.height - 20);
    expect((red.r > 200, red.b < 100, white.r > 240, white.b > 240), (true, true, true, true));
  });

  test('фото для поручения сжимает система: 1600 по длинной стороне, пропорции те же', () async {
    // на Linux у плагина заглушка: ставим ту реализацию, что работает на телефоне
    FlutterImageCompressCommon.registerWith();
    const channel = MethodChannel('flutter_image_compress');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    MethodCall? asked;
    messenger.setMockMethodCallHandler(channel, (call) async {
      asked = call;
      return Uint8List.fromList([7, 8, 9]);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final photo = await picked('чек.jpg', img.encodeJpg(img.Image(width: 2000, height: 4000)), 'image/jpeg');
    expect(await askImage(photo.path), base64Encode([7, 8, 9]));
    expect((asked!.arguments as List).take(4), [photo.path, 800, 1600, 80]);
  });

  test('фото уходит картинкой в обоих запросах', () async {
    final photo = await picked('весы.jpg', [1, 2, 3], 'image/jpeg');
    await add('chart', 'График веса', chart);
    reply({'search': ['вес']});
    reply({'edits': [{'id': 'chart', 'append': '- 22.12.2026 Вес: 70 кг'}]});
    expect(await ask('Запиши вес с фото', [photo]), isA<AskDone>());
    for (final index in [0, 1]) {
      final parts = content(index)! as List;
      expect(((parts.last as Map)['image_url'] as Map)['url'], 'data:image/jpeg;base64,AQID');
    }
  });

  test('модель без зрения: сказано про картинки, а не «ничего не сделала»', () async {
    final photo = await picked('весы.jpg', [1, 2, 3], 'image/jpeg');
    refuse(404, 'No endpoints found that support image input');
    expect((await ask('Запиши вес с фото', [photo]) as AskFailed).reason, AskFailure.blind);
    // отказ 400 перебирает настройки запроса, но картинку молча не выбрасывает
    for (var step = 0; step < 4; step++) {
      refuse(400, 'unknown variant `image_url`, expected `text`');
    }
    sent.clear();
    expect((await ask('Запиши вес с фото', [photo]) as AskFailed).reason, AskFailure.blind);
    expect(sent, hasLength(4));
    for (final index in [0, 1, 2, 3]) {
      expect(content(index), isA<List<Object?>>());
    }
  });

  test('слишком длинный запрос с картинкой — не слепота', () async {
    final photo = await picked('весы.jpg', [1, 2, 3], 'image/jpeg');
    for (var step = 0; step < 4; step++) {
      refuse(400, "This model's maximum context length is 8192 tokens");
    }
    expect((await ask('Запиши вес с фото', [photo]) as AskFailed).reason, AskFailure.server);
  });

  test('файл не прочитался, и модель ничего не сделала — назван файл', () async {
    final file = await picked('архив.zip', [1, 2], 'application/zip');
    reply({});
    final failed = await ask('Собери список из файла', [file]) as AskFailed;
    expect((failed.reason, failed.detail), (AskFailure.unreadable, 'архив.zip'));
  });

  test('скан без текста уходит страницами-картинками', () async {
    final scan = await picked('скан.pdf', utf8.encode('%PDF-1.4 пусто'), 'application/pdf');
    reply({'notes': [{'title': 'Чек', 'body': 'Хлеб'}]});
    await ask('Перепиши скан', [scan], reader: AskFileReader(image: (_) async => null, pages: (_, _) async => ['UDE=', 'UDI=']));
    final parts = content(0)! as List;
    expect(parts, hasLength(3));
    expect((parts.first as Map)['text'], contains('скан.pdf · картинки 1–2'));
  });

  test('длинные файлы делят место и помечены обрезанными', () async {
    final long = await picked('длинный.txt', utf8.encode('а' * (askTextLimit + 100)), 'text/plain');
    final short = await picked('короткий.txt', utf8.encode('весь текст'), 'text/plain');
    final read = await const AskFileReader().read([long, short]);
    expect(read[0].whole, isFalse);
    expect((read[1].text, read[1].whole), ('весь текст', true));
    expect(read[0].text!.length + read[1].text!.length, lessThanOrEqualTo(askTextLimit));
  });

  test('голосовое файлом расшифровывается, без модели речи — не прочитано', () async {
    final voice = await picked('запись.m4a', [1], 'audio/mp4');
    expect((await const AskFileReader().read([voice], transcribe: (_) async => 'вес семьдесят')).single.text, 'вес семьдесят');
    expect((await const AskFileReader().read([voice])).single.readable, isFalse);
    expect((await const AskFileReader().read([voice], transcribe: (_) async => throw const SocketException('нет'))).single.readable, isFalse);
  });

  test('просят приложить: файл в новой заметке, свой остаётся в строке для «Отменить»', () async {
    final file = await picked('договор.txt', utf8.encode('Аренда'), 'text/plain');
    reply({'notes': [{'title': 'Договор аренды', 'body': 'Аренда', 'attach': [1]}]});
    final done = await ask('Сохрани договор', [file]) as AskDone;
    await capture.settled();
    final kept = (await attachments(done.ids.single)).single;
    expect(await File(p.join(home.path, kept.path)).readAsString(), 'Аренда');
    expect(await File(file.path).exists(), isTrue);
  });

  test('приложить к готовой заметке и «Отменить»: файл уходит, текст прежний', () async {
    await add('flat', 'Квартира', 'Квартира\nсдаётся');
    final file = await picked('договор.txt', utf8.encode('Аренда'), 'text/plain');
    reply({'search': ['квартира']});
    reply({'edits': [{'id': 'flat', 'attach': [1]}]});
    final done = await ask('Приложи договор к квартире', [file]) as AskDone;
    expect(done.changes.single.attached.map((one) => one.name), ['договор.txt']);
    final kept = (await attachments('flat')).single;
    final path = File(p.join(home.path, kept.path));
    expect(await path.exists(), isTrue);
    expect(await File(file.path).exists(), isTrue);
    // писатель хранилища дописал вставку файла в текст
    await (db.update(db.items)..where((t) => t.id.equals('flat'))).write(const ItemsCompanion(body: Value('Квартира\nсдаётся\n\n![[договор.txt]]')));
    await service().undo(done);
    expect((await item('flat')).body, 'Квартира\nсдаётся');
    expect(await attachments('flat'), isEmpty);
    expect(await path.exists(), isFalse);
    expect(await File(file.path).exists(), isTrue);
  });

  test('«Отменить» вложение не стирает дописанное человеком', () async {
    await add('flat', 'Квартира', 'Квартира');
    final file = await picked('договор.txt', utf8.encode('Аренда'), 'text/plain');
    reply({'search': ['квартира']});
    reply({'edits': [{'id': 'flat', 'append': 'Аренда с мая', 'attach': [1]}]});
    final done = await ask('Приложи договор к квартире', [file]) as AskDone;
    await (db.update(db.items)..where((t) => t.id.equals('flat'))).write(const ItemsCompanion(body: Value('Квартира\nАренда с мая\nпозвонить\n\n![[договор.txt]]')));
    await service().undo(done);
    expect((await item('flat')).body, 'Квартира\nАренда с мая\nпозвонить');
    expect(await attachments('flat'), isEmpty);
  });

  test('модель про вложения промолчала — все они в заметке', () async {
    final photo = await picked('весы.jpg', [1, 2, 3], 'image/jpeg');
    final table = await picked('вес.txt', utf8.encode('01.12.2026 70,4'), 'text/plain');
    reply({'notes': [{'title': 'Вес', 'body': '- 22.12.2026 Вес: 70 кг'}]});
    final done = await ask('Запиши вес с фото и из файла', [photo, table]) as AskDone;
    await capture.settled();
    expect((await attachments(done.ids.single)).map((one) => p.extension(one.path)), unorderedEquals(['.jpg', '.txt']));
  });
}
