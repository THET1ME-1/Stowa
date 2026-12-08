import 'package:web/web.dart' as web;

import 'landing_text.dart' show landingTextLimit;

/// Ключ в sessionStorage: его же пишет скрипт в `web/index.html`.
const _key = 'stowa.landing_text';

/// Забрать текст со страницы скачивания один раз: перезагрузка вкладки его не повторит.
String? takeLandingText() {
  try {
    final text = web.window.sessionStorage.getItem(_key);
    web.window.sessionStorage.removeItem(_key);
    if (text == null || text.trim().isEmpty) return null;
    return text.length > landingTextLimit ? text.substring(0, landingTextLimit) : text;
  } catch (_) {
    // хранилище вкладки закрыто (приватный режим, запрет сайта): текста нет
    return null;
  }
}
