import 'chart.dart' show ChartSpec;
import 'note_blocks.dart';
import 'note_links.dart' show noteLinkScheme;

// Заметка разметкой HTML, как её показывает чтение Obsidian (классы и теги те же: на них
// опираются сниппеты CSS хранилища). Из этого документа движок браузера печатает PDF.

String _escape(String text) => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _align(TableAlign align) => switch (align) {
  TableAlign.center => ' style="text-align:center"',
  TableAlign.right => ' style="text-align:right"',
  TableAlign.left => '',
};

/// Тело документа: [title] заголовком сверху (как «имя файла заголовком» в экспорте Obsidian),
/// потом блоки. [image] даёт адрес картинки по имени из `![[…]]` (обычно `data:`), null — файла
/// нет; [math] — разметку формулы (картинкой), null — исходник формулы.
String notePdfBody(String title, List<NoteBlock> blocks, {required String? Function(String name) image, String? Function(String tex, bool display)? math, String? Function(ChartSpec spec)? chart}) {
  final out = StringBuffer('<h1 class="inline-title">${_escape(title)}</h1>');
  _blocks(out, blocks, image, math, chart);
  return out.toString();
}

void _blocks(StringBuffer out, List<NoteBlock> blocks, String? Function(String name) image, String? Function(String tex, bool display)? math, String? Function(ChartSpec spec)? chart) {
  String inline(String text) => _inline(text, math);
  // пункты подряд — один список, как в Markdown
  String? openList;
  void list(String? tag) {
    if (openList == tag) return;
    if (openList != null) out.write('</${openList!.split(' ').first}>');
    if (tag != null) out.write('<$tag>');
    openList = tag;
  }

  for (final block in blocks) {
    switch (block) {
      case BulletBlock(:final text):
        list('ul');
        out.write('<li>${inline(text)}</li>');
      case NumberedBlock(:final number, :final text):
        if (openList == null || !openList!.startsWith('ol')) list('ol start="$number"');
        out.write('<li>${inline(text)}</li>');
      case CheckBlock(:final text, :final done):
        list('ul class="contains-task-list"');
        out.write(done ? '<li class="task-list-item is-checked"><input type="checkbox" checked disabled> ${inline(text)}</li>' : '<li class="task-list-item"><input type="checkbox" disabled> ${inline(text)}</li>');
      default:
        list(null);
        switch (block) {
          case ParagraphBlock(:final text, :final align):
            out.write('<p${_align(align)}>${inline(text)}</p>');
          case HeadingBlock(:final level, :final text, :final align):
            out.write('<h$level${_align(align)}>${inline(text)}</h$level>');
          case QuoteBlock(:final text):
            out.write('<blockquote><p>${inline(text)}</p></blockquote>');
          case TableBlock(:final header, :final aligns, :final rows):
            String row(List<String> cells, String tag) =>
                '<tr>${[for (final (index, cell) in cells.indexed) '<$tag${_align(index < aligns.length ? aligns[index] : TableAlign.left)}>${inline(cell)}</$tag>'].join()}</tr>';
            out.write('<table><thead>${row(header, 'th')}</thead><tbody>${rows.map((one) => row(one, 'td')).join()}</tbody></table>');
          case CalloutBlock(:final type, :final title, blocks: final inner):
            out.write('<div class="callout" data-callout="${_escape(type)}"><div class="callout-title">${inline(title ?? calloutTypeTitle(type))}</div><div class="callout-content">');
            _blocks(out, inner, image, math, chart);
            out.write('</div></div>');
          case ImageBlock(:final name, :final width, :final height):
            final source = image(name);
            final size = '${width == null ? '' : ' width="$width"'}${height == null ? '' : ' height="$height"'}';
            out.write(source == null ? '<p class="missing">${_escape(name)}</p>' : '<img src="$source" alt="${_escape(name)}"$size>');
          case ChartBlock(:final spec):
            out.write(chart?.call(spec) ?? '');
          case CodeBlock(:final code, :final language):
            out.write('<pre><code${language == null ? '' : ' class="language-${_escape(language)}"'}>${_escape(code)}</code></pre>');
          case MathBlock(:final tex):
            out.write('<div class="math math-block">${math?.call(tex, true) ?? _escape(tex)}</div>');
          case HtmlBlock(:final source):
            out.write(source);
          case BulletBlock() || NumberedBlock() || CheckBlock():
            break;
        }
    }
  }
  list(null);
}

String _inline(String text, String? Function(String tex, bool display)? math) {
  final out = StringBuffer();
  for (final piece in parseInline(text)) {
    if (piece.math) {
      out.write('<span class="math math-inline">${math?.call(piece.text, false) ?? _escape(piece.text)}</span>');
      continue;
    }
    var html = _escape(piece.text).replaceAll('\n', '<br>');
    if (piece.code) html = '<code>$html</code>';
    if (piece.strike) html = '<del>$html</del>';
    if (piece.italic) html = '<em>$html</em>';
    if (piece.bold) html = '<strong>$html</strong>';
    if (piece.url case final url?) {
      html = url.startsWith(noteLinkScheme) ? '<a class="internal-link">$html</a>' : '<a href="${_escape(url)}">$html</a>';
    }
    if (piece.color case final color?) html = '<span style="color:${_hex(color)}">$html</span>';
    if (piece.mark case final mark?) {
      html = '<mark style="background:${_hex(mark)}">$html</mark>';
    } else if (piece.highlight) {
      html = '<mark>$html</mark>';
    }
    out.write(html);
  }
  return out.toString();
}
