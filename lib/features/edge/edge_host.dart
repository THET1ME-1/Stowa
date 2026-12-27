import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pressable.dart';
import '../../data/providers.dart';
import '../../data/repositories/items_repository.dart';
import '../../domain/edge_settings.dart';
import '../../domain/note_blocks.dart' show toggleCheckLine;
import '../../domain/spine_colors.dart';
import '../../domain/sticker_geometry.dart' show circleSize;
import '../../l10n/app_localizations.dart';
import '../../services/edge_channel.dart';
import '../../services/launch_actions.dart' show LaunchAction;
import 'edge_voice.dart';
import '../composer/line_dock.dart';
import '../folder/folder_screen.dart';
import '../home/folder_shelf.dart';
import '../home/note_timeline.dart';
import '../item/item_actions.dart';
import '../item/item_screen.dart';
import '../tags/tag_search.dart';
import '../settings/edge_screen.dart';

/// Ширина полки; на узком экране — чуть меньше экрана.
const _shelfWidth = 312.0;

/// Сколько снизу закрывает строка ввода: последние карточки прокручиваются над ней.
const _dockSpace = 150.0;

/// Последних заметок на полке: всё остальное — поиском строки или в самом приложении.
const _recentOnShelf = 10;

/// Отступ полки от края экрана.
const _edgeGap = 8.0;

/// Затемнение за открытой полкой.
const _scrimAlpha = 0.32;

/// Бросок пальцем быстрее этого (долей пути полки в секунду) решает сам, куда ей ехать.
const _flingSpeed = 1.0;

/// Проявление строк полки при открытии: каждая на 25 мс позже предыдущей.
const _riseStep = Duration(milliseconds: 25);
const _riseRows = 16;
final _riseTotal = Motion.long + _riseStep * _riseRows;

/// Полка «Под рукой» в окне поверх других приложений (движок `edgeMain`, окно ставит
/// EdgeService во весь экран, пока полка открыта). Шапка, папки, закреплённые, недавние и
/// та же строка, что в приложении; заметка и настройка корешков открываются в самой полке.
/// Полка выезжает и уезжает здесь, в Dart: служба только сообщает касания и свайп корешков.
/// Движок живёт всё время службы, поэтому полка же шлёт службе цвета корешков.
class EdgeHost extends ConsumerStatefulWidget {
  const EdgeHost({super.key});

  @override
  ConsumerState<EdgeHost> createState() => _EdgeHostState();
}

class _EdgeHostState extends ConsumerState<EdgeHost> with TickerProviderStateMixin {
  final _shelfNavigator = GlobalKey<NavigatorState>();

  // пока база не ответила, считаем скрытое открытым: полка не покажет лишнего
  bool get _hiddenOpen => ref.read(hiddenRowsProvider).value ?? true;

  /// 0 — полка за краем, 1 — на месте.
  late final _reveal = AnimationController(vsync: this);

  /// Проявление строк полки при каждом открытии.
  late final _rise = AnimationController(vsync: this, duration: _riseTotal, value: 1);

  StreamSubscription<EdgeEvent>? _events;

  /// Путь полки от места за краем до места на экране: ширина и отступ от края.
  double _travel = _shelfWidth + _edgeGap;

  /// Полка уже уезжает: окно уберётся, когда она скроется.
  bool _closing = false;

  /// Свайп начался с закрытой полки (открывают) или с открытой (убирают).
  bool _swipeOpens = true;
  double _swipeFrom = 0;

  @override
  void initState() {
    super.initState();
    _events = ref.read(edgeChannelProvider).events.listen(_onEvent);
    // касание тега на странице заметки в полке (STOWA-10): главной тут нет — ищет строка полки
    ref.listenManual(tagSearchProvider, (_, request) {
      if (request == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _line.currentState?.searchTag(request.tag));
    });
    // замер плавности в profile-сборке: кадры каждого движения полки в журнал
    if (kProfileMode) {
      SchedulerBinding.instance.addTimingsCallback(_frames);
      _reveal.addStatusListener(_reportFrames);
    }
    // напоминание из набранного на полке встаёт сразу, как в окне виджета
    ref.listenManual(remindersProvider, (previous, next) {
      final reminders = next.value;
      if (reminders != null) ref.read(reminderServiceProvider).sync(reminders, ref.read(clockProvider)());
    });
    ref.listenManual(pinnedItemsProvider, (previous, next) => _sendSpines());
    ref.listenManual(privacyLockProvider, (previous, next) => _guard());
    ref.listenManual(hiddenRowsProvider, (previous, next) => _guard());
  }

  bool? _wasGuarded;

  /// Замок появился или ушёл, пока полка жива (она живёт днями): открытая в ней заметка и
  /// найденное строкой уходят сразу.
  void _guard() {
    if (!mounted) return;
    final guarded = _guarded;
    if (guarded && _wasGuarded == false) {
      _shelfNavigator.currentState?.popUntil((route) => route.isFirst);
      // строка заводится заново: в прежней осталось найденное до замка
      setState(() => _line = GlobalKey<LineDockState>());
    }
    _wasGuarded = guarded;
    _sendSpines();
  }

  final _motionFrames = <Duration>[];
  final _buildFrames = <Duration>[];
  final _rasterFrames = <Duration>[];
  bool _measuring = false;

  void _frames(List<FrameTiming> timings) {
    if (!_measuring) return;
    _motionFrames.addAll(timings.map((timing) => timing.totalSpan));
    _buildFrames.addAll(timings.map((timing) => timing.buildDuration));
    _rasterFrames.addAll(timings.map((timing) => timing.rasterDuration));
  }

  // тайминги Flutter присылает пачками с опозданием до 100 мс: итог — чуть позже конца движения
  void _reportFrames(AnimationStatus status) {
    if (status.isAnimating) {
      _measuring = true;
      return;
    }
    Timer(const Duration(milliseconds: 250), () {
      _measuring = false;
      if (_motionFrames.isEmpty) return;
      final sorted = [..._motionFrames]..sort();
      final slow = sorted.where((span) => span > const Duration(milliseconds: 16)).length;
      String worst(List<Duration> spans) => '${spans.reduce((a, b) => a > b ? a : b).inMicroseconds / 1000}';
      debugPrint(
        'StowaEdge frames: ${sorted.length}, slow $slow, median ${sorted[sorted.length ~/ 2].inMicroseconds / 1000} ms, '
        'worst ${sorted.last.inMicroseconds / 1000} ms (build ${worst(_buildFrames)}, raster ${worst(_rasterFrames)})',
      );
      _motionFrames.clear();
      _buildFrames.clear();
      _rasterFrames.clear();
    });
  }

  @override
  void dispose() {
    if (kProfileMode) SchedulerBinding.instance.removeTimingsCallback(_frames);
    _events?.cancel().ignore();
    _reveal.dispose();
    _rise.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  void _onEvent(EdgeEvent event) {
    if (!mounted) return;
    switch (event) {
      case EdgeOpen(:final typing):
        _open();
        if (typing) _withLine(_type);
      case EdgeOpenLast():
        _open();
        _openLast().ignore();
      // удержание: у корешков плашка записи, полка не выезжает
      case EdgeVoiceStart():
        if (_voice || _reveal.value > 0) return;
        ref.read(edgeChannelProvider).opened().ignore();
        setState(() => _voice = true);
      // палец поднят — запись идёт дальше: руки свободны, остановит кнопка на плашке
      case EdgeVoiceStop():
        break;
      // запись свёрнута в круг, корешки тронули: служба шлёт это вместо их жеста
      case EdgeVoiceUnfold():
        _voiceKey.currentState?.unfold().ignore();
      case EdgeVoiceMoved(:final at):
        _voiceKey.currentState?.moved(at);
      case EdgeDragStart():
        _swipeStart(opens: true);
      case EdgeDrag(:final distance):
        _reveal.value = _swipeFrom + distance / _travel;
      case EdgeDragEnd(:final velocity):
        _settle(velocity / _travel);
      case EdgeDismiss():
        _close();
      // окна уже нет: без движения в закрытое состояние, иначе следующее открытие решило бы,
      // что полка на месте, не выехало бы и не ответило службе
      case EdgeClosed():
        // идущая запись отменится сама: плашка уходит вместе с окном
        if (_voice) setState(() => _voice = false);
        _reveal.stop();
        _reveal.value = 0;
        _closing = false;
        _cardAway = false;
        _shelfNavigator.currentState?.popUntil((route) => route.isFirst);
        FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Заметки, чьё напоминание по месту только что сработало: раздел «Рядом» первым.
  List<String> _nearby = const [];

  /// При каждом открытии: сработать могло, пока полка была закрыта.
  void _loadNearby() {
    ref.read(edgeChannelProvider).nearby().then((ids) {
      if (mounted && !listEquals(ids, _nearby)) setState(() => _nearby = ids);
    }).ignore();
  }

  /// Строка полки: жесты корешков фокусируют её или начинают запись.
  var _line = GlobalKey<LineDockState>();

  /// Идёт запись с удержания корешков: на экране плашка записи, а не полка.
  bool _voice = false;

  /// Плашка переезжает между раскладками (окно во весь экран и окно-круг), не теряя записи.
  final _voiceKey = GlobalKey<EdgeVoiceState>();

  /// Плашка ушла (сохранили или отменили): корешки возвращаются, окно убирается.
  void _voiceDone() {
    if (!_voice) return;
    setState(() => _voice = false);
    final channel = ref.read(edgeChannelProvider);
    channel.closing().ignore();
    channel.close().ignore();
  }

  /// Права на микрофон нет: запись — в окне виджета, там его спросят.
  void _voiceElsewhere() {
    setState(() => _voice = false);
    ref.read(edgeChannelProvider).handOff(LaunchAction.voice, '').ignore();
  }

  /// Жест — со строкой первой страницы полки: открытая заметка закрывается, строка — после кадра.
  void _withLine(void Function(LineDockState line) act) {
    _shelfNavigator.currentState?.popUntil((route) => route.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final line = _line.currentState;
      if (mounted && line != null) act(line);
    });
  }

  void _type(LineDockState line) {
    line.focusLine();
    // окно получает фокус позже первого кадра, первый запрос клавиатуры Android пропускает
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted && !_closing) SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    }).ignore();
  }

  /// Двойное касание: последняя открытая заметка — прямо в полке.
  Future<void> _openLast() async {
    final id = await ref.read(itemsRepositoryProvider).lastOpenedId();
    if (!mounted || id == null) return;
    final navigator = _shelfNavigator.currentState;
    navigator?.popUntil((route) => route.isFirst);
    navigator?.push(itemRoute(id)).ignore();
  }

  /// Касание корешков: полка выезжает за `long`, строки проявляются одна за другой.
  void _open() {
    _loadNearby();
    if (_reveal.value == 0) {
      _riseRowsIn();
      ref.read(edgeChannelProvider).opened().ignore();
    }
    _closing = false;
    if (_still) {
      _reveal.value = 1;
      return;
    }
    _reveal.animateTo(1, duration: Motion.long, curve: Motion.emphasizedDecelerate).ignore();
  }

  void _riseRowsIn() {
    if (_still) {
      _rise.value = 1;
      return;
    }
    _rise.forward(from: 0).ignore();
  }

  void _swipeStart({required bool opens}) {
    _reveal.stop();
    _closing = false;
    _swipeOpens = opens;
    _swipeFrom = _reveal.value;
    if (opens && _reveal.value == 0) {
      _riseRowsIn();
      _loadNearby();
      ref.read(edgeChannelProvider).opened().ignore();
    }
  }

  /// Палец отпустили: бросок решает сам; иначе открывают дальше трети — доезжает,
  /// убирают дальше трети — уезжает, а не дотянули — полка возвращается, где была.
  void _settle(double speed) {
    final value = _reveal.value;
    final bool open;
    if (speed.abs() > _flingSpeed) {
      open = speed > 0;
    } else {
      open = _swipeOpens ? value > 1 / 3 : value > 2 / 3;
    }
    if (!open) return _close();
    if (_still) {
      _reveal.value = 1;
      return;
    }
    // с места пальца без разгона: decelerate начинает быстро, как будто полку отпустили на ходу
    final duration = Motion.medium * (1 - value);
    _reveal.animateTo(1, duration: duration < Motion.tap ? Motion.tap : duration, curve: Motion.emphasizedDecelerate).ignore();
  }

  /// Полка уезжает за край; окно служба уберёт, когда та скроется. Корешки возвращаются сразу.
  void _close() {
    if (_closing) return;
    _closing = true;
    final channel = ref.read(edgeChannelProvider);
    channel.closing().ignore();
    FocusManager.instance.primaryFocus?.unfocus();
    void gone() {
      if (!_closing || !mounted) return;
      _closing = false;
      // следующее открытие — снова сама полка, а не заметка, на которой ушли
      _shelfNavigator.currentState?.popUntil((route) => route.isFirst);
      channel.close().ignore();
    }

    if (_still || _reveal.value == 0) {
      _reveal.value = 0;
      return gone();
    }
    final duration = Motion.medium * _reveal.value;
    _reveal.animateTo(0, duration: duration < Motion.tap ? Motion.tap : duration, curve: Motion.emphasizedAccelerate).then((_) => gone(), onError: (_) {});
  }

  /// Карточку унесли за край полки: полка отъезжает, чтобы было видно, куда кладёшь;
  /// вернули — полка возвращается.
  bool _cardAway = false;

  void _cardDrag(bool outside) {
    if (outside == _cardAway) return;
    _cardAway = outside;
    if (_still) {
      _reveal.value = outside ? 0 : 1;
      return;
    }
    _reveal.animateTo(outside ? 0 : 1, duration: Motion.medium, curve: outside ? Motion.emphasizedAccelerate : Motion.emphasizedDecelerate).ignore();
  }

  /// Карточку отпустили за полкой: заметка ложится стикером там, где отпустили.
  void _cardDrop(String noteId, Offset topLeft) {
    _cardAway = false;
    final padding = MediaQuery.paddingOf(context);
    ref.read(edgeChannelProvider).pinSticker(noteId, at: topLeft - Offset(padding.left, padding.top)).ignore();
    _close();
  }

  /// Свайп по самой полке: она идёт за пальцем к краю.
  void _shelfDragStart(DragStartDetails details) => _swipeStart(opens: false);

  void _shelfDrag(DragUpdateDetails details, {required bool right}) {
    final inward = right ? -details.delta.dx : details.delta.dx;
    _reveal.value += inward / _travel;
  }

  void _shelfDragEnd(DragEndDetails details, {required bool right}) {
    final dx = details.velocity.pixelsPerSecond.dx;
    _settle((right ? -dx : dx) / _travel);
  }

  /// С кодом на вход или открытым скрытым полка только записывает: заметки обошли бы замок.
  bool get _guarded {
    final lock = ref.read(privacyLockProvider).value ?? ref.read(startLockProvider);
    return (lock?.appLock ?? false) || _hiddenOpen;
  }

  /// Цвета корешков у края: закреплённые заметки цветом их папок; под замком — один корешок.
  void _sendSpines() {
    final pinned = ref.read(pinnedItemsProvider).value ?? const <ItemCard>[];
    final spines = spinesFor(
      [for (final card in pinned) (color: card.folderColor, length: card.title.length + card.body.length)],
      locked: _guarded,
      plain: Tokens.muted,
      accent: Tokens.accent,
    );
    ref.read(edgeChannelProvider).spines(spines).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(privacyLockProvider).value ?? ref.read(startLockProvider);
    final guarded = (lock?.appLock ?? false) || (ref.watch(hiddenRowsProvider).value ?? true);
    final settings = ref.watch(edgeSettingsProvider).value ?? const EdgeSettings();
    final right = settings.side == EdgeSide.right;
    final voice = _voice
        ? EdgeVoice(
            key: _voiceKey,
            // окно корешков система ставит под строкой состояния, а это окно — от верха экрана
            spines: spineBox(MediaQuery.sizeOf(context), settings).shift(Offset(0, MediaQuery.paddingOf(context).top)),
            right: right,
            onDone: _voiceDone,
            onElsewhere: _voiceElsewhere,
          )
        : null;
    // запись свёрнута и окно встало по кругу: в нём только круг, полку не раскладываем
    if (voice != null && MediaQuery.sizeOf(context).shortestSide < 2 * circleSize) {
      return Scaffold(backgroundColor: Colors.transparent, body: voice);
    }
    final width = math.min(_shelfWidth, MediaQuery.sizeOf(context).width - _edgeGap * 2);
    _travel = width + _edgeGap;
    final shelf = Container(
      key: const ValueKey('edge-shelf'),
      width: width,
      margin: EdgeInsets.only(top: 12, bottom: 12, left: right ? 0 : _edgeGap, right: right ? _edgeGap : 0),
      decoration: BoxDecoration(color: Tokens.background, borderRadius: BorderRadius.circular(Radii.card)),
      clipBehavior: Clip.antiAlias,
      // свой навигатор: заметка и настройка корешков открываются внутри скруглённой полки,
      // системное «назад» сперва листает его
      child: _ShelfScope(
        right: right,
        guarded: guarded,
        nearby: _nearby,
        line: _line,
        rise: _rise,
        onClose: _close,
        onDragStart: _shelfDragStart,
        onDrag: (details) => _shelfDrag(details, right: right),
        onDragEnd: (details) => _shelfDragEnd(details, right: right),
        onCardDrag: _cardDrag,
        onCardDrop: _cardDrop,
        child: NavigatorPopHandler(
          onPopWithResult: (_) => _shelfNavigator.currentState?.maybePop(),
          child: Navigator(
            key: _shelfNavigator,
            // страница строится один раз; край и замок она берёт из _ShelfScope
            onGenerateRoute: (settings) => PageRouteBuilder(settings: settings, pageBuilder: (context, animation, secondary) => const _ShelfHome()),
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
        animation: _reveal,
        child: shelf,
        builder: (context, shelf) {
          final shown = _reveal.value;
          return Stack(
            children: [
              // затемнение густеет вместе с полкой; касание мимо полки её убирает
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey('edge-scrim'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _close,
                  child: ColoredBox(color: Colors.black.withValues(alpha: _scrimAlpha * shown)),
                ),
              ),
              // окно во весь экран, затемнение и под строкой состояния; полка — между полосами
              SafeArea(
                child: Align(
                  alignment: right ? Alignment.centerRight : Alignment.centerLeft,
                  child: Transform.translate(offset: Offset((right ? 1 : -1) * (1 - shown) * _travel, 0), child: shelf),
                ),
              ),
              if (voice != null) Positioned.fill(child: voice),
            ],
          );
        },
      ),
    );
  }
}

/// Что первой странице полки нужно от хозяина: край, замок, проявление строк и жесты.
class _ShelfScope extends InheritedWidget {
  const _ShelfScope({
    required this.right,
    required this.guarded,
    required this.nearby,
    required this.line,
    required this.rise,
    required this.onClose,
    required this.onDragStart,
    required this.onDrag,
    required this.onDragEnd,
    required this.onCardDrag,
    required this.onCardDrop,
    required super.child,
  });

  final bool right;
  final bool guarded;
  final List<String> nearby;
  final GlobalKey<LineDockState> line;
  final Animation<double> rise;
  final VoidCallback onClose;
  final GestureDragStartCallback onDragStart;
  final GestureDragUpdateCallback onDrag;
  final GestureDragEndCallback onDragEnd;

  /// Карточку тянут: за краем полки она или нет.
  final ValueChanged<bool> onCardDrag;

  /// Карточку отпустили за полкой: id заметки и левый верхний угол карточки на экране.
  final void Function(String noteId, Offset topLeft) onCardDrop;

  static _ShelfScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_ShelfScope>()!;

  @override
  bool updateShouldNotify(_ShelfScope old) => right != old.right || guarded != old.guarded || !listEquals(nearby, old.nearby);
}

/// Первая страница полки: шапка, папки, заметки и строка. Свайп к краю по ней убирает полку.
class _ShelfHome extends StatelessWidget {
  const _ShelfHome();

  @override
  Widget build(BuildContext context) {
    final scope = _ShelfScope.of(context);
    void open(String id) => Navigator.of(context).push(itemRoute(id));
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // строку не оборачиваем: по её полю палец ходит вбок, двигая курсор
          GestureDetector(
            onHorizontalDragStart: scope.onDragStart,
            onHorizontalDragUpdate: scope.onDrag,
            onHorizontalDragEnd: scope.onDragEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Rise(animation: scope.rise, row: 0, child: _Header(right: scope.right, onClose: scope.onClose)),
                Expanded(
                  child: scope.guarded ? _LockedShelf(rise: scope.rise) : _Shelf(onOpen: open, rise: scope.rise, nearby: scope.nearby),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: LineDock(
              key: scope.line,
              onOpenItem: open,
              writeOnly: scope.guarded,
              // полку смахивают сразу после записи: ответа модели тут некому дождаться
              canAsk: false,
              alwaysConfirm: true,
              elsewhere: LineElsewhere(
                handOff: (action, text) => ProviderScope.containerOf(context).read(edgeChannelProvider).handOff(action, text).ignore(),
                micGranted: () => ProviderScope.containerOf(context).read(edgeChannelProvider).micGranted(),
                recording: (on) => ProviderScope.containerOf(context)
                    .read(edgeChannelProvider)
                    .recording(on, channel: L.of(context).edgeVoiceChannel, text: L.of(context).edgeVoiceNow)
                    .then((_) {}),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Строка полки поднимается при открытии: каждая на 25 мс позже предыдущей. Без проявления:
/// полупрозрачная строка рисуется отдельным слоем — восемь карточек разом давали кадры
/// по 40–50 мс, а шапка, папки и подписи — ещё 30–50 при открытии против 4–12 при закрытии
/// (эмулятор с видеокартой, 14.11.2026; на телефоне хозяин видел дрожь).
class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.row, required this.child});

  final Animation<double> animation;
  final int row;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final total = _riseTotal.inMicroseconds;
    final start = (_riseStep * math.min(row, _riseRows)).inMicroseconds / total;
    final end = start + Motion.long.inMicroseconds / total;
    final shown = CurvedAnimation(parent: animation, curve: Interval(start, math.min(end, 1), curve: Motion.emphasizedDecelerate));
    return AnimatedBuilder(
      animation: shown,
      child: child,
      builder: (context, child) => Transform.translate(offset: Offset(0, 16 * (1 - shown.value)), child: child),
    );
  }
}

/// «Stowa», настройка корешков, открыть приложение, свернуть.
class _Header extends ConsumerWidget {
  const _Header({required this.right, required this.onClose});

  final bool right;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final channel = ref.read(edgeChannelProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      child: Row(
        children: [
          Expanded(child: Text(l.appName, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontFamily: 'Unbounded', fontSize: 18, fontWeight: FontWeight.w600))),
          _RoundButton(icon: 'settings', tooltip: l.edgeSpinesSetup, onTap: () => Navigator.of(context).push(edgeRoute())),
          const SizedBox(width: 6),
          _RoundButton(icon: 'north_east', tooltip: l.edgeOpenApp, onTap: () => channel.openApp(null)),
          const SizedBox(width: 6),
          _RoundButton(icon: right ? 'last_page' : 'first_page', tooltip: l.fullCollapse, onTap: onClose),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  final String icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.9,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: Tokens.containerHigh, shape: BoxShape.circle),
          child: Icon(symbolIcon(icon), size: 20, color: Tokens.onSurface),
        ),
      ),
    );
  }
}

/// Карточки раздела «Рядом» по id, через перевод строки: ключ семейства должен сравниваться по значению.
final _nearbyCards = StreamProvider.autoDispose.family<List<ItemCard>, String>(
  (ref, ids) => ref.watch(itemsRepositoryProvider).watchCards(ids.split('\n')),
);

/// Полка под замком: заметок нет, но сказано почему и что делать. Раньше здесь было пусто, и
/// тестировщик решил, что полка сломалась (27.12.2026: «заметки не видно, но их можно писать»).
class _LockedShelf extends ConsumerWidget {
  const _LockedShelf({required this.rise});

  final Animation<double> rise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final code = (ref.watch(privacyLockProvider).value ?? ref.read(startLockProvider))?.appLock ?? false;
    // база ещё не ответила, открыто ли скрытое: причину не выдумываем
    if (!code && ref.watch(hiddenRowsProvider).value != true) return const SizedBox.shrink();
    return Align(
      alignment: const Alignment(0, -0.35),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 170),
        child: _Rise(
          animation: rise,
          row: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: Tokens.containerHigh, shape: BoxShape.circle),
                child: Icon(symbolIcon(code ? 'lock' : 'visibility_off'), size: 32, color: Tokens.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(code ? l.edgeLockedTitle : l.edgeHiddenTitle, textAlign: TextAlign.center, style: text.titleMedium),
              const SizedBox(height: 6),
              Text(code ? l.edgeLockedHint : l.edgeHiddenHint, textAlign: TextAlign.center, style: text.bodyMedium!.copyWith(color: Tokens.muted, height: 1.4)),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('edge-locked-open'),
                onPressed: () => ref.read(edgeChannelProvider).openApp(null).ignore(),
                child: Text(l.edgeOpenApp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Рядом», папки, «Закреплено», «Недавние» — те же карточки, что на главной.
class _Shelf extends ConsumerWidget {
  const _Shelf({required this.onOpen, required this.rise, required this.nearby});

  final ValueChanged<String> onOpen;
  final Animation<double> rise;
  final List<String> nearby;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final folders = ref.watch(foldersProvider).value ?? const [];
    // «Рядом» — первым и в порядке срабатывания; ниже эти заметки не повторяются
    final nearbyFound = nearby.isEmpty ? const <ItemCard>[] : (ref.watch(_nearbyCards(nearby.join('\n'))).value ?? const <ItemCard>[]);
    final near = [for (final id in nearby) ...nearbyFound.where((card) => card.id == id)];
    final shown = {for (final card in near) card.id};
    final pinned = [...?ref.watch(pinnedItemsProvider).value?.where((card) => !shown.contains(card.id))];
    final recent = (ref.watch(recentItemsProvider).value ?? const <ItemCard>[]).where((card) => !shown.contains(card.id)).take(_recentOnShelf).toList();
    final filesRoot = ref.watch(filesRootProvider);
    final now = ref.read(clockProvider)();
    final items = ref.read(itemsRepositoryProvider);

    // долгое нажатие у карточки свободно: его ловит перетаскивание (_DragOut)
    Widget note(ItemCard item, {Key? key}) => NoteCard(
      key: key,
      item: item,
      dated: true,
      filesRoot: filesRoot,
      now: now,
      onOpen: () => onOpen(item.id),
      onMove: () => moveItem(context, ref, item),
      onToggle: (line) {
        final body = toggleCheckLine(item.body, line);
        if (body != item.body) items.setBody(item.id, body, ref.read(clockProvider)()).ignore();
      },
      trailing: _StickButton(item: item),
    );

    Widget card(ItemCard item) => _DragOut(
      item: item,
      feedback: note(item),
      child: Padding(padding: const EdgeInsets.only(bottom: 10), child: note(item, key: ValueKey('edge-card-${item.id}'))),
    );

    // строки по порядку сверху: каждая проявляется на шаг позже предыдущей (шапка — нулевая)
    final rows = <Widget>[
      if (near.isNotEmpty) ...[_SectionLabel(icon: 'near_me', filled: true, text: l.edgeNearby), for (final item in near) card(item)],
      if (pinned.isNotEmpty) ...[_SectionLabel(icon: 'keep', filled: true, text: l.homePinned), for (final item in pinned) card(item)],
      if (recent.isNotEmpty) ...[_SectionLabel(icon: 'schedule', text: l.edgeRecent), for (final item in recent) card(item)],
    ];
    final first = folders.isNotEmpty ? 2 : 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, _dockSpace),
      children: [
        if (folders.isNotEmpty)
          _Rise(
            animation: rise,
            row: 1,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: FolderShelf(
                folders: [for (final folder in folders) if (folder.parentId == null) folder],
                onOpen: (folder) => Navigator.of(context).push(folderRoute(folder.id)),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final (index, row) in rows.indexed) _Rise(animation: rise, row: first + index, child: row)],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.text, this.filled = false});

  final String icon;
  final String text;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge!.copyWith(color: Tokens.muted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          Icon(symbolIcon(icon, filled: filled), size: 16, color: Tokens.muted),
          const SizedBox(width: 6),
          Text(text, style: style),
        ],
      ),
    );
  }
}

/// Карточка, которую можно вытащить из полки стикером: удержание поднимает её под палец,
/// место в списке схлопывается. Унёс за край полки — полка отъезжает, отпустил там —
/// стикер на этом месте. Отпустил на месте — меню действий, как долгое нажатие в приложении.
class _DragOut extends ConsumerStatefulWidget {
  const _DragOut({required this.item, required this.feedback, required this.child});

  final ItemCard item;
  final Widget feedback;
  final Widget child;

  @override
  ConsumerState<_DragOut> createState() => _DragOutState();
}

class _DragOutState extends ConsumerState<_DragOut> {
  /// Полка в начале перетаскивания: «за краем» считается от неё, а не от отъезжающей.
  Rect _shelf = Rect.zero;
  Offset _start = Offset.zero;
  bool _moved = false;
  bool _outside = false;

  @override
  Widget build(BuildContext context) {
    final scope = _ShelfScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedSize(
        duration: Motion.medium,
        curve: Motion.emphasized,
        alignment: Alignment.topCenter,
        child: _draggable(scope, constraints.maxWidth),
      ),
    );
  }

  Widget _draggable(_ShelfScope scope, double width) => LongPressDraggable<String>(
        data: widget.item.id,
        // поверх всего окна, а не внутри скруглённой полки: карточку видно и за её краем
        rootOverlay: true,
        feedback: Material(type: MaterialType.transparency, child: SizedBox(width: width, child: IgnorePointer(child: widget.feedback))),
        childWhenDragging: const SizedBox(width: double.infinity),
        onDragStarted: () {
          // рамка полки — её навигатор: внутри него вся полка
          final box = Navigator.of(context).context.findRenderObject()! as RenderBox;
          _shelf = box.localToGlobal(Offset.zero) & box.size;
          _moved = false;
          _outside = false;
          _start = Offset.infinite;
        },
        onDragUpdate: (details) {
          if (_start == Offset.infinite) _start = details.globalPosition;
          if ((details.globalPosition - _start).distance > 16) _moved = true;
          final outside = details.globalPosition.dx < _shelf.left || details.globalPosition.dx > _shelf.right;
          if (outside != _outside) {
            _outside = outside;
            scope.onCardDrag(outside);
          }
        },
        onDragEnd: (details) {
          if (_outside) return scope.onCardDrop(widget.item.id, details.offset);
          // не унесли за полку: полка на месте, а удержание без сдвига — меню действий
          scope.onCardDrag(false);
          if (!_moved) showItemActions(context, ref, widget.item);
        },
        child: widget.child,
      );
}

/// Кнопка в углу карточки: повесить заметку стикером поверх приложений.
class _StickButton extends ConsumerWidget {
  const _StickButton({required this.item});

  final ItemCard item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = item.folderColor;
    return Tooltip(
      message: L.of(context).edgeStick,
      child: Pressable(
        onTap: () {
          ref.read(edgeChannelProvider).pinSticker(item.id).ignore();
          // полка уходит: стикер встаёт поверх самого приложения
          _ShelfScope.of(context).onClose();
        },
        pressedScale: 0.9,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: (color ?? Tokens.muted).withValues(alpha: 0.18), shape: BoxShape.circle),
          child: Icon(symbolIcon('picture_in_picture_alt'), size: 18, color: color ?? Tokens.onSurfaceVariant),
        ),
      ),
    );
  }
}
