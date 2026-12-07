import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Сайт: узор отдаёт браузеру. Вибрирует Chrome на Android; компьютер и Safari вызов молча
/// пропускают, а браузер без `vibrate` вовсе — ловим здесь.
void vibrateInBrowser(List<int> pattern) {
  try {
    web.window.navigator.vibrate([for (final ms in pattern) ms.toJS].toJS);
  } catch (_) {}
}
