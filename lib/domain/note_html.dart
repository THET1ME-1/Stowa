import 'dart:convert';

// HTML заметки для движка браузера системы: блок HTML в чтении и вся заметка для PDF.
// Как в Obsidian: разметка и CSS хранилища работают, скрипты нет.

/// Цвета и шрифт документа: тема Stowa в чтении, светлая Obsidian в PDF.
class HtmlTheme {
  const HtmlTheme({required this.background, required this.text, required this.muted, required this.accent, required this.font, this.fontSize = 16});

  /// `#RRGGBB`.
  final String background;
  final String text;
  final String muted;
  final String accent;

  /// Семейство шрифта; запасные — как у Obsidian.
  final String font;
  final double fontSize;

  /// Светлая тема Obsidian по умолчанию: так выглядит PDF из Obsidian.
  static const obsidianLight = HtmlTheme(background: '#FFFFFF', text: '#222222', muted: '#5C5C5C', accent: '#705DCF', font: 'Inter');
}

final _dropped = [
  RegExp(r'<(script|iframe|object|noscript|template)\b[^>]*>[\s\S]*?</\1\s*>', caseSensitive: false),
  RegExp(r'<(script|iframe|object|embed|meta|base|link|frame|frameset|applet)\b[^>]*/?>', caseSensitive: false),
  RegExp(r'</(script|iframe|object|embed|frame|frameset|applet)\s*>', caseSensitive: false),
];
final _handlers = RegExp(r'''\s+on[a-z]+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)''', caseSensitive: false);
final _scriptUrls = RegExp(r'''(href|src|action|formaction|xlink:href)\s*=\s*(["']?)\s*(?:javascript|vbscript|data:text/html):''', caseSensitive: false);

/// HTML из заметки без того, что выполняется: скрипты, фреймы, обработчики событий,
/// ссылки `javascript:`. Разметка, классы и `style` остаются — на них держится оформление.
String sanitizeHtml(String html) {
  var clean = html;
  for (final pattern in _dropped) {
    clean = clean.replaceAll(pattern, '');
  }
  return clean.replaceAll(_handlers, '').replaceAllMapped(_scriptUrls, (match) => '${match.group(1)}=${match.group(2)}#blocked:');
}

/// Документ целиком: переменные Obsidian от [theme] (сниппеты на них опираются), свои правила
/// оформления, потом [css] хранилища — его правила главнее, как в Obsidian. Скрипты запрещены
/// и правилом безопасности страницы.
/// `@font-face` для шрифтов, вшитых в документ ([fonts]: семейство → байты TTF). Движок браузера
/// системы (WebView, WebKitGTK, печать в PDF) шрифтов Stowa не знает — без них текст шёл бы
/// запасным шрифтом.
String fontFaces(Map<String, List<int>> fonts) => [
  for (final MapEntry(key: name, value: bytes) in fonts.entries)
    "@font-face { font-family: '$name'; src: url(data:font/ttf;base64,${base64Encode(bytes)}) format('truetype'); font-weight: 100 900; }",
].join('\n');

String htmlDocument(String body, {required HtmlTheme theme, required List<String> css, String extraCss = ''}) {
  final font = "'${theme.font}', -apple-system, 'Segoe UI', Roboto, 'Inter', sans-serif";
  return '''<!DOCTYPE html>
<html><head><meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'none'; img-src data: https: file: blob:; style-src 'unsafe-inline'; font-src data: file:; media-src data: https: file:">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
:root {
  --background-primary: ${theme.background};
  --background-secondary: ${theme.background};
  --text-normal: ${theme.text};
  --text-muted: ${theme.muted};
  --text-faint: ${theme.muted};
  --text-accent: ${theme.accent};
  --interactive-accent: ${theme.accent};
  --font-text: $font;
  --font-interface: $font;
  --font-text-size: ${theme.fontSize}px;
  --h1-size: 1.618em; --h2-size: 1.462em; --h3-size: 1.318em; --h4-size: 1.175em; --h5-size: 1.065em; --h6-size: 1em;
  --table-border-color: ${theme.muted}55;
}
html, body { margin: 0; padding: 0; background: transparent; color: var(--text-normal); font-family: var(--font-text); font-size: var(--font-text-size); line-height: 1.5; -webkit-text-size-adjust: 100%; }
h1 { font-size: var(--h1-size); } h2 { font-size: var(--h2-size); } h3 { font-size: var(--h3-size); }
h4 { font-size: var(--h4-size); } h5 { font-size: var(--h5-size); } h6 { font-size: var(--h6-size); }
h1, h2, h3, h4, h5, h6 { line-height: 1.25; font-weight: 700; }
a { color: var(--text-accent); }
img { max-width: 100%; }
table { border-collapse: collapse; } td, th { border: 1px solid var(--table-border-color); padding: 4px 8px; }
mark { background: #FEC76680; color: inherit; }
$extraCss
</style>
${[for (final sheet in css) '<style>\n${sheet.replaceAll(RegExp('</style', caseSensitive: false), r'<\/style')}\n</style>'].join('\n')}
</head><body class="markdown-rendered markdown-preview-view">${sanitizeHtml(body)}</body></html>''';
}
