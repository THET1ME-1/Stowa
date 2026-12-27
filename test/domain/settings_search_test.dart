import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/settings_search.dart';
import 'package:stowa/domain/settings_words.dart';

void main() {
  // название и подсказка — как на русском экране, остальное даёт словарь
  const titles = {
    'theme': ('Тема', 'Тёмная Светлая Как в системе По времени суток'),
    'color': ('Цвет', ''),
    'backdrop': ('Фон', ''),
    'chat-replies': ('Подписи под заметками', 'Показывать в чате, куда Stowa положила заметку.'),
    'home-layout': ('Вид главной', 'Стикеры Чат с собой Лента по дням'),
    'action-toasts': ('Сообщения о действиях', 'Всплывают внизу после каждого действия.'),
    'returns': ('Уведомления', ''),
    'trash': ('Корзина', 'Удалённое лежит здесь 30 дней.'),
    'trash-keep': ('Хранить удалённое 30 дней', 'Удалённая заметка лежит в корзине.'),
    'app-lock': ('Завести код', 'Код на вход'),
    'biometrics': ('Отпечаток пальца', ''),
    'backup': ('Сохранить копию', ''),
    'sync': ('Stowa Sync', ''),
    'ai-key': ('Ключ', ''),
    'ai-speech': ('Расшифровка голосовых', ''),
    'language': ('Язык', ''),
    'enter': ('Enter на клавиатуре', ''),
    'quiet': ('Тихие часы', ''),
    'adult': ('Показывать 18+', ''),
    'dead-links': ('Битые ссылки', ''),
  };
  final ids = titles.keys.toList();
  final docs = [for (final MapEntry(:key, :value) in titles.entries) SettingDoc(title: value.$1, hint: value.$2, words: settingWords[key]!)];
  List<String> find(String query) => [for (final at in findSettings(query, docs)) ids[at]];

  test('по названию, началу слова и форме', () {
    expect(find('корзина').first, 'trash');
    expect(find('корз').first, 'trash');
    expect(find('подпись').first, 'chat-replies');
    expect(find('уведомление').first, 'returns');
    expect(find('18').first, 'adult');
  });

  test('своими словами: ночной режим, пинкод, не беспокоить', () {
    expect(find('ночной режим').first, 'theme');
    expect(find('пинкод').first, 'app-lock');
    expect(find('не беспокоить').first, 'quiet');
    expect(find('бэкап').first, 'backup');
    expect(find('нейросеть голос').first, 'ai-speech');
  });

  test('целой фразой: «как» и «убрать» не мешают', () {
    expect(find('как убрать подписи в чате').first, 'chat-replies');
    expect(find('где поменять язык').first, 'language');
    expect(find('отключить всплывающие сообщения').first, 'action-toasts');
  });

  test('опечатка, транслит и чужая раскладка', () {
    expect(find('карзина').first, 'trash');
    expect(find('korzina').first, 'trash');
    // «язык» и «корзина», набранные без переключения раскладки
    expect(find('zpsr').first, 'language');
    expect(find('rjhpbyf').first, 'trash');
  });

  test('слово другого языка находит ту же настройку', () {
    expect(find('dark mode').first, 'theme');
    expect(find('sprache').first, 'language');
    expect(find('papelera').first, 'trash');
    expect(find('kopia zapasowa').first, 'backup');
    expect(find('parolă').first, 'app-lock');
    expect(find('сповіщення'), contains('returns'));
  });

  test('ничего похожего — пусто, пустой запрос — пусто', () {
    expect(find('борщ'), isEmpty);
    expect(find('  '), isEmpty);
  });
}
