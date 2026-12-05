import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/composer/markdown_edit.dart';

TextEditingValue _at(String text, int caret, [int? end]) =>
    TextEditingValue(text: text, selection: TextSelection(baseOffset: caret, extentOffset: end ?? caret));

void main() {
  test('заголовок и чек-лист встают в начало строки с курсором', () {
    final heading = applyMarkdown(_at('Поездка\nпаспорт', 3), MarkdownAction.heading);
    expect(heading.text, '# Поездка\nпаспорт');
    expect(heading.selection.baseOffset, 5);
    final check = applyMarkdown(_at('Поездка\nпаспорт', 12), MarkdownAction.checklist);
    expect(check.text, 'Поездка\n- [ ] паспорт');
  });

  test('жирный оборачивает выделение, без выделения ставит курсор внутрь', () {
    final wrapped = applyMarkdown(_at('вылет в пятницу', 0, 5), MarkdownAction.bold);
    expect(wrapped.text, '**вылет** в пятницу');
    expect((wrapped.selection.start, wrapped.selection.end), (0, 9));
    final empty = applyMarkdown(_at('a ', 2), MarkdownAction.code);
    expect(empty.text, 'a ``');
    expect(empty.selection.baseOffset, 3);
  });

  test('картинки встают на место курсора отдельными строками, курсор — после них', () {
    final middle = insertImageLines(_at('Плитка\nклей', 6), ['a.jpg', 'b.jpg']);
    expect(middle.text, 'Плитка\n![[a.jpg]]\n![[b.jpg]]\nклей');
    expect(middle.selection.baseOffset, 'Плитка\n![[a.jpg]]\n![[b.jpg]]\n'.length);

    // посреди строки — строка разрывается
    expect(insertImageLines(_at('Плиткаклей', 6), ['a.jpg']).text, 'Плитка\n![[a.jpg]]\nклей');
    // в начале пустой строки и в конце текста — без лишних переносов
    expect(insertImageLines(_at('Плитка\n', 7), ['a.jpg']).text, 'Плитка\n![[a.jpg]]\n');
    expect(insertImageLines(_at('', 0), ['a.jpg']).text, '![[a.jpg]]\n');
    // выделенное заменяется
    expect(insertImageLines(_at('Плитка старое клей', 7, 13), ['a.jpg']).text, 'Плитка \n![[a.jpg]]\n клей');
  });

  test('имя вставленного фото: дата и время, без повторов в заметке', () {
    final at = DateTime(2026, 11, 8, 10, 15, 0);
    expect(photoFileName(at, 'jpg', const {}), 'IMG-20261108-101500.jpg');
    expect(photoFileName(at, 'png', const {'img-20261108-101500.png'}), 'IMG-20261108-101500-2.png');
  });

  // Саня 05.12.2026: «нельзя выделить абзацы и сделать из них список, заголовки — только 1 строчка»
  group('значок строки на все выделенные строки', () {
    const three = 'хлеб\nмолоко\nяйца';

    test('список на три строки, повтор снимает', () {
      final listed = applyLineFormat(_at(three, 1, 13), LineFormat.bullets);
      expect(listed.text, '- хлеб\n- молоко\n- яйца');
      expect((listed.selection.start, listed.selection.end), (0, listed.text.length));
      expect(applyLineFormat(listed, LineFormat.bullets).text, three);
    });

    test('нумерованный — 1., 2., 3. по порядку', () {
      expect(applyLineFormat(_at(three, 0, three.length), LineFormat.numbered).text, '1. хлеб\n2. молоко\n3. яйца');
    });

    test('чек-лист заменяет значок списка, а не добавляется к нему', () {
      expect(applyLineFormat(_at('- хлеб\n- молоко', 0, 10), LineFormat.checklist).text, '- [ ] хлеб\n- [ ] молоко');
    });

    test('уровень заголовка меняется, «обычный текст» снимает любой значок', () {
      expect(applyLineFormat(_at('## Поездка', 4), LineFormat.h3).text, '### Поездка');
      expect(applyLineFormat(_at('### Поездка', 4), LineFormat.paragraph).text, 'Поездка');
      expect(applyLineFormat(_at('- [ ] паспорт\n> цитата', 0, 20), LineFormat.paragraph).text, 'паспорт\nцитата');
    });

    test('у части строк уже есть — ставится всем, а не снимается', () {
      expect(applyLineFormat(_at('> а\nб', 0, 5), LineFormat.quote).text, '> а\n> б');
    });

    test('пустые строки и картинки пропускаются', () {
      expect(applyLineFormat(_at('хлеб\n\n![[x.png]]\nяйца', 0, 21), LineFormat.bullets).text, '- хлеб\n\n![[x.png]]\n- яйца');
    });

    test('без выделения — одна строка с курсором', () {
      expect(applyLineFormat(_at(three, 7), LineFormat.h1).text, 'хлеб\n# молоко\nяйца');
    });

    test('какой значок у строки с курсором', () {
      expect(lineFormatAt('a\n#### b', 4), LineFormat.h4);
      expect(lineFormatAt('a\n- [x] b', 4), LineFormat.checklist);
      expect(lineFormatAt('a\nb', 2), LineFormat.paragraph);
    });
  });
}
