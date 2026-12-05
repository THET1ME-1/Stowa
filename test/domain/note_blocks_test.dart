import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/code_language.dart';
import 'package:stowa/domain/note_blocks.dart';

void main() {
  // хозяин 16.11: «красивые блоки кода и чтобы язык программирования был виден»
  group('блоки кода', () {
    test('язык после кавычек, строки внутри как есть, без разметки', () {
      final blocks = parseNoteBlocks('До\n```python\ndef f():\n    # не заголовок\n    - [ ] не галочка\n\n    return 1\n```\nПосле');
      expect(blocks, hasLength(3));
      final code = blocks[1] as CodeBlock;
      expect(code.language, 'python');
      expect(code.code, 'def f():\n    # не заголовок\n    - [ ] не галочка\n\n    return 1');
      expect((blocks[2] as ParagraphBlock).text, 'После');
    });

    test('без языка, тильдами, незакрытый — до конца текста', () {
      expect((parseNoteBlocks('```\nОн так работает\n```').single as CodeBlock).language, isNull);
      expect((parseNoteBlocks('~~~sql\nSELECT 1\n~~~').single as CodeBlock).code, 'SELECT 1');
      expect((parseNoteBlocks('```js\nlet a\nlet b').single as CodeBlock).code, 'let a\nlet b');
      // закрывает только та же черта не короче открывающей
      expect((parseNoteBlocks('````md\n```\nвнутри\n```\n````').single as CodeBlock).code, '```\nвнутри\n```');
    });

    test('галочка внутри кода не переключается, картинка внутри кода — не картинка', () {
      const body = '```\n- [ ] пункт\n![[фото.jpg]]\n```\n- [ ] настоящий';
      expect(toggleCheckLine(body, 1), body);
      expect(embedNames(body), isEmpty);
      expect((parseNoteBlocks(body).last as CheckBlock).line, 4);
    });

    test('в ленте строки кавычек не показываются', () {
      final lines = noteLinesUnderTitle('Заметка\n```python\nprint(1)\n```', 'Заметка');
      expect(lines.map((line) => line.text), ['print(1)']);
    });

    // College 17.11: на карточках книг вместо текста стояли «await dv.view(...» и «TABLE WITHOUT ID»
    test('запросы Dataview — вызов плагина Obsidian, в ленте их нет', () {
      final body = 'Книга\n```dataviewjs\nawait dv.view("03 Библиотека/_карточка")\n```\nОтзыв: понравилось\n```dataview\nTABLE WITHOUT ID file.link\n```';
      expect(noteLinesUnderTitle(body, 'Книга').map((line) => line.text), ['Отзыв: понравилось']);
    });

    // эмулятор 16.11: в ленте и в уведомлении стояли строки «$$» блочной формулы
    test('в ленте формула — исходником без долларов, моноширинно, а не курсивом', () {
      final shown = renderMarkup(r'Скорость $v = \frac{s}{t}$ и $$E$$', const []);
      expect(shown.text, r'Скорость v = \frac{s}{t} и E');
      expect([for (final (_, _, style) in shown.styles) style], [MarkupStyle.code, MarkupStyle.code]);
    });

    test('в ленте строки знаков блочной формулы не показываются', () {
      final lines = noteLinesUnderTitle('Заметка\nТекст\n\$\$\nE = mc^2\n\$\$', 'Заметка');
      expect(lines.map((line) => line.text), ['Текст', 'E = mc^2']);
    });
  });

  // хозяин 16.11: «есть поддержка LaTeX формул?» — в College 210 блочных формул в 53 заметках
  group('формулы', () {
    test('блочная формула на своих строках, в одну строку и с текстом на строках знаков', () {
      final blocks = parseNoteBlocks('Закон\n\$\$\n\\frac{a}{b} = c\n\\sum x\n\$\$\nДальше\n\$\$E = mc^2\$\$\n\$\$x +\ny\$\$');
      expect((blocks[1] as MathBlock).tex, '\\frac{a}{b} = c\n\\sum x');
      expect((blocks[2] as ParagraphBlock).text, 'Дальше');
      expect((blocks[3] as MathBlock).tex, 'E = mc^2');
      expect((blocks[4] as MathBlock).tex, 'x +\ny');
    });

    test('незакрытая формула — обычный текст; формула внутри кода — код', () {
      expect(parseNoteBlocks('\$\$\nx\nтекст').first, isA<ParagraphBlock>());
      expect(parseNoteBlocks('```\n\$\$\nx\n\$\$\n```').single, isA<CodeBlock>());
    });

    test('строчная формула — кусок с формулой, цены и знаки доллара — текст', () {
      final pieces = parseInline(r'Скорость $v = \frac{s}{t}$, а не $5 и $10, и не \$x\$');
      final math = [for (final piece in pieces) if (piece.math) piece.text];
      expect(math, [r'v = \frac{s}{t}']);
      expect(pieces.map((piece) => piece.text).join(), contains(r'а не $5 и $10'));
    });

    test('формула в строке рядом с кодом и жирным; внутри `кода` не формула', () {
      final pieces = parseInline(r'**жирно** $x^2$ и `$y$`');
      expect([for (final piece in pieces) if (piece.math) piece.text], ['x^2']);
      expect([for (final piece in pieces) if (piece.code) piece.text], [r'$y$']);
      expect([for (final piece in parseInline(r'итог $$a+b$$ тут')) if (piece.math) piece.text], ['a+b']);
    });
  });

  group('подпись языка', () {
    test('известные — красиво, псевдонимы — тем же языком, неизвестные — как написаны', () {
      expect(codeLanguage('python').label, 'Python');
      expect(codeLanguage('cpp').label, 'C++');
      expect(codeLanguage('c#').label, 'C#');
      expect(codeLanguage('js').label, 'JavaScript');
      expect(codeLanguage('js').highlight, 'javascript');
      expect(codeLanguage('dataviewjs').label, 'DataviewJS');
      expect(codeLanguage('dataviewjs').highlight, 'javascript');
      expect(codeLanguage('plsql').highlight, 'sql');
      expect(codeLanguage('html').highlight, 'xml');
      expect(codeLanguage('custom-frames').label, 'custom-frames');
      expect(codeLanguage('custom-frames').highlight, isNull);
      expect(codeLanguage('Python {.numberLines}').label, 'Python');
    });
  });

  test('строки ленты: без строки-заголовка и пустых, пункты списка со своим номером строки', () {
    final lines = noteLinesUnderTitle('\nКупить\n- [ ] Молоко\n\n- [x] Хлеб\nв «Линелле»', 'Купить');
    expect([for (final line in lines) (line.index, line.text, line.done)], [(2, 'Молоко', false), (4, 'Хлеб', true), (5, 'в «Линелле»', null)]);
    // заголовок не из первой строки (имя файла Obsidian): первая строка — уже текст
    expect([for (final line in noteLinesUnderTitle('Первая\nВторая', 'Снаружи')) line.text], ['Первая', 'Вторая']);
  });

  test('отметка пункта переключает только свою строку, остальной текст как был', () {
    const body = 'Купить\n- [ ] Молоко\n  * [X] Хлеб\nв «Линелле»';
    expect(toggleCheckLine(body, 1), 'Купить\n- [x] Молоко\n  * [X] Хлеб\nв «Линелле»');
    expect(toggleCheckLine(body, 2), 'Купить\n- [ ] Молоко\n  * [ ] Хлеб\nв «Линелле»');
    expect(toggleCheckLine(body, 3), body);
  });

  test('строки подряд — один абзац, пустая строка начинает новый', () {
    final blocks = parseNoteBlocks('Список сокращений через\nBaaS — определение.\n\nРасширить до 40 страниц.');
    expect(blocks, hasLength(2));
    expect((blocks[0] as ParagraphBlock).text, 'Список сокращений через\nBaaS — определение.');
    expect((blocks[1] as ParagraphBlock).text, 'Расширить до 40 страниц.');
  });

  test('заголовки, пункты, нумерация, цитата', () {
    final blocks = parseNoteBlocks('## План\n- первое\n* второе\n1. раз\n2) два\n> важно');
    expect(blocks.map((block) => block.runtimeType), [HeadingBlock, BulletBlock, BulletBlock, NumberedBlock, NumberedBlock, QuoteBlock]);
    expect((blocks[0] as HeadingBlock).level, 2);
    expect((blocks[4] as NumberedBlock).number, 2);
    expect((blocks[5] as QuoteBlock).text, 'важно');
  });

  test('галочка помнит свою строку в тексте, чтобы её отметить', () {
    final blocks = parseNoteBlocks('Вылет в пятницу\n\n- [x] паспорт\n- [ ] крем');
    final checks = blocks.whereType<CheckBlock>().toList();
    expect([for (final check in checks) (check.text, check.done, check.line)], [('паспорт', true, 2), ('крем', false, 3)]);
  });

  test('жирный, курсив, зачёркнутый, код и ссылка внутри строки', () {
    final pieces = parseInline('Это **важно**, _тихо_, ~~было~~, `код` и coffee.ru/turka');
    expect([for (final piece in pieces) if (piece.bold) piece.text], ['важно']);
    expect([for (final piece in pieces) if (piece.italic) piece.text], ['тихо']);
    expect([for (final piece in pieces) if (piece.strike) piece.text], ['было']);
    expect([for (final piece in pieces) if (piece.code) piece.text], ['код']);
    expect([for (final piece in pieces) if (piece.url != null) piece.url], ['https://coffee.ru/turka']);
    expect(pieces.map((piece) => piece.text).join(), 'Это важно, тихо, было, код и coffee.ru/turka');
  });

  test('подсказка показывает разметку: жирное — жирным, галочка значком, пункт точкой', () {
    const text = 'Приложение **Togetherly**.\n- [ ] Источники\n- [x] Книги\n- пункт';
    final shown = renderMarkup(text, [(13, 10), (33, 9)]);
    expect(shown.text, 'Приложение Togetherly.\n☐ Источники\n☑ Книги\n• пункт');
    // отметки совпадений едут следом за текстом
    expect([for (final (start, length) in shown.marks) shown.text.substring(start, start + length)], ['Togetherly', 'Источники']);
    String styled(MarkupStyle style) => [for (final (start, length, kind) in shown.styles) if (kind == style) shown.text.substring(start, start + length)].join('|');
    expect(styled(MarkupStyle.bold), 'Togetherly');
    expect(styled(MarkupStyle.done), 'Книги');
  });

  test('курсив, зачёркнутый и код тоже приходят стилем', () {
    final shown = renderMarkup('_тихо_ ~~было~~ `код`', const []);
    expect(shown.text, 'тихо было код');
    expect([for (final (_, _, kind) in shown.styles) kind], [MarkupStyle.italic, MarkupStyle.strike, MarkupStyle.code]);
  });

  test('в подсказке строки-картинки не видны, отметки совпадений едут следом', () {
    const text = 'Море у дома\n![[sea.jpg]]\nкупаться утром';
    final shown = renderMarkup(text, [(text.indexOf('утром'), 5)]);
    expect(shown.text, 'Море у дома\nкупаться утром');
    expect([for (final (start, length) in shown.marks) shown.text.substring(start, start + length)], ['утром']);
    expect(renderMarkup('Море\n![[sea.jpg]]', const []).text, 'Море');
  });

  test('[[Заметка]] — ссылка на заметку без скобок; подпись после | показывается вместо заголовка', () {
    final pieces = parseInline('Купить [[Пиво]] и [[Хлеб|хлебушек]], ![[фото.jpg]] не трогать');
    expect([for (final piece in pieces) if (piece.url != null) (piece.text, piece.url)], [('Пиво', 'stowa-note:Пиво'), ('хлебушек', 'stowa-note:Хлеб')]);
    expect(pieces.map((piece) => piece.text).join(), 'Купить Пиво и хлебушек, ![[фото.jpg]] не трогать');
    // в подсказках и карточках — тоже без скобок
    expect(renderMarkup('Купить [[Пиво]]', const []).text, 'Купить Пиво');
  });

  test('одиночная звёздочка или подчёркивание в слове — не разметка', () {
    expect(parseInline('snake_case и 2*3').single.text, 'snake_case и 2*3');
  });

  test('строка ![[имя]] — картинка между абзацами; размер Obsidian после | не мешает', () {
    final blocks = parseNoteBlocks('Плитка\n![[IMG-20261108-101500.jpg]]\nклей\n\n![[Кухня/фото.png|300]]');
    expect(blocks[0], isA<ParagraphBlock>());
    expect((blocks[1] as ImageBlock).name, 'IMG-20261108-101500.jpg');
    expect((blocks[2] as ParagraphBlock).text, 'клей');
    expect((blocks[3] as ImageBlock).name, 'Кухня/фото.png');
    // посреди строки — не картинка
    expect(parseNoteBlocks('смотри ![[x.jpg]] тут').single, isA<ParagraphBlock>());
  });

  test('имена картинок в тексте и путь вложения по имени', () {
    expect(embedNames('а\n![[a.jpg]]\nб\n![[Кухня/b.png|200]]'), ['a.jpg', 'Кухня/b.png']);
    const paths = ['Ремонт/Плитка/IMG-1.jpg', '.stowa/incoming/x/3_IMG-2.jpg', 'Ремонт/Плитка/Кухня.png'];
    expect(embedPath('IMG-1.jpg', paths), 'Ремонт/Плитка/IMG-1.jpg');
    // во входящих файл ждёт с номером порядка: имя то же
    expect(embedPath('IMG-2.jpg', paths), '.stowa/incoming/x/3_IMG-2.jpg');
    expect(embedPath('img-1.JPG', paths), 'Ремонт/Плитка/IMG-1.jpg');
    expect(embedPath('Ремонт/Плитка/Кухня.png', paths), 'Ремонт/Плитка/Кухня.png');
    expect(embedPath('нет.jpg', paths), isNull);
  });

  test('строки ленты без картинок из текста', () {
    expect([for (final line in noteLinesUnderTitle('Плитка\n![[a.jpg]]\nклей', 'Плитка')) line.text], ['клей']);
  });

  // хозяин 20.11 со снимка карточки «История физики»: «почему таблица не отформатирована как таблица»
  group('таблицы', () {
    test('шапка, выравнивание и строки, текст до и после — своими блоками', () {
      final blocks = parseNoteBlocks('Расписание\n| День | Время | Кабинет |\n|---|:---:|--:|\n| Пятница | 11:30–13:00 | 122/4 |\n| Пятница | 13:15–14:45 | **2** |\nКонец');
      expect(blocks.map((block) => block.runtimeType), [ParagraphBlock, TableBlock, ParagraphBlock]);
      final table = blocks[1] as TableBlock;
      expect(table.header, ['День', 'Время', 'Кабинет']);
      expect(table.aligns, [TableAlign.left, TableAlign.center, TableAlign.right]);
      expect(table.rows, [
        ['Пятница', '11:30–13:00', '122/4'],
        ['Пятница', '13:15–14:45', '**2**'],
      ]);
    });

    test('без крайних черт, неполная строка дополняется, «\\|» — знак в ячейке', () {
      final table = parseNoteBlocks('a | b\n--- | ---\n1 | 2 \\| 3\n| только').single as TableBlock;
      expect(table.header, ['a', 'b']);
      expect(table.rows, [
        ['1', '2 | 3'],
        ['только', ''],
      ]);
    });

    test('черта без строки разделителя — не таблица', () {
      expect(parseNoteBlocks('| просто | текст |').single, isA<ParagraphBlock>());
    });

    test('в ленте строка разделителя пропадает, ячейки через «·», шапка жирным', () {
      final shown = renderMarkup('Расписание\n| День | Время |\n|---|---|\n| Пятница | 11:30 |', const []);
      expect(shown.text, 'Расписание\nДень · Время\nПятница · 11:30');
      expect(shown.styles.where((style) => style.$3 == MarkupStyle.bold).map((style) => shown.text.substring(style.$1, style.$1 + style.$2)), ['День · Время']);
    });
  });

  // хозяин 20.11 со снимка ленты: «[!abstract] Описание … сейчас это просто код»
  group('выноски Obsidian', () {
    test('заголовок, вид и текст внутри разбираются, текст после выноски — свой', () {
      final blocks = parseNoteBlocks('> [!abstract] Описание\n> Добро пожаловать в **Рапгар**!\n> - город торговцев\nДальше обычный текст');
      expect(blocks.map((block) => block.runtimeType), [CalloutBlock, ParagraphBlock]);
      final callout = blocks.first as CalloutBlock;
      expect(callout.kind, CalloutKind.abstract);
      expect(callout.title, 'Описание');
      expect(callout.fold, isNull);
      expect(callout.blocks.map((block) => block.runtimeType), [ParagraphBlock, BulletBlock]);
      expect((callout.blocks.first as ParagraphBlock).text, 'Добро пожаловать в **Рапгар**!');
    });

    test('синонимы видов, регистр, сворачивание; без заголовка — имя вида', () {
      final faq = parseNoteBlocks('> [!FAQ]- \n> Ответ').single as CalloutBlock;
      expect(faq.kind, CalloutKind.question);
      expect(faq.fold, '-');
      expect(faq.title, isNull);
      expect(faq.shownTitle, 'Faq');
      expect((parseNoteBlocks('> [!tldr]+ Коротко').single as CalloutBlock).kind, CalloutKind.abstract);
      expect((parseNoteBlocks('> [!caution]').single as CalloutBlock).kind, CalloutKind.warning);
      expect((parseNoteBlocks('> [!error]').single as CalloutBlock).kind, CalloutKind.danger);
      expect((parseNoteBlocks('> [!cite]').single as CalloutBlock).kind, CalloutKind.quote);
      // неизвестный вид — как заметка, с его именем
      final own = parseNoteBlocks('> [!рецепт]').single as CalloutBlock;
      expect(own.kind, CalloutKind.note);
      expect(own.shownTitle, 'Рецепт');
    });

    test('выноска в выноске, обычная цитата остаётся цитатой', () {
      final outer = parseNoteBlocks('> [!note] Снаружи\n> текст\n> > [!tip] Внутри\n> > совет').single as CalloutBlock;
      expect(outer.blocks.map((block) => block.runtimeType), [ParagraphBlock, CalloutBlock]);
      expect((outer.blocks.last as CalloutBlock).title, 'Внутри');
      expect(parseNoteBlocks('> просто цитата').single, isA<QuoteBlock>());
    });

    test('галочка внутри выноски переключает свою строку текста', () {
      const body = 'Дела\n> [!todo] На неделю\n> - [ ] позвонить\n> - [x] купить';
      final todo = parseNoteBlocks(body)[1] as CalloutBlock;
      final call = todo.blocks.first as CheckBlock;
      expect(call.line, 2);
      expect(toggleCheckLine(body, call.line), 'Дела\n> [!todo] На неделю\n> - [x] позвонить\n> - [x] купить');
    });

    test('в ленте вместо «[!abstract]» — заголовок выноски, без него — имя вида', () {
      final shown = renderMarkup('> [!abstract] Описание\n> Добро пожаловать', const []);
      expect(shown.text, 'Описание\nДобро пожаловать');
      expect(renderMarkup('> [!tip]', const []).text, 'Tip');
    });
  });

  // тестировщик 23.11: карточка ленты разбирала и верстала весь конспект ради двух строк
  test('начало длинного текста — по границе строки, остальные непустые строки — числом', () {
    final body = List.generate(1000, (index) => index.isEven ? 'строка $index' : '').join('\n');
    final (:head, :restLines) = textHead(body, enough: 100);
    expect(head.length, lessThanOrEqualTo(100));
    expect(body.startsWith('$head\n'), isTrue, reason: 'режется по границе строки');
    int filled(String text) => text.split('\n').where((line) => line.trim().isNotEmpty).length;
    expect(restLines, filled(body) - filled(head));
    expect(textHead('коротко'), (head: 'коротко', restLines: 0));
  });

  test('заголовки всех шести уровней, семь решёток — обычный текст', () {
    final blocks = parseNoteBlocks('# 1\n## 2\n### 3\n#### 4\n##### 5\n###### 6\n####### 7');
    expect([for (final block in blocks.take(6)) (block as HeadingBlock).level], [1, 2, 3, 4, 5, 6]);
    expect(blocks.last, isA<ParagraphBlock>());
  });

  group('цвет текста, фон и маркер, как пишет Obsidian', () {
    test('==маркер== — подсветка без своего цвета', () {
      final pieces = parseInline('купить ==хлеб== сегодня');
      expect(pieces.map((piece) => piece.text).join(), 'купить хлеб сегодня');
      final bread = pieces.firstWhere((piece) => piece.text == 'хлеб');
      expect(bread.highlight, isTrue);
      expect(bread.mark, isNull);
    });

    test('span с цветом: цвет на всех кусках внутри, жирный внутри остаётся жирным', () {
      final pieces = parseInline('<span style="color:#FFA098">а **б**</span> в');
      expect(pieces.map((piece) => piece.text).join(), 'а б в');
      expect(pieces.firstWhere((piece) => piece.text == 'а ').color, 0xFFFFA098);
      final bold = pieces.firstWhere((piece) => piece.text == 'б');
      expect(bold.color, 0xFFFFA098);
      expect(bold.bold, isTrue);
      expect(pieces.last.color, isNull);
    });

    test('mark с фоном, регистр и пробелы в style не мешают, вложенный цвет держится', () {
      final pieces = parseInline('<mark style="Background: #92bfff;">фон <span style="color: #F89EC1">и цвет</span></mark>');
      expect(pieces.map((piece) => piece.text).join(), 'фон и цвет');
      expect(pieces.first.mark, 0xFF92BFFF);
      expect(pieces.last.mark, 0xFF92BFFF);
      expect(pieces.last.color, 0xFFF89EC1);
    });

    test('незакрытый тег и кривой цвет — обычный текст', () {
      expect(parseInline('<span style="color:#FFA098">а').map((piece) => piece.text).join(), '<span style="color:#FFA098">а');
      final odd = parseInline('<span style="color:red">а</span>');
      expect(odd.map((piece) => piece.text).join(), 'а');
      expect(odd.single.color, isNull);
    });
  });

  test('в карточке и подсказках теги цвета и знаки маркера не видны', () {
    expect(renderMarkup('<span style="color:#FFA098">а</span> ==б== <mark style="background:#92BFFF">в</mark>', const []).text, 'а б в');
  });

  group('выравнивание, как пишет Obsidian', () {
    test('абзац <p align> — абзац с выравниванием, разметка внутри цела', () {
      final blocks = parseNoteBlocks('<p align="center">Вылет **в пятницу**</p>');
      final paragraph = blocks.single as ParagraphBlock;
      expect(paragraph.text, 'Вылет **в пятницу**');
      expect(paragraph.align, TableAlign.center);
    });

    test('заголовок <h2 align="right"> — заголовок второго уровня справа', () {
      final heading = parseNoteBlocks('<h2 align="right">План</h2>').single as HeadingBlock;
      expect((heading.level, heading.text, heading.align), (2, 'План', TableAlign.right));
    });

    test('обычные абзац и заголовок — слева', () {
      final blocks = parseNoteBlocks('# А\n\nб');
      expect((blocks.first as HeadingBlock).align, TableAlign.left);
      expect((blocks.last as ParagraphBlock).align, TableAlign.left);
    });

    test('выровненная строка не склеивается с соседним абзацем', () {
      final blocks = parseNoteBlocks('до\n<p align="center">середина</p>\nпосле');
      expect(blocks.map((block) => (block as ParagraphBlock).text), ['до', 'середина', 'после']);
    });
  });

  test('в карточке выровненная строка — без тегов, заголовок остаётся заголовком', () {
    final shown = renderMarkup('<h2 align="center">План</h2>\n<p align="right">текст</p>', const []);
    expect(shown.text, 'План\nтекст');
    expect(shown.styles.first.$3, MarkupStyle.heading);
  });

  group('блок HTML, как в Obsidian', () {
    // титульный лист лабораторной хозяина (College, «Тестирование Swagger Petstore API»)
    const titlePage = '''<div class="a4">
  <div class="header">
    <h2>ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ МОЛДОВЫ</h2>
    <h2>ФАКУЛЬТЕТ ФИЗИКИ И ИНЖЕНЕРИИ</h2>
  </div>
  <div class="center">
    <h1>Работа в классе</h1>
    <h2>Тестирование Swagger Petstore API</h2>
    <h5>Матросов Александр [TI-232]</h5>
  </div>
  <div class="bottom-left">
    <div>Дисциплина:</div>
    <div>“🧪 Тестирование автоматизированных систем”</div>
  </div>
</div>''';

    test('титульный лист — один блок HTML до пустой строки, дальше обычный текст', () {
      final blocks = parseNoteBlocks('$titlePage\n\n\n## Swagger Petstore\n==Swagger Petstore== – это **демо-API**');
      expect(blocks.first, isA<HtmlBlock>());
      expect((blocks.first as HtmlBlock).source, titlePage);
      expect(blocks[1], isA<HeadingBlock>());
      expect(blocks[2], isA<ParagraphBlock>());
    });

    test('строчные теги в начале строки — абзац, а не блок; <p align> — абзац с выравниванием', () {
      expect(parseNoteBlocks('<span style="color:#FFA098">а</span> текст').single, isA<ParagraphBlock>());
      expect(parseNoteBlocks('<mark>а</mark>').single, isA<ParagraphBlock>());
      expect(parseNoteBlocks('<p align="center">а</p>').single, isA<ParagraphBlock>());
    });

    test('таблица и <br> внутри блока остаются блоком; блок внутри кода — код', () {
      expect(parseNoteBlocks('<table>\n<tr><td>1</td></tr>\n</table>').single, isA<HtmlBlock>());
      expect(parseNoteBlocks('```html\n<div>а</div>\n```').single, isA<CodeBlock>());
    });
  });

  test('в карточке блок HTML — текстом без тегов, строки из одних тегов не видны', () {
    final shown = renderMarkup('<div class="a4">\n  <div class="header">\n    <h2>ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ</h2>\n  </div>\n</div>\n\nтекст', const []);
    expect(shown.text, 'ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ\n\nтекст');
  });
}
