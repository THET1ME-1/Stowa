import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/item_kind.dart';
import 'package:stowa/domain/models.dart';

void main() {
  test('плашка ролика называет сервис, как в макете, а не адрес', () {
    expect(sourceName('vt.tiktok.com'), 'TikTok');
    expect(sourceName('www.youtube.com'), 'YouTube');
    expect(sourceName('youtu.be'), 'YouTube');
    expect(sourceName('instagram.com'), 'Instagram');
    expect(sourceName('rutube.ru'), 'Rutube');
    expect(sourceName('vkvideo.ru'), 'VK Видео');
    expect(sourceName('www.coffee-guide.ru'), 'coffee-guide.ru');
  });

  test('ролики узнаются по адресу, даже без схемы', () {
    expect(detectKind(text: 'vm.tiktok.com/ZM8x'), ItemKind.video);
    expect(detectKind(text: 'смотри https://youtu.be/abc'), ItemKind.video);
    expect(detectKind(text: 'https://www.instagram.com/reel/C1x/'), ItemKind.video);
    expect(detectKind(text: 'https://rutube.ru/video/abc/'), ItemKind.video);
  });

  test('прочая ссылка — ссылка, текст — заметка', () {
    expect(detectKind(text: 'https://coffee-guide.ru/turka'), ItemKind.link);
    expect(detectKind(text: 'код домофона 4512'), ItemKind.note);
    expect(detectKind(text: 'версия 1.5 вышла'), ItemKind.note);
  });

  test('длинная заметка со ссылкой внутри остаётся заметкой', () {
    const note = 'Разработка архитектуры приложения\nДипломная работа\n\n- расширить до 40 страниц\n- 20–40 источников\n\nДокументация: flutter.dev/docs';
    expect(detectKind(text: note), ItemKind.note);
    // а короткая подпись к ссылке её не делает заметкой
    expect(detectKind(text: 'Паста с креветками https://vt.tiktok.com/ZSpasta15/'), ItemKind.video);
    expect(detectKind(text: 'Как варить кофе в турке, коротко и по делу https://coffee-guide.ru/turka'), ItemKind.link);
  });

  test('файл узнаётся по типу', () {
    expect(detectKind(mime: 'image/jpeg'), ItemKind.image);
    expect(detectKind(mime: 'audio/mp4'), ItemKind.voice);
    expect(detectKind(mime: 'video/mp4'), ItemKind.video);
    expect(detectKind(mime: 'application/pdf'), ItemKind.file);
  });

  // хозяин 22.11: «что будет, если открыть файл, что мы не поддерживаем». Картинка — только то,
  // что приложение умеет показать; макет Photoshop или TIFF — файл, его открывает программа системы
  test('картинка неподдерживаемого формата — файл, а не картинка', () {
    for (final mime in ['image/png', 'image/gif', 'image/webp', 'image/bmp', 'image/heic', 'image/heif', 'image/avif']) {
      expect(detectKind(mime: mime), ItemKind.image, reason: mime);
    }
    for (final mime in ['image/vnd.adobe.photoshop', 'image/tiff', 'image/svg+xml', 'image/x-xcf', 'image/vnd.djvu', 'image/x-canon-cr2']) {
      expect(detectKind(mime: mime), ItemKind.file, reason: mime);
    }
  });

  test('первая ссылка в тексте', () {
    expect(firstUrl('смотри coffee-guide.ru/turka и ещё')!.host, 'coffee-guide.ru');
    expect(firstUrl('https://youtu.be/abc?t=5')!.toString(), 'https://youtu.be/abc?t=5');
    expect(firstUrl('просто текст'), isNull);
    expect(firstUrl('почта me@site.ru'), isNull);
  });

  test('имя файла в конце пути — не домен: «/home/anna/Documents/real.pdf» и «C:\\docs\\a.md»', () {
    // путь копирует проводник рядом с самим файлом; строка не должна предлагать его ссылкой
    expect(firstUrl('/home/anna/Documents/real.pdf'), isNull);
    expect(firstUrl(r'C:\docs\notes.md'), isNull);
    expect(firstUrl('файл ~/Загрузки/report.docx'), isNull);
    // а голый домен в тексте и адрес с путём — по-прежнему ссылки
    expect(firstUrl('сайт mobila.md')!.host, 'mobila.md');
    expect(firstUrl('https://site.ru/docs/real.pdf')!.path, '/docs/real.pdf');
  });

  test('часть почты до «@» доменом не считается', () {
    expect(urlMatches('ivan.master@mail.md'), isEmpty);
    expect(firstUrl('пиши ivan.master@mail.md'), isNull);
    expect(urlMatches('сайт mobila.md, почта a.b@c.md').map((match) => match.group(0)), ['mobila.md']);
  });
}
