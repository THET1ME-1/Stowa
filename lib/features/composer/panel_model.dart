import '../../data/repositories/folders_repository.dart';
import '../../domain/ask_cue.dart';
import '../../domain/chart.dart' show ChartSpec;
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/tags_repository.dart';
import '../../domain/folder_guess.dart';
import '../../domain/item_kind.dart';
import '../../domain/line_query.dart';
import '../../domain/models.dart';
import '../../domain/question_cue.dart' show looksLikeQuestion;
import '../../domain/sort_rules.dart';

/// Почему вещь ляжет именно сюда: строка показывает это под «Закинуть». `quiet` — причину не называть.
enum SaveReason { chosen, asIs, tag, word, domain, kind, name, similar, none, quiet }

/// Что сделает «Закинуть» прямо сейчас.
class SavePlan {
  const SavePlan({
    required this.kind,
    required this.reason,
    this.folder,
    this.reasonValue,
    this.autoTags = const [],
    this.remindAt,
    this.command,
    this.listCount = 0,
    this.attachments = 0,
    this.onlyMedia = false,
  });

  final ItemKind kind;
  final FolderCard? folder;
  final SaveReason reason;

  /// Слово, тег или домен, по которому сработало правило.
  final String? reasonValue;

  /// Теги, которые поставят правила: пунктиром, касание закрепляет.
  final List<String> autoTags;
  final DateTime? remindAt;
  final LineCommand? command;
  final int listCount;
  final int attachments;

  /// Во вложениях только фото и видео: подпись «3 фото», а не «3 файла».
  final bool onlyMedia;
}

sealed class PanelRow {
  const PanelRow();

  String get key;
}

class SaveRow extends PanelRow {
  const SaveRow(this.plan);

  final SavePlan plan;

  @override
  String get key => 'save';
}

class ResultRow extends PanelRow {
  const ResultRow(this.result, {this.canAppend = false});

  final SearchResult result;

  /// Похожая заметка: «Дописать» положит мысль в неё.
  final bool canAppend;

  @override
  String get key => 'i${result.card.id}';
}

class TagRow extends PanelRow {
  const TagRow(this.tag);

  final TagCard tag;

  @override
  String get key => 't${tag.name}';
}

class NewTagRow extends PanelRow {
  const NewTagRow(this.name);

  final String name;

  @override
  String get key => 'tnew';
}

class FolderRow extends PanelRow {
  const FolderRow(this.folder);

  final FolderCard folder;

  @override
  String get key => 'f${folder.id}';
}

/// Такой папки ещё нет: «Создать папку «Книги»».
class NewFolderRow extends PanelRow {
  const NewFolderRow(this.name);

  /// Как набрано, без собаки.
  final String name;

  @override
  String get key => 'fnew';
}

class CommandRow extends PanelRow {
  const CommandRow(this.command, this.key_);

  final LineCommand command;

  /// Как команда пишется на языке интерфейса.
  final String key_;

  @override
  String get key => 'c${command.name}';
}

/// Голые `#` и `@`: строка-пояснение у самой строки, не нажимается. Без неё панель молчала,
/// и новичок не узнавал, что знак делает.
class ExplainRow extends PanelRow {
  const ExplainRow(this.kind);

  final CaretKind kind;

  @override
  String get key => 'explain';
}

/// «Попросить ИИ»: в режиме — то, что сделает кнопка; вне режима — предложение над «Закинуть»,
/// когда строка начата с просьбы («составь …»).
class AskRow extends PanelRow {
  const AskRow({this.offer = false, this.empty = false, this.question = false});

  final bool offer;

  /// Строка спрашивает, а не просит сделать: «Спросить ИИ».
  final bool question;

  /// В режиме строка пуста: кнопка пишет поручение голосом, если есть чем расшифровать.
  final bool empty;

  @override
  String get key => offer ? 'ask-offer' : 'ask';
}

/// «Создать график: Вес» — просьба, которую строка понимает сама, без ИИ и бесплатно.
class ChartRow extends PanelRow {
  const ChartRow(this.spec, this.title);

  final ChartSpec spec;
  final String title;

  @override
  String get key => 'chart';
}

/// Ответ на вопрос к своим записям («сколько потратил на такси за месяц»), пока его печатают:
/// без ИИ и сети.
class AnswerRow extends PanelRow {
  const AnswerRow({required this.value, required this.note});

  /// «1 240 лей» и «Такси · 23 нояб. – 22 дек. · 9 записей».
  final String value;
  final String note;

  @override
  String get key => 'answer';
}

/// «Съел йогурт»: знакомая еда с готовыми числами. Запишется в дневник без ИИ.
class EatenRow extends PanelRow {
  const EatenRow({required this.food, required this.kcal});

  /// «Йогурт 150 г, Овсянка 200 г» и «360 ккал».
  final String food;
  final String kcal;

  @override
  String get key => 'eaten';
}

enum PanelHeader { none, tags, folders, commands, found, nothingFound, similar, fresh }

class PanelState {
  const PanelState({this.rows = const [], this.pick = 0, this.header = PanelHeader.none, this.count = 0, this.kinds = const [], this.understood = const [], this.plan});

  static const empty = PanelState();

  /// Снизу вверх: нулевая строка у самой кнопки.
  final List<PanelRow> rows;

  /// Какая строка белая: её делает кнопка.
  final int pick;
  final PanelHeader header;
  final int count;

  /// Виды среди найденного: фильтр над панелью.
  final List<ItemKind> kinds;

  /// Что поиск понял из запроса и чем отобрал найденное: «видео», «вчера».
  final List<String> understood;
  final SavePlan? plan;
}

const commandIcons = {
  LineCommand.remind: 'alarm',
  LineCommand.task: 'task_alt',
  LineCommand.list: 'checklist',
  LineCommand.find: 'search',
  LineCommand.inbox: 'inbox',
  LineCommand.canvas: 'dashboard',
  LineCommand.base: 'table_view',
  LineCommand.ask: 'auto_awesome',
};

/// Всё, из чего складывается панель над строкой.
class PanelInput {
  const PanelInput({
    required this.text,
    required this.caret,
    required this.commandKeys,
    this.chosenTags = const [],
    this.chosenFolder,
    this.attachmentMimes = const [],
    this.tags = const [],
    this.folders = const [],
    this.rules = const [],
    this.found = const [],
    this.understood = const [],
    this.filter,
    this.remindAt,
    this.folderIndex,
    this.series,
    this.writeOnly = false,
    this.settledText,
    this.asking = false,
    this.canAsk = false,
    this.chart,
    this.answer,
    this.eaten,
  });

  /// Съеденное, если вся еда знакома.
  final EatenRow? eaten;

  /// График, который просят в строке, и его название.
  final (ChartSpec, String)? chart;

  /// Ответ на вопрос из строки, если она его поняла и записи есть.
  final AnswerRow? answer;

  /// Строка в режиме «Попросить ИИ»: панель — одна строка поручения, без поиска.
  final bool asking;

  /// Поручения доступны: вне режима просьба («составь …») получает строку «Сделать через ИИ».
  final bool canAsk;

  /// Текст, по которому строка решает, куда и как сохранить (вид, правила, папка). У длинного —
  /// на момент паузы в наборе, а не на каждую букву ([LineController.settledText]); нет — [text].
  final String? settledText;

  /// Строка только закидывает: не ищет и не называет ничего из базы. Так работает окно виджета при коде на вход.
  final bool writeOnly;

  /// Фразы запроса, которыми поиск отобрал [found]. Пусто — искал просто словами.
  final List<String> understood;

  /// Что уже лежит по папкам: угадыватель без сети.
  final FolderIndex? folderIndex;

  /// Папка серии: две прошлые заметки подряд легли в неё (`seriesFolder`).
  final String? series;

  final String text;
  final int caret;

  /// Ключи команд на языке интерфейса первыми, потом на остальных.
  final Map<LineCommand, List<String>> commandKeys;
  final List<String> chosenTags;
  final FolderCard? chosenFolder;
  final List<String> attachmentMimes;
  final List<TagCard> tags;
  final List<FolderCard> folders;
  final List<SortRule> rules;
  final List<SearchResult> found;
  final ItemKind? filter;
  final DateTime? remindAt;
}

/// Строка, разобранная для поиска и сохранения.
class LineQuery {
  LineQuery._(this.free, this.command, this.rest);

  /// Что ищет поиск: текст без команды, тегов, папок и ссылок.
  final String free;
  final LineCommand? command;

  /// Текст без команды: его сохраняет «Закинуть».
  final String rest;

  /// Слова поиска с основами — только когда спросили: на длинном тексте это миллисекунды.
  late final List<String> words = searchWords(free);

  /// Есть ли что искать словами: без основ и до первого слова.
  late final bool hasWords = hasSearchWords(free);
}

// последние разборы: строка спрашивает один и тот же текст несколько раз за букву (поиск,
// панель, кнопка). Нынешний текст и разобранный на паузе — двух хватает; задетый встаёт последним
final _queries = <(String, Map<LineCommand, List<String>>), LineQuery>{};

/// Что ищет поиск: текст без команды, тегов, папок и ссылок, его слова; чипы — фильтром.
LineQuery queryOf(String text, Map<LineCommand, List<String>> keys) {
  final key = (text, keys);
  if (_queries.remove(key) case final known?) return _queries[key] = known;
  final parsed = parseCommand(text, keys);
  final free = parsed.rest.replaceAll(RegExp(r'(^|\s)[#@][^\s#@]*'), ' ').replaceAll(RegExp(r'https?://\S+'), ' ');
  final query = LineQuery._(free.trim(), parsed.command, parsed.rest);
  if (_queries.length >= 2) _queries.remove(_queries.keys.first);
  return _queries[key] = query;
}

SavePlan planSave(PanelInput input, {required LineCommand? command, required String rest}) {
  final url = firstUrl(rest);
  final mimes = input.attachmentMimes;
  final kind = detectKind(text: rest, mime: mimes.isEmpty ? null : mimes.first);
  final onlyMedia = mimes.isNotEmpty && mimes.every((mime) => mime.startsWith('image/') || mime.startsWith('video/'));
  final listCount = command == LineCommand.list ? checklistItems(rest).length : 0;
  FolderCard? folderById(String id) => input.folders.where((folder) => folder.id == id).firstOrNull;

  // холст и база: туда, куда сказали (@папка или папка экрана), без правил и угадывания
  if (isDocumentCommand(command)) {
    final chosen = input.chosenFolder;
    return SavePlan(
      kind: command == LineCommand.base ? ItemKind.base : ItemKind.canvas,
      folder: chosen,
      reason: chosen != null ? SaveReason.chosen : SaveReason.quiet,
      command: command,
    );
  }
  if (command == LineCommand.inbox) {
    return SavePlan(kind: kind, reason: SaveReason.asIs, command: command, remindAt: input.remindAt, attachments: mimes.length, onlyMedia: onlyMedia);
  }
  final outcome = applyRules(input.rules, text: rest, tags: input.chosenTags, host: url?.host, kind: kind);
  final autoTags = outcome.tags.where((tag) => !input.chosenTags.contains(tag)).toList();
  final chosen = input.chosenFolder;
  final ruleFolder = outcome.folderId == null ? null : folderById(outcome.folderId!);
  final rule = outcome.folderRule;
  // ни выбора, ни правила — угадыватель по словам, которые уже лежат в папках
  final guess = chosen == null && ruleFolder == null ? input.folderIndex?.guess(rest, signals: itemSignals(kind: kind, url: url?.toString()), series: input.series) : null;
  final guessFolder = guess == null ? null : folderById(guess.folderId);
  return SavePlan(
    kind: kind,
    folder: chosen ?? ruleFolder ?? guessFolder,
    reason: chosen != null
        ? SaveReason.chosen
        : ruleFolder != null && rule != null
        ? switch (rule.condition) {
            RuleConditionKind.hasTag => SaveReason.tag,
            RuleConditionKind.keyword => SaveReason.word,
            RuleConditionKind.domain => SaveReason.domain,
            RuleConditionKind.kind => SaveReason.kind,
            // правила по фактам при сохранении не срабатывают: сюда они не доходят
            RuleConditionKind.pageType || RuleConditionKind.priceAbove || RuleConditionKind.priceBelow => SaveReason.none,
          }
        : guessFolder != null
        ? (guess!.byName ? SaveReason.name : SaveReason.similar)
        // «только закинуть» папок не видит: «без папки» было бы неправдой, заметку разложит сохранение
        : input.writeOnly
        ? SaveReason.quiet
        : SaveReason.none,
    reasonValue: chosen != null
        ? null
        : ruleFolder != null
        ? rule?.conditionValue
        : guessFolder != null
        ? (guess!.byName ? guess.words.first : guess.words.take(2).join(', '))
        : null,
    autoTags: autoTags,
    remindAt: input.remindAt,
    command: command,
    listCount: listCount,
    attachments: mimes.length,
    onlyMedia: onlyMedia,
  );
}

/// Панель над строкой: подсказки под курсором или «Закинуть» и то, что уже лежит.
PanelState buildPanel(PanelInput input) {
  final token = caretToken(input.text, input.caret);
  if (token != null) return _completions(input, token);

  // поручение не ищется: «отчёт о продажах» — не запрос к заметкам, а задание модели
  if (input.asking) {
    final empty = input.text.replaceAll(RegExp(r'(^|\s)[#@](?=\s|$)'), ' ').trim().isEmpty;
    return PanelState(rows: [if (input.chart case (final spec, final title)?) ChartRow(spec, title), if (input.attachmentMimes.isEmpty) ?input.answer ?? input.eaten, AskRow(empty: empty)]);
  }

  final query = queryOf(input.text, input.commandKeys);
  final command = query.command;
  // одинокие «#» и «@» — не мысль, а начатая метка: «Закинуть» из них заметку не делает
  final hasContent = query.rest.replaceAll(RegExp(r'(^|\s)[#@](?=\s|$)'), ' ').trim().isNotEmpty || input.attachmentMimes.isNotEmpty;
  // «/холст» без имени тоже заводит холст: имя будет «Холст»
  // куда сохранить, решается по разобранному тексту: у длинного — на паузе в наборе
  final settled = input.settledText;
  final planRest = settled == null || settled == input.text ? query.rest : queryOf(settled, input.commandKeys).rest;
  final plan = command == LineCommand.find || (!hasContent && !isDocumentCommand(command)) ? null : planSave(input, command: command, rest: planRest);

  final kinds = <ItemKind>[];
  for (final result in input.found) {
    if (!kinds.contains(result.card.kind)) kinds.add(result.card.kind);
  }
  final filter = kinds.contains(input.filter) ? input.filter : null;
  final shown = filter == null ? input.found : input.found.where((result) => result.card.kind == filter).toList();

  // «составь список…» — над «Закинуть» предложение сделать это через ИИ; белым остаётся «Закинуть»
  final chart = command == null && input.attachmentMimes.isEmpty && plan != null ? input.chart : null;
  // «составь график веса» — белым сам график: сохранить эти слова заметкой хотят редко
  if (chart case (final spec, final title)?) {
    return PanelState(rows: [ChartRow(spec, title), SaveRow(plan!)], plan: plan);
  }
  // так же и ответ: спрашивают, чтобы узнать, а не чтобы записать вопрос
  if (input.answer ?? input.eaten case final row? when command == null && input.attachmentMimes.isEmpty && plan != null) {
    return PanelState(rows: [row, SaveRow(plan)], plan: plan);
  }
  final question = looksLikeQuestion(query.rest);
  final offer = input.canAsk && plan != null && command == null && (question || looksLikeAsk(query.rest));
  final rows = <PanelRow>[
    if (plan != null) SaveRow(plan),
    if (offer) AskRow(offer: true, question: question),
    // в любую найденную заметку можно дописать, если в строке новая мысль: человек сам видит, куда
    for (final result in shown) ResultRow(result, canAppend: plan != null && result.card.kind == ItemKind.note),
  ];

  // короткий запрос точно совпал с заголовком — белым становится найденное
  final first = shown.firstOrNull;
  final looking =
      plan == null ||
      (first != null &&
          first.hit.strong &&
          firstUrl(query.rest) == null &&
          input.remindAt == null &&
          input.attachmentMimes.isEmpty &&
          command == null &&
          input.chosenTags.isEmpty &&
          input.chosenFolder == null);
  final pick = shown.isNotEmpty && looking && plan != null ? (offer ? 2 : 1) : 0;

  final PanelHeader header;
  if (plan == null) {
    header = shown.isNotEmpty ? PanelHeader.found : (!query.hasWords && input.chosenTags.isEmpty ? PanelHeader.none : PanelHeader.nothingFound);
  } else if (shown.isNotEmpty) {
    header = pick == 1 ? PanelHeader.found : PanelHeader.similar;
  } else {
    // «Похожего нет» без поиска было бы неправдой
    header = query.hasWords && !input.writeOnly ? PanelHeader.fresh : PanelHeader.none;
  }
  return PanelState(
    rows: rows,
    pick: pick,
    header: header,
    count: shown.length,
    kinds: kinds.length > 1 && input.found.length > 2 ? kinds.take(3).toList() : const [],
    understood: input.understood,
    plan: plan,
  );
}

PanelState _completions(PanelInput input, CaretToken token) {
  final query = token.query;
  final rows = <PanelRow>[];
  switch (token.kind) {
    case CaretKind.command:
      // подходит слово любого языка: «/auf» в русском интерфейсе — «aufgabe»; показывается то, что совпало.
      // Порядок — от простых: у самой строки «напомнить», холст и база выше всех
      final entries = input.commandKeys.entries.toList()..sort((a, b) => a.key.index.compareTo(b.key.index));
      for (final entry in entries) {
        final key = entry.value.where((one) => normalizeQuery(one).startsWith(query)).firstOrNull;
        if (key != null) rows.add(CommandRow(entry.key, key));
      }
    case CaretKind.tag:
      if (query.isEmpty) rows.add(const ExplainRow(CaretKind.tag));
      var exact = false;
      for (final tag in input.tags.where((tag) => tag.name.startsWith(query) && !input.chosenTags.contains(tag.name)).take(6)) {
        if (tag.name == query) exact = true;
        rows.add(TagRow(tag));
      }
      if (query.isNotEmpty && !exact && !input.chosenTags.contains(query)) rows.add(NewTagRow(query));
    case CaretKind.folder:
      // «только закинуть» папок не называет, а «Создать» завёл бы двойника той, что уже есть
      if (input.writeOnly) break;
      if (query.trim().isEmpty) rows.add(const ExplainRow(CaretKind.folder));
      // по началу всего имени («подарки с» → «Подарки Сане») или любого его слова
      final wanted = query.trimRight();
      bool fits(FolderCard folder) {
        final name = normalizeQuery(folder.name);
        return name.startsWith(wanted) || name.split(' ').any((word) => word.startsWith(wanted));
      }

      for (final folder in input.folders.where(fits).take(6)) {
        rows.add(FolderRow(folder));
      }
      final exact = input.folders.any((folder) => normalizeQuery(folder.name) == wanted);
      final name = input.text.substring(token.start + 1, token.end).trim();
      if (name.isNotEmpty && !exact) rows.add(NewFolderRow(name));
  }
  return PanelState(
    rows: rows,
    // пояснение не выбирается: белой встаёт первая настоящая строка над ним
    pick: rows.length > 1 && rows.first is ExplainRow ? 1 : 0,
    header: switch (token.kind) {
      CaretKind.tag => PanelHeader.tags,
      CaretKind.folder => PanelHeader.folders,
      CaretKind.command => PanelHeader.commands,
    },
  );
}
