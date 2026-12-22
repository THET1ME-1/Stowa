import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/note_edit.dart';

void main() {
  group('кусок текста меняется, только если он в заметке один', () {
    test('найденное заменяется, остальное не тронуто', () {
      expect(changeText('- [ ] молоко\n- [ ] хлеб', const TextChange('- [ ] молоко', '- [x] молоко')), '- [x] молоко\n- [ ] хлеб');
    });

    test('куска нет — null, заметка не меняется', () {
      expect(changeText('хлеб', const TextChange('молоко', 'кефир')), isNull);
      expect(changeText('хлеб', const TextChange('  ', 'кефир')), isNull);
    });

    test('кусков несколько — берётся строка целиком, иначе отказ', () {
      expect(changeText('кокосовое молоко\nмолоко\nмолоко в кофе', const TextChange('молоко', 'кефир')), 'кокосовое молоко\nкефир\nмолоко в кофе');
      expect(changeText('молоко и молоко', const TextChange('молоко', 'кефир')), isNull);
    });

    test('«везде» меняет все', () {
      expect(changeText('Федя и Федя', const TextChange('Федя', 'Саня', everywhere: true)), 'Саня и Саня');
    });

    test('пробелы по краям и неразрывный пробел не мешают узнать кусок', () {
      expect(changeText('вес 84\u00a0кг', const TextChange('вес 84 кг\n', 'вес 83 кг')), 'вес 83 кг');
    });

    test('стёртая строка уходит вместе с переносом', () {
      expect(changeText('- [ ] молоко\n- [ ] хлеб\n- [ ] сыр', const TextChange('- [ ] хлеб', '')), '- [ ] молоко\n- [ ] сыр');
      expect(changeText('- [ ] молоко\n- [ ] хлеб', const TextChange('- [ ] хлеб', '')), '- [ ] молоко');
      expect(changeText('хлеб\nсыр', const TextChange('хлеб', '')), 'сыр');
      expect(changeText('хлеб белый', const TextChange(' белый', '')), 'хлеб');
    });
  });

  group('дописанное', () {
    test('пункт к списку — следующей строкой, текст — новым абзацем', () {
      expect(appendText('- [ ] молоко', '- [ ] сыр'), '- [ ] молоко\n- [ ] сыр');
      expect(appendText('1. раз\n', '2. два'), '1. раз\n2. два');
      expect(appendText('Мысль', 'Ещё мысль'), 'Мысль\n\nЕщё мысль');
      expect(appendText('', 'Первая'), 'Первая');
    });
  });

  group('новый текст целиком', () {
    test('графики и вложения, забытые моделью, остаются', () {
      const chart = '```mermaid\n%% stowa: {"kind":"line","of":"weight"}\n```';
      final after = keepBlocks('$chart\n\nДлинный текст\n\n![[IMG-1.jpg]]', 'Коротко');
      expect(after, 'Коротко\n\n$chart\n\n![[IMG-1.jpg]]');
      expect(keepBlocks('$chart\n\nТекст', '$chart\n\nКоротко'), '$chart\n\nКоротко');
    });
  });

  group('заголовок', () {
    test('сделанный из первой строки идёт за ней, свой остаётся', () {
      expect(titleAfter(title: 'Купить молоко', before: 'Купить молоко\nи хлеб', after: 'Купить кефир\nи хлеб'), 'Купить кефир');
      expect(titleAfter(title: 'Покупки', before: '- [ ] молоко', after: '- [ ] кефир'), 'Покупки');
      expect(titleAfter(title: 'Покупки', before: 'Покупки', after: ''), 'Покупки');
    });
  });

  group('длинная заметка уходит модели куском', () {
    test('короткая — целиком', () {
      final shown = excerptFor('коротко', const {'коротк'}, 100);
      expect(shown.text, 'коротко');
      expect(shown.whole, isTrue);
    });

    test('начало и строки вокруг найденного слова, пропуски помечены', () {
      final lines = [for (var index = 0; index < 400; index++) index == 300 ? '- [ ] пармезан' : '- [ ] пункт $index'];
      final shown = excerptFor(lines.join('\n'), const {'пармезан'}, 1500);
      expect(shown.whole, isFalse);
      expect(shown.text, contains('- [ ] пункт 0'));
      expect(shown.text, contains('- [ ] пармезан'));
      expect(shown.text, contains('- [ ] пункт 299'));
      expect(shown.text, contains('[…]'));
      expect(shown.text.length, lessThan(1700));
    });

    test('одна строка длиннее предела режется', () {
      final shown = excerptFor('слово ' * 1000, const {}, 300);
      expect(shown.text.length, lessThan(320));
      expect(shown.whole, isFalse);
    });
  });
}
