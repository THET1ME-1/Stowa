import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart' show AssetEntity;

import '../../core/theme/motion.dart';
import '../../core/widgets/desk_mode.dart';
import '../../l10n/app_localizations.dart';
import '../../services/capture_service.dart' show PickedFile;
import '../composer/attach_tray.dart';
import '../composer/picked_files.dart';

/// Что выбрали в листе «Прикрепить» правки заметки.
sealed class NoteAttach {
  const NoteAttach();
}

/// Фото и видео, отмеченные в галерее листа, по порядку отметки.
class AttachAssets extends NoteAttach {
  const AttachAssets(this.assets);
  final List<AssetEntity> assets;
}

/// Окно системы: камера, видео, проводник, выбор фото. Открывается, когда лист уже закрыт.
class AttachPicker extends NoteAttach {
  const AttachPicker(this.pick);
  final Future<List<PickedFile>> Function() pick;
}

/// Ссылка из буфера.
class AttachLink extends NoteAttach {
  const AttachLink();
}

/// Скрепка в правке заметки — тот же лоток, что у строки на главной (хозяин 11.12.2026:
/// «кнопка должна уметь всё в одном, как скрепка в инпуте»). [gallery] — галерея прямо в
/// листе (телефон), [camera] — камеру открывает система.
Future<NoteAttach?> showNoteAttachSheet(BuildContext context, {required bool gallery, required bool camera}) {
  return showStowaSheet<NoteAttach>(
    context,
    maxHeightFactor: 0.85,
    builder: (sheet) => _NoteAttachBody(gallery: gallery, camera: camera),
  );
}

class _NoteAttachBody extends StatefulWidget {
  const _NoteAttachBody({required this.gallery, required this.camera});

  final bool gallery;
  final bool camera;

  @override
  State<_NoteAttachBody> createState() => _NoteAttachBodyState();
}

class _NoteAttachBodyState extends State<_NoteAttachBody> {
  final _selected = <AssetEntity>[];

  void _toggle(AssetEntity asset) {
    setState(() {
      if (!_selected.remove(asset)) _selected.add(asset);
    });
  }

  void _close(NoteAttach choice) => Navigator.pop(context, choice);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: AttachTray(
              gallery: widget.gallery,
              camera: widget.camera,
              selected: [for (final asset in _selected) asset.id],
              onToggle: (asset, _) => _toggle(asset),
              onPickMedia: () => _close(const AttachPicker(pickGalleryMedia)),
              onCamera: () => _close(const AttachPicker(pickCameraPhoto)),
              onVideo: () => _close(const AttachPicker(pickCameraVideo)),
              onFiles: () => _close(const AttachPicker(pickAnyFiles)),
              onLink: () => _close(const AttachLink()),
            ),
          ),
          // кнопка выезжает, когда в галерее что-то отмечено
          AnimatedSize(
            duration: Motion.medium,
            curve: Motion.spatial,
            alignment: Alignment.topCenter,
            child: _selected.isEmpty
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: FilledButton(
                      key: const ValueKey('note-attach-add'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: () => _close(AttachAssets(List.of(_selected))),
                      child: Text(l.trayAddCount(_selected.length)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
