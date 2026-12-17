import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/shapes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/above_system_bar.dart';
import '../../core/widgets/backdrop.dart';
import '../../core/widgets/hint_banner.dart';
import '../../core/widgets/motion_bits.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/shape_badge.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/widgets/sliver_by_width.dart';
import '../../core/widgets/undo_snack.dart';
import '../../data/providers.dart';
import '../../data/repositories/folders_repository.dart';
import '../../domain/hints.dart' show Tip;
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/tags_repository.dart';
import '../../domain/backdrop.dart';
import '../../domain/folder_tree.dart';
import '../../domain/models.dart';
import '../../domain/money.dart' show formatTotal;
import '../../l10n/app_localizations.dart';
import '../composer/line_dock.dart';
import '../composer/panel_text.dart';
import '../graph/graph_screen.dart';
import '../home/duo_layout.dart';
import '../home/folder_shelf.dart';
import '../item/item_screen.dart';
import '../sort/sort_screen.dart';
import '../privacy/privacy_flows.dart';
import '../tags/tag_picker.dart';
import '../workspace/workspace_home.dart' show NoteMasonry;
import '../workspace/workspace_model.dart' show WsTab;
import '../workspace/workspace_shell.dart' show WorkspaceScope;
import 'canvas_view.dart';
import 'folder_look_screen.dart';
import 'folder_cards.dart';
import 'folder_sheets.dart';
import '../share/share_link_sheet.dart';
import '../../services/sync/share_service.dart' show FolderTarget;
import 'folder_view.dart';

String folderRouteName(String? folderId) => 'folder/${folderId ?? ''}';

/// Папка вырастает из нажатой плитки, как страница заметки (переход темы).
Route<void> folderRoute(String? folderId) =>
    MaterialPageRoute(settings: RouteSettings(name: folderRouteName(folderId)), builder: (_) => FolderScreen(folderId: folderId));

/// Место под свёрнутую строку внизу, чтобы последняя карточка не пряталась.
const _dockSpace = 150.0;

/// Уже этого переключатель видов папки встаёт под имя: в строку с кнопками он не помещается.
const _viewsInlineFrom = 600.0;

/// Папка: картинки доской, остальное лентой с карточкой под каждый вид.
/// [folderId] null — всё, что лежит без папки.
class FolderScreen extends ConsumerStatefulWidget {
  const FolderScreen({super.key, required this.folderId});

  final String? folderId;

  @override
  ConsumerState<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends ConsumerState<FolderScreen> {
  final _dock = GlobalKey<LineDockState>();
  ItemKind? _kind;
  String? _tag;

  FolderOrder _order = FolderOrder.newest;

  /// Папки, чьи экраны сейчас открыты: путь родителей ведёт назад к ним, а не открывает второй.
  static final _opened = <String?>[];

  @override
  void initState() {
    super.initState();
    _opened.add(widget.folderId);
    final id = widget.folderId;
    if (id != null) ref.read(foldersRepositoryProvider).markSeen(id).ignore();
  }

  @override
  void dispose() {
    _opened.remove(widget.folderId);
    super.dispose();
  }

  /// Выбранные вещи. Пусто — обычный режим: касание открывает, долгое нажатие начинает выбор.
  final _selected = <String>{};
  bool get _selecting => _selected.isNotEmpty;

  // на широком экране заметка открывается своей вкладкой: одна заметка — одна вкладка
  void _open(String id) {
    final workspace = WorkspaceScope.maybeOf(context);
    if (workspace != null) return workspace.open(WsTab.item(id));
    // свайпом листаются заметки этой папки с её фильтром и порядком, а не все подряд
    Navigator.of(context).push(itemRoute(id, scope: NoteScope.list(_swipeOrder)));
  }

  /// Видимые заметки от прошлой к следующей — для листания свайпом.
  List<String> _swipeOrder = const [];

  void _tap(ItemCard card) => _selecting ? _toggle(card) : _open(card.id);

  void _act(ItemCard card) {
    if (!_selecting) Haptics.longPress().ignore();
    _toggle(card);
  }

  void _toggle(ItemCard card) => setState(() => _selected.contains(card.id) ? _selected.remove(card.id) : _selected.add(card.id));

  void _clear() => setState(_selected.clear);

  Future<void> _moveSelected(List<ItemCard> cards) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final items = ref.read(itemsRepositoryProvider);
    final clock = ref.read(clockProvider);
    final folders = ref.read(foldersProvider).value ?? const <FolderCard>[];
    final picked = await showOptionsSheetWith<FolderCard>(
      context,
      (sheet) => FolderPickerSheet(
        title: l.folderPickTitle,
        folders: [
          for (final folder in folders)
            if (folder.id != widget.folderId) folder,
        ],
        allowNone: widget.folderId != null,
        noneLabel: l.folderNone,
        onNew: () => askNewFolder(sheet, ref),
      ),
    );
    if (picked == null) return;
    final to = picked == FolderPickerSheet.none ? null : picked.id;
    final chosen = [
      for (final card in cards)
        if (_selected.contains(card.id)) card,
    ];
    Haptics.move().ignore();
    for (final card in chosen) {
      await items.moveToFolder(card.id, to, clock());
    }
    _clear();
    showUndo(
      messenger,
      message: l.selMoved(chosen.length, to == null ? l.folderNone : picked.name),
      label: l.undo,
      onUndo: () async {
        for (final card in chosen) {
          await items.moveToFolder(card.id, card.folderId, clock());
        }
      },
    );
  }

  Future<void> _tagSelected(List<ItemCard> cards, {required bool remove}) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final tags = ref.read(tagsRepositoryProvider);
    final chosen = [
      for (final card in cards)
        if (_selected.contains(card.id)) card,
    ];
    final all = ref.read(allTagsProvider).value ?? const <TagCard>[];
    // снимать есть смысл только те теги, что стоят хоть у одной выбранной вещи
    final present = {for (final card in chosen) ...card.tags};
    final name = await showTagPicker(
      context,
      tags: remove
          ? [
              for (final tag in all)
                if (present.contains(tag.name)) tag,
            ]
          : all,
      filesRoot: ref.read(filesRootProvider),
      allowNew: !remove,
    );
    if (name == null) return;
    for (final card in chosen) {
      remove ? await tags.unlink(card.id, name) : await tags.link(card.id, name);
    }
    _clear();
    showNote(messenger, remove ? l.selUntagged(name) : l.selTagged(name));
  }

  Future<void> _deleteSelected(List<ItemCard> cards) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final items = ref.read(itemsRepositoryProvider);
    final ids = [
      for (final card in cards)
        if (_selected.contains(card.id)) card.id,
    ];
    Haptics.delete().ignore();
    for (final id in ids) {
      await items.softDelete(id, ref.read(clockProvider)());
    }
    _clear();
    showUndo(
      messenger,
      message: l.selDeleted(ids.length),
      label: l.undo,
      onUndo: () async {
        for (final id in ids) {
          await items.restore(id);
        }
      },
    );
  }

  /// [colored] — у картинок папки уже есть главные цвета: можно разложить по цвету.
  Future<void> _pickOrder({required bool colored}) async {
    final l = L.of(context);
    final picked = await showOptionsSheet<FolderOrder>(
      context,
      selected: _order,
      options: [
        SheetChoice(value: FolderOrder.newest, title: l.sortNewest, icon: 'arrow_downward'),
        SheetChoice(value: FolderOrder.oldest, title: l.sortOldest, icon: 'arrow_upward'),
        SheetChoice(value: FolderOrder.name, title: l.sortByName, icon: 'sort_by_alpha'),
        if (colored) SheetChoice(value: FolderOrder.color, title: l.sortByColor, icon: 'palette'),
      ],
    );
    if (picked != null && mounted) setState(() => _order = picked);
  }

  Future<void> _menu(FolderCard folder) async {
    final repository = ref.read(foldersRepositoryProvider);
    final action = await showFolderMenu(context, canNest: folder.depth < maxFolderDepth, hidden: folder.hidden);
    if (!mounted || action == null) return;
    switch (action) {
      case FolderAction.hide:
        await hideFolderFlow(context, ref, folder);
      case FolderAction.unhide:
        await unhideFolderFlow(context, ref, folder);
      case FolderAction.graph:
        await Navigator.of(context).push(graphRoute(folderId: folder.id, title: folder.name));
      case FolderAction.newCanvas:
        await askNewDocument(context, ref, ItemKind.canvas, folderId: folder.id);
      case FolderAction.newBase:
        await askNewDocument(context, ref, ItemKind.base, folderId: folder.id);
      case FolderAction.nest:
        await askNewFolder(context, ref, parentId: folder.id);
      case FolderAction.move:
        await _moveFolder(folder);
      case FolderAction.edit:
        await editFolderLook(context, repository, folder);
      case FolderAction.shareLink:
        await showShareLinkSheet(context, FolderTarget(folder.id), title: folder.name);
      case FolderAction.delete:
        final l = L.of(context);
        final messenger = ScaffoldMessenger.of(context);
        if (!await confirmFolderDelete(context, folder.name)) return;
        Haptics.delete().ignore();
        final moved = await repository.delete(folder.id, ref.read(clockProvider)());
        // во вкладке сайта папка — единственный экран: pop оставлял пустую вкладку, её
        // закрывает сама вкладка, увидев удаление; на телефоне экран уходит, как раньше
        if (mounted) Navigator.maybePop(context).ignore();
        showUndo(messenger, message: l.folderDeleted, label: l.restoreAction, onUndo: () => repository.restore(folder.id, moved), overDock: true);
    }
  }

  /// Лист «Переложить в…»: папки, куда эта влезает (не в себя, не в свою вложенную,
  /// не глубже трёх уровней), и «Наверх» у вложенной.
  Future<void> _moveFolder(FolderCard folder) async {
    final l = L.of(context);
    final folders = ref.read(foldersProvider).value ?? const <FolderCard>[];
    final tree = FolderTree([for (final one in folders) FolderNode(id: one.id, name: one.name, parentId: one.parentId)]);
    final targets = [
      for (final one in inTreeOrder(folders))
        if (one.id != folder.parentId && tree.canMoveInto(folder.id, one.id)) one,
    ];
    final top = folder.parentId != null && tree.canMoveInto(folder.id, null);
    final picked = await showOptionsSheetWith<({String? parentId})>(
      context,
      (sheet) => SheetOptionsBody(
        title: l.folderMoveTo,
        top: targets.isEmpty && !top ? Text(l.folderMoveNone, style: Theme.of(sheet).textTheme.bodyMedium!.copyWith(color: Tokens.muted)) : null,
        children: [
          if (top) folderOption(icon: 'vertical_align_top', shape: 'squircle', name: l.folderMoveTop, onTap: () => Navigator.pop(sheet, (parentId: null))),
          for (final one in targets)
            folderOption(icon: one.icon, shape: one.shape, name: one.name, path: one.parentsLabel, onTap: () => Navigator.pop(sheet, (parentId: one.id))),
        ],
      ),
    );
    if (picked == null) return;
    Haptics.move().ignore();
    await ref.read(foldersRepositoryProvider).move(folder.id, picked.parentId);
  }

  /// Касание по пути родителей: родитель уже открыт под этим экраном — к нему назад,
  /// иначе он встаёт на место этого экрана. Экраны одной папки не копятся.
  void _openParent(String parentId) {
    final navigator = Navigator.of(context);
    if (_FolderScreenState._opened.contains(parentId)) {
      navigator.popUntil((route) => route.settings.name == folderRouteName(parentId) || route.isFirst);
    } else {
      navigator.pushReplacement(folderRoute(parentId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final folders = ref.watch(foldersProvider).value ?? const [];
    final folder = folders.where((one) => one.id == widget.folderId).firstOrNull;
    final total = folder == null ? const <(double, String)>[] : ref.watch(folderTotalProvider(folder.id)).value ?? const <(double, String)>[];
    final children = folder == null ? const <FolderCard>[] : [for (final one in folders) if (one.parentId == folder.id) one];
    final cards = ref.watch(folderItemsProvider(widget.folderId)).value ?? const [];
    final filesRoot = ref.watch(filesRootProvider);
    final now = ref.read(clockProvider)();
    final board = showAsBoard(cards, folder?.view ?? FolderView.auto);

    // порядок чипов как на экране 6 макета: сначала то, что смотрят, потом читают
    const kindOrder = [ItemKind.video, ItemKind.voice, ItemKind.link, ItemKind.note, ItemKind.image, ItemKind.file];
    final kinds = <ItemKind>[
      for (final kind in kindOrder)
        if (cards.any((card) => card.kind == kind)) kind,
    ];
    final tags = folderTags(cards);
    final shown = orderCards(cards.where((card) => board ? (_tag == null || card.tags.contains(_tag)) : (_kind == null || card.kind == _kind)), _order);
    // листание свайпом идёт по тому, что видно: от прошлой к следующей. Новые сверху — прошлая
    // ниже; старые сверху, по имени и по цвету — прошлая выше
    final ids = [for (final card in shown) card.id];
    _swipeOrder = _order == FolderOrder.newest ? ids.reversed.toList() : ids;

    // вещь могла уйти из папки, пока была выбрана
    _selected.removeWhere((id) => !cards.any((card) => card.id == id));

    // холст занимает всё под шапкой и не прокручивается вместе с ней
    final canvas = folder != null && folder.view == FolderView.canvas && cards.isNotEmpty;
    final shownView = canvas ? FolderView.canvas : (board ? FolderView.board : FolderView.list);

    // iPhone Duo: поиск, порядок и «⋮» — в полосе справа у часов, внизу полосы микрофон строки
    final strip = WorkspaceScope.maybeOf(context) == null ? sideStripOf(context, apple: ref.watch(onAppleProvider)) : 0.0;
    void search() {
      final workspace = WorkspaceScope.maybeOf(context);
      workspace == null ? _dock.currentState?.focusLine() : workspace.find?.call();
    }

    final sortable = cards.length > 1 && !canvas;
    void sort() => _pickOrder(colored: cards.any((card) => card.mainColor != null));
    final headerRow = Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 6, Space.screen, 0),
      child: _selecting
          ? Row(
              children: [
                _RoundButton(icon: 'close', tooltip: l.selClear, onTap: _clear),
                const SizedBox(width: 12),
                Expanded(child: Text(l.selCount(_selected.length), style: text.titleLarge!.copyWith(fontSize: 18))),
                if (_selected.length < shown.length) TextButton(onPressed: () => setState(() => _selected.addAll(shown.map((card) => card.id))), child: Text(l.selAll)),
              ],
            )
          : Row(
              children: [
                // во вкладке широкого экрана папка открыта первой: возвращаться некуда
                if (Navigator.of(context).canPop())
                  _RoundButton(icon: 'arrow_back', tooltip: MaterialLocalizations.of(context).backButtonTooltip, onTap: () => Navigator.pop(context)),
                const Spacer(),
                if (strip == 0) ...[
                  _RoundButton(icon: 'search', tooltip: l.folderSearch, onTap: search),
                  if (sortable) ...[const SizedBox(width: 8), _RoundButton(icon: 'sort', tooltip: l.sortTooltip, onTap: sort)],
                  if (folder != null) ...[const SizedBox(width: 8), _RoundButton(icon: 'more_vert', tooltip: l.folderMore, onTap: () => _menu(folder))],
                ],
              ],
            ),
    );
    final parents = folder?.parentsLabel;
    final titleRow = Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 16, Space.screen, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // путь родителей над именем: касание ведёт к ближайшему
          if ((parents, folder?.parentId) case (final String parents, final String parentId))
            Pressable(
              onTap: () => _openParent(parentId),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(symbolIcon('subdirectory_arrow_right'), size: 16, color: Tokens.muted),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(parents, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelLarge!.copyWith(color: Tokens.onSurfaceVariant)),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // значок в цвет папки: тот же цвет, что у пилюли на главной и меток заметок
              if (folder != null) ...[
                ShapeBadge(
                  shape: BadgeShape.values.asNameMap()[folder.shape] ?? BadgeShape.squircle,
                  size: 36,
                  color: folder.color,
                  child: Icon(symbolIcon(folder.icon, filled: true), size: 19, color: inkOn(folder.color)),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(child: Text(folder?.name ?? l.folderNone, style: text.headlineMedium!.copyWith(fontSize: 26, height: 1.1, letterSpacing: -0.6))),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  '${cards.length}',
                  style: text.titleSmall!.copyWith(fontFamily: 'Unbounded', fontSize: 15, fontWeight: FontWeight.w600, color: Tokens.muted),
                ),
              ),
            ],
          ),
          // деньги из заметок папки и вложенных: «Всего 23 150 лей · €40»
          if (folder != null && total.isNotEmpty)
            Padding(
              key: const ValueKey('folder-total'),
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.folderTotal(formatTotal(total, l.localeName)), style: text.bodyMedium!.copyWith(fontSize: 15, color: Tokens.onSurfaceVariant)),
            ),
          // что прячется в «⋮», снаружи не видно
          if (folder != null) const HintBanner(tip: Tip.folderMenu, padding: EdgeInsets.only(top: 12)),
        ],
      ),
    );
    final shelf = children.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 16),
            child: FolderShelf(folders: children, onOpen: (child) => Navigator.of(context).push(folderRoute(child.id))),
          );
    final viewSwitch = folder == null || cards.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 14, Space.screen, 0),
            child: _Segments(
              view: shownView,
              labels: {FolderView.board: l.folderBoard, FolderView.canvas: l.folderCanvas, FolderView.list: l.folderList},
              onChanged: (view) {
                _clear();
                ref.read(foldersRepositoryProvider).setView(folder.id, view);
              },
            ),
          );

    // монитор: шапка как в макете веба вместо телефонных кругов, пилюль и переключателя во всю ширину
    final deskHeader = !DeskMode.of(context) || _selecting
        ? null
        : _DeskFolderHeader(
            folder: folder,
            title: folder?.name ?? l.folderNone,
            subtitle: [l.itemsCount(cards.length), if (folder != null && total.isNotEmpty) l.folderTotal(formatTotal(total, l.localeName))].join(' · '),
            actions: [
              // «Без папки»: разложить по одной карточке
              if (widget.folderId == null && cards.isNotEmpty) ('swipe_down', l.sortMode, () => Navigator.of(context).push(sortRoute())),
              ('search', l.folderSearch, () => WorkspaceScope.maybeOf(context)?.find?.call()),
              if (cards.length > 1 && !canvas) ('sort', l.sortTooltip, () => _pickOrder(colored: cards.any((card) => card.mainColor != null))),
              if (folder != null) ('more_vert', l.folderMore, () => _menu(folder)),
            ],
            views: folder == null || cards.isEmpty
                ? null
                : _DeskViews(
                    view: shownView,
                    labels: {FolderView.board: l.folderBoard, FolderView.canvas: l.folderCanvas, FolderView.list: l.folderList},
                    onChanged: (view) {
                      _clear();
                      ref.read(foldersRepositoryProvider).setView(folder.id, view);
                    },
                  ),
            children: children,
            onChild: (child) => WorkspaceScope.maybeOf(context)?.open(WsTab.folder(child.id)),
            parents: parents,
            onParents: folder?.parentId == null ? null : () => WorkspaceScope.maybeOf(context)?.open(WsTab.folder(folder!.parentId!)),
          );

    return PopScope(
      // «Назад» сперва снимает выбор, а не закрывает папку
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clear();
      },
      // под папкой — своё фото, если выбрано, как под главной
      child: BackdropLayer(
      area: BackdropArea.app,
      child: Builder(
      builder: (context) => Scaffold(
        backgroundColor: BackdropScope.scaffoldColor(context),
        body: _besideStrip(
          strip,
          [
            (icon: 'search', tooltip: l.folderSearch, onTap: search, active: false),
            if (sortable) (icon: 'sort', tooltip: l.sortTooltip, onTap: sort, active: false),
            if (folder != null) (icon: 'more_vert', tooltip: l.folderMore, onTap: () => _menu(folder), active: false),
          ],
          Stack(
          children: [
            if (canvas)
              Column(
                children: [
                  if (deskHeader != null)
                    SafeArea(bottom: false, child: deskHeader)
                  else ...[
                    SafeArea(bottom: false, child: headerRow),
                    titleRow,
                    ?shelf,
                    ?viewSwitch,
                  ],
                  const SizedBox(height: 12),
                  Expanded(
                    child: CanvasView(folderId: folder.id, cards: cards, onOpen: _open, bottomInset: _dockSpace),
                  ),
                ],
              )
            else
              CustomScrollView(
                slivers: [
                  if (deskHeader != null)
                    SliverSafeArea(bottom: false, sliver: SliverToBoxAdapter(child: deskHeader))
                  else ...[
                    SliverSafeArea(bottom: false, sliver: SliverToBoxAdapter(child: headerRow)),
                    SliverToBoxAdapter(child: titleRow),
                    if (shelf != null) SliverToBoxAdapter(child: shelf),
                  ],
                  // «Без папки»: разложить по одной карточке; на мониторе — значком в шапке
                  if (deskHeader == null && widget.folderId == null && cards.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(Space.screen, 14, Space.screen, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton.icon(onPressed: () => Navigator.of(context).push(sortRoute()), icon: Icon(symbolIcon('swipe_down')), label: Text(l.sortMode)),
                            // слово «Разобрать» не говорит, что будет: сказать, когда разбирать уже есть что
                            HintBanner(tip: Tip.sort, when: cards.length >= 3, padding: const EdgeInsets.only(top: 10)),
                          ],
                        ),
                      ),
                    ),
                  if (deskHeader == null && viewSwitch != null) SliverToBoxAdapter(child: viewSwitch),
                  if (board ? tags.isNotEmpty : kinds.length > 1)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(Space.screen, 12, Space.screen, 0),
                          children: [
                            _FilterChip(label: l.filterAll, on: board ? _tag == null : _kind == null, onTap: () => setState(() => board ? _tag = null : _kind = null)),
                            if (board)
                              // теги над доской словами с заглавной, как «Интерьер · Двери» в макете
                              for (final tag in tags) _FilterChip(label: tag[0].toUpperCase() + tag.substring(1), on: _tag == tag, onTap: () => setState(() => _tag = tag))
                            else
                              for (final kind in kinds) _FilterChip(label: kindsLabel(l, kind), icon: kindIcon(kind), on: _kind == kind, onTap: () => setState(() => _kind = kind)),
                          ],
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  // в папке только вложенные: «пусто» было бы неправдой
                  if (cards.isEmpty && children.isNotEmpty)
                    const SliverToBoxAdapter(child: AboveSystemBar(lift: _dockSpace))
                  else if (cards.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: AboveSystemBar(
                          lift: _dockSpace,
                          child: Center(
                            child: Text(
                              l.folderEmpty,
                              textAlign: TextAlign.center,
                              style: text.bodyLarge!.copyWith(color: Tokens.muted),
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (board)
                    _Board(cards: shown, filesRoot: filesRoot, selected: _selected, onTap: _tap, onAct: _act, wide: deskHeader != null)
                  // монитор: лента — та же плитка, что на главной
                  else if (deskHeader != null)
                    NoteMasonry(cards: shown, side: 24, onOpen: (id) => _tap(shown.firstWhere((card) => card.id == id)))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                      sliver: SliverList.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) => RiseIn(
                          key: ValueKey(shown[index].id),
                          delay: index.clamp(0, 8),
                          child: _Selectable(
                            selecting: _selecting,
                            selected: _selected.contains(shown[index].id),
                            child: FolderItemCard(card: shown[index], filesRoot: filesRoot, now: now, onTap: () => _tap(shown[index]), onLongPress: () => _act(shown[index])),
                          ),
                        ),
                      ),
                    ),
                  if (cards.isNotEmpty) const SliverToBoxAdapter(child: AboveSystemBar(lift: _dockSpace)),
                ],
              ),
            // лента уходит под строку в тень фона, как dock.float в макете
            // высота тени — отступом AboveSystemBar: системную полосу читает он, а не весь экран
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                // край тает в фон экрана: в цвет темы или, над своим фото, в то же фото
                child: BackdropFill(
                  mask: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xFF000000)], stops: [0, 0.3]),
                  child: const AboveSystemBar(lift: _dockSpace),
                ),
              ),
            ),
            // при выборе вместо строки — действия над выбранным
            if (_selecting)
              Positioned(
                left: Space.screen,
                right: Space.screen,
                bottom: 0,
                child: AboveSystemBar(
                  lift: 16,
                  child: _SelectionBar(
                    onMove: () => _moveSelected(cards),
                    onTag: () => _tagSelected(cards, remove: false),
                    onUntag: cards.any((card) => _selected.contains(card.id) && card.tags.isNotEmpty) ? () => _tagSelected(cards, remove: true) : null,
                    onDelete: () => _deleteSelected(cards),
                  ),
                ),
              )
            // на широком экране строка одна, общая, под всеми окнами
            else if (WorkspaceScope.maybeOf(context) == null)
              Positioned.fill(
                child: LineDock(key: _dock, homeFolder: folder, onOpenItem: _open, voiceOutside: strip > 0),
              ),
          ],
        ),
        ),
      ),
      ),
      ),
    );
  }

  /// iPhone Duo: папка слева, полоса с её кнопками и микрофоном справа. Полосы нет — как было.
  Widget _besideStrip(double width, List<StripAction> actions, Widget page) {
    // при выборе строки нет — и микрофона в полосе тоже
    if (width == 0) return page;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: BesideStrip(child: page)),
        SideStrip(width: width, body: StripButtons(actions: actions), accent: _selecting ? null : StripMic(dock: _dock)),
      ],
    );
  }
}

/// Отметка выбора поверх карточки: белый круг с галочкой, пустой — у невыбранных.
class _Selectable extends StatelessWidget {
  const _Selectable({required this.selecting, required this.selected, required this.child});

  final bool selecting;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      // ширина от ленты как есть: иначе короткие заметки сжимаются до текста
      fit: StackFit.passthrough,
      children: [
        AnimatedScale(scale: selected ? 0.95 : 1, duration: Motion.short, curve: Motion.emphasized, child: child),
        Positioned(
          top: 10,
          right: 10,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: selecting ? 1 : 0,
              duration: Motion.short,
              child: AnimatedContainer(
                duration: Motion.short,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: selected ? Tokens.accent : Tokens.background.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                  border: selected ? null : Border.all(color: Tokens.onSurfaceVariant, width: 2),
                ),
                child: selected ? Icon(symbolIcon('check'), size: 18, color: Tokens.onAccent) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Плавающая пилюля действий над выбранным, как панель на странице вещи.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.onMove, required this.onTag, required this.onUntag, required this.onDelete});

  final VoidCallback onMove;
  final VoidCallback onTag;
  final VoidCallback? onUntag;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget action(String icon, String label, VoidCallback? onTap, {bool danger = false}) {
      final color = onTap == null ? Tokens.muted : (danger ? Tokens.error : Tokens.onSurface);
      return Expanded(
        child: Pressable(
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(symbolIcon(icon), size: 22, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(fontSize: 12, color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: Tokens.containerHighest, borderRadius: BorderRadius.circular(100)),
      child: Row(
        children: [action('drive_file_move', l.selMove, onMove), action('sell', l.selTag, onTag), action('label_off', l.selUntag, onUntag), action('delete', l.selDelete, onDelete, danger: true)],
      ),
    );
  }
}

/// Шапка папки на мониторе, как в макете веба: значок в цвет папки и крупное имя, под ними
/// счёт и сумма; справа значки действий и компактный переключатель видов; вложенные папки —
/// небольшими метками. Круглых кнопок и пилюль во всю ширину, как на телефоне, нет.
class _DeskFolderHeader extends StatelessWidget {
  const _DeskFolderHeader({
    required this.folder,
    required this.title,
    required this.subtitle,
    required this.actions,
    this.views,
    this.children = const [],
    required this.onChild,
    this.parents,
    this.onParents,
  });

  final FolderCard? folder;
  final String title;
  final String subtitle;
  final List<(String icon, String tooltip, VoidCallback onTap)> actions;
  final Widget? views;
  final List<FolderCard> children;
  final ValueChanged<FolderCard> onChild;

  /// Родители через «/» над именем; касание открывает ближайшего.
  final String? parents;
  final VoidCallback? onParents;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final folder = this.folder;
    return Padding(
      key: const ValueKey('desk-folder-header'),
      padding: const EdgeInsets.fromLTRB(24, 18, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (parents != null)
            InkWell(
              onTap: onParents,
              borderRadius: BorderRadius.circular(8),
              hoverColor: Tokens.container,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(parents!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Tokens.muted)),
              ),
            ),
          // узкое окно (iPad, окно поделено): имя — во всю строку, а виды и кнопки — строкой под
          // ним, иначе они выталкивали имя за край («Рецеп…»). Ширина строки на кадрах клавиатуры
          // не меняется, поэтому LayoutBuilder здесь не пересобирает шапку
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < _viewsInlineFrom;
              final buttons = [for (final (icon, tooltip, onTap) in actions) _DeskIconButton(icon: icon, tooltip: tooltip, onTap: onTap)];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (folder != null) ...[
                        Icon(symbolIcon(folder.icon, filled: true), size: 30, color: FolderPalette.ink(folder.color)),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.headlineMedium!.copyWith(fontSize: 32, height: 1.15, letterSpacing: -0.6)),
                      ),
                      if (!narrow) ...buttons,
                      if (views != null && !narrow) ...[const SizedBox(width: 12), views!],
                    ],
                  ),
                  if (narrow && (views != null || buttons.isNotEmpty)) ...[
                    const SizedBox(height: 10),
                    // виды и кнопки своего размера; не влезли рядом — кнопки переносятся строкой ниже
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ?views,
                        if (buttons.isNotEmpty) Row(mainAxisSize: MainAxisSize.min, children: buttons),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: Tokens.muted)),
          if (children.isNotEmpty) ...[
            const SizedBox(height: 14),
            _SubfolderShelf(children: children, onChild: onChild),
          ],
        ],
      ),
    );
  }
}

/// Значок действия на мониторе: без подложки, под мышью — мягкая подложка.
class _DeskIconButton extends StatelessWidget {
  const _DeskIconButton({required this.icon, required this.tooltip, required this.onTap});

  final String icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: Tokens.containerHigh,
        child: SizedBox.square(dimension: 36, child: Icon(symbolIcon(icon), size: 20, color: Tokens.onSurfaceVariant)),
      ),
    );
  }
}

/// Метки вложенных папок. Много — видны две строки и «Все N папок»: десятки меток
/// иначе уводят заметки за край экрана. Раскрываются и сворачиваются плавно.
class _SubfolderShelf extends StatefulWidget {
  const _SubfolderShelf({required this.children, required this.onChild});

  final List<FolderCard> children;
  final ValueChanged<FolderCard> onChild;

  @override
  State<_SubfolderShelf> createState() => _SubfolderShelfState();
}

class _SubfolderShelfState extends State<_SubfolderShelf> {
  // две строки меток по 32 точки и зазор между ними
  static const _twoRows = 76.0;
  static const _foldFrom = 10;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final many = widget.children.length > _foldFrom;
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final child in widget.children) _SubfolderChip(folder: child, onTap: () => widget.onChild(child))],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          key: const ValueKey('desk-subfolders'),
          duration: Motion.medium,
          curve: Motion.emphasized,
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: many && !_open ? _twoRows : double.infinity),
            child: ClipRect(child: chips),
          ),
        ),
        if (many)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextButton.icon(
              onPressed: () => setState(() => _open = !_open),
              style: TextButton.styleFrom(foregroundColor: Tokens.onSurfaceVariant, padding: const EdgeInsets.symmetric(horizontal: 10), minimumSize: const Size(0, 32)),
              icon: AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: Motion.medium,
                curve: Motion.emphasized,
                child: Icon(symbolIcon('expand_more'), size: 18),
              ),
              label: Text(_open ? l.folderSubLess : l.folderSubAll(widget.children.length), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }
}

/// Вложенная папка на мониторе: небольшая метка в цвет папки со значком и числом заметок.
class _SubfolderChip extends StatelessWidget {
  const _SubfolderChip({required this.folder, required this.onTap});

  final FolderCard folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = FolderPalette.ink(folder.color);
    return Material(
      key: ValueKey('desk-subfolder-${folder.id}'),
      color: FolderPalette.tint(folder.color),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(symbolIcon(folder.icon, filled: true), size: 16, color: ink),
              const SizedBox(width: 6),
              Text(folder.name, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Tokens.onSurface)),
              const SizedBox(width: 6),
              Text('${folder.count}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Tokens.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Доска · Холст · Список» на мониторе: компактный переключатель, как «Лента · Доска · Холст» в макете.
class _DeskViews extends StatelessWidget {
  const _DeskViews({required this.view, required this.labels, required this.onChanged});

  final FolderView view;
  final Map<FolderView, String> labels;
  final ValueChanged<FolderView> onChanged;

  /// Ширина, ниже которой отрезки теснее: окно iPad в 320 точек, где переключатель
  /// по-русски и по-немецки вылезал на 11–15 точек (ревью 04.12.2026).
  static const _tightBelow = 300.0;

  @override
  Widget build(BuildContext context) {
    // ширина окна на кадрах клавиатуры не меняется: LayoutBuilder здесь не пересобирает
    return LayoutBuilder(builder: (context, constraints) => _build(tight: constraints.maxWidth < _tightBelow));
  }

  Widget _build({required bool tight}) {
    Widget segment(String icon, FolderView target) {
      final on = view == target;
      final color = on ? Tokens.onAccent : Tokens.onSurfaceVariant;
      // пилюля выбранного — на всю высоту подложки (её поле три точки), а не по высоте
      // надписи: хозяин 22.11 со снимка — «что за выделение чёрным мелкое»
      return Pressable(
        radius: BorderRadius.circular(15),
        lift: 0,
        pressedScale: 0.97,
        onTap: () => onChanged(target),
        child: AnimatedContainer(
          key: on ? const ValueKey('desk-view-on') : null,
          duration: Motion.short,
          curve: Motion.emphasized,
          padding: EdgeInsets.symmetric(horizontal: tight ? 12 : 14),
          decoration: BoxDecoration(color: on ? Tokens.accent : Colors.transparent, borderRadius: BorderRadius.circular(15)),
          // в тесном окне — одни подписи: значки без слов не отличить, а слова без значков ясны
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!tight) ...[Icon(symbolIcon(icon), size: 17, color: color), const SizedBox(width: 6)],
              Center(child: Text(labels[target]!, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color))),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('desk-views'),
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(18)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // отрезки растягиваются по высоте подложки, надпись и значок внутри — по центру
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [segment('grid_view', FolderView.board), segment('gesture', FolderView.canvas), segment('view_agenda', FolderView.list)],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  final String icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        pressedScale: 0.9,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: Tokens.containerHigh, shape: BoxShape.circle),
          child: Icon(symbolIcon(icon), color: Tokens.onSurface),
        ),
      ),
    );
  }
}

/// «Доска · Холст · Список», как переключатель на экране 4 макета.
class _Segments extends StatelessWidget {
  const _Segments({required this.view, required this.labels, required this.onChanged});

  final FolderView view;
  final Map<FolderView, String> labels;
  final ValueChanged<FolderView> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget segment(String icon, FolderView target, BorderRadius radius) {
      final on = view == target;
      final label = labels[target]!;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(target),
          child: AnimatedContainer(
            duration: Motion.short,
            height: 44,
            decoration: BoxDecoration(color: on ? Tokens.accent : Tokens.containerHigh, borderRadius: on ? BorderRadius.circular(22) : radius),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(symbolIcon(icon), size: 19, color: on ? Tokens.onAccent : Tokens.onSurfaceVariant),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 14, color: on ? Tokens.onAccent : Tokens.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        segment('grid_view', FolderView.board, const BorderRadius.horizontal(left: Radius.circular(22), right: Radius.circular(8))),
        const SizedBox(width: 2),
        segment('gesture', FolderView.canvas, BorderRadius.circular(8)),
        const SizedBox(width: 2),
        segment('view_agenda', FolderView.list, const BorderRadius.horizontal(left: Radius.circular(8), right: Radius.circular(22))),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.on, required this.onTap, this.icon});

  final String label;
  final String? icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = on ? Tokens.onAccent : Tokens.onSurface;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.short,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: on ? Tokens.accent : Tokens.containerHigh, borderRadius: BorderRadius.circular(18)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(symbolIcon(icon), size: 18, color: color), const SizedBox(width: 6)],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.w500, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Доска в две колонки: картинки в своих пропорциях, по очереди слева и справа.
class _Board extends StatelessWidget {
  const _Board({required this.cards, required this.filesRoot, required this.selected, required this.onTap, required this.onAct, this.wide = false});

  final List<ItemCard> cards;
  final Directory filesRoot;
  final Set<String> selected;
  final ValueChanged<ItemCard> onTap;
  final ValueChanged<ItemCard> onAct;

  /// Монитор: колонок столько, сколько помещается плиток по 220 точек, как в макете веба.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    // место карточки в папке: от него зависят задержка появления и тёмная метка
    final order = {for (final (index, card) in cards.indexed) card.id: index};
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 24 : Space.screen),
      // раскладка по колонкам — только при смене ширины, а не на каждый кадр прокрутки
      sliver: SliverByWidth(
        builder: (context, extent) {
          final count = wide ? ((extent + 8) / (220 + 8)).floor().clamp(2, 6) : 2;
          final width = (extent - 8 * (count - 1)) / count;
          final columns = count == 2 ? [boardColumns(cards).left, boardColumns(cards).right] : boardColumnsOf(cards, count);
          Widget tile(ItemCard card) {
            final index = order[card.id]!;
            return Padding(
              key: ValueKey(card.id),
              padding: const EdgeInsets.only(bottom: 8),
              child: RiseIn(
                delay: index.clamp(0, 8),
                child: _Selectable(
                  selecting: selected.isNotEmpty,
                  selected: selected.contains(card.id),
                  child: BoardTile(card: card, filesRoot: filesRoot, width: width, darkPill: index % 3 == 1, onTap: () => onTap(card), onLongPress: () => onAct(card)),
                ),
              ),
            );
          }

          // каждая колонка — свой ленивый список: строится только то, что на экране
          return SliverCrossAxisGroup(
            slivers: [
              for (final (index, side) in columns.indexed) ...[
                if (index > 0) const SliverConstrainedCrossAxis(maxExtent: 8, sliver: SliverToBoxAdapter()),
                SliverCrossAxisExpanded(
                  flex: 1,
                  sliver: SliverList.builder(
                    itemCount: side.length,
                    findChildIndexCallback: (key) {
                      final id = (key as ValueKey<String>).value;
                      final at = side.indexWhere((card) => card.id == id);
                      return at < 0 ? null : at;
                    },
                    itemBuilder: (context, at) => tile(side[at]),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
