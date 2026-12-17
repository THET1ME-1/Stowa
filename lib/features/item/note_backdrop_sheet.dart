import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/backdrop.dart';
import '../../core/widgets/desk_mode.dart';
import '../../data/providers.dart';
import '../../domain/backdrop.dart';
import '../../l10n/app_localizations.dart';
import '../settings/backdrop_editor.dart';

/// «Фон заметки» из «⋮»: своё фото под этой заметкой, со своим затемнением и размытием
/// (хозяин 17.12.2026: «в каждой заметке свой фон, а не тот, что на фоне приложения»).
Future<void> showNoteBackdropSheet(BuildContext context, String id) =>
    showStowaSheet<void>(context, maxHeightFactor: null, builder: (sheet) => _NoteBackdropSheet(id: id));

class _NoteBackdropSheet extends ConsumerWidget {
  const _NoteBackdropSheet({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final backdrop = ref.watch(noteBackdropProvider(id)).value ?? const Backdrop();
    // после правки фон перечитывается: под заметкой и в превью — новое фото сразу
    void reload() => ref.invalidate(noteBackdropProvider(id));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.noteBackdropTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          BackdropEditor(
            keyPrefix: 'note-backdrop',
            backdrop: backdrop,
            shown: backdrop.photo == null ? null : ref.watch(noteBackdropFileProvider(id)).value,
            hint: l.noteBackdropHint,
            onPicked: (bytes, _) async {
              await ref.read(noteBackdropsProvider).setPhoto(id, bytes);
              reload();
            },
            onRemove: () async {
              await ref.read(noteBackdropsProvider).clear(id);
              reload();
            },
            onLook: (next) async {
              await ref.read(noteBackdropsProvider).setLook(id, dim: next.dim, blur: next.blur);
              reload();
            },
          ),
        ],
      ),
    );
  }
}
