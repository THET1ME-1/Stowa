import 'package:flutter/material.dart' show Brightness, Color, HSLColor;
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/theme/folder_palette.dart';
import 'package:stowa/core/theme/palette.dart';
import 'package:stowa/core/theme/text_colors.dart';
import 'package:stowa/domain/appearance.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

/// Хозяин 05.12.2026: «цвета должны хорошо смотреться как на светлой, так на тёмной теме и любой,
/// что человек поставит».
void main() {
  // все темы Stowa: графит обоих видов, чёрный фон, цветные «Сочно» и «Точь-в-точь» обоих видов
  final palettes = <String, StowaPalette>{
    'графит тёмный': StowaPalette.graphiteDark,
    'графит светлый': StowaPalette.graphiteLight,
    'чёрный': StowaPalette.graphiteDark.amoled(),
    for (final MapEntry(:key, :value) in FolderPalette.colors.entries)
      for (final vibrant in [true, false])
        for (final brightness in Brightness.values) '$key ${vibrant ? 'сочно' : 'точь'} ${brightness.name}': paletteFor(Appearance(seed: value.toARGB32(), vibrant: vibrant), brightness),
  };
  // своё: чистые цвета с круга оттенков, самые трудные
  final colors = [...textPalette, const Color(0xFFFFFFFF), const Color(0xFF000000), const Color(0xFFFFFF00), const Color(0xFF0000FF)];

  test('цвет текста читается на фоне любой темы: контраст не ниже 4,5', () {
    for (final MapEntry(key: name, value: palette) in palettes.entries) {
      for (final color in colors) {
        final ink = textInk(color, palette.background);
        expect(_contrast(ink, palette.background), greaterThanOrEqualTo(4.5), reason: '$name, ${FolderPalette.keyOf(color)}');
        // и на подложке карточки тоже
        expect(_contrast(textInk(color, palette.container), palette.container), greaterThanOrEqualTo(4.5), reason: '$name карточка, ${FolderPalette.keyOf(color)}');
      }
    }
  });

  test('оттенок сохраняется: красный остаётся красным, синий — синим', () {
    for (final palette in [StowaPalette.graphiteDark, StowaPalette.graphiteLight]) {
      for (final color in textPalette) {
        final hue = HSLColor.fromColor(color).hue;
        final ink = HSLColor.fromColor(textInk(color, palette.background)).hue;
        final gap = (hue - ink).abs() % 360;
        expect(gap < 25 || gap > 335, isTrue, reason: '${FolderPalette.keyOf(color)}: $hue → $ink');
      }
    }
  });

  test('пастель на тёмном фоне не трогается: она и так читается', () {
    for (final color in textPalette) {
      expect(textInk(color, StowaPalette.graphiteDark.background), color);
    }
  });

  test('фон маркера: текст на нём читается, цвет виден', () {
    for (final MapEntry(key: name, value: palette) in palettes.entries) {
      for (final color in colors) {
        final fill = markFill(color, palette.container, palette.onSurface);
        expect(_contrast(palette.onSurface, fill), greaterThanOrEqualTo(4.5), reason: '$name, ${FolderPalette.keyOf(color)}');
        expect(fill, isNot(palette.container), reason: 'маркер не пропадает: $name, ${FolderPalette.keyOf(color)}');
      }
    }
  });

  test('палитра текста — двенадцать цветов папок, маркер по умолчанию — жёлтый', () {
    expect(textPalette, FolderPalette.colors.values.toList());
    expect(highlightDefault, FolderPalette.colors['amber']);
  });
}
