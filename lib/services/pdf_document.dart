import 'dart:convert';
import 'dart:io';

import '../domain/chart.dart' show ChartSpec;
import '../core/fs/paths.dart' as p;
import '../domain/item_title.dart' show titleIsFirstLine;
import '../domain/note_blocks.dart';
import '../domain/note_html.dart';
import '../domain/note_pdf_html.dart';
import 'vault/css_snippets.dart';

/// Лист PDF: как в окне экспорта Obsidian этого хранилища (`.obsidian/app.json` →
/// `pdfExportSettings`), там его запоминает сам Obsidian. Настроек нет — A4, поля 10 мм, имя
/// заметки заголовком. Движку WebKit (Linux, iPhone) лист и поля задаёт печать, Chromium (сайт,
/// Android) берёт их из `@page`.
typedef PdfPage = ({bool includeName, double widthMm, double heightMm, double marginMm, double scale});

// размеры листов окна экспорта Obsidian, мм (портрет)
const _pageSizes = {
  'Letter': (215.9, 279.4), 'Legal': (215.9, 355.6), 'Tabloid': (279.4, 431.8), 'Ledger': (279.4, 431.8),
  'A0': (841.0, 1189.0), 'A1': (594.0, 841.0), 'A2': (420.0, 594.0), 'A3': (297.0, 420.0), 'A4': (210.0, 297.0), 'A5': (148.0, 210.0), 'A6': (105.0, 148.0),
};

Future<PdfPage> obsidianPdfPage(Directory vault) async {
  Map<Object?, Object?> settings = const {};
  try {
    final app = jsonDecode(await File(p.join(vault.path, '.obsidian', 'app.json')).readAsString());
    if (app is Map && app['pdfExportSettings'] is Map) settings = app['pdfExportSettings'] as Map;
  } on Object {
    // нет Obsidian — лист по умолчанию
  }
  final (width, height) = _pageSizes[settings['pageSize']] ?? _pageSizes['A4']!;
  final landscape = settings['landscape'] == true;
  // поля Obsidian: «0» — по умолчанию (как у Chromium, ~10 мм), «1» — без полей, «2» — наименьшие
  final margin = switch ('${settings['margin'] ?? '0'}') {
    '1' => 0.0,
    '2' => 4.0,
    _ => 10.0,
  };
  final percent = settings['downscalePercent'];
  return (
    includeName: settings['includeName'] != false,
    widthMm: landscape ? height : width,
    heightMm: landscape ? width : height,
    marginMm: margin,
    scale: percent is num && percent > 0 ? percent / 100 : 1.0,
  );
}

/// Шрифт заметки из настроек Obsidian хранилища (`textFontFamily`, `baseFontSize`); нет — свой.
Future<({String? font, double? size})> obsidianText(Directory vault) async {
  try {
    final appearance = jsonDecode(await File(p.join(vault.path, '.obsidian', 'appearance.json')).readAsString());
    if (appearance is! Map) return (font: null, size: null);
    final font = appearance['textFontFamily'];
    final size = appearance['baseFontSize'];
    return (font: font is String && font.trim().isNotEmpty ? font.split(',').first.trim().replaceAll(RegExp('''["']'''), '') : null, size: size is num ? size.toDouble() : null);
  } on Object {
    return (font: null, size: null);
  }
}

/// Поправка для печати WebKit (iPhone, Linux). WebKit вёрстывает лист на ширине и высоте ×1,25
/// (`printingMinimumShrinkFactor`) и сжимает обратно: точка CSS выходит 0,8 пункта листа, а у
/// Chromium (Obsidian, сайт, Android) — 0,75. `zoom` у корня возвращает те же переносы, разрывы
/// и кегль, что у Chromium (сверено на лабе: 7 листов против 7, слово ±0,5 %).
const webkitPrintZoom = 0.75 / 0.8;

const _imageTypes = {'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'gif': 'image/gif', 'webp': 'image/webp', 'svg': 'image/svg+xml', 'bmp': 'image/bmp', 'avif': 'image/avif'};

/// Печать как у Obsidian: светлый лист, текст колонкой во всю ширину листа, заголовок-имя,
/// выноски, код, таблицы, галочки, разрыв листа там, где его просит CSS хранилища.
const _printCss = '''
body { padding: 0; }
.inline-title { font-size: var(--h1-size); margin: 0 0 0.6em; }
p { margin: 0 0 0.8em; }
h1, h2, h3, h4, h5, h6 { margin: 1.2em 0 0.5em; page-break-after: avoid; break-after: avoid; }
ul, ol { margin: 0 0 0.8em; padding-left: 1.6em; }
li { margin: 0.15em 0; }
.contains-task-list { list-style: none; padding-left: 0.4em; }
.task-list-item input { margin: 0 0.4em 0 0; vertical-align: middle; }
.task-list-item.is-checked { color: var(--text-muted); text-decoration: line-through; }
blockquote { margin: 0 0 0.8em; padding: 0 0 0 1em; border-left: 3px solid var(--interactive-accent); color: var(--text-muted); }
code { font-family: ui-monospace, 'SFMono-Regular', Menlo, Consolas, monospace; font-size: 0.875em; background: #F3F3F3; border-radius: 4px; padding: 0.1em 0.25em; }
pre { background: #F6F6F6; border-radius: 6px; padding: 0.8em 1em; white-space: pre-wrap; word-break: break-word; page-break-inside: avoid; }
pre code { background: none; padding: 0; }
table { margin: 0 0 1em; page-break-inside: avoid; }
th { background: #F6F6F6; }
img { display: block; margin: 0.4em 0 0.8em; page-break-inside: avoid; }
.missing { color: var(--text-muted); font-style: italic; }
.math-block { text-align: center; margin: 0.6em 0; }
.math img { display: inline; margin: 0; vertical-align: middle; }
.math-block img { display: inline-block; }
.callout { border-radius: 6px; padding: 0.7em 1em; margin: 0 0 1em; background: #705DCF14; border-left: 3px solid var(--interactive-accent); page-break-inside: avoid; }
.callout-title { font-weight: 600; margin-bottom: 0.3em; }
.callout-content > :last-child { margin-bottom: 0; }
a.internal-link { color: var(--text-accent); text-decoration: underline; }
''';

/// Документ заметки для печати в PDF: тело как чтение Obsidian, картинки из вложений внутри
/// файла (`data:`), сниппеты CSS и шрифт хранилища, свой шрифт Stowa — встроенный ([fonts]:
/// семейство → байты TTF). [math] — формула картинкой.
Future<String> notePdfDocument({
  required String title,
  required String body,
  required List<String> attachmentPaths,
  required Directory filesRoot,
  required Map<String, List<int>> fonts,
  String? Function(String tex, bool display)? math,
  String? Function(ChartSpec spec)? chart,
  double engineZoom = 1,
}) async {
  final text = await obsidianText(filesRoot);
  final page = await obsidianPdfPage(filesRoot);
  final images = <String, String>{};
  for (final name in embedNames(body)) {
    final path = embedPath(name, attachmentPaths);
    final type = _imageTypes[p.extension(name).replaceFirst('.', '').toLowerCase()];
    if (path == null || type == null) continue;
    final file = File(p.join(filesRoot.path, path));
    if (file.existsSync()) images[name] = 'data:$type;base64,${base64Encode(await file.readAsBytes())}';
  }
  final family = text.font ?? 'Onest';
  final faces = fontFaces(fonts);
  final theme = HtmlTheme(
    background: HtmlTheme.obsidianLight.background,
    text: HtmlTheme.obsidianLight.text,
    muted: HtmlTheme.obsidianLight.muted,
    accent: HtmlTheme.obsidianLight.accent,
    font: family,
    fontSize: text.size ?? 16,
  );
  final sheet = [
    '@page { size: ${page.widthMm}mm ${page.heightMm}mm; margin: ${page.marginMm}mm; }',
    if (engineZoom != 1) 'html { zoom: $engineZoom; }',
    if (page.scale != 1) 'body { zoom: ${page.scale}; }',
  ].join('\n');
  var content = notePdfBody(title, parseNoteBlocks(body), image: (name) => images[name], math: math, chart: chart);
  // имя заметки заголовком — только если так выбрано в Obsidian и заголовок не первая строка
  // текста (тогда он над ней не повторяется, как на странице заметки)
  if (!page.includeName || titleIsFirstLine(body, title)) content = content.replaceFirst(RegExp(r'^<h1 class="inline-title">.*?</h1>'), '');
  final document = htmlDocument(content, theme: theme, css: await enabledSnippets(filesRoot, inlineFiles: true), extraCss: '$faces\n$sheet\n$_printCss');
  // имя файла PDF по умолчанию браузер берёт из заголовка страницы
  return document.replaceFirst('<meta charset="utf-8">', '<meta charset="utf-8"><title>${title.replaceAll('<', '&lt;')}</title>');
}
