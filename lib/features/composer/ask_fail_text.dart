import '../../l10n/app_localizations.dart';
import '../../services/ask_service.dart' show AskFailure;

/// Почему ИИ не сделал, что просили, — словами человека. [detail] — имя непрочитанного файла или
/// что искали, [request] — само поручение, если искали по нему.
String askFailText(L l, AskFailure reason, {String? detail, String request = ''}) => switch (reason) {
  AskFailure.off => l.askFailOff,
  AskFailure.noKey => l.askFailNoKey,
  AskFailure.network => l.askFailNetwork,
  AskFailure.auth => l.askFailAuth,
  AskFailure.payment => l.askFailPayment,
  AskFailure.rateLimit => l.askFailRateLimit,
  AskFailure.timeout => l.askFailTimeout,
  AskFailure.server => l.askFailServer,
  AskFailure.empty => l.askFailEmpty,
  AskFailure.nothingFound => l.askFailNothing(detail ?? request),
  AskFailure.missed => l.askFailMissed,
  AskFailure.blind => l.askFailBlind,
  AskFailure.unreadable => l.askFailUnreadable(detail ?? ''),
  AskFailure.tooLong => l.askFailTooLong,
};

/// Чинится в настройках ИИ: рядом с причиной нужна кнопка туда.
bool askFailInSettings(AskFailure reason) => const {AskFailure.off, AskFailure.noKey, AskFailure.auth, AskFailure.payment, AskFailure.blind}.contains(reason);
