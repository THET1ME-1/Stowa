import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:mime/mime.dart' show lookupMimeType;
import 'package:path_provider/path_provider.dart';

import '../fs/paths.dart' as p;
import '../platform.dart' show isDesktop;
import 'clipboard_images.dart' show clipboardImageFile;

/// Файлы, вставленные из буфера сочетанием Ctrl+V. На телефоне картинки из буфера приходят
/// иначе (клавиатура — через поле ввода), поэтому там поток пустой.
///
/// На компьютере клавишу ловит само окно GTK (`linux/runner/my_application.cc`): в буфере
/// файлы из проводника или картинка без текста — окно отдаёт их сюда сообщением `pasted`,
/// и поле ввода клавиши не видит. Иначе проводник вставил бы в поле пути файлов текстом.
Stream<List<XFile>> pastedFilesStream() {
  if (!isDesktop) return const Stream.empty();
  final out = StreamController<List<XFile>>.broadcast();
  const MethodChannel('stowa/clipboard').setMethodCallHandler((call) async {
    if (call.method != 'pasted' || call.arguments is! Map) return;
    final arguments = call.arguments as Map<Object?, Object?>;
    if (arguments['files'] case final List<Object?> paths) {
      final files = [
        for (final path in paths.whereType<String>())
          // папку целиком не вкладываем: заметка — это файлы
          if (FileSystemEntity.isFileSync(path)) XFile(path, name: p.basename(path), mimeType: lookupMimeType(path) ?? 'application/octet-stream'),
      ];
      if (files.isNotEmpty) out.add(files);
      return;
    }
    if (arguments['image'] case final Map<Object?, Object?> image) {
      final file = await clipboardImageFile(image, cache: await getTemporaryDirectory());
      if (file != null) out.add([file]);
    }
  });
  return out.stream;
}
