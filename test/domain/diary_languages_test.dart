import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stowa/core/format/diary_words.dart';
import 'package:stowa/domain/diary_edit.dart';
import 'package:stowa/domain/food_memory.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/l10n/app_localizations.dart';

// Дневник пишет приложение, а читает потом разбор: не узнает свой же день — каждая еда заводила
// бы новую заметку
void main() {
  setUpAll(initializeDateFormatting);
  const eaten = [(food: KnownFood(name: 'Oats', kcal: 90, protein: 3, fat: 2, carbs: 15, usual: 200), grams: 200.0)];

  for (final locale in L.supportedLocales) {
    test('первая запись, вторая и следующий день — $locale', () {
      final l = lookupL(locale);
      double calories(String body, DateTime day, DateTime edited) => measuresOf(itemId: 'n', title: l.diaryTitle, body: body, written: DateTime(2026, 5, 3), edited: edited)
          .where((one) => one.key == 'calories' && one.at.month == day.month && one.at.day == day.day)
          .fold<double>(0, (sum, one) => sum + one.value);
      String? add(String body, DateTime now) => addToDiary(body, title: l.diaryTitle, written: DateTime(2026, 5, 3), today: now, eaten: eaten, words: diaryWords(l, now));

      // все двенадцать месяцев: название каждого должно читаться обратно
      for (var month = 5; month <= 12; month++) {
        final first = DateTime(2026, month, 3), next = DateTime(2026, month, 4);
        final started = newDiary(eaten, words: diaryWords(l, first));
        expect(calories(started, first, first), 180, reason: started);
        final twice = add(started, first);
        expect(twice, isNotNull, reason: started);
        expect(calories(twice!, first, first), 360, reason: twice);
        final after = add(twice, next);
        expect(after, isNotNull, reason: twice);
        expect((calories(after!, first, next), calories(after, next, next)), (360, 180), reason: after);
      }
    });
  }
}
