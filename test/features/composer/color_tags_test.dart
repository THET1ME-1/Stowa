import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/color_lines.dart';
import 'package:stowa/domain/note_blocks.dart';
import 'package:stowa/features/composer/color_tags.dart';
import 'package:stowa/features/composer/inline_marks.dart';
import 'package:stowa/features/composer/line_controller.dart';
import 'package:stowa/features/composer/markdown_edit.dart';

// Тестировщики 22.12.2026: выбрали цвет — вместо слова в строке `<span style="color:#FF66BA">прив</span>`,
// и кусок тега подсвечен
const _open = '<span style="color:#FF66BA">', _close = '</span>';

TextEditingValue _at(String text, int caret) => TextEditingValue(text: text, selection: TextSelection.collapsed(offset: caret));

void main() {
  const text = 'а $_openприв$_close б';
  final inside = text.indexOf('прив'), after = inside + 4, past = after + _close.length;
  TextEditingValue backspace(String text, int caret) => guardColorTags(_at(text, caret), _at(text.replaceRange(caret - 1, caret, ''), caret - 1));

  test('стирание у края цветного слова убирает букву, а не кусок тега', () {
    // курсор за закрывающим тегом: уходит последняя буква слова
    expect(backspace(text, past).text, 'а $_openпри$_close б');
    // курсор перед первой буквой: уходит то, что стоит до цвета
    final before = backspace(text, inside);
    expect(before.text, 'а$_openприв$_close б');
    expect(before.selection.baseOffset, inside - 1);
    // в самом начале стирать нечего
    expect(backspace('$_openприв$_close', _open.length).text, '$_openприв$_close');
  });

  test('стёрли последнюю букву — тегов не остаётся', () {
    final next = backspace('а $_openп$_close б', 'а $_openп'.length);
    expect(next.text, 'а  б');
    expect(next.selection.baseOffset, 2);
  });

  // тестировщица 24.12.2026: «выделяешь и хочешь начать с новой строки — появляется это» (теги)
  group('Enter посреди цвета', () {
    const mark = '<mark style="background:#BCB1FF">', markEnd = '</mark>';
    TextEditingValue enter(String text, int caret) {
      final old = _at(text, caret);
      var next = _at(text.replaceRange(caret, caret, '\n'), caret + 1);
      for (final rule in [guardColorTags, continueLists, keepMarks, tidyColorLines]) {
        next = rule(old, next);
      }
      return next;
    }

    // курсор показан как «|»
    String shown(TextEditingValue value) => value.text.replaceRange(value.selection.baseOffset, value.selection.baseOffset, '|');

    test('в конце слова: слово цветное, новая строка пишется тем же цветом', () {
      for (final (open, close) in [(_open, _close), (mark, markEnd)]) {
        expect(shown(enter('$openитого$close', open.length + 5)), '$openитого$close\n$open|$close');
      }
    });

    test('посреди и в начале слова', () {
      expect(shown(enter('а $_openпривет$_close б', 'а $_openпри'.length)), 'а $_openпри$_close\n$_open|вет$_close б');
      expect(shown(enter('$_openслово$_close', _open.length)), '\n$_open|слово$_close');
    });

    // снимок хозяина 27.12.2026: «Пример текста», перенос после «тек»
    test('часть покрашенного слова на новой строке', () {
      const open = '<span style="color:#E1D569">';
      expect(shown(enter('Пример $open' 'текста$_close', 'Пример '.length + open.length + 3)), 'Пример $open' 'тек$_close\n$open|ста$_close');
    });

    test('второй Enter оставляет пустую строку без тегов', () {
      final once = enter('$_openитого$_close', _open.length + 5);
      expect(shown(enter(once.text, once.selection.baseOffset)), '$_openитого$_close\n\n$_open|$_close');
    });

    test('список: значок снаружи цвета; Enter на пустом пункте выходит из списка', () {
      final next = enter('- $_openмолоко$_close', '- $_openмолоко'.length);
      expect(shown(next), '- $_openмолоко$_close\n- $_open|$_close');
      expect(shown(enter(next.text, next.selection.baseOffset)), '- $_openмолоко$_close\n$_open|$_close');
      expect(shown(enter('1. $_openа$_close', '1. $_openа'.length)), '1. $_openа$_close\n2. $_open|$_close');
    });

    test('цвет внутри маркера и маркер без цвета', () {
      expect(shown(enter('$mark$_openслово$_close$markEnd', '$mark$_openсло'.length)), '$mark$_openсло$_close$markEnd\n$mark$_open|во$_close$markEnd');
      expect(shown(enter('==слово==', 7)), '==слово==\n<mark>|</mark>');
    });

    test('строку склеили обратно — цвет снова один', () {
      final next = enter('$_openпривет$_close', '$_openпри'.length);
      final caret = next.selection.baseOffset;
      // стирание у начала цветного слова: клавиатура трогает невидимый тег
      final old = _at(next.text, caret);
      final back = tidyColorLines(old, guardColorTags(old, _at(next.text.replaceRange(caret - 1, caret, ''), caret - 1)));
      expect(shown(back), '$_openпри|вет$_close');
    });

    test('Enter вне цвета и в блоке кода текст не трогает', () {
      expect(shown(enter('$_openслово$_close', '$_openслово$_close'.length)), '$_openслово$_close\n|');
      const code = '```html\n<span style="color:#FF66BA">ab</span>\n```';
      expect(shown(enter(code, code.indexOf('b<'))), code.replaceFirst('ab', 'a\n|b'));
    });
  });

  test('цвет на несколько выделенных строк ложится на каждую, значки списка снаружи', () {
    const text = '- раз\n\n- два';
    final next = applyTextColor(const TextEditingValue(text: text, selection: TextSelection(baseOffset: 0, extentOffset: text.length)), const Color(0xFFFF66BA));
    expect(next.text, '- $_openраз$_close\n\n- $_openдва$_close');
    expect(applyTextColor(next, null).text, text);
  });

  test('порванный раньше цвет читается: теги не видны, строк столько же', () {
    const broken = '$_openитого\nрамо$_close\n- [ ] дело';
    final blocks = parseNoteBlocks(broken);
    expect((blocks.first as ParagraphBlock).text, '$_openитого$_close\n$_openрамо$_close');
    expect(splitColorLines(broken).$1.split('\n'), hasLength(3));
    expect(withoutEmptyColors('$_openитого$_close\n$_open$_close'), '$_openитого$_close\n');
  });

  test('эмодзи в цвете стирается целиком', () {
    const smile = '$_open👍🏽$_close';
    expect(backspace('а$smile', 'а$smile'.length).text, 'а');
  });

  test('стёрли выделение, задевшее один тег, — цвет остатка цел; задело оба — цвета нет', () {
    TextEditingValue cut(int from, int to, [String insert = '']) => guardColorTags(
      TextEditingValue(text: text, selection: TextSelection(baseOffset: from, extentOffset: to)),
      _at(text.replaceRange(from, to, insert), from + insert.length),
    );
    expect(cut(0, inside + 2).text, '$_openив$_close б');
    expect(cut(inside + 2, text.length).text, 'а $_openпр$_close');
    expect(cut(0, text.length).text, '');
    expect(cut(2, past, 'слово').text, 'а слово б');
  });

  test('курсор внутрь тега не попадает, в обе стороны', () {
    TextEditingValue move(int from, int to) => outOfColorTags(_at(text, from), _at(text, to));
    expect(move(2, 3).selection.baseOffset, inside);
    expect(move(inside, inside - 1).selection.baseOffset, 2);
    expect(move(after, after + 1).selection.baseOffset, past);
    expect(move(past, past - 1).selection.baseOffset, after);
    final wide = outOfColorTags(_at(text, 0), TextEditingValue(text: text, selection: TextSelection(baseOffset: 5, extentOffset: after + 3)));
    expect((wide.selection.start, wide.selection.end), (2, past));
  });

  test('обычный текст и правка внутри слова проходят как есть', () {
    final typed = _at(text.replaceRange(after, after, 'ет'), after + 2);
    expect(guardColorTags(_at(text, after), typed), typed);
    expect(guardColorTags(_at('5 < 6', 5), _at('5 < ', 4)).text, '5 < ');
  });

  testWidgets('в строке теги не видны и при курсоре в слове, а #код цвета не выглядит тегом', (tester) async {
    final line = LineController();
    addTearDown(line.dispose);
    late TextSpan drawn;
    Future<void> draw() => tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) {
        drawn = line.buildTextSpan(context: context, withComposing: false);
        return const SizedBox();
      }),
    ));
    String seen({bool Function(TextStyle? style)? where}) {
      final out = StringBuffer();
      drawn.visitChildren((span) {
        if (span is TextSpan && span.text != null && span.style?.color != Colors.transparent && (where == null || where(span.style))) out.write(span.text);
        return true;
      });
      return out.toString();
    }

    line.value = applyTextColor(const TextEditingValue(text: 'прив', selection: TextSelection(baseOffset: 0, extentOffset: 4)), const Color(0xFFFF66BA));
    line.selection = TextSelection.collapsed(offset: line.text.indexOf(_close));
    await draw();
    expect(seen(), 'прив');
    expect(seen(where: (style) => style?.backgroundColor != null), isEmpty);

    // набираемый тег подсвечен, как прежде
    line.value = _at('масло #ма', 9);
    await draw();
    expect(seen(where: (style) => style?.backgroundColor != null), '#ма');
  });
}
