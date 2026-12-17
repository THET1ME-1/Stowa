/// Где лежит фото фона: под главной и папками или под открытой заметкой.
enum BackdropArea { app, notes }

/// Своё фото на фоне (хозяин 17.12.2026: «выбор кастомного фото на фон приложения и
/// заметок»). Фото лежит в папке приложения `backdrop/`, здесь — только его имя и как его
/// показывать. Живёт на устройстве, как и тема.
class Backdrop {
  const Backdrop({this.photo, this.dim = defaultDim, this.blur = 0, this.notes = true});

  static const defaultDim = 55;
  static const minDim = 20;
  static const maxDim = 90;

  /// Самое сильное размытие — на картинке шириной [BackdropStore.blurWidth].
  static const maxSigma = 24.0;

  /// Имя файла в `backdrop/`; пусто — фото нет.
  final String? photo;

  /// Насколько фото затянуто цветом темы, проценты: текст поверх читается на любом снимке.
  final int dim;

  /// Размытие, проценты от самого сильного.
  final int blur;

  /// Фото и под открытой заметкой.
  final bool notes;

  bool shownIn(BackdropArea area) => photo != null && (area == BackdropArea.app || notes);

  /// Доля затемнения 0–1.
  double get dimShare => dim.clamp(minDim, maxDim) / 100;

  /// Сила размытия для `ImageFilter.blur`; 0 — без размытия.
  double get blurSigma => blur.clamp(0, 100) / 100 * maxSigma;

  Backdrop copyWith({String? Function()? photo, int? dim, int? blur, bool? notes}) => Backdrop(
    photo: photo == null ? this.photo : photo(),
    dim: dim ?? this.dim,
    blur: blur ?? this.blur,
    notes: notes ?? this.notes,
  );

  @override
  bool operator ==(Object other) => other is Backdrop && other.photo == photo && other.dim == dim && other.blur == blur && other.notes == notes;

  @override
  int get hashCode => Object.hash(photo, dim, blur, notes);
}
