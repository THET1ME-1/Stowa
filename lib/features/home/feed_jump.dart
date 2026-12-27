import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/above_system_bar.dart';
import '../../l10n/app_localizations.dart';

/// Круглая стрелка над лентой. Листают вверх — она смотрит вниз, листают вниз — вверх:
/// одно касание возвращает туда, откуда ушли. У самого края стрелки нет, вести некуда.
class FeedJump extends StatefulWidget {
  const FeedJump({super.key, required this.newestBelow, required this.bottom, required this.onNewest, required this.onOldest, required this.child});

  /// Чат: новое внизу, у строки ввода. В других видах новое наверху.
  final bool newestBelow;

  /// Сколько снизу занимает строка ввода над системной полосой: стрелка стоит над ней.
  final double bottom;

  /// Лента доехала до свежего края; до старого — тут она подгружает ещё.
  final VoidCallback onNewest;
  final VoidCallback onOldest;

  /// Прокрутка ленты.
  final Widget child;

  @override
  State<FeedJump> createState() => _FeedJumpState();
}

class _FeedJumpState extends State<FeedJump> {
  /// Столько пройти в другую сторону, чтобы стрелка повернулась: дрожание пальца не в счёт.
  static const _turn = 40.0;

  /// Дальше стольких экранов лента не проезжает всё, а начинает рядом с концом пути.
  static const _far = 3;

  /// Ширина ободка вокруг кнопки.
  static const _rim = 4.0;

  ScrollPosition? _position;
  var _travel = 0.0;

  /// Куда смотрит стрелка: true — вниз. null — её нет.
  bool? _down;
  // какой была, пока гаснет: иначе на прощание стрелка перевернулась бы
  var _shownDown = true;
  var _jumping = false;

  bool _onScroll(ScrollNotification note) {
    if (note.depth != 0 || note.metrics.axis != Axis.vertical || _jumping) return false;
    if (note is! ScrollUpdateNotification) return false;
    final position = Scrollable.maybeOf(note.context!)?.position;
    if (position == null) return false;
    _position = position;
    // ход по экрану: у перевёрнутой прокрутки чата прибавка — это вверх
    final delta = (note.scrollDelta ?? 0) * (position.axisDirection == AxisDirection.up ? -1 : 1);
    _travel = delta.sign == _travel.sign ? _travel + delta : delta;
    var down = _down;
    if (_travel <= -_turn) down = true;
    if (_travel >= _turn) down = false;
    // до края меньше экрана — палец доедет сам
    if (down != null && _rest(position, down) < position.viewportDimension * 0.8) down = null;
    if (down != _down) setState(() => _down = down);
    return false;
  }

  // сколько осталось до нижнего или верхнего края экрана
  double _rest(ScrollPosition position, bool down) => down == widget.newestBelow ? _toNewest(position) : _toOldest(position);

  double _toNewest(ScrollPosition position) => position.pixels - position.minScrollExtent;

  double _toOldest(ScrollPosition position) => position.maxScrollExtent - position.pixels;

  Future<void> _go() async {
    final position = _position;
    final down = _down;
    if (position == null || down == null || !position.hasContentDimensions) return;
    HapticFeedback.selectionClick();
    final newest = down == widget.newestBelow;
    final target = newest ? position.minScrollExtent : position.maxScrollExtent;
    setState(() {
      _down = null;
      _jumping = true;
      _travel = 0;
    });
    // долгий путь за полсекунды превращается в мельтешение: к последним экранам — сразу
    final near = position.viewportDimension * _far;
    if ((target - position.pixels).abs() > near) position.jumpTo(target + (newest ? near : -near));
    await position.animateTo(target, duration: Motion.long, curve: Motion.emphasized);
    if (!mounted) return;
    _jumping = false;
    // палец перехватил ленту по дороге — край не достигнут, подгружать нечего
    if ((position.pixels - target).abs() > 1) return;
    newest ? widget.onNewest() : widget.onOldest();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final down = _down;
    if (down != null) _shownDown = down;
    final visible = down != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child),
        Align(
          alignment: Alignment.bottomRight,
          child: AboveSystemBar(
            lift: widget.bottom,
            child: Padding(
              padding: const EdgeInsets.only(right: Space.screen - _rim),
              child: IgnorePointer(
                ignoring: !visible,
                child: ExcludeSemantics(
                  excluding: !visible,
                  child: AnimatedOpacity(
                    opacity: visible ? 1 : 0,
                    duration: Motion.short,
                    curve: Motion.emphasized,
                    child: AnimatedScale(
                      scale: visible ? 1 : 0.8,
                      duration: Motion.medium,
                      curve: Motion.emphasized,
                      child: Tooltip(
                        message: _shownDown == widget.newestBelow ? l.feedToNewest : l.feedToOldest,
                        // ободок цветом фона вырезает кнопку из карточки под ней
                        child: Container(
                          padding: const EdgeInsets.all(_rim),
                          decoration: BoxDecoration(color: Tokens.background, shape: BoxShape.circle),
                          child: Material(
                            key: const ValueKey('feed-jump'),
                            color: Tokens.containerHighest,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: visible ? () => _go().ignore() : null,
                              child: SizedBox.square(
                                dimension: 48,
                                child: AnimatedRotation(
                                  turns: _shownDown ? 0 : 0.5,
                                  duration: Motion.medium,
                                  curve: Motion.emphasized,
                                  child: Icon(symbolIcon('arrow_downward'), size: 24, color: Tokens.onSurface),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
