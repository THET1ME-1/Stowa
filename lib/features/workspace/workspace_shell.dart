import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/icons/icon_registry.dart';
import '../../core/theme/folder_palette.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers.dart';
import '../../domain/appearance.dart';
import '../../domain/return_plan.dart';
import '../../l10n/app_localizations.dart';
import '../folder/folder_screen.dart';
import '../graph/graph_screen.dart';
import '../item/delete_notes.dart';
import '../item/item_screen.dart';
import '../map/map_screen.dart';
import '../plans/plans_screen.dart';
import '../returns/return_screen.dart';
import '../../core/widgets/backdrop.dart';
import '../../core/widgets/desk_mode.dart';
import '../../core/widgets/pointer_kind.dart';
import '../../core/widgets/undo_snack.dart';
import '../item/edit_toggle.dart';
import '../../services/pdf_export.dart' show pdfRequestProvider;
import '../item/item_actions.dart';
import 'desk_calendar.dart';
import 'workspace_docks.dart';
import 'workspace_home.dart';
import 'workspace_keys.dart';
import 'workspace_model.dart';
import 'workspace_popups.dart';
import 'workspace_settings.dart';

/// От этой ширины окна — рабочее пространство, уже — телефонная главная.
/// Решает ширина, а не платформа: так же будет в сборках для Windows и Linux.
const workspaceFrom = 1000.0;

/// iPad: рабочее пространство с 744 точек (iPad mini в портрете). Уже 1000 доки не
/// помещаются рядом с заметкой и выезжают поверх (`_fits`). Сайт и компьютер — с 1000.
double workspaceFromFor({required bool tablet}) => tablet ? 744 : workspaceFrom;

/// iPad: сборка для Apple и короткая сторона окна от 600 точек. iPhone в пейзаже
/// (короткая сторона до 440) остаётся телефоном.
bool isTablet(BuildContext context, {required bool apple}) => apple && MediaQuery.sizeOf(context).shortestSide >= 600;

/// Ширина, с которой в этом окне включается рабочее пространство.
double workspaceWidth(BuildContext context, {required bool apple}) => workspaceFromFor(tablet: isTablet(context, apple: apple));

const _gap = 8.0;

/// Меньше этого середине не оставляем: заметке нужна колонка для чтения. Док, которому
/// с ней не хватает места, выезжает поверх.
const _centerMin = 620.0;

/// Место общей строки внизу центра в покое: капсула 60 и отступы вокруг.
const _lineSpace = 80.0;

/// Зазор между раскрытой строкой и концом того, что листается в окне над ней.
const _lineGap = 8.0;
const _blockRadius = 20.0;
const _prefsKey = 'workspace_layout';

/// Фон окна под блоками: темнее поверхности, блоки на нём читаются без линий.
Color get _page => Color.lerp(Tokens.background, const Color(0xFF000000), Tokens.palette.isDark ? 0.4 : 0.1)!;

/// Тон блока: дока и окна.
Color get _block => Tokens.palette.isDark ? Tokens.containerLow : Tokens.containerLowest;

/// Раскладка и действия над ней для всех виджетов пространства. Каждое изменение
/// перерисовывает пространство и сохраняется.
class WorkspaceController extends ChangeNotifier {
  WorkspaceController(this._prefs)
    : workspace = Workspace.fromJsonOrInitial(_prefs?.getString(_prefsKey)),
      keys = KeyMap.fromJson(_prefs?.getString(_keysKey));

  static const _keysKey = 'workspace_keys';

  final SharedPreferences? _prefs;
  final Workspace workspace;

  /// Сочетания клавиш: стандартные и свои.
  final KeyMap keys;
  Timer? _save;

  /// Закрытые вкладки, последняя сверху: Alt+Shift+T возвращает.
  final closed = <WsTab>[];

  /// Поменять сочетания; вернёт команду, у которой сочетание сняли.
  String? updateKeys(String? Function(KeyMap keys) change) {
    final taken = change(keys);
    notifyListeners();
    _prefs?.setString(_keysKey, keys.toJson()).ignore();
    return taken;
  }

  void closeTab(String paneId, int index) {
    update((ws) {
      closed.add(ws.pane(paneId).tabs[index]);
      if (closed.length > 20) closed.removeAt(0);
      ws.close(paneId, index);
    });
    // вкладку могли закрыть вместе с открытым листом: после кадра сверяем, что осталось
    WidgetsBinding.instance.addPostFrameCallback((_) => popups.settle());
  }

  /// Закрыть вкладку [tab], где бы она ни была, без памяти о закрытых: её заметку удалили,
  /// и «вернуть закрытую» открыла бы пустую.
  void drop(WsTab tab) {
    final pane = workspace.panes.where((pane) => pane.tabs.any((one) => one.key == tab.key)).firstOrNull;
    if (pane == null) return;
    update((ws) => ws.close(pane.id, pane.tabs.indexWhere((one) => one.key == tab.key)));
    WidgetsBinding.instance.addPostFrameCallback((_) => popups.settle());
  }

  void reopen() {
    if (closed.isNotEmpty) open(closed.removeLast());
  }

  /// Общая строка ввода под всеми окнами.
  Widget? composer;

  /// Нижние листы и диалоги, открытые во вкладках: пока есть хоть один, общая строка уходит.
  final popups = WorkspacePopups();

  /// Курсор в общую строку: Ctrl K, «Найти или записать», поиск на экране папки.
  VoidCallback? find;

  /// Куда ещё отдать сохранённое общей строкой. Ставит экран, который на виду в окне с
  /// фокусом (холст-файл кладёт новые заметки карточками); null — просто сохранить.
  CaptureTarget? captureTarget;

  /// Вкладка [tab] из окна [paneId] — та, что сейчас перед глазами: окно с фокусом,
  /// вкладка в нём открыта.
  bool isFront(String paneId, WsTab tab) => workspace.focusedId == paneId && workspace.focusedPane.activeTab == tab;

  void update(void Function(Workspace workspace) change) {
    change(workspace);
    notifyListeners();
    _save?.cancel();
    _save = Timer(const Duration(milliseconds: 400), () => _prefs?.setString(_prefsKey, jsonText()).ignore());
  }

  String jsonText() => jsonEncode(workspace.toJson());

  void open(WsTab tab) => update((ws) => ws.open(tab));

  /// Открыть [tab] своим узким окном справа от окна с фокусом (календарь рядом с лентой).
  void openBeside(WsTab tab) => update((ws) => ws.openBeside(tab));

  /// Сколько места снизу нижних окон занимает общая строка сейчас: в покое капсула
  /// ([_lineSpace]), с текстом строка раскрыта выше. Окна оставляют под ней это место, иначе
  /// конец заметки уходил под раскрытую строку (хозяин 09.12).
  final lineSpace = ValueNotifier<double>(_lineSpace);
  Timer? _lineTimer;

  /// Строка сообщает, сколько она занимает от низа. Окна пересобираются, когда строка
  /// перестала расти или сжиматься, а не на каждом кадре её анимации.
  void reportLine(double space) {
    final next = math.max(_lineSpace, space + _lineGap);
    _lineTimer?.cancel();
    if ((next - lineSpace.value).abs() < 1) return;
    _lineTimer = Timer(const Duration(milliseconds: 120), () => lineSpace.value = next);
  }

  @override
  void dispose() {
    _save?.cancel();
    _lineTimer?.cancel();
    lineSpace.dispose();
    super.dispose();
  }
}

/// Приём сохранённого общей строкой: [owner] — кто поставил (снимает только он),
/// [onSaved] получает id новых заметок.
class CaptureTarget {
  const CaptureTarget({required this.owner, required this.onSaved});

  final Object owner;
  final void Function(List<String> ids) onSaved;
}

/// Вкладка и её окно — экрану внутри вкладки: на виду ли он сейчас.
class WsTabScope extends InheritedWidget {
  const WsTabScope({super.key, required this.paneId, required this.tab, required super.child});

  final String paneId;
  final WsTab tab;

  static WsTabScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<WsTabScope>();

  @override
  bool updateShouldNotify(WsTabScope old) => old.paneId != paneId || old.tab != tab;
}

class WorkspaceScope extends InheritedNotifier<WorkspaceController> {
  const WorkspaceScope({super.key, required WorkspaceController controller, required super.child}) : super(notifier: controller);

  static WorkspaceController of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<WorkspaceScope>()!.notifier!;

  static WorkspaceController? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<WorkspaceScope>()?.notifier;
}

/// Рабочее пространство широкого экрана: полоса раскладок сверху, левый док, окна
/// с вкладками, правый док; строка ввода — внизу центра, как на телефоне.
class WorkspaceShell extends ConsumerStatefulWidget {
  const WorkspaceShell({super.key, required this.composer, required this.onFind, this.controller});

  /// Строка ввода главной; [open] — открыть найденную заметку вкладкой.
  final Widget Function(ValueChanged<String> open) composer;

  /// «Найти или записать»: фокус в строку.
  final VoidCallback onFind;

  /// Раскладка, которая живёт дольше оболочки: iPad в Split View на трети уходит в
  /// телефонную главную, оболочка снимается, а вкладки и деление окна должны дождаться
  /// возврата. Нет — оболочка заводит свою.
  final WorkspaceController? controller;

  @override
  ConsumerState<WorkspaceShell> createState() => _WorkspaceShellState();
}

class _WorkspaceShellState extends ConsumerState<WorkspaceShell> {
  late final WorkspaceController _controller = widget.controller ?? WorkspaceController(_prefs());

  // у каждой вкладки свой навигатор: переходы внутри неё живут, пока она открыта
  final _navigators = <String, GlobalKey<NavigatorState>>{};

  SharedPreferences? _prefs() {
    try {
      return ref.read(preferencesProvider);
    } on Object {
      return null;
    }
  }

  // док, которому нет места в строку, выехал поверх: 'left', 'right' или никакой
  String? _drawer;
  String? _activeKey;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _controller.addListener(_closeDrawerOnOpen);
  }

  // выбрал в выехавшем доке раздел или заметку — док уезжает, как шторка в браузере
  void _closeDrawerOnOpen() {
    final active = _controller.workspace.focusedPane.activeTab?.key;
    if (active != _activeKey && _drawer != null && mounted) setState(() => _drawer = null);
    _activeKey = active;
  }

  /// Каким докам есть место в строку: середине остаётся не меньше [_centerMin].
  /// Левый в приоритете — в нём навигация.
  ({bool left, bool right}) _fits(double width, Workspace ws) {
    final room = width - 2 * _gap;
    final left = room - (ws.leftWidth + _gap) >= _centerMin;
    final leftTaken = ws.leftOpen && left ? ws.leftWidth + _gap : 0.0;
    final right = room - leftTaken - (ws.rightWidth + _gap) >= _centerMin;
    return (left: left, right: right);
  }

  /// Кнопка дока: есть место — прячет и показывает его в строку, нет — выдвигает поверх.
  void _toggleDock(bool left) {
    final fits = _fits(MediaQuery.sizeOf(context).width, _controller.workspace);
    if (left ? fits.left : fits.right) {
      setState(() => _drawer = null);
      _controller.update((ws) => left ? ws.leftOpen = !ws.leftOpen : ws.rightOpen = !ws.rightOpen);
      return;
    }
    final side = left ? 'left' : 'right';
    setState(() => _drawer = _drawer == side ? null : side);
  }

  @override
  void dispose() {
    _controller.removeListener(_closeDrawerOnOpen);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _sequenceTimer?.cancel();
    // чужой контроллер (главная держит его через поворот iPad) убирает хозяин
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  GlobalKey<NavigatorState> _navigatorFor(WsTab tab) => _navigators.putIfAbsent(tab.key, () => GlobalKey<NavigatorState>(debugLabel: tab.key));

  // ——— сочетания клавиш ———

  // первая клавиша двойного сочетания («G», затем «H»)
  String? _sequence;
  Timer? _sequenceTimer;

  /// Курсор в поле ввода: одиночные клавиши — это набор текста, а не команды.
  static bool get _typing => FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() != null;

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    // поверх пространства открыт лист, меню или палитра — клавиши им
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final keyboard = HardwareKeyboard.instance;
    final chord = chordOf(event.physicalKey, ctrl: keyboard.isControlPressed || keyboard.isMetaPressed, alt: keyboard.isAltPressed, shift: keyboard.isShiftPressed);
    if (chord == null) return false;
    if (keyCapture case final capture?) {
      capture(chord);
      return true;
    }
    if (needsFreeFocus(chord) && _typing) return false;
    final keys = _controller.keys;
    if (_sequence case final first?) {
      _sequence = null;
      _sequenceTimer?.cancel();
      if (keys.commandFor('$first $chord') case final id?) {
        _run(id);
        return true;
      }
    }
    if (needsFreeFocus(chord) && keys.startsSequence(chord)) {
      _sequence = chord;
      _sequenceTimer?.cancel();
      _sequenceTimer = Timer(const Duration(milliseconds: 1200), () => _sequence = null);
      return true;
    }
    final id = keys.commandFor(chord);
    if (id == null) return false;
    // команды заметки без открытой заметки клавишу не забирают: Delete на холсте — его
    if (const {'trash', 'pin', 'move', 'edit'}.contains(id) && _noteId == null) return false;
    _run(id);
    return true;
  }

  /// Заметка в открытой вкладке окна с фокусом: для «Удалить», «Закрепить», «Переложить».
  String? get _noteId {
    final tab = _controller.workspace.focusedPane.activeTab;
    return tab?.kind == 'item' ? tab!.id : null;
  }

  void _say(String message) => showNote(ScaffoldMessenger.of(context), message);

  void _run(String id) {
    final l = L.of(context);
    final ws = _controller.workspace;
    final pane = ws.focusedPane;
    final panes = ws.panes;
    switch (id) {
      case 'find' || 'new':
        _find();
      case 'palette' || 'switch':
        final items = [...?ref.read(pinnedItemsProvider).value, ...?ref.read(recentItemsProvider).value];
        showPalette(
          context,
          keys: _controller.keys,
          notes: id == 'switch',
          items: [for (final card in {for (final card in items) card.id: card}.values) (id: card.id, title: card.title)],
          onCommand: _run,
          onItem: (itemId) => _controller.open(WsTab.item(itemId)),
        ).ignore();
      case 'home':
        _controller.open(const WsTab.home());
      case 'keys':
        _controller.open(const WsTab.settings('keys'));
      case 'settings':
        _controller.open(const WsTab.settings());
      case 'edit':
        final noteId = _noteId;
        if (noteId == null) return _say(l.wsOpenNoteFirst);
        ref.read(editToggleProvider.notifier).toggle(noteId);
      case 'exportPdf':
        final noteId = _noteId;
        if (noteId == null) return _say(l.wsOpenNoteFirst);
        ref.read(pdfRequestProvider.notifier).ask(noteId);
      case 'trash' || 'pin' || 'move':
        final noteId = _noteId;
        if (noteId == null) return _say(l.wsOpenNoteFirst);
        final item = ref.read(itemProvider(noteId)).value?.item;
        if (item == null) return;
        if (id == 'trash') {
          final (paneId, tab) = (pane.id, pane.active);
          final (providers, messenger) = (providersOf(context), ScaffoldMessenger.of(context));
          confirmDelete(context, ref, 1).then((yes) {
            if (!yes) return;
            _controller.closeTab(paneId, tab);
            deleteNotes(providers, messenger, [noteId], message: l.itemDeleted, undo: l.undo).ignore();
          }).ignore();
        } else if (id == 'pin') {
          togglePinned(context, ref, id: noteId, pinned: item.pinnedAt != null).ignore();
        } else {
          moveItemById(context, ref, id: noteId, from: item.folderId).ignore();
        }
      case 'close':
        _controller.closeTab(pane.id, pane.active);
      case 'reopen':
        _controller.reopen();
      case 'next' || 'prev':
        if (pane.tabs.length > 1) {
          final step = id == 'next' ? 1 : -1;
          _controller.update((ws) => ws.activate(pane.id, (pane.active + step) % pane.tabs.length));
        }
      case 'splitRight' || 'splitDown':
        _splitIfRoom(context, _controller, pane.id, id == 'splitRight' ? WsAxis.row : WsAxis.column);
      case 'nextPane' || 'prevPane':
        if (panes.length > 1) {
          final at = panes.indexWhere((one) => one.id == pane.id);
          final step = id == 'nextPane' ? 1 : -1;
          _controller.update((ws) => ws.focus(panes[(at + step) % panes.length].id));
        }
      case 'closePane':
        if (panes.length > 1) {
          _controller.update((ws) {
            while (ws.panes.any((one) => one.id == pane.id)) {
              ws.close(pane.id, 0);
            }
          });
        }
      case 'left':
        _toggleDock(true);
      case 'right':
        _toggleDock(false);
      case 'theme':
        _toggleTheme();
    }
  }

  void _toggleTheme() {
    final settings = ref.read(settingsRepositoryProvider);
    final appearance = ref.read(appearanceProvider).value ?? const Appearance();
    settings.setAppearance(appearance.copyWith(choice: Tokens.palette.isDark ? ThemeChoice.light : ThemeChoice.dark)).ignore();
  }

  /// «Найти или записать»: строка живёт на главной — сперва главная, потом фокус.
  /// Курсор в общую строку; открытые вкладки остаются как были.
  void _find() => widget.onFind();

  @override
  Widget build(BuildContext context) {
    _controller.composer = widget.composer((id) => _controller.open(WsTab.item(id)));
    _controller.find = _find;
    // под оболочкой — монитор: шторки открываются окнами, плашки — пилюлей над строкой
    return WorkspaceScope(
      controller: _controller,
      child: DeskMode(
        child: Builder(
          builder: (context) {
          final ws = WorkspaceScope.of(context).workspace;
          // вкладки, которых больше нет, отпускают свои навигаторы
          final open = {for (final pane in ws.panes) ...pane.tabs.map((tab) => tab.key)};
          _navigators.removeWhere((key, _) => !open.contains(key));
          // адаптив как в макете: док в строку, только пока середине хватает места,
          // иначе он выезжает поверх по кнопке и не сжимает заметку
          final width = MediaQuery.sizeOf(context).width;
          final fits = _fits(width, ws);
          final leftInline = ws.leftOpen && fits.left;
          final rightInline = ws.rightOpen && fits.right;
          // окно стало шире — выехавший док встаёт на место сам
          final drawer = switch (_drawer) {
            'left' when !fits.left => 'left',
            'right' when !fits.right => 'right',
            _ => null,
          };
          final drawerWidth = math.min(340.0, width * 0.86);
          // своё фото лежит вместо подложки, как обои рабочего стола: доки и окна над ним плотные
          return ColoredBox(
            color: BackdropScope.photoOf(context) ? const Color(0x00000000) : _page,
            // отступ снизу — постоянный (полоса «домой» iPad): клавиатура его не съедает, и
            // окна с доками не меняют высоту на каждом кадре её выезда
            child: SafeArea(
              maintainBottomViewPadding: true,
              child: Column(
                children: [
                  _TopBar(
                    controller: _controller,
                    leftOn: leftInline || drawer == 'left',
                    rightOn: rightInline || drawer == 'right',
                    onLeft: () => _toggleDock(true),
                    onRight: () => _toggleDock(false),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(_gap, 0, _gap, _gap),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SideDock(
                            open: leftInline,
                            width: ws.leftWidth,
                            left: true,
                            onResize: (width) => _controller.update((ws) => ws.leftWidth = width.clamp(220, 420)),
                            child: leftInline ? LeftDock(onFind: _find, onTheme: _toggleTheme) : const SizedBox.shrink(),
                          ),
                          // окна и одна общая строка под ними: она ищет по всему хранилищу
                          // и записывает новое, сколько бы окон ни было открыто
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(child: _NodeView(node: ws.root, navigatorFor: _navigatorFor, atBottom: true)),
                                // окно вкладки (нижний лист, диалог) открывается под строкой: пока оно
                                // на экране, строка плавно уходит и не перекрывает его кнопки
                                if (_controller.composer case final composer?)
                                  Positioned.fill(
                                    child: ValueListenableBuilder<bool>(
                                      valueListenable: _controller.popups.covering,
                                      builder: (context, covered, line) => IgnorePointer(
                                        ignoring: covered,
                                        child: AnimatedOpacity(opacity: covered ? 0 : 1, duration: Motion.medium, curve: Motion.emphasized, child: line),
                                      ),
                                      child: _KeyboardLift(child: composer),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          _SideDock(
                            open: rightInline,
                            width: ws.rightWidth,
                            left: false,
                            onResize: (width) => _controller.update((ws) => ws.rightWidth = width.clamp(240, 460)),
                            child: rightInline ? const RightDock() : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                        // выехавший док: затемнение под ним, щелчок мимо убирает
                        Positioned.fill(
                          child: IgnorePointer(
                            ignoring: drawer == null,
                            child: GestureDetector(
                              key: const ValueKey('drawer-scrim'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => _drawer = null),
                              child: AnimatedOpacity(
                                duration: Motion.medium,
                                curve: Motion.emphasized,
                                opacity: drawer == null ? 0 : 1,
                                child: ColoredBox(color: Tokens.palette.scrim.withValues(alpha: 0.45)),
                              ),
                            ),
                          ),
                        ),
                        if (!fits.left)
                          _Drawer(
                            key: const ValueKey('drawer-left'),
                            open: drawer == 'left',
                            left: true,
                            width: drawerWidth,
                            child: LeftDock(onFind: _find, onTheme: _toggleTheme),
                          ),
                        if (!fits.right)
                          _Drawer(key: const ValueKey('drawer-right'), open: drawer == 'right', left: false, width: drawerWidth, child: const RightDock()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
          },
        ),
      ),
    );
  }
}

/// Верхняя полоса: показать и спрятать доки, сочетания клавиш. Раскладку окон человек
/// собирает сам, перетаскивая вкладки.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller, required this.leftOn, required this.rightOn, required this.onLeft, required this.onRight});

  final WorkspaceController controller;

  /// Док виден: в строку или выехавшим поверх.
  final bool leftOn;
  final bool rightOn;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _gap),
        child: Row(
          children: [
            _BarIcon(icon: 'left_panel_open', tooltip: l.wsLeftDock, on: leftOn, onTap: onLeft),
            const Spacer(),
            _BarIcon(icon: 'keyboard', tooltip: l.wsKeys, onTap: () => controller.open(const WsTab.settings('keys'))),
            const SizedBox(width: 4),
            _BarIcon(icon: 'right_panel_open', tooltip: l.wsRightDock, on: rightOn, onTap: onRight),
          ],
        ),
      ),
    );
  }
}

/// Значок верхней полосы: включённый — на подложке, под мышью подложка проступает.
class _BarIcon extends StatefulWidget {
  const _BarIcon({required this.icon, required this.tooltip, required this.onTap, this.on = false});

  final String icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool on;

  @override
  State<_BarIcon> createState() => _BarIconState();
}

class _BarIconState extends State<_BarIcon> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.on;
    // пальцу — цель 44 точки (полоса 48 её вмещает), мыши — прежние 36
    return MouseAware(
      builder: (context, mouse) => Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTap: widget.onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: AnimatedContainer(
            duration: Motion.short,
            curve: Motion.emphasized,
            width: mouse ? 36 : touchTarget,
            height: mouse ? 36 : touchTarget,
            decoration: BoxDecoration(
              color: on ? Tokens.containerHigh : (_hover ? Tokens.container : Tokens.container.withValues(alpha: 0)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(symbolIcon(widget.icon), size: 20, color: on || _hover ? Tokens.onSurface : Tokens.onSurfaceVariant),
          ),
        ),
      ),
      ),
    );
  }
}

/// Док сбоку: выезжает и уезжает шириной и прозрачностью, содержимое не переверстывается
/// на ходу. Зазор между доком и центром тянет его ширину.
class _SideDock extends StatelessWidget {
  const _SideDock({required this.open, required this.width, required this.left, required this.onResize, required this.child});

  final bool open;
  final double width;
  final bool left;
  final ValueChanged<double> onResize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final block = ClipRect(
      child: OverflowBox(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        minWidth: width,
        maxWidth: width,
        child: AnimatedOpacity(
          duration: Motion.medium,
          curve: Motion.emphasized,
          opacity: open ? 1 : 0,
          child: DecoratedBox(
            decoration: BoxDecoration(color: _block, borderRadius: BorderRadius.circular(_blockRadius)),
            child: ClipRRect(borderRadius: BorderRadius.circular(_blockRadius), child: child),
          ),
        ),
      ),
    );
    void drag(double delta) => onResize(width + (left ? delta : -delta));
    // пока док сворачивается, ширина проходит через значения меньше зазора: строка внутри
    // всегда своей полной ширины и обрезается краем, а не вылезает за него
    return MouseAware(
      builder: (context, mouse) {
        // мышью тянут зазор; пальцу — полоса 24 точки: зазор и край дока под ним
        final gutter = mouse ? _Gutter(axis: Axis.horizontal, enabled: open, onDrag: drag) : const SizedBox(width: _gap);
        final row = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: left ? [Expanded(child: block), gutter] : [gutter, Expanded(child: block)],
        );
        return AnimatedContainer(
          duration: Motion.long,
          curve: Motion.emphasized,
          width: open ? width + _gap : 0,
          child: ClipRect(
            child: OverflowBox(
              alignment: left ? Alignment.centerLeft : Alignment.centerRight,
              minWidth: width + _gap,
              maxWidth: width + _gap,
              child: mouse
                  ? row
                  : Stack(
                      children: [
                        Positioned.fill(child: row),
                        Positioned(
                          key: ValueKey(left ? 'gutter-left-dock' : 'gutter-right-dock'),
                          left: left ? null : 0,
                          right: left ? 0 : null,
                          top: 0,
                          bottom: 0,
                          width: _touchBand,
                          child: _Gutter(axis: Axis.horizontal, enabled: open, width: _touchBand, onDrag: drag),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Док, которому нет места в строку: выезжает поверх окон со своей стороны и
/// уезжает обратно. Спрятанный не ловит касания.
class _Drawer extends StatelessWidget {
  const _Drawer({super.key, required this.open, required this.left, required this.width, required this.child});

  final bool open;
  final bool left;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: _gap,
      left: left ? _gap : null,
      right: left ? null : _gap,
      width: width,
      child: IgnorePointer(
        ignoring: !open,
        child: AnimatedSlide(
          duration: Motion.medium,
          curve: Motion.emphasized,
          offset: open ? Offset.zero : Offset(left ? -1.08 : 1.08, 0),
          child: AnimatedOpacity(
            duration: Motion.short,
            curve: Motion.emphasized,
            opacity: open ? 1 : 0,
            child: DecoratedBox(
              decoration: BoxDecoration(color: _block, borderRadius: BorderRadius.circular(_blockRadius)),
              child: ClipRRect(borderRadius: BorderRadius.circular(_blockRadius), child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Общая строка над экранной клавиатурой (iPad). Рабочее пространство под клавиатурой не
/// сжимается, поднимается только строка: на кадрах выезда пересобирается этот отступ, а
/// окна, доки и сама строка стоят. Низ центра уже над полосой «домой» и зазором, поэтому
/// они из подъёма вычитаются, а строке полоса снизу не нужна.
class _KeyboardLift extends StatelessWidget {
  const _KeyboardLift({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lift = math.max(0.0, MediaQuery.viewInsetsOf(context).bottom - MediaQuery.viewPaddingOf(context).bottom - _gap);
    return Padding(
      padding: EdgeInsets.only(bottom: lift),
      child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
    );
  }
}

/// Самое узкое и самое низкое окно после деления: ширина iPhone SE и высота, на которой
/// заметка ещё читается. Уже — экраны внутри не помещаются, и окно не делится.
const _paneMinWidth = 320.0;
const _paneMinHeight = 280.0;

/// Доля первого окна пары, когда границу тянут на [wanted]: ни одно окно не уже [min]
/// точек, а пара уже двух таких — граница посередине. [pair] — ширина или высота пары.
double dividerShare(double wanted, {required double pair, required double min}) {
  if (pair <= 0 || pair < min * 2) return 0.5;
  final least = min / pair;
  return wanted.clamp(least, 1 - least);
}

/// Хватит ли окну размера [size] места на два окна по [axis].
bool roomToSplit(Size size, WsAxis axis) =>
    axis == WsAxis.row ? (size.width - _gap) / 2 >= _paneMinWidth : (size.height - _gap) / 2 >= _paneMinHeight;

/// Размер окна [paneId] на экране: ищется среди потомков [context].
Size? _paneSize(BuildContext context, String paneId) {
  Size? found;
  void visit(Element element) {
    if (found != null) return;
    if (element.widget.key == ValueKey('pane-$paneId')) {
      found = (element.renderObject as RenderBox?)?.size;
      return;
    }
    element.visitChildren(visit);
  }

  context.visitChildElements(visit);
  return found;
}

/// Размер окна, внутри которого лежит [context] (кнопки в шапке окна).
Size? _ownPaneSize(BuildContext context) {
  Size? found;
  context.visitAncestorElements((element) {
    if (element.widget is _PaneView) {
      found = (element.renderObject as RenderBox?)?.size;
      return false;
    }
    return true;
  });
  return found;
}

/// Поделить окно, если хватает места; нет — сказать об этом плашкой.
void _splitIfRoom(BuildContext context, WorkspaceController controller, String paneId, WsAxis axis, {Size? size}) {
  final paneSize = size ?? _paneSize(context, paneId);
  if (paneSize != null && !roomToSplit(paneSize, axis)) {
    showNote(ScaffoldMessenger.of(context), L.of(context).wsNoRoomToSplit);
    return;
  }
  controller.update((ws) => ws.split(paneId, axis));
}

/// Полоса, которой палец ловит границу окон и дока (зазор между ними — 8 точек).
const _touchBand = 24.0;

/// Зазор между блоками: за него тянут границу. [width] — толщина полосы касания.
class _Gutter extends StatelessWidget {
  const _Gutter({required this.axis, required this.onDrag, this.enabled = true, this.width = _gap});

  final Axis axis;
  final ValueChanged<double> onDrag;
  final bool enabled;
  final double width;

  @override
  Widget build(BuildContext context) {
    final horizontal = axis == Axis.horizontal;
    return MouseRegion(
      cursor: !enabled ? MouseCursor.defer : (horizontal ? SystemMouseCursors.resizeColumn : SystemMouseCursors.resizeRow),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: enabled && horizontal ? (details) => onDrag(details.delta.dx) : null,
        onVerticalDragUpdate: enabled && !horizontal ? (details) => onDrag(details.delta.dy) : null,
        child: SizedBox(width: horizontal ? width : null, height: horizontal ? null : width),
      ),
    );
  }
}

/// Дерево окон центра: окно или деление с долями.
class _NodeView extends StatelessWidget {
  const _NodeView({required this.node, required this.navigatorFor, required this.atBottom});

  final WsNode node;
  final GlobalKey<NavigatorState> Function(WsTab tab) navigatorFor;

  /// Нижний край у низа центра: там общая строка, окно оставляет под неё место.
  final bool atBottom;

  @override
  Widget build(BuildContext context) {
    final node = this.node;
    return switch (node) {
      WsLeaf(:final paneId) => _PaneView(key: ValueKey('pane-$paneId'), paneId: paneId, navigatorFor: navigatorFor, atBottom: atBottom),
      WsSplit() => _SplitView(split: node, navigatorFor: navigatorFor, atBottom: atBottom),
    };
  }
}

class _SplitView extends StatelessWidget {
  const _SplitView({required this.split, required this.navigatorFor, required this.atBottom});

  final WsSplit split;
  final GlobalKey<NavigatorState> Function(WsTab tab) navigatorFor;
  final bool atBottom;

  @override
  Widget build(BuildContext context) {
    final controller = WorkspaceScope.of(context);
    final row = split.axis == WsAxis.row;
    return MouseAware(
      builder: (context, mouse) => LayoutBuilder(
        builder: (context, constraints) {
          final axis = row ? Axis.horizontal : Axis.vertical;
          final total = (row ? constraints.maxWidth : constraints.maxHeight) - _gap * (split.children.length - 1);
          void drag(int index, double delta) {
            final pair = split.ratios[index] + split.ratios[index + 1];
            final share = (split.ratios[index] * total + delta) / (pair * total);
            // не уже, чем обещает деление окна (roomToSplit): иначе вёрстка в окне лезла за край
            final kept = dividerShare(share, pair: pair * total, min: row ? _paneMinWidth : _paneMinHeight);
            controller.update((ws) => ws.resize(split, index, kept));
          }

          final flexes = [for (final ratio in split.ratios) (ratio * 1000).round()];
          final children = <Widget>[];
          for (var i = 0; i < split.children.length; i++) {
            // мышью тянут сам зазор; пальцу зазор в 8 точек мал — ловит полоса поверх (ниже)
            if (i > 0) children.add(mouse ? _Gutter(axis: axis, onDrag: (delta) => drag(i - 1, delta)) : SizedBox(width: row ? _gap : null, height: row ? null : _gap));
            children.add(
              Flexible(
                flex: flexes[i],
                // в ряду низа касаются все, в столбце — только нижнее окно
                child: _NodeView(node: split.children[i], navigatorFor: navigatorFor, atBottom: atBottom && (row || i == split.children.length - 1)),
              ),
            );
          }
          final flex = Flex(direction: axis, crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
          if (mouse) return flex;
          // палец: полоса 24 точки по середине каждого зазора, поверх краёв окон
          final sum = flexes.fold(0, (a, b) => a + b);
          var start = 0.0;
          final bands = <Widget>[];
          for (var i = 0; i < split.children.length - 1; i++) {
            start += total * flexes[i] / sum;
            final middle = start + _gap / 2 + i * _gap;
            final index = i;
            final band = _Gutter(axis: axis, width: _touchBand, onDrag: (delta) => drag(index, delta));
            bands.add(
              row
                  ? Positioned(key: ValueKey('gutter-$index'), left: middle - _touchBand / 2, width: _touchBand, top: 0, bottom: 0, child: band)
                  : Positioned(key: ValueKey('gutter-$index'), top: middle - _touchBand / 2, height: _touchBand, left: 0, right: 0, child: band),
            );
          }
          return Stack(children: [Positioned.fill(child: flex), ...bands]);
        },
      ),
    );
  }
}

/// Окно: вкладки на фоне, открытая сливается с блоком; содержимое всех вкладок живёт,
/// видна одна — смена вкладки затуханием.
class _PaneView extends StatelessWidget {
  const _PaneView({super.key, required this.paneId, required this.navigatorFor, required this.atBottom});

  final String paneId;
  final GlobalKey<NavigatorState> Function(WsTab tab) navigatorFor;
  final bool atBottom;

  @override
  Widget build(BuildContext context) {
    final controller = WorkspaceScope.of(context);
    final ws = controller.workspace;
    final pane = ws.pane(paneId);
    final active = pane.activeTab;
    // окно с одним календарём — без полосы вкладок: и так ясно, что в нём, а полоса
    // съедала место (хозяин 06.12.2026: «лишнее название вкладки и кнопки»)
    final bare = pane.tabs.length == 1 && pane.tabs.single.kind == 'calendar';
    final corners = bare ? BorderRadius.circular(_blockRadius) : _blockCorners(firstActive: pane.active == 0);
    return Listener(
      onPointerDown: (_) {
        if (ws.focusedId != paneId) controller.update((ws) => ws.focus(paneId));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!bare) _TabStrip(paneId: paneId),
          Expanded(
            // открыта первая вкладка — она стоит над левым краем блока, и угол там прямой:
            // вкладка перетекает в блок без ступеньки
            child: AnimatedContainer(
              duration: Motion.medium,
              curve: Motion.emphasized,
              decoration: BoxDecoration(color: _block, borderRadius: corners),
              child: ClipRRect(
                borderRadius: corners,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // экраны внутри меряют себя по окну, а не по всему экрану; у нижних окон
                    // низ занят общей строкой — как вырез экрана телефона, его обходят сами.
                    // Сколько она занимает, знает [_PaneKeyboard]: строка бывает раскрыта
                    final media = MediaQuery.of(context).copyWith(
                      size: constraints.biggest,
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                      viewInsets: EdgeInsets.zero,
                    );
                    return _PaneKeyboard(
                      media: media,
                      line: atBottom ? controller.lineSpace : null,
                      child: Theme(
                        data: Theme.of(context).copyWith(scaffoldBackgroundColor: _block),
                        child: _PaneDrop(
                          paneId: paneId,
                          child: _BarePane(
                            paneId: paneId,
                            tab: bare ? pane.tabs.single : null,
                            child: Stack(
                              children: [
                                for (final tab in pane.tabs)
                                  _TabLayer(
                                    key: ValueKey('tab-${tab.key}'),
                                    visible: tab == active,
                                    child: WsTabScope(paneId: paneId, tab: tab, child: _TabBody(tab: tab, navigatorKey: navigatorFor(tab))),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Окно без полосы вкладок (один календарь): в углу плашка — перетащить окно, как вкладку, и
/// закрыть. Места она не занимает: мышью проявляется при наведении, пальцем видна всегда.
/// Вернуть закрытое — строкой «Календарь» в «Разделах» или Alt+Shift+T.
class _BarePane extends StatefulWidget {
  const _BarePane({required this.paneId, required this.tab, required this.child});

  final String paneId;

  /// null — обычное окно с полосой вкладок, плашки нет.
  final WsTab? tab;
  final Widget child;

  @override
  State<_BarePane> createState() => _BarePaneState();
}

class _BarePaneState extends State<_BarePane> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    if (tab == null) return widget.child;
    final l = L.of(context);
    final controller = WorkspaceScope.of(context);
    final handle = Container(
      key: const ValueKey('bare-handle'),
      decoration: BoxDecoration(color: Tokens.containerHighest, borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Draggable<_TabDrag>(
            data: _TabDrag(widget.paneId, 0, tab),
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: _TabGhost(tab: tab),
            child: Tooltip(
              message: l.wsMoveBlock,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: SizedBox.square(dimension: 36, child: Icon(symbolIcon('drag_indicator'), size: 18, color: Tokens.onSurfaceVariant)),
              ),
            ),
          ),
          _BarIcon(icon: 'close', tooltip: l.wsCloseTab, onTap: () => controller.closeTab(widget.paneId, 0)),
        ],
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Stack(
        children: [
          widget.child,
          Positioned(
            top: 8,
            right: 8,
            child: MouseAware(
              builder: (context, mouse) {
                final shown = !mouse || _hover;
                return IgnorePointer(
                  ignoring: !shown,
                  child: AnimatedOpacity(opacity: shown ? 1 : 0, duration: Motion.short, curve: Motion.emphasized, child: handle),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Клавиатура для окна вкладки. Окна под ней не сжимаются (их кадры выезда не пересобирают),
/// поэтому экранам внутри отступ клавиатуры не виден. Но когда пишут прямо в этом окне —
/// правят заметку, — экран должен о клавиатуре знать, иначе текст и курсор уходят под неё
/// (ревью 04.12.2026). Окну с фокусом ввода — отступ клавиатуры и место под общую строку,
/// поднятую над ней; остальным — ноль, как раньше. Нижнему окну ещё отступ снизу под общую
/// строку — сколько она занимает сейчас ([line]).
class _PaneKeyboard extends StatefulWidget {
  const _PaneKeyboard({required this.media, required this.line, required this.child});

  final MediaQueryData media;

  /// Место общей строки снизу; null — окно не нижнее, строки под ним нет.
  final ValueListenable<double>? line;
  final Widget child;

  @override
  State<_PaneKeyboard> createState() => _PaneKeyboardState();
}

class _PaneKeyboardState extends State<_PaneKeyboard> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_check);
    widget.line?.addListener(_lineMoved);
  }

  @override
  void didUpdateWidget(_PaneKeyboard old) {
    super.didUpdateWidget(old);
    if (old.line != widget.line) {
      old.line?.removeListener(_lineMoved);
      widget.line?.addListener(_lineMoved);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_check);
    widget.line?.removeListener(_lineMoved);
    super.dispose();
  }

  void _lineMoved() {
    if (mounted) setState(() {});
  }

  void _check() {
    final focus = FocusManager.instance.primaryFocus?.context;
    // фокус ввода — в этом окне; клавиатура без поля ввода не выезжает, кнопке отступ не мешает
    final inside = focus != null && focus.mounted && focus.findAncestorStateOfType<_PaneKeyboardState>() == this;
    if (inside != _focused && mounted) setState(() => _focused = inside);
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line?.value ?? 0;
    final under = EdgeInsets.only(bottom: line);
    var media = widget.media.copyWith(padding: under, viewPadding: under);
    if (_focused) {
      // как подъём строки (`_KeyboardLift`): клавиатура за вычетом полосы «домой» и зазора;
      // у нижнего окна сверху ещё общая строка
      final keyboard = math.max(0.0, MediaQuery.viewInsetsOf(context).bottom - MediaQuery.viewPaddingOf(context).bottom - _gap);
      if (keyboard > 0) {
        media = media.copyWith(viewInsets: EdgeInsets.only(bottom: keyboard + line), padding: EdgeInsets.zero);
      }
    }
    return MediaQuery(data: media, child: widget.child);
  }
}

BorderRadius _blockCorners({required bool firstActive}) => BorderRadius.only(
  topLeft: Radius.circular(firstActive ? 0 : _blockRadius),
  topRight: const Radius.circular(_blockRadius),
  bottomLeft: const Radius.circular(_blockRadius),
  bottomRight: const Radius.circular(_blockRadius),
);

/// Вогнутый угол у основания открытой вкладки: квадрат цвета блока, из которого вынут
/// круг цвета фона, — вкладка расходится в блок плавной дугой, как в Chrome.
class _Flare extends StatelessWidget {
  const _Flare({required this.left});

  /// Дуга слева от вкладки (иначе справа).
  final bool left;

  static const size = 12.0;

  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size.square(size), painter: _FlarePainter(left: left, block: _block, page: _page));
}

class _FlarePainter extends CustomPainter {
  _FlarePainter({required this.left, required this.block, required this.page});

  final bool left;
  final Color block;
  final Color page;

  @override
  void paint(Canvas canvas, Size size) {
    final corner = Path()..addRect(Offset.zero & size);
    final hole = Path()..addOval(Rect.fromCircle(center: Offset(left ? 0 : size.width, 0), radius: size.width));
    canvas.drawPath(Path.combine(PathOperation.difference, corner, hole), Paint()..color = block);
  }

  @override
  bool shouldRepaint(_FlarePainter old) => old.left != left || old.block != block || old.page != page;
}

/// Слой вкладки: скрытая не рисует анимаций и не ловит нажатий, смена — затуханием.
class _TabLayer extends StatelessWidget {
  const _TabLayer({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // затухание стоит над TickerMode: под выключенными часами оно застывало, и ушедшая
    // вкладка, лежащая в стопке выше, оставалась видна поверх открытой
    // входящая вкладка поднимается на место с 10 точек ниже и проявляется, уходящая
    // гаснет и чуть оседает: смена видна, но не мельтешит
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !visible,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: visible ? 0 : 10),
          duration: Motion.medium,
          curve: Motion.emphasizedDecelerate,
          builder: (context, drop, child) => Transform.translate(offset: Offset(0, drop), child: child),
          child: AnimatedOpacity(
            duration: Motion.medium,
            curve: Motion.emphasized,
            opacity: visible ? 1 : 0,
            child: TickerMode(
              enabled: visible,
              child: ExcludeFocus(excluding: !visible, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Что внутри вкладки: свой навигатор с экраном приложения.
class _TabBody extends ConsumerWidget {
  const _TabBody({required this.tab, required this.navigatorKey});

  final WsTab tab;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = WorkspaceScope.of(context);
    return HeroControllerScope.none(
      child: Navigator(
        key: navigatorKey,
        observers: [controller.popups.watch()],
        onGenerateInitialRoutes: (navigator, initial) => [
          // первый экран вкладки не въезжает: начальные маршруты навигатор показывает без перехода
          MaterialPageRoute<void>(builder: (context) => _screen(context, controller)),
        ],
      ),
    );
  }

  Widget _screen(BuildContext context, WorkspaceController controller) => switch (tab.kind) {
    'home' => const _HomeTab(),
    'inbox' => const FolderScreen(folderId: null),
    'folder' => _FolderTab(tab: tab, controller: controller),
    'item' => _ItemTab(tab: tab, controller: controller),
    'settings' => const _SettingsTab(),
    'map' => const MapScreen(),
    'graph' => GraphScreen(title: L.of(context).graphTitle),
    'later' => const ReturnScreen(kind: ReturnKind.watchLater),
    'plans' => const PlansScreen(),
    'calendar' => const DeskCalendar(),
    _ => const SizedBox.shrink(),
  };
}

/// Заметка во вкладке. Её удалили — меню заметки, лента, другой телефон через синхронизацию —
/// вкладка закрывается сама: пустая вкладка с «Удалил · Отменить» висела (хозяин 21.11).
/// Открытая из корзины заметка уже удалена и не закрывается: закрывает только переход
/// живой заметки в удалённую.
class _ItemTab extends ConsumerWidget {
  const _ItemTab({required this.tab, required this.controller});

  final WsTab tab;
  final WorkspaceController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(itemProvider(tab.id!), (previous, next) {
      final was = previous?.value;
      if (was == null || was.item.deletedAt != null || !next.hasValue) return;
      final now = next.value;
      if (now == null || now.item.deletedAt != null) controller.drop(tab);
    });
    return ItemScreen(id: tab.id!);
  }
}

/// Папка во вкладке. Папку удалили (или скрытую закрыли кодом) — вкладка закрывается сама,
/// как у удалённой заметки: в списке папок её больше нет.
class _FolderTab extends ConsumerWidget {
  const _FolderTab({required this.tab, required this.controller});

  final WsTab tab;
  final WorkspaceController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(foldersProvider, (previous, next) {
      final was = previous?.value?.any((folder) => folder.id == tab.id) ?? false;
      final still = next.value?.any((folder) => folder.id == tab.id) ?? false;
      if (was && next.hasValue && !still) controller.drop(tab);
    });
    return FolderScreen(folderId: tab.id);
  }
}

/// Настройки. Страница навигатора строится один раз, а раздел меняется: он берётся
/// из раскладки при каждой перерисовке.
class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    final ws = WorkspaceScope.of(context).workspace;
    final tab = [for (final pane in ws.panes) ...pane.tabs].where((tab) => tab.kind == 'settings').firstOrNull;
    return Scaffold(body: WorkspaceSettings(section: tab?.id));
  }
}

/// Главная: плитка заметок. Строка ввода — общая, под всеми окнами.
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final controller = WorkspaceScope.of(context);
    return Scaffold(
      body: WorkspaceHome(
        bottomSpace: MediaQuery.paddingOf(context).bottom + 24,
        onOpen: (id) => controller.open(WsTab.item(id)),
        onFolder: (id) => controller.open(id == null ? const WsTab.inbox() : WsTab.folder(id)),
      ),
    );
  }
}

/// Что тащат: вкладку номер [index] окна [paneId].
class _TabDrag {
  const _TabDrag(this.paneId, this.index, this.tab);

  final String paneId;
  final int index;
  final WsTab tab;
}

/// Вкладка под курсором, пока её тащат.
class _TabGhost extends ConsumerWidget {
  const _TabGhost({required this.tab});

  final WsTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final (icon, label, color) = _TabChip.lookOf(L.of(context), ref, tab);
    return Material(
      color: Tokens.containerHigh,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(symbolIcon(icon, filled: color != null), size: 18, color: color ?? Tokens.onSurface),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelLarge!.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Окно как цель перетаскивания вкладки: края — новое окно в ту сторону, середина —
/// вкладка переезжает сюда. Подсвечивается место, куда встанет.
class _PaneDrop extends StatefulWidget {
  const _PaneDrop({required this.paneId, required this.child});

  final String paneId;
  final Widget child;

  @override
  State<_PaneDrop> createState() => _PaneDropState();
}

class _PaneDropState extends State<_PaneDrop> {
  WsDrop? _zone;

  WsDrop _zoneAt(Offset global) {
    final box = context.findRenderObject()! as RenderBox;
    final local = box.globalToLocal(global);
    final x = local.dx / box.size.width;
    final y = local.dy / box.size.height;
    // ближний край в пределах четверти окна
    // к краю, где места на второе окно нет, вкладка просто переезжает в это окно
    final edges = {
      if (roomToSplit(box.size, WsAxis.row)) ...{WsDrop.left: x, WsDrop.right: 1 - x},
      if (roomToSplit(box.size, WsAxis.column)) ...{WsDrop.top: y, WsDrop.bottom: 1 - y},
    };
    if (edges.isEmpty) return WsDrop.center;
    final nearest = edges.entries.reduce((a, b) => a.value <= b.value ? a : b);
    return nearest.value < 0.25 ? nearest.key : WsDrop.center;
  }

  @override
  Widget build(BuildContext context) {
    final controller = WorkspaceScope.of(context);
    return DragTarget<_TabDrag>(
      onMove: (details) {
        final zone = _zoneAt(details.offset);
        if (zone != _zone) setState(() => _zone = zone);
      },
      onLeave: (_) => setState(() => _zone = null),
      onAcceptWithDetails: (details) {
        final zone = _zone ?? WsDrop.center;
        setState(() => _zone = null);
        controller.update((ws) => ws.drop(details.data.paneId, details.data.index, widget.paneId, zone));
      },
      builder: (context, _, _) => LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final zone = _zone;
          final rect = switch (zone) {
            WsDrop.left => Rect.fromLTWH(0, 0, w / 2, h),
            WsDrop.right => Rect.fromLTWH(w / 2, 0, w / 2, h),
            WsDrop.top => Rect.fromLTWH(0, 0, w, h / 2),
            WsDrop.bottom => Rect.fromLTWH(0, h / 2, w, h / 2),
            _ => Rect.fromLTWH(0, 0, w, h),
          };
          return Stack(
            children: [
              Positioned.fill(child: widget.child),
              // будущее окно: мягкая подложка цвета акцента, переезжает за курсором
              AnimatedPositioned.fromRect(
                duration: Motion.medium,
                curve: Motion.emphasized,
                rect: rect.deflate(6),
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: Motion.medium,
                    curve: Motion.emphasized,
                    opacity: zone == null ? 0 : 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Tokens.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(_blockRadius - 4)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Вкладки окна и кнопки деления.
class _TabStrip extends ConsumerWidget {
  const _TabStrip({required this.paneId});

  final String paneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final controller = WorkspaceScope.of(context);
    final pane = controller.workspace.pane(paneId);
    return SizedBox(
      height: 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            // пустое место полосы: вкладка встаёт последней
            child: DragTarget<_TabDrag>(
              onAcceptWithDetails: (details) => controller.update((ws) => ws.drop(details.data.paneId, details.data.index, paneId, WsDrop.center, at: pane.tabs.length)),
              builder: (context, _, _) => ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final (index, tab) in pane.tabs.indexed)
                    // вкладку тянут мышью: по полосе — порядок, на окно — переезд или новое окно
                    DragTarget<_TabDrag>(
                      key: ValueKey('chip-${tab.key}'),
                      onWillAcceptWithDetails: (details) => details.data.tab != tab,
                      onAcceptWithDetails: (details) => controller.update((ws) => ws.drop(details.data.paneId, details.data.index, paneId, WsDrop.center, at: index)),
                      builder: (context, candidates, _) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // куда встанет: полоска перед вкладкой
                          AnimatedContainer(
                            duration: Motion.short,
                            curve: Motion.emphasized,
                            width: candidates.isEmpty ? 0 : 3,
                            height: 24,
                            margin: EdgeInsets.only(right: candidates.isEmpty ? 0 : 4, bottom: 8),
                            decoration: BoxDecoration(color: Tokens.accent, borderRadius: BorderRadius.circular(2)),
                          ),
                          Draggable<_TabDrag>(
                            data: _TabDrag(paneId, index, tab),
                            dragAnchorStrategy: pointerDragAnchorStrategy,
                            feedback: _TabGhost(tab: tab),
                            childWhenDragging: Opacity(
                              opacity: 0.35,
                              child: _TabChip(tab: tab, active: index == pane.active, first: index == 0, onTap: () {}, onClose: () {}),
                            ),
                            child: _TabChip(
                              tab: tab,
                              active: index == pane.active,
                              first: index == 0,
                              onTap: () => controller.update((ws) => ws.activate(paneId, index)),
                              onClose: () => controller.closeTab(paneId, index),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4),
            child: Row(
              children: [
                _BarIcon(icon: 'splitscreen_right', tooltip: l.wsSplitRight, onTap: () => _splitIfRoom(context, controller, paneId, WsAxis.row, size: _ownPaneSize(context))),
                _BarIcon(icon: 'splitscreen_bottom', tooltip: l.wsSplitDown, onTap: () => _splitIfRoom(context, controller, paneId, WsAxis.column, size: _ownPaneSize(context))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends ConsumerStatefulWidget {
  const _TabChip({required this.tab, required this.active, required this.first, required this.onTap, required this.onClose});

  final WsTab tab;
  final bool active;

  /// Первая вкладка стоит над левым краем блока: дуги слева у неё нет, угол блока прямой.
  final bool first;
  final VoidCallback onTap;
  final VoidCallback onClose;

  /// Значок, подпись и цвет значка вкладки (у папки — её цвет).
  static (String, String, Color?) lookOf(L l, WidgetRef ref, WsTab tab) => _TabChipState.lookOf(l, ref, tab);

  @override
  ConsumerState<_TabChip> createState() => _TabChipState();
}

class _TabChipState extends ConsumerState<_TabChip> {
  // мышь над закрытой вкладкой: подложка проступает, как в макете
  bool _hover = false;

  // без мыши (палец на iPad) вкладки во всю высоту полосы и крестик под палец;
  // мышь подключили или убрали — пересобраться
  @override
  void initState() {
    super.initState();
    RendererBinding.instance.mouseTracker.addListener(_mouseChanged);
  }

  @override
  void dispose() {
    RendererBinding.instance.mouseTracker.removeListener(_mouseChanged);
    super.dispose();
  }

  void _mouseChanged() {
    if (mounted) setState(() {});
  }

  WsTab get tab => widget.tab;
  bool get active => widget.active;
  bool get first => widget.first;
  VoidCallback get onTap => widget.onTap;
  VoidCallback get onClose => widget.onClose;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final (icon, label, color) = lookOf(l, ref, tab);
    return GestureDetector(
      onTap: _tapped,
      // средняя кнопка мыши закрывает вкладку, как в браузере
      onTertiaryTapUp: (_) => onClose(),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        // у открытой вкладки по бокам место под вогнутые дуги
        child: AnimatedPadding(
          duration: Motion.medium,
          curve: Motion.emphasized,
          padding: EdgeInsets.only(left: active && !first ? _Flare.size : 0, right: active ? _Flare.size + 2 : 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _chip(context, l, icon, label, color),
              if (!first) Positioned(left: -_Flare.size, bottom: 0, child: _fade(const _Flare(left: true))),
              Positioned(right: -_Flare.size, bottom: 0, child: _fade(const _Flare(left: false))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fade(Widget child) => AnimatedOpacity(duration: Motion.medium, curve: Motion.emphasized, opacity: active ? 1 : 0, child: child);

  /// Когда по вкладке щёлкнули в прошлый раз: второй щелчок следом закрывает её.
  DateTime? _tappedAt;

  /// Щелчок открывает вкладку сразу; второй в течение трети секунды — закрывает (хозяин
  /// 22.11: «2 раза нажать на вкладку, и она закроется»). Двойное нажатие узнаётся здесь, а
  /// не жестом `onDoubleTap`: тот придерживал бы каждый одиночный щелчок, ожидая второго.
  void _tapped() {
    // clock, а не DateTime: в тестах это поддельное время, щелчки не зависят от нагрузки
    final now = clock.now();
    final again = _tappedAt != null && now.difference(_tappedAt!) < const Duration(milliseconds: 350);
    _tappedAt = again ? null : now;
    again ? onClose() : onTap();
  }

  Widget _chip(BuildContext context, L l, String icon, String label, Color? color) {
    final text = Theme.of(context).textTheme;
    // сторона крестика — из настроек «Внешний вид»; по умолчанию справа
    final closeLeft = ref.watch(tabCloseLeftProvider).value ?? false;
    final mouse = mouseConnected;
    final close = Tooltip(
      message: l.wsCloseTab,
      child: InkResponse(
        onTap: onClose,
        radius: mouse ? 14 : 20,
        child: mouse
            ? Padding(padding: const EdgeInsets.all(3), child: Icon(symbolIcon('close'), size: 16, color: Tokens.muted))
            : SizedBox.square(dimension: touchTarget, child: Icon(symbolIcon('close'), size: 18, color: Tokens.muted)),
      ),
    );
    final tall = active || !mouse;
    return AnimatedContainer(
          duration: Motion.medium,
          curve: Motion.emphasized,
          constraints: BoxConstraints(maxWidth: mouse ? 240 : 260),
          height: tall ? 44 : 36,
          margin: EdgeInsets.only(bottom: tall ? 0 : 4),
          padding: EdgeInsets.only(left: closeLeft ? (mouse ? 6 : 0) : 12, right: closeLeft ? 12 : (mouse ? 6 : 0)),
          decoration: BoxDecoration(
            color: active ? _block : (_hover ? Tokens.container : Tokens.container.withValues(alpha: 0)),
            borderRadius: active ? const BorderRadius.vertical(top: Radius.circular(14)) : BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (closeLeft) ...[close, const SizedBox(width: 4)],
              Icon(symbolIcon(icon, filled: color != null), size: 18, color: color ?? (active || _hover ? Tokens.onSurface : Tokens.onSurfaceVariant)),
              const SizedBox(width: 8),
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: Motion.short,
                  curve: Motion.emphasized,
                  style: text.labelLarge!.copyWith(color: active || _hover ? Tokens.onSurface : Tokens.onSurfaceVariant, fontWeight: active ? FontWeight.w700 : FontWeight.w500),
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              if (!closeLeft) ...[const SizedBox(width: 4), close],
            ],
          ),
        );
  }

  /// Значок, подпись и цвет значка вкладки (у папки — её цвет).
  static (String, String, Color?) lookOf(L l, WidgetRef ref, WsTab tab) {
    switch (tab.kind) {
      case 'home':
        return ('home', l.wsHome, null);
      case 'inbox':
        return ('inbox', l.folderNone, null);
      case 'folder':
        final folders = ref.watch(foldersProvider).value ?? const [];
        final folder = folders.where((folder) => folder.id == tab.id).firstOrNull;
        return (folder?.icon ?? 'folder', folder?.name ?? '', folder == null ? null : FolderPalette.ink(folder.color));
      case 'item':
        final item = ref.watch(itemProvider(tab.id!)).value?.item;
        return ('description', item?.title ?? '', null);
      case 'settings':
        return ('settings', l.settingsTitle, null);
      case 'map':
        return ('map', l.mapTitle, null);
      case 'graph':
        return ('hub', l.graphTitle, null);
      case 'later':
        return ('schedule', l.returnWatchTitle, null);
      case 'plans':
        return ('event_upcoming', l.plansTitle, null);
      case 'calendar':
        return ('calendar_month', l.wsCalendar, null);
    }
    return ('tab', tab.kind, null);
  }
}
