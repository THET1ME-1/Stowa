import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/data/repositories/folders_repository.dart';
import 'package:stowa/features/composer/line_controller.dart';

TextEditingValue _typed(String text) => TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));

void main() {
  final now = DateTime(2026, 11, 2, 10);
  late LineController line;

  setUp(() => line = LineController(clock: () => now));
  tearDown(() => line.dispose());

  // тестировщик 22.11: «когда пишешь длинный текст, приложение лагает, 10 FPS» — время, место,
  // язык и папка разбирались по всему тексту на каждую букву
  group('длинный текст разбирается, когда набор стих', () {
    final long = List.filled(80, 'мысль про ремонт в ванной').join(' ');

    test('короткий текст — сразу, как раньше', () {
      line.value = _typed('завтра в 9 позвонить мастеру');
      expect(line.reminder, isNotNull);
      expect(line.settled, isTrue);
    });

    test('длинный — время и место из текста на момент паузы; settle() — по нынешнему', () {
      line.value = _typed(long);
      expect(line.reminder, isNull);
      line.value = _typed('$long завтра в 9 позвонить мастеру');
      expect(line.settled, isFalse);
      expect(line.reminder, isNull, reason: 'буквы ещё идут — разбор прежний');
      line.settle();
      expect(line.settled, isTrue);
      expect(line.reminder?.at, DateTime(2026, 11, 3, 9));
    });

    test('набор в длинном тексте не разбирает его на каждую букву', () {
      var parses = 0;
      final counted = LineController(clock: () {
        parses++;
        return now;
      });
      addTearDown(counted.dispose);
      counted.value = _typed(long);
      counted.reminder;
      parses = 0;
      var text = long;
      for (var letter = 0; letter < 30; letter++) {
        text += 'а';
        counted.value = _typed(text);
        // так строка спрашивает на каждом кадре: чип, подсветка, план сохранения
        counted.reminder;
        counted.placeCue;
      }
      expect(parses, 0);
      counted.settle();
      counted.reminder;
      expect(parses, 1);
    });

    test('после отправки новый длинный текст разбирается сам, а не по прошлой заметке', () {
      line.value = _typed('$long завтра в 9');
      expect(line.reminder, isNotNull);
      line.reset();
      line.value = _typed(long);
      expect(line.settled, isTrue);
      expect(line.reminder, isNull);
      line.restore(text: '$long послезавтра в 10', tags: const []);
      expect(line.settled, isTrue);
      expect(line.reminder?.at, DateTime(2026, 11, 4, 10));
    });

    testWidgets('пока длинный текст не разобран, подчёркнутых кусков времени нет — позиции были бы чужие', (tester) async {
      line.value = _typed('$long завтра в 9');
      line.settle();
      line.value = _typed('завтра в 9 $long');
      expect(line.settled, isFalse);
      late TextSpan span;
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
        span = line.buildTextSpan(context: context, withComposing: false);
        return const SizedBox();
      })));
      final dotted = <String>[];
      span.visitChildren((child) {
        if ((child as TextSpan).style?.decorationStyle == TextDecorationStyle.dotted) dotted.add(child.text!);
        return true;
      });
      expect(dotted, isEmpty);
    });
  });

  // хозяин 09.12: в строке разметка списков должна вести себя как в заметке — значок нумерованного
  // и вложенного пункта приглушён так же, как «- »
  Future<List<TextSpan>> drawn(WidgetTester tester) async {
    late TextSpan span;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      span = line.buildTextSpan(context: context, withComposing: false);
      return const SizedBox();
    })));
    final pieces = <TextSpan>[];
    span.visitChildren((child) {
      if (child is TextSpan && child.text != null) pieces.add(child);
      return true;
    });
    return pieces;
  }

  TextSpan pieceOf(List<TextSpan> pieces, String text) => pieces.firstWhere((piece) => piece.text == text);

  testWidgets('значки всех списков приглушены, как в заметке', (tester) async {
    line.value = _typed('1. первое\n  - вложенный\n* звёздочка\n• точка\n2) второе\n- [ ] дело');
    final pieces = await drawn(tester);
    for (final lead in ['1. ', '  - ', '* ', '• ', '2) ', '- [ ] ']) {
      expect(pieceOf(pieces, lead).style?.color, isNotNull, reason: lead);
    }
  });

  // хозяин 09.12: в строке «Жирный» ставил серые ** вокруг обычного слова, а в заметке слово жирное
  testWidgets('текст в строке выглядит как в заметке: жирное, курсив, зачёркнутое, заголовок, сделанное', (tester) async {
    line.value = _typed('## План\nкупить **хлеб** и _сыр_, ~~кефир~~\n- [x] молоко\nконец');
    final pieces = await drawn(tester);
    expect(pieceOf(pieces, 'хлеб').style?.fontWeight, FontWeight.w700);
    expect(pieceOf(pieces, 'сыр').style?.fontStyle, FontStyle.italic);
    expect(pieceOf(pieces, 'кефир').style?.decoration, TextDecoration.lineThrough);
    expect(pieceOf(pieces, 'План').style?.fontWeight, FontWeight.w700);
    expect(pieceOf(pieces, 'молоко').style?.decoration, TextDecoration.lineThrough);
    // курсор в другой строке: звёздочки и решётки спрятаны, как в заметке
    expect(pieceOf(pieces, '**').style?.color, Colors.transparent);
    expect(pieceOf(pieces, '## ').style?.color, Colors.transparent);
  });

  testWidgets('дата в жирном: и жирная, и подчёркнута точками', (tester) async {
    line.value = _typed('**завтра в 9** позвонить');
    final pieces = await drawn(tester);
    final date = pieces.where((piece) => piece.style?.decorationStyle == TextDecorationStyle.dotted).toList();
    expect(date, isNotEmpty);
    expect(date.every((piece) => piece.style?.fontWeight == FontWeight.w700), isTrue);
  });

  test('«после работы» — по концу рабочего дня из настроек', () {
    final mine = LineController(clock: () => now, workEnd: () => 17 * 60 + 30);
    addTearDown(mine.dispose);
    mine.value = _typed('после работы забрать посылку');
    expect(mine.reminder!.at, DateTime(2026, 11, 2, 17, 30));
  });

  test('дописанный тег с пробелом уходит из текста в чип', () {
    line.value = _typed('купить хлеб #дом ');
    expect(line.text, 'купить хлеб ');
    expect(line.tags, ['дом']);
    expect(line.selection.baseOffset, line.text.length);
  });

  test('тег в конце пункта и перенос: строки не склеиваются, тег в чипах', () {
    line.value = _typed('- молоко #еда\n- хлеб');
    line.value = _typed('- молоко #еда\n- хлеб ');
    expect(line.text, '- молоко\n- хлеб ');
    expect(line.tags, ['еда']);
  });

  test('тег один на своей строке уходит вместе со строкой', () {
    line.value = _typed('#еда\nмолоко');
    line.value = _typed('#еда\nмолоко ');
    expect(line.text, 'молоко ');
    expect(line.tags, ['еда']);
  });

  test('тег посреди строки уходит с пробелом за ним', () {
    line.value = _typed('купить #еда молоко');
    expect(line.text, 'купить молоко');
  });

  test('при сохранении метки забираются из текста: тег в чипы, имя папки отдельно', () {
    line.value = _typed('@референс #фото_груди Это фото #лето');
    expect(line.takeMarks(), 'референс');
    expect(line.tags, ['фото_груди', 'лето']);
    expect(line.text, 'Это фото');
  });

  test('метки на своих строках уходят вместе со строкой, пустых строк не остаётся', () {
    line.value = _typed('@референс\n#фото_груди\nЭто фото\nещё строка #лето');
    expect(line.takeMarks(), 'референс');
    expect(line.tags, ['фото_груди', 'лето']);
    expect(line.text, 'Это фото\nещё строка');
  });

  test('метка посреди текста на своей строке не склеивает соседние', () {
    line.value = _typed('первая\n#дом\nвторая');
    line.takeMarks();
    expect(line.text, 'первая\nвторая');
  });

  test('без папок в строке «@слово» остаётся текстом, тег всё равно забирается', () {
    final locked = LineController(clock: () => now, folderMarks: false);
    addTearDown(locked.dispose);
    locked.value = _typed('@референс Это фото #лето');
    expect(locked.takeMarks(), isNull);
    expect(locked.tags, ['лето']);
    expect(locked.text, '@референс Это фото');
  });

  test('цвет и почта при сохранении остаются текстом', () {
    line.value = _typed('фон #FF0000 пиши на me@mail.ru');
    expect(line.takeMarks(), isNull);
    expect(line.tags, isEmpty);
    expect(line.text, 'фон #FF0000 пиши на me@mail.ru');
  });

  test('существующая папка из «@имя» при сохранении встаёт чипом', () {
    const car = FolderCard(id: 'car', name: 'Машина', icon: 'folder', shape: 'pill', count: 0, covers: [], recentTitles: [], createdByAi: false);
    final known = LineController(clock: () => now, resolveFolder: (name) => name == 'машина' ? car : null);
    addTearDown(known.dispose);
    known.value = _typed('летняя резина @Машина');
    expect(known.takeMarks(), isNull);
    expect(known.folder, car);
    expect(known.text, 'летняя резина');
  });

  test('тег без пробела после ещё пишется и остаётся в тексте', () {
    line.value = _typed('купить хлеб #до');
    expect(line.text, 'купить хлеб #до');
    expect(line.tags, isEmpty);
  });

  test('цвет вида #FF0000 тегом не становится', () {
    line.value = _typed('фон #FF0000 ');
    expect(line.text, 'фон #FF0000 ');
    expect(line.tags, isEmpty);
  });

  test('повтор тега не даёт второго чипа', () {
    line.value = _typed('#Дом ');
    line.value = _typed('#дом ');
    expect(line.tags, ['дом']);
    expect(line.text, '');
  });

  test('тег из середины строки вырезается, курсор остаётся у места правки', () {
    line.value = const TextEditingValue(text: 'купить #дом хлеб', selection: TextSelection.collapsed(offset: 12));
    expect(line.text, 'купить хлеб');
    expect(line.tags, ['дом']);
    expect(line.selection.baseOffset, 7);
  });

  test('дата в тексте даёт напоминание, крестик его снимает', () {
    line.value = _typed('23 декабря 13:00 зубной');
    expect(line.reminder?.at, DateTime(2026, 12, 23, 13));
    line.dismissReminder();
    expect(line.reminder, isNull);
  });

  test('после отправки строка пустая и снова ищет даты', () {
    line.value = _typed('#дом завтра в 9 ');
    line.dismissReminder();
    line.reset();
    expect(line.text, '');
    expect(line.tags, isEmpty);
    line.value = _typed('завтра в 9 позвонить');
    expect(line.reminder, isNotNull);
  });

  test('убрать чип тега', () {
    line.value = _typed('#дом #кино ');
    line.removeTag('дом');
    expect(line.tags, ['кино']);
  });

  test('@папка с пробелом встаёт чипом папки, незнакомая остаётся текстом', () {
    const refs = FolderCard(id: 'refs', name: 'Референсы', icon: 'palette', shape: 'squircle', count: 0, covers: [], recentTitles: [], createdByAi: false);
    line.resolveFolder = (name) => name == 'референсы' ? refs : null;
    line.value = _typed('лампа @Референсы ');
    expect(line.folder?.id, 'refs');
    expect(line.text, 'лампа ');
    line.value = _typed('почта @нигде ');
    expect(line.text, 'почта @нигде ');
  });

  test('@ с пробелом не хватает папку по началу слова, только по точному имени', () {
    const radio = FolderCard(id: 'radio', name: 'Беспроводные наушники', icon: 'headphones', shape: 'pill', count: 0, covers: [], recentTitles: [], createdByAi: false);
    const car = FolderCard(id: 'car', name: 'Машина', icon: 'directions_car', shape: 'pill', count: 0, covers: [], recentTitles: [], createdByAi: false);
    line.resolveFolder = (name) => [radio, car].where((folder) => folder.name.toLowerCase() == name).firstOrNull;
    line.value = _typed('@Беспроводные ');
    expect(line.folder, isNull);
    expect(line.text, '@Беспроводные ');
    line.value = _typed('@машина ');
    expect(line.folder?.id, 'car');
  });

  test('стирание в начале снимает чипы с конца: теги, потом папка', () {
    const car = FolderCard(id: 'car', name: 'Машина', icon: 'directions_car', shape: 'pill', count: 0, covers: [], recentTitles: [], createdByAi: false);
    line.chooseFolder(car);
    line.addTag('шины');
    expect(line.dropLastChip(), isTrue);
    expect(line.tags, isEmpty);
    expect(line.dropLastChip(), isTrue);
    expect(line.folder, isNull);
    expect(line.dropLastChip(), isFalse);
  });

  test('«Отменить» возвращает текст и чипы', () {
    line.restore(text: 'зубной завтра', tags: ['здоровье']);
    expect(line.text, 'зубной завтра');
    expect(line.tags, ['здоровье']);
    expect(line.selection.baseOffset, line.text.length);
  });

  test('кнопка # вставляет знак через пробел от слова', () {
    line.value = _typed('лампа');
    line.insertAtCaret('#', spaced: true);
    expect(line.text, 'лампа #');
  });

  testWidgets('дата в строке подчёркнута точками', (tester) async {
    line.value = _typed('зубной 23 декабря 13:00');
    late TextSpan span;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      span = line.buildTextSpan(context: context, withComposing: false);
      return const SizedBox();
    })));
    final dotted = <String>[];
    span.visitChildren((child) {
      final style = (child as TextSpan).style;
      if (style?.decorationStyle == TextDecorationStyle.dotted) dotted.add(child.text!);
      return true;
    });
    expect(dotted, ['23 декабря 13:00']);
  });

  testWidgets('день и время порознь подчёркнуты каждый, слова между ними — нет', (tester) async {
    line.value = _typed('Завтра военная кафедра в 14:00');
    late TextSpan span;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      span = line.buildTextSpan(context: context, withComposing: false);
      return const SizedBox();
    })));
    final dotted = <String>[];
    span.visitChildren((child) {
      final style = (child as TextSpan).style;
      if (style?.decorationStyle == TextDecorationStyle.dotted) dotted.add(child.text!);
      return true;
    });
    expect(dotted, ['Завтра', 'в 14:00']);
  });

  testWidgets('[[ссылка]] в строке как в Obsidian: курсор снаружи — видно только название ссылкой', (tester) async {
    line.value = const TextEditingValue(text: 'See [[Buy milk]] ok', selection: TextSelection.collapsed(offset: 19));
    late TextSpan span;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      span = line.buildTextSpan(context: context, withComposing: false);
      return const SizedBox();
    })));
    final hidden = <String>[];
    final linked = <String>[];
    span.visitChildren((child) {
      final style = (child as TextSpan).style;
      if ((style?.fontSize ?? 16) < 1) hidden.add(child.text!);
      if (style?.decoration == TextDecoration.underline && style?.decorationStyle != TextDecorationStyle.dotted) linked.add(child.text!);
      return true;
    });
    expect(hidden, ['[[', ']]']);
    expect(linked, ['Buy milk']);
  });

  // куски строки, подсвеченные фоном как тег или папка, которые пишутся сейчас
  Future<List<String>> highlighted(WidgetTester tester, LineController from) async {
    late TextSpan span;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      span = from.buildTextSpan(context: context, withComposing: false);
      return const SizedBox();
    })));
    final marked = <String>[];
    span.visitChildren((child) {
      if ((child as TextSpan).style?.backgroundColor != null) marked.add(child.text!);
      return true;
    });
    return marked;
  }

  testWidgets('папка, которую пишут, подсвечена фоном', (tester) async {
    line.value = _typed('масло @маш');
    expect(await highlighted(tester, line), ['@маш']);
  });

  testWidgets('строка без папок «@слово» не подсвечивает, а тег — да', (tester) async {
    final quiet = LineController(clock: () => now, folderMarks: false);
    addTearDown(quiet.dispose);
    quiet.value = _typed('масло @маш');
    expect(await highlighted(tester, quiet), isEmpty);
    quiet.value = _typed('масло #маш');
    expect(await highlighted(tester, quiet), ['#маш']);
  });

  test('в режиме «Попросить ИИ» дата и место — часть поручения, не напоминание', () {
    line.value = _typed('распиши дела на неделю, напомни дома в пятницу в 10');
    expect(line.reminder, isNotNull);
    line.asking = true;
    expect(line.reminder, isNull);
    expect(line.placeCue, isNull);
    expect(line.hasChips, isTrue);
    // стирание в начале строки снимает режим, как чип
    expect(line.dropLastChip(), isTrue);
    expect(line.asking, isFalse);
    expect(line.reminder, isNotNull);
  });

  test('отправка сбрасывает режим, «Отменить» возвращает', () {
    line.asking = true;
    line.reset();
    expect(line.asking, isFalse);
    line.restore(text: 'составь план', tags: const [], asking: true);
    expect(line.asking, isTrue);
  });
}
