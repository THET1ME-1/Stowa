import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/hints.dart';

/// Что человек уже видел из знакомства и подсказок: в prefs, с потоком для экранов.
/// Без prefs ([HintsRepository.memory]) живёт в памяти — так его берут тесты.
class HintsRepository {
  HintsRepository(SharedPreferences prefs, {DateTime Function() clock = DateTime.now}) : _prefs = prefs, _clock = clock, _state = _read(prefs); // ignore: prefer_initializing_formals

  HintsRepository.memory([HintsState initial = HintsState.fresh, DateTime Function() clock = DateTime.now]) : _prefs = null, _clock = clock, _state = initial; // ignore: prefer_initializing_formals

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  HintsState _state;
  final _changes = StreamController<HintsState>.broadcast();

  static const _off = 'hints_off';
  static const _done = 'hints_done';
  static const _step = 'hints_step';
  static const _opened = 'hints_opened';
  static const _taught = 'hints_taught';
  static const _closed = 'hints_closed';
  static const _shows = 'hints_shows';

  /// Нет — записано до 22.12.2026, когда карточка открывалась на каждом сохранении.
  static const _version = 'hints_version';

  HintsState get state => _state;

  /// Сегодня по часам хранилища: экраны сверяют день с ним же, а не со своими часами.
  int get today => dayOf(_clock());

  Stream<HintsState> watch() async* {
    yield _state;
    yield* _changes.stream;
  }

  Future<void> record(Iterable<StartEvent> events) => _set(hintsAfter(_state, events, today: today));

  /// Совет карточки попробовали: она своё сказала.
  Future<void> closeStep() => _set(closeStepIn(_state));

  /// Памятку «Что где» открыли — в ней все шаги разом, карточки больше не нужны.
  Future<void> finishSteps() => _set(_state.copyWith(step: () => null, openedOn: () => null));

  /// Знакомство и подсказки закончены: «×» на карточке или человек Stowa уже знает.
  Future<void> finish() => _set(HintsState.finished.copyWith(off: _state.off, done: _state.done));

  Future<void> tipShown(Tip tip) => _set(tipShownIn(_state, tip, today: today));

  Future<void> closeTip(Tip tip) => _set(closeTipIn(_state, tip));

  Future<void> setOff(bool off) => _set(_state.copyWith(off: off));

  /// «Начать знакомство заново»: шаги с первого, подсказки снова видны и включены.
  Future<void> restart() => _set(HintsState.fresh);

  /// «Отменить» после сброса: всё как было.
  Future<void> restore(HintsState state) => _set(state);

  /// Первый запуск версии со знакомством. Место хранилища выбрали раньше — человек давно
  /// пользуется приложением: шаги и подсказки сразу пройдены. Уже решённое не трогается.
  Future<void> settleOldInstall({required bool vaultAskedBefore}) async {
    final prefs = _prefs;
    if (prefs == null || prefs.containsKey(_version)) return;
    // прежнее знакомство уже прочтено в _state: осталось записать его по-новому
    if (prefs.containsKey(_step)) return _set(_state);
    await _set(vaultAskedBefore ? HintsState.finished : HintsState.fresh);
  }

  Future<void> _set(HintsState next) async {
    _state = next;
    _changes.add(next);
    final prefs = _prefs;
    if (prefs == null) return;
    Future<void> day(String key, int? value) => value == null ? prefs.remove(key) : prefs.setInt(key, value);
    await prefs.setInt(_version, 2);
    await prefs.setBool(_off, next.off);
    await prefs.setStringList(_done, [for (final event in next.done) event.name]);
    // «done» вместо имени шага — знакомство закончено
    await prefs.setString(_step, next.step?.name ?? 'done');
    await day(_opened, next.openedOn);
    await day(_taught, next.taughtOn);
    await prefs.setStringList(_closed, [for (final tip in next.closed) tip.name]);
    await prefs.setStringList(_shows, [for (final MapEntry(:key, :value) in next.shows.entries) '${key.name}:$value']);
  }

  static HintsState _read(SharedPreferences prefs) {
    final step = prefs.getString(_step);
    if (step == null) return HintsState.fresh;
    final off = prefs.getBool(_off) ?? false;
    // до 22.12.2026 подсказки возвращались после каждого сохранения: кто успел записать хоть
    // одну заметку, насмотрелся на них вдоволь
    if (!prefs.containsKey(_version)) return (step == StartStep.stow.name ? HintsState.fresh : HintsState.finished).copyWith(off: off);
    return HintsState(
      off: off,
      done: {for (final name in prefs.getStringList(_done) ?? const <String>[]) ?StartEvent.values.asNameMap()[name]},
      step: StartStep.values.asNameMap()[step],
      openedOn: prefs.getInt(_opened),
      taughtOn: prefs.getInt(_taught),
      closed: {for (final name in prefs.getStringList(_closed) ?? const <String>[]) ?Tip.values.asNameMap()[name]},
      shows: {
        for (final one in prefs.getStringList(_shows) ?? const <String>[]) ?Tip.values.asNameMap()[one.split(':').first]: int.tryParse(one.split(':').last) ?? 0,
      },
    );
  }
}
