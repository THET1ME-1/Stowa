import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/note_blocks.dart';
import 'package:stowa/domain/note_pdf_html.dart';

/// Хозяин 05.12.2026: «экспорт файла как PDF 1 в 1 как из Обсидиан». Тело — как чтение Obsidian.
void main() {
  String body(String text, {String? Function(String name)? image}) => notePdfBody('Отчёт', parseNoteBlocks(text), image: image ?? (_) => null);

  test('имя заметки заголовком сверху, как «имя файла заголовком» у Obsidian', () {
    expect(body('текст'), startsWith('<h1 class="inline-title">Отчёт</h1>'));
  });

  test('разметка строки: жирный, курсив, зачёркнутый, код, ссылка, цвет, маркер', () {
    final html = body('**ж** _к_ ~~з~~ `к` [[Заметка]] https://stowa.work <span style="color:#FFA098">ц</span> ==м==');
    expect(html, contains('<strong>ж</strong>'));
    expect(html, contains('<em>к</em>'));
    expect(html, contains('<del>з</del>'));
    expect(html, contains('<code>к</code>'));
    expect(html, contains('<a class="internal-link">Заметка</a>'));
    expect(html, contains('<a href="https://stowa.work">https://stowa.work</a>'));
    expect(html, contains('<span style="color:#FFA098">ц</span>'));
    expect(html, contains('<mark>м</mark>'));
  });

  test('спецзнаки экранируются, текст не становится тегами', () {
    expect(body('a < b & c'), contains('a &lt; b &amp; c'));
  });

  test('заголовки, списки, галочки, цитата, выравнивание', () {
    final html = body('## План\n\n- один\n1. первый\n- [x] сделано\n- [ ] нет\n\n> мысль\n\n<p align="center">середина</p>');
    expect(html, contains('<h2>План</h2>'));
    expect(html, contains('<ul><li>один</li></ul>'));
    expect(html, contains('<ol start="1"><li>первый</li></ol>'));
    expect(html, contains('<li class="task-list-item is-checked"><input type="checkbox" checked disabled> сделано</li>'));
    expect(html, contains('<input type="checkbox" disabled> нет'));
    expect(html, contains('<blockquote><p>мысль</p></blockquote>'));
    expect(html, contains('<p style="text-align:center">середина</p>'));
  });

  test('таблица с выравниванием столбцов', () {
    final html = body('| А | Б |\n|---|--:|\n| 1 | 2 |');
    expect(html, contains('<th>А</th><th style="text-align:right">Б</th>'));
    expect(html, contains('<td>1</td><td style="text-align:right">2</td>'));
  });

  test('выноска Obsidian, код с языком, блок HTML как есть', () {
    final html = body('> [!note] Важно\n> текст\n\n```dart\nvoid main() {}\n```\n\n<div class="a4"><h1>Т</h1></div>');
    expect(html, contains('<div class="callout" data-callout="note"><div class="callout-title">Важно</div><div class="callout-content"><p>текст</p></div></div>'));
    expect(html, contains('<pre><code class="language-dart">void main() {}</code></pre>'));
    expect(html, contains('<div class="a4"><h1>Т</h1></div>'));
  });

  test('картинка — по тому, что вернёт [image]; нет файла — имя приглушённо', () {
    expect(body('![[фото.png]]', image: (name) => 'data:image/png;base64,AAA'), contains('<img src="data:image/png;base64,AAA" alt="фото.png">'));
    expect(body('![[нет.png]]'), contains('<p class="missing">нет.png</p>'));
  });

  test('размер картинки как в Obsidian: |300 — ширина, |300x200 — ширина и высота', () {
    String? image(String name) => 'data:image/png;base64,AAA';
    expect(body('![[фото.png|300]]', image: image), contains('<img src="data:image/png;base64,AAA" alt="фото.png" width="300">'));
    expect(body('![[фото.png|300x200]]', image: image), contains('alt="фото.png" width="300" height="200">'));
    expect(body('![[фото.png|подпись]]', image: image), contains('alt="фото.png">'));
  });
}
