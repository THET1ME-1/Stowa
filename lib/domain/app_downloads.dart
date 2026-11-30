/// Приложения Stowa для компьютера и телефона: что уже можно скачать, а что «Скоро».
///
/// Ссылки лежат на сайте файлом `downloads.json` (`web/downloads.json`): вышла сборка —
/// правим файл и выкладываем сайт, окно в старых версиях приложения и страница
/// https://stowa.work/download увидят ссылку сами, без новой сборки.
library;

/// Где работает приложение.
enum AppPlatform {
  windows('Windows', 'desktop_windows', desktop: true),
  macos('macOS', 'laptop_mac', desktop: true),
  linux('Linux', 'computer', desktop: true),
  android('Android', 'phone_android', desktop: false),
  iphone('iPhone', 'phone_iphone', desktop: false);

  const AppPlatform(this.title, this.icon, {required this.desktop});

  /// Название системы, не переводится.
  final String title;

  /// Имя значка Material Symbols.
  final String icon;
  final bool desktop;
}

/// Страница загрузки на сайте: ею делятся, её открывают с телефона.
const downloadPageUrl = 'https://stowa.work/download';

/// Файл со ссылками на сайте.
const downloadsJsonUrl = 'https://stowa.work/downloads.json';

/// Ссылка на каждую систему; нет ссылки — приложение «Скоро».
class AppDownloads {
  const AppDownloads(this.links);

  /// Ни одной ссылки: так окно выглядит без сети и до первого выпуска.
  static const soon = AppDownloads({});

  final Map<AppPlatform, Uri> links;

  Uri? linkOf(AppPlatform platform) => links[platform];

  /// `{"windows": "https://…", "android": null, …}`. Незнакомые ключи, пустые строки и
  /// адреса не по https пропускаются: файл правят руками.
  factory AppDownloads.fromJson(Object? json) {
    if (json is! Map) return soon;
    final links = <AppPlatform, Uri>{};
    for (final platform in AppPlatform.values) {
      final value = json[platform.name];
      if (value is! String) continue;
      final uri = Uri.tryParse(value.trim());
      if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) continue;
      links[platform] = uri;
    }
    return AppDownloads(links);
  }
}
