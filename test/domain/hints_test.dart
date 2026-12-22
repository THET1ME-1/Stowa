import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/hints_repository.dart';
import 'package:stowa/domain/hints.dart';

// хозяин 22.12.2026: «меня бесит, что после каждого действия в приложении снова вылезают
// подсказки, уже раз сто» — «×» закрывал один шаг, а следующее сохранение открывало новый
void main() {
  const monday = 20261221, tuesday = 20261222, wednesday = 20261223;
  HintsState stow(HintsState state, int day, [List<StartEvent> also = const []]) => hintsAfter(state, [StartEvent.stowed, ...also], today: day);

  test('первый день: карточка первой заметки и поиск, дальше тишина', () {
    var state = HintsState.fresh;
    expect(visibleStep(state, today: monday), StartStep.stow);
    state = stow(state, monday);
    expect(visibleStep(state, today: monday), StartStep.search);
    // поиск не попробовал, а записал ещё одну — карточка больше не возвращается
    for (var note = 0; note < 10; note++) {
      state = stow(state, monday);
      expect(visibleStep(state, today: monday), isNull, reason: 'заметка $note');
    }
  });

  test('дальше — не больше одной карточки в день, и каждая до первого действия', () {
    var state = stow(HintsState.fresh, monday);
    final shown = <StartStep>[];
    for (var day = tuesday; day < tuesday + 8; day++) {
      for (var note = 0; note < 5; note++) {
        state = stow(state, day);
        if (visibleStep(state, today: day) case final step?) shown.add(step);
      }
    }
    expect(shown, [StartStep.remind, StartStep.folder, StartStep.tag, StartStep.commands]);
    expect(state.step, isNull);
  });

  test('карточку не тронули — назавтра её уже нет, она не висит неделями', () {
    final state = stow(HintsState.fresh, monday);
    expect(visibleStep(state, today: monday), StartStep.search);
    expect(visibleStep(state, today: tuesday), isNull);
  });

  test('сделанное заранее не объясняется', () {
    var state = stow(HintsState.fresh, monday, [StartEvent.tagged, StartEvent.reminded]);
    state = stow(state, tuesday);
    expect(visibleStep(state, today: tuesday), StartStep.folder);
    state = stow(state, wednesday);
    expect(visibleStep(state, today: wednesday), StartStep.commands);
  });

  test('«×» заканчивает всё: ни карточек, ни подсказок на экранах', () {
    var state = stow(HintsState.fresh, monday);
    state = HintsState.finished.copyWith(done: state.done);
    for (var day = tuesday; day < tuesday + 5; day++) {
      state = stow(state, day);
      expect(visibleStep(state, today: day), isNull);
    }
    expect([for (final tip in Tip.values) if (tipVisible(state, tip, today: wednesday)) tip], isEmpty);
  });

  test('подсказка на экране — один раз и не в тот же день, что другая', () {
    var state = const HintsState(step: null);
    expect(tipVisible(state, Tip.catalog, today: monday), isTrue);
    state = tipShownIn(state, Tip.catalog, today: monday);
    expect(tipVisible(state, Tip.canvas, today: monday), isFalse);
    expect(tipVisible(state, Tip.canvas, today: tuesday), isTrue);
    expect(tipVisible(state, Tip.catalog, today: tuesday), isFalse);
    // «зажми заметку» ждёт конца знакомства, выключенные молчат
    expect(tipVisible(HintsState.fresh, Tip.longPress, today: monday), isFalse);
    expect(tipVisible(const HintsState(step: null, off: true), Tip.catalog, today: monday), isFalse);
  });

  test('в день карточки подсказок на экранах нет, и подсказка не возвращает вчерашнюю карточку', () {
    var state = stow(HintsState.fresh, monday);
    expect(tipVisible(state, Tip.noteBar, today: monday), isFalse);
    expect(tipVisible(state, Tip.noteBar, today: tuesday), isTrue);
    state = tipShownIn(state, Tip.noteBar, today: tuesday);
    expect(visibleStep(state, today: tuesday), isNull);
    expect(visibleStep(stow(state, tuesday), today: tuesday), isNull);
  });

  test('где взять ключ ИИ и как тянуть корешки — до трёх заходов: это ответ на месте', () {
    var state = stow(HintsState.fresh, monday);
    for (var visit = 0; visit < 3; visit++) {
      expect(tipVisible(state, Tip.aiKey, today: monday), isTrue);
      state = tipShownIn(state, Tip.aiKey, today: monday);
    }
    expect(tipVisible(state, Tip.aiKey, today: monday), isFalse);
  });

  group('хранилище', () {
    late DateTime now;
    Future<HintsRepository> open() async => HintsRepository(await SharedPreferences.getInstance(), clock: () => now);
    setUp(() {
      now = DateTime(2026, 12, 21, 10);
      SharedPreferences.setMockInitialValues({});
    });

    test('новичок — знакомство с начала, ход сохраняется', () async {
      final hints = await open();
      await hints.settleOldInstall(vaultAskedBefore: false);
      expect(visibleStep(hints.state, today: hints.today), StartStep.stow);
      await hints.record([StartEvent.stowed]);
      final again = await open();
      expect(visibleStep(again.state, today: again.today), StartStep.search);
      now = DateTime(2026, 12, 22, 10);
      expect(visibleStep(again.state, today: again.today), isNull);
    });

    test('«×» помнится после перезапуска', () async {
      final hints = await open();
      await hints.settleOldInstall(vaultAskedBefore: false);
      await hints.record([StartEvent.stowed]);
      await hints.finish();
      expect((await open()).state.step, isNull);
      expect((await open()).state.closed, Tip.values.toSet());
    });

    test('обновление посреди прежнего знакомства: подсказки замолкают сами', () async {
      SharedPreferences.setMockInitialValues({'hints_step': 'tag', 'hints_stows': 9, 'hints_shows': ['noteBar:1'], 'hints_off': false});
      final hints = await open();
      await hints.settleOldInstall(vaultAskedBefore: true);
      expect(hints.state.step, isNull);
      expect(hints.state.closed, Tip.values.toSet());
      // не записал ещё ничего — знакомство остаётся
      SharedPreferences.setMockInitialValues({'hints_step': 'stow', 'hints_stows': 0});
      expect((await open()).state.step, StartStep.stow);
      // выключил сам — выключено
      SharedPreferences.setMockInitialValues({'hints_step': 'tag', 'hints_off': true});
      expect((await open()).state.off, isTrue);
    });

    test('старая установка — ни шагов, ни подсказок; «заново» возвращает', () async {
      final hints = await open();
      await hints.settleOldInstall(vaultAskedBefore: true);
      expect(hints.state.step, isNull);
      expect(tipVisible(hints.state, Tip.noteBar, today: hints.today), isFalse);
      // второй запуск ничего не трогает
      await hints.restart();
      await hints.settleOldInstall(vaultAskedBefore: true);
      expect(visibleStep((await open()).state, today: hints.today), StartStep.stow);
    });
  });
}
