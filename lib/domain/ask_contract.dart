/// Поручение строки «Попросить ИИ»: модель пишет готовые заметки по словам человека.
/// Сообщения, строгая схема ответа и разбор с проверкой — как у раскладки в `ai_contract.dart`.
library;

import 'ai_contract.dart';
import 'chart.dart';
import 'tag_name.dart';

/// Больше заметок за одно поручение не создаётся.
const askNotesLimit = 10;

/// Сколько запросов поиска модель может попросить.
const askSearchLimit = 4;

/// Сколько текста одной найденной заметки уходит модели.
const askFoundTextLimit = 1500;

/// Заметка человека, найденная по запросам модели: из неё собирают отчёт и сводку.
class FoundNote {
  const FoundNote({required this.id, required this.title, required this.text, required this.createdAt, this.folderName});

  final String id;
  final String title;
  final String text;
  final String? folderName;
  final DateTime createdAt;
}

/// Записи, по которым можно построить график: «Вес, кг (34 записи, последняя 84,6)».
class DataForAi {
  const DataForAi({required this.key, required this.name, required this.count, this.unit = '', this.last = ''});

  final String key;
  final String name;
  final String unit;
  final int count;
  final String last;
}

class AskContext {
  const AskContext({required this.request, required this.folders, required this.tags, required this.now, required this.timeZone, this.found, this.data = const []});

  /// Что уже записано числами. Модель выбирает из этого списка, сами числа считает Stowa.
  final List<DataForAi> data;

  /// Поручение, как его написал человек.
  final String request;
  final List<FolderForAi> folders;
  final List<TagForAi> tags;
  final DateTime now;
  final String timeZone;

  /// Второй шаг: заметки, найденные по запросам модели. На первом шаге — null.
  final List<FoundNote>? found;
}

/// Заметка, которую написала модель, после проверки.
class AskNote {
  const AskNote({required this.title, required this.body, this.folderId, this.newFolder, this.tagNames = const [], this.reminder, this.charts = const []});

  /// Графики в начале заметки: вид и что считать, без чисел.
  final List<ChartSpec> charts;

  /// Пусто — заголовок возьмёт из текста сохранение, как у обычной заметки.
  final String title;
  final String body;
  final String? folderId;
  final NewFolder? newFolder;
  final List<String> tagNames;
  final DateTime? reminder;
}

class AskAnswer {
  const AskAnswer({required this.notes, required this.search, required this.sources});

  final List<AskNote> notes;

  /// Модели нужны записанные заметки: что по ним искать.
  final List<String> search;

  /// Из каких найденных заметок собраны новые.
  final List<String> sources;
}

const _askSystem = '''
Ты помощник в приложении заметок Stowa. Человек даёт поручение: составить список, план, черновик, расписание, отчёт или сводку. Ты сам пишешь готовые заметки, заполненные до конца, а не советы, как их написать.
Правила:
- Пиши на языке поручения. Обычно хватает одной заметки; несколько — только если человек просит несколько разных вещей. Не больше $askNotesLimit.
- body — Markdown. Списки дел, покупок и сборов — пунктами с галочками «- [ ] », по пункту на строку. Заголовки разделов — «## ». Без вступлений и прощаний.
- title — 2–6 слов, суть заметки.
- Папку бери из списка по id, если заметка явно про то же. Новую предлагай, только если поручение явно начинает новую тему. Сомневаешься — folder_id null и new_folder null.
- Теги короткие, в нижнем регистре, 0–3 штуки, по возможности из списка тегов.
- reminder — только если в поручении названо время, когда напомнить. Формат ГГГГ-ММ-ДДTчч:мм:сс по поясу человека, считай от «Сейчас». Иначе null.
- Если для поручения нужно содержимое уже записанных заметок человека (отчёт, итог, сводка, «из заметок»), а найденных заметок тебе не дали — верни пустой notes и в search до $askSearchLimit коротких запросов поиска по теме, можно с периодом: «продажи ноябрь», «продал». Своих данных не выдумывай.
- Если найденные заметки даны — собери из них, в sources перечисли id тех, что использовал. Если из них ничего не следует, так и напиши в заметке.
- Просят график, диаграмму или статистику по числам — положи в charts нужные графики: kind — line (ход во времени: вес, сон), ring (на что ушло, части целого), bars (сравнить месяцы), days (как часто); of — ключ из списка «Данные для графиков», а если нужного там нет — weight, sleep, steps, water, pulse, workout, money (траты) или income; goal — цель, если человек её назвал, иначе null. Числа для графика не пиши: их считает приложение, и график обновляется сам. График не нужен — charts пустой.
- Иконки — имена Material Symbols, например shopping_cart, checklist, bar_chart.
Отвечай одним JSON по схеме, без пояснений.''';

String _cut(String text, int limit) => text.length <= limit ? text : text.substring(0, limit);

String _day(DateTime at) => '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}';

/// Сообщения поручения: первый шаг без найденного, второй — с ним.
List<Map<String, Object?>> buildAskMessages(AskContext context) {
  final found = context.found;
  final lines = <String>[
    'Папки:',
    if (context.folders.isEmpty) '(пока нет)',
    for (final folder in context.folders) '- ${folder.id}: ${folder.name}',
    '',
    'Теги:',
    if (context.tags.isEmpty) '(пока нет)',
    for (final tag in context.tags) '- ${tag.name} (${tag.count})',
    if (context.data.isNotEmpty) ...[
      '',
      'Данные для графиков:',
      for (final one in context.data) '- ${one.key}: ${one.name}${one.unit.isEmpty ? '' : ', ${one.unit}'} (${one.count}${one.last.isEmpty ? '' : ', последнее ${one.last}'})',
    ],
    if (found != null) ...[
      '',
      'Найденные заметки:',
      if (found.isEmpty) '(ничего не нашлось)',
      for (final note in found) ...[
        '--- ${note.id} · ${_day(note.createdAt)}${note.folderName == null ? '' : ' · ${note.folderName}'}',
        if (note.title.trim().isNotEmpty) note.title.trim(),
        _cut(note.text.trim(), askFoundTextLimit),
      ],
    ],
    '',
    'Сейчас: ${context.now.toIso8601String()} ${context.timeZone}',
    '',
    'Поручение:',
    context.request.trim(),
  ];
  return [
    {'role': 'system', 'content': _askSystem},
    {'role': 'user', 'content': lines.join('\n')},
  ];
}

Map<String, Object?> _string({bool nullable = false}) => {'type': nullable ? ['string', 'null'] : 'string'};

/// Схема ответа для `response_format`.
Map<String, Object?> askResponseFormat() => {
  'type': 'json_schema',
  'json_schema': {
    'name': 'stowa_ask',
    'strict': true,
    'schema': {
      'type': 'object',
      'properties': {
        'notes': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              'title': _string(),
              'body': _string(),
              'charts': {
                'type': 'array',
                'items': {
                  'type': 'object',
                  'properties': {
                    'kind': {'type': 'string', 'enum': [for (final kind in ChartKind.values) kind.name]},
                    'of': _string(),
                    'goal': {'type': ['number', 'null']},
                  },
                  'required': ['kind', 'of', 'goal'],
                  'additionalProperties': false,
                },
              },
              'folder_id': _string(nullable: true),
              'new_folder': {
                'anyOf': [
                  {
                    'type': 'object',
                    'properties': {'name': _string(), 'icon': _string()},
                    'required': ['name', 'icon'],
                    'additionalProperties': false,
                  },
                  {'type': 'null'},
                ],
              },
              'tags': {'type': 'array', 'items': _string()},
              'reminder': _string(nullable: true),
            },
            'required': ['title', 'body', 'charts', 'folder_id', 'new_folder', 'tags', 'reminder'],
            'additionalProperties': false,
          },
        },
        'search': {'type': 'array', 'items': _string()},
        'sources': {'type': 'array', 'items': _string()},
      },
      'required': ['notes', 'search', 'sources'],
      'additionalProperties': false,
    },
  },
};

String? _text(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;

List<Object?> _list(Object? value) => value is List ? value : const [];

const _knownData = {'weight', 'sleep', 'steps', 'water', 'pulse', 'workout', 'money', 'income'};

/// Графики из ответа: ключ данных — из списка (или его название), не больше четырёх.
List<ChartSpec> _charts(Object? raw, AskContext context) {
  final byName = {for (final one in context.data) one.name.toLowerCase(): one.key};
  final keys = {..._knownData, for (final one in context.data) one.key};
  final charts = <ChartSpec>[];
  for (final one in _list(raw)) {
    if (one is! Map<String, Object?>) continue;
    final said = _text(one['of']), kind = ChartKind.values.where((kind) => kind.name == one['kind']).firstOrNull;
    final of = said == null ? null : (keys.contains(said) ? said : byName[said.toLowerCase()]);
    if (of == null || kind == null || charts.length == 4) continue;
    final goal = one['goal'];
    // частей у веса нет: кольцо заменяет вид, который показателю подходит
    final fit = kind == ChartKind.ring && of != 'money' && of != 'workout' ? kindFor(of) : kind;
    charts.add(ChartSpec(kind: fit, of: of, unit: of == 'weight' ? 'kg' : null, goal: fit == ChartKind.line && goal is num && goal > 0 ? goal.toDouble() : null));
  }
  return charts;
}

/// Ответ модели после проверки. null — ответ не разобрался вовсе. Чужие папки и источники,
/// прошедшее время, чужие иконки и лишние заметки отбрасываются.
AskAnswer? parseAskAnswer(String content, AskContext context, {bool Function(String icon)? isIcon}) {
  final json = firstJsonObject(content);
  if (json == null) return null;
  final folderIds = {for (final folder in context.folders) folder.id};
  // модель иногда отвечает именем папки или путём «Дом / Кухня» вместо id
  final byName = {for (final folder in context.folders) folder.name.trim().toLowerCase(): folder.id};
  String? folderOf(Object? raw) {
    final answered = _text(raw);
    if (answered == null) return null;
    return folderIds.contains(answered) ? answered : byName[answered.toLowerCase()];
  }

  DateTime? reminderOf(Object? raw) {
    final parsed = DateTime.tryParse(_text(raw) ?? '');
    if (parsed == null) return null;
    // день без часа модель ставит полночью: звенит в 9 утра, как в строке
    final at = parsed.hour == 0 && parsed.minute == 0 && parsed.second == 0 ? DateTime(parsed.year, parsed.month, parsed.day, 9) : parsed;
    return at.isAfter(context.now) ? at : null;
  }

  final notes = <AskNote>[];
  for (final raw in _list(json['notes'])) {
    if (notes.length == askNotesLimit) break;
    if (raw is! Map<String, Object?>) continue;
    final title = _text(raw['title']) ?? '';
    final body = (raw['body'] is String ? raw['body'] as String : '').trim();
    final charts = _charts(raw['charts'], context);
    if (title.isEmpty && body.isEmpty && charts.isEmpty) continue;
    final folder = raw['new_folder'];
    final folderName = folder is Map<String, Object?> ? _text(folder['name']) : null;
    final icon = folder is Map<String, Object?> ? _text(folder['icon']) : null;
    final tags = <String>[];
    for (final tag in _list(raw['tags'])) {
      final name = tag is String ? normalizeTagName(tag) : '';
      if (name.isNotEmpty && !tags.contains(name)) tags.add(name);
    }
    final folderId = folderOf(raw['folder_id']);
    notes.add(
      AskNote(
        title: title,
        body: body,
        folderId: folderId,
        newFolder: folderId == null && folderName != null ? NewFolder(name: folderName, icon: icon != null && (isIcon?.call(icon) ?? true) ? icon : 'folder') : null,
        tagNames: tags,
        reminder: reminderOf(raw['reminder']),
        charts: charts,
      ),
    );
  }
  final foundIds = {for (final note in context.found ?? const <FoundNote>[]) note.id};
  return AskAnswer(
    notes: notes,
    search: [for (final query in _list(json['search'])) ?_text(query)].take(askSearchLimit).toList(),
    sources: {for (final id in _list(json['sources'])) if (id is String && foundIds.contains(id)) id}.toList(),
  );
}
