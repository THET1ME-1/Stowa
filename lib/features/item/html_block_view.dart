import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/platform.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../domain/note_html.dart';
import '../../services/html_render.dart';
import '../../services/vault/css_snippets.dart';
import 'code_block_view.dart';
import 'html_frame.dart' if (dart.library.js_interop) 'html_frame_web.dart';

/// Сниппеты CSS хранилища, включённые в Obsidian: читаются один раз на хранилище.
final cssSnippetsProvider = FutureProvider<List<String>>((ref) async => [
      // шрифт приложения: тема документа называет Onest, а браузер системы его не знает
      fontFaces({'Onest': (await rootBundle.load('assets/fonts/Onest.ttf')).buffer.asUint8List()}),
      // файлы сниппетов (шрифты `snippets/fonts/…`) — внутрь: у документа нет папки, от которой их искать
      ...await enabledSnippets(ref.watch(filesRootProvider), inlineFiles: true),
    ]);

/// Есть ли на Linux WebKitGTK: им HTML рисуется снимком. Не Linux и тесты — нет.
final linuxHtmlProvider = FutureProvider<bool>((ref) => isDesktop && !isWeb ? const LinuxHtml().available() : Future.value(false));

/// Где HTML рисует движок браузера: телефон и iPad (встроенный браузер системы), сайт (`iframe`).
/// Linux — снимком WebKitGTK, если он есть. Остальное (тесты) показывает исходник.
bool get htmlEngine => htmlFrameInBrowser || isAndroid || isIOS;

String _hex(Color color) => '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Блок HTML заметки, как в Obsidian: рисует движок браузера с оформлением хранилища (сниппеты
/// `.obsidian/snippets`) и цветами темы Stowa. Скрипты не выполняются, ссылки открываются снаружи.
/// Высота — по содержимому. Касание вне ссылок открывает правку.
class HtmlBlockView extends ConsumerStatefulWidget {
  const HtmlBlockView({super.key, required this.source, this.onTap});

  final String source;
  final VoidCallback? onTap;

  @override
  ConsumerState<HtmlBlockView> createState() => _HtmlBlockViewState();
}

class _HtmlBlockViewState extends ConsumerState<HtmlBlockView> {
  // пока не измерено: место под блок, чтобы текст ниже не прыгал сильно
  double? _height;
  WebViewController? _controller;
  String? _loaded;

  void _onHeight(double height) {
    if (mounted && (height - (_height ?? 0)).abs() > 0.5) setState(() => _height = height);
  }

  WebViewController _webView() => _controller ??= WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0x00000000))
    ..setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) => _measure(),
        onNavigationRequest: (request) {
          // свой документ грузится, ссылки из него — в браузер системы
          if (request.url.startsWith('about:') || request.url.startsWith('data:')) return NavigationDecision.navigate;
          final uri = Uri.tryParse(request.url);
          if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https' || uri.scheme == 'mailto')) ref.read(urlOpenerProvider)(uri).ignore();
          return NavigationDecision.prevent;
        },
      ),
    );

  // высоту спрашивает приложение: вызов из приложения правило безопасности страницы не держит,
  // а скрипты самой заметки запрещены им и вырезаны
  Future<void> _measure() async {
    final result = await _controller?.runJavaScriptReturningResult('document.documentElement.scrollHeight').catchError((_) => 0 as Object);
    final height = double.tryParse('$result');
    if (height != null && height > 0) _onHeight(height);
  }

  // Linux: снимок под ширину и масштаб экрана; ширина или текст другие — снимается заново
  Future<({Uint8List png, double height})?>? _shot;
  String? _shotKey;

  // документ весит мегабайты (шрифты внутри): собирается заново, только когда сменились текст,
  // цвета темы или сниппеты, а ключи перезагрузки держат номер версии, а не сам документ
  Object? _inputs;
  String _document = '';
  int _version = 0;

  String _documentFor(List<String> css, HtmlTheme theme) {
    final inputs = (widget.source, css, theme.background, theme.text, theme.muted, theme.accent);
    if (inputs != _inputs) {
      _inputs = inputs;
      _document = htmlDocument(widget.source, theme: theme, css: css);
      _version++;
    }
    return _document;
  }

  @override
  Widget build(BuildContext context) {
    final linux = ref.watch(linuxHtmlProvider).value ?? false;
    if (!htmlEngine && !linux) return CodeBlockView(code: widget.source, language: 'html', onTap: widget.onTap);
    final css = ref.watch(cssSnippetsProvider).value ?? const <String>[];
    final theme = HtmlTheme(background: _hex(Tokens.container), text: _hex(Tokens.onSurface), muted: _hex(Tokens.muted), accent: _hex(Tokens.accent), font: 'Onest');
    final document = _documentFor(css, theme);
    if (linux) return _linux(document);
    final height = _height ?? 160;
    if (htmlFrameInBrowser) {
      return htmlFrame(document: document, onHeight: _onHeight, height: height, onTap: widget.onTap, onLink: (uri) => ref.read(urlOpenerProvider)(uri).ignore());
    }
    // ширина поменялась (поворот, окно) — текст переносится иначе: замерить заново
    return LayoutBuilder(
      builder: (context, box) {
        final key = '${box.maxWidth.round()}|$_version';
        if (_loaded != key) {
          _loaded = key;
          _webView().loadHtmlString(document).ignore();
        }
        return SizedBox(height: height, child: WebViewWidget(controller: _webView()));
      },
    );
  }

  Widget _linux(String document) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final key = '${box.maxWidth.round()}|$ratio|$_version';
        if (_shotKey != key) {
          _shotKey = key;
          _shot = const LinuxHtml().snapshot(document, width: box.maxWidth, ratio: ratio);
        }
        return FutureBuilder(
          future: _shot,
          builder: (context, snapshot) {
            final shot = snapshot.data;
            // снимка нет (WebKit не справился) — исходник, а не пустое место
            if (snapshot.connectionState == ConnectionState.done && shot == null) {
              return CodeBlockView(code: widget.source, language: 'html', onTap: widget.onTap);
            }
            if (shot == null) return SizedBox(height: _height ?? 160);
            _height = shot.height;
            return GestureDetector(
              onTap: widget.onTap,
              child: Image.memory(shot.png, width: box.maxWidth, height: shot.height, fit: BoxFit.fill, gaplessPlayback: true, filterQuality: FilterQuality.medium),
            );
          },
        );
      },
    );
  }
}
