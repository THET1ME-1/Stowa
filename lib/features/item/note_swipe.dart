import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/unfold/unfold_route.dart';
import '../../core/widgets/backdrop.dart';
import '../../domain/backdrop.dart';
import '../../core/theme/motion.dart';
import '../../data/providers.dart';
import '../../data/repositories/items_repository.dart' show NoteScope;

/// Можно ли сейчас листать: экран заметки закрывает листание на время правки и у холста, базы
/// и рисунка (у них свои жесты во всю ширину). Читается в момент касания, поэтому слушать не
/// нужно — поле, а не уведомитель.
class NoteSwipeGate {
  bool locked = false;
}

/// Открытая заметка внутри листания: через него экран заметки говорит, можно ли листать.
class NoteSwipeScope extends InheritedWidget {
  const NoteSwipeScope({super.key, required this.gate, required super.child});

  final NoteSwipeGate gate;

  static NoteSwipeGate? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<NoteSwipeScope>()?.gate;

  @override
  bool updateShouldNotify(NoteSwipeScope oldWidget) => gate != oldWidget.gate;
}

/// Какой край экрана не наш: системная навигация жестами («назад» с боков, домой снизу) и
/// полоса «назад» у левого края на iPhone. Свайп, начатый там, листанию не достаётся.
@visibleForTesting
EdgeInsets swipeDeadZones(MediaQueryData media) {
  final system = media.systemGestureInsets;
  // у трёх кнопок навигации полос нет, но у самого края палец почти всегда — «назад» или
  // случайное касание корпуса
  const edge = 24.0;
  return EdgeInsets.only(
    left: math.max(system.left, edge),
    right: math.max(system.right, edge),
    bottom: math.max(system.bottom, media.padding.bottom),
  );
}

/// Листание заметок свайпом, как страниц: палец ведёт открытую заметку вбок, отпустил дальше
/// четверти экрана или смахнул — открывается соседняя по времени ([ItemsRepository.neighbor]).
/// По умолчанию палец справа налево — прошлая заметка, слева направо — следующая; настройка
/// «Листание заметок» меняет стороны. Соседей нет — заметка тянется туго и возвращается.
///
/// Не мешает другим жестам: внутренние полосы вбок (код, таблица, фото) забирают свайп первыми,
/// у края экрана свайп остаётся системе ([swipeDeadZones]), в правке листание выключено
/// ([NoteSwipeGate]), мышь и тачпад его не включают.
class NoteSwiper extends ConsumerStatefulWidget {
  const NoteSwiper({super.key, required this.id, required this.builder, this.scope = const NoteScope.all(), this.onSwitched});

  /// Заметка, с которой начали.
  final String id;

  /// Экран заметки: [first] — та, с которой открыли (ей достаётся «сразу в правке»).
  final Widget Function(String id, bool first) builder;

  final NoteScope scope;

  /// Перелистнули на другую заметку.
  final ValueChanged<String>? onSwitched;

  @override
  ConsumerState<NoteSwiper> createState() => _NoteSwiperState();
}

class _NoteSwiperState extends ConsumerState<NoteSwiper> with SingleTickerProviderStateMixin {
  late String _id = widget.id;
  final _gate = NoteSwipeGate();
  late final AnimationController _run = AnimationController(vsync: this);

  // сдвиг заметки вбок в точках и её непрозрачность
  double _shift = 0;
  double _fade = 1;
  // сколько прошёл палец (сдвиг без тугого края)
  double _drag = 0;
  var _busy = false;
  EdgeInsets _dead = EdgeInsets.zero;
  Size _screen = Size.zero;

  // соседи открытой заметки: известны заранее, чтобы край без соседа тянулся туго сразу
  String? _older;
  String? _newer;
  var _neighborsKnown = false;
  int _asked = 0;

  Widget? _page;
  String? _pageId;

  @override
  void initState() {
    super.initState();
    _askNeighbors();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  bool get _reversed => ref.read(noteSwipeReversedProvider).value ?? false;

  Future<void> _askNeighbors() async {
    final ask = ++_asked;
    final id = _id;
    final items = ref.read(itemsRepositoryProvider);
    try {
      final older = await items.neighbor(id, widget.scope, older: true);
      final newer = await items.neighbor(id, widget.scope, older: false);
      if (!mounted || ask != _asked) return;
      _older = older;
      _newer = newer;
      _neighborsKnown = true;
    } on Object {
      // база закрылась вместе с экраном: листать некуда
    }
  }

  // палец ушёл влево ([leftward]) — к какой заметке
  bool _wantsOlder(bool leftward) => leftward != _reversed;

  String? _target(bool leftward) => _wantsOlder(leftward) ? _older : _newer;

  bool _allowed(PointerDownEvent event) {
    if (_gate.locked || _busy) return false;
    final at = event.position;
    if (at.dx < _dead.left || at.dx > _screen.width - _dead.right) return false;
    if (at.dy > _screen.height - _dead.bottom) return false;
    return true;
  }

  void _start(DragStartDetails details) {
    _run.stop();
    _drag = _shift;
    // заметки могли прибавиться, пока эта была открыта
    _askNeighbors();
  }

  void _update(DragUpdateDetails details) {
    _drag += details.delta.dx;
    final leftward = _drag < 0;
    final open = !_neighborsKnown || _target(leftward) != null;
    setState(() => _shift = open ? _drag : _resisted(_drag));
  }

  // без соседа заметка идёт за пальцем всё туже: на краю видно, что дальше ничего нет
  double _resisted(double drag) {
    final width = math.max(_screen.width, 1.0);
    final pulled = drag.abs() / width;
    return drag.sign * width * 0.18 * (1 - 1 / (pulled * 2.2 + 1));
  }

  Future<void> _end(DragEndDetails details) async {
    final width = _screen.width;
    final velocity = details.primaryVelocity ?? 0;
    final leftward = _drag < 0;
    final flung = velocity.abs() > 650 && (velocity < 0) == leftward;
    final far = _drag.abs() > width * 0.25;
    if (_drag == 0 || !(far || flung)) return _back();
    if (!_neighborsKnown) await _askNeighbors();
    if (!mounted) return;
    final target = _target(leftward);
    if (target == null) return _back();
    await _turn(target, leftward);
  }

  Future<void> _back() async {
    await _animate(0, 1, Motion.medium, Motion.emphasized);
  }

  /// Заметка уходит туда, куда вёл палец, соседняя въезжает с другой стороны.
  Future<void> _turn(String target, bool leftward) async {
    _busy = true;
    final width = _screen.width;
    final side = leftward ? -1.0 : 1.0;
    HapticFeedback.selectionClick();
    await _animate(side * width, 0, Motion.short, Motion.emphasizedAccelerate);
    if (!mounted) return;
    // «назад» теперь не сложит экран в карточку той заметки, с которой начали
    UnfoldPageTransitionsBuilder.forgetSource(ModalRoute.of(context));
    _gate.locked = false;
    setState(() {
      _id = target;
      _neighborsKnown = false;
      _shift = -side * width * 0.22;
      _fade = 0;
    });
    widget.onSwitched?.call(target);
    _askNeighbors();
    await _animate(0, 1, Motion.medium, Motion.emphasizedDecelerate);
    _busy = false;
  }

  Future<void> _animate(double shift, double fade, Duration duration, Curve curve) async {
    final fromShift = _shift;
    final fromFade = _fade;
    _run
      ..stop()
      ..duration = duration;
    void tick() {
      final t = curve.transform(_run.value);
      setState(() {
        _shift = lerpDouble(fromShift, shift, t)!;
        _fade = lerpDouble(fromFade, fade, t)!.clamp(0.0, 1.0);
      });
    }

    _run.addListener(tick);
    try {
      await _run.forward(from: 0).orCancel;
    } on TickerCanceled {
      // новый палец остановил ход: дальше ведёт он
    } finally {
      _run.removeListener(tick);
    }
  }

  @override
  Widget build(BuildContext context) {
    // слушаем, иначе Riverpod ставит поток настройки на паузу и жест читал бы старое значение
    ref.watch(noteSwipeReversedProvider);
    final media = MediaQuery.of(context);
    _dead = swipeDeadZones(media);
    _screen = media.size;
    // экран заметки строится заново только при смене заметки, а не на каждый кадр хода
    if (_pageId != _id) {
      _pageId = _id;
      _page = KeyedSubtree(key: ValueKey(_id), child: widget.builder(_id, _id == widget.id && _page == null));
    }
    // обёртки стоят всегда: если добавлять их только на время хода, дерево меняет форму,
    // экран заметки строится с нуля и на кадр мигает пустым. Под заметкой — фон приложения
    // (своё фото, если выбрано), иначе за уехавшей и погасшей заметкой видно чёрное окно.
    // Фото стоит на месте, а заметки едут над ним
    final page = BackdropLayer(
      area: BackdropArea.notes,
      child: Transform.translate(
        offset: Offset(_shift, 0),
        child: Opacity(opacity: _fade, child: _page),
      ),
    );
    return NoteSwipeScope(
      gate: _gate,
      child: RawGestureDetector(
        gestures: {
          _SwipeRecognizer: GestureRecognizerFactoryWithHandlers<_SwipeRecognizer>(
            () => _SwipeRecognizer(allowed: _allowed),
            (recognizer) => recognizer
              ..allowed = _allowed
              ..onStart = _start
              ..onUpdate = _update
              ..onEnd = (details) {
                _end(details).ignore();
              }
              ..onCancel = () {
                _back().ignore();
              },
          ),
        },
        child: page,
      ),
    );
  }
}

/// Свайп вбок только пальцем и пером и только не от края и не в правке.
class _SwipeRecognizer extends HorizontalDragGestureRecognizer {
  _SwipeRecognizer({required this.allowed}) : super(supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.invertedStylus});

  bool Function(PointerDownEvent event) allowed;

  @override
  bool isPointerAllowed(PointerEvent event) => (event is! PointerDownEvent || allowed(event)) && super.isPointerAllowed(event);
}
