import 'item_title.dart' show titleFor;
import 'search_query.dart' show isServiceWord;
import 'topics.dart';

/// Короткий заголовок заметки без модели (Саня 05.12.2026: «общий, в пару слов, не копирует
/// напрямую заметку»). Время и место разбор уже вынул из текста. Правила:
/// - список без глагола (пункты или строки по слову-два) — имя темы на языке заметки
///   («Продукты»), тема не ясна — «первый пункт и ещё N»;
/// - иначе первая строка без просьбы («напомни», «не забыть»), до конца первого предложения
///   или двоеточия, не длиннее пяти слов, без служебного слова на конце.
/// Модель пишет заголовок лучше: с ключом ИИ этот заменяется её ответом.
String shortTitle(String text) {
  // строки без текста (одни теги HTML, как у титульного листа) — не заголовок и не пункт
  final raw = [for (final line in text.split('\n')) if (line.replaceAll(_tags, '').trim().isNotEmpty) line.trim()];
  if (raw.isEmpty) return '';
  final language = _languageOf(text);
  if (_listItems(raw) case final items?) return _listTitle(items, language);
  var line = titleFor(raw.first);
  if (line.isEmpty) return '';
  line = line.replaceFirst(RegExp('^(?:${_fillers.join('|')})\\s+', caseSensitive: false, unicode: true), '');
  // строка до пяти слов — она и есть заголовок: «Код домофона: 4512» теряет суть без цифр.
  // Длиннее — первое предложение или то, что до двоеточия: «Идея для подарка: книга про керамику»
  if (_words(line).length <= 5) return line[0].toUpperCase() + line.substring(1);
  final stop = RegExp(r'[.!?;:…](?=\s|$)').firstMatch(line);
  if (stop != null && stop.start > 0) line = line.substring(0, stop.start);
  var words = _words(line);
  if (words.length > 5) words = words.take(5).toList();
  // служебное слово или висящий знак на конце не оставляем: «… про космос и» → «… про космос»
  while (words.length > 2 && (isServiceWord(words.last.replaceAll(RegExp(r'[,;:—–-]+$'), '')) || RegExp(r'^[,;:—–-]+$').hasMatch(words.last))) {
    words.removeLast();
  }
  final title = words.join(' ').replaceAll(RegExp(r'[\s,;:—–-]+$'), '');
  return title.isEmpty ? titleFor(raw.first) : title[0].toUpperCase() + title.substring(1);
}

final _tags = RegExp(r'</?[a-z][a-z0-9-]*\b[^>]*>', caseSensitive: false);

// слова строки; число с пробелами между тысячами («4 500») — одно слово
List<String> _words(String line) => [for (final match in RegExp(r'\d{1,3}(?: \d{3})+(?!\d)|\S+').allMatches(line)) match.group(0)!];

// просьбы в начале строки, которые заголовком не бывают
const _fillers = [
  'напомни(?:те)?(?:\\s+мне)?',
  'напомнить(?:\\s+мне)?',
  'не\\s+забыть',
  'не\\s+забудь(?:те)?',
  'надо',
  'нужно',
  'нагадай(?:те)?',
  'не\\s+забути',
  'треба',
  'remind\\s+me\\s+to',
  'remind\\s+me',
  "don't\\s+forget\\s+to",
  'don’t\\s+forget\\s+to',
  '(?:i\\s+)?need\\s+to',
  'erinnere\\s+mich(?:\\s+daran)?,?(?:\\s+zu)?',
  'nicht\\s+vergessen',
  'recuérdame',
  'no\\s+olvidar',
  'przypomnij(?:\\s+mi)?',
  'nie\\s+zapomnieć',
  'amintește-mi\\s+să',
  'nu\\s+uita\\s+să',
];

final _listLead = RegExp(r'^(?:[-*+•]\s+(?:\[[ xX]\]\s+)?|\d{1,3}[.)]\s+)');

/// Пункты, если заметка — список: два и больше пунктов со значком, или три и больше коротких
/// строк (до трёх слов, без точки) — как столбик покупок.
List<String>? _listItems(List<String> lines) {
  final marked = lines.every(_listLead.hasMatch);
  if (marked && lines.length >= 2) return [for (final line in lines) titleFor(line.replaceFirst(_listLead, ''))];
  final short = lines.length >= 3 && lines.every((line) => line.split(RegExp(r'\s+')).length <= 3 && !RegExp(r'[.!?:]').hasMatch(line));
  return short ? [for (final line in lines) titleFor(line)] : null;
}

String _listTitle(List<String> items, String language) {
  // тема, к которой относится больше половины пунктов и которая впереди всех
  final counts = <Topic, int>{};
  for (final item in items) {
    final topics = {for (final word in item.split(RegExp(r'\s+'))) ...topicsOfWord(word)};
    for (final topic in topics) {
      counts[topic] = (counts[topic] ?? 0) + 1;
    }
  }
  final ranked = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  if (ranked.isNotEmpty && ranked.first.value * 2 > items.length && (ranked.length == 1 || ranked[1].value < ranked.first.value)) {
    if (_topicNames[ranked.first.key]?[_languages.indexOf(language)] case final name?) return name;
  }
  final first = items.first;
  final rest = items.length - 1;
  return switch (language) {
    'en' => '$first and $rest more',
    'uk' => '$first і ще $rest',
    'ro' => '$first și încă $rest',
    'pl' => '$first i $rest więcej',
    'de' => '$first und $rest weitere',
    'es' => '$first y $rest más',
    _ => '$first и ещё $rest',
  };
}

const _languages = ['ru', 'uk', 'en', 'de', 'es', 'pl', 'ro'];

/// Язык заметки для имени темы: кириллица — русский или украинский по буквам, латиница —
/// по особым буквам, иначе английский.
String _languageOf(String text) {
  if (RegExp('[а-яё]', caseSensitive: false).hasMatch(text)) return RegExp('[іїєґ]', caseSensitive: false).hasMatch(text) ? 'uk' : 'ru';
  if (RegExp('[äöüß]', caseSensitive: false).hasMatch(text)) return 'de';
  if (RegExp('[ñ¿¡]', caseSensitive: false).hasMatch(text)) return 'es';
  if (RegExp('[ąęłńśźż]', caseSensitive: false).hasMatch(text)) return 'pl';
  if (RegExp('[ăâîșşțţ]', caseSensitive: false).hasMatch(text)) return 'ro';
  return 'en';
}

/// Имя темы списком по языкам: ru, uk, en, de, es, pl, ro.
const _topicNames = <Topic, List<String>>{
  Topic.books: ['Книги', 'Книги', 'Books', 'Bücher', 'Libros', 'Książki', 'Cărți'],
  Topic.groceries: ['Продукты', 'Продукти', 'Groceries', 'Lebensmittel', 'Comida', 'Produkty', 'Alimente'],
  Topic.cooking: ['Рецепт', 'Рецепт', 'Recipe', 'Rezept', 'Receta', 'Przepis', 'Rețetă'],
  Topic.shopping: ['Покупки', 'Покупки', 'Shopping', 'Einkäufe', 'Compras', 'Zakupy', 'Cumpărături'],
  Topic.films: ['Фильмы', 'Фільми', 'Movies', 'Filme', 'Películas', 'Filmy', 'Filme'],
  Topic.music: ['Музыка', 'Музика', 'Music', 'Musik', 'Música', 'Muzyka', 'Muzică'],
  Topic.travel: ['Поездка', 'Подорож', 'Trip', 'Reise', 'Viaje', 'Podróż', 'Călătorie'],
  Topic.work: ['Работа', 'Робота', 'Work', 'Arbeit', 'Trabajo', 'Praca', 'Muncă'],
  Topic.study: ['Учёба', 'Навчання', 'Study', 'Studium', 'Estudios', 'Nauka', 'Studiu'],
  Topic.health: ['Здоровье', "Здоров'я", 'Health', 'Gesundheit', 'Salud', 'Zdrowie', 'Sănătate'],
  Topic.sport: ['Тренировка', 'Тренування', 'Workout', 'Training', 'Entrenamiento', 'Trening', 'Antrenament'],
  Topic.home: ['Дом', 'Дім', 'Home', 'Zuhause', 'Casa', 'Dom', 'Casă'],
  Topic.car: ['Машина', 'Машина', 'Car', 'Auto', 'Coche', 'Samochód', 'Mașină'],
  Topic.money: ['Деньги', 'Гроші', 'Money', 'Geld', 'Dinero', 'Pieniądze', 'Bani'],
  Topic.kids: ['Дети', 'Діти', 'Kids', 'Kinder', 'Niños', 'Dzieci', 'Copii'],
  Topic.pets: ['Питомцы', 'Улюбленці', 'Pets', 'Haustiere', 'Mascotas', 'Zwierzęta', 'Animale'],
  Topic.adult: ['18+', '18+', '18+', '18+', '18+', '18+', '18+'],
};
