/// Вставки файлов `![[имя]]` в тексте, который сейчас правят. Запись хранилища меняет их сама:
/// занятое имя получает номер, файл без вставки — строку в конце текста. Открытая правка об
/// этом не знала, и следующее сохранение стирало сделанное.
library;

import 'note_blocks.dart' show embedLine, embedNames;

String _written(String body) => body.split('\n').where((line) => !embedLine.hasMatch(line)).join('\n').trim();

/// Текст в поле [typed] после того, как в базе вместо [saved] (последнее сохранённое отсюда)
/// оказался [stored]. null — разошлись не вставки, а слова: это правка из другого места, её
/// решает не поле. [seen] — вставки, которые в поле уже были: строку, стёртую человеком, запись
/// хранилища дописывает снова, но поверх его правки она не возвращается.
String? followEmbeds({required String saved, required String stored, required String typed, Set<String> seen = const {}}) {
  if (saved == stored) return typed;
  if (_written(saved) != _written(stored)) return null;
  final before = embedNames(saved), after = embedNames(stored);
  if (after.length < before.length) return null;
  var text = typed;
  for (final (index, name) in before.indexed) {
    if (after[index] == name) continue;
    text = text.replaceAll('![[$name]]', '![[${after[index]}]]').replaceAll('![[$name|', '![[${after[index]}|');
  }
  final here = {for (final name in seen) name.toLowerCase(), for (final name in embedNames(text)) name.toLowerCase()};
  final missing = [for (final name in after.skip(before.length)) if (here.add(name.toLowerCase())) '![[$name]]'];
  if (missing.isEmpty) return text;
  return [if (text.trim().isNotEmpty) text.trimRight(), missing.join('\n')].join('\n\n');
}

// из имени уходит то, что рвёт `![[…]]`, и то, чего нет в именах файлов
final _breaking = RegExp(r'[\[\]|#^\\/:*?"<>\n\r]+');

/// Имя для вложения, которое сразу встаёт в текст: свободное среди [taken] (имена в нижнем
/// регистре), иначе запись хранилища дала бы ему номер уже после вставки. Дополняет [taken].
String embedFileName(String name, Set<String> taken) {
  final clean = name.replaceAll(_breaking, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  final whole = clean.isEmpty || clean.startsWith('.') ? 'file$clean' : clean;
  final dot = whole.lastIndexOf('.');
  final stem = dot > 0 ? whole.substring(0, dot) : whole, extension = dot > 0 ? whole.substring(dot) : '';
  var free = whole;
  for (var number = 2; !taken.add(free.toLowerCase()); number++) {
    free = '$stem $number$extension';
  }
  return free;
}
