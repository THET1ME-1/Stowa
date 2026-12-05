import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/item_title.dart';
import 'package:stowa/domain/note_blocks.dart' show noteLinesUnderTitle;

void main() {
  test('заголовок из первой строки узнаётся, свой заголовок — нет', () {
    expect(titleIsFirstLine('Борщ\nСвёкла 2 шт', 'Борщ'), isTrue);
    expect(titleIsFirstLine('\nразработка архитектуры.\nтекст', 'Разработка архитектуры'), isTrue);
    expect(titleIsFirstLine('Свёкла 2 шт', 'Борщ'), isFalse);
    expect(titleIsFirstLine('', 'Голосовое'), isFalse);
  });

  test('строка, которую правка унесла в заголовок, возвращается в текст', () {
    expect(bodyWithTitleLine('Свёкла 2 шт\nМорковь', 'Борщ'), 'Борщ\nСвёкла 2 шт\nМорковь');
    expect(bodyWithTitleLine('', 'Купить хлеб'), 'Купить хлеб');
    // строка на месте — чинить нечего
    expect(bodyWithTitleLine('Борщ\nСвёкла', 'Борщ'), isNull);
    // заголовок взят из середины строки: дата ушла, слово в тексте есть
    expect(bodyWithTitleLine('23 декабря 13:00 зубной', 'Зубной'), isNull);
    // копия при конфликте названа по-своему, текст у неё целый
    expect(bodyWithTitleLine('Борщ\nСвёкла', 'Борщ (Stowa)'), isNull);
  });

  test('строка из одной точки не роняет заголовок: берётся следующая, а без неё — сама точка', () {
    expect(titleFor('.\nвторая строка'), 'Вторая строка');
    expect(titleFor('.'), '.');
    expect(titleFor('https://eda.ru/borsch .'), 'https://eda.ru/borsch .');
  });

  test('ссылка уходит из заголовка, если без неё остались слова', () {
    expect(titleFor('Паста с креветками https://vt.tiktok.com/ZSpasta15/'), 'Паста с креветками');
    expect(titleFor('Смотри: https://coffee.ru/turka'), 'Смотри');
    expect(titleFor('https://coffee.ru/turka\nКофе в турке'), 'Кофе в турке');
  });

  test('одна ссылка без слов остаётся заголовком', () {
    expect(titleFor('https://coffee.ru/turka'), 'https://coffee.ru/turka');
  });

  test('имя файла: машинное в заголовок не идёт, человеческое — без расширения', () {
    expect(titleFor('', fileName: 'IMG_20261103_154512.jpg'), '');
    expect(titleFor('', fileName: 'Screenshot_20261103-154512_Chrome.png'), '');
    expect(titleFor('', fileName: 'PXL_20261103_154512345.MP.jpg'), '');
    expect(titleFor('', fileName: '1730645112345.jpg'), '');
    expect(titleFor('', fileName: 'VID-20261103-WA0007.mp4'), '');
    // так их называет выгрузка Telegram
    expect(titleFor('', fileName: 'photo_930@06-11-2026_13-12-01.jpg'), '');
    expect(titleFor('', fileName: 'audio_1@12-05-2023_10-00-00.ogg'), '');
    expect(titleFor('', fileName: 'video_2@12-05-2023_10-00-00.mp4'), '');
    expect(titleFor('', fileName: 'Договор аренды.pdf'), 'Договор аренды');
    expect(titleFor('', fileName: 'отчёт по лабе 3.docx'), 'Отчёт по лабе 3');
  });

  test('скриншот узнаётся по имени файла', () {
    expect(isScreenshotName('Screenshot_20261103-154512_Chrome.png'), isTrue);
    expect(isScreenshotName('Снимок экрана 2026-11-03.png'), isTrue);
    expect(isScreenshotName('IMG_20261103_154512.jpg'), isFalse);
  });

  test('точка в конце заголовка снимается, многоточие и вопрос остаются', () {
    expect(titleFor('Разработка архитектуры приложения.'), 'Разработка архитектуры приложения');
    expect(titleFor('И что дальше...'), 'И что дальше...');
    expect(titleFor('Куда поехать?'), 'Куда поехать?');
  });

  test('разметка и теги снимаются, первая буква заглавная', () {
    expect(titleFor('## купить #дом молоко'), 'Купить молоко');
  });

  test('строки под заголовком: первая уходит, только если заголовок из неё', () {
    expect(linesUnderTitle('Борщ\n\n  - свёкла', 'Борщ'), ['  - свёкла']);
    expect(linesUnderTitle('Заметка из Obsidian\n\nТекст снаружи.', 'Снаружи 3'), ['Заметка из Obsidian', 'Текст снаружи.']);
  });

  test('одна строка, а заголовок — её начало без времени: под заголовком не повторяется', () {
    expect(linesUnderTitle('Позвонить маме завтра в 10', 'Позвонить маме'), isEmpty);
    expect(noteLinesUnderTitle('Позвонить маме завтра в 10', 'Позвонить маме'), isEmpty);
    // хвост длинный — это не время, а продолжение мысли: остаётся
    expect(linesUnderTitle('Позвонить маме и спросить, как она съездила к сестре в Бельцы', 'Позвонить маме'), hasLength(1));
    // строк несколько — тоже остаётся
    expect(linesUnderTitle('Позвонить маме завтра\nи бабушке', 'Позвонить маме'), hasLength(2));
  });

  test('заголовок из строки с цветом, маркером и выравниванием — без тегов', () {
    expect(titleFor('<p align="center">Титульный лист</p>'), 'Титульный лист');
    expect(titleFor('<h2 align="right">План</h2>'), 'План');
    expect(titleFor('Купить <span style="color:#FFA098">хлеб</span> и ==молоко=='), 'Купить хлеб и молоко');
    expect(titleFor('#### Четвёртый'), 'Четвёртый');
  });

  test('строка из одних тегов HTML заголовком не бывает: берётся первый текст', () {
    expect(titleFor('<div class="a4">\n  <div class="header">\n    <h2>ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ</h2>'), 'ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ');
    expect(titleFor('a < b и c > d'), 'A < b и c > d');
  });
}
