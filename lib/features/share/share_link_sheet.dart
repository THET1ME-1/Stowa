/// Лист «По ссылке» для заметки и папки: найти прежнюю ссылку или создать, показать адрес,
/// QR-код и сколько раз открыли; скопировать, отправить, снять.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desk_mode.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sync/share_api.dart';
import '../../services/sync/share_packer.dart' show BundleTooLarge;
import '../../services/sync/share_service.dart';
import '../settings/sync_screen.dart' show syncRoute;
import '../subscription/paywall_screen.dart' show paywallRoute;

/// Отдаёт true, если ссылку сняли из листа.
Future<bool> showShareLinkSheet(BuildContext context, ShareTarget target, {required String title}) async =>
    await showStowaSheet<bool>(context, maxHeightFactor: null, builder: (sheet) => ShareLinkSheet(target: target, title: title)) ?? false;

/// Снять ссылку с «Отменить»: сервер её стирает, только когда плашка ушла без отмены.
void removeShareLink(ScaffoldMessengerState messenger, L l, ShareService service, String id, {VoidCallback? onUndo, VoidCallback? onGone}) {
  var undone = false;
  Haptics.delete().ignore();
  showUndo(messenger, message: l.shareLinkRemoved, label: l.undo, onUndo: () {
    undone = true;
    onUndo?.call();
  });
  Timer(const Duration(seconds: 5), () {
    if (undone) return;
    service.remove(id).then((_) => onGone?.call(), onError: (Object _) {
      onUndo?.call();
      showNote(messenger, l.shareLinkOffline);
    });
  });
}

enum _Stage { waiting, choose, creating, ready, denied, subscription, blocked, failed }

class ShareLinkSheet extends ConsumerStatefulWidget {
  const ShareLinkSheet({super.key, required this.target, required this.title});

  final ShareTarget target;
  final String title;

  @override
  ConsumerState<ShareLinkSheet> createState() => _ShareLinkSheetState();
}

class _ShareLinkSheetState extends ConsumerState<ShareLinkSheet> {
  var _stage = _Stage.waiting;
  ShareAccess? _access;
  ShareLink? _link;
  int _skipped = 0;

  /// Срок новой ссылки; при продлении — какой срок сейчас ставится или только что поставлен.
  var _days = shareDefaultDays;
  int? _extending;
  int? _extended;
  Timer? _extendedTimer;
  ShareBlock? _block;
  ShareFailure? _failure;
  var _copied = false;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    // Riverpod 3 ставит на паузу провайдер без слушателей: лист слушает доступ, пока открыт
    ref.listenManual(shareAccessProvider, (previous, next) {
      final access = next.value;
      if (access != null && _access == null) {
        _access = access;
        _open().ignore();
      }
      if (next.hasError && _access == null) _fail(ShareFailure.offline);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _extendedTimer?.cancel();
    super.dispose();
  }

  Future<void> _extend(int days) async {
    if (_extending != null) return;
    setState(() => _extending = days);
    try {
      final link = await _access!.service!.extend(_link!, days);
      if (!mounted) return;
      _extendedTimer?.cancel();
      setState(() {
        _link = link;
        _extending = null;
        _extended = days;
      });
      _extendedTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _extended = null);
      });
    } on ShareError catch (error) {
      if (!mounted) return;
      setState(() => _extending = null);
      _fail(error.failure);
    }
  }

  void _fail(ShareFailure failure) {
    if (!mounted) return;
    setState(() {
      _stage = _Stage.failed;
      _failure = failure;
    });
  }

  Future<void> _open() async {
    final access = _access!;
    final service = access.service;
    if (service == null) {
      setState(() => _stage = _Stage.denied);
      return;
    }
    setState(() => _stage = _Stage.waiting);
    try {
      final link = await service.find(widget.target);
      if (!mounted) return;
      if (link != null) {
        setState(() {
          _stage = _Stage.ready;
          _link = link;
        });
      } else if (!access.canCreate) {
        setState(() => _stage = _Stage.subscription);
      } else {
        setState(() => _stage = _Stage.choose);
      }
    } on ShareError catch (error) {
      _fail(error.failure);
    }
  }

  Future<void> _create(ShareService service) async {
    setState(() => _stage = _Stage.creating);
    try {
      final created = await service.create(widget.target, days: _days);
      if (!mounted) return;
      setState(() {
        _stage = _Stage.ready;
        _link = created.link;
        _skipped = created.skipped;
      });
    } on ShareBlocked catch (blocked) {
      if (!mounted) return;
      setState(() {
        _stage = _Stage.blocked;
        _block = blocked.reason;
      });
    } on ShareError catch (error) {
      _fail(error.failure);
    } on BundleTooLarge {
      _fail(ShareFailure.tooLarge);
    } catch (_) {
      _fail(ShareFailure.server);
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _link!.url));
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _send(BuildContext button) async {
    final box = button.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      uri: Uri.parse(_link!.url),
      subject: widget.title,
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  void _remove() {
    final messenger = ScaffoldMessenger.of(context);
    removeShareLink(messenger, L.of(context), _access!.service!, _link!.id);
    Navigator.pop(context, true);
  }

  void _go(Route<void> route) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final folder = widget.target is FolderTarget;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(symbolIcon(folder ? 'folder' : 'description', filled: true), size: 22, color: Tokens.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(child: Text(widget.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 6),
          Text(folder ? l.shareLinkFolderHint : l.shareLinkNoteHint, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 18),
          ...switch (_stage) {
            _Stage.waiting || _Stage.creating => [_Progress(_stage == _Stage.creating ? l.shareLinkCreating : null)],
            _Stage.choose => [
              Text(l.shareLinkTerm, style: text.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant)),
              const SizedBox(height: 10),
              _TermPills(selected: _days, onTap: (days) => setState(() => _days = days)),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('share-link-create'),
                onPressed: () => _create(_access!.service!),
                icon: Icon(symbolIcon('link'), size: 20),
                label: Text(l.shareLinkCreate),
              ),
            ],
            _Stage.ready => _ready(l, text),
            _Stage.denied => _say(
              _access?.denied == ShareDenied.otherVault ? l.shareLinkOtherVault : l.shareLinkSignIn,
              action: l.shareLinkOpenSync,
              onTap: () => _go(syncRoute()),
            ),
            _Stage.subscription => _say(l.shareLinkNeedSubscription, action: l.subBuy, onTap: () => _go(paywallRoute())),
            _Stage.blocked => _say(switch (_block) {
              ShareBlock.hidden => l.shareLinkHidden,
              ShareBlock.document => l.shareLinkDocument,
              _ => l.shareLinkGone,
            }),
            _Stage.failed => _say(
              switch (_failure) {
                ShareFailure.offline => l.shareLinkOffline,
                ShareFailure.limit => l.shareLinkLimit,
                ShareFailure.tooLarge => l.shareLinkTooLarge,
                ShareFailure.noSubscription => l.shareLinkNeedSubscription,
                ShareFailure.signedOut => l.shareLinkSignIn,
                _ => l.shareLinkFailed,
              },
              action: switch (_failure) {
                ShareFailure.offline || ShareFailure.server || null => l.shareLinkRetry,
                ShareFailure.noSubscription => l.subBuy,
                ShareFailure.signedOut => l.shareLinkOpenSync,
                _ => null,
              },
              onTap: switch (_failure) {
                ShareFailure.noSubscription => () => _go(paywallRoute()),
                ShareFailure.signedOut => () => _go(syncRoute()),
                _ => () => _open().ignore(),
              },
            ),
          },
        ],
      ),
    );
  }

  List<Widget> _say(String message, {String? action, VoidCallback? onTap}) => [
    Text(message, style: Theme.of(context).textTheme.bodyLarge!.copyWith(height: 1.4)),
    if (action != null) ...[
      const SizedBox(height: 16),
      FilledButton(key: const ValueKey('share-link-action'), onPressed: onTap, child: Text(action)),
    ],
  ];

  List<Widget> _ready(L l, TextTheme text) {
    final link = _link!;
    return [
      Container(
        key: const ValueKey('share-link-url'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.card)),
        child: SelectableText(link.url, maxLines: 2, style: text.bodyMedium!.copyWith(color: Tokens.onSurface, height: 1.35)),
      ),
      const SizedBox(height: 12),
      Center(
        child: Semantics(
          label: l.shareLinkQr,
          image: true,
          child: Container(
            padding: const EdgeInsets.all(12),
            // тёмные точки на белом читает любая камера, в тёмной теме тоже
            decoration: BoxDecoration(color: const Color(0xFFFFFFFF), borderRadius: BorderRadius.circular(Radii.card)),
            child: QrImageView(
              data: link.url,
              size: 168,
              padding: EdgeInsets.zero,
              backgroundColor: const Color(0xFFFFFFFF),
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF141517)),
              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF141517)),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        '${l.shareLinkViews(link.info.views)} · ${l.shareLinkUntil(shareLinkDate(context, link.info.expiresAt))}',
        textAlign: TextAlign.center,
        style: text.bodySmall!.copyWith(color: Tokens.muted),
      ),
      const SizedBox(height: 12),
      Text(l.shareLinkExtend, style: text.bodySmall!.copyWith(color: Tokens.onSurfaceVariant)),
      const SizedBox(height: 6),
      _TermPills(selected: _extended, busy: _extending, onTap: _extend),
      if (_skipped > 0) ...[
        const SizedBox(height: 8),
        Text(l.shareLinkSkipped(_skipped), textAlign: TextAlign.center, style: text.bodySmall!.copyWith(color: Tokens.onSurfaceVariant, height: 1.4)),
      ],
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              key: const ValueKey('share-link-copy'),
              onPressed: _copy,
              icon: Icon(symbolIcon(_copied ? 'check' : 'content_copy'), size: 20),
              label: Text(_copied ? l.shareLinkCopied : l.shareLinkCopy, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Builder(
              builder: (button) => FilledButton.tonalIcon(
                key: const ValueKey('share-link-send'),
                onPressed: () => _send(button),
                icon: Icon(symbolIcon('send'), size: 20),
                label: Text(l.shareLinkSend, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      TextButton.icon(
        key: const ValueKey('share-link-remove'),
        onPressed: _remove,
        style: TextButton.styleFrom(foregroundColor: Tokens.error),
        icon: Icon(symbolIcon('link_off'), size: 20),
        label: Text(l.shareLinkRemove),
      ),
    ];
  }
}

/// День конца срока: «6 декабря», в другом году — с годом.
String shareLinkDate(BuildContext context, DateTime at) {
  final locale = Localizations.localeOf(context).toString();
  return (at.year == DateTime.now().year ? DateFormat.MMMMd(locale) : DateFormat.yMMMMd(locale)).format(at);
}

/// Три срока поровну на всю ширину; [selected] залит, на [busy] крутится ожидание.
class _TermPills extends StatelessWidget {
  const _TermPills({required this.selected, required this.onTap, this.busy});

  final int? selected;
  final int? busy;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        for (final (index, days) in shareDays.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Material(
              key: ValueKey('share-link-days-$days'),
              color: days == selected ? Tokens.accent : Tokens.containerHigh,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: busy == null ? () => onTap(days) : null,
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: days == busy
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
                        : Text(
                            l.shareLinkDays(days),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelLarge!.copyWith(color: days == selected ? Tokens.onAccent : Tokens.onSurface, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.label);

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const SizedBox.square(dimension: 28, child: CircularProgressIndicator.adaptive(strokeWidth: 3)),
          if (label != null) ...[
            const SizedBox(height: 12),
            Text(label!, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Tokens.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}
