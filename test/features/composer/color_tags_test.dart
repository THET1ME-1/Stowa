import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/composer/color_tags.dart';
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
