import 'dart:async';

import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stowa_secrets/stowa_secrets.dart';
import 'package:uuid/uuid.dart';

import '../core/platform.dart';
import '../domain/ai_providers.dart';
import '../domain/appearance.dart';
import '../domain/backdrop.dart';
import '../domain/edge_settings.dart';
import '../domain/known_vaults.dart' as known;
import '../domain/reminder_leads.dart' show defaultLeads, sortedLeads, unpackLeads;
import '../domain/reminder_parser.dart' show defaultWorkEnd;
import '../domain/return_plan.dart';
import '../l10n/app_language.dart';

/// Где лежит ключ ИИ. На телефоне — защищённое хранилище системы, в тестах — память.
abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String? value);
}

/// Защищённое хранилище системы. На Android — своё (`packages/stowa_secrets`), одно на все
/// движки процесса: у `flutter_secure_storage` каждый движок открывал своё, и главное окно с
/// полкой «Под рукой», стартуя вместе, стирали друг другу вход и ключ ИИ (22.12.2026).
/// На остальных системах движок один — там плагин.
class SecureKeyStore implements KeyStore {
  /// [_name] — под каким именем лежит секрет: ключ ИИ или токен бота. [android] подменяют тесты.
  const SecureKeyStore([this._name = 'ai_key', this._android, this._plugin = plugin, this._secrets = const StowaSecrets()]);

  /// Настройки для Android нужны, пока отсюда забираются прежние секреты: по умолчанию плагин
  /// стирает всё, что не смог расшифровать.
  static const plugin = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false, migrateOnAlgorithmChange: false));

  final String _name;
  final bool? _android;
  final FlutterSecureStorage _plugin;
  final StowaSecrets _secrets;

  bool get _own => _android ?? isAndroid;

  static final _reported = <String>{};

  @override
  Future<String?> read() async {
    if (!_own) return _plugin.read(key: _name);
    switch (await _secrets.where(_name)) {
      case SecretPlace.none:
        return null;
      case SecretPlace.own:
        try {
          return await _secrets.read(_name);
        } on SecretLost catch (lost) {
          _report('lost', lost.cause);
          return null;
        }
      case SecretPlace.legacy:
        final String? value;
        try {
          value = await _plugin.read(key: _name);
        } on Object catch (error) {
          // прежнее уже не открыть: человек введёт заново, и секрет ляжет в своё хранилище
          _report('legacy unreadable', '${error.runtimeType}');
          return null;
        }
        return value == null ? null : _secrets.adopt(_name, value);
    }
  }

  @override
  Future<void> write(String? value) {
    if (_own) return _secrets.write(_name, value);
    return value == null ? _plugin.delete(key: _name) : _plugin.write(key: _name, value: value);
  }

  /// В отчёт об ошибках — только какой секрет пропал и вид сбоя, раз за запуск.
  void _report(String what, String cause) {
    if (!_reported.add(_name)) return;
    FlutterError.reportError(FlutterErrorDetails(exception: StateError('secret $_name $what: $cause'), stack: StackTrace.current, library: 'secrets', silent: true));
  }
}

class MemoryKeyStore implements KeyStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String? value) async => this.value = value;
}

/// Настройки разбора по ключу ИИ. Самого ключа здесь нет: только есть ли он.
/// Где хранилище: в памяти устройства (обычная папка, переживает удаление приложения)
/// или внутри приложения (без разрешений, удаляется вместе с ним).
enum VaultMode { device, app }

/// Что открывается при запуске: главная, последняя открытая заметка или случайная.
enum StartScreen { home, last, random }

/// По какому дню подпись фото и ролика без названия: «Фото от 15 июля» — когда снято
/// или когда сохранено.
enum TitleDate { shot, saved }

/// Как открывается страница заметки: пустая — в правке, заполненная — для чтения (по
/// умолчанию, Саня 05.12.2026); всегда в правке; всегда для чтения (хозяин: «не зависимо
/// новая или нет»).
enum NoteOpenMode { empty, edit, read }

/// Как лежат заметки на главной: стикерами в две колонки, как на сайте (по умолчанию, хозяин
/// 06.12.2026: «так же как на сайте, на разном размере, как стикеры»); чатом с собой — новое
/// внизу у строки ввода; лентой по дням с осью, как было до 06.12.2026.
enum HomeLayout { stickers, chat, timeline }

/// Причина паузы разбора, когда ключ пропал с устройства. Остальные — имена `AiFailureKind`.
const lostKeyReason = 'key_lost';

class AiSettings {
  const AiSettings({
    this.baseUrl = defaultAiBaseUrl,
    this.sortModel = defaultSortModel,
    this.speechModel,
    this.aiFirst = false,
    this.hasKey = false,
    this.enabled = true,
    this.paused = false,
    this.pauseReason,
    this.retryAt,
    this.consentHost,
  });

  final String baseUrl;
  final String sortModel;

  /// Пусто — голосовые не расшифровываются.
  final String? speechModel;

  /// ИИ в приоритете: догадку угадывателя модель перепроверяет и может переложить.
  /// Ручное решение и правила остаются главнее. По умолчанию выключено: так дешевле.
  final bool aiFirst;
  final bool hasKey;

  /// Выключатель «Разбор ИИ»: выключенный не шлёт поставщику ни одного запроса,
  /// а ключ остаётся на месте. По умолчанию включён — ключ вставили, чтобы разбирал.
  final bool enabled;

  /// Ключ не принят или кончились деньги: очередь ждёт смены ключа.
  final bool paused;
  final String? pauseReason;

  /// Поставщик попросил подождать до этого времени (429).
  final DateTime? retryAt;

  /// Поставщик, которому человек разрешил отправлять заметки (адрес без пути).
  /// Правило Apple 5.1.2(i): согласие даётся конкретному поставщику, поэтому смена
  /// адреса просит его заново.
  final String? consentHost;

  /// Адрес, куда сейчас уйдут заметки: сервер и явный порт.
  String get host => aiHostOf(baseUrl);

  /// Заметки разрешено отправлять туда, куда смотрит нынешний адрес. Адресу без сервера
  /// согласия нет никогда.
  bool get consented => host.isNotEmpty && consentHost == host;

  /// Ключ вставлен и разбор включён, а разрешения нынешнему поставщику нет: надо спросить.
  bool get needsConsent => hasKey && enabled && !consented;

  /// Разбор идёт: ключ есть, разбор включён, поставщику разрешено и очередь не на паузе.
  bool get active => hasKey && enabled && consented && !paused;

  /// Ключ был, а в защищённом хранилище его больше нет: вставить заново может только человек.
  bool get keyLost => paused && pauseReason == lostKeyReason;

  /// Пауза, о которой надо сказать: человек разбор не выключал, а он стоит.
  bool get stalled => enabled && paused;

  /// Догадки угадывателя встают в очередь на перепроверку: «ИИ в приоритете» и разбор
  /// включён. Выключенный разбор их не копит, иначе включение отправило бы модели всё разом.
  bool get checkGuesses => aiFirst && enabled;

  /// Знакомый поставщик по адресу; свой адрес — null.
  AiProvider? get provider => providerOfUrl(baseUrl);

  /// У поставщика есть расшифровка голоса. Свой адрес — пусть решает человек.
  bool get canTranscribe => provider?.speech ?? true;
}

/// Настройки приложения: ключ ИИ, поставщик, модели, пауза очереди и язык.
class SettingsRepository {
  SettingsRepository(this._prefs, this._keys, {DateTime Function() clock = DateTime.now}) : _clock = clock; // ignore: prefer_initializing_formals

  final SharedPreferences _prefs;
  final KeyStore _keys;
  final DateTime Function() _clock;
  final _changes = StreamController<void>.broadcast();

  static const _baseUrl = 'ai_base_url';
  static const _sortModel = 'ai_sort_model';
  static const _speechModel = 'ai_speech_model';
  static const _aiFirst = 'ai_first';
  static const _hasKey = 'ai_has_key';
  static const _aiEnabled = 'ai_enabled';
  static const _paused = 'ai_paused';
  static const _pauseReason = 'ai_pause_reason';
  static const _retryAt = 'ai_retry_at';
  static const _consentHost = 'ai_consent_host';
  static const _language = 'language';
  static const _placeEnabled = 'place_enabled';
  static const _showAdult = 'show_adult';
  static const _crashReports = 'crash_reports';
  static const _vaultPath = 'vault_path';
  static const _vaultMode = 'vault_mode';
  static const _vaultAsked = 'vault_asked';

  /// Папка хранилища файлами; null — старая установка, хранилище ещё не перенесено.
  String? get vaultPath => _prefs.getString(_vaultPath);

  VaultMode get vaultMode => VaultMode.values.asNameMap()[_prefs.getString(_vaultMode)] ?? VaultMode.app;

  /// Человек уже выбрал место на экране первого запуска.
  bool get vaultAsked => _prefs.getBool(_vaultAsked) ?? false;

  Stream<String?> watchVaultPath() async* {
    yield vaultPath;
    yield* _changes.stream.map((_) => vaultPath).distinct();
  }

  Future<void> setVault(String path, VaultMode mode, {bool asked = true}) => _set(() async {
    await _prefs.setString(_vaultPath, path);
    await _prefs.setString(_vaultMode, mode.name);
    return _prefs.setBool(_vaultAsked, asked);
  });

  static const _vaultDb = 'vault_db';
  static const _knownVaults = 'known_vaults';

  /// Имя базы открытого хранилища. У установок до 13.11.2026 — прежняя `stowa`.
  String get vaultDb => _prefs.getString(_vaultDb) ?? 'stowa';

  List<known.KnownVault> get _stored => known.KnownVault.decodeList(_prefs.getString(_knownVaults));

  known.CurrentVault get _current => known.CurrentVault(path: vaultPath, mode: vaultMode, db: vaultDb);

  /// Хранилища для экрана: открытое первым, потом недавние.
  List<known.KnownVault> get vaults => known.knownVaults(_stored, current: _current);

  /// Список и база открытого — для экрана «Хранилище»; меняется при каждой правке настроек.
  Stream<known.VaultList> watchVaults() async* {
    yield (current: vaultDb, all: vaults);
    yield* _changes.stream.map((_) => (current: vaultDb, all: vaults));
  }

  /// Запись для папки: знакомая — она же, новая — со своей базой.
  Future<known.KnownVault> rememberVault(String path, VaultMode mode) async {
    final (list, entry) = known.rememberVault(_stored, path: path, mode: mode, newDb: 'stowa-${const Uuid().v4().substring(0, 8)}');
    await _set(() => _prefs.setString(_knownVaults, known.KnownVault.encodeList(list)));
    return entry;
  }

  /// Открыть [target]: уходящее запоминает [notesHere], всё пишется одним изменением.
  Future<void> openKnownVault(known.KnownVault target, {required int notesHere}) => _set(() async {
    final now = _clock();
    final list = known.touchVault(known.leaveVault(_stored, current: _current, notes: notesHere, now: now), db: target.db, now: now);
    await _prefs.setString(_knownVaults, known.KnownVault.encodeList(list));
    await _prefs.setString(_vaultPath, target.path);
    await _prefs.setString(_vaultMode, target.mode.name);
    await _prefs.setString(_vaultDb, target.db);
    return _prefs.setBool(_vaultAsked, true);
  });

  /// Убрать из списка: папка и база остаются.
  Future<void> forgetVault(String db) => _set(() => _prefs.setString(_knownVaults, known.KnownVault.encodeList(known.forgetVault(_stored, db: db))));

  /// «Отменить» после «Убрать из списка».
  Future<void> restoreVault(String db) => _set(() => _prefs.setString(_knownVaults, known.KnownVault.encodeList(known.touchVault(_stored, db: db, now: _clock()))));

  AiSettings get ai {
    final retry = _prefs.getInt(_retryAt);
    return AiSettings(
      baseUrl: _prefs.getString(_baseUrl) ?? defaultAiBaseUrl,
      sortModel: _prefs.getString(_sortModel) ?? defaultSortModel,
      speechModel: _prefs.getString(_speechModel),
      aiFirst: _prefs.getBool(_aiFirst) ?? false,
      hasKey: _prefs.getBool(_hasKey) ?? false,
      enabled: _prefs.getBool(_aiEnabled) ?? true,
      paused: _prefs.getBool(_paused) ?? false,
      pauseReason: _prefs.getString(_pauseReason),
      retryAt: retry == null ? null : DateTime.fromMillisecondsSinceEpoch(retry),
      consentHost: _prefs.getString(_consentHost),
    );
  }

  Stream<AiSettings> watchAi() async* {
    yield ai;
    yield* _changes.stream.map((_) => ai);
  }

  Future<String?> readKey() => _keys.read();

  /// Ключ для запроса к поставщику; null — запрос слать нельзя: разбор выключен, на паузе, не
  /// разрешён или ключа нет. Отметка «ключ задан» лежит отдельно от ключа, поэтому пропавший
  /// ключ ставит паузу [AiSettings.keyLost] — иначе настройки писали бы «Работает», а поручение
  /// отвечало «ИИ выключен» (хозяин 22.12.2026). Нашёлся — пауза снимается сама.
  Future<String?> keyForRequest() async {
    final now = ai;
    if (!now.active && !(now.keyLost && now.hasKey && now.enabled && now.consented)) return null;
    final String? key;
    try {
      key = await readKey();
    } on Object {
      // хранилище не ответило: сейчас ключа нет, но пропавшим его это не делает
      return null;
    }
    if (key == null) {
      if (!now.keyLost) await pause(lostKeyReason);
    } else if (now.keyLost) {
      await resume();
    }
    return key;
  }

  /// Перечитать с диска: фоновая очередь могла поставить паузу, пока приложение спало.
  Future<void> reload() => _set(_prefs.reload);

  /// Новый ключ снимает паузу: ошибку вызывал прежний. И включает разбор: ключ
  /// вставляют, чтобы разбирал. [enable] false — ключ лежит, разбор выключен:
  /// человек не разрешил отправлять заметки поставщику.
  Future<void> saveKey(String? key, {bool enable = true}) async {
    final cleaned = key?.trim();
    final value = cleaned == null || cleaned.isEmpty ? null : cleaned;
    await _keys.write(value);
    await _prefs.setBool(_hasKey, value != null);
    if (value != null) enable ? await _prefs.remove(_aiEnabled) : await _prefs.setBool(_aiEnabled, false);
    await _prefs.remove(_paused);
    await _prefs.remove(_pauseReason);
    await _prefs.remove(_retryAt);
    _changes.add(null);
  }

  Future<void> setBaseUrl(String url) => _set(() => _prefs.setString(_baseUrl, url.trim().isEmpty ? defaultAiBaseUrl : url.trim()));

  /// Сменить поставщика: модели прежнего у нового не найдутся, поэтому модель разбора —
  /// его по умолчанию (или [model] из живого списка), расшифровка выключается.
  /// Пауза снимается: её вызывал прежний поставщик.
  Future<void> setProvider(AiProvider provider, {String? model}) => _set(() async {
    await _prefs.setString(_baseUrl, provider.baseUrl);
    await _prefs.setString(_sortModel, model ?? provider.model);
    await _prefs.remove(_speechModel);
    await _prefs.remove(_paused);
    await _prefs.remove(_pauseReason);
    return _prefs.remove(_retryAt);
  });

  Future<void> setSortModel(String model) => _set(() => _prefs.setString(_sortModel, model));

  Future<void> setSpeechModel(String? model) => _set(() => model == null || model.isEmpty ? _prefs.remove(_speechModel) : _prefs.setString(_speechModel, model));

  Future<void> setAiFirst(bool on) => _set(() => _prefs.setBool(_aiFirst, on));

  /// Человек разрешил отправлять заметки поставщику с этим адресом; null — отозвал.
  Future<void> saveConsent(String? host) => _set(() => host == null ? _prefs.remove(_consentHost) : _prefs.setString(_consentHost, host));

  /// Выключатель «Разбор ИИ». Ключ, поставщик и модели не трогаются.
  Future<void> setAiEnabled(bool on) => _set(() => _prefs.setBool(_aiEnabled, on));

  Future<void> pause(String reason) => _set(() async {
    await _prefs.setBool(_paused, true);
    return _prefs.setString(_pauseReason, reason);
  });

  /// Снять паузу тем же ключом: человек пополнил счёт или поставщик снова принимает ключ.
  /// Не вышло — первый же запрос поставит паузу обратно.
  Future<void> resume() => _set(() async {
    await _prefs.remove(_paused);
    await _prefs.remove(_pauseReason);
    return _prefs.remove(_retryAt);
  });

  Future<void> retryAfter(DateTime at) => _set(() => _prefs.setInt(_retryAt, at.millisecondsSinceEpoch));

  /// Запоминать, где сохранена вещь. По умолчанию да: без этого нет карты.
  bool get placeEnabled => _prefs.getBool(_placeEnabled) ?? true;

  Stream<bool> watchPlaceEnabled() async* {
    yield placeEnabled;
    yield* _changes.stream.map((_) => placeEnabled).distinct();
  }

  Future<void> setPlaceEnabled(bool on) => _set(() => _prefs.setBool(_placeEnabled, on));

  /// Что и когда возвращать: виды, час вечера, тихие часы, день сводки.
  ReturnSettings get returns => ReturnSettings(
    watchLater: _prefs.getBool('return_watch_later') ?? true,
    onThisDay: _prefs.getBool('return_on_this_day') ?? true,
    week: _prefs.getBool('return_week') ?? true,
    shopping: _prefs.getBool('return_shopping') ?? true,
    evening: _prefs.getInt('return_evening') ?? 20 * 60,
    quietStart: _prefs.getInt('return_quiet_start') ?? 22 * 60,
    quietEnd: _prefs.getInt('return_quiet_end') ?? 8 * 60,
    weekDay: _prefs.getInt('return_week_day') ?? DateTime.sunday,
  );

  Stream<ReturnSettings> watchReturns() async* {
    yield returns;
    yield* _changes.stream.map((_) => returns).distinct();
  }

  Future<void> setReturns(ReturnSettings value) => _set(() async {
    await _prefs.setBool('return_watch_later', value.watchLater);
    await _prefs.setBool('return_on_this_day', value.onThisDay);
    await _prefs.setBool('return_week', value.week);
    await _prefs.setBool('return_shopping', value.shopping);
    await _prefs.setInt('return_evening', value.evening);
    await _prefs.setInt('return_quiet_start', value.quietStart);
    await _prefs.setInt('return_quiet_end', value.quietEnd);
    return _prefs.setInt('return_week_day', value.weekDay);
  });

  /// Карточка «Включить уведомления» на главной уже была: показывается один раз.
  bool get returnsAsked => _prefs.getBool('returns_asked') ?? false;

  Stream<bool> watchReturnsAsked() async* {
    yield returnsAsked;
    yield* _changes.stream.map((_) => returnsAsked).distinct();
  }

  Future<void> setReturnsAsked() => _set(() => _prefs.setBool('returns_asked', true));

  /// Показывать обложки и описания страниц 18+. Решает человек; по умолчанию нет — так
  /// хотят магазины. Скачивается всё в любом случае: включил — видно сразу.
  bool get showAdult => _prefs.getBool(_showAdult) ?? false;

  Stream<bool> watchShowAdult() async* {
    yield showAdult;
    yield* _changes.stream.map((_) => showAdult).distinct();
  }

  Future<void> setShowAdult(bool on) => _set(() => _prefs.setBool(_showAdult, on));

  /// Отправлять разработчику отчёты об ошибках: вид ошибки и место в коде, без заметок.
  /// То же имя читает Android в `CrashCatcher.kt`.
  bool get crashReports => _prefs.getBool(_crashReports) ?? true;

  Stream<bool> watchCrashReports() async* {
    yield crashReports;
    yield* _changes.stream.map((_) => crashReports).distinct();
  }

  Future<void> setCrashReports(bool on) => _set(() => _prefs.setBool(_crashReports, on));

  /// Когда в последний раз сохраняли резервную копию и до какого времени человек попросил
  /// о ней не напоминать. Нужно браузеру: заметки там лежат только в нём.
  ({DateTime? lastCopy, DateTime? snoozedUntil}) get copyReminder =>
      (lastCopy: DateTime.tryParse(_prefs.getString('copy_at') ?? ''), snoozedUntil: DateTime.tryParse(_prefs.getString('copy_snooze') ?? ''));

  Stream<({DateTime? lastCopy, DateTime? snoozedUntil})> watchCopyReminder() async* {
    yield copyReminder;
    yield* _changes.stream.map((_) => copyReminder).distinct();
  }

  /// Копию сохранили: отсчёт заново, отложенное напоминание снимается.
  Future<void> copySaved(DateTime at) => _set(() async {
    await _prefs.setString('copy_at', at.toIso8601String());
    return _prefs.remove('copy_snooze');
  });

  /// «Позже»: не напоминать о копии до [until].
  Future<void> snoozeCopy(DateTime until) => _set(() => _prefs.setString('copy_snooze', until.toIso8601String()));

  /// Скачивать картинки статей по Wi-Fi. По умолчанию нет: картинки весят в десятки раз больше текста.
  bool get articleImages => _prefs.getBool('article_images') ?? false;

  Stream<bool> watchArticleImages() async* {
    yield articleImages;
    yield* _changes.stream.map((_) => articleImages).distinct();
  }

  Future<void> setArticleImages(bool on) => _set(() => _prefs.setBool('article_images', on));

  /// Предложения папки, на которые ответили («Не надо» или «Сделать»): «site:habr.com», «kind:screenshot».
  Set<String> get dismissedSuggestions => (_prefs.getStringList('folder_suggest_dismissed') ?? const []).toSet();

  Stream<Set<String>> watchDismissedSuggestions() async* {
    yield dismissedSuggestions;
    yield* _changes.stream.map((_) => dismissedSuggestions).distinct((a, b) => a.length == b.length && a.containsAll(b));
  }

  Future<void> dismissSuggestion(String key) => _set(() => _prefs.setStringList('folder_suggest_dismissed', [...dismissedSuggestions, key]));

  /// Конец рабочего дня для «после работы», в минутах от полуночи. По умолчанию 18:00.
  int get workEnd => _prefs.getInt('work_end') ?? defaultWorkEnd;

  Stream<int> watchWorkEnd() async* {
    yield workEnd;
    yield* _changes.stream.map((_) => workEnd).distinct();
  }

  Future<void> setWorkEnd(int minutes) => _set(() => _prefs.setInt('work_end', minutes));

  /// За сколько минут напоминать о событии с часом («стрижка в 12»), по умолчанию за час и в срок.
  List<int> get remindLeads => switch (_prefs.getString('remind_leads')) {
    final packed? => unpackLeads(packed),
    null => defaultLeads,
  };

  Stream<List<int>> watchRemindLeads() async* {
    yield remindLeads;
    yield* _changes.stream.map((_) => remindLeads).distinct((a, b) => a.join(',') == b.join(','));
  }

  Future<void> setRemindLeads(List<int> leads) => _set(() => _prefs.setString('remind_leads', sortedLeads(leads).join(',')));

  /// Подпись фото и ролика — по дню съёмки (по умолчанию) или сохранения.
  TitleDate get titleDate => TitleDate.values.asNameMap()[_prefs.getString('title_date')] ?? TitleDate.shot;

  Stream<TitleDate> watchTitleDate() async* {
    yield titleDate;
    yield* _changes.stream.map((_) => titleDate).distinct();
  }

  Future<void> setTitleDate(TitleDate value) => _set(() => _prefs.setString('title_date', value.name));

  /// Enter на клавиатуре строки отправляет заметку («Закинуть»). По умолчанию нет: Enter
  /// ставит новую строку, а отправляет кнопка «Закинуть» (хозяин, 16.11.2026).
  bool get enterSends => _prefs.getBool('enter_sends') ?? false;

  Stream<bool> watchEnterSends() async* {
    yield enterSends;
    yield* _changes.stream.map((_) => enterSends).distinct();
  }

  Future<void> setEnterSends(bool value) => _set(() => _prefs.setBool('enter_sends', value));

  NoteOpenMode get noteOpenMode => NoteOpenMode.values.asNameMap()[_prefs.getString('note_open_mode')] ?? NoteOpenMode.empty;

  Stream<NoteOpenMode> watchNoteOpenMode() async* {
    yield noteOpenMode;
    yield* _changes.stream.map((_) => noteOpenMode).distinct();
  }

  Future<void> setNoteOpenMode(NoteOpenMode value) => _set(() => _prefs.setString('note_open_mode', value.name));

  /// Листание заметок свайпом наоборот. По умолчанию палец справа налево — прошлая заметка,
  /// слева направо — следующая; включено — стороны меняются местами.
  bool get noteSwipeReversed => _prefs.getBool('note_swipe_reversed') ?? false;

  Stream<bool> watchNoteSwipeReversed() async* {
    yield noteSwipeReversed;
    yield* _changes.stream.map((_) => noteSwipeReversed).distinct();
  }

  Future<void> setNoteSwipeReversed(bool value) => _set(() => _prefs.setBool('note_swipe_reversed', value));

  HomeLayout get homeLayout => HomeLayout.values.asNameMap()[_prefs.getString('home_layout')] ?? HomeLayout.stickers;

  Stream<HomeLayout> watchHomeLayout() async* {
    yield homeLayout;
    yield* _changes.stream.map((_) => homeLayout).distinct();
  }

  Future<void> setHomeLayout(HomeLayout value) => _set(() => _prefs.setString('home_layout', value.name));

  /// Подписи под заметками в чате: куда Stowa положила заметку. По умолчанию видны.
  bool get chatReplies => _prefs.getBool('chat_replies') ?? true;

  Stream<bool> watchChatReplies() async* {
    yield chatReplies;
    yield* _changes.stream.map((_) => chatReplies).distinct();
  }

  Future<void> setChatReplies(bool value) => _set(() => _prefs.setBool('chat_replies', value));

  /// Верх главной свёрнут: шапки, папок, полосы дней и тегов не видно, остаются напоминания
  /// и закреплённые. Помнится между запусками.
  bool get homeTopFolded => _prefs.getBool('home_top_folded') ?? false;

  Stream<bool> watchHomeTopFolded() async* {
    yield homeTopFolded;
    yield* _changes.stream.map((_) => homeTopFolded).distinct();
  }

  Future<void> setHomeTopFolded(bool value) => _set(() => _prefs.setBool('home_top_folded', value));

  /// Сообщения «сохранил», «переложил», «закрепил» после действий. По умолчанию их нет
  /// (27.12.2026); ошибки и то, что иначе не вернуть, показываются всегда.
  bool get actionToasts => _prefs.getBool('action_toasts') ?? false;

  Stream<bool> watchActionToasts() async* {
    yield actionToasts;
    yield* _changes.stream.map((_) => actionToasts).distinct();
  }

  Future<void> setActionToasts(bool value) => _set(() => _prefs.setBool('action_toasts', value));

  /// Удалённое лежит в корзине 30 дней. Выключено — заметка стирается сразу, с вопросом.
  bool get trashOn => _prefs.getBool('trash_on') ?? true;

  Stream<bool> watchTrashOn() async* {
    yield trashOn;
    yield* _changes.stream.map((_) => trashOn).distinct();
  }

  Future<void> setTrashOn(bool value) => _set(() => _prefs.setBool('trash_on', value));

  /// Карточки холста встают на точки сетки (хозяин 22.11: «привязка к сетке»). По умолчанию
  /// включено, как в Obsidian; выключает кнопка в столбике холста, Alt — свободно на время.
  bool get canvasSnap => _prefs.getBool('canvas_snap') ?? true;

  Stream<bool> watchCanvasSnap() async* {
    yield canvasSnap;
    yield* _changes.stream.map((_) => canvasSnap).distinct();
  }

  Future<void> setCanvasSnap(bool value) => _set(() => _prefs.setBool('canvas_snap', value));

  /// Крестик закрытия у вкладки рабочего пространства — слева от названия; по умолчанию справа.
  bool get tabCloseLeft => _prefs.getBool('tab_close_left') ?? false;

  Stream<bool> watchTabCloseLeft() async* {
    yield tabCloseLeft;
    yield* _changes.stream.map((_) => tabCloseLeft).distinct();
  }

  Future<void> setTabCloseLeft(bool value) => _set(() => _prefs.setBool('tab_close_left', value));

  /// Что открывать при запуске. По умолчанию главная.
  StartScreen get startScreen => StartScreen.values.asNameMap()[_prefs.getString('start_screen')] ?? StartScreen.home;

  Stream<StartScreen> watchStartScreen() async* {
    yield startScreen;
    yield* _changes.stream.map((_) => startScreen).distinct();
  }

  Future<void> setStartScreen(StartScreen value) => _set(() => _prefs.setString('start_screen', value.name));

  /// Оформление: режим темы, цвет, насыщенность, обои, AMOLED. Живёт на телефоне.
  Appearance get appearance {
    final seed = _prefs.getInt('appearance_seed');
    return Appearance(
      choice: ThemeChoice.values.asNameMap()[_prefs.getString('appearance_choice')] ?? ThemeChoice.dark,
      seed: seed,
      vibrant: _prefs.getBool('appearance_vibrant') ?? true,
      wallpaper: _prefs.getBool('appearance_wallpaper') ?? false,
      amoled: _prefs.getBool('appearance_amoled') ?? false,
      darkFrom: _prefs.getInt('appearance_dark_from') ?? Appearance.defaultDarkFrom,
      lightFrom: _prefs.getInt('appearance_light_from') ?? Appearance.defaultLightFrom,
    );
  }

  Stream<Appearance> watchAppearance() async* {
    yield appearance;
    yield* _changes.stream.map((_) => appearance).distinct();
  }

  Future<void> setAppearance(Appearance value) => _set(() async {
    await _prefs.setString('appearance_choice', value.choice.name);
    final seed = value.seed;
    if (seed == null) {
      await _prefs.remove('appearance_seed');
    } else {
      await _prefs.setInt('appearance_seed', seed);
    }
    await _prefs.setBool('appearance_vibrant', value.vibrant);
    await _prefs.setBool('appearance_wallpaper', value.wallpaper);
    await _prefs.setInt('appearance_dark_from', value.darkFrom);
    await _prefs.setInt('appearance_light_from', value.lightFrom);
    return _prefs.setBool('appearance_amoled', value.amoled);
  });

  /// Своё фото на фоне главной и папок. Живёт на устройстве, как тема; у заметок фон свой.
  Backdrop get backdrop => Backdrop(
    photo: _prefs.getString('backdrop_photo'),
    dim: _prefs.getInt('backdrop_dim') ?? Backdrop.defaultDim,
    blur: _prefs.getInt('backdrop_blur') ?? 0,
  );

  Stream<Backdrop> watchBackdrop() async* {
    yield backdrop;
    yield* _changes.stream.map((_) => backdrop).distinct();
  }

  Future<void> setBackdrop(Backdrop value) => _set(() async {
    final photo = value.photo;
    if (photo == null) {
      await _prefs.remove('backdrop_photo');
    } else {
      await _prefs.setString('backdrop_photo', photo);
    }
    await _prefs.setInt('backdrop_dim', value.dim);
    return _prefs.setInt('backdrop_blur', value.blur);
  });

  /// «Под рукой»: корешки у края поверх других приложений.
  EdgeSettings get edge => EdgeSettings.fromPrefs({for (final key in EdgeSettings.keys) key: _prefs.get(key)});

  Stream<EdgeSettings> watchEdge() async* {
    yield edge;
    yield* _changes.stream.map((_) => edge).distinct();
  }

  Future<void> setEdge(EdgeSettings settings) => _set(() async {
    for (final MapEntry(:key, value: stored) in settings.toPrefs().entries) {
      switch (stored) {
        case final bool on:
          await _prefs.setBool(key, on);
        case final int number:
          await _prefs.setInt(key, number);
        case final String text:
          await _prefs.setString(key, text);
      }
    }
    return null;
  });

  /// Язык, выбранный руками. Пусто — язык устройства.
  AppLanguage? get language => switch (_prefs.getString(_language)) {
    final code? => AppLanguage.values.where((language) => language.code == code).firstOrNull,
    null => null,
  };

  Stream<AppLanguage?> watchLanguage() async* {
    yield language;
    yield* _changes.stream.map((_) => language).distinct();
  }

  Future<void> setLanguage(AppLanguage? language) => _set(() => language == null ? _prefs.remove(_language) : _prefs.setString(_language, language.code));

  Future<void> _set(Future<Object?> Function() write) async {
    await write();
    _changes.add(null);
  }
}
