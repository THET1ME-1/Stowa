import 'package:flutter/services.dart';

import 'text_diff.dart';

// пункт нумерованного списка: отступ, номер, точка или скобка, пробел
final _item = RegExp(r'^([ \t]*)(\d{1,3})([.)]) ');
// ограда блока кода: внутри него номера — просто текст
final _fence = RegExp(r'^[ \t]*(```|~~~)');

/// Номера списка идут подряд после правки строк: удалили пункт — следующие сдвинулись, удалили
/// первый — новый первый получил его номер, Enter посреди списка — номера ниже выросли на один.
/// Стёрли номер у пункта (так на телефоне стирают строку по буквам) — список ниже продолжает с
/// его номера; номер вернули — пункт снова в списке.
///
/// Срабатывает только на правку, которая убрала или вставила перенос строки либо сделала строку
/// пунктом или обычной строкой, и только в списках, которых она коснулась. Номер, исправленный
/// руками внутри пункта, остаётся как набран.
TextEditingValue renumberLists(TextEditingValue old, TextEditingValue next) {
  if (old.text == next.text) return next;
  final edit = editedRange(old.text, next.text);
  final insertedEnd = edit.end + edit.delta;
  final removed = old.text.substring(edit.start, edit.end);
  final inserted = next.text.substring(edit.start, insertedEnd);
  if (!removed.contains('\n') && !inserted.contains('\n')) return _lineChanged(old, next, edit.start);

  final lines = _Lines(next.text);
  final replacements = <_Replacement>[];
  final done = <(int, String)>{};
  for (var index = lines.indexAt(edit.start); index <= lines.indexAt(insertedEnd); index++) {
    final item = lines.item(index);
    if (item == null) continue;
    final block = lines.blockAround(index, item.indent);
    if (!done.add((block.first, item.indent))) continue;
    final head = lines.item(block.first)!;
    // номер первого пункта правка не задела — с него и считаем; задела — берём прежнее начало списка
    final headNumberEnd = lines.starts[block.first] + head.indent.length + head.number.length;
    final start = headNumberEnd <= edit.start ? int.parse(head.number) : _startBefore(old.text, edit.start, head.indent) ?? int.parse(head.number);
    lines.number(block.items, start, replacements);
  }
  return _applied(next, replacements);
}

/// Правка внутри одной строки: перенумеровать стоит, только если строка стала пунктом или
/// перестала им быть. Набранные буквы проверяются двумя выражениями по одной строке — весь
/// текст разбирается, лишь когда номер действительно появился или пропал.
TextEditingValue _lineChanged(TextEditingValue old, TextEditingValue next, int at) {
  final was = _item.firstMatch(_lineAt(old.text, at));
  final now = _item.firstMatch(_lineAt(next.text, at));
  if ((was == null) == (now == null)) return next;
  final lines = _Lines(next.text);
  final index = lines.indexAt(at);
  if (lines.fenced[index]) return next;
  final replacements = <_Replacement>[];
  if (now != null) {
    // строка стала пунктом и встала в список: номера по нему подряд с его начала
    final block = lines.blockAround(index, now.group(1)!);
    final head = lines.item(block.first)!;
    lines.number(block.items, int.parse(head.number), replacements);
  } else {
    // у пункта стёрли номер: список под ним продолжает с этого номера
    final indent = was!.group(1)!;
    final below = index + 1;
    if (below < lines.lines.length && lines.item(below)?.indent == indent) {
      final block = lines.blockAround(below, indent);
      if (block.first == below) lines.number(block.items, int.parse(was.group(2)!), replacements);
    }
  }
  return _applied(next, replacements);
}

/// Строка текста, в которой стоит [offset].
String _lineAt(String text, int offset) {
  final start = offset == 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  final end = text.indexOf('\n', offset);
  return text.substring(start, end < 0 ? text.length : end);
}

/// Новые номера в тексте; курсор и набираемое слово остаются у своих букв.
TextEditingValue _applied(TextEditingValue next, List<_Replacement> replacements) {
  if (replacements.isEmpty) return next;
  replacements.sort((a, b) => a.start.compareTo(b.start));

  final text = StringBuffer();
  var from = 0;
  for (final replacement in replacements) {
    text
      ..write(next.text.substring(from, replacement.start))
      ..write(replacement.text);
    from = replacement.end;
  }
  text.write(next.text.substring(from));

  int moved(int offset) {
    var shift = 0;
    for (final replacement in replacements) {
      if (offset >= replacement.end) {
        shift += replacement.text.length - (replacement.end - replacement.start);
      } else if (offset > replacement.start) {
        // курсор посреди номера — встаёт на то же место нового номера, не дальше его конца
        return replacement.start + shift + (offset - replacement.start).clamp(0, replacement.text.length);
      } else {
        break;
      }
    }
    return offset + shift;
  }

  final selection = next.selection;
  final composing = next.composing;
  return TextEditingValue(
    text: text.toString(),
    selection: selection.isValid ? selection.copyWith(baseOffset: moved(selection.baseOffset), extentOffset: moved(selection.extentOffset)) : selection,
    composing: composing.isValid ? TextRange(start: moved(composing.start), end: moved(composing.end)) : composing,
  );
}

/// С какого номера начинался список с отступом [indent], в который входила строка прежнего
/// текста у [offset]. Строка не пункт такого списка — `null`.
int? _startBefore(String text, int offset, String indent) {
  final lines = _Lines(text);
  final index = lines.indexAt(offset);
  final item = lines.item(index);
  if (item == null || item.indent != indent) return null;
  final block = lines.blockAround(index, indent);
  return int.parse(lines.item(block.first)!.number);
}

class _Replacement {
  const _Replacement(this.start, this.end, this.text);

  final int start;
  final int end;
  final String text;
}

typedef _Item = ({String indent, String number});

/// Строки текста с их началами и с тем, какие из них внутри блока кода.
class _Lines {
  _Lines(this.text) {
    var inFence = false;
    var start = 0;
    while (true) {
      final newline = text.indexOf('\n', start);
      final end = newline < 0 ? text.length : newline;
      final line = text.substring(start, end);
      starts.add(start);
      lines.add(line);
      final fence = _fence.hasMatch(line);
      fenced.add(inFence || fence);
      if (fence) inFence = !inFence;
      if (newline < 0) break;
      start = newline + 1;
    }
  }

  final String text;
  final starts = <int>[];
  final lines = <String>[];
  final fenced = <bool>[];

  /// Номер строки, в которой стоит [offset].
  int indexAt(int offset) {
    var low = 0;
    var high = starts.length - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (starts[middle] <= offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  _Item? item(int index) {
    if (fenced[index]) return null;
    final match = _item.firstMatch(lines[index]);
    return match == null ? null : (indent: match.group(1)!, number: match.group(2)!);
  }

  /// Строка с отступом глубже [indent]: вложенный пункт или продолжение пункта.
  bool _inside(int index, String indent) {
    if (fenced[index]) return false;
    final line = lines[index];
    if (line.trim().isEmpty) return false;
    final own = line.length - line.trimLeft().length;
    return own > indent.length;
  }

  /// Пункты [items] получают номера подряд с [start]: что отличается — в [replacements].
  void number(List<int> items, int start, List<_Replacement> replacements) {
    var number = start;
    for (final line in items) {
      final current = item(line)!;
      final wanted = '$number';
      if (current.number != wanted) {
        final at = starts[line] + current.indent.length;
        replacements.add(_Replacement(at, at + current.number.length, wanted));
      }
      number++;
    }
  }

  /// Список с отступом [indent] вокруг пункта [index]: первая строка и его пункты по порядку.
  /// Список кончается на пустой строке, обычном абзаце, другом отступе и блоке кода.
  ({int first, List<int> items}) blockAround(int index, String indent) {
    bool ownItem(int line) => item(line)?.indent == indent;
    var first = index;
    for (var line = index - 1; line >= 0; line--) {
      if (ownItem(line)) {
        first = line;
      } else if (!_inside(line, indent)) {
        break;
      }
    }
    final items = <int>[];
    for (var line = first; line < lines.length; line++) {
      if (ownItem(line)) {
        items.add(line);
      } else if (!_inside(line, indent)) {
        break;
      }
    }
    return (first: first, items: items);
  }
}
