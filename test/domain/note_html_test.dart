import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/note_html.dart';

void main() {
  group('чистка HTML заметки: ничего не выполняется', () {
    test('скрипты, обработчики событий и javascript: уходят, разметка и стиль остаются', () {
      final clean = sanitizeHtml('<div class="a4" onclick="steal()" style="color:red">а<script>alert(1)</script><a href="javascript:steal()">б</a><img src=x onerror=steal()></div>');
      expect(clean, isNot(contains('script')));
      expect(clean, isNot(contains('onclick')));
      expect(clean, isNot(contains('onerror')));
      expect(clean, isNot(contains('javascript:')));
      expect(clean, contains('class="a4"'));
      expect(clean, contains('style="color:red"'));
      expect(clean, contains('>б</a>'));
    });

    test('iframe, object, embed, meta и base — нет', () {
      final clean = sanitizeHtml('<iframe src="https://x"></iframe><object data="x"></object><embed src="x"><meta http-equiv="refresh" content="0;url=https://x"><base href="https://x">ок');
      expect(clean.trim(), 'ок');
    });
  });

  group('документ для показа', () {
    const theme = HtmlTheme(background: '#141517', text: '#F2F2F0', muted: '#96979D', accent: '#F4F4F2', font: 'Onest');

    test('переменные Obsidian от темы, сниппеты хранилища после своих правил, скрипты запрещены', () {
      final doc = htmlDocument('<div class="a4">а</div>', theme: theme, css: ['.a4{height:1000px}']);
      expect(doc, contains('--text-normal: #F2F2F0'));
      expect(doc, contains('--background-primary: #141517'));
      expect(doc, contains("script-src 'none'"));
      expect(doc.indexOf('.a4{height:1000px}'), greaterThan(doc.indexOf('--text-normal')));
      expect(doc, contains('<body class="markdown-rendered markdown-preview-view"><div class="a4">а</div></body>'));
    });

    test('тело чистится и здесь', () {
      expect(htmlDocument('<b onclick="x()">а</b>', theme: theme, css: const []), isNot(contains('onclick')));
    });
  });

  test('шрифты приложения — внутри документа: у браузера системы их нет', () {
    expect(fontFaces({'Onest': [0, 1, 2]}), "@font-face { font-family: 'Onest'; src: url(data:font/ttf;base64,AAEC) format('truetype'); font-weight: 100 900; }");
    expect(fontFaces(const {}), isEmpty);
  });
}
