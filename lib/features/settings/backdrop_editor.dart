import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/backdrop.dart';
import '../../core/widgets/number_pad.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../domain/backdrop.dart';
import '../../l10n/app_localizations.dart';
import 'settings_blocks.dart';

/// Выбор фото фона и как его показывать: фон приложения в «Оформлении» и свой фон заметки.
/// Слева — как фото ляжет на экран (с затемнением и размытием), справа — что выбрано;
/// ниже кнопки поровну на всю ширину, а когда фото есть — затемнение и размытие.
class BackdropEditor extends ConsumerStatefulWidget {
  const BackdropEditor({
    super.key,
    required this.backdrop,
    required this.shown,
    required this.hint,
    required this.onPicked,
    required this.onRemove,
    required this.onLook,
    this.keyPrefix = 'backdrop',
  });

  /// Что выбрано сейчас; без фото — фона нет.
  final Backdrop backdrop;

  /// Файл, который лежит на экране (фото или его размытие), — для превью.
  final BackdropShown? shown;

  /// Одно предложение под заголовком: куда ляжет фото.
  final String hint;

  final Future<void> Function(Uint8List bytes, String extension) onPicked;
  final Future<void> Function() onRemove;

  /// Затемнение или размытие поменялись (палец отпустили или число набрано).
  final Future<void> Function(Backdrop next) onLook;

  final String keyPrefix;

  @override
  ConsumerState<BackdropEditor> createState() => _BackdropEditorState();
}

class _BackdropEditorState extends ConsumerState<BackdropEditor> {
  // пока палец на ползунке — его значение; сохраняется, когда палец отпустили
  int? _dim;
  int? _blur;
  var _picking = false;

  Future<void> _pick() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picked = await ref.read(backdropPickerProvider)();
      if (picked == null || !mounted) return;
      // файл не картинка (или формат, который система не читает) — фон не ставим
      if (!await _decodes(picked.bytes)) {
        if (mounted) showNote(ScaffoldMessenger.of(context), L.of(context).backdropFailed);
        return;
      }
      HapticFeedback.selectionClick();
      await widget.onPicked(picked.bytes, picked.extension);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  static Future<bool> _decodes(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
      (await codec.getNextFrame()).image.dispose();
      codec.dispose();
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> _remove() async {
    Haptics.delete();
    await widget.onRemove();
  }

  Future<void> _look(Backdrop next) async {
    await widget.onLook(next);
    if (mounted) {
      setState(() {
        _dim = null;
        _blur = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final backdrop = widget.backdrop;
    final has = backdrop.photo != null;
    final dim = _dim ?? backdrop.dim;
    final blur = _blur ?? backdrop.blur;
    final prefix = widget.keyPrefix;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _BackdropPreview(shown: has ? widget.shown : null, dim: dim / 100),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(has ? l.backdropTitleOwn : l.backdropTitleNone, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(widget.hint, style: text.bodySmall!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: ValueKey('$prefix-pick'),
                  onPressed: _picking ? null : _pick,
                  child: Text(has ? l.backdropChange : l.backdropPick, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              if (has) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonal(
                    key: ValueKey('$prefix-remove'),
                    onPressed: _remove,
                    child: Text(l.backdropRemove, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ],
          ),
          if (has) ...[
            const SizedBox(height: 20),
            SettingsSliderRow(
              key: ValueKey('$prefix-dim'),
              valueKey: ValueKey('$prefix-dim-value'),
              label: l.backdropDim,
              value: '$dim %',
              onValueTap: () async {
                final picked = await showNumberPad(context, title: l.backdropDim, min: Backdrop.minDim, max: Backdrop.maxDim, unit: '%');
                if (picked != null) await _look(widget.backdrop.copyWith(dim: picked));
              },
              slider: Slider(
                key: ValueKey('$prefix-dim-slider'),
                padding: const EdgeInsets.symmetric(vertical: 14),
                value: dim.toDouble(),
                min: Backdrop.minDim.toDouble(),
                max: Backdrop.maxDim.toDouble(),
                onChanged: (value) => setState(() => _dim = value.round()),
                onChangeEnd: (value) => _look(widget.backdrop.copyWith(dim: value.round())),
              ),
            ),
            const SizedBox(height: 8),
            SettingsSliderRow(
              key: ValueKey('$prefix-blur'),
              valueKey: ValueKey('$prefix-blur-value'),
              label: l.backdropBlur,
              value: '$blur %',
              onValueTap: () async {
                final picked = await showNumberPad(context, title: l.backdropBlur, min: 0, max: 100, unit: '%');
                if (picked != null) await _look(widget.backdrop.copyWith(blur: picked));
              },
              slider: Slider(
                key: ValueKey('$prefix-blur-slider'),
                padding: const EdgeInsets.symmetric(vertical: 14),
                value: blur.toDouble(),
                max: 100,
                onChanged: (value) => setState(() => _blur = value.round()),
                // размытие считается заново только по отпусканию пальца: это работа на долю секунды
                onChangeEnd: (value) => _look(widget.backdrop.copyWith(blur: value.round())),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Фото так, как оно ляжет на экран: в пропорциях телефона, с затемнением цветом темы.
/// Фото нет — пустая плитка со значком.
class _BackdropPreview extends StatelessWidget {
  const _BackdropPreview({required this.shown, required this.dim});

  final BackdropShown? shown;
  final double dim;

  @override
  Widget build(BuildContext context) {
    final shown = this.shown;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 64,
        height: 112,
        child: shown == null
            ? ColoredBox(
                color: Tokens.containerHighest,
                child: Icon(symbolIcon('wallpaper'), color: Tokens.muted),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image(image: shown.image(256), fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => ColoredBox(color: Tokens.containerHighest)),
                  ColoredBox(color: Tokens.background.withValues(alpha: dim)),
                ],
              ),
      ),
    );
  }
}
