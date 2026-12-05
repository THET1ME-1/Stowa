import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Сайт: документ печатает сам браузер — его окно «Сохранить как PDF», как у Obsidian в Chromium.
/// Кадр нулевого размера, скрипты документа выключены (`sandbox` без `allow-scripts`); печать зовёт
/// страница Stowa. Имя файла браузер берёт из `<title>`.
const pdfPrintInBrowser = true;

// кадр прошлой печати: снимается после окна печати или перед следующей
web.HTMLIFrameElement? _previous;

Future<bool> printInBrowser(String html) {
  _previous?.remove();
  // не visibility: hidden — скрытый кадр браузер вправе не печатать
  final frame = web.HTMLIFrameElement()
    ..setAttribute('sandbox', 'allow-same-origin allow-modals')
    ..setAttribute('aria-hidden', 'true')
    ..style.position = 'fixed'
    ..style.left = '0'
    ..style.top = '0'
    ..style.width = '0'
    ..style.height = '0'
    ..style.border = 'none';
  _previous = frame;
  final done = Completer<bool>();
  late StreamSubscription<web.Event> loaded;
  loaded = web.EventStreamProviders.loadEvent.forTarget(frame).listen((_) async {
    loaded.cancel();
    try {
      final window = frame.contentWindow;
      if (window == null) {
        done.complete(false);
        return;
      }
      // текст, чей шрифт ещё грузится, браузер не рисует — печать ждёт шрифты (не дольше 5 с)
      final fonts = frame.contentDocument?.fonts.ready.toDart;
      if (fonts != null) {
        try {
          await fonts.timeout(const Duration(seconds: 5));
        } on TimeoutException {
          // печать по сроку: лучше запасной шрифт, чем ничего
        }
      }
      // Chromium держит print() до закрытия окна, Firefox может вернуть сразу — снимаем по afterprint
      const web.EventStreamProvider<web.Event>('afterprint').forTarget(window).first.then((_) {
        frame.remove();
        if (_previous == frame) _previous = null;
      }).ignore();
      window.print();
      done.complete(true);
    } on Object {
      done.complete(false);
    }
  });
  frame.srcdoc = html.toJS;
  web.document.body?.append(frame);
  return done.future.timeout(const Duration(seconds: 30), onTimeout: () => false);
}
