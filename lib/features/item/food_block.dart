import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/chart_words.dart' show chartNumber;
import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/number_pad.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../domain/food.dart';
import '../../l10n/app_localizations.dart';
import '../../services/ask_service.dart';
import '../composer/ask_fail_text.dart';
import '../settings/settings_screen.dart' show aiRoute;

String _kcal(L l, double value) => '${chartNumber(l, value.roundToDouble())} ${l.unitKcal}';

/// Плашка с причиной отказа ИИ; чинится в настройках — с кнопкой туда. Экран к ответу модели
/// бывает уже закрыт, поэтому плашке нужны они сами, а не его контекст.
void showAskFail(ScaffoldMessengerState messenger, NavigatorState navigator, L l, AskFailure reason, {String? detail}) {
  Haptics.error().ignore();
  if (!askFailInSettings(reason)) return showNote(messenger, askFailText(l, reason, detail: detail));
  showUndo(messenger, message: askFailText(l, reason, detail: detail), label: l.settingsTitle, restores: false, onUndo: () => navigator.push(aiRoute()).ignore());
}

/// «Калории на фото» под снимком: каждый продукт с калориями за упаковку или порцию и «Я это
/// съел», которое пишет выбранное в дневник. Само по себе фото съеденным не считается: на нём
/// бывает и холодильник (22.12.2026).
class FoodBlock extends ConsumerStatefulWidget {
  const FoodBlock({super.key, required this.itemId, this.counting = false});

  final String itemId;

  /// Модель считает прямо сейчас: блок уже на месте, с крутилкой.
  final bool counting;

  @override
  ConsumerState<FoodBlock> createState() => _FoodBlockState();
}

class _FoodBlockState extends ConsumerState<FoodBlock> {
  bool _saving = false;
  bool _open = false;

  /// Полный холодильник — до двадцати продуктов: блок занял бы полтора экрана. Свёрнутым видно
  /// столько, остальное под «Ещё N»; одну строку прятать незачем.
  static const _shown = 5;

  Future<void> _eat(List<Food> food) async {
    final eaten = await showOptionsSheetWith<List<({Food food, double grams})>>(context, (sheet) => _EatenSheet(food: food));
    if (eaten == null || !mounted) return;
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final service = ref.read(askServiceProvider);
    setState(() => _saving = true);
    Haptics.send().ignore();
    final result = await service.run(AskRequest(text: eatenRequest(eaten), sourceReason: l.askSourceReason, lang: l.localeName.split('_').first));
    // из заметки за это время могли уйти: записалось или нет, человек всё равно узнаёт
    if (mounted) setState(() => _saving = false);
    if (!messenger.mounted) return;
    switch (result) {
      case final AskDone done:
        final title = done.changes.firstOrNull?.title ?? done.titles.firstOrNull ?? '';
        showUndo(
          messenger,
          message: done.changes.isEmpty ? l.askDoneOne(title) : l.askChangedOne(title),
          label: l.undo,
          onUndo: () => service.undo(done).ignore(),
        );
      case AskFailed(:final reason, :final detail):
        showAskFail(messenger, navigator, l, reason, detail: detail);
      // модель вздумала удалять заметки: этого не просили, не делаем ничего
      case AskConfirm():
        showAskFail(messenger, navigator, l, AskFailure.missed);
      case AskCancelled():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(foodProvider(widget.itemId)).value ?? const <Food>[];
    // то, что едят сейчас, — первым: ради него блок и открывают
    final food = [...found.where((one) => one.served), ...found.where((one) => !one.served)];
    final hidden = food.length > _shown + 1 ? food.length - _shown : 0;
    if (food.isEmpty && !widget.counting) return const SizedBox.shrink();
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    if (widget.counting) {
      return Container(
        key: const ValueKey('food-counting'),
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(Radii.card)),
        child: Row(
          children: [
            SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Tokens.onSurfaceVariant)),
            const SizedBox(width: 12),
            Expanded(child: Text(l.foodCounting, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant))),
          ],
        ),
      );
    }
    return Container(
      key: const ValueKey('food-block'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(Radii.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.foodTitle, style: text.labelMedium!.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: Tokens.muted)),
          AnimatedSize(
            duration: Motion.medium,
            curve: Motion.emphasized,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final one in hidden > 0 && !_open ? food.take(_shown) : food) Padding(padding: const EdgeInsets.only(top: 12), child: _FoodRow(food: one)),
              ],
            ),
          ),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                key: const ValueKey('food-more'),
                onPressed: () => setState(() => _open = !_open),
                icon: Icon(symbolIcon(_open ? 'expand_less' : 'expand_more'), size: 18),
                label: Text(_open ? l.propertiesLess : l.propertiesMore(hidden)),
              ),
            ),
          if (ref.watch(askAvailableProvider)) ...[
            SizedBox(height: hidden > 0 ? 8 : 16),
            FilledButton(
              key: const ValueKey('food-ate'),
              onPressed: _saving ? null : () => _eat(food),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), backgroundColor: Tokens.containerHighest, foregroundColor: Tokens.onSurface),
              child: _saving ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Tokens.onSurfaceVariant)) : Text(l.foodAte),
            ),
          ],
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.food});

  final Food food;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final grams = food.grams;
    final weight = grams == null ? null : chartNumber(l, grams.roundToDouble());
    final muted = text.bodySmall!.copyWith(color: Tokens.muted, height: 1.35);
    // рядом с названием — только калории: вес и БЖУ идут во всю ширину, иначе на узком экране
    // название рвётся посреди слова
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(food.name, style: text.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3))),
            const SizedBox(width: 12),
            Text('${grams != null && food.served ? '≈ ' : ''}${_kcal(l, food.eaten(grams ?? 100).kcal)}', style: text.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          switch (weight) {
            null => l.foodPer100,
            final weight when food.served => '≈ $weight ${l.unitG}',
            final weight => l.foodPack(weight),
          },
          style: muted,
        ),
        Text(l.foodMacros(chartNumber(l, food.protein), chartNumber(l, food.fat), chartNumber(l, food.carbs)), style: muted),
      ],
    );
  }
}

/// Что из найденного съедено и сколько. Порция с тарелки отмечена сразу, упаковку отмечает
/// человек: на фото бывает весь холодильник.
class _EatenSheet extends StatefulWidget {
  const _EatenSheet({required this.food});

  final List<Food> food;

  @override
  State<_EatenSheet> createState() => _EatenSheetState();
}

class _EatenSheetState extends State<_EatenSheet> {
  late final _grams = [for (final one in widget.food) usualPortion(one)];
  late final _picked = [for (final one in widget.food) widget.food.length == 1 || one.served];

  Future<void> _weigh(int index) async {
    final grams = await showNumberPad(context, title: L.of(context).foodGrams, min: 1, max: 5000, unit: L.of(context).unitG);
    if (grams == null || !mounted) return;
    setState(() {
      _grams[index] = grams.toDouble();
      _picked[index] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    // узкий экран или крупный шрифт: граммы без значка, место — названию
    final roomy = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 340;
    final eaten = [for (final (index, one) in widget.food.indexed) if (_picked[index]) (food: one, grams: _grams[index])];
    final kcal = eaten.fold(0.0, (sum, one) => sum + one.food.eaten(one.grams).kcal);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SheetOptionsBody(
            title: l.foodAteTitle,
            children: [
              for (final (index, one) in widget.food.indexed)
                SheetOption(
                  title: one.name,
                  titleSize: roomy ? 16 : 14,
                  // отметка — в самом кружке: галочка справа рядом с граммами не оставляла места
                  // названию
                  leading: Container(
                    key: ValueKey(_picked[index] ? 'food-picked-$index' : 'food-free-$index'),
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _picked[index] ? Tokens.accent : Tokens.graphite, shape: BoxShape.circle),
                    child: Icon(symbolIcon(_picked[index] ? 'check' : 'restaurant'), size: 20, color: _picked[index] ? Tokens.onAccent : Tokens.onSurface),
                  ),
                  subtitle: _kcal(l, one.eaten(_grams[index]).kcal),
                  trailing: Pressable(
                    key: ValueKey('food-grams-$index'),
                    onTap: () => _weigh(index),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(roomy ? 10 : 12, 8, 12, 8),
                      decoration: BoxDecoration(color: Tokens.graphite, borderRadius: BorderRadius.circular(100)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (roomy) ...[Icon(symbolIcon('dialpad'), size: 16, color: Tokens.onSurfaceVariant), const SizedBox(width: 6)],
                          Text('${chartNumber(l, _grams[index])} ${l.unitG}', style: text.labelLarge),
                        ],
                      ),
                    ),
                  ),
                  onTap: () => setState(() => _picked[index] = !_picked[index]),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: FilledButton(
            key: const ValueKey('food-save'),
            onPressed: eaten.isEmpty ? null : () => Navigator.pop(context, eaten),
            child: Text(l.foodAteSave(chartNumber(l, kcal.roundToDouble()))),
          ),
        ),
      ],
    );
  }
}
