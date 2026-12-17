/// Своё фото на фоне (хозяин 17.12.2026: «выбор кастомного фото на фон приложения и
/// заметок»). У приложения фото лежит в папке приложения `backdrop/` и живёт на устройстве,
/// как тема; у заметки — своё, в хранилище (`NoteBackdrops`): «в каждой заметке свой фон,
/// а не тот, что на фоне приложения». Здесь — какое фото и как его показывать.
class Backdrop {
  const Backdrop({this.photo, this.dim = defaultDim, this.blur = 0});

  static const defaultDim = 55;
  static const minDim = 20;
  static const maxDim = 90;

  /// Самое сильное размытие — на картинке шириной [BackdropStore.blurWidth].
  static const maxSigma = 24.0;

  /// Фото: у приложения — имя файла в `backdrop/`, у заметки — путь; пусто — фото нет.
  final String? photo;

  /// Насколько фото затянуто цветом темы, проценты: текст поверх читается на любом снимке.
  final int dim;

  /// Размытие, проценты от самого сильного.
  final int blur;

  /// Доля затемнения 0–1.
  double get dimShare => dim.clamp(minDim, maxDim) / 100;

  /// Сила размытия для `ImageFilter.blur`; 0 — без размытия.
  double get blurSigma => blur.clamp(0, 100) / 100 * maxSigma;

  Backdrop copyWith({String? Function()? photo, int? dim, int? blur}) => Backdrop(
    photo: photo == null ? this.photo : photo(),
    dim: dim ?? this.dim,
    blur: blur ?? this.blur,
  );

  @override
  bool operator ==(Object other) => other is Backdrop && other.photo == photo && other.dim == dim && other.blur == blur;

  @override
  int get hashCode => Object.hash(photo, dim, blur);
}
