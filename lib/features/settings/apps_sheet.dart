import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/widgets/stowa_mark.dart';
import '../../domain/app_downloads.dart';
import '../../l10n/app_localizations.dart';

/// Ссылки на приложения с сайта. Сайт читает файл у себя (так же работает и на проверочной
/// раздаче), телефон — с stowa.work. Нет сети или файл битый — все «Скоро».
final appDownloadsProvider = FutureProvider<AppDownloads>((ref) async {
  final url = kIsWeb ? Uri.base.resolve('/downloads.json') : Uri.parse(downloadsJsonUrl);
  try {
    final response = await http.get(url).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return AppDownloads.soon;
    return AppDownloads.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
  } catch (_) {
    return AppDownloads.soon;
  }
});

/// Окно «Приложения Stowa»: компьютер и телефон, у каждой системы «Скачать» или «Скоро»,
/// внизу — страница загрузки на сайте. Открывают его кнопка в левом доке сайта и строка
/// в «Помощи».
Future<void> showAppsSheet(BuildContext context) =>
    showStowaSheet<void>(context, maxHeightFactor: null, backgroundColor: Tokens.container, builder: (sheet) => const AppsSheet());

class AppsSheet extends ConsumerWidget {
  const AppsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final downloads = ref.watch(appDownloadsProvider).value ?? AppDownloads.soon;

    SheetOption row(AppPlatform platform) {
      final link = downloads.linkOf(platform);
      return SheetOption(
        key: ValueKey('apps-${platform.name}'),
        icon: platform.icon,
        title: platform.title,
        trailing: _Pill(text: link == null ? l.appsSoon : l.appsDownload, ready: link != null),
        onTap: link == null ? null : () => launchUrl(link, mode: LaunchMode.externalApplication).catchError((_) => false),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 18),
            child: Row(
              children: [
                StowaMark(size: 30, color: Tokens.onSurface),
                const SizedBox(width: 14),
                Expanded(child: Text(l.appsTitle, style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Tokens.onSurface))),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), child: SheetTitle(l.appsDesktop)),
          SheetOptions(children: [for (final platform in AppPlatform.values.where((one) => one.desktop)) row(platform)]),
          const SizedBox(height: 16),
          Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), child: SheetTitle(l.appsPhone)),
          SheetOptions(children: [for (final platform in AppPlatform.values.where((one) => !one.desktop)) row(platform)]),
          const SizedBox(height: 16),
          SheetOptions(
            children: [
              SheetOption(
                key: const ValueKey('apps-page'),
                icon: 'link',
                title: l.appsPage,
                subtitle: downloadPageUrl.replaceFirst('https://', ''),
                trailing: Icon(symbolIcon('open_in_new'), size: 20, color: Tokens.muted),
                onTap: () => launchUrl(Uri.parse(downloadPageUrl), mode: LaunchMode.externalApplication).catchError((_) => false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// «Скоро» — спокойная серая, «Скачать» — залитая акцентом со стрелкой вниз.
class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.ready});

  final String text;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final ink = ready ? Tokens.onAccent : Tokens.muted;
    return Container(
      height: 32,
      padding: EdgeInsets.fromLTRB(ready ? 10 : 14, 0, 14, 0),
      decoration: BoxDecoration(color: ready ? Tokens.accent : Tokens.graphite, borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ready) ...[Icon(symbolIcon('download'), size: 18, color: ink), const SizedBox(width: 6)],
          Text(text, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: ink, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
