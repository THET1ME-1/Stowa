import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/theme/tokens.dart';
import 'package:stowa/features/composer/markdown_edit.dart' show continueLists;
import 'package:stowa/features/item/markdown_controller.dart';

void main() {
  const source = '## План\nЭто **важно** и _тихо_\n- [x] сделано\n- пункт\n> цитата';

  // все куски по порядку, с их стилями
  List<TextSpan> flat(InlineSpan span) => [
    if (span is TextSpan && span.text != null) span,
    if (span is TextSpan) for (final child in span.children ?? const <InlineSpan>[]) ...flat(child),
  ];

  Future<List<TextSpan>> spans(WidgetTester tester) async {
    late List<TextSpan> result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            result = flat(MarkdownController(text: source).buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false));
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  TextEditingValue enter(String before) {
    final old = TextEditingValue(text: before, selection: TextSelection.collapsed(offset: before.length));
    final typed = TextEditingValue(text: '$before\n', selection: TextSelection.collapsed(offset: before.length + 1));
    return continueLists(old, typed);
  }

  // тестировщица 17.12.2026: цвет, зачёркивание, курсив и жирный разом — в поле видны «_****_»
  testWidgets('вложенная разметка в поле: слово сразу жирное, курсивом и зачёркнутое', (tester) async {
    late List<TextSpan> result;
    const nested = '<span style="color:#FFA098">~~_**рпрарп**_~~</span>';
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            result = flat(MarkdownController(text: nested).buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false));
            return const SizedBox();
          },
        ),
      ),
    );
    expect(result.map((span) => span.text).join(), nested);
    final word = result.singleWhere((span) => span.text == 'рпрарп').style!;
    expect(word.fontWeight, FontWeight.w700);
    expect(word.fontStyle, FontStyle.italic);
    expect(word.decoration, TextDecoration.lineThrough);
    expect(word.color, isNot(isNull));
  });

  test('Enter в конце пункта начинает следующий такой же', () {
    expect(enter('- [ ] паспорт').text, '- [ ] паспорт\n- [ ] ');
    expect(enter('- [x] билеты').text, '- [x] билеты\n- [ ] ');
    expect(enter('- хлеб').text, '- хлеб\n- ');
    expect(enter('1. первое').text, '1. первое\n2. ');
    expect(enter('- [ ] паспорт').selection.baseOffset, '- [ ] паспорт\n- [ ] '.length);
  });

  test('Enter на пустом пункте выходит из списка', () {
    expect(enter('- хлеб\n- ').text, '- хлеб\n');
    expect(enter('- [ ] ').text, '');
  });

  test('обычная строка и вставка текста не трогаются', () {
    expect(enter('просто строка').text, 'просто строка\n');
    const old = TextEditingValue(text: '- а', selection: TextSelection.collapsed(offset: 3));
    const pasted = TextEditingValue(text: '- а\nб\nв', selection: TextSelection.collapsed(offset: 7));
    expect(continueLists(old, pasted).text, '- а\nб\nв');
  });

  testWidgets('текст в поле тот же до буквы, меняется только вид', (tester) async {
    expect((await spans(tester)).map((span) => span.text).join(), source);
  });

  // Саня 05.12.2026: «зачем он показывает то, что не должно быть показано… ставлю H1 — зачем
  // это ставится?» — значки видны, только пока курсор в этом месте, как в Obsidian
  testWidgets('курсора нет: значки спрятаны, жирное жирным, заголовок крупно; значки списков видны', (tester) async {
    final all = await spans(tester);
    TextSpan piece(String text) => all.firstWhere((span) => span.text == text);
    expect(piece('**').style!.fontSize, lessThan(1));
    expect(piece('_').style!.fontSize, lessThan(1));
    expect(piece('## ').style!.fontSize, lessThan(1));
    expect(piece('важно').style!.fontWeight, FontWeight.w700);
    expect(piece('тихо').style!.fontStyle, FontStyle.italic);
    expect(piece('План').style!.fontWeight, FontWeight.w700);
    expect(piece('План').style!.fontSize, 20, reason: 'заголовок второго уровня — размер чтения');
    expect(piece('- [x] ').style!.color, Tokens.muted);
    expect(piece('- [x] ').style!.fontSize, isNull, reason: 'галочка видна всегда');
    expect(piece('- ').style!.fontSize, isNull);
    expect(piece('сделано').style!.decoration, TextDecoration.lineThrough);
  });

  group('значки у курсора', () {
    Future<List<TextSpan>> at(WidgetTester tester, int caret) async {
      late List<TextSpan> result;
      final controller = MarkdownController(text: source)..selection = TextSelection.collapsed(offset: caret);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              result = flat(controller.buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false));
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('курсор внутри жирного — его звёздочки видны приглушённо, курсив в той же строке спрятан', (tester) async {
      final all = await at(tester, source.indexOf('важно') + 2);
      expect(all.map((span) => span.text).join(), source);
      final stars = all.where((span) => span.text == '**').toList();
      expect(stars, hasLength(2));
      for (final star in stars) {
        expect(star.style!.fontSize, isNull);
        expect(star.style!.color, Tokens.muted);
      }
      expect(all.firstWhere((span) => span.text == '_').style!.fontSize, lessThan(1));
    });

    testWidgets('курсор сразу за закрывающими звёздочками — они видны: видно, куда ляжет буква', (tester) async {
      final all = await at(tester, source.indexOf('**', source.indexOf('важно')) + 2);
      expect(all.where((span) => span.text == '**').every((span) => span.style!.fontSize == null), isTrue);
    });

    testWidgets('курсор в строке заголовка — решётки видны', (tester) async {
      final all = await at(tester, 4);
      expect(all.firstWhere((span) => span.text == '## ').style!.fontSize, isNull);
      expect(all.firstWhere((span) => span.text == '## ').style!.color, Tokens.muted);
    });
  });

  group('ссылка [[…]] как в Obsidian', () {
    const text = 'См. [[План отпуска|план]] сегодня';

    Future<List<TextSpan>> at(WidgetTester tester, int caret) async {
      late List<TextSpan> result;
      final controller = MarkdownController(text: text)..selection = TextSelection.collapsed(offset: caret);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              result = flat(controller.buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false));
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('курсор снаружи: скобки и название спрятаны, подпись — ссылкой', (tester) async {
      final spans = await at(tester, text.length);
      expect(spans.map((span) => span.text).join(), text, reason: 'текст в поле тот же до буквы');
      final hidden = spans.firstWhere((span) => span.text == '[[План отпуска|');
      expect(hidden.style!.fontSize, lessThan(1));
      expect(spans.firstWhere((span) => span.text == ']]').style!.fontSize, lessThan(1));
      expect(spans.firstWhere((span) => span.text == 'план').style!.decoration, TextDecoration.underline);
    });

    testWidgets('курсор внутри: скобки видны приглушённо', (tester) async {
      final spans = await at(tester, 8);
      final open = spans.firstWhere((span) => span.text == '[[План отпуска|');
      expect(open.style!.fontSize, isNull);
      expect(open.style!.color, Tokens.muted);
    });
  });

  // тестировщик 23.11: «лагает» — разметка всех строк считалась на каждую букву
  testWidgets('буква в строке: остальные строки берутся готовыми, ссылка у курсора открыта', (tester) async {
    final controller = MarkdownController(text: '## План\nСм. [[Ремонт]] тут\nтретья **строка**')..selection = const TextSelection.collapsed(offset: 2);
    addTearDown(controller.dispose);
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (inner) {
      context = inner;
      return const SizedBox();
    })));
    List<InlineSpan> children() => controller.buildTextSpan(context: context, withComposing: false).children!;
    final before = children();
    // буква в первой строке: третья строка — те же куски, а не новые
    controller.value = const TextEditingValue(text: '## Планы\nСм. [[Ремонт]] тут\nтретья **строка**', selection: TextSelection.collapsed(offset: 8));
    final after = children();
    expect(identical(after.last, before.last), isTrue);
    // курсор в строке со ссылкой — скобки видны (не крошечные), ушёл — снова спрятаны
    String? hiddenBrackets(List<InlineSpan> spans) => [
      for (final span in spans)
        if (span is TextSpan && span.text == '[[') span.style?.fontSize == 0.01 ? 'спрятаны' : 'видны',
    ].single;
    expect(hiddenBrackets(after), 'спрятаны');
    controller.selection = const TextSelection.collapsed(offset: 15);
    expect(hiddenBrackets(children()), 'видны');
    controller.selection = const TextSelection.collapsed(offset: 2);
    expect(hiddenBrackets(children()), 'спрятаны');
  });

  group('цвет и маркер в правке', () {
    const colored = 'а <span style="color:#FFA098">цвет</span> и ==маркер== и <mark style="background:#92BFFF">фон</mark>';

    Future<List<TextSpan>> at(WidgetTester tester, int caret) async {
      late List<TextSpan> result;
      final controller = MarkdownController(text: colored)..selection = TextSelection.collapsed(offset: caret);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              result = flat(controller.buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false));
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('курсор снаружи: теги и знаки спрятаны, текст цветной, маркер с подложкой', (tester) async {
      final all = await at(tester, 0);
      expect(all.map((span) => span.text).join(), colored);
      expect(all.firstWhere((span) => span.text == '<span style="color:#FFA098">').style!.fontSize, lessThan(1));
      expect(all.firstWhere((span) => span.text == '</span>').style!.fontSize, lessThan(1));
      expect(all.firstWhere((span) => span.text == 'цвет').style!.color, const Color(0xFFFFA098), reason: 'пастель на графите читается как есть');
      expect(all.firstWhere((span) => span.text == '==').style!.fontSize, lessThan(1));
      expect(all.firstWhere((span) => span.text == 'маркер').style!.backgroundColor, isNotNull);
      expect(all.firstWhere((span) => span.text == 'фон').style!.backgroundColor, isNotNull);
    });

    // до 22.12.2026 теги тут были видны: тестировщики приняли `<span style=…>` за поломку
    testWidgets('курсор внутри цветного куска — теги всё равно спрятаны', (tester) async {
      final all = await at(tester, colored.indexOf('цвет') + 1);
      final open = all.firstWhere((span) => span.text == '<span style="color:#FFA098">');
      expect(open.style!.fontSize, lessThan(1));
    });
  });
}
