import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/ask_cue.dart';

void main() {
  test('поручения на семи языках узнаются', () {
    for (final text in [
      'составь список дел на завтра',
      'Создай отчёт о продажах из заметок',
      'Распиши тренировки на неделю',
      'Склади список покупок',
      'make a packing list for the trip',
      'Plan my week',
      'Fă o listă de cumpărături',
      'Zrób listę zakupów',
      'Ułóż plan dnia',
      'Erstelle eine Einkaufsliste',
      'Haz una lista de la compra',
      'Propón un menú semanal',
    ]) {
      expect(looksLikeAsk(text), isTrue, reason: text);
    }
  });

  test('просьбы поправить и удалить записанное — тоже поручения', () {
    for (final text in [
      'добавь сыр в список покупок',
      'Удали старые черновики',
      'Отметь молоко купленным',
      'вычеркни хлеб',
      'Додай сир до списку',
      'delete my old drafts',
      'Rename the trip note',
      'Șterge lista veche',
      'Adaugă brânză la listă',
      'Usuń stare notatki',
      'Połącz notatki o remoncie',
      'Lösche alte Entwürfe',
      'Füge Käse hinzu',
      'Añade queso a la lista',
      'Borra los borradores',
    ]) {
      expect(looksLikeAsk(text), isTrue, reason: text);
    }
  });

  test('обычные заметки — не поручения', () {
    for (final text in ['купить молоко', 'Позвонить маме вечером', 'Списки дел', 'составь', 'Planning notes from the meeting', '', '#тег составь план']) {
      expect(looksLikeAsk(text), isFalse, reason: text);
    }
  });
}
