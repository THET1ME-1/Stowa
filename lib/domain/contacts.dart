/// Телефоны, почта и ссылки в тексте заметки: касанием позвонить, написать, открыть.
library;

class FoundPhone {
  const FoundPhone(this.text, this.dial, this.start, this.end);

  /// Как написано: «+373 69 123 456».
  final String text;

  /// Для набора: только цифры и плюс.
  final String dial;
  final int start;
  final int end;
}

class FoundEmail {
  const FoundEmail(this.address, this.start, this.end);

  final String address;
  final int start;
  final int end;
}

class FoundLink {
  const FoundLink(this.url, this.start, this.end);

  /// Всегда со схемой: «www.site.md» становится «https://www.site.md».
  final String url;
  final int start;
  final int end;
}

// плюс или цифра, дальше цифры с пробелами, дефисами, точками и скобками
final _phone = RegExp(r'(?<![\p{L}\p{N}])(\+?\(?\d[\d \-(). ]{6,}\d)(?![\p{L}\p{N}])', unicode: true);
// дата в начале: «24.12.2026», «24.12.2026 15.30», «2026-12-20-15-50-48». Французский номер
// «06.12.34.56.78» на неё похож началом, но после года у даты точки нет
final _date = RegExp(r'^\(?(?:\d{1,2}[.\-/]\d{1,2}[.\-/](?:\d{4}|\d{2})(?![.\-/\d])|(?:19|20)\d{2}[.\- ](?:0?[1-9]|1[0-2])[.\- ](?:0?[1-9]|[12]\d|3[01])(?!\d))');
final _moneyAfter = RegExp(r'^\s?([$€£₽₴]|лей|lei|руб|грн|zł|eur|usd)', caseSensitive: false);

// имя файла: слово с подчёркиванием или с расширением («wzyaee_2026-12-20_1797767448607.mp4»);
// цифры в адресе почты — тоже не телефон
final _fileName = RegExp(
  r'[\p{L}\p{N}][_@]|_[\p{L}\p{N}]'
  r'|\.(?:mp4|mov|avi|mkv|webm|3gp|jpe?g|png|gif|webp|heic|pdf|docx?|xlsx?|pptx?|txt|csv|zip|rar|7z|mp3|m4a|aac|ogg|opus|wav|apk|vcf|html?|json|md)\b',
  caseSensitive: false,
  unicode: true,
);
final _digit = RegExp(r'\d');

/// Телефоны: от 9 до 15 цифр. Дата, сумма с валютой, время, цифры из имени файла и из ссылки
/// телефоном не считаются. Без плюса в начале номер не длиннее 12 цифр: тринадцать подряд —
/// отметка времени или штрихкод; десять с единицы — тоже отметка времени.
List<FoundPhone> findPhones(String text) {
  final found = <FoundPhone>[];
  final links = findLinks(text);
  for (final match in _phone.allMatches(text)) {
    final raw = match.group(1)!;
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9 || digits.length > 15) continue;
    if (_date.hasMatch(raw)) continue;
    if (_moneyAfter.hasMatch(text.substring(match.end))) continue;
    if (!raw.contains('+') && !digits.startsWith('00')) {
      if (digits.length > 12) continue;
      if (digits.length == 10 && digits.startsWith('1')) continue;
    }
    if (links.any((link) => link.start < match.end && match.start < link.end)) continue;
    // слово, в котором стоят цифры, целиком: от пробела до пробела
    var from = match.start, to = match.end;
    while (from > 0 && text[from - 1].trim().isNotEmpty) {
      from--;
    }
    while (to < text.length && text[to].trim().isNotEmpty) {
      to++;
    }
    if (_fileName.hasMatch(text.substring(from, to))) continue;
    // «IMG-20261220-155048»: цифры продолжают слово через дефис
    if (match.start > 1 && text[match.start - 1] == '-' && !_digit.hasMatch(text[match.start - 2]) && text[match.start - 2].trim().isNotEmpty) continue;
    final dial = '${raw.trimLeft().startsWith('+') ? '+' : ''}$digits';
    found.add(FoundPhone(raw, dial, match.start, match.end));
  }
  return found;
}

final _email = RegExp(r"[\w.+\-]+@[\w\-]+(?:\.[\w\-]+)+", unicode: true);

List<FoundEmail> findEmails(String text) => [
  for (final match in _email.allMatches(text)) FoundEmail(match.group(0)!, match.start, match.end),
];

final _link = RegExp(r'(?:https?://|www\.)[^\s<>"«»]+', caseSensitive: false);

/// Ссылки без хвостовой пунктуации: точка или скобка в конце предложения — не часть адреса.
List<FoundLink> findLinks(String text) {
  final found = <FoundLink>[];
  for (final match in _link.allMatches(text)) {
    var raw = match.group(0)!;
    while (raw.isNotEmpty && '.,;:!?)]}'.contains(raw[raw.length - 1])) {
      raw = raw.substring(0, raw.length - 1);
    }
    final url = raw.toLowerCase().startsWith('www.') ? 'https://$raw' : raw;
    found.add(FoundLink(url, match.start, match.start + raw.length));
  }
  return found;
}
