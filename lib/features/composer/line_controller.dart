import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../data/repositories/folders_repository.dart';
import '../../domain/item_kind.dart';
import '../../domain/line_query.dart';
import '../../domain/place_cue.dart';
import '../../domain/recurrence.dart';
import '../../domain/reminder_leads.dart' show defaultLeads, leadsOf;
import '../../domain/reminder_parser.dart';
import '../../domain/tag_name.dart';
import '../item/markdown_controller.dart';

// тег и папка по тем же правилам, что в тексте вещи, и уже с пробелом после
final _finishedMark = RegExp(r'(?<![\p{L}\p{N}_#@])([#@])([\p{L}\p{N}_][^\s#@]*)(?=\s)', unicode: true);
// то же, но и в самом конце строки: при сохранении пробела после метки может не быть
final _anyMark = RegExp(r'(?<![\p{L}\p{N}_#@])([#@])([\p{L}\p{N}_][^\s#@]*)(?=\s|$)', unicode: true);
// набираемая метка — там же, где на неё отвечают подсказки: в начале строки или после пробела.
// Иначе за тег сходил код цвета в `<span style="color:#FF66BA">`
final _typingMark = RegExp(r'(?<=^|\s)[#@][^\s#@]*$', unicode: true);
final _hexColor = RegExp(r'^[0-9a-fA-F]{6}$');
final _tagName = RegExp(r'^[\p{L}_][\p{L}\p{N}_]*$', unicode: true);
final _commandMark = RegExp(r'^/\S+');
// значки строк — те же, что приглушает поле заметки: заголовки до шестого, пункты с отступом,
// галочки, номера «1.» и «1)», цитата

/// Кладёт метки строки (время, место, ссылка, команда, набираемый тег) поверх уже
/// нарисованного текста: кусок режется по краям меток, стиль метки добавляется к его стилю.
/// Спрятанные значки разметки остаются спрятанными.
List<InlineSpan> _overlay(List<InlineSpan> spans, List<(int, int, TextStyle)> marks) {
  final out = <InlineSpan>[];
  var at = 0;
  for (final span in spans) {
    final hidden = span.style?.color == Colors.transparent;
    if (span is! TextSpan || span.text == null || (span.children?.isNotEmpty ?? false) || hidden) {
      out.add(span);
      at += span.toPlainText(includeSemanticsLabels: false).length;
      continue;
    }
    final piece = span.text!;
    final end = at + piece.length;
    final cuts = <int>{at, end};
    for (final (from, to, _) in marks) {
      if (from > at && from < end) cuts.add(from);
      if (to > at && to < end) cuts.add(to);
    }
    final points = cuts.toList()..sort();
    for (var index = 0; index < points.length - 1; index++) {
      final from = points[index];
      final to = points[index + 1];
      var style = span.style;
      for (final (markFrom, markTo, mark) in marks) {
        if (markFrom <= from && to <= markTo) style = (style ?? const TextStyle()).merge(mark);
      }
      out.add(TextSpan(text: piece.substring(from - at, to - at), style: style));
    }
    at = end;
  }
  return out;
}

/// Текст строки ввода. Дописанный `#тег ` и `@папка ` уходят из текста в чипы
/// над строкой, дата становится напоминанием, ссылка и команда подсвечиваются на месте.
/// Разметку текст показывает как поле заметки ([MarkdownController]): жирное жирным,
/// сделанное зачёркнуто, значки спрятаны, пока курсор не рядом.
class LineController extends MarkdownController {
  LineController({DateTime Function()? clock, int Function()? workEnd, List<int> Function()? remindLeads, this.resolveFolder, this.folderMarks = true})
    : _clock = clock ?? DateTime.now,
      _workEnd = workEnd ?? (() => defaultWorkEnd),
      _remindLeads = remindLeads ?? (() => defaultLeads);

  /// Строка знает папки. Нет — «@слово» остаётся обычным текстом: так под замком в окне виджета.
  final bool folderMarks;

  final DateTime Function() _clock;

  /// Конец рабочего дня для «после работы», в минутах от полуночи.
  final int Function() _workEnd;

  /// За сколько напоминать о событии с часом, если в тексте не сказано.
  final List<int> Function() _remindLeads;
  List<int>? _chosenLeads;
  RepeatChoice? _chosenRepeat;

  /// Папка по точному имени в нижнем регистре: `@машина ` становится чипом «Машина».
  FolderCard? Function(String query)? resolveFolder;

  final List<String> _tags = [];
  FolderCard? _folder;
  bool _reminderDismissed = false;
  bool _placeDismissed = false;
  String? _parsedText;
  ReminderMatch? _parsed;
  String? _cueText;
  PlaceCue? _cue;

  List<String> get tags => List.unmodifiable(_tags);

  FolderCard? get folder => _folder;

  bool get reminderDismissed => _reminderDismissed;

  bool get hasChips => _tags.isNotEmpty || _folder != null || _asking;

  bool _asking = false;

  /// Режим «Попросить ИИ»: строка пишет поручение, а не заметку. «На неделю», «в пятницу»
  /// тут часть поручения — дата и место не подчёркиваются и чипом не становятся.
  bool get asking => _asking;

  set asking(bool on) {
    if (_asking == on) return;
    _asking = on;
    notifyListeners();
  }

  /// Свои места: «буду у Саши» узнаёт место «Саша». Нет — только виды мест.
  List<KnownPlace> Function()? places;

  /// Длинный текст разбирается на время и место не на каждую букву, а когда набор стих
  /// ([settle]): на четыре тысячи знаков разбор шёл десятки миллисекунд на букву, и строка
  /// давала 10 кадров в секунду (тестировщик 22.11). Короткий — сразу, как раньше.
  static const instantLength = 600;

  // длинный текст, по которому разобраны время и место; короткий разбирается как есть
  String? _settledText;

  /// Текст, по которому сейчас разобраны время и место (и папка с языком в строке).
  String get settledText {
    if (text.length <= instantLength) return text;
    // первый раз длинный (вставили целиком) — разбор сразу, дальше — по паузам
    return _settledText ??= text;
  }

  /// Разбор идёт по нынешнему тексту.
  bool get settled => settledText == text;

  /// Набор стих (или текст уходит в сохранение): разобрать нынешний длинный текст.
  void settle() {
    if (text.length <= instantLength || _settledText == text) return;
    _settledText = text;
    notifyListeners();
  }

  ReminderMatch? get _found {
    final source = settledText;
    if (_parsedText != source) {
      _parsedText = source;
      _parsed = parseReminder(source, _clock(), workEnd: _workEnd());
    }
    return _parsed;
  }

  /// Напоминание из текста, пока человек его не снял. День без часа рядом с местом —
  /// не напоминание: «завтра зайду в аптеку» звенит у аптеки, а не в 9 утра.
  ReminderMatch? get reminder {
    if (_reminderDismissed || _asking) return null;
    final found = _found;
    if (found != null && !found.hasTime && placeCue != null) return null;
    return found;
  }

  /// За сколько минут напомнить: выбранное чипом главнее сказанного в тексте и настройки.
  List<int> get leads {
    final found = reminder;
    return found == null ? const [0] : leadsOf(remindAt!, _chosenLeads ?? found.leads(_remindLeads()), _clock(), repeats: repeat != null);
  }

  /// Повтор: выбранное чипом главнее сказанного в тексте.
  Recurrence? get repeat => switch (reminder) {
    null => null,
    final found => _chosenRepeat == null ? found.repeat : _chosenRepeat!.rule,
  };

  /// Когда напомнить: у повтора, выбранного чипом, первый раз считает он сам.
  DateTime? get remindAt => switch (reminder) {
    null => null,
    final found => repeat == null ? found.at : found.firstOf(repeat!, _clock()),
  };

  RepeatChoice? get chosenRepeat => _chosenRepeat;

  void chooseRepeat(Recurrence? rule) {
    _chosenRepeat = (rule: rule);
    notifyListeners();
  }

  /// Выбранное руками, пока строка не ушла: «Отменить» возвращает и его.
  List<int>? get chosenLeads => _chosenLeads;

  void chooseLeads(List<int> leads) {
    _chosenLeads = leads;
    notifyListeners();
  }

  /// День, в который напоминание по месту действует: «завтра» из того же текста.
  DateTime? get placeDay {
    final found = _found;
    if (placeCue == null || found == null || found.hasTime) return null;
    return DateTime(found.at.year, found.at.month, found.at.day);
  }

  bool get placeDismissed => _placeDismissed;

  /// Место из текста («напомни дома», «буду проходить мимо магазина»), пока человек его не снял.
  PlaceCue? get placeCue {
    if (_placeDismissed || _asking) return null;
    final source = settledText;
    if (_cueText != source) {
      _cueText = source;
      _cue = parsePlaceCue(source, places: places?.call() ?? const []);
    }
    return _cue;
  }

  @override
  set value(TextEditingValue newValue) {
    final next = _liftMarks(newValue);
    // короткий текст разбирается сразу: следующий длинный (вставка, «Отменить») начнёт с себя,
    // а не с прошлой заметки
    if (next.text.length <= instantLength) _settledText = null;
    super.value = next;
  }

  void dismissReminder() {
    _reminderDismissed = true;
    notifyListeners();
  }

  void dismissPlace() {
    _placeDismissed = true;
    notifyListeners();
  }

  void addTag(String raw) {
    final name = normalizeTagName(raw);
    if (name.isEmpty || _tags.contains(name)) return;
    _tags.add(name);
    notifyListeners();
  }

  void removeTag(String name) {
    if (_tags.remove(name)) notifyListeners();
  }

  void chooseFolder(FolderCard? folder) {
    _folder = folder;
    notifyListeners();
  }

  /// Стирание в самом начале строки снимает последний чип; чип режима — последним.
  bool dropLastChip() {
    if (_tags.isNotEmpty) {
      _tags.removeLast();
    } else if (_folder != null) {
      _folder = null;
    } else if (_asking) {
      _asking = false;
    } else {
      return false;
    }
    notifyListeners();
    return true;
  }

  /// Заменить кусок текста и поставить курсор за вставкой.
  void replaceRange(int start, int end, String insert) {
    final tail = text.substring(end).replaceFirst(RegExp(r'^ '), insert.endsWith(' ') ? '' : ' ');
    final next = text.substring(0, start) + insert + tail;
    value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
  }

  /// Вставить у курсора, отделив пробелом от слова перед ним.
  void insertAtCaret(String insert, {bool spaced = true}) {
    final at = selection.isValid ? selection.extentOffset : text.length;
    final before = text.substring(0, at);
    final glue = spaced && before.isNotEmpty && !before.endsWith(' ') && !before.endsWith('\n') ? ' ' : '';
    final next = before + glue + insert + text.substring(at);
    value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: at + glue.length + insert.length),
    );
  }

  /// Вернуть строку как была: «Отменить» после «Закинуть».
  void restore({required String text, required List<String> tags, FolderCard? folder, bool reminderDismissed = false, bool placeDismissed = false, bool asking = false, List<int>? leads, RepeatChoice? repeat}) {
    _tags
      ..clear()
      ..addAll(tags);
    _folder = folder;
    _asking = asking;
    _reminderDismissed = reminderDismissed;
    _placeDismissed = placeDismissed;
    _chosenLeads = leads;
    _chosenRepeat = repeat;
    _settledText = null;
    value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Перед сохранением: каждый `#тег` из текста уходит в чипы, первое `@имя` — в папку,
  /// даже если человек не нажал пробел и не выбрал её в подсказках.
  /// Вернёт имя папки, которой ещё нет: её создаёт строка.
  String? takeMarks() {
    String? newFolder;
    final cuts = <(int, int)>[];
    for (final match in _anyMark.allMatches(text)) {
      final raw = match.group(2)!;
      if (match.group(1) == '#') {
        if (_hexColor.hasMatch(raw) || !_tagName.hasMatch(raw)) continue;
        final name = normalizeTagName(raw);
        if (name.isEmpty) continue;
        if (!_tags.contains(name)) _tags.add(name);
      } else {
        // папка уже выбрана чипом или строка о папках не знает — «@слово» остаётся текстом
        if (!folderMarks || _folder != null || newFolder != null) continue;
        final found = resolveFolder?.call(normalizeQuery(raw));
        if (found != null) {
          _folder = found;
        } else {
          newFolder = raw;
        }
      }
      // вместе с меткой уходит один пробел за ней, а в конце строки — перед ней; отступы списков целы
      final spaceAfter = match.end < text.length && text[match.end] == ' ';
      final taken = cuts.isEmpty ? 0 : cuts.last.$2;
      final spaceBefore = !spaceAfter && match.start - 1 >= taken && text[match.start - 1] == ' ';
      cuts.add((spaceBefore ? match.start - 1 : match.start, spaceAfter ? match.end + 1 : match.end));
    }
    if (cuts.isEmpty) return null;
    var cleaned = text;
    for (final (start, end) in cuts.reversed) {
      cleaned = cleaned.replaceRange(start, end, '');
    }
    cleaned = cleaned.trim();
    value = TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
    return newFolder;
  }

  /// Строка после отправки: пусто, без чипов, даты снова ищутся.
  void reset() {
    _tags.clear();
    _folder = null;
    _asking = false;
    _reminderDismissed = false;
    _placeDismissed = false;
    _chosenLeads = null;
    _chosenRepeat = null;
    clear();
  }

  TextEditingValue _liftMarks(TextEditingValue value) {
    // пока клавиатура собирает слово, текст не трогаем
    if (value.composing.isValid && !value.composing.isCollapsed) return value;
    final caret = value.selection.isValid ? value.selection.extentOffset : value.text.length;
    final cuts = <(int, int)>[];
    for (final match in _finishedMark.allMatches(value.text)) {
      // курсор у самого конца: слово ещё пишут посреди строки
      if (match.end == caret) continue;
      final raw = match.group(2)!;
      if (match.group(1) == '#') {
        if (_hexColor.hasMatch(raw) || !_tagName.hasMatch(raw)) continue;
        final name = normalizeTagName(raw);
        if (name.isEmpty) continue;
        if (!_tags.contains(name)) _tags.add(name);
      } else {
        final found = resolveFolder?.call(normalizeQuery(raw));
        if (found == null) continue;
        _folder = found;
      }
      // вместе с меткой уходит пробел за ней; перенос за ней остаётся (иначе пункт списка
      // «- молоко #еда⏎- » склеивался со следующим), тогда уходит пробел перед ней.
      // Метка одна на своей строке уходит вместе со строкой
      final source = value.text;
      final taken = cuts.isEmpty ? 0 : cuts.last.$2;
      final spaceBefore = match.start - 1 >= taken && source[match.start - 1] == ' ';
      if (source[match.end] != ' ' && spaceBefore) {
        cuts.add((match.start - 1, match.end));
      } else {
        cuts.add((match.start, match.end + 1));
      }
    }
    if (cuts.isEmpty) return value;

    var text = value.text;
    var at = caret;
    for (final (start, end) in cuts.reversed) {
      text = text.replaceRange(start, end, '');
      if (at > start) at = (at - (end - start)).clamp(start, text.length);
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final marks = <(int, int, TextStyle)>[];
    final command = _commandMark.firstMatch(text);
    if (command != null) {
      marks.add((0, command.end, TextStyle(color: Tokens.onAccent, backgroundColor: Tokens.accent)));
    }
    // длинный текст ещё набирается: разбор прежний, его места к нынешнему тексту не подходят
    final current = settled;
    final found = current ? reminder : null;
    final cue = current ? placeCue : null;
    // день и время могут стоять порознь: подчёркнут каждый кусок, слова между ними — нет; место — так же
    for (final (from, to) in [...?found?.parts, if (cue != null) (cue.start, cue.end)]) {
      marks.add((
        from,
        to,
        TextStyle(
          decoration: TextDecoration.underline,
          decorationStyle: TextDecorationStyle.dotted,
          decorationThickness: 1.5,
          decorationColor: Tokens.onSurface,
        ),
      ));
    }
    for (final match in urlMatches(text)) {
      marks.add((
        match.start,
        match.end,
        TextStyle(color: Tokens.onSurfaceVariant, decoration: TextDecoration.underline, decorationColor: Tokens.onSurfaceVariant),
      ));
    }
    // тег или папка, которые пишутся сейчас, подсвечены фоном: ширина букв та же, курсор не прыгает
    if (selection.isValid && selection.isCollapsed && selection.extentOffset <= text.length) {
      final typing = _typingMark.firstMatch(text.substring(0, selection.extentOffset));
      if (typing != null && (folderMarks || text[typing.start] == '#')) {
        marks.add((typing.start, typing.end, TextStyle(backgroundColor: Tokens.onSurface.withValues(alpha: 0.15))));
      }
    }
    // сам текст — как в поле заметки (жирное, заголовки, списки, [[ссылки]]), метки строки поверх
    final drawn = super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    if (marks.isEmpty) return drawn;
    return TextSpan(style: style, children: _overlay(drawn.children ?? const [], marks));
  }
}
