import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../core/clipboard/paste_router.dart';
import '../../core/fs/paths.dart' as p;
import 'package:photo_manager/photo_manager.dart';

import '../../core/format/chart_words.dart' show chartName, chartNumber;
import '../../core/format/reminder_format.dart';
import '../../core/format/repeat_format.dart';
import '../../core/format/tally_words.dart';
import '../../core/haptics.dart';
import '../../core/icons/icon_registry.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/shapes.dart';
import '../../core/theme/tokens.dart';
import '../../core/user_first.dart';
import '../../core/widgets/file_picture.dart';
import '../../core/widgets/pointer_kind.dart' show KeyHintVisible;
import '../../core/widgets/motion_bits.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/shape_badge.dart';
import '../../core/widgets/sheet_options.dart';
import '../../core/widgets/tag_tile.dart';
import '../../data/db/database.dart' show Place;
import '../../data/providers.dart';
import '../../data/repositories/folders_repository.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/measures_repository.dart';
import '../../domain/folder_guess.dart' show seriesOf;
import '../../domain/food_memory.dart';
import '../../domain/item_kind.dart';
import '../../domain/chart.dart';
import '../../domain/color_lines.dart' show withoutEmptyColors;
import '../../domain/chart_cue.dart';
import '../../domain/language_guess.dart';
import '../../domain/measures.dart' show Measure, ownKey;
import '../../domain/hints.dart';
import '../../domain/line_query.dart';
import '../../domain/models.dart';
import '../../domain/money.dart' show formatTotal;
import '../../domain/note_links.dart' show LinkTarget;
import '../../domain/place_cue.dart' show KnownPlace;
import '../../domain/question_cue.dart';
import '../../domain/reminder_leads.dart' show nextRing;
import '../../domain/search_query.dart';
import '../../domain/tally.dart';
import '../../l10n/app_localizations.dart';
import '../../services/ask_service.dart';
import '../../services/capture_service.dart';
import '../../services/launch_actions.dart' show LaunchAction;
import '../../core/widgets/undo_snack.dart' show actionToastsOn, deskToasts, showNote;
import '../catalog/catalog_screen.dart' show catalogRoute;
import '../folder/folder_sheets.dart';
import '../map/map_screen.dart' show mapRoute;
import '../settings/settings_screen.dart' show aiRoute, settingsRoute;
import '../home/saved_toast.dart';
import '../item/delete_notes.dart' show discardNotes;
import '../places/reminder_permissions.dart';
import '../reminders/lead_sheet.dart';
import 'answer_card.dart';
import 'ask_changes_sheet.dart';
import 'ask_fail_text.dart';
import 'attach_tray.dart';
import 'color_tags.dart';
import 'inline_marks.dart' show keepMarks, withoutEmptyMarks;
import 'line_controller.dart';
import 'line_panel.dart';
import 'smart_punctuation.dart';
import 'wiki_link_edit.dart';
import 'wiki_suggestions.dart';
import 'markdown_bar.dart';
import 'markdown_edit.dart';
import 'math_edit.dart' show mathInput, mathTabKey;
import 'panel_model.dart';
import 'panel_text.dart';
import 'start_card.dart';
import 'picked_files.dart';
import 'voice_session.dart';
import 'voice_wave.dart';
import '../workspace/desk_toast_host.dart';
import '../workspace/workspace_keys.dart' show keyHint;
import '../workspace/workspace_shell.dart' show WorkspaceScope;

const _toastTime = Duration(milliseconds: 3400);
const _changesTime = Duration(seconds: 8);

/// Сколько строка раскрывается на весь экран и сворачивается обратно.
const _lineMorph = Duration(milliseconds: 460);
const _searchDelay = Duration(milliseconds: 90);

/// Вложение в строке: грузится, пока крутится значок, потом галочка.
class _Attached {
  _Attached({required this.key, required this.mime, required this.future, this.thumb});

  /// Файл уже на диске.
  _Attached.ready(PickedFile this.file) : key = file.path, mime = file.mime, future = Future.value(file), thumb = null;

  final String key;
  final String mime;
  final Future<PickedFile> future;
  final Uint8List? thumb;
  PickedFile? file;
}

class _Toast {
  const _Toast({required this.id, required this.icon, required this.message, this.actionLabel, this.onAction, this.detailLabel, this.onDetail, this.busy = false});

  final String? detailLabel;
  final VoidCallback? onDetail;

  /// Дело идёт (поручение модели): крутилка вместо значка, плашка не уходит сама.
  final bool busy;
  final int id;
  final String icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// Живая строка целиком: тень над лентой, плашка «Закинул», панель с поиском
/// и подсказками, галерея, голосовое и редактор на весь экран.
/// Что строка в окне без Activity делает не сама.
class LineElsewhere {
  const LineElsewhere({required this.handOff, required this.micGranted, required this.recording});

  /// Отдать дело окну с Activity вместе с набранным.
  final void Function(LaunchAction action, String text) handOff;

  /// Есть ли право на микрофон: плагин записи без Activity всегда отвечает «нет».
  final Future<bool> Function() micGranted;

  /// Запись началась или кончилась: окну поверх нужна служба с микрофоном, иначе Android
  /// глушит запись (в файле тишина).
  final Future<void> Function(bool on) recording;
}

/// Место строки и панели: отступ от краёв, на широком экране — колонка по центру внизу.
class _DockColumn extends StatelessWidget {
  const _DockColumn({required this.maxWidth, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      ),
    );
  }
}

class LineDock extends ConsumerStatefulWidget {
  const LineDock({
    super.key,
    required this.onOpenItem,
    this.homeFolder,
    this.onRest,
    this.writeOnly = false,
    this.elsewhere,
    this.onboarding = false,
    this.maxWidth = double.infinity,
    this.onSaved,
    this.voiceOutside = false,
    this.canAsk = true,
    this.alwaysConfirm = false,
  });

  /// Говорить «сохранила», даже когда «Сообщения о действиях» выключены. Окно виджета, полка
  /// «Под рукой» и панель браузера стоят поверх чужого экрана: новой заметки там не видно, и
  /// плашка — единственный знак, что она легла.
  final bool alwaysConfirm;

  /// Строка умеет поручения «Попросить ИИ». Окно виджета и полка «Под рукой» закрываются,
  /// как только строка отправила: ответ модели там некому дождаться.
  final bool canAsk;

  /// Микрофон стоит снаружи, в полосе справа (iPhone Duo): строка в покое — одна полоса
  /// «+ · подсказка · раскрыть», без своей кнопки. Набор и запись — как обычно.
  final bool voiceOutside;

  /// Заметки сохранены (строкой с файлами без текста — по одной на файл): холст кладёт их
  /// карточками. Без него строка спрашивает рабочее пространство, не ждёт ли их открытый экран.
  final void Function(List<String> ids)? onSaved;

  /// Строка главной: над ней, пока она пуста, стоит шаг знакомства.
  final bool onboarding;

  /// Ширина строки и панели над ней на широком экране; затемнение — на всё место.
  final double maxWidth;

  final ValueChanged<String> onOpenItem;

  /// Строка внутри папки: кладёт сразу сюда, минуя разбор, и ищет только здесь.
  final FolderCard? homeFolder;

  /// Строка успокоилась: закрыта, пуста, плашка ушла. Окно виджета по этому знаку закрывается.
  final VoidCallback? onRest;

  /// Только закидывать: не искать и не называть ничего из базы — ни заметок, ни папок, ни тегов.
  /// Так работает окно виджета при коде на вход: с рабочего стола строка открыта любому.
  final bool writeOnly;

  /// Строка в окне без Activity (полка «Под рукой»): лоток с камерой и файлами и запрос
  /// микрофона ей недоступны. Вместо них она отдаёт дело сюда вместе с набранным.
  final LineElsewhere? elsewhere;

  @override
  ConsumerState<LineDock> createState() => LineDockState();
}

class LineDockState extends ConsumerState<LineDock> with SingleTickerProviderStateMixin {
  // под замком имена своих мест не показываются: строка узнаёт только виды
  late final LineController _line = LineController(clock: ref.read(clockProvider), workEnd: ref.read(workEndProvider), remindLeads: ref.read(remindLeadsProvider), resolveFolder: _resolveFolder, folderMarks: !widget.writeOnly)
    ..places = widget.writeOnly ? null : _knownPlaces;

  List<KnownPlace> _knownPlaces() => [for (final place in ref.read(placesProvider).value ?? const <Place>[]) (id: place.id, name: place.name, kind: place.kind, label: place.label)];
  late final FocusNode _focus = FocusNode(onKeyEvent: _onKey);
  final _undo = UndoHistoryController();
  final _fieldKey = GlobalKey();
  final List<_Attached> _files = [];

  bool _active = false;
  bool _tray = false;
  bool _full = false;
  bool _sending = false;
  VoiceSession? _voice;

  SearchFound _found = SearchFound.none;
  String _searchKey = '';
  Timer? _searchTimer;
  int _searchRun = 0;
  ItemKind? _filter;
  int _selected = 0;
  bool _manual = false;
  PanelState _panel = PanelState.empty;
  int _shownSelected = 0;

  _Toast? _toast;

  /// Ответ ИИ карточкой: стоит, пока не закроют или не спросят снова.
  AskAnswered? _answer;

  /// Ответ на вопрос из строки по своим записям: он же и в панели.
  (Tally, TallyResult)? _tally;

  /// Съеденное из строки, если вся еда знакома: оно же и в панели.
  ({List<Eaten> food, String? meal})? _eaten;
  Timer? _toastTimer;
  // раскрытие на весь экран: 0 — свёрнута, 1 — во весь экран
  late final AnimationController _morph = AnimationController(vsync: this, duration: _lineMorph)
    ..addStatusListener((_) {
      // панель подсказок ждёт, пока строка доедет, чтобы не выскочить посреди движения
      if (mounted) setState(() {});
    });
  final _cardKey = GlobalKey();
  double? _compactHeight;
  int _toastCount = 0;

  String? _clip;

  /// В буфере есть текст, но строка в окне поверх его не читала: прочтёт по касанию.
  bool _clipUnread = false;
  AssetEntity? _shot;
  Uint8List? _shotThumb;
  final _usedSuggestions = <String>{};
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _line.chooseFolder(widget.homeFolder);
    // поручение не выполнилось, пока прежней строки уже не было: оно возвращается сюда
    // (до подписки на строку: её слушатель зовёт setState, а экрана ещё нет)
    if (widget.canAsk && !widget.writeOnly) {
      _answer = ref.read(askLeftoverProvider).takeAnswer();
      final left = ref.read(askLeftoverProvider).take();
      if (left != null) {
        final folders = ref.read(foldersProvider).value ?? const <FolderCard>[];
        _line.restore(text: left.text, tags: left.chosenTags, folder: folders.where((one) => one.id == left.chosenFolderId).firstOrNull ?? widget.homeFolder, asking: true);
        _files.addAll([for (final file in left.files) _Attached.ready(file)]);
      }
    }
    _line.addListener(_onLine);
    _focus.addListener(_onFocus);
    // картинка из буфера (Ctrl+V) ложится в строку, если её не забрали заметка или холст
    _paste = ref.read(pasteRouterProvider)..fallback(this, _pasted, shown: () => shownOnScreen(this));
    deskToasts.addListener(_onDeskToast);
    unawaited(_cleanVoiceDrafts().catchError((_) {}));
    // в браузере первый поиск иначе сам режет на слова сотни последних заметок: это больше секунды
    if (userFirst.enabled && !widget.writeOnly && !_searchWarmed) {
      _searchWarmed = true;
      _warmTimer = Timer(const Duration(seconds: 3), () => _warmSearch().catchError((_) {}));
    }
  }

  // прогрев поиска — один на приложение, сколько бы строк ни открывали
  static bool _searchWarmed = false;
  Timer? _warmTimer;

  Future<void> _warmSearch() async {
    await userFirst.calm();
    if (!mounted) return;
    // человек начал искать сам — поиск прогреет нужное, прогрев уходит с дороги
    await ref.read(itemsRepositoryProvider).warmSearch(now: _now, stale: () => !mounted || userFirst.busy);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inWorkspace = WorkspaceScope.maybeOf(context) != null;
    // поверх открыли заметку или настройки — фокус уходит. Иначе при возврате Flutter вернёт его
    // строке сам, и вылезет клавиатура: на Android «назад» прячет клавиатуру, а фокус оставляет
    if (ModalRoute.isCurrentOf(context) == false && _focus.hasFocus) _focus.unfocus();
  }

  Future<void> _cleanVoiceDrafts() async {
    final db = ref.read(databaseProvider);
    final waiting = {for (final job in await db.select(db.fileJobs).get()) job.source};
    await cleanVoiceDrafts(_voiceFolder, DateTime.now(), waiting: waiting);
  }

  @override
  void dispose() {
    _paste.release(this);
    _quiet.dispose();
    deskToasts.removeListener(_onDeskToast);
    _searchTimer?.cancel();
    _settleTimer?.cancel();
    _warmTimer?.cancel();
    _toastTimer?.cancel();
    _morph.dispose();
    // строку убрали посреди записи (полку закрыли): службе микрофон больше не нужен
    if (_voice != null) widget.elsewhere?.recording(false).ignore();
    _voice?.dispose();
    _line.dispose();
    _focus.dispose();
    _undo.dispose();
    super.dispose();
  }

  Directory get _voiceFolder => Directory(p.join(ref.read(scratchRootProvider).path, 'tmp'));

  DateTime get _now => ref.read(clockProvider)();

  // одинокие «#» и «@» — начатая метка, а не мысль: закидывать нечего (так же решает панель)
  bool get _hasContent => withoutEmptyColors(withoutEmptyMarks(_line.value).text).replaceAll(RegExp(r'(^|\s)[#@](?=\s|$)'), ' ').trim().isNotEmpty || _files.isNotEmpty;

  // строка под замком холст и базу не заводит: открыть их она не может
  // словарь команд один на язык: по нему же запоминаются разборы строки (queryOf)
  Map<LineCommand, List<String>>? _keys;
  String? _keysLocale;
  bool? _keysAsk;

  Map<LineCommand, List<String>> _commandKeys(L l) {
    final ask = _canAsk;
    if (_keys == null || _keysLocale != l.localeName || _keysAsk != ask) {
      _keys = commandKeys(l, documents: !widget.writeOnly, ask: ask);
      _keysLocale = l.localeName;
      _keysAsk = ask;
    }
    return _keys!;
  }

  /// Поручения ИИ доступны: ключ, разбор включён, поставщику разрешено; не под замком.
  bool get _canAsk => widget.canAsk && !widget.writeOnly && ref.read(askAvailableProvider);

  /// Поручение можно сказать голосом: поставщик расшифровывает и модель речи выбрана.
  bool get _askVoice {
    final ai = ref.read(aiSettingsProvider).value;
    return ai != null && ai.speechModel != null && ai.canTranscribe;
  }

  /// Включить или выключить режим «Попросить ИИ».
  void _setAsking(bool on) {
    if (on && !_canAsk) return;
    _line.asking = on;
    _focus.requestFocus();
    _scheduleSearch();
    setState(() {});
  }

  // язык текста меняется только с разобранным текстом: проверка — раз на него, а не на кадр
  String? _languageText;
  bool _languageUnsupported = false;

  bool get _unsupportedLanguage {
    final text = _line.settledText;
    if (_languageText != text) {
      _languageText = text;
      _languageUnsupported = unsupportedLanguage(text);
    }
    return _languageUnsupported;
  }

  bool get _rested => !_active && _toast == null && _answer == null && _voice == null && !_sending && !_hasContent;
  bool _wasRested = true;

  /// Строка в покое: закрыта, пуста, голос не пишет. Микрофону снаружи строки ([LineDock.voiceOutside])
  /// пока она занята, места нет — у неё своя кнопка.
  ValueListenable<bool> get quiet => _quiet;
  final _quiet = ValueNotifier(true);

  // сама по пробелу встаёт только папка с точно таким именем; по началу имени выбирают в панели,
  // иначе «@Беспроводные » схватит «Беспроводные наушники» и новую папку не создать
  FolderCard? _resolveFolder(String name) {
    // по вставшему чипу было бы видно, что такая папка есть
    if (widget.writeOnly) return null;
    final folders = ref.read(foldersProvider).value ?? const [];
    return folders.where((folder) => normalizeQuery(folder.name) == name).firstOrNull;
  }

  // плашка монитора над строкой: пока она видна, подсказка знакомства уступает ей место
  // строка в рабочем пространстве монитора: помнится с didChangeDependencies — плашка приходит
  // и тогда, когда дерево уже разбирают, а предков у снятого элемента спрашивать нельзя
  bool _inWorkspace = false;

  void _onDeskToast() {
    if (mounted && _inWorkspace) setState(() {});
  }

  late final PasteRouter _paste;

  /// Вставленные файлы — вложениями строки, как из «+».
  Future<void> _pasted(List<XFile> files) async {
    final picked = await Future.wait([for (final file in files) pickedFromXFile(file)]);
    _addPicked(picked);
    if (mounted && !_focus.hasFocus) _focus.requestFocus();
  }

  void _onFocus() {
    // строка в фокусе — вставка из буфера идёт в неё, а не в холст или заметку под ней
    if (_focus.hasFocus) {
      _paste.claim(this, _pasted, shown: () => shownOnScreen(this));
      // есть ли картинка в буфере Android: меню «Вставить» строится сразу, ждать ответа не может
      ref.read(clipboardImagesProvider).refresh().ignore();
    }
    if (_focus.hasFocus && !_active) {
      setState(() {
        _active = true;
        _tray = false;
      });
      _loadSuggestions();
    } else {
      setState(() {});
    }
  }

  // длинный текст разбирается на время, место, папку и язык, когда набор стих
  Timer? _settleTimer;
  static const _settleDelay = Duration(milliseconds: 250);

  void _onLine() {
    // буква в строке — человек занят: фон и пересчёты ждут (UserFirst)
    userFirst.type();
    _manual = false;
    if (_line.text.isEmpty) _filter = null;
    // «/попроси » — команда уходит из текста, строка переходит в режим поручения
    if (!_line.asking && _line.text.startsWith('/') && _canAsk) {
      final parsed = parseCommand(_line.text, _commandKeys(L.of(context)));
      if (parsed.command == LineCommand.ask && RegExp(r'^/\S+\s').hasMatch(_line.text)) {
        _line.asking = true;
        _line.value = TextEditingValue(text: parsed.rest, selection: TextSelection.collapsed(offset: parsed.rest.length));
        return;
      }
    }
    if (!_line.settled) {
      _settleTimer?.cancel();
      _settleTimer = Timer(_settleDelay, () {
        if (mounted) _line.settle();
      });
    }
    _scheduleSearch();
    // заметки для подсказки [[… читаются один раз, когда курсор впервые встал в скобки
    if (_wikiQuery != null && _linkTargets == null) {
      _linkTargets = const [];
      ref.read(itemsRepositoryProvider).linkTargets().then((targets) {
        if (mounted) setState(() => _linkTargets = targets);
      }).ignore();
    }
    setState(() {});
  }

  List<LinkTarget>? _linkTargets;

  /// Набранное в [[… под курсором; под замком подсказки нет — строка ничего из базы не показывает.
  String? get _wikiQuery => widget.writeOnly || !_focus.hasFocus ? null : wikiQueryOf(_line.value);

  void _pickWiki(LinkTarget target) {
    _line.value = completeWikiLink(_line.value, target.title);
    _focus.requestFocus();
  }

  /// «Создать заметку «…»»: заметка с этим заголовком заводится сразу, ссылка в строке закрывается.
  Future<void> _createWiki(String title) async {
    // название — заголовком, текст пустой: как заметка из связи на странице заметки
    final id = await ref.read(captureServiceProvider).capture(CaptureInput(title: title, detectReminder: false, detectPlace: false, here: false));
    if (!mounted) return;
    _linkTargets = [...?_linkTargets, (id: id, title: title, text: '', at: ref.read(clockProvider)(), kind: ItemKind.note)];
    _line.value = completeWikiLink(_line.value, title);
    _focus.requestFocus();
  }

  // поиск идёт по словам без команды, тегов и папок; чипы — фильтр
  void _scheduleSearch() {
    // поручение не ищется: его слова — задание модели, а не запрос к заметкам
    if (!mounted || widget.writeOnly || _line.asking) return;
    final caret = _line.selection.isValid ? _line.selection.extentOffset : _line.text.length;
    if (caretToken(_line.text, caret) != null) return;
    final query = queryOf(_line.text, _commandKeys(L.of(context)));
    // длинный текст ищется по началу: сотни слов в запросе ничего не находят, а считаются долго;
    // дописывание в конец поиск не повторяет
    final searched = searchHead(query.free);
    final key = '${searched.toLowerCase()}|${_line.tags.join(' ')}|${_line.folder?.id}';
    if (key == _searchKey) return;
    _searchKey = key;
    _searchTimer?.cancel();
    if (searched.trim().isEmpty && _line.tags.isEmpty && _line.folder == null) {
      _found = SearchFound.none;
      return;
    }
    final run = ++_searchRun;
    // длинный текст пишут, а не ищут: поиск ждёт настоящей паузы, а не промежутка между буквами
    final delay = _line.text.length > LineController.instantLength ? const Duration(milliseconds: 400) : _searchDelay;
    _searchTimer = Timer(delay, () async {
      // запрос разбирается, когда набор стих, а не на каждую букву: на длинном тексте разбор
      // шёл двадцать миллисекунд на букву (тестировщик 22.11: «лагает, 10 FPS»)
      final search = parseSearch(searched, _now);
      if (search.isEmpty && _line.tags.isEmpty && _line.folder == null) {
        if (mounted && run == _searchRun) setState(() => _found = SearchFound.none);
        return;
      }
      // «рядом» спрашивает, где телефон, только когда его попросили
      final here = search.near ? await ref.read(searchHereProvider)() : null;
      if (!mounted || run != _searchRun) return;
      // в браузере фон ждёт, пока поиск не ответит: база у них одна
      final found = await userFirst.during(
        ref.read(itemsRepositoryProvider).search(query: search, tags: _line.tags, folderId: _line.folder?.id, now: _now, here: here, stale: () => !mounted || run != _searchRun),
      );
      if (mounted && run == _searchRun) setState(() => _found = found);
    });
  }

  Future<void> _loadSuggestions() async {
    if (_line.text.isNotEmpty) return;
    // в браузере буфер сам не читается: иначе каждый заход — окно «разрешить доступ к буферу».
    // Галереи там тоже нет, подсказывать нечего
    if (!ref.read(clipboardPeekProvider)) return;
    // в полке «Под рукой» буфер не читается сам: Android сообщает о каждом чтении. Спрашиваем
    // только, есть ли там текст (без сообщения), а читаем по касанию подсказки
    if (widget.elsewhere != null) {
      final has = await Clipboard.hasStrings().catchError((_) => false);
      if (mounted) setState(() => _clipUnread = has);
      return;
    }
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim() ?? '';
      final url = firstUrl(text);
      final clip = url == null || _usedSuggestions.contains(text) ? null : (text.length < 300 ? text : url.toString());
      if (mounted) setState(() => _clip = clip);
    } catch (_) {
      // буфер недоступен: подсказки просто не будет
    }
    try {
      final permission = await PhotoManager.getPermissionState(requestOption: const PermissionRequestOption());
      if (!permission.hasAccess) return;
      final latest = await PhotoManager.getAssetListRange(
        start: 0,
        end: 1,
        type: RequestType.image,
        filterOption: FilterOptionGroup(orders: const [OrderOption()]),
      );
      final shot = latest.firstOrNull;
      final where = '${shot?.relativePath ?? ''} ${shot?.title ?? ''}'.toLowerCase();
      if (shot == null ||
          _usedSuggestions.contains(shot.id) ||
          !where.contains('screenshot') ||
          _now.difference(shot.createDateTime) > const Duration(minutes: 30)) {
        return;
      }
      // скриншот уже сохранили из галереи: второй раз не зовём
      final items = ref.read(itemsRepositoryProvider);
      final name = shot.title ?? '';
      if (name.isNotEmpty && (await items.hasPicture(name, shot.width, shot.height) || await items.hasPicture(name, shot.height, shot.width))) {
        return;
      }
      final thumb = await galleryThumb(shot);
      if (mounted) {
        setState(() {
          _shot = shot;
          _shotThumb = thumb;
        });
      }
    } catch (_) {
      // галерея недоступна: без подсказки скриншота
    }
  }

  void _activate() {
    if (!_active) _loadSuggestions();
    setState(() => _active = true);
  }

  /// Касание закреплённого тега: строка открывается с его чипом и сразу показывает вещи с ним.
  /// Кнопка «Искать» на экране папки: строка просыпается с клавиатурой.
  void focusLine() {
    _activate();
    _focus.requestFocus();
    // капсула широкого экрана поля не держит: оно встаёт кадром позже
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_focus.hasFocus) _focus.requestFocus();
    });
  }

  /// Микрофон виджета: запись начинается сразу, без касания строки. false — записи нет.
  Future<bool> startVoice() async => _voice != null || await _startVoice();

  /// Камера виджета: готовый снимок встаёт вложением.
  void attach(List<PickedFile> files) => _addPicked(files);

  /// «Попробовать» на карточке шага: пример в строку, как будто его набрали. У первого шага
  /// кнопки нет — там нечего вставлять.
  VoidCallback? _tryOf(StartStep step) {
    final l = L.of(context);
    String? example() => switch (step) {
      StartStep.search => _wordToFind(),
      StartStep.remind => l.startRemindExample,
      StartStep.folder => l.startFolderExample.trim(),
      StartStep.tag => l.startTagExample.trim(),
      StartStep.commands => '/',
      StartStep.stow => null,
    };
    if (example() == null) return null;
    return () {
      ref.read(hintsRepositoryProvider).closeStep().ignore();
      prefill(example()!);
      _focus.requestFocus();
    };
  }

  /// «Что где»: выбранное в памятке сразу пробуется на деле.
  Future<void> _guide() async {
    final l = L.of(context);
    final navigator = Navigator.of(context);
    ref.read(hintsRepositoryProvider).finishSteps().ignore();
    final picked = await showLineGuide(context, top: !DeskMode.of(context));
    if (picked == null || !mounted) return;
    void write(String text) {
      prefill(text);
      _focus.requestFocus();
    }

    switch (picked) {
      case GuidePick.tag:
        write('#');
      case GuidePick.folder:
        write('@');
      case GuidePick.commands:
        write('/');
      case GuidePick.search:
        _wordToFind() == null ? focusLine() : write(_wordToFind()!);
      case GuidePick.remind:
        write(l.startRemindExample);
      case GuidePick.attach:
        _toggleTray();
      case GuidePick.voice:
        await _startVoice();
      case GuidePick.catalog:
        navigator.push(catalogRoute()).ignore();
      case GuidePick.map:
        navigator.push(mapRoute()).ignore();
      case GuidePick.settings:
        navigator.push(settingsRoute()).ignore();
    }
  }

  /// Слово, по которому найдётся последняя заметка: первое от четырёх букв, иначе заголовок.
  String? _wordToFind() {
    final title = (ref.read(recentItemsProvider).value ?? const []).firstOrNull?.title;
    if (title == null || title.trim().isEmpty) return null;
    return RegExp(r'[\p{L}\p{N}]{4,}', unicode: true).firstMatch(title)?[0] ?? title.trim();
  }

  /// Набранное в другом окне (полка «Под рукой») продолжается здесь.
  void prefill(String text) {
    _line.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    _activate();
  }

  /// «+» полки: лоток вложений сразу открыт.
  void openTray() {
    if (!_tray) _toggleTray();
  }

  /// В строке запись голоса или вложения: заново их не наберёшь, случайное касание терять не должно.
  bool get holdsMedia => _voice != null || _files.isNotEmpty;

  void searchTag(String name) {
    _line.reset();
    _line.addTag(name);
    _activate();
    _focus.requestFocus();
  }

  /// Набрать в строке готовый запрос: день из мини-календаря («5 декабря») — строка сразу ищет.
  void searchText(String text) {
    _line.reset();
    _line.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    _activate();
    _focus.requestFocus();
  }

  void _deactivate() {
    _focus.unfocus();
    setState(() {
      _active = false;
      _tray = false;
      _full = false;
    });
  }

  void _showToast(String icon, String message, {String? actionLabel, VoidCallback? onAction, String? detailLabel, VoidCallback? onDetail, bool busy = false, Duration time = _toastTime, bool plain = false}) {
    // обычное действие видно и так: заметка уже в ленте. Прежняя плашка отвечала за прежнее
    if (plain && !actionToastsOn && !widget.alwaysConfirm) return _hideToast();
    _toastTimer?.cancel();
    final id = ++_toastCount;
    setState(
      () => _toast = _Toast(id: id, icon: icon, message: message, actionLabel: actionLabel, onAction: onAction, detailLabel: detailLabel, onDetail: onDetail, busy: busy),
    );
    if (busy) return;
    _toastTimer = Timer(time, () {
      if (mounted && _toast?.id == id) setState(() => _toast = null);
    });
  }

  void _hideToast() {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() => _toast = null);
  }

  // ———————————————— вложения

  void _addPicked(List<PickedFile> picked) {
    if (picked.isEmpty || !mounted) return;
    setState(() {
      for (final file in picked) {
        _files.add(_Attached.ready(file));
      }
      _active = true;
    });
  }

  Future<void> _pick(Future<List<PickedFile>> Function() picker) async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      _addPicked(await picker());
    } on PlatformException {
      showNote(messenger, l.attachFailed);
    }
  }

  void _toggleAsset(AssetEntity asset, Uint8List? thumb) {
    final index = _files.indexWhere((file) => file.key == asset.id);
    if (index >= 0) {
      setState(() => _files.removeAt(index));
      return;
    }
    final mime = asset.mimeType ?? (asset.type == AssetType.video ? 'video/mp4' : 'image/jpeg');
    final attached = _Attached(key: asset.id, mime: mime, thumb: thumb, future: pickedFromAsset(asset));
    setState(() => _files.add(attached));
    attached.future
        .then((file) {
          if (mounted) setState(() => attached.file = file);
        })
        .catchError((Object _) {
          if (mounted) setState(() => _files.remove(attached));
        });
  }

  Future<void> _pasteLink() async {
    final l = L.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final url = firstUrl(data?.text ?? '');
    if (url == null) {
      _showToast('link_off', l.trayNoLink);
      return;
    }
    _line.insertAtCaret(url.toString());
    setState(() => _tray = false);
    _focus.requestFocus();
  }

  Future<void> _useClip() async {
    if (_clipUnread) {
      setState(() => _clipUnread = false);
      final data = await Clipboard.getData(Clipboard.kTextPlain).catchError((_) => null);
      final text = data?.text?.trim() ?? '';
      if (!mounted || text.isEmpty) return;
      _line.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
      _focus.requestFocus();
      return;
    }
    final clip = _clip;
    if (clip == null) return;
    _usedSuggestions.add(clip);
    setState(() => _clip = null);
    _line.value = TextEditingValue(
      text: clip,
      selection: TextSelection.collapsed(offset: clip.length),
    );
    _focus.requestFocus();
  }

  void _useShot() {
    final shot = _shot;
    if (shot == null) return;
    _usedSuggestions.add(shot.id);
    setState(() => _shot = null);
    _toggleAsset(shot, _shotThumb);
  }

  /// Запрос с фильтром — умной папкой на главную: имя по умолчанию сам запрос с заглавной.
  Future<void> _saveSmart() async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final query = _line.text.trim();
    if (query.isEmpty) return;
    final name = await showRenameSheet(context, '${query[0].toUpperCase()}${query.substring(1)}');
    if (name == null || !mounted) return;
    await ref.read(smartFoldersRepositoryProvider).create(name: name, query: query);
    showNote(messenger, l.smartSaved(name.trim()), overDock: true, plain: true);
  }

  // ———————————————— действия

  Future<void> _act() async {
    if (_voice != null) return _stopVoice(keep: true);
    if (_full || _tray) {
      if (_hasContent) await _save();
      return;
    }
    final rows = _panel.rows;
    if (rows.isNotEmpty && rows[_shownSelected.clamp(0, rows.length - 1)] is! ExplainRow) return _actRow(rows[_shownSelected.clamp(0, rows.length - 1)]);
    if (_hasContent) return _save();
    await _startVoice();
  }

  /// Пустое поручение: голосом, если есть чем расшифровать; нет — строка ждёт текст.
  Future<void> _askEmpty() async {
    if (_askVoice) {
      await _startVoice();
    } else {
      // строка уже в фокусе, а клавиатуру могли спрятать: показать её снова
      _focus.requestFocus();
      SystemChannels.textInput.invokeMethod<void>('TextInput.show').ignore();
    }
  }

  Future<void> _actRow(PanelRow row) async {
    final caret = _line.selection.isValid ? _line.selection.extentOffset : _line.text.length;
    final token = caretToken(_line.text, caret);
    switch (row) {
      case SaveRow():
        await _save();
      case ResultRow(:final result):
        _open(result.card.id);
      case TagRow(:final tag):
        if (token != null) _line.replaceRange(token.start, token.end, '');
        _line.addTag(tag.name);
      case NewTagRow(:final name):
        if (token != null) _line.replaceRange(token.start, token.end, '');
        _line.addTag(name);
      case FolderRow(:final folder):
        if (token != null) _line.replaceRange(token.start, token.end, '');
        _line.chooseFolder(folder);
      case NewFolderRow(:final name):
        if (token != null) _line.replaceRange(token.start, token.end, '');
        _line.chooseFolder(await ref.read(foldersRepositoryProvider).create(name));
      case CommandRow(command: LineCommand.ask):
        if (token != null) _line.replaceRange(token.start, token.end, '');
        _setAsking(true);
      case CommandRow(key_: final key):
        if (token != null) _line.replaceRange(token.start, token.end, '/$key ');
      case ChartRow(:final spec, :final title):
        await _createChart(spec, title);
      case AnswerRow():
        await _showRecords();
      case EatenRow():
        await _eat();
      case AskRow(empty: true):
        await _askEmpty();
      case AskRow():
        await _ask();
      case ExplainRow():
        // пояснение ничего не делает: строка остаётся с фокусом, набирай дальше
        _focus.requestFocus();
    }
  }

  void _open(String id) {
    _deactivate();
    widget.onOpenItem(id);
  }

  /// Съеденное из строки, если вся еда знакома; null — считать придётся модели.
  EatenRow? _eatenRow(L l) {
    _eaten = null;
    // в боковой панели браузера база только на чтение
    if (!ref.watch(askWindowProvider)) return null;
    _eaten = eatenCue(_line.text, ref.watch(foodMemoryProvider).value ?? FoodMemory.empty);
    final food = _eaten?.food;
    if (food == null) return null;
    return EatenRow(
      food: [for (final one in food) '${one.food.name} ${chartNumber(l, one.grams)} ${l.unitG}'].join(', '),
      kcal: '${chartNumber(l, food.fold<double>(0, (sum, one) => sum + sumOf(one).kcal))} ${l.unitKcal}',
    );
  }

  /// Записать съеденное в дневник без ИИ. Дневник устроен непонятно — впишет модель, а нет её —
  /// запись ляжет рядом: калории дня сходятся и так.
  Future<void> _eat() async {
    if (_sending) return;
    final l = L.of(context);
    final (:food, :meal) = _eaten!;
    final typed = _line.text;
    final service = ref.read(askServiceProvider);
    final lang = l.localeName.split('_').first;
    final canAsk = widget.canAsk && ref.read(askAvailableProvider);
    setState(() => _sending = true);
    final AskDone? done;
    try {
      done = await service.eat(food, meal: meal, lang: lang, anyway: !canAsk);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
    if (!mounted) return;
    if (done == null) return _ask(text: eatenRequest(food), said: typed);
    Haptics.send().ignore();
    _clearLine();
    DeskMode.of(context) ? _focus.requestFocus() : _deactivate();
    if (done.ids.isNotEmpty) (widget.onSaved ?? WorkspaceScope.maybeOf(context)?.captureTarget?.onSaved)?.call(done.ids);
    _showToast(
      'restaurant',
      askDoneText(l, done),
      actionLabel: l.undo,
      onAction: () async {
        Haptics.restore().ignore();
        _hideToast();
        await service.undo(done!);
        if (!mounted || _line.text.trim().isNotEmpty) return;
        _line.restore(text: typed, tags: const []);
        _activate();
        _focus.requestFocus();
      },
      time: _changesTime,
    );
  }

  /// Записи, из которых сложен ответ в панели. Вопрос остаётся в строке: после «за месяц»
  /// часто спрашивают «за год».
  Future<void> _showRecords() async {
    final (asked, got) = _tally!;
    final titles = await ref.read(itemsRepositoryProvider).titlesOf({for (final one in got.rows) one.itemId});
    if (!mounted) return;
    await showTallyRecords(context, asked: asked, got: got, titles: titles, now: _now, onOpen: _open);
  }

  /// Ответ на вопрос из строки по записям человека; null — это не вопрос или отвечать нечем.
  AnswerRow? _tallyRow(L l, List<Measure> measures) {
    _tally = null;
    if (measures.isEmpty) return null;
    final known = _knownWords[measures] ??= (
      own: {for (final one in measures) if (one.key.startsWith('x:')) one.key},
      spent: {for (final one in measures) if (one.key == 'money' && one.label.isNotEmpty) for (final word in one.label.split(' ')) ownKey(word)},
    );
    final asked = questionCue(_line.text, now: _now, ownKeys: known.own, spentOn: known.spent);
    final got = asked == null ? null : tallyOf(asked, measures, now: _now);
    if (got == null) return null;
    _tally = (asked!, got);
    return AnswerRow(value: tallyValue(l, asked, got, now: _now), note: tallyNote(l, asked, got, now: _now));
  }

  // слова записей собираются один раз на их набор, а не на каждую букву
  static final _knownWords = Expando<({Set<String> own, Set<String> spent})>();

  void _closeAnswer() {
    if (mounted) setState(() => _answer = null);
  }

  Future<void> _keepAnswer(AskAnswered answer) async {
    final l = L.of(context);
    final service = ref.read(askServiceProvider);
    _closeAnswer();
    final done = await service.keepAnswer(answer, sourceReason: l.askSourceReason, lang: l.localeName.split('_').first);
    if (!mounted) return;
    Haptics.send().ignore();
    (widget.onSaved ?? WorkspaceScope.maybeOf(context)?.captureTarget?.onSaved)?.call(done.ids);
    _showToast(
      'auto_awesome',
      askDoneText(l, done),
      actionLabel: l.undo,
      onAction: () async {
        Haptics.restore().ignore();
        _hideToast();
        await service.undo(done);
        if (mounted) setState(() => _answer = answer);
      },
    );
  }

  /// Подсказку про чужой язык скрыли крестиком: до следующей заметки она не вернётся.
  bool _languageHidden = false;

  void _clearLine() {
    _languageHidden = false;
    _line.reset();
    // в папке строка и дальше кладёт сюда
    _line.chooseFolder(widget.homeFolder);
    _undo.value = UndoHistoryValue.empty;
    _files.clear();
    _found = SearchFound.none;
    _searchKey = '';
    _filter = null;
  }

  Future<void> _save() async {
    // Ctrl+Enter и «Закинуть» на весь экран в режиме поручения тоже просят модель
    if (_line.asking) return _ask();
    if (_sending || !_hasContent) return;
    // включили жирный и ничего не написали — знаков в заметке быть не должно
    final written = withoutEmptyMarks(_line.value);
    if (written.text != _line.text) _line.value = written;
    // время и место — по тексту, который уходит, а не по прошлой паузе в наборе
    _settleTimer?.cancel();
    _line.settle();
    final l = L.of(context);
    // «Отменить» вернёт строку такой, какой её набрали, с метками в тексте
    final typed = (text: _line.text, tags: _line.tags, folder: _line.folder);
    final newFolder = _line.takeMarks();
    final query = queryOf(withoutEmptyColors(_line.text), _commandKeys(l));
    final command = query.command;
    final rest = query.rest;
    if (isDocumentCommand(command)) return _createDocument(command!, rest, newFolder);
    final body = switch (command) {
      LineCommand.list => checklistBody(checklistItems(rest)),
      LineCommand.task => '- [ ] ${rest.trim()}',
      _ => rest,
    };
    final snapshot = (
      text: typed.text,
      tags: typed.tags,
      folder: typed.folder,
      dismissed: _line.reminderDismissed,
      placeDismissed: _line.placeDismissed,
      leads: _line.chosenLeads,
      repeat: _line.chosenRepeat,
      files: List.of(_files),
    );
    final leads = _line.reminder == null ? null : _line.leads;
    // плашка обещает ближайший звонок: «напомню сегодня в 11:00» о стрижке в 12
    final reminderAt = leads == null ? null : nextRing(_line.remindAt!, leads, _now);
    setState(() => _sending = true);
    Haptics.send().ignore();
    try {
      if (newFolder != null) _line.chooseFolder(await ref.read(foldersRepositoryProvider).create(newFolder));
      final files = await Future.wait(_files.map((file) => file.future));
      final capture = ref.read(captureServiceProvider);
      // в папке несколько файлов без текста — каждый своей плиткой, как на доске картинок:
      // одной заметкой из трёх фото плитка показывала бы только первое (жалоба 15.11)
      final apart = widget.homeFolder != null && body.trim().isEmpty && files.length > 1;
      CaptureInput inputFor(List<PickedFile> some) => CaptureInput(
        text: body,
        files: some,
        forcedFolderId: _line.folder?.id,
        forcedTagNames: _line.tags,
        detectReminder: !_line.reminderDismissed,
        remindBefore: leads,
        repeat: snapshot.repeat,
        detectPlace: !_line.placeDismissed,
        asIs: command == LineCommand.inbox,
        untitled: some.isEmpty ? null : (at) => untitledFor(l, mime: some.first.mime, fileName: p.basename(some.first.path), at: at),
      );
      final ids = apart ? await capture.captureAll([for (final file in files) inputFor([file])]) : [await capture.capture(inputFor(files))];
      final id = ids.first;
      if (mounted) (widget.onSaved ?? WorkspaceScope.maybeOf(context)?.captureTarget?.onSaved)?.call(ids);
      if (_clip != null && snapshot.text.contains(_clip!)) _usedSuggestions.add(_clip!);
      final saved = await ref.read(itemsRepositoryProvider).get(id);
      // «только закинуть» кладёт по правилам, но куда легло — не говорит
      final folders = widget.writeOnly ? const <FolderCard>[] : ref.read(foldersProvider).value ?? const [];
      final folder = folders.where((one) => one.id == saved?.item.folderId).firstOrNull;
      if (!mounted) return;
      final when = reminderAt == null ? null : formatReminder(l, reminderAt, _now);
      final message = folder != null
          ? (when != null ? l.savedIntoRemind(folder.name, when) : l.savedInto(folder.name))
          : (when != null ? l.savedWithReminder(when) : l.savedToast);
      _clearLine();
      // на компьютере курсор остаётся в строке: следующую мысль пишут сразу, как в
      // мессенджере. На телефоне строка сворачивается и прячет клавиатуру
      if (DeskMode.of(context)) {
        setState(() {
          _tray = false;
          _full = false;
        });
        _focus.requestFocus();
      } else {
        _deactivate();
      }
      _showToast(
        'check',
        message,
        plain: true,
        actionLabel: l.undo,
        onAction: () async {
          Haptics.restore().ignore();
          // текст возвращается до того, как уйдёт плашка: пустой и закрытой строка не бывает ни кадра
          _files
            ..clear()
            ..addAll(snapshot.files);
          _line.restore(
            text: snapshot.text,
            tags: snapshot.tags,
            folder: snapshot.folder,
            reminderDismissed: snapshot.dismissed,
            placeDismissed: snapshot.placeDismissed,
            leads: snapshot.leads,
            repeat: snapshot.repeat,
          );
          _activate();
          _focus.requestFocus();
          _hideToast();
          await discardNotes(providersOf(context), ids);
        },
      );
      // поставил напоминание — тут и спросить уведомления; про место «всегда» скажет карточка на главной
      if (saved?.item.reminderAt != null || saved?.item.remindPlace != null) askNotifications(providersOf(context)).ignore();
      // знакомство: что человек сделал этим сохранением
      ref.read(hintsRepositoryProvider).record([
        StartEvent.stowed,
        if (saved?.item.reminderAt != null || saved?.item.remindPlace != null) StartEvent.reminded,
        if (snapshot.folder != null || newFolder != null) StartEvent.foldered,
        if (snapshot.tags.isNotEmpty) StartEvent.tagged,
        if (command != null) StartEvent.commanded,
      ]).ignore();
    } catch (_) {
      // не сохранилось: строка снова такая, как её набрали
      _line.restore(
        text: typed.text,
        tags: typed.tags,
        folder: typed.folder,
        reminderDismissed: snapshot.dismissed,
        placeDismissed: snapshot.placeDismissed,
        leads: snapshot.leads,
        repeat: snapshot.repeat,
      );
      Haptics.error().ignore();
      if (mounted) showNote(ScaffoldMessenger.of(context), l.saveFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// `/холст План ремонта`, `/база Книги`: документ с именем из строки в выбранной папке
  /// (@папка или папка экрана) и сразу открыт. Прикреплённые файлы остаются в строке.
  Future<void> _createDocument(LineCommand command, String rest, String? newFolder) async {
    final l = L.of(context);
    final typed = (text: _line.text, tags: _line.tags, folder: _line.folder);
    setState(() => _sending = true);
    Haptics.send().ignore();
    try {
      if (newFolder != null) _line.chooseFolder(await ref.read(foldersRepositoryProvider).create(newFolder));
      final kind = command == LineCommand.base ? ItemKind.base : ItemKind.canvas;
      final id = await ref.read(documentsRepositoryProvider).create(kind, title: documentName(l, command, rest), folderId: _line.folder?.id);
      ref.read(hintsRepositoryProvider).record([StartEvent.commanded, if (typed.folder != null || newFolder != null) StartEvent.foldered]).ignore();
      if (!mounted) return;
      final files = List.of(_files);
      _clearLine();
      _files.addAll(files);
      _open(id);
    } on Object {
      _line.restore(text: typed.text, tags: typed.tags, folder: typed.folder, reminderDismissed: _line.reminderDismissed, placeDismissed: _line.placeDismissed);
      Haptics.error().ignore();
      if (mounted) showNote(ScaffoldMessenger.of(context), l.saveFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// График из просьбы: заметка с ним в папке, где лежат сами записи, и сразу открыта.
  /// Такой уже есть — открывается он, а не второй такой же.
  Future<void> _createChart(ChartSpec spec, String title) async {
    if (_sending) return;
    final l = L.of(context);
    setState(() => _sending = true);
    Haptics.send().ignore();
    try {
      final measures = MeasuresRepository(ref.read(databaseProvider));
      final known = await measures.noteWith(spec);
      final lang = l.localeName.split('_').first;
      final goalAt = spec.goal == null ? null : _now;
      final id = known ??
          await ref.read(captureServiceProvider).capture(
            CaptureInput(
              title: title,
              text: chartBlock(spec.copyWith(lang: lang, goalAt: goalAt)),
              forcedFolderId: _line.folder?.id,
              forcedTagNames: _line.tags,
              aiFolderId: await measures.homeOf(spec.of),
              detectReminder: false,
              detectPlace: false,
              // слов в заметке нет: модели раскладывать нечего
              byAi: true,
            ),
          );
      // «график веса до 78 кг» при готовом графике меняет его цель
      if (known != null && spec.goal != null) {
        final note = await ref.read(itemsRepositoryProvider).get(known);
        if (note != null) {
          final next = chartsIn(note.item.body).single.copyWith(goal: spec.goal, goalAt: goalAt);
          await ref.read(itemsRepositoryProvider).setBody(known, replaceChart(note.item.body, 0, next), _now);
        }
      }
      if (!mounted) return;
      final files = List.of(_files);
      _clearLine();
      _files.addAll(files);
      _open(id);
    } on Object {
      Haptics.error().ignore();
      if (mounted) showNote(ScaffoldMessenger.of(context), l.saveFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Поручение модели: строка пустеет сразу (сеть не держит человека), над ней плашка с ходом.
  /// Готово — заметки в ленте и «Отменить»; не вышло — текст снова в строке, в режиме.
  /// [text] — сказанное голосом: строку оно не трогает.
  /// [said] — слова человека, если [text] собран по ним: в плашке и в строке он видит своё.
  Future<void> _ask({String? text, String? said}) async {
    if (_sending) return;
    final l = L.of(context);
    final typed = (text: _line.text, tags: _line.tags, folder: _line.folder);
    // #тег и @папка, не ставшие чипами, — решение человека, как у «Закинуть»
    final newFolder = text == null ? _line.takeMarks() : null;
    final request = (text ?? _line.text).trim();
    if (request.isEmpty) {
      if (text == null) _line.restore(text: typed.text, tags: typed.tags, folder: typed.folder, asking: true);
      return _askEmpty();
    }
    if (newFolder != null) _line.chooseFolder(await ref.read(foldersRepositoryProvider).create(newFolder));
    if (!mounted) return;
    final folder = _line.folder;
    final tags = _line.tags;
    // приложенное уходит вместе с поручением; не вышло — возвращается в строку вместе с текстом
    final files = List.of(_files);
    _clearLine();
    if (DeskMode.of(context)) {
      setState(() {
        _tray = false;
        _full = false;
      });
      _focus.requestFocus();
    } else {
      _deactivate();
    }
    Haptics.send().ignore();
    var cancelled = false;
    void putBack() {
      // за время ответа человек мог начать новую мысль: её не затираем
      if (!mounted || _line.text.trim().isNotEmpty || _files.isNotEmpty) return;
      _files.addAll(files);
      _line.restore(text: said ?? request, tags: tags, folder: folder, asking: said == null);
      _activate();
      _focus.requestFocus();
    }

    _answer = null;
    final shown = (said ?? request).split('\n').first;
    _showToast(
      'auto_awesome',
      l.askWorking(shown.length > 60 ? '${shown.substring(0, 60)}…' : shown),
      busy: true,
      actionLabel: l.undo,
      onAction: () {
        cancelled = true;
        Haptics.restore().ignore();
        _hideToast();
        putBack();
      },
    );
    final service = ref.read(askServiceProvider);
    final leftover = ref.read(askLeftoverProvider);
    final reason = l.askSourceReason, lang = l.localeName.split('_').first;
    final List<PickedFile> picked;
    try {
      // фото из галереи ещё могло готовиться: поручение ждёт его, как и сохранение
      picked = await Future.wait(files.map((file) => file.future));
    } on Object {
      if (cancelled || !mounted) return;
      Haptics.error().ignore();
      _showToast('error', l.attachFailed);
      files.removeWhere((file) => file.file == null);
      putBack();
      return;
    }
    final asked = AskRequest(text: request, chosenFolderId: folder?.id, chosenTags: tags, sourceReason: reason, lang: lang, files: picked);
    var result = await service.run(asked, cancelled: () => cancelled);
    // удалить просят много: спросить можно, только пока строка на экране, иначе не удаляется ничего
    if (result case final AskConfirm many when mounted && !cancelled) {
      _hideToast();
      Haptics.error().ignore();
      if (!await confirmAskDelete(context, many.deleting)) {
        putBack();
        return;
      }
      result = await service.confirm(many);
    }
    // «Отменить» нажали, когда запись уже шла: созданное уходит следом
    if (cancelled) {
      if (result is AskDone) await service.undo(result);
      if (result case AskAnswered(:final saved?)) await service.undo(saved);
      return;
    }
    if (!mounted) {
      // строку закрыли, пока модель думала (ушли из папки): поручение ждёт следующую строку
      if (result is AskFailed || result is AskConfirm) leftover.keep(asked);
      if (result is AskAnswered) leftover.keepAnswer(result);
      return;
    }
    switch (result) {
      case AskAnswered():
        _hideToast();
        Haptics.send().ignore();
        setState(() => _answer = result as AskAnswered);
      case final AskDone done:
        final ids = done.ids;
        if (ids.isNotEmpty) (widget.onSaved ?? WorkspaceScope.maybeOf(context)?.captureTarget?.onSaved)?.call(ids);
        Future<void> undo() async {
          Haptics.restore().ignore();
          _hideToast();
          await service.undo(done);
          putBack();
        }

        final changed = done.changes.isNotEmpty;
        _showToast(
          'auto_awesome',
          askDoneText(l, done),
          actionLabel: l.undo,
          onAction: undo,
          detailLabel: changed ? l.askChangesTitle : null,
          onDetail: !changed
              ? null
              : () async {
                  _hideToast();
                  if (await showAskChanges(context, done, now: _now, onOpen: widget.onOpenItem)) await undo();
                },
          // поправленное готовое — не новая заметка: на взгляд и решение нужно больше времени
          time: changed ? _changesTime : _toastTime,
        );
        final saved = [for (final id in ids) await ref.read(itemsRepositoryProvider).get(id)];
        final reminded = saved.any((one) => one?.item.reminderAt != null) || done.changes.any((one) => one.reminderTo != null && one.reminded);
        if (mounted && reminded) askNotifications(providersOf(context)).ignore();
        ref.read(hintsRepositoryProvider).record(const [StartEvent.stowed, StartEvent.commanded]).ignore();
      case AskFailed(:final reason, :final detail):
        Haptics.error().ignore();
        // чинится в настройках ИИ — кнопка ведёт прямо туда, поручение ждёт в строке
        final inSettings = askFailInSettings(reason);
        _showToast(
          'error',
          askFailText(l, reason, detail: detail, request: shown),
          actionLabel: inSettings ? l.settingsTitle : null,
          onAction: inSettings ? _openAiSettings : null,
        );
        putBack();
      // спрошено выше
      case AskConfirm():
      case AskCancelled():
        break;
    }
  }

  void _openAiSettings() {
    _hideToast();
    Navigator.of(context).push(aiRoute()).ignore();
  }

  Future<void> _append(ResultRow row) async {
    final l = L.of(context);
    final rest = queryOf(withoutEmptyColors(withoutEmptyMarks(_line.value).text), _commandKeys(l)).rest.trim();
    if (rest.isEmpty) return;
    final text = rest[0].toUpperCase() + rest.substring(1);
    final card = row.result.card;
    await ref.read(itemsRepositoryProvider).append(card.id, text, _now);
    if (!mounted) return;
    Haptics.send().ignore();
    _clearLine();
    _deactivate();
    _showToast(
      'edit_note',
      l.appendedTo(card.title),
      plain: true,
      actionLabel: l.actionOpen,
      onAction: () {
        widget.onOpenItem(card.id);
        _hideToast();
      },
    );
  }

  Future<bool> _startVoice() async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final elsewhere = widget.elsewhere;
    // без Activity спросить микрофон некому: с правом пишем здесь, без него — в окне виджета
    if (elsewhere != null && !await elsewhere.micGranted()) {
      _handOff(LaunchAction.voice);
      return false;
    }
    // компьютер без программ записи: сказать, каких, а не «нет доступа к микрофону»
    final missing = VoiceSession.missingTools();
    if (missing.isNotEmpty) {
      showNote(messenger, l.voiceNeedsTools(missing.join(', ')));
      return false;
    }
    await elsewhere?.recording(true);
    final session = VoiceSession(_voiceFolder);
    var started = false;
    try {
      started = await session.start(checked: elsewhere != null);
    } catch (_) {
      started = false;
    }
    if (!started) {
      session.dispose();
      elsewhere?.recording(false).ignore();
      if (elsewhere != null) {
        _handOff(LaunchAction.voice);
      } else {
        showNote(messenger, l.voiceDenied);
      }
      return false;
    }
    Haptics.recordStart().ignore();
    session.addListener(() {
      if (mounted) setState(() {});
    });
    setState(() {
      _voice = session;
      _active = true;
      _tray = false;
    });
    return true;
  }

  Future<void> _stopVoice({required bool keep}) async {
    final session = _voice;
    if (session == null) return;
    setState(() => _voice = null);
    if (!keep) {
      await session.cancel();
      session.dispose();
      widget.elsewhere?.recording(false).ignore();
      return;
    }
    final l = L.of(context);
    final file = await session.stop();
    session.dispose();
    widget.elsewhere?.recording(false).ignore();
    if (file == null || !mounted) return;
    // поручение голосом: запись — только способ сказать, заметкой она не ложится
    if (_line.asking) return _askByVoice(file);
    final id = await ref.read(captureServiceProvider).capture(CaptureInput(files: [file], title: l.voiceTitle));
    if (!mounted) return;
    Haptics.send().ignore();
    _deactivate();
    _showToast(
      'graphic_eq',
      l.voiceSaved,
      plain: true,
      actionLabel: l.undo,
      onAction: () async {
        // плашка уходит после удаления: окно виджета закрывается вслед за ней
        Haptics.restore().ignore();
        await discardNotes(providersOf(context), [id]);
        if (mounted) _hideToast();
      },
    );
  }

  Future<void> _askByVoice(PickedFile file) async {
    final l = L.of(context);
    _showToast('graphic_eq', l.askWorking('…'), busy: true);
    String? said;
    try {
      said = await ref.read(askServiceProvider).transcribe(file.path);
    } on Object {
      said = null;
    }
    // запись поручения не хранится; черновики голоса и так подчищает _cleanVoiceDrafts
    File(file.path).delete().then((_) {}, onError: (_) {}).ignore();
    if (!mounted) return;
    if (said == null || said.isEmpty) {
      Haptics.error().ignore();
      _showToast('error', l.askVoiceFailed);
      return;
    }
    await _ask(text: said);
  }

  void _toggleTray() {
    final open = !_tray;
    if (open && widget.elsewhere != null) return _handOff(LaunchAction.attach);
    if (open) _focus.unfocus();
    setState(() {
      _tray = open;
      _full = false;
      if (open) _active = true;
    });
  }

  /// Дело уходит в другое окно вместе с набранным: здесь строка пустеет, иначе то же
  /// сохранилось бы второй раз следующим касанием кнопки.
  void _handOff(LaunchAction action) {
    final text = _line.text;
    _line.clear();
    _focus.unfocus();
    setState(() => _active = false);
    widget.elsewhere?.handOff(action, text);
  }

  void _setFull(bool on) {
    if (on == _full) return;
    // высота свёрнутой строки снимается до раскрытия: к ней строка и вернётся
    final card = _cardKey.currentContext?.findRenderObject() as RenderBox?;
    if (on && card != null && card.hasSize) _compactHeight = card.size.height;
    setState(() {
      _full = on;
      if (on) {
        _active = true;
        _tray = false;
      }
    });
    // анимация всегда идёт вперёд от начала: и раскрытие, и сворачивание трогаются сразу
    // и мягко садятся, а не играют одну кривую задом наперёд
    _morph.forward(from: 0);
    if (on) _focus.requestFocus();
  }

  void _markdown(MarkdownAction action) {
    _line.value = applyMarkdown(_line.value, action);
  }

  void _lineFormat(LineFormat format) {
    _line.value = applyLineFormat(_line.value, format);
    _focus.requestFocus();
  }

  void _transform(TextEditingValue Function(TextEditingValue value) change) {
    _line.value = change(_line.value);
    _focus.requestFocus();
  }

  void _insertGlyph(String glyph) {
    if (glyph == '/') {
      // команда живёт только в начале строки
      final text = _line.text;
      final next = text.startsWith('/') ? text : (text.isEmpty ? '/' : '/ $text');
      _line.value = TextEditingValue(text: next, selection: const TextSelection.collapsed(offset: 1));
    } else {
      _line.insertAtCaret(glyph);
    }
    _focus.requestFocus();
  }

  void _move(int step) {
    if (_panel.rows.isEmpty) return;
    setState(() {
      _selected = (_shownSelected + step).clamp(_firstPickable, _panel.rows.length - 1);
      _manual = true;
    });
  }

  /// Сколько строка занимает от низа своего места — рабочему пространству сайта: его нижние
  /// окна оставляют под ней это место. На весь экран строка закрывает окна целиком, не сообщаем.
  void _reportSpace() {
    if (!mounted || _full) return;
    final workspace = context.getInheritedWidgetOfExactType<WorkspaceScope>()?.notifier;
    final card = _cardKey.currentContext?.findRenderObject();
    final dock = context.findRenderObject();
    if (workspace == null || card is! RenderBox || dock is! RenderBox || !card.hasSize || !dock.hasSize) return;
    final top = card.localToGlobal(Offset.zero).dy;
    final bottom = dock.localToGlobal(Offset(0, dock.size.height)).dy;
    workspace.reportLine(bottom - top);
  }

  // самая нижняя строка панели, на которую встают стрелки: пояснение не выбирается
  int get _firstPickable => _panel.rows.length > 1 && _panel.rows.first is ExplainRow ? 1 : 0;

  /// Есть ли куда шагнуть курсору стрелкой: строка выше (или ниже) на экране — и после
  /// Enter, и там, где длинный абзац перенёсся сам.
  bool _caretLeavesLine(bool up) {
    final text = _line.text;
    final caret = _line.selection.isValid ? _line.selection.extentOffset : text.length;
    final editable = _focus.context?.findAncestorStateOfType<EditableTextState>()?.renderEditable;
    if (editable != null && editable.hasSize) {
      final row = editable.getLineAtOffset(TextPosition(offset: caret, affinity: _line.selection.affinity));
      return up ? row.start > 0 : row.end < text.length;
    }
    if (up) return caret > 0 && text.lastIndexOf('\n', caret - 1) >= 0;
    return caret < text.length && text.indexOf('\n', caret) >= 0;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final collapsedAtStart = _line.selection.isCollapsed && _line.selection.baseOffset == 0;
    if (key == LogicalKeyboardKey.backspace && collapsedAtStart && _line.dropLastChip()) return KeyEventResult.handled;
    // Tab в формуле — к следующему полю, как в заметке; вне формулы Tab выбирает строку панели
    if (mathTabKey(_line, event) == KeyEventResult.handled) return KeyEventResult.handled;
    // Ctrl+Enter отправляет всегда, и на весь экран тоже
    final control = HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed;
    if (key == LogicalKeyboardKey.enter && !shift && control) {
      _act();
      return KeyEventResult.handled;
    }
    if (_full) {
      if (key == LogicalKeyboardKey.escape) {
        _setFull(false);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final up = key == LogicalKeyboardKey.arrowUp;
    if ((up || key == LogicalKeyboardKey.arrowDown) && _panel.rows.isNotEmpty) {
      // по панели шли стрелками и спустились к самой нижней строке: следующая «вниз»
      // возвращает в текст, курсор идёт строкой ниже, если она есть
      if (_manual && !up && _shownSelected <= _firstPickable) {
        setState(() => _manual = false);
        return _caretLeavesLine(false) ? KeyEventResult.ignored : KeyEventResult.handled;
      }
      // в тексте из нескольких строк стрелка сперва ходит по строкам, в панель — с первой
      // строки вверх и с последней вниз (или когда по панели уже идут стрелками)
      if (_manual || !_caretLeavesLine(up)) {
        _move(up ? 1 : -1);
        return KeyEventResult.handled;
      }
    }
    // на кнопке не «Закинуть», а «Открыть» (найденное выбрано стрелками или само), тег, папка
    // или команда — Enter делает то, что написано на кнопке. На «Закинуть» Enter — новая строка,
    // отправляет Ctrl+Enter (хозяин 09.12)
    // поручение — как «Закинуть»: Enter переносит строку, платный запрос уходит только кнопкой
    // или Ctrl+Enter
    final pickedRow = _panel.rows.isEmpty ? null : _panel.rows[_shownSelected.clamp(0, _panel.rows.length - 1)];
    final sendsLikeSave = pickedRow is SaveRow || pickedRow is ExplainRow || (pickedRow is AskRow && !pickedRow.offer);
    if (key == LogicalKeyboardKey.enter && !shift && pickedRow != null && !sendsLikeSave) {
      _actRow(pickedRow);
      return KeyEventResult.handled;
    }
    // клавиша Enter (физическая или клавиатура, что шлёт её клавишей) слушается той же
    // настройки, что и Enter на экранной клавиатуре
    if (key == LogicalKeyboardKey.enter && !shift && (ref.read(enterSendsProvider).value ?? false)) {
      _act();
      return KeyEventResult.handled;
    }
    // Tab выбирает подсказку, а поручение не отправляет
    if (key == LogicalKeyboardKey.tab && pickedRow != null && !(pickedRow is AskRow && !pickedRow.offer)) {
      _actRow(_panel.rows[_shownSelected]);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      if (_tray) {
        _toggleTray();
      } else if (_line.text.isNotEmpty) {
        _line.clear();
      } else {
        _deactivate();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ———————————————— экран

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final now = _now;
    final caret = _line.selection.isValid ? _line.selection.extentOffset : _line.text.length;
    // ИИ выключили или ключ убрали посреди поручения — строка возвращается в обычный вид
    final canAsk = widget.canAsk && !widget.writeOnly && ref.watch(askAvailableProvider);
    ref.watch(aiSettingsProvider);
    if (!canAsk && _line.asking) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _line.asking = false;
      });
    }
    final keys = _commandKeys(l);
    // «только закинуть» базу не читает: ни теги, ни папки, ни правила в панель не попадают
    final shows = !widget.writeOnly;
    // «составь график веса» строка понимает сама; под замком — нет: график показал бы записи
    (ChartSpec, String)? chart;
    AnswerRow? answer;
    EatenRow? eaten;
    if (shows) {
      final measures = ref.watch(measuresProvider).value ?? const <Measure>[];
      final spec = chartCue(_line.text, ownKeys: {for (final one in measures) if (one.key.startsWith('x:')) one.key});
      if (spec != null) chart = (spec, chartName(l, spec.of, rows: measures));
      answer = spec == null ? _tallyRow(l, measures) : null;
      eaten = spec == null && answer == null ? _eatenRow(l) : null;
    }
    _panel = buildPanel(
      PanelInput(
        text: _line.text,
        caret: caret,
        commandKeys: keys,
        chosenTags: _line.tags,
        chosenFolder: _line.folder,
        attachmentMimes: [for (final file in _files) file.mime],
        tags: shows ? ref.watch(allTagsProvider).value ?? const [] : const [],
        folders: shows ? ref.watch(foldersProvider).value ?? const [] : const [],
        rules: shows ? ref.watch(rulesProvider).value ?? const [] : const [],
        found: _found.results,
        // «Ищу: потратил на · Ремонт · 23 150 лей»
        understood: _found.query.hasFilters
            ? [..._found.query.understood, ?_found.spentFolder, if (_found.total.isNotEmpty) formatTotal(_found.total, L.of(context).localeName)]
            : const [],
        filter: _filter,
        // кнопка обещает ближайший звонок, а не время события
        remindAt: switch (_line.remindAt) {
          final at? => nextRing(at, _line.leads, now),
          null => null,
        },
        folderIndex: shows ? ref.watch(folderIndexProvider).value : null,
        // две прошлые заметки подряд в одной папке: подсказка видит серию, как и сохранение
        series: shows ? seriesOf([for (final card in (ref.watch(recentItemsProvider).value ?? const []).take(2)) (folderId: card.folderId, at: card.createdAt)], now) : null,
        writeOnly: widget.writeOnly,
        settledText: _line.settledText,
        asking: _line.asking,
        canAsk: canAsk,
        chart: chart,
        answer: answer,
        eaten: eaten,
      ),
    );
    final rows = _panel.rows;
    _shownSelected = !_manual || _selected >= rows.length ? _panel.pick : _selected;
    // курсор в [[…: над полем список заметок, поиск строки не мешает
    final showPanel = _active && !_full && !_morph.isAnimating && _voice == null && _wikiQuery == null && (_tray || rows.isNotEmpty);
    final shade = showPanel || _full;
    // шаг знакомства — пока строка пуста и над ней ничего нет; набор, плашка и голос его прячут
    final hints = widget.onboarding ? ref.watch(hintsProvider).value : null;
    final step = hints == null ? null : visibleStep(hints, today: ref.read(hintsRepositoryProvider).today);
    final deskToast = WorkspaceScope.maybeOf(context) != null && deskToasts.value != null;
    final showStep = step != null && !showPanel && !_full && _voice == null && _toast == null && !deskToast && !_sending && !_hasContent;
    // нашлось то, что человек набрал сам, — шаг «поиск» сделан
    if (rows.any((row) => row is ResultRow) && !ref.read(hintsRepositoryProvider).state.done.contains(StartEvent.found)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(hintsRepositoryProvider).record(const [StartEvent.found]).ignore();
      });
    }
    final rest = queryOf(_line.text, keys).rest;
    // знак «успокоилась» уходит после кадра: плашка, вставшая следом за закрытием, его отменяет
    final rested = _rested;
    if (rested && !_wasRested && widget.onRest != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _rested) widget.onRest?.call();
      });
    }
    _wasRested = rested;
    final quiet = !_active && _voice == null && !_hasContent && !_full && !_tray;
    if (_quiet.value != quiet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _quiet.value = quiet;
      });
    }

    // всё, что показывает строка, собирается здесь, а не в LayoutBuilder ниже: высота у строки
    // меняется на каждом кадре выезда клавиатуры, и LayoutBuilder пересобирал бы поле, кнопки и
    // панель каждый кадр. Одни и те же виджеты Flutter второй раз не строит
    // на мониторе плашки приложения — пилюлей над всем, что строка показывает сверху
    final deskToastHost = !_full && WorkspaceScope.maybeOf(context) != null ? const DeskToastHost() : null;
    final toastView = _full ? null : _toastView();
    final shownAnswer = _full || showPanel || _toast != null ? null : _answer;
    final answerView = _full ? null : _answerView(shownAnswer);
    // в редакторе на весь экран панели нет, строка забирает всю высоту
    final panelView = _full
        ? null
        : Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              reverseDuration: const Duration(milliseconds: 180),
              switchInCurve: Motion.spatial,
              switchOutCurve: Motion.emphasizedAccelerate.flipped,
              layoutBuilder: (current, previous) => Stack(alignment: Alignment.bottomCenter, children: [...previous, ?current]),
              transitionBuilder: riseTransition,
              child: !showPanel
                  ? (showStep
                        // место панели отдаёт всю высоту: карточка прижата к строке своей высотой
                        ? Align(
                            key: ValueKey('step-${step.name}'),
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: StartCard(step: step, onSkip: () => ref.read(hintsRepositoryProvider).finish().ignore(), onTry: _tryOf(step), onGuide: _guide),
                            ),
                          )
                        : const SizedBox(key: ValueKey('none'), width: double.infinity))
                  : Padding(
                      key: ValueKey(_tray ? 'tray' : 'panel'),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _tray
                          ? Container(
                              decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(Radii.card)),
                              padding: const EdgeInsets.all(6),
                              child: AttachTray(
                                gallery: ref.watch(galleryInTrayProvider),
                                // камеру открывает система телефона; сайт на телефоне — тоже
                                camera: defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS,
                                selected: [for (final file in _files) file.key],
                                onToggle: _toggleAsset,
                                onPickMedia: () => _pick(pickGalleryMedia),
                                onCamera: () => _pick(pickCameraPhoto),
                                onVideo: () => _pick(pickCameraVideo),
                                onFiles: () => _pick(pickAnyFiles),
                                onLink: _pasteLink,
                              ),
                            )
                          : LinePanel(
                              state: _panel,
                              selected: _shownSelected,
                              rest: rest,
                              now: now,
                              filesRoot: ref.watch(filesRootProvider),
                              filter: _filter,
                              onFilter: (kind) => setState(() {
                                _filter = kind;
                                _manual = false;
                              }),
                              onTap: (index) => _actRow(rows[index]),
                              onAppend: _append,
                              onSmartFolder: _found.query.hasFilters && _found.results.isNotEmpty ? _saveSmart : null,
                            ),
                    ),
            ),
          );
    // на сайте окна над строкой оставляют под ней столько места, сколько она занимает
    // сейчас: меряем карточку после каждой смены её размера
    final composer = NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _reportSpace());
        return true;
      },
      child: SizeChangedLayoutNotifier(child: _composer(l, now)),
    );

    return PopScope(
      canPop: !_active,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_voice != null) {
          _stopVoice(keep: false);
        } else if (_full) {
          _setFull(false);
        } else {
          _deactivate();
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !shade,
              child: AnimatedOpacity(
                opacity: shade ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                curve: Motion.emphasized,
                child: GestureDetector(
                  onTap: _full ? () => _setFull(false) : _deactivate,
                  child: ColoredBox(color: Tokens.background.withValues(alpha: 0.72), child: const SizedBox.expand()),
                ),
              ),
            ),
          ),
          // панель и кнопки строки — часть поля ввода: в браузере и на компьютере щелчок по ним иначе
          // считался бы щелчком мимо поля, оно теряло фокус на нажатии, панель перестраивалась, и к
          // отпусканию «Открыть» становилась «Закинуть» — сохранялась новая заметка вместо открытия
          Positioned.fill(
            child: TextFieldTapRegion(
              child: SafeArea(
              child: _DockColumn(
                maxWidth: widget.maxWidth,
                child: LayoutBuilder(
                  builder: (context, constraints) => Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ?deskToastHost,
                      ?toastView,
                      if (answerView != null) Flexible(child: answerView),
                      ?panelView,
                      // раскрытие и сворачивание ведёт сама высота карточки, кадр за кадром,
                      // пружинкой макета в обе стороны; выше экрана перелёт не пускаем
                      AnimatedBuilder(
                        animation: _morph,
                        builder: (context, child) {
                          final compact = _compactHeight ?? 0;
                          final from = _full ? compact : constraints.maxHeight;
                          final to = _full ? constraints.maxHeight : compact;
                          final height = _full || _morph.isAnimating
                              // ниже свёрнутой высоты не проваливается: туда не влезает содержимое
                              ? (from + (to - from) * Motion.spatial.transform(_morph.value)).clamp(compact, constraints.maxHeight)
                              : null;
                          return SizedBox(key: _cardKey, height: height, child: child);
                        },
                        child: composer,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toastView() {
    final toast = _toast;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      reverseDuration: const Duration(milliseconds: 200),
      switchInCurve: Motion.spatial,
      switchOutCurve: Motion.emphasizedAccelerate.flipped,
      transitionBuilder: riseTransition,
      child: toast == null
          ? const SizedBox(key: ValueKey('no-toast'), width: double.infinity)
          : Padding(
              key: ValueKey(toast.id),
              padding: const EdgeInsets.only(bottom: 8),
              child: SavedToast(icon: toast.icon, message: toast.message, actionLabel: toast.actionLabel, onAction: toast.onAction, detailLabel: toast.detailLabel, onDetail: toast.onDetail, busy: toast.busy),
            ),
    );
  }

  Widget _answerView(AskAnswered? answer) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 200),
    switchInCurve: Motion.emphasizedDecelerate,
    switchOutCurve: Motion.emphasizedAccelerate.flipped,
    transitionBuilder: riseTransition,
    child: answer == null
        ? const SizedBox(key: ValueKey('no-answer'), width: double.infinity)
        : Padding(
            key: ObjectKey(answer),
            padding: const EdgeInsets.only(bottom: 8),
            child: AnswerCard(
              answer: answer,
              now: _now,
              onOpen: _open,
              onKeep: () => _keepAnswer(answer),
              onUndo: () {
                Haptics.restore().ignore();
                ref.read(askServiceProvider).undo(answer.saved!).ignore();
                _closeAnswer();
              },
              onClose: _closeAnswer,
            ),
          ),
  );

  Widget _composer(L l, DateTime now) {
    final text = Theme.of(context).textTheme;
    final chips = _chips(l, now);
    final fieldStyle = text.bodyLarge!.copyWith(fontSize: 16, height: 1.45, color: Tokens.onSurface);
    final field = Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: TextField(
        controller: _line,
        focusNode: _focus,
        undoController: _undo,
        minLines: _full ? null : 1,
        maxLines: _full ? null : 6,
        expands: _full,
        textAlignVertical: TextAlignVertical.top,
        keyboardType: TextInputType.multiline,
        // Enter — новая строка, отправляет «Закинуть»; в свёрнутой строке Enter может
        // отправлять, если так выбрано в настройках. На весь экран Enter всегда новая строка
        textInputAction: !_full && (ref.watch(enterSendsProvider).value ?? false) ? TextInputAction.send : TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _act(),
        // строка не теряет фокус после «Вставить», клавиатура остаётся
        onEditingComplete: () {},
        onTap: _activate,
        // картинка с клавиатуры телефона (Gboard) и «Вставить» из меню — вложением, как из «+»
        contentInsertionConfiguration: ref.watch(keyboardContentProvider),
        contextMenuBuilder: ref.watch(pasteMenuProvider),
        cursorColor: Tokens.accent,
        style: fieldStyle,
        // второй «[» дописывает «]]»; под замком подсказки нет, но скобки закрываются; << >> -- — в « » —
        inputFormatters: [
          // Enter продолжает список, как в заметке (хозяин 09.12: в строке не продолжал)
          TextInputFormatter.withFunction(guardColorTags),
          TextInputFormatter.withFunction(continueLists),
          // Enter посреди оформления: у каждой строки свои знаки и теги, иначе они вылезали текстом
          TextInputFormatter.withFunction(keepMarks),
          TextInputFormatter.withFunction(tidyColorLines),
          TextInputFormatter.withFunction(closeWikiBrackets),
          // формулы набираются так же, как в заметке: пары, сокращения, дробь
          TextInputFormatter.withFunction(mathInput),
          TextInputFormatter.withFunction(smartPunctuation),
        ],
        decoration: InputDecoration.collapsed(
          hintText: _line.asking ? l.askHint : (_full ? l.fullHint : (widget.homeFolder != null ? l.dropHere : (widget.writeOnly ? l.composerHintNoSearch : l.composerHint))),
          hintMaxLines: _full ? null : 1,
          hintStyle: fieldStyle.copyWith(color: Tokens.muted),
        ),
      ),
    );

    // широкий экран в покое: капсула в одну строку, как в макете; касание раскрывает строку
    final capsule = widget.maxWidth.isFinite && !_active && !_hasContent && _voice == null && !_full && !_tray;
    // микрофон снаружи: в покое строка в одну полосу
    final row = widget.voiceOutside && !capsule && !_active && !_hasContent && _voice == null && !_full && !_tray;

    // фон со скруглёнными углами снаружи, рамка роста внутри: растёт сама карточка, как height
    // в макете (0,46 с пружинкой), а не обрезанная рамкой копия с плоскими углами
    return AnimatedContainer(
      key: const ValueKey('composer'),
      duration: widget.maxWidth.isFinite ? Motion.long : const Duration(milliseconds: 250),
      curve: Motion.emphasized,
      transform: Matrix4.translationValues(0, _drag * 0.35, 0),
      decoration: BoxDecoration(color: Tokens.containerHighest, borderRadius: BorderRadius.circular(capsule || row ? 100 : Radii.card)),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        // во время раскрытия высоту ведёт сама анимация раскрытия; ноль Flutter не принимает.
        // На широком экране — без пружины: там всё движется мягко
        duration: _full || _morph.isAnimating ? const Duration(milliseconds: 1) : const Duration(milliseconds: 460),
        curve: widget.maxWidth.isFinite ? Motion.emphasized : Motion.spatial,
        alignment: Alignment.bottomCenter,
        child: capsule ? _capsule(l) : row ? _row(l) : Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Column(
            mainAxisSize: _full ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _grip(l),
              // панель разметки выезжает за 0,42 с, когда строка уже раскрылась, и уходит сразу
              // при сворачивании: пока строка едет, ей не хватает места
              AnimatedSize(
                duration: _full ? const Duration(milliseconds: 420) : const Duration(milliseconds: 1),
                curve: Motion.emphasized,
                child: AnimatedOpacity(
                  opacity: _full && !_morph.isAnimating ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: _full && !_morph.isAnimating ? MarkdownBar(onAction: _markdown, onLineFormat: _lineFormat, onTransform: _transform, undo: _undo, field: _line) : const SizedBox(width: double.infinity),
                ),
              ),
              // рост под чипы ведёт рамка всей строки; край не маской (она перерисовывает слой
              // каждый кадр и рвёт анимацию на телефоне), а наложенным градиентом цвета строки
              // чужой язык, а ни время, ни место не нашлись: время цифрами понимается на любом.
              // Строкой, а не чипом: длинный текст в ряду чипов увёл бы крестик за край
              if (!_languageHidden && _line.reminder == null && _line.placeCue == null && _unsupportedLanguage)
                _LanguageHint(text: l.lineLanguageHint, hideTooltip: l.lineLanguageHide, onHide: () => setState(() => _languageHidden = true)),
              if (_wikiQuery case final query?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
                  child: WikiSuggestions(query: query, targets: _linkTargets ?? const [], onPick: _pickWiki, onCreate: _createWiki, maxHeight: 232),
                ),
              if (chips.isNotEmpty)
                Stack(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(4, 2, 24, 8),
                      child: Row(
                        children: [for (final chip in chips) Padding(padding: const EdgeInsets.only(right: 8), child: chip)],
                      ),
                    ),
                    Positioned(top: 0, bottom: 0, right: 0, width: 28, child: EdgeFade(color: Tokens.containerHighest, toRight: true)),
                  ],
                ),
              // поле всегда в одном и том же месте дерева: иначе Flutter пересоздаёт его,
              // фокус теряется, клавиатура уходит
              Flexible(
                fit: _full ? FlexFit.tight : FlexFit.loose,
                child: Visibility(
                  visible: _voice == null,
                  maintainState: true,
                  child: KeyedSubtree(key: _fieldKey, child: field),
                ),
              ),
              _controls(l),
            ],
          ),
        ),
      ),
    );
  }

  /// Капсула широкого экрана: подсказка, Ctrl K, вложение, голос и кнопка. Поля в ней нет —
  /// касание раскрывает строку, и поле встаёт уже в ней.
  Widget _capsule(L l) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      key: const ValueKey('capsule'),
      height: 60,
      child: Row(
        children: [
          Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.text,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: focusLine,
                child: Padding(
                  padding: const EdgeInsets.only(left: 22),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _line.asking ? l.askHint : (widget.homeFolder != null ? l.dropHere : l.composerHint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge!.copyWith(fontSize: 16, color: Tokens.muted),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // на iPad — только с подключённой клавиатурой
          KeyHintVisible(
            apple: ref.watch(onAppleProvider),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(7)),
              child: Text(keyHint('Ctrl+K', apple: ref.watch(onAppleProvider)), style: text.labelSmall!.copyWith(color: Tokens.muted)),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l.composerAttach,
            onPressed: () {
              _activate();
              if (!_tray) _toggleTray();
            },
            style: IconButton.styleFrom(fixedSize: const Size.square(44), foregroundColor: Tokens.onSurfaceVariant),
            icon: Icon(symbolIcon('attach_file'), size: 20),
          ),
          IconButton(
            tooltip: l.voiceRecord,
            onPressed: _act,
            style: IconButton.styleFrom(fixedSize: const Size.square(44), foregroundColor: Tokens.onSurfaceVariant),
            icon: Icon(symbolIcon('mic'), size: 20),
          ),
          const SizedBox(width: 2),
          Tooltip(
            message: l.actionStow,
            child: Material(
              color: Tokens.accent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: focusLine,
                child: SizedBox.square(dimension: 44, child: Icon(symbolIcon('arrow_upward'), size: 20, color: Tokens.onAccent)),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  /// Строка в одну полосу, когда микрофон снаружи: «+», подсказка, «раскрыть». Касание подсказки
  /// открывает строку с клавиатурой.
  Widget _row(L l) {
    return SizedBox(
      key: const ValueKey('line-row'),
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 6),
          _AddButton(
            open: false,
            tooltip: l.composerAttach,
            onTap: () {
              _activate();
              _toggleTray();
            },
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: focusLine,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _line.asking ? l.askHint : (widget.homeFolder != null ? l.dropHere : (widget.writeOnly ? l.composerHintNoSearch : l.composerHint)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 16, color: Tokens.muted),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.fullExpand,
            onPressed: () {
              _activate();
              _setFull(true);
            },
            style: IconButton.styleFrom(fixedSize: const Size.square(44), foregroundColor: Tokens.onSurfaceVariant),
            icon: Icon(symbolIcon('open_in_full'), size: 20),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  Widget _grip(L l) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _setFull(!_full),
      onVerticalDragUpdate: (details) => setState(() => _drag = (_drag + details.delta.dy).clamp(-40, 40)),
      onVerticalDragEnd: (_) {
        final drag = _drag;
        setState(() => _drag = 0);
        // вверх раскрывает, вниз сворачивает
        if (drag < -24 && !_full) _setFull(true);
        if (drag > 24 && _full) _setFull(false);
      },
      child: Semantics(
        button: true,
        label: _full ? l.fullCollapse : l.fullExpand,
        child: SizedBox(
          height: 16,
          child: Center(
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(color: Tokens.outline, borderRadius: BorderRadius.circular(2)),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _chips(L l, DateTime now) {
    final chips = <Widget>[];
    // своя папка экрана чипом не висит: и так видно, где находишься
    final folder = _line.folder?.id == widget.homeFolder?.id ? null : _line.folder;
    final plan = _panel.plan;
    // режим поручения — первым чипом: видно, что строка сейчас просит модель, а не закидывает
    if (_line.asking) {
      chips.add(
        _LineChip(
          key: const ValueKey('ask'),
          leading: ShapeBadge(
            shape: BadgeShape.cookie9,
            size: 26,
            color: Tokens.accent,
            child: Icon(symbolIcon('auto_awesome', filled: true), size: 16, color: Tokens.onAccent),
          ),
          label: l.askChip,
          removeTooltip: l.removeChip,
          onRemove: () => _setAsking(false),
        ),
      );
    }
    if (folder != null) {
      chips.add(
        _LineChip(
          key: ValueKey('f${folder.id}'),
          leading: ShapeBadge(
            shape: BadgeShape.values.asNameMap()[folder.shape] ?? BadgeShape.squircle,
            size: 26,
            color: Tokens.accent,
            child: Icon(symbolIcon(folder.icon, filled: true), size: 16, color: Tokens.onAccent),
          ),
          label: folder.name,
          removeTooltip: l.removeChip,
          onRemove: () => _line.chooseFolder(null),
        ),
      );
    } else if (_full && !_morph.isAnimating && _line.folder == null && !widget.writeOnly) {
      // догадки редактора появляются, когда строка раскрылась: пока едет, им нет места
      final guess = plan?.folder;
      chips.add(_DestChip(key: const ValueKey('dest'), icon: guess?.icon ?? 'inbox', label: guess?.name ?? l.fullPickFolder, onTap: _pickFolder));
    }
    // свой значок у чипа выдал бы, что тег уже есть
    final tags = [if (!widget.writeOnly) ...?ref.watch(allTagsProvider).value];
    final filesRoot = ref.watch(filesRootProvider);
    for (final name in _line.tags) {
      final tag = tags.where((one) => one.name == name).firstOrNull;
      chips.add(
        _LineChip(
          key: ValueKey('#$name'),
          leading: TagTile(kind: tag?.iconKind ?? TagIconKind.symbol, value: tag?.iconValue ?? 'tag', filesRoot: filesRoot, size: 26),
          label: name,
          removeTooltip: l.removeChip,
          onRemove: () => _line.removeTag(name),
        ),
      );
    }
    if (_full && !_morph.isAnimating && plan != null) {
      // теги, которые строка поставит сама: пунктиром, касание закрепляет
      for (final tag in plan.autoTags) {
        chips.add(_AutoChip(key: ValueKey('a$tag'), label: tag, tooltip: l.pinTag, onTap: () => _line.addTag(tag)));
      }
    }
    final remindAt = _line.remindAt;
    if (remindAt != null) {
      final repeat = _line.repeat;
      final leads = _line.leads;
      final ownLeads = leads.length != 1 || leads.single != 0;
      chips.add(
        _LineChip(
          key: const ValueKey('reminder'),
          leading: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: Tokens.accent, borderRadius: BorderRadius.circular(9)),
            child: Icon(symbolIcon('alarm', filled: true), size: 17, color: Tokens.onAccent),
          ),
          // событие: его время и отметки, касание меняет отметки до отправки
          label: repeat == null && !ownLeads
              ? l.composerRemind(formatReminder(l, remindAt, now))
              : [sentence(formatReminder(l, remindAt, now)), if (repeat != null) repeatLabel(l, repeat), if (ownLeads) leadsLabel(l, leads)].join(' · '),
          removeTooltip: l.composerRemoveReminder,
          onRemove: _line.dismissReminder,
          onTap: () => _pickLeads(remindAt),
          tapTooltip: l.leadTitle,
        ),
      );
    }
    final place = _line.placeCue;
    if (place != null) {
      chips.add(
        _LineChip(
          key: const ValueKey('place'),
          leading: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: Tokens.accent, borderRadius: BorderRadius.circular(9)),
            child: Icon(symbolIcon('location_on', filled: true), size: 17, color: Tokens.onAccent),
          ),
          label: remindPlaceLabel(l, place.kind, name: place.placeName, day: _line.placeDay, now: _now),
          removeTooltip: l.composerRemovePlace,
          onRemove: _line.dismissPlace,
        ),
      );
    }
    for (final file in _files) {
      chips.add(_AttachmentTile(key: ValueKey('p${file.key}'), attached: file, tooltip: l.removeAttachment, onTap: () => setState(() => _files.remove(file))));
    }
    final suggest = chips.isEmpty && _active && !_full && !_tray && _voice == null && _line.text.isEmpty;
    if (suggest && (_clip != null || _clipUnread)) {
      final address = _clip == null ? null : firstUrl(_clip!)?.host;
      final host = address == null ? '' : sourceName(address);
      chips.add(
        _Suggestion(
          key: const ValueKey('sclip'),
          leading: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: Tokens.accent, shape: BoxShape.circle),
            child: Icon(symbolIcon('content_paste'), size: 18, color: Tokens.onAccent),
          ),
          label: _clip == null ? l.suggestPaste : l.suggestClip,
          hint: host,
          onTap: _useClip,
        ),
      );
    }
    if (suggest && _shot != null) {
      final minutes = now.difference(_shot!.createDateTime).inMinutes;
      chips.add(
        _Suggestion(
          key: const ValueKey('sshot'),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 32,
              child: _shotThumb == null ? ColoredBox(color: Tokens.graphite) : Image.memory(_shotThumb!, fit: BoxFit.cover),
            ),
          ),
          label: l.suggestShot,
          hint: minutes < 1 ? l.justNow : l.minutesAgo(minutes),
          onTap: _useShot,
        ),
      );
    }
    return chips;
  }

  /// За сколько напомнить о событии в [at]: выбор до отправки.
  Future<void> _pickLeads(DateTime at) async {
    // лист снимает фокус со строки; набирали — набор продолжается
    final typing = _focus.hasFocus;
    await showLeadSheet(context, at: at, leads: _line.leads, now: _now, onChanged: _line.chooseLeads, repeat: _line.repeat, onRepeat: _line.chooseRepeat);
    if (typing && mounted) _focus.requestFocus();
  }

  Future<void> _pickFolder() async {
    final l = L.of(context);
    final folders = ref.read(foldersProvider).value ?? const [];
    // лист перекрывает строку и снимает с неё фокус; набирали — набор продолжается после выбора
    final typing = _focus.hasFocus;
    final picked = await showOptionsSheetWith<FolderCard?>(
      context,
      (sheet) => FolderPickerSheet(title: l.folderPickTitle, folders: folders, onNew: () => askNewFolder(sheet, ref)),
    );
    if (picked != null) _line.chooseFolder(picked);
    if (typing && mounted) _focus.requestFocus();
  }

  Widget _controls(L l) {
    final rows = _panel.rows;
    final voice = _voice;
    final String label;
    final String icon;
    final picked = rows.isEmpty ? null : rows[_shownSelected.clamp(0, rows.length - 1)];
    final asked = _line.text.trim().isNotEmpty;
    // в режиме кнопка просит модель, только когда её дело — поручение: на подсказке #тега
    // или @папки она вставляет их, как вне режима
    final askNow = _line.asking && (voice != null || ((_full || _tray) && asked) || (picked is AskRow && !picked.empty));
    if (askNow) {
      (label, icon) = (l.actionAsk, 'auto_awesome');
    } else if (_line.asking && !asked && voice == null && (picked == null || picked is AskRow)) {
      // пустое поручение говорят голосом; без модели речи кнопка зовёт клавиатуру
      (label, icon) = ('', _askVoice ? 'mic' : 'keyboard');
    } else if (voice != null || _full) {
      (label, icon) = (l.actionStow, 'arrow_upward');
    } else if (_tray) {
      (label, icon) = _hasContent ? (l.actionStow, 'arrow_upward') : ('', 'mic');
    } else if (rows.isNotEmpty && (rows[_shownSelected.clamp(0, rows.length - 1)] is! ExplainRow || !_hasContent)) {
      final action = actionOf(l, rows[_shownSelected.clamp(0, rows.length - 1)]);
      (label, icon) = (action.label, action.icon);
    } else {
      (label, icon) = _hasContent ? (l.actionStow, 'arrow_upward') : ('', 'mic');
    }

    // знаки # @ / уступают место подписи кнопки, когда ряд не вмещает всё
    final scaler = MediaQuery.textScalerOf(context);
    final labelWidth = label.isEmpty
        ? 0.0
        : (TextPainter(
            text: TextSpan(
              text: label,
              style: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            textScaler: scaler,
            textDirection: TextDirection.ltr,
          )..layout()).width;
    return LayoutBuilder(
      builder: (context, constraints) {
        // место под знаки — без подписи кнопки и «раскрыть»; искорке нужен четвёртый, она выпадает первой
        final room = constraints.maxWidth - 44 - 48 - (labelWidth + 58);
        final glyphsFit = room >= 3 * 34;
        final askToggle = _canAsk && room >= 4 * 34;
        return Row(
          children: [
            _AddButton(open: _tray, tooltip: l.composerAttach, onTap: _toggleTray),
            if (voice != null)
              Expanded(
                child: _Recording(session: voice, cancelTooltip: l.voiceCancel, onCancel: () => _stopVoice(keep: false)),
              )
            else ...[
              // знаки раздвигаются за 0,4 с и проявляются за 0,2 с
              AnimatedSize(
                duration: const Duration(milliseconds: 400),
                curve: Motion.emphasized,
                child: AnimatedOpacity(
                  opacity: _active && glyphsFit ? 1 : 0,
                  duration: Motion.short,
                  child: _active && glyphsFit
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // папку «только закинуть» не выбирает: знака «@» нет
                            for (final glyph in ['#', if (!widget.writeOnly) '@', '/']) _GlyphButton(glyph: glyph, onTap: () => _insertGlyph(glyph)),
                            if (askToggle) _AskToggle(on: _line.asking, label: l.askChip, onTap: () => _setAsking(!_line.asking)),
                          ],
                        )
                      : const SizedBox(height: 44),
                ),
              ),
            ],
            if (voice != null)
              // кнопка своей ширины у правого края, остальное — записи. Flexible рядом с Expanded
              // делил ряд пополам: на широкой строке кнопка висела посередине, а на телефоне 320
              // подпись резалась («Закину…»). Кнопке — всё, кроме наименьшей ширины записи
              // (крестик, точка, время; волна берёт остаток), и не меньше половины ряда, как было
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(0, math.max((constraints.maxWidth - 44) / 2, constraints.maxWidth - 44 - _Recording.minWidth))),
                child: SendButton(label: label, icon: icon, tooltip: label, busy: _sending, onTap: _act),
              )
            else
              // на узком экране сжимается подпись кнопки, а не ряд
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: _full ? l.fullCollapse : l.fullExpand,
                      onPressed: () => _setFull(!_full),
                      style: IconButton.styleFrom(fixedSize: const Size.square(44), foregroundColor: Tokens.onSurfaceVariant),
                      icon: Icon(symbolIcon(_full ? 'close_fullscreen' : 'open_in_full'), size: 20),
                    ),
                    Flexible(
                      child: SendButton(label: label, icon: icon, tooltip: label.isEmpty ? l.voiceRecord : label, busy: _sending, onTap: _act),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Лист выбора папки снизу.
class FolderPickerSheet extends StatelessWidget {
  const FolderPickerSheet({super.key, required this.title, required this.folders, this.allowNone = false, this.noneLabel, this.onNew});

  /// Ответ «Без папки»: null значит, что лист закрыли, ничего не выбрав.
  static const none = FolderCard(id: '', name: '', icon: 'inbox', shape: 'squircle', count: 0, covers: [], recentTitles: [], createdByAi: false);

  final String title;
  final List<FolderCard> folders;

  /// Первой строкой «Без папки» ([noneLabel]): вынуть заметку из папки. Выбор — [none].
  final bool allowNone;
  final String? noneLabel;

  /// «Новая папка» внизу: заводит папку и сразу выбирает её.
  final Future<FolderCard?> Function()? onNew;

  @override
  Widget build(BuildContext context) {
    return SheetOptionsBody(
      title: title,
      children: [
        if (allowNone) folderOption(icon: 'inbox', shape: 'squircle', name: noneLabel ?? '', onTap: () => Navigator.pop(context, none)),
        // деревом: вложенная сразу под родителем, путь родителей мелко под именем
        for (final folder in inTreeOrder(folders))
          folderOption(icon: folder.icon, shape: folder.shape, name: folder.name, path: folder.parentsLabel, onTap: () => Navigator.pop(context, folder)),
        if (onNew != null)
          folderOption(
            icon: 'create_new_folder',
            shape: 'squircle',
            name: L.of(context).folderPickNew,
            onTap: () async {
              final created = await onNew!();
              if (created != null && context.mounted) Navigator.pop(context, created);
            },
          ),
      ],
    );
  }
}

/// Строка выбора папки блоком, как в меню заметки: значок в форме папки, имя и, у вложенной,
/// путь родителей под ним («Дом / Ремонт»).
SheetOption folderOption({required String icon, required String shape, required String name, String? path, required VoidCallback onTap}) => SheetOption(
  title: name,
  subtitle: path,
  leading: ShapeBadge(
    shape: BadgeShape.values.asNameMap()[shape] ?? BadgeShape.squircle,
    size: 40,
    color: Tokens.graphite,
    child: Icon(symbolIcon(icon), size: 20, color: Tokens.onSurface),
  ),
  onTap: onTap,
);

/// Чип над строкой: тег, папка или напоминание, крестик снимает.
/// Подсказка над строкой: значок, текст в несколько строк и крестик, который всегда на виду.
class _LanguageHint extends StatelessWidget {
  const _LanguageHint({required this.text, required this.hideTooltip, required this.onHide});

  final String text;
  final String hideTooltip;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('language-hint'),
      padding: const EdgeInsets.fromLTRB(12, 2, 4, 6),
      child: Row(
        children: [
          Icon(symbolIcon('translate'), size: 18, color: Tokens.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Tokens.onSurfaceVariant, height: 1.3))),
          IconButton(
            tooltip: hideTooltip,
            onPressed: onHide,
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            color: Tokens.muted,
            icon: Icon(symbolIcon('close')),
          ),
        ],
      ),
    );
  }
}

class _LineChip extends StatelessWidget {
  const _LineChip({super.key, required this.leading, required this.label, required this.removeTooltip, required this.onRemove, this.onTap, this.tapTooltip});

  final Widget leading;
  final String label;
  final String removeTooltip;
  final VoidCallback onRemove;

  /// Касание самого чипа: напоминание меняет, за сколько звенеть.
  final VoidCallback? onTap;
  final String? tapTooltip;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: Tokens.onSurface),
    );
    final face = Row(mainAxisSize: MainAxisSize.min, children: [leading, const SizedBox(width: 7), text]);
    return _Pop(
      child: Container(
        constraints: const BoxConstraints(minHeight: 34),
        padding: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(17)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onTap == null)
              face
            else
              Tooltip(
                message: tapTooltip ?? '',
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(height: 34, child: face)),
              ),
            IconButton(
              tooltip: removeTooltip,
              onPressed: onRemove,
              visualDensity: VisualDensity.compact,
              iconSize: 16,
              color: Tokens.muted,
              icon: Icon(symbolIcon('close')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Куда ляжет текст из редактора: догадка строки, касание выбирает папку.
class _DestChip extends StatelessWidget {
  const _DestChip({super.key, required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RiseIn(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.fromLTRB(8, 0, 10, 0),
          decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(17)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(symbolIcon(icon), size: 18, color: Tokens.onSurface),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: Tokens.onSurface),
              ),
              Icon(symbolIcon('expand_more'), size: 18, color: Tokens.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _AutoChip extends StatelessWidget {
  const _AutoChip({super.key, required this.label, required this.tooltip, required this.onTap});

  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pop(
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: Tokens.outline, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(symbolIcon('add'), size: 16, color: Tokens.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(label, style: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 14, color: Tokens.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({super.key, required this.leading, required this.label, required this.hint, required this.onTap});

  final Widget leading;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return RiseIn(
      child: Pressable(
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.fromLTRB(4, 0, 14, 0),
          decoration: BoxDecoration(color: Tokens.containerHigh, borderRadius: BorderRadius.circular(20)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              const SizedBox(width: 8),
              Text(
                label,
                style: text.labelMedium!.copyWith(fontSize: 13, fontWeight: FontWeight.w500, color: Tokens.onSurface),
              ),
              const SizedBox(width: 6),
              Text(hint, style: text.labelSmall!.copyWith(fontSize: 12, color: Tokens.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Вложение в строке: картинка или значок вида, сверху крутится загрузка, потом галочка.
class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({super.key, required this.attached, required this.tooltip, required this.onTap});

  final _Attached attached;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final file = attached.file;
    final Widget preview;
    if (attached.thumb != null) {
      preview = Image.memory(attached.thumb!, fit: BoxFit.cover, gaplessPlayback: true);
    } else if (file != null && showsAsImage(file.mime)) {
      preview = FilePicture(
        File(file.path),
        fit: BoxFit.cover,
        cacheWidth: (60 * MediaQuery.devicePixelRatioOf(context)).round(),
        errorBuilder: (_, _, _) => ColoredBox(color: Tokens.graphite),
      );
    } else {
      final icon = switch (attached.mime.split('/').first) {
        'video' => 'play_arrow',
        'audio' => 'graphic_eq',
        'text' => 'notes',
        _ => 'description',
      };
      final extension = file == null ? '' : p.extension(file.path).replaceFirst('.', '').toUpperCase();
      preview = ColoredBox(
        color: Tokens.graphite,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(symbolIcon(icon, filled: true), size: 22, color: Tokens.onSurface),
            if (extension.isNotEmpty && extension.length <= 5)
              Text(extension, style: Theme.of(context).textTheme.labelSmall!.copyWith(fontSize: 10, color: Tokens.onSurfaceVariant)),
          ],
        ),
      );
    }
    return _Pop(
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 60,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(Radii.photo), child: preview),
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(color: Tokens.accent, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    // загрузилось — галочка выпрыгивает с поворотом
                    child: AnimatedSwitcher(
                      duration: Motion.medium,
                      reverseDuration: Duration.zero,
                      switchInCurve: Motion.spatial,
                      transitionBuilder: popTransition,
                      child: file == null
                          ? SizedBox.square(
                              key: const ValueKey('loading'),
                              dimension: 13,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: Tokens.onAccent),
                            )
                          : Icon(symbolIcon('check'), key: const ValueKey('done'), size: 16, color: Tokens.onAccent),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Чип и вложение появляются с пружинкой, а не возникают.
class _Pop extends StatefulWidget {
  const _Pop({required this.child});

  final Widget child;

  @override
  State<_Pop> createState() => _PopState();
}

// как att-in в макете: из 50% и прозрачности, пружинка 0,4 с; двигается готовый слой
class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..forward();
  late final Animation<double> _value = CurvedAnimation(parent: _controller, curve: Motion.spatial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _value.drive(const UnitClamp()),
      child: ScaleTransition(scale: _value.drive(Tween(begin: 0.5, end: 1.0)), child: widget.child),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.open, required this.tooltip, required this.onTap});

  final bool open;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        pressedScale: 0.9,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.medium,
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: open ? Tokens.accent : Tokens.graphite, shape: BoxShape.circle),
          child: AnimatedRotation(
            turns: open ? 0.125 : 0,
            duration: const Duration(milliseconds: 400),
            curve: Motion.spatial,
            child: Icon(symbolIcon('add'), color: open ? Tokens.onAccent : Tokens.onSurface),
          ),
        ),
      ),
    );
  }
}

/// Искорка рядом с `# @ /`: включает и выключает режим «Попросить ИИ». Включённая — залита.
class _AskToggle extends StatelessWidget {
  const _AskToggle({required this.on, required this.label, required this.onTap});

  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          key: const ValueKey('line-ask'),
          onTap: onTap,
          radius: 20,
          child: SizedBox(
            width: 34,
            height: 44,
            child: Center(
              child: AnimatedSwitcher(
                duration: Motion.short,
                child: Icon(
                  symbolIcon('auto_awesome', filled: on),
                  key: ValueKey(on),
                  size: 20,
                  color: on ? Tokens.onSurface : Tokens.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphButton extends StatelessWidget {
  const _GlyphButton({required this.glyph, required this.onTap});

  final String glyph;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: glyph,
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: SizedBox(
          width: 34,
          height: 44,
          child: Center(
            child: Text(
              glyph,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 20, fontWeight: FontWeight.w500, color: Tokens.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

class _Recording extends StatelessWidget {
  const _Recording({required this.session, required this.cancelTooltip, required this.onCancel});

  final VoiceSession session;
  final String cancelTooltip;
  final VoidCallback onCancel;

  // крестик, точка с отступом и время; волна берёт, что останется
  static const _cancelWidth = 48.0;
  static const _dotWidth = 10.0;
  static const _dotGap = 10.0;
  static const _timeWidth = 46.0;

  /// Меньше этого строке записи нельзя: без волны, но с крестиком и временем.
  static const minWidth = _cancelWidth + _dotWidth + _dotGap + _timeWidth;

  @override
  Widget build(BuildContext context) {
    final seconds = session.elapsed.inSeconds;
    final time = '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Row(
      children: [
        IconButton(
          tooltip: cancelTooltip,
          onPressed: onCancel,
          style: IconButton.styleFrom(fixedSize: const Size.square(_cancelWidth)),
          icon: Icon(symbolIcon('close'), color: Tokens.onSurfaceVariant),
        ),
        const _Blink(),
        const SizedBox(width: _dotGap),
        SizedBox(
          width: _timeWidth,
          child: Text(
            time,
            style: Theme.of(context).textTheme.titleSmall!.copyWith(fontFamily: 'Unbounded', fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
        Expanded(child: VoiceWave(levels: session.levels)),
      ],
    );
  }
}

class _Blink extends StatefulWidget {
  const _Blink();

  @override
  State<_Blink> createState() => _BlinkState();
}

class _BlinkState extends State<_Blink> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.2).animate(_controller),
      child: Container(
        width: _Recording._dotWidth,
        height: _Recording._dotWidth,
        decoration: BoxDecoration(color: Tokens.accent, shape: BoxShape.circle),
      ),
    );
  }
}

/// Кнопка строки: пустая — микрофон, иначе белая пилюля с тем, что она сделает.
/// Белая кнопка строки: подпись действия и значок, без подписи — круг. Её же берёт боковая
/// панель браузера, чтобы строка там была телефонной.
class SendButton extends StatefulWidget {
  const SendButton({super.key, required this.label, required this.icon, required this.tooltip, required this.busy, required this.onTap});

  final String label;
  final String icon;
  final String tooltip;
  final bool busy;
  final VoidCallback onTap;

  @override
  State<SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<SendButton> {
  // подпись остаётся на месте, пока тает и сжимается, как в макете
  String _shown = '';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = widget.label;
    final open = label.isNotEmpty;
    if (open) _shown = label;
    const spring = Duration(milliseconds: 420);
    return Tooltip(
      message: widget.tooltip,
      child: Pressable(
        pressedScale: 0.9,
        onTap: widget.busy ? null : widget.onTap,
        child: AnimatedContainer(
          duration: spring,
          curve: Motion.spatial,
          height: 48,
          constraints: const BoxConstraints(minWidth: 48, maxWidth: 180),
          padding: EdgeInsets.only(left: open ? 16 : 12, right: 12),
          decoration: BoxDecoration(color: Tokens.accent, borderRadius: BorderRadius.circular(24)),
          child: AnimatedSize(
            duration: spring,
            curve: Motion.spatial,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: ClipRect(
                    // ширина подписи пружинит; перелёт ниже нуля обрезается, иначе раскладка падает
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: open ? 1 : 0),
                      duration: spring,
                      curve: Motion.spatial,
                      builder: (context, width, child) => Align(alignment: Alignment.centerLeft, widthFactor: width.clamp(0.0, 1.5), child: child),
                      child: AnimatedOpacity(
                        opacity: open ? 1 : 0,
                        duration: Motion.short,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            _shown,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: Tokens.onAccent),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // новый значок выпрыгивает, старый исчезает сразу
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  reverseDuration: Duration.zero,
                  switchInCurve: Motion.spatial,
                  transitionBuilder: popTransition,
                  child: Icon(
                    symbolIcon(widget.icon, filled: widget.icon == 'mic'),
                    key: ValueKey(widget.icon),
                    size: 24,
                    color: Tokens.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
