import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/ai_contract.dart';
import 'package:stowa/domain/ask_contract.dart';
import 'package:stowa/domain/chart.dart';

void main() {
  final now = DateTime(2026, 12, 21, 12);
  final context = AskContext(
    request: 'Составь список покупок на неделю',
    folders: const [FolderForAi(id: 'food', name: 'Еда'), FolderForAi(id: 'work', name: 'Работа / Продажи')],
    tags: const [TagForAi(name: 'покупки', count: 3)],
    now: now,
    timeZone: 'Europe/Chisinau',
  );
  final withFound = AskContext(
    request: 'Собери отчёт о продажах из заметок',
    folders: context.folders,
    tags: context.tags,
    now: now,
    timeZone: 'Europe/Chisinau',
    found: [FoundNote(id: 'sale-1', title: 'Продал велосипед', text: 'Продал велосипед за 3000 лей', folderName: 'Работа / Продажи', createdAt: DateTime(2026, 12, 3))],
  );

  Map<String, Object?> note(Map<String, Object?> json) => {'title': 'Покупки', 'body': '- [ ] молоко', 'folder_id': null, 'new_folder': null, 'tags': <String>[], 'reminder': null, ...json};
  String answer({List<Map<String, Object?>> notes = const [], List<String> search = const [], List<String> sources = const []}) =>
      jsonEncode({'notes': notes, 'search': search, 'sources': sources});

  test('заметка с папкой по id, тегами и напоминанием', () {
    final parsed = parseAskAnswer(
      answer(notes: [note({'folder_id': 'food', 'tags': ['Покупки', 'еда'], 'reminder': '2026-12-22T10:00:00'})]),
      context,
    )!;
    expect(parsed.notes, hasLength(1));
    final one = parsed.notes.single;
    expect(one.title, 'Покупки');
    expect(one.body, '- [ ] молоко');
    expect(one.folderId, 'food');
    expect(one.tagNames, ['покупки', 'еда']);
    expect(one.reminder, DateTime(2026, 12, 22, 10));
  });

  test('папка по имени и по пути узнаётся, чужая отбрасывается', () {
    final parsed = parseAskAnswer(
      answer(notes: [note({'folder_id': 'Еда'}), note({'folder_id': 'работа / продажи'}), note({'folder_id': 'нет-такой'})]),
      context,
    )!;
    expect([for (final one in parsed.notes) one.folderId], ['food', 'work', null]);
  });

  test('новая папка с иконкой, чужая иконка заменяется', () {
    final parsed = parseAskAnswer(
      answer(notes: [note({'new_folder': {'name': 'Дача', 'icon': 'не-иконка'}})]),
      context,
      isIcon: (icon) => icon == 'yard',
    )!;
    expect(parsed.notes.single.newFolder?.name, 'Дача');
    expect(parsed.notes.single.newFolder?.icon, 'folder');
  });

  test('прошедшее время отбрасывается, полночь становится девятью утра', () {
    final parsed = parseAskAnswer(answer(notes: [note({'reminder': '2026-12-20T10:00:00'}), note({'reminder': '2026-12-23T00:00:00'})]), context)!;
    expect(parsed.notes[0].reminder, isNull);
    expect(parsed.notes[1].reminder, DateTime(2026, 12, 23, 9));
  });

  test('не больше десяти заметок, пустые выбрасываются', () {
    final parsed = parseAskAnswer(
      answer(notes: [note({'title': ' ', 'body': ''}), for (var index = 0; index < 12; index++) note({'title': 'Заметка $index'})]),
      context,
    )!;
    expect(parsed.notes, hasLength(askNotesLimit));
    expect(parsed.notes.first.title, 'Заметка 0');
  });

  test('заметка без заголовка берёт первую строку текста', () {
    final parsed = parseAskAnswer(answer(notes: [note({'title': '', 'body': 'Дела на завтра\n- [ ] позвонить'})]), context)!;
    expect(parsed.notes.single.title, isEmpty);
    expect(parsed.notes.single.body, startsWith('Дела на завтра'));
  });

  test('поиск — не больше четырёх запросов и без пустых', () {
    final parsed = parseAskAnswer(answer(search: ['продажи', ' ', 'продал', 'клиент', 'выручка', 'сделка']), context)!;
    expect(parsed.notes, isEmpty);
    expect(parsed.search, ['продажи', 'продал', 'клиент', 'выручка']);
  });

  test('источники — только из найденных заметок', () {
    final parsed = parseAskAnswer(answer(notes: [note({'title': 'Отчёт'})], sources: ['sale-1', 'выдуманная']), withFound)!;
    expect(parsed.sources, ['sale-1']);
    expect(parseAskAnswer(answer(notes: [note({})], sources: ['sale-1']), context)!.sources, isEmpty);
  });

  test('ответ в ограде и с текстом вокруг разбирается', () {
    final parsed = parseAskAnswer('Вот:\n```json\n${answer(notes: [note({})])}\n```', context);
    expect(parsed?.notes, hasLength(1));
    expect(parseAskAnswer('не json', context), isNull);
  });

  test('в сообщении поручение, папки, сейчас и найденные заметки', () {
    final first = jsonEncode(buildAskMessages(context));
    expect(first, contains('Составь список покупок на неделю'));
    expect(first, contains('food: Еда'));
    expect(first, contains('2026-12-21T12:00:00.000'));
    expect(first, isNot(contains('Найденные заметки')));
    final second = jsonEncode(buildAskMessages(withFound));
    expect(second, contains('Найденные заметки'));
    expect(second, contains('sale-1'));
    expect(second, contains('Продал велосипед за 3000 лей'));
  });

  test('длинная найденная заметка урезается', () {
    final long = AskContext(
      request: 'итог',
      folders: const [],
      tags: const [],
      now: now,
      timeZone: 'UTC',
      found: [FoundNote(id: 'a', title: 'Длинная', text: 'x' * 5000, createdAt: now)],
    );
    final text = jsonEncode(buildAskMessages(long));
    expect(RegExp('x+').allMatches(text).map((match) => match.end - match.start).reduce((a, b) => a > b ? a : b), askFoundTextLimit);
  });

  test('графики: вид и что считать из списка данных, чужое отбрасывается, чисел модель не пишет', () {
    final data = AskContext(
      request: 'сделай сводку здоровья с графиками',
      folders: const [],
      tags: const [],
      now: now,
      timeZone: 'UTC',
      data: const [DataForAi(key: 'weight', name: 'Вес', unit: 'кг', count: 34, last: '84,6'), DataForAi(key: 'x:настроен', name: 'Настроение', count: 12)],
    );
    final text = jsonEncode(buildAskMessages(data));
    expect(text, contains('weight: Вес, кг (34'));
    final parsed = parseAskAnswer(
      answer(notes: [
        note({
          'charts': [
            {'kind': 'line', 'of': 'weight', 'goal': 80},
            {'kind': 'bars', 'of': 'Настроение', 'goal': null},
            {'kind': 'line', 'of': 'выдумка', 'goal': null},
            {'kind': 'плакат', 'of': 'weight', 'goal': null},
          ],
        }),
      ]),
      data,
    )!;
    expect([for (final one in parsed.notes.single.charts) (one.kind, one.of, one.goal)], [(ChartKind.line, 'weight', 80.0), (ChartKind.bars, 'x:настроен', null)]);
    // заметка только из графика — не пустая
    final only = parseAskAnswer(answer(notes: [note({'title': '', 'body': '', 'charts': [{'kind': 'ring', 'of': 'money', 'goal': null}]})]), data)!;
    expect(only.notes.single.charts.single.of, 'money');
  });

  test('схема строгая и требует все поля', () {
    final format = askResponseFormat();
    final schema = (format['json_schema'] as Map)['schema'] as Map;
    expect(schema['required'], ['notes', 'search', 'sources']);
    final noteSchema = ((schema['properties'] as Map)['notes'] as Map)['items'] as Map;
    expect(noteSchema['required'], ['title', 'body', 'charts', 'folder_id', 'new_folder', 'tags', 'reminder']);
  });
}
