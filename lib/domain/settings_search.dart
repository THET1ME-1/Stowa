/// Поиск по настройкам: формы слов, транслит, чужая раскладка и опечатки — те же, что у
/// поиска заметок, плюс слова, которыми настройку зовут люди (`settings_words.dart`).
library;

import 'dart:math' as math;

import 'search_query.dart' show QueryWord, isServiceWord;
import 'search_rank.dart' show likenessTo;
import 'settings_words.dart';
import 'word_forms.dart';
import 'word_variants.dart';

/// Настройка глазами поиска.
class SettingDoc {
  SettingDoc({required String title, String words = '', String hint = '', String section = ''})
    : _fields = [(_split(title), 3), (_split(words), 2), (_split(hint), 1.2), (_split(section), 1)];

  // слова поля и его вес: название главнее подсказки
  final List<(Set<String>, double)> _fields;

  static Set<String> _split(String text) => {...wordsOf(foldText(text))};
}

/// Номера подходящих настроек, лучшие первыми. Пустой запрос — ничего.
///
/// Слова запроса не обязаны найтись все: «убрать подписи в чате» — про подписи, даже если
/// слова «убрать» у настройки нет. Чем больше слов нашлось, тем выше.
List<int> findSettings(String query, List<SettingDoc> docs) {
  final typed = wordsOf(query);
  if (typed.isEmpty) return const [];
  final telling = [for (final word in typed) if (!settingNoise.contains(foldText(word)) && !(word.length > 1 && isServiceWord(word))) word];
  // «убрать» одно — ищем и его: человек ещё набирает
  final words = [for (final word in telling.isEmpty ? typed : telling) likenessTo(QueryWord(word, variantsOf(word)))];
  final found = <(int, double)>[];
  for (final (index, doc) in docs.indexed) {
    var score = 0.0;
    var hits = 0;
    for (final like in words) {
      var best = 0.0;
      for (final (field, weight) in doc._fields) {
        for (final word in field) {
          best = math.max(best, like(word) * weight);
        }
      }
      if (best > 0) hits++;
      score += best;
    }
    if (hits > 0) found.add((index, score * hits / words.length));
  }
  if (found.isEmpty) return const [];
  // у равных порядок экрана: сортировка Dart сама его не держит
  found.sort((a, b) {
    final byScore = b.$2.compareTo(a.$2);
    return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
  });
  // хвост случайных совпадений не нужен: рядом с точным ответом он только мешает
  final least = found.first.$2 * 0.45;
  return [for (final (index, score) in found) if (score >= least) index];
}
