import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Сайт: документ печатает сам браузер — его окно «Сохранить как PDF», как у Obsidian в Chromium.
/// Кадр невидимый, скрипты документа выключены (`sandbox` без `allow-scripts`); печать зовёт
/// страница Stowa. Имя файла браузер берёт из `<title>`.
const pdfPrintInBrowser = true;

Future<bool> printInBrowser(String html) {
  final frame = web.HTMLIFrameElement()
    ..setAttribute('sandbox', 'allow-same-origin allow-modals')
    ..style.position = 'fixed'
    ..style.width = '0'
    ..style.height = '0'
    ..style.border = 'none'
    ..style.visibility = 'hidden';
  final done = Completer<bool>();
  late StreamSubscription<web.Event> loaded;
  loaded = web.EventStreamProviders.loadEvent.forTarget(frame).listen((_) async {
    loaded.cancel();
    try {
      // текст, чей шрифт ещё грузится, браузер не рисует — печать ждёт шрифты (не дольше 5 с)
      final fonts = frame.contentDocument?.fonts.ready.toDart;
      if (fonts != null) {
        try {
          await fonts.timeout(const Duration(seconds: 5));
        } on TimeoutException {
          // печать по сроку: лучше запасной шрифт, чем ничего
        }
      }
      frame.contentWindow?.print();
      done.complete(true);
    } on Object {
      done.complete(false);
    }
    // окно печати модальное: когда оно закрылось, кадр уже не нужен
    Timer(const Duration(seconds: 1), () => frame.remove());
  });
  frame.srcdoc = html.toJS;
  web.document.body?.append(frame);
  return done.future.timeout(const Duration(seconds: 30), onTimeout: () => false);
}
