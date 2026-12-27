import 'chart.dart' show withoutCharts;
import 'note_blocks.dart' show plainMarks;

const titleLimit = 80;

final _markdownLead = RegExp(r'^(#{1,6}\s+|- \[[ xX]\]\s+|[-*>]\s+)');
final _inlineTag = RegExp(r'(?<![\p{L}\p{N}_#])#[\p{L}_][\p{L}\p{N}_]*', unicode: true);
final _url = RegExp(r'(?:https?://|www\.)\S+', caseSensitive: false);
final _danglingPunctuation = RegExp(r'[\s:—–-]+$');

// теги HTML (цвет, маркер, выравнивание, титульный лист): в заголовок идёт текст внутри
final _styleTags = RegExp(r'</?[a-z][a-z0-9-]*\b[^>]*>', caseSensitive: false);
final _highlight = RegExp(r'==(?=\S)(.+?)(?<=\S)==');

// имена, которые придумала камера или телефон, а не человек; «photo_930@06-11-2026» — выгрузка Telegram
final _machineName = RegExp(
  r'^(img|vid|pxl|dsc|dcim|mvimg|screenshot|скриншот|снимок экрана|photo|image|video|audio|signal|telegram|whatsapp|photo_|pic|wp)[\s_\-]?[\w\-\s.@]*\d{4}|^[\d_\-\s.]+$',
  caseSensitive: false,
);
final _screenshotName = RegExp(r'^(screenshot|скриншот|снимок экрана|screen shot)', caseSensitive: false);

/// Снимок экрана по имени файла: подпись «Скриншот», а не «Фото».
bool isScreenshotName(String fileName) => _screenshotName.hasMatch(fileName.trim());

// имя файла в заголовок: без расширения; машинное — пусто, подпись даст экран
String _fileTitle(String fileName) {
  final dot = fileName.lastIndexOf('.');
  final bare = (dot > 0 ? fileName.substring(0, dot) : fileName).trim();
  if (bare.isEmpty || _machineName.hasMatch(bare)) return '';
  return bare[0].toUpperCase() + bare.substring(1);
}

/// Из этой строки сделан [title]: тогда в тексте её не повторяют. Старые заголовки
/// хранились с точкой в конце, поэтому сравниваются оба после того же правила.
bool isTitleLine(String line, String title) => line.trim().isNotEmpty && titleFor(line) == titleFor(title);

/// Заголовок сделан из первой строки текста, а не дан человеком: тогда он идёт за ней
/// при правке, а на странице вещи над текстом не повторяется.
bool titleIsFirstLine(String body, String title) {
  final first = body.split('\n').firstWhere((line) => line.trim().isNotEmpty, orElse: () => '');
  return isTitleLine(first, title);
}

/// Непустые строки текста под заголовком для карточки. Первая пропускается, только если
/// заголовок из неё: у заметки из Obsidian заголовок — имя файла, а первая строка — уже текст.
/// Строки-картинки `![[…]]` в подпись не идут: у карточки для них своё фото.
List<String> linesUnderTitle(String body, String title) => repeatsTitle(body, title)
    ? const []
    : withoutCharts(body).trim().split('\n').skip(titleIsFirstLine(body, title) ? 1 : 0).where((line) => line.trim().isNotEmpty && !_embed.hasMatch(line)).toList();

/// Весь текст — одна строка, а заголовок — её начало, и после него пара слов («завтра в 10»):
/// разбор унёс время в напоминание, под заголовком строка лишь повторила бы его.
bool repeatsTitle(String body, String title) {
  final lines = body.split('\n').where((line) => line.trim().isNotEmpty).toList();
  final core = title.trim().replaceFirst(RegExp(r'…$'), '');
  if (lines.length != 1 || core.isEmpty) return false;
  final line = lines.single.trim();
  if (!line.toLowerCase().startsWith(core.toLowerCase())) return false;
  final tail = line.substring(core.length).trim();
  return tail.isNotEmpty && tail.split(RegExp(r'\s+')).length <= 4;
}

final _embed = RegExp(r'^\s*!\[\[[^\]]+\]\]\s*$');

/// Текст заметки с первой строкой, которую прежняя правка унесла в заголовок, или null,
/// если она на месте. Заголовок, чьи слова в тексте есть (дата ушла из строки), и копия
/// конфликта «… (Stowa)» не трогаются.
String? bodyWithTitleLine(String body, String title) {
  final core = title.trim().replaceFirst(RegExp(r'…$'), '').toLowerCase();
  if (core.isEmpty || title.endsWith(' (Stowa)') || body.toLowerCase().contains(core)) return null;
  return body.trim().isEmpty ? title : '$title\n$body';
}

/// Заголовок вещи: первая строка без разметки и тегов, с заглавной буквы,
/// не длиннее [titleLimit]. Без текста — имя первого файла, если его давал человек.
/// Жирный, курсив, зачёркнутый, цвет и маркер уходят и вложенными («~~_**слово**_~~»).
String titleFor(String text, {String? fileName}) {
  // строка `![[ролик.mp4]]` — файл, а не слова; кроме неё ничего нет — название по имени файла
  final written = text.split('\n').where((line) => !_embed.hasMatch(line)).toList();
  if (fileName == null && written.every((line) => line.trim().isEmpty)) {
    final embed = text.split('\n').where(_embed.hasMatch).firstOrNull?.trim();
    if (embed != null) {
      final name = embed.substring(3, embed.length - 2).split('|').first.split('/').last;
      final title = _fileTitle(name);
      final dot = name.lastIndexOf('.');
      return title.isNotEmpty ? title : (dot > 0 ? name.substring(0, dot) : name);
    }
  }
  final lines = [
    for (final raw in written)
      plainMarks(raw).replaceAll(_styleTags, '').replaceAllMapped(_highlight, (match) => match.group(1)!).trim().replaceFirst(_markdownLead, '').replaceAll(_inlineTag, '').replaceAll(RegExp(r'\s+'), ' ').trim(),
  ];
  // ссылка в заголовке не читается: берём слова вокруг неё, а голую ссылку оставляем как есть
  final words = lines.map((line) => line.replaceAll(_url, ' ').replaceAll(RegExp(r'\s+'), ' ').replaceAll(_danglingPunctuation, '').trim());
  // строка из одной точки заголовком не бывает: без точки от неё ничего не остаётся
  final line = words.firstWhere((clean) => clean.isNotEmpty && clean != '.', orElse: () => '');
  if (line.isEmpty) {
    final bare = lines.firstWhere((clean) => clean.isNotEmpty, orElse: () => '');
    if (bare.isNotEmpty) return bare;
    return fileName == null ? text.trim() : _fileTitle(fileName);
  }
  // в заголовке точку не ставят; многоточие — часть мысли, его не трогаем
  var title = line.endsWith('.') && !line.endsWith('..') ? line.substring(0, line.length - 1) : line;
  if (title.length > titleLimit) {
    final cut = title.substring(0, titleLimit - 1);
    final space = cut.lastIndexOf(' ');
    title = '${space > titleLimit ~/ 2 ? cut.substring(0, space) : cut}…';
  }
  return title[0].toUpperCase() + title.substring(1);
}
