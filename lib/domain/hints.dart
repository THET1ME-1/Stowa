/// Знакомство с приложением и подсказки по месту: только правила, без хранения.
/// Описание — `docs/specs/2026-11-16-onboarding-design.md`.
///
/// Главное правило — не надоедать (хозяин 22.12.2026: «меня бесит, что после каждого действия
/// снова вылезают подсказки»): одна подсказка в день, каждая один раз и до первого действия, а
/// «×» на карточке заканчивает всё знакомство.
library;

/// Шаги знакомства над строкой главной, по порядку.
enum StartStep { stow, search, remind, folder, tag, commands }

/// Что человек сделал строкой: умеет — объяснять не надо.
enum StartEvent { stowed, found, reminded, foldered, tagged, commanded }

/// Подсказки по месту, по одной на экран.
/// [edgeDrag] — не плашка, а призрачный палец на макете телефона в «Под рукой» (17.12.2026):
/// показ считается заходом, первая протяжка или касание макета её закрывает.
enum Tip { noteBar, longPress, catalog, folderMenu, sort, canvas, base, aiKey, edge, edgeDrag }

/// Действие, которое делает шаг.
const _eventOf = {
  StartStep.stow: StartEvent.stowed,
  StartStep.search: StartEvent.found,
  StartStep.remind: StartEvent.reminded,
  StartStep.folder: StartEvent.foldered,
  StartStep.tag: StartEvent.tagged,
  StartStep.commands: StartEvent.commanded,
};

/// Ответы на вопрос самого экрана («где взять ключ», «как это тянуть»): человек пришёл за ними,
/// поэтому дневной счёт их не касается, а заходов — до трёх.
const _onTheSpot = {Tip.aiKey, Tip.edgeDrag};

int _showLimit(Tip tip) => _onTheSpot.contains(tip) ? 3 : 1;

/// День числом: 20261222.
int dayOf(DateTime at) => at.year * 10000 + at.month * 100 + at.day;

class HintsState {
  const HintsState({this.off = false, this.done = const {}, this.step = StartStep.stow, this.openedOn, this.taughtOn, this.closed = const {}, this.shows = const {}});

  /// Новичок: первый шаг, ничего не показано.
  static const fresh = HintsState();

  /// Знакомство закончено, подсказки закрыты: после «×» и у тех, кто Stowa уже знает.
  static const finished = HintsState(step: null, closed: {...Tip.values});

  /// Человек выключил подсказки в настройках.
  final bool off;
  final Set<StartEvent> done;

  /// Последний открытый шаг; null — знакомство закончено.
  final StartStep? step;

  /// День, когда карточка шага открылась; null — её уже убрали. Первой карточке день не нужен:
  /// она ждёт первую заметку.
  final int? openedOn;

  /// День последней подсказки любого вида: вторая в этот день не появится.
  final int? taughtOn;
  final Set<Tip> closed;
  final Map<Tip, int> shows;

  HintsState copyWith({bool? off, Set<StartEvent>? done, StartStep? Function()? step, int? Function()? openedOn, int? taughtOn, Set<Tip>? closed, Map<Tip, int>? shows}) => HintsState(
    off: off ?? this.off,
    done: done ?? this.done,
    step: step == null ? this.step : step(),
    openedOn: openedOn == null ? this.openedOn : openedOn(),
    taughtOn: taughtOn ?? this.taughtOn,
    closed: closed ?? this.closed,
    shows: shows ?? this.shows,
  );
}

/// Шаг, который сейчас стоит над строкой; null — карточки нет.
StartStep? visibleStep(HintsState state, {required int today}) => state.off ? null : _open(state, today);

StartStep? _open(HintsState state, int today) => state.step == StartStep.stow || state.openedOn == today ? state.step : null;

/// События одного сохранения разом. Любое сохранение убирает карточку, попробовал человек её
/// совет или нет. Следующая открывается на первом сохранении другого дня, а поиск — сразу после
/// первой заметки: без неё искать было нечего.
HintsState hintsAfter(HintsState state, Iterable<StartEvent> events, {required int today}) {
  final next = state.copyWith(done: {...state.done, ...events});
  final step = next.step;
  if (step == null) return next;
  final stowed = events.contains(StartEvent.stowed);
  if (step == StartStep.stow) return stowed ? _openNext(next, today) : next;
  if (_open(next, today) != null) return stowed || events.contains(_eventOf[step]) ? closeStepIn(next) : next;
  return stowed && next.taughtOn != today ? _openNext(next, today) : next;
}

/// Карточку убрали: совет попробовали или прочли.
HintsState closeStepIn(HintsState state) => state.copyWith(openedOn: () => null);

/// Следующее, чего человек ещё не делал; всё делал — знакомство закончено.
HintsState _openNext(HintsState state, int today) {
  final next = StartStep.values.skip(state.step!.index + 1).where((step) => !state.done.contains(_eventOf[step])).firstOrNull;
  if (next == null) return state.copyWith(step: () => null, openedOn: () => null);
  return state.copyWith(step: () => next, openedOn: () => today, taughtOn: today);
}

/// Подсказку можно показать: не выключены, не закрыта, ещё не показана, и сегодня других не было.
/// «Зажми заметку» ждёт конца знакомства: на главной не бывает двух советов разом.
bool tipVisible(HintsState state, Tip tip, {required int today}) {
  if (state.off || state.closed.contains(tip) || (state.shows[tip] ?? 0) >= _showLimit(tip)) return false;
  if (tip == Tip.longPress && state.step != null) return false;
  return _onTheSpot.contains(tip) || state.taughtOn != today;
}

HintsState tipShownIn(HintsState state, Tip tip, {required int today}) =>
    state.copyWith(shows: {...state.shows, tip: (state.shows[tip] ?? 0) + 1}, taughtOn: _onTheSpot.contains(tip) ? null : today);

HintsState closeTipIn(HintsState state, Tip tip) => state.copyWith(closed: {...state.closed, tip});
