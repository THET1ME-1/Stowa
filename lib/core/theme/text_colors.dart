import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'folder_palette.dart';

/// Цвета текста и маркера в заметке. В файле лежит один цвет — как его выбрали (пастель
/// палитры или свой с круга), а показывается он под тему: оттенок тот же, светлота такая,
/// чтобы читалось на любом фоне. Так `<span style="color:…">` из Obsidian тоже читается.

/// Двенадцать цветов палитры папок: на графите они одной светлоты, ни один не кричит.
final List<Color> textPalette = FolderPalette.colors.values.toList();

/// `==маркер==` без своего цвета — жёлтый, как в Obsidian.
final Color highlightDefault = FolderPalette.colors['amber']!;

const _readable = 4.5;

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

/// Цвет текста [stored] на фоне [background]: читается как есть — как есть; иначе тот же
/// оттенок OKLCH светлее (на тёмном) или темнее (на светлом), пока контраст не станет 4,5.
/// Насыщенность уменьшается, только если цвет с ней не помещается в sRGB.
Color textInk(Color stored, Color background) {
  if (_contrast(stored, background) >= _readable) return stored;
  final (l, c, h) = _toOklch(stored);
  final lighter = background.computeLuminance() < 0.18;
  for (var step = 1; step <= 100; step++) {
    final lightness = (lighter ? l + step / 100 : l - step / 100).clamp(0.0, 1.0);
    final candidate = _fromOklch(lightness, c, h);
    if (_contrast(candidate, background) >= _readable) return candidate;
    if (lightness == 0 || lightness == 1) break;
  }
  return lighter ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
}

/// Подложка маркера [stored] под текстом цвета [text] на фоне [background]: цвет поверх фона
/// с долей 0,45 (светлые темы) или 0,35 (тёмные); не читается текст — доля меньше, но не
/// ниже 0,12: маркер должен остаться видным.
Color markFill(Color stored, Color background, Color text) {
  var share = background.computeLuminance() < 0.18 ? 0.35 : 0.45;
  var fill = Color.alphaBlend(stored.withValues(alpha: share), background);
  while (_contrast(text, fill) < _readable && share > 0.12) {
    share -= 0.03;
    fill = Color.alphaBlend(stored.withValues(alpha: share), background);
  }
  return fill;
}

// OKLab (Björn Ottosson): светлота, насыщенность, оттенок

double _linear(double channel) => channel <= 0.04045 ? channel / 12.92 : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

double _gamma(double channel) => channel <= 0.0031308 ? 12.92 * channel : 1.055 * math.pow(channel, 1 / 2.4) - 0.055;

(double, double, double) _toOklch(Color color) {
  final r = _linear(color.r), g = _linear(color.g), b = _linear(color.b);
  final l = math.pow(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b, 1 / 3).toDouble();
  final m = math.pow(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b, 1 / 3).toDouble();
  final s = math.pow(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b, 1 / 3).toDouble();
  final lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s;
  final a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
  final bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
  return (lightness, math.sqrt(a * a + bb * bb), math.atan2(bb, a));
}

(double, double, double)? _rgb(double lightness, double chroma, double hue) {
  final a = chroma * math.cos(hue), b = chroma * math.sin(hue);
  final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3).toDouble();
  final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3).toDouble();
  final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3).toDouble();
  final r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s;
  final g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s;
  final bl = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s;
  const eps = 1e-4;
  if ([r, g, bl].any((channel) => channel < -eps || channel > 1 + eps)) return null;
  return (r, g, bl);
}

Color _fromOklch(double lightness, double chroma, double hue) {
  // насыщенность сбавляется, пока цвет не помещается в sRGB: оттенок остаётся тем же
  var c = chroma;
  var rgb = _rgb(lightness, c, hue);
  while (rgb == null && c > 0) {
    c = math.max(0, c - 0.005);
    rgb = _rgb(lightness, c, hue);
  }
  final (r, g, b) = rgb ?? (lightness, lightness, lightness);
  return Color.from(alpha: 1, red: _gamma(r.clamp(0, 1)), green: _gamma(g.clamp(0, 1)), blue: _gamma(b.clamp(0, 1)));
}
