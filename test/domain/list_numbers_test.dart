import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/list_numbers.dart';

void main() {
  // правка от [before] к [after], курсор в [caret] нового текста (по умолчанию — в конце)
  TextEditingValue edit(String before, String after, {int? caret}) => renumberLists(
    TextEditingValue(text: before, selection: TextSelection.collapsed(offset: before.length)),
    TextEditingValue(text: after, selection: TextSelection.collapsed(offset: caret ?? after.length)),
  );

  test('удалили пункт посередине — номера идут подряд', () {
    expect(edit('1. хлеб\n2. молоко\n3. сыр', '1. хлеб\n3. сыр').text, '1. хлеб\n2. сыр');
  });

  test('удалили первый пункт — следующий становится первым', () {
    expect(edit('1. хлеб\n2. молоко\n3. сыр', '2. молоко\n3. сыр').text, '1. молоко\n2. сыр');
  });

  test('удалили последний пункт — остальные не трогаются', () {
    const before = '1. хлеб\n2. молоко\n3. сыр';
    expect(edit(before, '1. хлеб\n2. молоко').text, '1. хлеб\n2. молоко');
  });

  test('Enter посреди списка вставил пункт — следующие сдвигаются', () {
    // continueLists уже поставил «2. » на новой строке
    expect(edit('1. хлеб\n2. сыр', '1. хлеб\n2. \n2. сыр', caret: 11).text, '1. хлеб\n2. \n3. сыр');
  });

  test('стёрли перенос и склеили строки — номера после склейки подряд', () {
    expect(edit('1. а\n2. б\n3. в\n4. г', '1. а\n2. б3. в\n4. г').text, '1. а\n2. б3. в\n3. г');
  });

  test('список, начатый не с единицы, продолжает своё начало', () {
    expect(edit('5. а\n6. б\n7. в', '5. а\n7. в').text, '5. а\n6. в');
    expect(edit('5. а\n6. б\n7. в', '6. б\n7. в').text, '5. б\n6. в');
  });

  test('скобка после номера остаётся скобкой', () {
    expect(edit('1) а\n2) б\n3) в', '1) а\n3) в').text, '1) а\n2) в');
  });

  test('вложенный пункт с отступом — свой список, внешний идёт подряд', () {
    const before = '1. а\n   1. x\n   2. y\n2. б\n3. в';
    expect(edit(before, '1. а\n   1. x\n   2. y\n3. в').text, '1. а\n   1. x\n   2. y\n2. в');
    expect(edit(before, '1. а\n   2. y\n2. б\n3. в').text, '1. а\n   1. y\n2. б\n3. в');
  });

  test('пустая строка делит списки: второй не продолжает первый', () {
    const before = '1. а\n2. б\n\n1. в\n2. г';
    expect(edit(before, '1. а\n\n1. в\n2. г').text, '1. а\n\n1. в\n2. г');
  });

  test('обычный абзац между пунктами делит списки', () {
    expect(edit('1. а\n2. б\nтекст\n3. в\n4. г', '1. а\nтекст\n3. в\n4. г').text, '1. а\nтекст\n3. в\n4. г');
  });

  test('правка без переноса строки номера не трогает', () {
    // человек сам набирает «3» вместо «2» — его выбор
    expect(edit('1. а\n2. б', '1. а\n3. б', caret: 6).text, '1. а\n3. б');
    expect(edit('1. а\n2. б', '1. а\n2. бв').text, '1. а\n2. бв');
  });

  test('список, которого правка не касалась, не трогается', () {
    const before = '1. а\n1. б\n\nстрока\nещё';
    expect(edit(before, '1. а\n1. б\n\nстрока').text, '1. а\n1. б\n\nстрока');
  });

  test('номера внутри блока кода не трогаются', () {
    const before = '```\n1. а\n2. б\n3. в\n```';
    expect(edit(before, '```\n1. а\n3. в\n```').text, '```\n1. а\n3. в\n```');
  });

  test('курсор остаётся у своей буквы, когда номер стал короче или длиннее', () {
    final items = [for (var index = 1; index <= 11; index++) '$index. п$index'];
    final before = items.join('\n');
    // удалили «1. п1»: «10. п10» становится «9. п10», курсор в конце текста уезжает на два знака
    final after = items.skip(1).join('\n');
    final result = edit(before, after, caret: after.length);
    expect(result.text, [for (var index = 2; index <= 11; index++) '${index - 1}. п$index'].join('\n'));
    expect(result.selection.baseOffset, result.text.length);
    // курсор в начале текста стоит на месте
    expect(edit(before, after, caret: 0).selection.baseOffset, 0);
  });

  test('первый пункт стёрли по буквам, потом перенос — список снова с единицы', () {
    // так стирают на телефоне: Backspace с конца строки, потом склейка с пустой строкой
    var text = '1. хлеб\n2. молоко\n3. сыр';
    TextEditingValue back(String value, int caret) => TextEditingValue(text: value.replaceRange(caret - 1, caret, ''), selection: TextSelection.collapsed(offset: caret - 1));
    for (var caret = '1. хлеб'.length; caret > 0; caret--) {
      text = renumberLists(TextEditingValue(text: text, selection: TextSelection.collapsed(offset: caret)), back(text, caret)).text;
    }
    // строка опустела; ниже номера уже с единицы
    expect(text, '\n1. молоко\n2. сыр');
    text = renumberLists(TextEditingValue(text: text, selection: const TextSelection.collapsed(offset: 1)), back(text, 1)).text;
    expect(text, '1. молоко\n2. сыр');
  });

  test('убрали номер у пункта — ниже номера продолжают с него; вернули номер — список целый', () {
    // «2. » стёрли: строка стала продолжением, список ниже начинается с её номера
    expect(edit('1. а\n2. б\n3. в', '1. а\n2.б\n3. в', caret: 7).text, '1. а\n2.б\n2. в');
    // снова поставили пробел — пункт вернулся, номера подряд
    expect(edit('1. а\n2.б\n2. в', '1. а\n2. б\n2. в', caret: 8).text, '1. а\n2. б\n3. в');
  });

  test('номер в блоке кода стёрли — список ниже кода не трогается', () {
    const before = '```\n1. а\n```\n2. б';
    expect(edit(before, '```\n1.а\n```\n2. б', caret: 6).text, '```\n1.а\n```\n2. б');
  });

  test('без правки текст возвращается как был', () {
    const value = TextEditingValue(text: '1. а\n3. б', selection: TextSelection.collapsed(offset: 2));
    expect(renumberLists(value, value), value);
  });
}
