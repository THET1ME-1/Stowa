import 'dart:convert';
import 'dart:io';

import '../../core/fs/paths.dart' as p;

/// CSS-сниппеты хранилища, включённые в Obsidian: `.obsidian/appearance.json` →
/// `enabledCssSnippets`, файлы `.obsidian/snippets/<имя>.css`, по порядку. На них держится
/// оформление HTML в заметках (титульный лист лабораторной — `a4.css`). Нет папки, файла или
/// он битый — пусто: заметка покажется без них.
Future<List<String>> enabledSnippets(Directory vault) async {
  final config = p.join(vault.path, '.obsidian');
  try {
    final appearance = jsonDecode(await File(p.join(config, 'appearance.json')).readAsString());
    final names = appearance is Map ? appearance['enabledCssSnippets'] : null;
    if (names is! List) return const [];
    return [
      for (final name in names.whereType<String>())
        if (File(p.join(config, 'snippets', '$name.css')) case final file when file.existsSync()) await file.readAsString(),
    ];
  } on Object {
    return const [];
  }
}
