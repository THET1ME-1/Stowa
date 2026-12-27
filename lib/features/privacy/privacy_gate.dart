import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/platform.dart' show isIOS;
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/privacy/privacy_service.dart' show PrivacyLock;
import 'code_entry.dart';
import 'privacy_flows.dart';

/// Замок поверх всего приложения. При запуске и после ухода из приложения дольше
/// выбранного времени просит код или отпечаток; там же закрывает скрытое. В списке
/// недавних приложений вместо содержимого — заставка.
class PrivacyGate extends ConsumerStatefulWidget {
  const PrivacyGate({super.key, required this.child});

  final Widget child;

  /// Ждёт, пока приложение вернётся на экран и замок откроют; без замка возвращается сразу.
  static Future<void> unlocked(BuildContext context) =>
      context.findAncestorStateOfType<_PrivacyGateState>()?._whenOpen() ?? Future.value();

  @override
  ConsumerState<PrivacyGate> createState() => _PrivacyGateState();
}

class _PrivacyGateState extends ConsumerState<PrivacyGate> with WidgetsBindingObserver {
  // замок прочитан в main до первого кадра: запираем сразу
  late bool _locked = ref.read(startLockProvider)?.appLock ?? false;
  bool _covered = false;
  DateTime? _leftAt;
  Timer? _timer;

  /// Приложение само открыло окно ради результата (выбор файла, папки, фото): это не уход.
  bool _ownWindow = false;

  /// Те, кто ждёт открытого замка, чтобы показать своё поверх приложения.
  Completer<void>? _opened;

  static const _window = MethodChannel('stowa/window');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _window.setMethodCallHandler((call) async {
      if (call.method == 'ownWindow') _ownWindow = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // пока замок читается с диска, верен прочитанный в main
  PrivacyLock? get _lock => ref.read(privacyLockProvider).value ?? ref.read(startLockProvider);

  bool get _guarding => (_lock?.appLock ?? false) || ref.read(privacyServiceProvider).isOpen;

  Duration get _delay => _lock?.closeAfter ?? const Duration(minutes: 1);

  // до первого события система состояние не называет: приложение на экране
  bool get _onScreen => (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) == AppLifecycleState.resumed;

  // свёрнутое приложение замок ещё может запереть на возврате: ждём и его
  Future<void> _whenOpen() => _onScreen && !_locked ? Future.value() : (_opened ??= Completer<void>()).future;

  void _release() {
    if (_locked || !_onScreen) return;
    _opened?.complete();
    _opened = null;
  }

  void _setLocked(bool locked) {
    setState(() => _locked = locked);
    _release();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // своё окно отпечатка уводит приложение в фон: это не уход
    if (ref.read(privacyBusyProvider)) {
      if (state == AppLifecycleState.resumed) _release();
      return;
    }
    switch (state) {
      case AppLifecycleState.inactive:
        if (_guarding) setState(() => _covered = true);
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        if (!_guarding) return;
        setState(() => _covered = true);
        // своё окно выбора: заставка в недавних есть, а время до замка не идёт
        if (_leftAt != null || _ownWindow) return;
        _leftAt = DateTime.now();
        _timer?.cancel();
        _timer = Timer(_delay, _expire);
      case AppLifecycleState.resumed:
        _timer?.cancel();
        _ownWindow = false;
        final left = _leftAt;
        _leftAt = null;
        if (left != null && DateTime.now().difference(left) >= _delay) _expire();
        setState(() => _covered = false);
        _release();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _expire() {
    _timer?.cancel();
    ref.read(privacyServiceProvider).close().ignore();
    if ((_lock?.appLock ?? false) && mounted) _setLocked(true);
  }

  /// Что уже сказали iPhone о заставке ([_tellGuard]).
  bool? _toldGuard;

  /// iPhone снимает экран для переключателя приложений раньше, чем Flutter дорисует заставку:
  /// прятать экран там должен Swift (SceneDelegate), и знать, нужно ли, ему надо заранее.
  void _tellGuard() {
    if (!isIOS) return;
    final guarding = _guarding;
    if (guarding == _toldGuard) return;
    _toldGuard = guarding;
    _window.invokeMethod<void>('guard', guarding).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    // замок включили в настройках — сейчас не запираем, только при следующем уходе
    ref.listen(privacyLockProvider, (previous, next) {
      if (next.value?.appLock != true && _locked) _setLocked(false);
      _tellGuard();
    });
    // открыли или закрыли скрытые папки
    ref.listen(hiddenOpenProvider, (previous, next) => _tellGuard());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tellGuard());
    return Stack(
      children: [
        widget.child,
        // ключи обязательны: без них заставка, вставая перед экраном кода, занимала его место, и
        // тот на каждую потерю фокуса заводился заново — стирал набранные цифры и снова просил
        // палец (тестировщик 27.12.2026: «всё время отпечаток просил, вот почему мигает»)
        if (_covered) const Positioned.fill(key: ValueKey('privacy-cover'), child: _Cover()),
        if (_locked) Positioned.fill(key: const ValueKey('privacy-lock'), child: _LockScreen(onUnlocked: () => _setLocked(false))),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Tokens.background,
    child: Center(child: Icon(symbolIcon('lock'), size: 40, color: Tokens.muted)),
  );
}

class _LockScreen extends ConsumerStatefulWidget {
  const _LockScreen({required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> with WidgetsBindingObserver {
  DateTime? _waitUntil;

  /// Приложение свёрнуто: палец спросится на возврате. Окно поверх (полка «Под рукой», шторка)
  /// отнимает только фокус — ради него второй раз не спрашиваем.
  bool _away = false;

  /// «Забыл код» спрашивает здесь же: над навигатором листам снизу не открыться.
  bool _forgetting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // палец спрашивается сам, как только замок встал. Замок мог встать, пока приложение
    // свёрнуто: окно датчика там не откроется, спросим на возврате
    final state = WidgetsBinding.instance.lifecycleState;
    _away = state == AppLifecycleState.hidden || state == AppLifecycleState.paused;
    if (!_away) WidgetsBinding.instance.addPostFrameCallback((_) => _fingerprint());
    ref.read(privacyServiceProvider).waitUntil().then((until) {
      if (mounted) setState(() => _waitUntil = until);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // окно датчика само уводит приложение в фон — это не уход
    if (ref.read(privacyBusyProvider)) return;
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) _away = true;
    if (state != AppLifecycleState.resumed || !_away) return;
    _away = false;
    _fingerprint().ignore();
  }

  Future<void> _fingerprint() async {
    // запрос уже на экране: второй поверх него система отклонила бы
    if (!mounted || ref.read(privacyBusyProvider)) return;
    if (!(ref.read(fingerprintOnProvider).value ?? await ref.read(privacyServiceProvider).hasFingerprintKey())) return;
    if (!mounted) return;
    if (await askFingerprint(ref, L.of(context).lockReason)) widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final fingerprint = ref.watch(fingerprintOnProvider).value ?? false;
    final privacy = ref.read(privacyServiceProvider);
    final text = Theme.of(context).textTheme;
    return Material(
      color: Tokens.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: Space.screen + 8),
            child: _forgetting
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.codeForgetTitle, style: text.titleLarge),
                      const SizedBox(height: 8),
                      Text(l.codeForgetText, style: text.bodyMedium!.copyWith(color: Tokens.muted, height: 1.4)),
                      const SizedBox(height: 20),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Tokens.error, foregroundColor: Tokens.onError, minimumSize: const Size.fromHeight(52)),
                        onPressed: () async {
                          await privacy.forget();
                          widget.onUnlocked();
                        },
                        child: Text(l.codeForgetAction),
                      ),
                      const SizedBox(height: 8),
                      TextButton(onPressed: () => setState(() => _forgetting = false), child: Text(l.cancel)),
                    ],
                  )
                : CodeEntry(
                    title: l.lockTitle,
                    waitUntil: _waitUntil,
                    onFingerprint: fingerprint ? _fingerprint : null,
                    onSubmit: (code) async {
                      if (await privacy.checkCode(code) != null) {
                        widget.onUnlocked();
                        return null;
                      }
                      final until = await privacy.waitUntil();
                      if (mounted) setState(() => _waitUntil = until);
                      return until == null ? l.codeWrong : l.codeWait(until.difference(DateTime.now()).inSeconds + 1);
                    },
                    footer: TextButton(onPressed: () => setState(() => _forgetting = true), child: Text(l.codeForgot)),
                  ),
          ),
        ),
      ),
    );
  }
}
