import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/above_system_bar.dart';
import '../../l10n/app_localizations.dart';

/// Круглая стрелка над лентой: одно касание возвращает к новым заметкам. В чате новое внизу —
/// стрелка всегда вниз, в ленте и стикерах новое наверху — всегда вверх. Куда ведут палец, она
/// не слушает (хозяин 27.12.2026: «это же чат, тут последние сообщения внизу»). У новых её нет.
class FeedJump extends StatefulWidget {
  const FeedJump({super.key, required this.newestBelow, required this.bottom, required this.onNewest, required this.child});

  /// Чат: новое внизу, у строки ввода. В других видах новое наверху.
  final bool newestBelow;

  /// Сколько снизу занимает строка ввода над системной полосой: стрелка стоит над ней.
  final double bottom;

  /// Лента доехала до новых.
  final VoidCallback onNewest;

  /// Прокрутка ленты.
  final Widget child;

  @override
  State<FeedJump> createState() => _FeedJumpState();
}

class _FeedJumpState extends State<FeedJump> {
  /// Дальше стольких экранов лента не проезжает всё, а начинает рядом с концом пути.
  static const _far = 3;

  /// Ширина ободка вокруг кнопки.
  static const _rim = 4.0;

  ScrollPosition? _position;
  var _visible = false;
  var _jumping = false;

  bool _onScroll(ScrollNotification note) {
    if (note.depth != 0 || note.metrics.axis != Axis.vertical || _jumping) return false;
    if (note is! ScrollUpdateNotification) return false;
    final position = Scrollable.maybeOf(note.context!)?.position;
    if (position == null) return false;
    _position = position;
    // до новых меньше экрана — палец доедет сам
    final visible = position.pixels - position.minScrollExtent >= position.viewportDimension * 0.8;
    if (visible != _visible) setState(() => _visible = visible);
    return false;
  }

  Future<void> _go() async {
    final position = _position;
    if (position == null || !_visible || !position.hasContentDimensions) return;
    HapticFeedback.selectionClick();
    final target = position.minScrollExtent;
    setState(() {
      _visible = false;
      _jumping = true;
    });
    // долгий путь за полсекунды превращается в мельтешение: к последним экранам — сразу
    final near = position.viewportDimension * _far;
    if (position.pixels - target > near) position.jumpTo(target + near);
    await position.animateTo(target, duration: Motion.long, curve: Motion.emphasized);
    if (!mounted) return;
    _jumping = false;
    // палец перехватил ленту по дороге — до новых не доехали
    if ((position.pixels - target).abs() > 1) return;
    widget.onNewest();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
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
                        message: L.of(context).feedToNewest,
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
                                child: RotatedBox(
                                  quarterTurns: widget.newestBelow ? 0 : 2,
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
