import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/embed_sync.dart';
import 'package:stowa/domain/item_title.dart';

void main() {
  test('занятое имя получило номер — вставка в поле следует за ним, набранное цело', () {
    expect(
      followEmbeds(saved: 'Рото\n![[клип.mp4]]', stored: 'Рото\n![[клип 2.mp4]]', typed: 'Рото\n![[клип.mp4]]\nещё слово'),
      'Рото\n![[клип 2.mp4]]\nещё слово',
    );
  });

  test('файл без вставки: строка дописана в хранилище — появляется и в поле', () {
    expect(followEmbeds(saved: 'Рото', stored: 'Рото\n\n![[клип.mp4]]', typed: 'Рото и дальше'), 'Рото и дальше\n\n![[клип.mp4]]');
    expect(followEmbeds(saved: '', stored: '![[клип.mp4]]', typed: ''), '![[клип.mp4]]');
  });

  test('строку стёр человек — запись хранилища её в поле не возвращает', () {
    expect(followEmbeds(saved: 'Рото', stored: 'Рото\n\n![[клип.mp4]]', typed: 'Рото', seen: {'клип.mp4'}), 'Рото');
  });

  test('слова разошлись — это правка из другого места', () {
    expect(followEmbeds(saved: 'Рото', stored: 'Фото', typed: 'Рото'), isNull);
  });

  test('имя для вставки: без знаков, которые её рвут, и свободное', () {
    final taken = {'клип.mp4'};
    expect(embedFileName('клип.mp4', taken), 'клип 2.mp4');
    expect(embedFileName('клип.mp4', taken), 'клип 3.mp4');
    expect(embedFileName('смета [1]|а#б.pdf', taken), 'смета 1 а б.pdf');
  });

  test('в заметке только вставка — название по имени файла, а не «![[…]]»', () {
    expect(titleFor('![[Концерт в парке.mp4]]'), 'Концерт в парке');
    expect(titleFor('![[Концерт.mp4]]\nМоя подпись'), 'Моя подпись');
    expect(titleFor('![[IMG-20261224-103700.jpg]]'), isNot(contains('![[')));
  });
}
