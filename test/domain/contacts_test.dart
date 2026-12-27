import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/contacts.dart';

void main() {
  test('телефоны в разных записях', () {
    expect(findPhones('Мастер: +373 69 123 456').single.dial, '+37369123456');
    expect(findPhones('звонить 069-123-456 после 18').single.dial, '069123456');
    expect(findPhones('Tel. (030) 1234 5678').single.dial, '03012345678');
    expect(findPhones('+48 512 345 678 i +49 151 23456789').map((phone) => phone.dial), ['+48512345678', '+4915123456789']);
  });

  test('даты, суммы, время и номера заказов — не телефоны', () {
    expect(findPhones('встреча 12.11.2026 в 10:30'), isEmpty);
    expect(findPhones('итого 1 250 лей'), isEmpty);
    expect(findPhones('заказ 2026'), isEmpty);
  });

  // тестировщик 24.12.2026, снимок ролика: кнопками «позвонить» стояли куски имени файла
  test('имя файла, отметка времени и штрихкод — не телефоны', () {
    for (final text in [
      'Wzyaee_2026-12-20-15-50-48_1797767448607',
      'wzyaee_2026-12-20-15-50-48_1797767448607.mp4',
      '![[noelismusic_2026-12-23-02-01-34_1797976894098 5.mp4]]',
      '2026-12-20-15-50-48',
      'снято 24.12.2026 15.30',
      '1797767448607',
      '1797767448',
      '4820024700016',
      'IMG-20261220-155048',
      '20261220_155048.jpg',
      'смотри https://vk.com/id123456789',
      'пиши на 380971234567@mail.ru',
    ]) {
      expect(findPhones(text).map((phone) => phone.text), isEmpty, reason: text);
    }
  });

  test('номера без плюса и вплотную к словам остаются номерами', () {
    expect(findPhones('тел:380971234567').single.dial, '380971234567');
    expect(findPhones('звони 89161234567.').single.dial, '89161234567');
    expect(findPhones('0037369123456').single.dial, '0037369123456');
    expect(findPhones('Paris 06.12.34.56.78').single.dial, '0612345678');
    expect(findPhones('тел.+37369123456, вечером').single.dial, '+37369123456');
    expect(findPhones('069-123-456/069-654-321').map((phone) => phone.dial), ['069123456', '069654321']);
  });

  test('почта', () {
    expect(findEmails('пиши на ivan.petrov+stowa@mail.md, отвечу').single.address, 'ivan.petrov+stowa@mail.md');
    expect(findEmails('без почты @ тут'), isEmpty);
  });

  test('ссылки в тексте, с адресом и без схемы', () {
    final links = findLinks('смотри https://habr.com/ru/articles/1/ и www.youtube.com/watch?v=x.');
    expect(links.map((link) => link.url), ['https://habr.com/ru/articles/1/', 'https://www.youtube.com/watch?v=x']);
  });
}
