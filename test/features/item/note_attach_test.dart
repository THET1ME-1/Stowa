import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/features/item/item_screen.dart';
import 'package:stowa/features/item/item_media.dart';

import '../../helpers/test_app.dart';

const _imagePicker = MethodChannel('plugins.flutter.io/image_picker');

/// Проводник системы: отдаёт заранее положенные файлы.
class _Files extends FilePickerPlatform {
  _Files(this.paths);

  final List<String> paths;

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => [for (final path in paths) _File(path)];
}

/// Файл с диска, как его отдаёт проводник телефона.
final class _File extends PlatformFile {
  _File(this._path);

  final String _path;

  @override
  String get name => _path.split('/').last;

  @override
  Uri get uri => Uri.file(_path);

  @override
  XFile get xFile => XFile(_path);

  @override
  int? lengthSync() => File(_path).lengthSync();

  @override
  Future<int?> length() => File(_path).length();

  @override
  Future<Uint8List> readAsBytes() => File(_path).readAsBytes();

  @override
  Stream<Uint8List> readAsByteStream() => File(_path).openRead().map(Uint8List.fromList);
}

// хозяин 11.12.2026 со снимка правки: «не работает кнопка добавить фото или файл»,
// «кнопка должна уметь всё в одном, как скрепка в инпуте»
void main() {
  late TestWorld world;
  late Directory picked;
  setUp(() {
    world = TestWorld();
    picked = Directory.systemTemp.createTempSync('stowa_note_attach');
  });
  tearDown(() {
    world.dispose();
    picked.deleteSync(recursive: true);
  });

  Future<void> openEditing(WidgetTester tester, String body) async {
    await world.db.into(world.db.items).insert(ItemsCompanion.insert(id: 'a', kind: ItemKind.note, title: 'Плитка', body: Value(body), createdAt: world.now, updatedAt: world.now));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(world.wrap(const ItemScreen(id: 'a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Править'));
    await tester.pumpAndSettle();
  }

  TextEditingController body(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField).last).controller!;

  Future<List<String>> attachedMimes() async => [for (final row in await (world.db.select(world.db.attachments)..where((a) => a.itemId.equals('a'))).get()) row.mime];

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Прикрепить'));
    // галерея спрашивает плагин, его в тестах нет: ответ приходит только в настоящем времени
    for (var step = 0; step < 10; step++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  void answerImagePicker(WidgetTester tester, Future<Object?> Function(MethodCall call) answer) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_imagePicker, answer);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_imagePicker, null));
  }

  testWidgets('скрепка → камера и видео: снимок и ролик встают в текст там, где курсор', (tester) async {
    final photo = File('${picked.path}/1000012345.jpg')..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xD9]);
    final video = File('${picked.path}/1000012346.mp4')..writeAsBytesSync(List.filled(64, 0));
    answerImagePicker(tester, (call) async => switch (call.method) {
      'pickImage' => photo.path,
      'pickVideo' => video.path,
      _ => null,
    });
    await openEditing(tester, 'Плитка\nклей');
    body(tester).selection = const TextSelection.collapsed(offset: 6);
    await openSheet(tester);
    // все дела скрепки строки — в одном листе
    for (final tab in ['Галерея', 'Камера', 'Видео', 'Файл', 'Ссылка']) {
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
    }
    await tester.tap(find.byTooltip('Камера'));
    await world.settleFiles(tester);
    expect(body(tester).text, matches(RegExp(r'^Плитка\n!\[\[IMG-[\d-]+\.jpg\]\]\nклей$')));
    await openSheet(tester);
    await tester.tap(find.byTooltip('Видео'));
    await world.settleFiles(tester);
    expect(await tester.runAsync(attachedMimes), unorderedEquals(['image/jpeg', 'video/mp4']));
    // тестировщица 24.12.2026: «вставляется, только когда выходишь» — ролик виден сразу, и
    // строкой на своём месте, и плиткой файла; фото — миниатюрой
    expect(body(tester).text, matches(RegExp(r'^Плитка\n!\[\[IMG-[\d-]+\.jpg\]\]\n!\[\[1000012346\.mp4\]\]\nклей$')));
    expect(find.byType(FileTile), findsOneWidget);
    expect(find.byKey(const ValueKey('edit-photos')), findsOneWidget);
    // и лежит в сохранённом тексте, хотя из правки не выходили
    final saved = await tester.runAsync(() => (world.db.select(world.db.items)..where((t) => t.id.equals('a'))).getSingle());
    expect(saved!.body, body(tester).text);
  });

  testWidgets('запись хранилища дала файлу номер — поле правки пишет новое имя и не возвращает старое', (tester) async {
    await openEditing(tester, 'Плитка\n![[клип.mp4]]');
    await tester.runAsync(() => (world.db.update(world.db.items)..where((t) => t.id.equals('a'))).write(const ItemsCompanion(body: Value('Плитка\n![[клип 2.mp4]]'))));
    await tester.pumpAndSettle();
    expect(body(tester).text, 'Плитка\n![[клип 2.mp4]]');
    await tester.enterText(find.byType(TextField).last, '${body(tester).text}\nклей');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final saved = await tester.runAsync(() => (world.db.select(world.db.items)..where((t) => t.id.equals('a'))).getSingle());
    expect(saved!.body, 'Плитка\n![[клип 2.mp4]]\nклей');
  });

  testWidgets('скрепка → файл: документ встаёт строкой в текст и виден плиткой', (tester) async {
    // архив, а не PDF: просмотр PDF грузится в настоящем времени, а проверяется здесь не он
    final document = File('${picked.path}/смета.zip')..writeAsBytesSync([0x50, 0x4B, 0x05, 0x06, ...List.filled(18, 0)]);
    final before = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _Files([document.path]);
    addTearDown(() => FilePickerPlatform.instance = before);
    await openEditing(tester, 'Плитка\nклей');
    await openSheet(tester);
    await tester.tap(find.byTooltip('Файл'));
    await world.settleFiles(tester);
    expect(body(tester).text.trimRight(), 'Плитка\nклей\n![[смета.zip]]');
    expect(find.byType(FileTile), findsOneWidget);
    expect(await tester.runAsync(attachedMimes), ['application/zip']);
  });

  testWidgets('скрепка → ссылка: ссылка из буфера встаёт на место курсора', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': 'смотри https://leroymerlin.ru/klei'};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await openEditing(tester, 'Плитка\nклей');
    body(tester).selection = TextSelection.collapsed(offset: body(tester).text.length);
    await openSheet(tester);
    await tester.tap(find.byTooltip('Ссылка'));
    await tester.pumpAndSettle();
    expect(body(tester).text, 'Плитка\nклей https://leroymerlin.ru/klei');
  });

  testWidgets('системное окно не открылось: плашка «Не открылось» и отчёт об ошибке', (tester) async {
    // так ответил выбор картинки в сборке 0.1.5 (Bugsink, 08.12.2026)
    answerImagePicker(tester, (call) async => throw PlatformException(code: 'channel-error'));
    await openEditing(tester, 'Плитка\nклей');
    await openSheet(tester);
    await tester.tap(find.byTooltip('Камера'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isA<PlatformException>().having((error) => error.code, 'code', 'channel-error'));
    expect(find.text('Не открылось. Попробуй ещё раз'), findsOneWidget);
    expect(body(tester).text, 'Плитка\nклей');
  });
}
