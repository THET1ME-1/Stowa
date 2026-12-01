import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Google Play пускает `ACCESS_BACKGROUND_LOCATION` только с объяснением ДО системного окна:
/// в нём должны быть слово «местоположение», что оно берётся в фоне, когда приложение закрыто,
/// и зачем. Объясняют плашка после «напомнить здесь» и карточка на главной.
void main() {
  Map<String, dynamic> arb(String locale) => jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync()) as Map<String, dynamic>;

  const keys = ['remindPlaceNeedsAlways', 'placesPermissionBody'];

  test('английский: location, background, closed и зачем — напомнить у места', () {
    final en = arb('en');
    for (final key in keys) {
      final text = (en[key] as String).toLowerCase();
      expect(text, contains('location'), reason: key);
      expect(text, contains('background'), reason: key);
      expect(text, contains('closed'), reason: key);
      expect(text, contains('remind'), reason: key);
    }
  });

  test('русский: местоположение, в фоне, закрыта и зачем', () {
    final ru = arb('ru');
    for (final key in keys) {
      final text = (ru[key] as String).toLowerCase();
      expect(text, contains('местоположени'), reason: key);
      expect(text, contains('в фоне'), reason: key);
      expect(text, contains('закрыт'), reason: key);
      expect(text, contains('напомн'), reason: key);
    }
  });
}
