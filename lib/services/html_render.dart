import 'package:flutter/services.dart';

/// HTML заметки через WebKitGTK системы на Linux (`linux/runner/web_render.cc`): снимок блока
/// для чтения и печать заметки в PDF. Библиотеки нет — [available] ложь, HTML показывается
/// исходником, а PDF не делается.
class LinuxHtml {
  const LinuxHtml();

  static const _channel = MethodChannel('stowa/html');

  Future<bool> available() async {
    try {
      return await _channel.invokeMethod<bool>('available') ?? false;
    } on Object {
      return false;
    }
  }

  /// Снимок документа шириной [width] точек при масштабе экрана [ratio]: картинка и высота в точках.
  Future<({Uint8List png, double height})?> snapshot(String html, {required double width, required double ratio}) async {
    try {
      final answer = await _channel.invokeMapMethod<String, Object?>('snapshot', {'html': html, 'width': width, 'ratio': ratio});
      final png = answer?['png'];
      final height = answer?['height'];
      if (png is! Uint8List || height is! num || height <= 0) return null;
      return (png: png, height: height.toDouble());
    } on Object {
      return null;
    }
  }

  /// Документ в PDF по пути [path]: лист [widthMm] × [heightMm], поля [margin] мм. Ложь — не вышло.
  Future<bool> pdf(String html, {required String path, double widthMm = 210, double heightMm = 297, double margin = 10}) async {
    try {
      return await _channel.invokeMethod<bool>('pdf', {'html': html, 'path': path, 'width_mm': widthMm, 'height_mm': heightMm, 'margin': margin}) ?? false;
    } on Object {
      return false;
    }
  }
}
