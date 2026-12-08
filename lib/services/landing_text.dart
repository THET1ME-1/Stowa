import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'landing_text_stub.dart' if (dart.library.js_interop) 'landing_text_web.dart' as source;

/// Текст, набранный в строке на stowa.work/download: «Закинуть» открывает сайт с
/// `#text=…`, а скрипт в `web/index.html` до запуска движка кладёт его в sessionStorage
/// и чистит адрес — после `#` браузер ничего не шлёт серверу, и в журнал сервера и
/// статистику текст не попадает. Главная берёт его один раз и ставит в строку: сохраняет
/// заметку сам человек, кнопкой (чужая ссылка не должна ничего записывать в заметки).
/// Вне браузера — null.
final landingTextProvider = Provider<String? Function()>((ref) => source.takeLandingText);

/// Сколько знаков текста со страницы принимается: остальное обрезается.
const landingTextLimit = 2000;
