import 'dart:math' as math;

import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../data/repositories/items_repository.dart' show ItemCard;
import 'day_carousel.dart';

/// Лента, к которой привязана карусель дней: её прокрутка и где в ней каждый день.
abstract interface class FeedDaySource {
  ScrollPosition? get feedPosition;

  /// Дни ленты от нового к старому и смещение прокрутки, при котором заголовок дня стоит на
  /// [line] точек ниже верха прокрутки.
  List<({DateTime day, double offset})> dayOffsets(double line);
}

/// Связь карусели дней с лентой. Ведёт кто-то один: палец на карусели — лента едет за ней;
/// прокрутка ленты — карусель показывает день, что сейчас сверху. Положение между днями
/// дробное, поэтому обе стороны движутся плавно, а не скачками по дню. Одна и та же связь
/// у телефона (карусель над лентой) и у сайта (вкладка «Календарь» рядом с «Главной»).
class FeedDays {
  FeedDays({required this.source, required this.line, required this.more, required this.reset, this.gap});

  /// Лента сейчас; null — её нет на экране (на сайте вкладка «Главная» закрыта).
  final FeedDaySource? Function() source;

  /// На какой высоте под верхом прокрутки встаёт заголовок дня.
  final double line;

  /// Подгрузить в ленту ещё старых заметок; вернуть ленте её обычные 20.
  final VoidCallback more;
  final VoidCallback reset;

  /// Насколько карусель сейчас ниже верха прокрутки: над ней видна шапка, 0 — прилипла.
  /// null — шапки над каруселью нет (сайт).
  final double Function()? gap;

  /// Сколько дней назад от самого свежего, дробное: 0 — самый свежий день ленты.
  final at = ValueNotifier<double>(0);
  var days = <CarouselDay>[];

  /// В базе есть заметки старше ленты: у её конца подгружается ещё.
  var hasOlder = false;

  /// Сдвиг заметок вверх, пока палец держит карусель при видимой шапке. Прокрутка ленты
  /// увела бы шапку, а с ней и карусель из-под пальца (хозяин 06.12.2026: «вся шапка
  /// скрывается, он переходит выше, а палец остался на месте»), поэтому шапка и карусель
  /// стоят, а заметки едут под каруселью этим сдвигом. Отпустили — сдвиг плавно
  /// превращается в прокрутку: заметки стоят, шапка уезжает вверх.
  final shift = ValueNotifier<double>(0);

  /// Палец на карусели: лента её не двигает.
  var _held = false;

  /// Пока держат при видимой шапке — на какой прокрутке карусель прилипла бы.
  double? _pinAt;

  /// Сдвиг переходит в прокрутку: с какой прокрутки, сколько и сколько уже идёт.
  Ticker? _settling;
  double _settleFrom = 0;
  double _settleTo = 0;
  double _settleShift = 0;

  void dispose() {
    _settling?.dispose();
    at.dispose();
    shift.dispose();
  }

  void hold(bool on) {
    final position = source()?.feedPosition;
    if (on) {
      _finishSettle();
      _held = true;
      final top = gap?.call() ?? 0;
      _pinAt = position != null && top > 0.5 ? position.pixels + top : null;
      return;
    }
    final by = shift.value;
    final pinAt = _pinAt;
    _pinAt = null;
    if (position == null || pinAt == null || by <= 0) {
      shift.value = 0;
      _held = false;
      return;
    }
    // конец: карусель прилипла, день под ней — прокрутка до места дня. Пока карусель не
    // прилипла, шапка, карусель и заметки уезжают вверх вместе; дальше заметки стоят,
    // а сдвиг тает ровно на столько, на сколько выросла прокрутка
    _settleFrom = position.pixels;
    _settleTo = math.min(pinAt + by, position.maxScrollExtent);
    _settleShift = by;
    _settling = Ticker((elapsed) {
      final t = (elapsed.inMicroseconds / Motion.medium.inMicroseconds).clamp(0.0, 1.0);
      final pixels = _settleFrom + (_settleTo - _settleFrom) * Motion.emphasized.transform(t);
      position.jumpTo(pixels);
      shift.value = (_settleTo - pixels).clamp(0.0, _settleShift);
      if (t >= 1) _finishSettle();
    })..start();
  }

  /// Перевод сдвига в прокрутку — сразу до конца (снова коснулись карусели).
  void _finishSettle() {
    final ticker = _settling;
    if (ticker == null) return;
    _settling = null;
    ticker.dispose();
    source()?.feedPosition?.jumpTo(_settleTo);
    shift.value = 0;
    _held = false;
  }

  /// Карусель сдвинулась: лента — к тому же месту между днями. Дотянули до самого старого
  /// дня — лента подгружает ещё, и в карусели появляются дни старше.
  void scrub(double back) {
    final feed = source();
    final position = feed?.feedPosition;
    final offsets = feed?.dayOffsets(line) ?? const [];
    if (position == null || offsets.isEmpty || days.isEmpty) return;
    final share = back.clamp(0.0, offsets.length - 1.0);
    final index = share.floor();
    final next = math.min(index + 1, offsets.length - 1);
    // места дней лента меряет уже со сдвигом — он сдвинул их вверх
    final moved = shift.value;
    final target = moved + offsets[index].offset + (offsets[next].offset - offsets[index].offset) * (share - index);
    if (_pinAt case final pinAt?) {
      // шапка видна: прокрутка стоит, заметки едут сдвигом так, что день встаёт под каруселью;
      // не дальше, чем потом дойдёт настоящая прокрутка, — иначе при отпускании был бы скачок
      shift.value = (target - pinAt).clamp(0.0, math.max(0.0, position.maxScrollExtent - pinAt));    } else {
      position.jumpTo(target.clamp(position.minScrollExtent, position.maxScrollExtent));
    }
    if (hasOlder && back > days.length - 1.6) more();
  }

  /// Лента прокрутилась: карусель показывает день, что сейчас сверху. Листает человек (палец,
  /// колесо мыши) — у конца ленты подгружается ещё, а у верха лента снова держит свои 20.
  /// После сборки или прыжка от карусели — только сверка: короткая лента у верха иначе
  /// подгружала бы и сбрасывала себя по кругу без конца (CI 06.12.2026, монитор).
  void follow() {
    final feed = source();
    final position = feed?.feedPosition;
    // сдвиг ещё переходит в прокрутку, а ленту уже взяли пальцем: прыжок прокрутки оборвал бы
    // её жест, поэтому остаток сдвига снимается без прокрутки
    if (_settling != null && position != null && position.userScrollDirection != ScrollDirection.idle) {
      _settling!.dispose();
      _settling = null;
      shift.value = 0;
      _held = false;
    }
    if (_held || days.isEmpty) return;
    final last = days.length - 1.0;
    if (position == null) {
      at.value = 0;
      return;
    }
    // дни у конца ленты до верха не доходят: их место — край прокрутки
    final offsets = [
      for (final one in feed?.dayOffsets(line) ?? const <({DateTime day, double offset})>[])
        (day: one.day, offset: one.offset.clamp(position.minScrollExtent, position.maxScrollExtent)),
    ];
    if (offsets.isEmpty) {
      at.value = 0;
      return;
    }
    if (position.userScrollDirection != ScrollDirection.idle) {
      if (position.pixels <= 0) {
        reset();
      } else if (hasOlder && position.extentAfter < 900) {
        more();
      }
    }
    final y = position.pixels;
    var share = 0.0;
    if (y >= offsets.last.offset) {
      share = offsets.length - 1.0;
    } else if (y > offsets.first.offset) {
      for (var index = 0; index < offsets.length - 1; index++) {
        final from = offsets[index].offset, to = offsets[index + 1].offset;
        if (y >= from && y < to) {
          share = index + (to - from <= 0 ? 1 : (y - from) / (to - from));
          break;
        }
      }
    }
    at.value = share.clamp(0.0, last);
  }
}

/// Дни ленты для карусели: от старых к новым, у дня — сколько заметок, цвета папок (без
/// повторов, частые первыми) и первая картинка. Группировка та же, что у ленты по дням.
List<CarouselDay> carouselDays(List<ItemCard> recent) {
  final days = <DateTime, List<ItemCard>>{};
  for (final item in recent) {
    final at = item.createdAt;
    days.putIfAbsent(DateTime(at.year, at.month, at.day), () => []).add(item);
  }
  return [
    for (final MapEntry(key: day, value: items) in days.entries.toList().reversed)
      (
        day: day,
        count: items.length,
        colors: () {
          final counts = <Color, int>{};
          for (final item in items) {
            final color = item.folderColor ?? Tokens.muted;
            counts[color] = (counts[color] ?? 0) + 1;
          }
          return (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((entry) => entry.key).toList();
        }(),
        photo: items.map((item) => item.thumbPath).nonNulls.firstOrNull,
      ),
  ];
}
