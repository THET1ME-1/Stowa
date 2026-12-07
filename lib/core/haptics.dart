import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'haptics_browser.dart' if (dart.library.js_interop) 'haptics_browser_web.dart';

/// Вибрация Stowa: у каждого действия свой узор, чтобы рука узнавала его без взгляда.
///
/// Удары Flutter на Android — системные `KEYBOARD_TAP` (`mediumImpact`), `VIRTUAL_KEY`
/// (`lightImpact`) и `CONTEXT_CLICK` (`heavyImpact`): многие телефоны их почти не передают
/// (тестировщик 23.11: «почему вибраций нет при удержании заметки и удалении»), и все они
/// для руки одинаковые. Поэтому узоры играет свой канал `stowa/haptics`: на Android —
/// `HapticsChannel.kt` (примитивы `VibrationEffect.Composition`, где их нет — волна силы),
/// на iPhone — `UIImpactFeedbackGenerator` с силой удара (AppDelegate.swift), на сайте —
/// `navigator.vibrate` (Chrome на Android). Узор целиком уходит одним вызовом: три импульса
/// не разносятся таймерами Dart. Канала нет (старый движок, тест) — системное долгое нажатие.
///
/// Долгое нажатие остаётся системным `LONG_PRESS`: оно такое же, как во всех приложениях.
/// Щелчки выбора (полоса времени, карусель, цифры кода) — `HapticFeedback.selectionClick`.
abstract final class Haptics {
  static const channel = MethodChannel('stowa/haptics');

  /// Долгое нажатие: меню заметки, выделение, полоса времени.
  static Future<void> longPress() {
    if (_platform == _Platform.none) return Future.value();
    return _android ? HapticFeedback.vibrate() : HapticFeedback.mediumImpact();
  }

  /// Заметка ушла из строки, голосовое или документ сохранены.
  static Future<void> send() => _play(HapticPattern.send);

  /// Заметку, папку или тег убрали в корзину: три импульса, каждый слабее, как смахнутое
  /// из недавних приложений.
  static Future<void> delete() => _play(HapticPattern.delete);

  /// Стёрли навсегда из корзины: те же три, но глухие и реже.
  static Future<void> purge() => _play(HapticPattern.purge);

  /// «Отменить», возврат из корзины и прежней версии.
  static Future<void> restore() => _play(HapticPattern.restore);

  /// Закрепили (второй щелчок сильнее) или открепили (слабее): наверху главной и в уведомлениях.
  static Future<void> pin(bool on) => _play(on ? HapticPattern.pin : HapticPattern.unpin);

  /// Заметку переложили в папку, папку поставили на новое место, точку — на карту.
  static Future<void> move() => _play(HapticPattern.move);

  /// Пошла запись голосового.
  static Future<void> recordStart() => _play(HapticPattern.recordStart);

  /// Не вышло: неверный код, заметка не сохранилась.
  static Future<void> error() => _play(HapticPattern.error);

  static Future<void> _play(HapticPattern pattern) async {
    switch (_platform) {
      case _Platform.none:
        return;
      case _Platform.browser:
        vibrateInBrowser(pattern.browserPattern);
      case _Platform.android || _Platform.iphone:
        try {
          await channel.invokeMethod<void>('play', [for (final step in pattern.steps) step.toMap()]);
        } on MissingPluginException {
          await (_android ? HapticFeedback.vibrate() : HapticFeedback.mediumImpact());
        }
    }
  }

  static bool get _android => defaultTargetPlatform == TargetPlatform.android;

  static _Platform get _platform {
    if (kIsWeb) return _Platform.browser;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => _Platform.android,
      TargetPlatform.iOS => _Platform.iphone,
      _ => _Platform.none,
    };
  }
}

enum _Platform { android, iphone, browser, none }

/// Вид импульса. Имена — примитивы Android (`PRIMITIVE_TICK`, `CLICK`, `THUD`, `QUICK_RISE`);
/// iPhone берёт для них удар `light`, `rigid`, `heavy`, `soft`.
enum HapticKind {
  /// Короткий тихий щелчок.
  tick(pulseMs: 10),

  /// Чёткий щелчок кнопки.
  click(pulseMs: 18),

  /// Глухой низкий удар.
  thud(pulseMs: 34),

  /// Нарастающий толчок.
  rise(pulseMs: 40);

  const HapticKind({required this.pulseMs});

  /// Длина импульса там, где узор играется включением мотора (сайт, старые Android).
  final int pulseMs;
}

/// Один импульс узора: вид, сила от 0 до 1 и начало в миллисекундах от первого.
class HapticStep {
  const HapticStep(this.kind, this.strength, this.at);

  final HapticKind kind;
  final double strength;
  final int at;

  Map<String, Object> toMap() => {'kind': kind.name, 'strength': strength, 'at': at};
}

/// Узоры всех действий. Числа подбираются на телефоне и меняются здесь; своё у каналов —
/// только запасная волна Android для мотора без примитивов (длина и громкость импульса
/// каждого вида в `HapticsChannel.kt`).
class HapticPattern {
  const HapticPattern(this.name, this.steps);

  final String name;
  final List<HapticStep> steps;

  static const send = HapticPattern('send', [HapticStep(HapticKind.click, 0.8, 0)]);

  static const delete = HapticPattern('delete', [
    HapticStep(HapticKind.click, 1.0, 0),
    HapticStep(HapticKind.click, 0.7, 80),
    HapticStep(HapticKind.click, 0.45, 160),
  ]);

  static const purge = HapticPattern('purge', [
    HapticStep(HapticKind.thud, 1.0, 0),
    HapticStep(HapticKind.thud, 0.75, 120),
    HapticStep(HapticKind.thud, 0.5, 240),
  ]);

  static const restore = HapticPattern('restore', [
    HapticStep(HapticKind.rise, 0.6, 0),
    HapticStep(HapticKind.click, 0.9, 90),
  ]);

  static const pin = HapticPattern('pin', [
    HapticStep(HapticKind.click, 0.55, 0),
    HapticStep(HapticKind.click, 1.0, 90),
  ]);

  static const unpin = HapticPattern('unpin', [
    HapticStep(HapticKind.click, 1.0, 0),
    HapticStep(HapticKind.click, 0.55, 90),
  ]);

  static const move = HapticPattern('move', [
    HapticStep(HapticKind.tick, 0.7, 0),
    HapticStep(HapticKind.thud, 0.6, 50),
  ]);

  static const recordStart = HapticPattern('recordStart', [HapticStep(HapticKind.rise, 1.0, 0)]);

  static const error = HapticPattern('error', [
    HapticStep(HapticKind.thud, 1.0, 0),
    HapticStep(HapticKind.thud, 1.0, 140),
  ]);

  static const all = [send, delete, purge, restore, pin, unpin, move, recordStart, error];

  /// Узор для `navigator.vibrate`: вибрация и пауза по очереди. Силы там нет, слабый
  /// импульс короче.
  List<int> get browserPattern {
    final pattern = <int>[];
    var end = 0;
    for (final step in steps) {
      if (pattern.isNotEmpty) pattern.add((step.at - end).clamp(0, 1000));
      final pulse = (step.kind.pulseMs * (0.5 + step.strength / 2)).round().clamp(8, 100);
      pattern.add(pulse);
      end = step.at + pulse;
    }
    return pattern;
  }
}
