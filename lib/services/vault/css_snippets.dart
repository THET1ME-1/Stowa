import 'dart:convert';
import 'dart:io';

import '../../core/fs/paths.dart' as p;

/// CSS-сниппеты хранилища, включённые в Obsidian: `.obsidian/appearance.json` →
/// `enabledCssSnippets`, файлы `.obsidian/snippets/<имя>.css`, по порядку. На них держится
/// оформление HTML в заметках (титульный лист лабораторной — `a4.css`). Нет папки, файла или
/// он битый — пусто: заметка покажется без них.
///
/// [inlineFiles] — для PDF: шрифты и картинки, на которые сниппет ссылается путём от своей
/// папки (`url("fonts/Onest.ttf")`, так их находит Obsidian), уходят внутрь документа адресом
/// `data:` — печать идёт без папки хранилища. Только файлы внутри хранилища.
Future<List<String>> enabledSnippets(Directory vault, {bool inlineFiles = false}) async {
  final config = p.join(vault.path, '.obsidian');
  try {
    final appearance = jsonDecode(await File(p.join(config, 'appearance.json')).readAsString());
    final names = appearance is Map ? appearance['enabledCssSnippets'] : null;
    if (names is! List) return const [];
    final folder = p.join(config, 'snippets');
    return [
      for (final name in names.whereType<String>())
        if (File(p.join(folder, '$name.css')) case final file when file.existsSync())
          inlineFiles ? await _inline(await file.readAsString(), folder, vault.path) : await file.readAsString(),
    ];
  } on Object {
    return const [];
  }
}

const _types = {
  'ttf': 'font/ttf', 'otf': 'font/otf', 'woff': 'font/woff', 'woff2': 'font/woff2',
  'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'gif': 'image/gif', 'webp': 'image/webp', 'svg': 'image/svg+xml', 'avif': 'image/avif',
};

// файл больше этого в документ не кладётся: печать раздулась бы
const _maxInline = 16 * 1024 * 1024;

final _url = RegExp(r'''url\(\s*(["']?)([^"')]+)\1\s*\)''');

Future<String> _inline(String css, String folder, String vault) async {
  final out = StringBuffer();
  var last = 0;
  for (final match in _url.allMatches(css)) {
    final address = match.group(2)!.trim();
    out.write(css.substring(last, match.start));
    last = match.end;
    final data = await _dataUrl(address, folder, vault);
    out.write(data == null ? match.group(0) : 'url("$data")');
  }
  out.write(css.substring(last));
  return out.toString();
}

Future<String?> _dataUrl(String address, String folder, String vault) async {
  // адреса со схемой (https:, data:) и от корня — как есть
  if (address.contains(':') || address.startsWith('/') || address.startsWith('#')) return null;
  final clean = address.split(RegExp('[?#]')).first;
  final type = _types[p.extension(clean).replaceFirst('.', '').toLowerCase()];
  if (type == null) return null;
  final path = p.normalize(p.join(folder, Uri.decodeComponent(clean)));
  if (!p.isWithin(vault, path)) return null;
  final file = File(path);
  if (!file.existsSync() || file.lengthSync() > _maxInline) return null;
  return 'data:$type;base64,${base64Encode(await file.readAsBytes())}';
}
