import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/services/vault/css_snippets.dart';

void main() {
  late Directory vault;
  setUp(() => vault = Directory.systemTemp.createTempSync('stowa_snippets'));
  tearDown(() => vault.deleteSync(recursive: true));

  test('включённые в Obsidian сниппеты по порядку; выключенных и пропавших нет', () async {
    Directory('${vault.path}/.obsidian/snippets').createSync(recursive: true);
    File('${vault.path}/.obsidian/appearance.json').writeAsStringSync('{"enabledCssSnippets": ["a4", "nope", "h1-6"]}');
    File('${vault.path}/.obsidian/snippets/a4.css').writeAsStringSync('.a4{height:1000px}');
    File('${vault.path}/.obsidian/snippets/h1-6.css').writeAsStringSync('h1{color:red}');
    File('${vault.path}/.obsidian/snippets/off.css').writeAsStringSync('body{display:none}');
    expect(await enabledSnippets(vault), ['.a4{height:1000px}', 'h1{color:red}']);
  });

  test('без папки .obsidian и с битым appearance.json — пусто', () async {
    expect(await enabledSnippets(vault), isEmpty);
    Directory('${vault.path}/.obsidian').createSync();
    File('${vault.path}/.obsidian/appearance.json').writeAsStringSync('{не json');
    expect(await enabledSnippets(vault), isEmpty);
  });

  test('для PDF файлы рядом со сниппетом (шрифты, картинки) уходят внутрь документа', () async {
    Directory('${vault.path}/.obsidian/snippets/fonts').createSync(recursive: true);
    File('${vault.path}/.obsidian/appearance.json').writeAsStringSync('{"enabledCssSnippets": ["fonts"]}');
    File('${vault.path}/.obsidian/snippets/fonts/Onest.ttf').writeAsBytesSync([0, 1, 2]);
    File('${vault.path}/secret.md').writeAsStringSync('нельзя');
    File('${vault.path}/.obsidian/snippets/fonts.css').writeAsStringSync(
      '@font-face{src:url("fonts/Onest.ttf") format("truetype")} '
      ".a{background:url('https://x.y/a.png')} .b{background:url(data:image/png;base64,AA)} "
      '.c{background:url(fonts/none.png)} .d{background:url("../../secret.md")}',
    );
    final css = (await enabledSnippets(vault, inlineFiles: true)).single;
    expect(css, contains('url("data:font/ttf;base64,AAEC")'));
    expect(css, contains("url('https://x.y/a.png')"));
    expect(css, contains('url(data:image/png;base64,AA)'));
    expect(css, contains('url(fonts/none.png)'));
    // за пределы хранилища не выходит; внутри — только картинки и шрифты
    expect(css, contains('url("../../secret.md")'));
    // для чтения в приложении — как есть
    expect((await enabledSnippets(vault)).single, contains('url("fonts/Onest.ttf")'));
  });
}
