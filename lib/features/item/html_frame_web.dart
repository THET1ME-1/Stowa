import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Кадр HTML на сайте: `iframe` со `srcdoc`. `sandbox` без `allow-scripts` — скрипты заметки
/// не выполняются; `allow-same-origin` — страница меряет высоту содержимого сама. Указатель кадр
/// не ловит (`pointer-events: none`), иначе колесо мыши над ним не листало бы заметку: касание
/// приложение проверяет само — ссылка под пальцем открывается, иначе открывается правка.
const htmlFrameInBrowser = true;

var _next = 0;

Widget htmlFrame({required String document, required ValueChanged<double> onHeight, required double height, VoidCallback? onTap, ValueChanged<Uri>? onLink}) =>
    _HtmlFrame(document: document, onHeight: onHeight, height: height, onTap: onTap, onLink: onLink);

class _HtmlFrame extends StatefulWidget {
  const _HtmlFrame({required this.document, required this.onHeight, required this.height, this.onTap, this.onLink});

  final String document;
  final ValueChanged<double> onHeight;
  final double height;
  final VoidCallback? onTap;
  final ValueChanged<Uri>? onLink;

  @override
  State<_HtmlFrame> createState() => _HtmlFrameState();
}

class _HtmlFrameState extends State<_HtmlFrame> {
  late final String _type = 'stowa-html-${_next++}';
  late final web.HTMLIFrameElement _frame = web.HTMLIFrameElement()
    ..setAttribute('sandbox', 'allow-same-origin allow-popups allow-popups-to-escape-sandbox')
    ..style.border = 'none'
    ..style.width = '100%'
    ..style.height = '100%'
    ..style.background = 'transparent'
    ..style.pointerEvents = 'none';
  StreamSubscription<web.Event>? _loaded;

  @override
  void initState() {
    super.initState();
    _frame.srcdoc = widget.document.toJS;
    _loaded = web.EventStreamProviders.loadEvent.forTarget(_frame).listen((_) => _measure());
    ui_web.platformViewRegistry.registerViewFactory(_type, (int _) => _frame);
  }

  @override
  void didUpdateWidget(_HtmlFrame old) {
    super.didUpdateWidget(old);
    if (old.document != widget.document) _frame.srcdoc = widget.document.toJS;
  }

  void _measure() {
    final height = _frame.contentDocument?.documentElement?.scrollHeight;
    if (height != null && height > 0) widget.onHeight(height.toDouble());
  }

  @override
  void dispose() {
    _loaded?.cancel();
    super.dispose();
  }

  // что под пальцем в документе кадра: ссылка — открыть, остальное — правка
  void _tap(Offset at) {
    final element = _frame.contentDocument?.elementFromPoint(at.dx, at.dy);
    final link = element?.closest('a[href]');
    final href = link?.getAttribute('href');
    final uri = href == null ? null : Uri.tryParse(href);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https' || uri.scheme == 'mailto')) {
      widget.onLink?.call(uri);
    } else {
      widget.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapUp: (details) => _tap(details.localPosition),
    child: SizedBox(height: widget.height, child: HtmlElementView(viewType: _type)),
  );
}
