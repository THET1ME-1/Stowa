import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/pdf_document.dart';

void main() {
  late Directory vault;
  setUp(() => vault = Directory.systemTemp.createTempSync('stowa_pdf'));
  tearDown(() => vault.deleteSync(recursive: true));

  test('документ: заголовок, картинка внутри файла, шрифт и размер из Obsidian, сниппеты, A4', () async {
    Directory('${vault.path}/Вложения').createSync();
    File('${vault.path}/Вложения/фото.png').writeAsBytesSync([137, 80, 78, 71]);
    Directory('${vault.path}/.obsidian/snippets').createSync(recursive: true);
    File('${vault.path}/.obsidian/appearance.json').writeAsStringSync('{"textFontFamily": "Onest", "baseFontSize": 19, "enabledCssSnippets": ["a4"]}');
    File('${vault.path}/.obsidian/snippets/a4.css').writeAsStringSync('.a4{height:1000px}');
    final html = await notePdfDocument(
      title: 'Отчёт',
      body: 'Ход работы\n![[фото.png]]\n\n<div class="a4"><h1>Т</h1></div>',
      attachmentPaths: const ['Вложения/фото.png'],
      filesRoot: vault,
      fonts: const {'Onest': [0, 1, 2]},
    );
    expect(html, contains('<title>Отчёт</title>'));
    expect(html, contains('<h1 class="inline-title">Отчёт</h1>'));
    expect(html, contains('src="data:image/png;base64,iVBORw=="'));
    expect(html, contains("--font-text: 'Onest'"));
    expect(html, contains('--font-text-size: 19.0px'));
    expect(html, contains("font-family: 'Onest'; src: url(data:font/ttf;base64,AAEC)"));
    expect(html, contains('.a4{height:1000px}'));
    expect(html, contains('@page { size: 210.0mm 297.0mm; margin: 10.0mm; }'));
    expect(html, contains('--background-primary: #FFFFFF'));
  });

  test('без настроек Obsidian — шрифт Stowa и 16', () async {
    final html = await notePdfDocument(title: 'а', body: 'б', attachmentPaths: const [], filesRoot: vault, fonts: const {});
    expect(html, contains("--font-text: 'Onest'"));
    expect(html, contains('--font-text-size: 16.0px'));
  });

  group('настройки экспорта Obsidian хранилища (app.json → pdfExportSettings)', () {
    test('как у хозяина: без имени заголовком, Legal, поля по умолчанию', () async {
      Directory('${vault.path}/.obsidian').createSync();
      File('${vault.path}/.obsidian/app.json').writeAsStringSync('{"pdfExportSettings": {"includeName": false, "pageSize": "Legal", "landscape": false, "margin": "0", "downscalePercent": 100}}');
      final page = await obsidianPdfPage(vault);
      expect((page.includeName, page.widthMm, page.heightMm, page.marginMm, page.scale), (false, 215.9, 355.6, 10.0, 1.0));
      final html = await notePdfDocument(title: 'Отчёт', body: 'текст', attachmentPaths: const [], filesRoot: vault, fonts: const {});
      expect(html, isNot(contains('<h1 class="inline-title">')));
      expect(html, contains('@page { size: 215.9mm 355.6mm; margin: 10.0mm; }'));
    });

    test('альбомный A5 без полей и с масштабом 80 %', () async {
      Directory('${vault.path}/.obsidian').createSync();
      File('${vault.path}/.obsidian/app.json').writeAsStringSync('{"pdfExportSettings": {"includeName": true, "pageSize": "A5", "landscape": true, "margin": "1", "downscalePercent": 80}}');
      final page = await obsidianPdfPage(vault);
      expect((page.includeName, page.widthMm, page.heightMm, page.marginMm, page.scale), (true, 210.0, 148.0, 0.0, 0.8));
      final html = await notePdfDocument(title: 'а', body: 'б', attachmentPaths: const [], filesRoot: vault, fonts: const {});
      expect(html, contains('zoom: 0.8'));
    });

    test('без настроек — A4, поля 10 мм, имя заголовком', () async {
      final page = await obsidianPdfPage(vault);
      expect((page.includeName, page.widthMm, page.heightMm, page.marginMm, page.scale), (true, 210.0, 297.0, 10.0, 1.0));
    });
  });

  test('чистка HTML не трогает свою разметку: галочки, цвет, маркер, выравнивание, выноска', () async {
    final html = await notePdfDocument(
      title: 'а',
      body: '- [x] сделано\n\n<span style="color:#FFA098">ц</span> <mark style="background:#FEC766">м</mark>\n\n| А | Б |\n|---|--:|\n| 1 | 2 |\n\n> [!tip] Совет\n> текст\n\n<div onclick="x()">Т<script>alert(1)</script></div>',
      attachmentPaths: const [],
      filesRoot: vault,
      fonts: const {},
    );
    expect(html, contains('<input type="checkbox" checked disabled>'));
    expect(html, contains('<span style="color:#FFA098">ц</span>'));
    expect(html, contains('<mark style="background:#FEC766">м</mark>'));
    expect(html, contains('<td style="text-align:right">2</td>'));
    expect(html, contains('<div class="callout" data-callout="tip">'));
    expect(html, isNot(contains('<script>alert')));
    expect(html, isNot(contains('onclick')));
  });

  test('заголовок из первой строки не повторяется над ней, как на странице заметки', () async {
    final html = await notePdfDocument(title: 'Купить хлеб', body: 'Купить хлеб\nи молоко', attachmentPaths: const [], filesRoot: vault, fonts: const {});
    expect(RegExp('Купить хлеб').allMatches(html.split('<body').last).length, 1);
    expect(html, isNot(contains('<h1 class="inline-title">')));
    // свой заголовок — над текстом
    final own = await notePdfDocument(title: 'Покупки', body: 'Купить хлеб', attachmentPaths: const [], filesRoot: vault, fonts: const {});
    expect(own, contains('<h1 class="inline-title">Покупки</h1>'));
  });

  test('печать WebKit (iPhone, Linux) — с поправкой масштаба: WebKit вёрстывает лист на ширине ×1,25', () async {
    final webkit = await notePdfDocument(title: 'а', body: 'б', attachmentPaths: const [], filesRoot: vault, fonts: const {}, engineZoom: webkitPrintZoom);
    expect(webkit, contains('html { zoom: 0.9375; }'));
    final chromium = await notePdfDocument(title: 'а', body: 'б', attachmentPaths: const [], filesRoot: vault, fonts: const {});
    expect(chromium, isNot(contains('zoom: 0.9375')));
  });
}
