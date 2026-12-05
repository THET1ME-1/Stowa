/// Где открыт вход в Stowa Sync (хозяин 05.12.2026: «у нас есть менеджер устройств?»):
/// каждое устройство с его именем и тем, когда было в сети; выход на выбранном и на всех,
/// кроме этого. Вход, которым не пользовались полгода, сервер гасит сам.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/sheet_options.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sync/sync_http.dart' show SyncDevice;
import 'settings_blocks.dart';

Route<void> syncDevicesRoute() => settingsPageRoute(const SyncDevicesScreen());

/// Значок по имени, которое устройство дало себе при входе.
String deviceIcon(String name) {
  final lower = name.toLowerCase();
  if (RegExp(r'chrome|safari|firefox|edge|opera|vivaldi|браузер').hasMatch(lower)) return 'language';
  if (lower.contains('ipad') || lower.contains('tablet')) return 'tablet_mac';
  if (RegExp(r'ubuntu|linux|windows|macos|mac os|fedora|debian').hasMatch(lower)) return 'computer';
  return 'smartphone';
}

class SyncDevicesScreen extends ConsumerStatefulWidget {
  const SyncDevicesScreen({super.key});

  @override
  ConsumerState<SyncDevicesScreen> createState() => _SyncDevicesScreenState();
}

class _SyncDevicesScreenState extends ConsumerState<SyncDevicesScreen> {
  List<SyncDevice>? _devices;
  var _failed = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _load().ignore();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final devices = await ref.read(syncServiceProvider).devices();
      if (!mounted) return;
      // вход погашен с другого устройства — здесь его больше нет, экран уходит
      if (devices == null) return Navigator.of(context).maybePop().ignore();
      setState(() => _devices = devices);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _device(SyncDevice device) async {
    if (device.current || _busy) return;
    final l = L.of(context);
    final yes = await showOptionsSheet<bool>(
      context,
      title: device.name.isEmpty ? l.syncDeviceUnnamed : device.name,
      options: [SheetChoice(value: true, title: l.syncDeviceSignOut, subtitle: l.syncDevicesRelogin, icon: 'logout', danger: true)],
    );
    if (yes != true || !mounted) return;
    await _act(() => ref.read(syncServiceProvider).signOutDevice(device.id));
  }

  Future<void> _others() async {
    if (_busy) return;
    final l = L.of(context);
    final yes = await showOptionsSheet<bool>(
      context,
      options: [SheetChoice(value: true, title: l.syncDevicesSignOutOthers, subtitle: l.syncDevicesRelogin, icon: 'logout', danger: true)],
    );
    if (yes != true || !mounted) return;
    await _act(() => ref.read(syncServiceProvider).signOutOthers());
  }

  // выход — на сервере, затем список сверяется заново: что там, то и на экране
  Future<void> _act(Future<Object?> Function() call) async {
    setState(() => _busy = true);
    try {
      await call();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final devices = _devices;
    final tint = settingsTint('teal');
    final others = devices?.where((device) => !device.current).length ?? 0;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator.adaptive(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.screen, 6, Space.screen, 40),
            children: [
              SettingsHeader(l.syncDevices),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(l.syncDevicesHint, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
              ),
              const SizedBox(height: 18),
              if (_failed)
                Row(
                  children: [
                    Icon(symbolIcon('cloud_off'), size: 16, color: Tokens.muted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.shareLinkOffline, style: text.bodySmall!.copyWith(color: Tokens.muted))),
                    TextButton(onPressed: _load, child: Text(l.shareLinkRetry)),
                  ],
                )
              else if (devices == null)
                const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: CircularProgressIndicator.adaptive()))
              else ...[
                SettingsGroup(
                  tint: tint,
                  children: [
                    for (final device in devices)
                      SettingsRow(
                        key: ValueKey('sync-device-${device.id}'),
                        icon: deviceIcon(device.name),
                        title: device.name.isEmpty ? l.syncDeviceUnnamed : device.name,
                        value: device.current ? l.syncDeviceThis : l.syncDeviceSeen(DateFormat.yMMMMd(l.localeName).format(device.lastSeen.toLocal())),
                        onTap: device.current ? null : () => _device(device),
                      ),
                  ],
                ),
                if (others > 0) ...[
                  const SizedBox(height: 16),
                  SettingsGroup(
                    tint: settingsTint('rose'),
                    children: [SettingsRow(key: const ValueKey('sync-devices-others'), icon: 'logout', title: l.syncDevicesSignOutOthers, onTap: _busy ? null : _others)],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
