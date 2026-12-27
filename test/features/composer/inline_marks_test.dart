import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/composer/color_tags.dart';
import 'package:stowa/features/composer/inline_marks.dart';
import 'package:stowa/features/composer/markdown_edit.dart';
import 'package:stowa/features/item/markdown_controller.dart';

// Тестировщик 27.12.2026 нажал подряд кнопки панели на пустом месте: `# ==~~_****_~~==`
void main() {
  /// Курсор или выделение показаны знаками «|».
  TextEditingValue at(String shown) {
    final from = shown.indexOf('|'), to = shown.lastIndexOf('|');
    return TextEditingValue(text: shown.replaceAll('|', ''), selection: TextSelection(baseOffset: from, extentOffset: from == to ? from : to - 1));
  }

  String shown(TextEditingValue value) {
    final (from, to) = (value.selection.start, value.selection.end);
    final text = value.text.replaceRange(to, to, '|');
    return from == to ? text : text.replaceRange(from, from, '|');
  }

  TextEditingValue rules(TextEditingValue old, TextEditingValue next) {
    for (final rule in [guardColorTags, continueLists, keepMarks, tidyColorLines]) {
      next = rule(old, next);
    }
    return next;
  }

  TextEditingValue enter(TextEditingValue old) {
    final caret = old.selection.baseOffset;
    return rules(old, TextEditingValue(text: old.text.replaceRange(caret, caret, '\n'), selection: TextSelection.collapsed(offset: caret + 1)));
  }

  TextEditingValue backspace(TextEditingValue old) {
    final caret = old.selection.baseOffset;
    return rules(old, TextEditingValue(text: old.text.replaceRange(caret - 1, caret, ''), selection: TextSelection.collapsed(offset: caret - 1)));
  }

  const b = MarkdownAction.bold, i = MarkdownAction.italic, s = MarkdownAction.strike;

  group('кнопка включает и выключает', () {
    test('на пустом месте: второе нажатие снимает, порядок не важен', () {
      var value = applyMarkdown(applyMarkdown(applyMarkdown(at('|'), s), i), b);
      expect(shown(value), '~~_**|**_~~');
      expect(activeMarks(value), {s, i, b});
      value = applyMarkdown(value, i);
      expect(shown(value), '~~**|**~~');
      value = applyMarkdown(applyMarkdown(value, s), b);
      expect(shown(value), '|');
      expect(activeMarks(value), isEmpty);
    });

    test('курсор внутри слова и выделенное слово', () {
      expect(shown(applyMarkdown(at('а **сло|во** б'), b)), 'а сло|во б');
      expect(shown(applyMarkdown(at('_**сло|во**_'), i)), '**сло|во**');
      final wrapped = applyMarkdown(at('|вылет| в пятницу'), b);
      expect(shown(wrapped), '|**вылет**| в пятницу');
      expect(shown(applyMarkdown(wrapped, b)), '|вылет| в пятницу');
    });

    test('несколько строк: знаки у каждой, значки списка снаружи, повтор снимает', () {
      final value = applyMarkdown(at('|- раз\n\n- два|'), b);
      expect(value.text, '- **раз**\n\n- **два**');
      expect(applyMarkdown(value, b).text, '- раз\n\n- два');
    });
  });

  group('Enter и Backspace', () {
    test('Enter внутри и в конце: строки оформлены обе, новая пишется так же', () {
      expect(shown(enter(at('**сло|во**'))), '**сло**\n**|во**');
      expect(shown(enter(at('а ~~_слово|_~~'))), 'а ~~_слово_~~\n~~_|_~~');
      expect(shown(enter(at('- **раз|**'))), '- **раз**\n- **|**');
      expect(shown(enter(at('==сло|во=='))), '==сло==\n==|во==');
      expect(shown(enter(at('==слово|=='))), '==слово==\n<mark>|</mark>');
    });

    test('Enter в пустой паре: строка пустая, оформление уходит вниз', () {
      expect(shown(enter(at('**|**'))), '\n**|**');
    });

    test('код и формула на новую строку не продолжаются', () {
      expect(shown(enter(at('`код|`'))), '`код`\n|');
    });

    test('жирный вокруг цвета и цвет вокруг жирного', () {
      const open = '<span style="color:#E1D569">';
      expect(shown(enter(at('$open**сло|во**</span>'))), '$open**сло**</span>\n$open**|во**</span>');
    });

    test('Backspace в пустой паре снимает её целиком; склеенные строки — одно слово', () {
      expect(shown(backspace(at('а ~~**|**~~'))), 'а |');
      expect(shown(backspace(at('**при**\n|**вет**'))), '**при|вет**');
      expect(shown(backspace(at('сло|во')).copyWith()), 'сл|во');
    });
  });

  group('поле', () {
    test('курсор ушёл из пустой пары — знаков не осталось', () {
      final field = MarkdownController(text: 'раз ')..value = at('раз ~~**|**~~');
      field.selection = const TextSelection.collapsed(offset: 1);
      expect(field.text, 'раз ');
      expect(field.selection.baseOffset, 1);
      field.dispose();
    });

    test('место для подписи «____» остаётся', () {
      final field = MarkdownController()..value = at('Имя __|__');
      field.selection = const TextSelection.collapsed(offset: 0);
      expect(field.text, 'Имя ____');
      field.dispose();
    });

    testWidgets('знаков пустой пары не видно, остальной текст как был', (tester) async {
      final field = MarkdownController()..value = at('**раз** ~~_**|**_~~ два');
      addTearDown(field.dispose);
      late TextSpan drawn;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              drawn = field.buildTextSpan(context: context, withComposing: false);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(drawn.toPlainText(), field.text);
      final visible = [for (final span in drawn.children!) if ((span.style?.fontSize ?? 16) > 1) (span as TextSpan).text].join();
      expect(visible, 'раз  два');
    });
  });
}
