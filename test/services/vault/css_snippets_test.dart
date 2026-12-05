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
}
