import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/platform.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../domain/note_html.dart';
import '../../services/vault/css_snippets.dart';
import 'code_block_view.dart';
import 'html_frame.dart' if (dart.library.js_interop) 'html_frame_web.dart';

/// Сниппеты CSS хранилища, включённые в Obsidian: читаются один раз на хранилище.
final cssSnippetsProvider = FutureProvider<List<String>>((ref) => enabledSnippets(ref.watch(filesRootProvider)));

/// Где HTML рисует движок браузера: телефон и iPad (встроенный браузер системы), сайт (`iframe`).
/// Остальное (компьютер без него, тесты) показывает исходник.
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

  @override
  Widget build(BuildContext context) {
    if (!htmlEngine) return CodeBlockView(code: widget.source, language: 'html', onTap: widget.onTap);
    final css = ref.watch(cssSnippetsProvider).value ?? const <String>[];
    final theme = HtmlTheme(background: _hex(Tokens.container), text: _hex(Tokens.onSurface), muted: _hex(Tokens.muted), accent: _hex(Tokens.accent), font: 'Onest');
    final document = htmlDocument(widget.source, theme: theme, css: css);
    final height = _height ?? 160;
    if (htmlFrameInBrowser) {
      return htmlFrame(document: document, onHeight: _onHeight, height: height, onTap: widget.onTap, onLink: (uri) => ref.read(urlOpenerProvider)(uri).ignore());
    }
    // ширина поменялась (поворот, окно) — текст переносится иначе: замерить заново
    return LayoutBuilder(
      builder: (context, box) {
        final key = '${box.maxWidth.round()}|$document';
        if (_loaded != key) {
          _loaded = key;
          _webView().loadHtmlString(document).ignore();
        }
        return SizedBox(height: height, child: WebViewWidget(controller: _webView()));
      },
    );
  }
}
