import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../home/day_carousel.dart';
import '../home/feed_days.dart';
import 'workspace_model.dart';
import 'workspace_shell.dart' show WorkspaceScope;

/// Лента «Главной» рабочего пространства и вкладка «Календарь» рядом с ней: связь одна на
/// всё пространство. Лента подключается, пока она на экране; календарь двигает её и
/// следит за ней через [link].
class DeskDays {
  DeskDays(Ref ref) {
    link = FeedDays(
      source: () => _feed,
      // заголовок дня встаёт чуть ниже верха вкладки
      line: 18,
      more: () => ref.read(feedLimitProvider.notifier).more(),
      reset: () => ref.read(feedLimitProvider.notifier).reset(),
    );
  }

  FeedDaySource? _feed;

  late final FeedDays link;

  /// Лента на экране: календарь может её двигать.
  bool get attached => _feed != null;

  void attach(FeedDaySource feed) => _feed = feed;

  void detach(FeedDaySource feed) {
    if (identical(_feed, feed)) _feed = null;
  }
}

final deskDaysProvider = Provider<DeskDays>((ref) {
  final days = DeskDays(ref);
  ref.onDispose(days.link.dispose);
  return days;
});

/// Вкладка «Календарь» (хозяин 06.12.2026: «отдельным блоком, который тоже можно перемещать
/// как все вкладки, ставить горизонтально и вертикально»). Та же карусель дней, что над
/// лентой телефона: в узком высоком окне — столбиком, в широком низком — полосой. Тянешь или
/// жмёшь день — лента «Главной» в соседнем окне едет к нему; листаешь ленту — раскрывается
/// день, что сейчас в ней сверху.
class DeskCalendar extends ConsumerWidget {
  const DeskCalendar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final desk = ref.watch(deskDaysProvider);
    final link = desk.link;
    final recent = ref.watch(recentItemsProvider).value ?? const [];
    final days = carouselDays(recent);
    link.days = days;
    final filesRoot = ref.watch(filesRootProvider);
    final now = ref.read(clockProvider)();
    if (days.isEmpty) {
      return Center(child: Text(l.wsPanelEmpty, style: text.bodyMedium!.copyWith(color: Tokens.muted)));
    }
    // ленты на экране нет — календарь открывает «Главную», дальше она едет за ним
    void scrub(double back) {
      if (!desk.attached) {
        WorkspaceScope.of(context).open(const WsTab.home());
        return;
      }
      link.scrub(back);
    }

    return ColoredBox(
      color: Tokens.containerLow,
      child: LayoutBuilder(
        builder: (context, box) {
          final column = box.maxHeight >= box.maxWidth;
          final carousel = DayCarousel(
            key: const ValueKey('desk-calendar'),
            axis: column ? Axis.vertical : Axis.horizontal,
            days: days,
            position: link.at,
            now: now,
            filesRoot: filesRoot,
            onScrub: scrub,
            onHold: link.hold,
          );
          // у нижнего окна низ занят общей строкой: столбик кончается над ней, полоса встаёт
          // над ней, если окну хватает высоты
          final under = MediaQuery.paddingOf(context).bottom;
          if (column) return Padding(padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + under), child: carousel);
          final room = box.maxHeight - 24 - dayCarouselHeight;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + under.clamp(0.0, math.max(0.0, room))),
            child: Align(alignment: Alignment.topCenter, child: SizedBox(height: dayCarouselHeight, child: carousel)),
          );
        },
      ),
    );
  }
}
