import '../../core/platform.dart';
import '../../l10n/app_localizations.dart';

/// «Не вышло узнать, где ты» с советом для этого устройства: телефону — место в системе и
/// разрешение, браузеру — разрешение сайту, компьютеру — службы местоположения системы.
String placesNoFixText(L l) => isWeb ? l.placesNoFixBrowser : (isDesktop ? l.placesNoFixComputer : l.placesNoFix);
