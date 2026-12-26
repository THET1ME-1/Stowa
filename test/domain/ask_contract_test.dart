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

  // хозяин 23.12.2026: «кроме 2 штук ничего нельзя делать, пишет не может и неоткуда брать данные»
  test('графики: вид не подменяется, а свои числа берутся из текста заметки', () {
    List<(ChartKind, String, double?)> charts(String body, List<Map<String, Object?>> said) =>
        [for (final one in parseAskAnswer(answer(notes: [note({'body': body, 'charts': said})]), context)!.notes.single.charts) (one.kind, one.of, one.goal)];
    expect(charts('', [for (final kind in ['ring', 'path', 'levels', 'days']) {'kind': kind, 'of': 'weight', 'goal': 80}]), [
      (ChartKind.ring, 'weight', null),
      (ChartKind.path, 'weight', 80.0),
      (ChartKind.levels, 'weight', 80.0),
      (ChartKind.days, 'weight', null),
    ]);
    const budget = '- Аренда: 300\n- Еда: 200';
    expect(charts(budget, [{'kind': 'ring', 'of': 'note', 'goal': null}, {'kind': 'bars', 'of': 'budget', 'goal': null}]), [(ChartKind.ring, 'note', null), (ChartKind.bars, 'note', null)]);
    expect(charts('слова без чисел', [{'kind': 'bars', 'of': 'budget', 'goal': null}]), isEmpty);
    final system = (buildAskMessages(context).first['content'] as String);
    for (final kind in ChartKind.values) {
      expect(system, contains('${kind.name} ('));
    }
  });

  test('схема строгая и требует все поля', () {
    final format = askResponseFormat();
    final schema = (format['json_schema'] as Map)['schema'] as Map;
    expect(schema['required'], (schema['properties'] as Map).keys.toList());
    expect(schema['required'], containsAll(['notes', 'edits', 'delete', 'search', 'sources', 'answer', 'count']));
    final edits = ((schema['properties'] as Map)['edits'] as Map)['items'] as Map;
    expect(edits['required'], (edits['properties'] as Map).keys.toList());
    final noteSchema = ((schema['properties'] as Map)['notes'] as Map)['items'] as Map;
    expect(noteSchema['required'], ['title', 'body', 'charts', 'folder_id', 'new_folder', 'tags', 'reminder', 'remind_before', 'attach']);
  });

  test('за сколько напомнить: список минут по порядку, пусто и чепуха — не сказано', () {
    List<int>? leads(Object? raw) => parseAskAnswer(answer(notes: [note({'reminder': '2026-12-22T12:00:00', 'remind_before': raw})]), context)!.notes.single.remindBefore;
    expect(leads([60, 1440, 60]), [1440, 60]);
    expect(leads([0]), [0]);
    expect(leads(<int>[]), isNull);
    expect(leads(null), isNull);
    expect(leads([-5, 'час', 99999999]), isNull);
  });

  group('ответ на вопрос', () {
    Map<String, Object?> count(Map<String, Object?> json) => {'of': 'money', 'word': null, 'group': null, 'from': null, 'to': null, 'how': 'sum', ...json};
    AskAnswer parse(List<Object?> counts) => parseAskAnswer(jsonEncode({'answer': 'Ушло {1}', 'count': counts}), context)!;

    test('счёт проверяется: чужой ключ и вид не принимаются, место в ответе остаётся за ним', () {
      final parsed = parse([
        count({'word': 'такси', 'group': 'transport', 'from': '2026-12-01', 'to': '2026-12-21'}), count({'of': 'карма'}), count({'how': 'угадай'}), count({'group': 'чужая', 'from': 'вчера'}), 'чушь', //
      ]);
      expect([for (final one in parsed.counts) one == null], [false, true, true, false, true]);
      final taxi = parsed.counts.first!;
      // последний день периода входит в него целиком
      expect((taxi.word, taxi.group, taxi.from, taxi.to), ('такси', 'transport', DateTime(2026, 12), DateTime(2026, 12, 22)));
      expect((parsed.counts[3]!.group, parsed.counts[3]!.from), (null, null));
      expect(parsed.isEmpty, isTrue);
    });

    test('числа встают на места, пустое место — прочерк', () {
      expect(fillAnswer('Ушло {1}, из них {2} и {3}', ['240 лей', null]), 'Ушло 240 лей, из них — и —');
    });

    test('число ответа должно быть в заметках, их датах или вопросе', () {
      expect(answerGrounded('Продал 3 декабря за 3 000 лей', withFound), isTrue);
      expect(answerGrounded('Продал за {1}', withFound), isTrue);
      expect(answerGrounded('Продал за 3500 лей', withFound), isFalse);
    });
  });

  group('правка и удаление', () {
    final shown = AskContext(
      request: 'Отметь купленным молоко',
      folders: context.folders,
      tags: context.tags,
      now: now,
      timeZone: 'Europe/Chisinau',
      chosenFolder: 'Еда',
      chosenTags: const ['дом'],
      found: [
        FoundNote(id: 'list', title: 'Покупки', text: '- [ ] молоко', createdAt: now, tags: const ['покупки'], reminder: DateTime(2026, 12, 25, 9)),
        FoundNote(id: 'long', title: 'Дневник', text: 'начало\n[…]', whole: false, createdAt: now),
        FoundNote(id: 'board', title: 'Холст', text: '', editable: false, createdAt: now),
        FoundNote(id: 'far', title: 'Старая', text: '', brief: true, createdAt: now),
      ],
    );
    Map<String, Object?> edit(String id, [Map<String, Object?> json = const {}]) => {
      'id': id, 'title': null, 'body': null, 'replace': <Object?>[], 'append': null, 'folder_id': null, 'new_folder': null, //
      'add_tags': <String>[], 'remove_tags': <String>[], 'reminder': null, ...json,
    };
    AskAnswer parse(Map<String, Object?> json, [AskContext? inside]) => parseAskAnswer(jsonEncode({'notes': <Object?>[], 'search': <Object?>[], 'sources': <Object?>[], ...json}), inside ?? shown)!;

    test('модель видит метки, напоминание, выбранную папку и что показано не целиком', () {
      final text = (buildAskMessages(shown).last['content'] as String);
      expect(text, contains('#покупки'));
      expect(text, contains('напоминание 2026-12-25T09:00:00.000'));
      expect(text, contains('показано не целиком'));
      expect(text, contains('текст не правится'));
      expect(text, contains('Выбрана папка: Еда'));
      expect(text, contains('Выбраны теги: дом'));
      expect(text, contains('far'));
    });

    test('замены, дописанное, папка, метки и напоминание', () {
      final one = parse({
        'edits': [
          edit('list', {
            'title': 'Продукты',
            'replace': [{'find': '- [ ] молоко', 'with': '- [x] молоко', 'everywhere': false}, {'find': '', 'with': 'x', 'everywhere': false}],
            'append': '- [ ] сыр',
            'folder_id': 'food',
            'add_tags': ['#Еда'],
            'remove_tags': ['покупки'],
            'reminder': '2026-12-24T00:00:00',
          }),
        ],
      }).edits.single;
      expect(one.title, 'Продукты');
      expect([for (final change in one.replace) (change.find, change.replace)], [('- [ ] молоко', '- [x] молоко')]);
      expect(one.append, '- [ ] сыр');
      expect(one.folderId, 'food');
      expect(one.addTags, ['еда']);
      expect(one.removeTags, ['покупки']);
      expect(one.reminder, DateTime(2026, 12, 24, 9));
      expect(one.clearReminder, isFalse);
      expect(parse({'edits': [edit('list', {'reminder': 'none'})]}).edits.single.clearReminder, isTrue);
      // «напоминай ещё и за день»: одно «за сколько» — тоже правка
      expect(parse({'edits': [edit('list', {'remind_before': [1440, 60]})]}).edits.single.remindBefore, [1440, 60]);
    });

    test('чужие и ненайденные заметки, пустые правки отбрасываются', () {
      final answer = parse({
        'edits': [edit('stranger', {'append': 'x'}), edit('list')],
        'delete': ['stranger', 'list', 'list', 7],
      });
      expect(answer.edits, isEmpty);
      expect(answer.delete, ['list']);
      expect(answer.isEmpty, isFalse);
      // без найденных заметок править нечего: первый шаг ничего не меняет
      expect(parse({'edits': [edit('list', {'append': 'x'})], 'delete': ['list']}, context).isEmpty, isTrue);
    });

    test('новый текст целиком — только у показанной целиком, у холста текст не правится', () {
      final answer = parse({'edits': [edit('long', {'body': 'коротко'}), edit('far', {'body': 'x', 'append': 'y'}), edit('board', {'append': 'x', 'folder_id': 'food'}), edit('list', {'body': 'коротко'})]});
      expect([for (final one in answer.edits) (one.id, one.body, one.append, one.folderId)], [('far', null, 'y', null), ('board', null, null, 'food'), ('list', 'коротко', null, null)]);
    });

    // так ответила живая модель 22.12.2026: номер вместе с датой из заголовка заметки
    test('номер, списанный вместе с хвостом заголовка, узнаётся', () {
      final answer = parse({'edits': [edit('list · 2026-12-20', {'append': 'x'})], 'delete': ['--- far', 'id: board'], 'sources': ['#long']});
      expect(answer.edits.single.id, 'list');
      expect(answer.delete, ['far', 'board']);
      expect(answer.sources, ['long']);
    });

    test('время с поясом становится местным', () {
      final at = parse({'edits': [edit('list', {'reminder': '2026-12-24T16:00:00Z'})]}).edits.single.reminder!;
      expect(at.isUtc, isFalse);
      expect(at.isAtSameMomentAs(DateTime.utc(2026, 12, 24, 16)), isTrue);
    });

    // и так: по записи на каждую строку
    test('несколько записей об одной заметке — одна правка', () {
      final one = parse({
        'edits': [
          edit('list', {'replace': [{'find': '- [ ] молоко', 'with': '- [x] молоко', 'everywhere': false}]}),
          edit('list', {'replace': [{'find': 'хлеб', 'with': 'батон', 'everywhere': false}], 'add_tags': ['еда']}),
          edit('list', {'append': '- [ ] сыр'}),
          edit('list', {'append': '- [ ] чай', 'folder_id': 'food'}),
        ],
      }).edits.single;
      expect(one.replace, hasLength(2));
      expect(one.append, '- [ ] сыр\n- [ ] чай');
      expect(one.addTags, ['еда']);
      expect(one.folderId, 'food');
    });

    test('удаляемая заметка не правится', () {
      final answer = parse({'edits': [edit('list', {'append': 'x'})], 'delete': ['list']});
      expect(answer.edits, isEmpty);
      expect(answer.delete, ['list']);
    });
  });

  // «вставить фото или файл, ИИ не работает одновременно с промтом» (22.12.2026)
  group('приложенные файлы', () {
    AskContext withFiles(List<AskFile> files, {List<FoundNote>? found}) =>
        AskContext(request: 'Обнови график веса', folders: const [], tags: const [], now: now, timeZone: 'Europe/Chisinau', files: files, found: found);
    Object? user(AskContext context) => buildAskMessages(context).last['content'];
    final list = FoundNote(id: 'list', title: 'Вес', text: 'график', createdAt: DateTime(2026, 12, 3));
    AskAnswer parse(Map<String, Object?> json, AskContext context) =>
        parseAskAnswer(jsonEncode({'notes': <Object?>[], 'edits': <Object?>[], 'delete': <Object?>[], 'search': <Object?>[], 'sources': <Object?>[], ...json}), context)!;

    test('текст файла — в сообщении под своим номером и именем, сообщение остаётся строкой', () {
      final text = user(withFiles(const [AskFile(name: 'вес.pdf', text: '01.12.2026 70,4'), AskFile(name: 'большой.txt', text: 'начало', whole: false)])) as String;
      expect(text, contains('Приложенные файлы:'));
      expect(text, contains('--- файл 1: вес.pdf\n01.12.2026 70,4'));
      expect(text, contains('--- файл 2: большой.txt · показано не целиком\nначало'));
    });

    test('без файлов раздела нет', () => expect(user(withFiles(const [])), isNot(contains('Приложенные файлы'))));

    test('картинки — частями сообщения по порядку, текст первым', () {
      final parts = user(withFiles(const [AskFile(name: 'чек.jpg', images: ['QUJD']), AskFile(name: 'скан.pdf', images: ['REVG', 'R0hJ'])])) as List;
      expect([for (final part in parts) (part as Map)['type']], ['text', 'image_url', 'image_url', 'image_url']);
      expect((parts[0] as Map)['text'], allOf(contains('--- файл 1: чек.jpg · картинка 1'), contains('--- файл 2: скан.pdf · картинки 2–3')));
      expect(((parts[1] as Map)['image_url'] as Map)['url'], 'data:image/jpeg;base64,QUJD');
    });

    test('непрочитанный файл назван непрочитанным', () {
      expect(user(withFiles(const [AskFile(name: 'архив.zip')])), contains('--- файл 1: архив.zip · содержимое прочитать нельзя'));
    });

    test('attach кладёт файл в заметку один раз, чужие номера отбрасываются', () {
      final context = withFiles(const [AskFile(name: 'a.pdf', text: 'x'), AskFile(name: 'b.pdf', text: 'y')], found: [list]);
      final answer = parse({
        'notes': [note({'attach': [1, 7, 0]})],
        'edits': [{'id': 'list', 'attach': [1, '2']}],
      }, context);
      expect(answer.notes.single.attach, [0]);
      expect(answer.edits.single.attach, [1]);
    });

    test('правка только из вложения — тоже правка, записи об одной заметке складываются', () {
      final context = withFiles(const [AskFile(name: 'a.pdf'), AskFile(name: 'b.pdf')], found: [list]);
      final answer = parse({'edits': [{'id': 'list', 'attach': [1]}, {'id': 'list', 'attach': [2]}]}, context);
      expect(answer.edits.single.attach, [0, 1]);
    });

    // хозяин 22.12.2026: «пусть любое прикреплённое будет всегда»
    test('что модель никуда не положила, идёт к первой заметке: файлы не теряются', () {
      const files = [AskFile(name: 'весы.jpg', images: ['QUJD']), AskFile(name: 'b.pdf', text: 'y')];
      expect(parse({'edits': [{'id': 'list', 'append': '- 22.12.2026 Вес: 70'}]}, withFiles(files, found: [list])).edits.single.attach, [0, 1]);
      expect(parse({'notes': [note({}), note({'attach': [2]})]}, withFiles(files)).notes.map((one) => one.attach), [[0], [1]]);
    });

    test('схема спрашивает номера файлов и у новых заметок, и у правок', () {
      final schema = ((askResponseFormat()['json_schema']! as Map)['schema'] as Map)['properties'] as Map;
      for (final part in ['notes', 'edits']) {
        expect(((schema[part] as Map)['items'] as Map)['required'], contains('attach'));
      }
    });
  });
}
