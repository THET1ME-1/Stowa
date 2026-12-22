import 'package:intl/intl.dart';

import '../../domain/diary_edit.dart';
import '../../l10n/app_localizations.dart';

/// Слова дневника питания на языке приложения. Читает их потом разбор заметки, поэтому новый
/// перевод проверяется туда и обратно (`diary_languages_test.dart`).
DiaryWords diaryWords(L l, DateTime now) => DiaryWords(
  grams: l.unitG,
  kcal: l.unitKcal,
  protein: l.chartOfProtein.toLowerCase(),
  fat: l.chartOfFat.toLowerCase(),
  carbs: l.chartOfCarbs.toLowerCase(),
  total: l.diaryTotal,
  day: DateFormat.MMMMd(l.localeName).format(now),
  title: l.diaryTitle,
);
