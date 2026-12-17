import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa/data/settings_repository.dart';
import 'package:stowa/domain/backdrop.dart';

/// Хозяин 17.12.2026: «сделать выбор кастомного фото на фон приложения и заметок».
void main() {
  test('без фото фона нет нигде, с фото — на главной и в заметках', () {
    const none = Backdrop();
    expect(none.shownIn(BackdropArea.app), isFalse);
    expect(none.shownIn(BackdropArea.notes), isFalse);
    const photo = Backdrop(photo: 'photo-1.jpg');
    expect(photo.shownIn(BackdropArea.app), isTrue);
    expect(photo.shownIn(BackdropArea.notes), isTrue);
  });

  test('«В заметках тоже» выключили — фото остаётся только у главной и папок', () {
    const photo = Backdrop(photo: 'photo-1.jpg', notes: false);
    expect(photo.shownIn(BackdropArea.app), isTrue);
    expect(photo.shownIn(BackdropArea.notes), isFalse);
  });

  test('затемнение и размытие не выходят за свои пределы', () {
    const photo = Backdrop(photo: 'p.jpg', dim: 5, blur: 250);
    expect(photo.dimShare, Backdrop.minDim / 100);
    expect(photo.blurSigma, Backdrop.maxSigma);
    expect(const Backdrop(photo: 'p.jpg', blur: 0).blurSigma, 0);
  });

  test('настройка живёт в prefs и приходит потоком', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance(), MemoryKeyStore());
    expect(settings.backdrop, const Backdrop());
    final seen = <Backdrop>[];
    final watching = settings.watchBackdrop().listen(seen.add);
    await settings.setBackdrop(const Backdrop(photo: 'photo-7.jpg', dim: 40, blur: 30, notes: false));
    await Future<void>.delayed(Duration.zero);
    expect(settings.backdrop, const Backdrop(photo: 'photo-7.jpg', dim: 40, blur: 30, notes: false));
    expect(seen.last, settings.backdrop);
    await settings.setBackdrop(const Backdrop());
    expect(settings.backdrop.photo, isNull);
    await watching.cancel();
  });
}
