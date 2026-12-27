import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/format/chart_words.dart';
import '../../core/format/photo_lines.dart';
import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/number_pad.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/db/database.dart' show Item;
import '../../data/providers.dart';
import '../../domain/food.dart';
import '../../domain/food_memory.dart' show eatenRequest, knownOf;
import '../../domain/measures.dart';
import '../../domain/photo_reading.dart';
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

/// Прочитанное с фото под снимком: «Числа на фото» и «Калории на фото». Ничего из этого само
/// в записи не попадает — на фото бывает и чужой чек, и полный холодильник (22.12.2026).
class PhotoBlock extends ConsumerWidget {
  const PhotoBlock({super.key, required this.item, this.reading = false});

  final Item item;

  /// Модель читает прямо сейчас: блок уже на месте, с крутилкой.
  final bool reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (reading) {
      return _Card(
        key: const ValueKey('photo-reading'),
        children: [
          Row(
            children: [
              SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Tokens.onSurfaceVariant)),
              const SizedBox(width: 12),
              Expanded(child: Text(L.of(context).photoReading, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant))),
            ],
          ),
        ],
      );
    }
    final found = ref.watch(photoReadingProvider(item.id)).value;
    if (found == null || found.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (found.records.isNotEmpty) _NumbersCard(item: item, reading: found),
        if (found.food.isNotEmpty) _FoodCard(food: found.food),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
    decoration: BoxDecoration(color: Tokens.container, borderRadius: BorderRadius.circular(Radii.card)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?) Text(title, style: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: Tokens.muted)),
        ...children,
      ],
    ),
  );
}

/// Строки блока. Полный холодильник или бланк анализов занял бы полтора экрана: видно пять,
/// остальное под «Ещё N». Одну строку прятать незачем.
class _Folding extends StatefulWidget {
  const _Folding({required this.rows});

  final List<Widget> rows;

  @override
  State<_Folding> createState() => _FoldingState();
}

class _FoldingState extends State<_Folding> {
  static const _shown = 5;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final hidden = widget.rows.length > _shown + 1 ? widget.rows.length - _shown : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: Motion.medium,
          curve: Motion.emphasized,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final row in hidden > 0 && !_open ? widget.rows.take(_shown) : widget.rows) Padding(padding: const EdgeInsets.only(top: 12), child: row)],
          ),
        ),
        SizedBox(height: hidden > 0 ? 8 : 16),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextButton.icon(
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(symbolIcon(_open ? 'expand_less' : 'expand_more'), size: 18),
              label: Text(_open ? l.propertiesLess : l.propertiesMore(hidden)),
            ),
          ),
      ],
    );
  }
}

ButtonStyle get _wide => FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), backgroundColor: Tokens.containerHighest, foregroundColor: Tokens.onSurface);

/// Кружок строки листа: отметка в нём самом. Галочка справа рядом с числом не оставляла места
/// названию.
Widget _mark(int index, {required bool picked, required String icon}) => Container(
  key: ValueKey(picked ? 'photo-picked-$index' : 'photo-free-$index'),
  width: 40,
  height: 40,
  alignment: Alignment.center,
  decoration: BoxDecoration(color: picked ? Tokens.accent : Tokens.graphite, shape: BoxShape.circle),
  child: Icon(symbolIcon(picked ? 'check' : icon), size: 20, color: picked ? Tokens.onAccent : Tokens.onSurface),
);

/// Узкий экран или крупный шрифт: число встаёт под названием, а не рядом, иначе название
/// рвётся посреди слова.
bool _roomy(BuildContext context) => MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 340;

/// Число строки листа пилюлей: касание открывает калькулятор.
Widget _pill(BuildContext context, {required Key key, required String text, required VoidCallback onTap}) => Pressable(
  key: key,
  onTap: onTap,
  child: Container(
    padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
    decoration: BoxDecoration(color: Tokens.graphite, borderRadius: BorderRadius.circular(100)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(symbolIcon('dialpad'), size: 16, color: Tokens.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: Theme.of(context).textTheme.labelLarge)),
      ],
    ),
  ),
);

/// Название записи и её число: «Гемоглобин» — «140 г/л», «Еда» — «240 лей».
({String name, String value, String under}) _wordsOf(L l, PhotoLine line, DateTime written) {
  final first = line.found.first;
  final value = switch (line.record.of) {
    'pressure' => line.found.map((one) => exactNumber(l, one.value)).join('/'),
    _ => exactValue(l, first.value, first.unit),
  };
  final day = first.at;
  final other = day.year != written.year || day.month != written.month || day.day != written.day;
  return (
    name: switch (first.key) {
      'money' || 'workout' => chartPart(l, first.group ?? 'other'),
      final key => chartName(l, key, rows: [first]),
    },
    value: value,
    under: [if (line.record.of == 'money' || line.record.of == 'income') line.record.name, if (other) DateFormat.yMMMMd(l.localeName).format(day)].where((one) => one.isNotEmpty).join(' · '),
  );
}

/// «Числа на фото»: чек, весы, тонометр, счётчик, анализы. «Записать в заметку» дописывает
/// выбранное строками в эту же заметку, а графики читают её текст. Записанного здесь нет: оно
/// уже в тексте.
class _NumbersCard extends ConsumerWidget {
  const _NumbersCard({required this.item, required this.reading});

  final Item item;
  final PhotoReading reading;

  Future<void> _save(BuildContext context, WidgetRef ref, List<PhotoLine> lines, String currency) async {
    final picked = await showOptionsSheetWith<List<String>>(context, (sheet) => _NumbersSheet(lines: lines, written: item.createdAt, currency: currency));
    if (picked == null || picked.isEmpty || !context.mounted) return;
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final items = ref.read(itemsRepositoryProvider), history = ref.read(historyRepositoryProvider), clock = ref.read(clockProvider);
    // текст мог смениться, пока лист был открыт
    final before = (await items.get(item.id))?.item;
    if (before == null) return;
    await items.append(item.id, picked.join('\n'), clock());
    Haptics.send().ignore();
    final after = (await items.get(item.id))?.item.body;
    if (!messenger.mounted) return;
    showUndo(
      messenger,
      message: l.photoNumbersSaved,
      label: l.undo,
      plain: true,
      onUndo: () async {
        // дописанное человеком после этого не трогаем
        final now = (await items.get(item.id))?.item;
        if (now != null && now.body == after) await history.restoreText(item.id, title: before.title, body: before.body, at: clock());
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final currency = currencyFor(ref.watch(measuresProvider).value ?? const [], ref.watch(deviceCountryProvider));
    final already = measuresOf(itemId: item.id, title: item.title, body: item.body, written: item.createdAt, edited: item.updatedAt);
    final lines = photoLines(l, reading, written: item.createdAt, currency: currency, already: already);
    if (lines.isEmpty) return const SizedBox.shrink();
    return _Card(
      key: const ValueKey('photo-numbers'),
      title: l.photoNumbersTitle,
      children: [
        _Folding(
          rows: [
            for (final (:name, :value, :under) in [for (final line in lines) _wordsOf(l, line, item.createdAt)])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // показание счётчика бывает длинным: не влезло рядом с названием — встаёт под ним
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(name, style: text.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3)),
                        Text(value, style: text.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3)),
                      ],
                    ),
                  ),
                  if (under.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(under, style: text.bodySmall!.copyWith(color: Tokens.muted, height: 1.35))),
                ],
              ),
          ],
        ),
        FilledButton(key: const ValueKey('photo-save'), onPressed: () => _save(context, ref, lines, currency), style: _wide, child: Text(l.photoNumbersSave)),
      ],
    );
  }
}

/// Проверить перед записью: лишнее снять, неверно прочитанное поправить.
class _NumbersSheet extends StatefulWidget {
  const _NumbersSheet({required this.lines, required this.written, required this.currency});

  final List<PhotoLine> lines;
  final DateTime written;
  final String currency;

  @override
  State<_NumbersSheet> createState() => _NumbersSheetState();
}

class _NumbersSheetState extends State<_NumbersSheet> {
  late final _lines = [...widget.lines];
  late final _picked = [for (final _ in widget.lines) true];

  Future<void> _change(int index) async {
    final l = L.of(context);
    final line = _lines[index];
    final pressure = line.record.of == 'pressure';
    final value = await showDecimalPad(
      context,
      title: _wordsOf(l, line, widget.written).name,
      min: 0,
      max: pressure ? 260 : 100000000,
      unit: chartUnit(l, line.found.first.unit),
      decimals: pressure ? 0 : 2,
    );
    if (value == null || !mounted) return;
    final next = photoLine(l, line.record, value: value, written: widget.written, currency: widget.currency);
    // «вес 900» график не прочтёт: число остаётся прежним
    if (next == null) return Haptics.error().ignore();
    setState(() {
      _lines[index] = next;
      _picked[index] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final picked = [for (final (index, line) in _lines.indexed) if (_picked[index]) line.text];
    final roomy = _roomy(context);
    Widget pill(int index, String value) => _pill(context, key: ValueKey('photo-value-$index'), text: value, onTap: () => _change(index));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SheetOptionsBody(
            title: l.photoNumbersPick,
            children: [
              for (final (index, (:name, :value, :under)) in [for (final line in _lines) _wordsOf(l, line, widget.written)].indexed)
                SheetOption(
                  title: name,
                  leading: _mark(index, picked: _picked[index], icon: 'numbers'),
                  subtitle: under.isEmpty ? null : under,
                  trailing: roomy ? pill(index, value) : null,
                  below: roomy ? null : pill(index, value),
                  onTap: () => setState(() => _picked[index] = !_picked[index]),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: FilledButton(key: const ValueKey('photo-write'), onPressed: picked.isEmpty ? null : () => Navigator.pop(context, picked), child: Text(l.photoNumbersSave)),
        ),
      ],
    );
  }
}

/// «Калории на фото»: каждый продукт с калориями за упаковку или порцию и «Я это съел», которое
/// пишет выбранное в дневник.
class _FoodCard extends ConsumerStatefulWidget {
  const _FoodCard({required this.food});

  final List<Food> food;

  @override
  ConsumerState<_FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends ConsumerState<_FoodCard> {
  bool _saving = false;

  Future<void> _eat(List<Food> food) async {
    final eaten = await showOptionsSheetWith<List<({Food food, double grams})>>(context, (sheet) => _EatenSheet(food: food));
    if (eaten == null || !mounted) return;
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final service = ref.read(askServiceProvider);
    final canAsk = ref.read(askAvailableProvider);
    setState(() => _saving = true);
    Haptics.send().ignore();
    final known = [for (final (:food, :grams) in eaten) (food: knownOf(food), grams: grams)];
    final lang = l.localeName.split('_').first;
    // дневник обычного вида правится без модели; устроен иначе — место в нём найдёт она
    final result = await service.eat(known, lang: lang, anyway: !canAsk) ?? await service.run(AskRequest(text: eatenRequest(known), sourceReason: l.askSourceReason, lang: lang));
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
      // модель вздумала удалять заметки или ответила словами: в дневник ничего не легло
      case AskConfirm() || AskAnswered():
        showAskFail(messenger, navigator, l, AskFailure.missed);
      case AskCancelled():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // то, что едят сейчас, — первым: ради него блок и открывают
    final food = [...widget.food.where((one) => one.served), ...widget.food.where((one) => !one.served)];
    final l = L.of(context);
    ref.watch(askAvailableProvider);
    return _Card(
      key: const ValueKey('food-block'),
      title: l.foodTitle,
      children: [
        _Folding(rows: [for (final one in food) _FoodRow(food: one)]),
        // записать прочитанное можно и без ключа: дневник Stowa правит сама
        FilledButton(
          key: const ValueKey('food-ate'),
          onPressed: _saving ? null : () => _eat(food),
          style: _wide,
          child: _saving ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Tokens.onSurfaceVariant)) : Text(l.foodAte),
        ),
      ],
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
    final eaten = [for (final (index, one) in widget.food.indexed) if (_picked[index]) (food: one, grams: _grams[index])];
    final kcal = eaten.fold(0.0, (sum, one) => sum + one.food.eaten(one.grams).kcal);
    final roomy = _roomy(context);
    Widget pill(int index) => _pill(context, key: ValueKey('food-grams-$index'), text: '${chartNumber(l, _grams[index])} ${l.unitG}', onTap: () => _weigh(index));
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
                  leading: _mark(index, picked: _picked[index], icon: 'restaurant'),
                  subtitle: _kcal(l, one.eaten(_grams[index]).kcal),
                  trailing: roomy ? pill(index) : null,
                  below: roomy ? null : pill(index),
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
