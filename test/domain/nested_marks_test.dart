import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/item_title.dart';
import 'package:stowa/domain/note_blocks.dart';

/// Тестировщица 17.12.2026 со снимками: цвет, зачёркивание, курсив и жирный разом — в заметке
/// видны «_**рпрарп**_», в ленте — голый «<span style=…>».
void main() {
  const line = '<span style="color:#FFA098">~~_**рпрарп**_~~</span>';

  test('вложенная разметка: курсив с жирным внутри зачёркивания и цвета', () {
    final pieces = parseInline(line).where((piece) => piece.text.isNotEmpty).toList();
    expect(pieces.map((piece) => piece.text).join(), 'рпрарп');
    final piece = pieces.single;
    expect((piece.bold, piece.italic, piece.strike, piece.color), (true, true, true, 0xFFFFA098));
  });

  test('жирный курсив обоими способами и курсив внутри жирного', () {
    for (final text in ['_**слово**_', '**_слово_**', '***слово***', '*__слово__*']) {
      final pieces = parseInline(text).where((piece) => piece.text.isNotEmpty).toList();
      expect(pieces.map((piece) => piece.text).join(), 'слово', reason: text);
      expect((pieces.single.bold, pieces.single.italic), (true, true), reason: text);
    }
    final mixed = parseInline('**жирный _и курсив_ тут**');
    expect(mixed.map((piece) => piece.text).join(), 'жирный и курсив тут');
    expect(mixed.every((piece) => piece.bold), isTrue);
    expect(mixed.where((piece) => piece.italic).map((piece) => piece.text).join(), 'и курсив');
  });

  test('выдержка карточки и подсказка — без значков разметки и тегов', () {
    final shown = renderMarkup(line, const []);
    expect(shown.text, 'рпрарп');
    final kinds = shown.styles.map((style) => style.$3).toSet();
    expect(kinds, containsAll({MarkupStyle.bold, MarkupStyle.italic, MarkupStyle.strike}));
  });

  test('заголовок из такой строки — само слово', () {
    expect(titleFor(line), 'Рпрарп');
    expect(titleFor('==<span style="color:#F7A974">не ~~зачёркнуто~~</span>=='), 'Не зачёркнуто');
  });
}
