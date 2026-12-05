# Редактор заметок, HTML и PDF — план

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (хозяин: агентов не запускать). Шаги — `- [ ]`.

**Goal:** правка заметки как в обычном редакторе (оформление вместо значков, H1–H6, несколько строк, цвет, маркер, выравнивание), открытие по настройке, короткий заголовок, HTML как в Obsidian и экспорт в PDF один в один.

**Architecture:** вид правки — `MarkdownController` (стили, текст тот же до буквы); правки текста — чистые функции `markdown_edit.dart`; разбор для чтения — `note_blocks.dart`; HTML и PDF — один документ `note_html.dart`, рисует и печатает движок браузера системы.

**Tech Stack:** Flutter, Riverpod 3, drift; новый пакет `webview_flutter`; Kotlin/Swift/C++ (раннер Linux) для печати в PDF.

**Spec:** `docs/specs/2026-12-05-note-editor-pdf-design.md`

## Global Constraints

- Файл заметки читается в Obsidian так же: только `==…==`, `<span style="color:#RRGGBB">`, `<mark style="background:#RRGGBB">`, `<p align="…">`, `<hN align="…">`.
- Открытие заметки файл не переписывает; старые заметки не переименовываются.
- Без моделей на устройстве: короткий заголовок без ключа — алгоритм.
- Пути — `core/fs/paths.dart`, не `package:path`. `dart format` не гонять.
- Строки — `tool/add_strings.py`, семь языков (ru, en обязательны), подсказка — одно предложение.
- Цвет из `Tokens` не в `const` и не в кэше дольше кадра (кэш `_lineSpans` сбрасывается по палитре — сохранить).
- Тесты локально — только затронутые файлы с потолком (`systemd-run … -p CPUQuota=500% -p MemoryMax=5G`), весь набор — `check.yml`.
- Коммит после каждой задачи в main, CLAUDE.md проекта — по ходу.

## Review Focus

1. Курсор у спрятанного знака: стрелки и касание между спрятанными `**` не теряют позицию и не вставляют текст внутрь знака — тест в задаче 3.
2. Вложенные обёртки (жирный внутри цвета, маркер внутри выравнивания) — разбор не ломается, вид и чтение совпадают — тесты в задачах 4 и 5.
3. Светлая и цветная тема: цвет текста и фона читается (контраст ≥ 4,5:1) на любом фоне палитры, включая чёрный — тест в задаче 4.
4. Заметка с заголовком от человека и заметка из Obsidian: короткий заголовок их не трогает — тест в задаче 6.
5. HTML со `<script>`/`onclick`/`javascript:` — не выполняется ни в чтении, ни в PDF — тест в задаче 7.

---

### Task 1: Как открывать заметки и заметка из связи

**Files:**
- Modify: `lib/data/repositories/settings_repository.dart` (или где `watchEnterSends`): `NoteOpenMode`, `watchNoteOpenMode()`, `setNoteOpenMode()`, prefs `note_open_mode`
- Modify: `lib/data/providers.dart`: `noteOpenModeProvider` (как `enterSendsProvider`, без настроек — `empty`)
- Modify: `lib/features/item/item_screen.dart`: `ItemScreen({required id, bool startEditing = false})`, решение `_editing` после первой загрузки
- Modify: `lib/features/settings/settings_screen.dart`: раздел «Заметки», строка «Открывать заметки»
- Modify: `lib/services/capture_service.dart`: заголовок без текста (`CaptureInput(title:, text: '')` даёт заголовок `title`, тело пустое)
- Modify: `lib/features/item/item_screen.dart` `_createWiki`, `lib/features/item/link_sheet.dart`: создать и открыть
- Test: `test/features/item/note_open_mode_test.dart`, `test/features/item/wiki_create_test.dart` (или в `wiki_link_edit_test.dart`)

**Interfaces:**
- Produces: `enum NoteOpenMode { empty, edit, read }`; `noteOpenModeProvider: StreamProvider<NoteOpenMode>`; `itemRoute(String id, {bool startEditing = false})`; `openItem(BuildContext, String id, {bool startEditing = false})`.

- [ ] Тесты (красные): `empty`: пустая заметка → «Готово» видно, полная → «Готово» нет; `edit`: полная → в правке; `read`: пустая → не в правке. Связь: в правке набрать `[[Новая`, «Создать заметку «Новая»» → открыта новая заметка, заголовок «Новая» в поле заголовка, текст пустой, курсор в тексте, в исходной `[[Новая]]`; в базе `title == 'Новая'`, `body == ''`.
- [ ] Реализация, тесты зелёные, затронутые старые (`item_screen_test`, `wiki_link_edit_test`, `settings_screen_test`) зелёные.
- [ ] Строки: `settingsNotes`, `noteOpenTitle`, `noteOpenEmpty` «Пустые — в правке», `noteOpenEdit` «Всегда в правке», `noteOpenRead` «Всегда для чтения».
- [ ] Коммит.

### Task 2: H1–H6 и действие на несколько строк

**Files:**
- Modify: `lib/features/composer/markdown_edit.dart`
- Modify: `lib/features/composer/markdown_bar.dart` (кнопка заголовка открывает лист уровня)
- Modify: места, где `onAction(MarkdownAction.heading)` обрабатывается (`item_screen.dart` `_markdown`, `line_dock.dart` `_markdown`)
- Test: `test/features/composer/markdown_edit_test.dart` (дополнить)

**Interfaces:**
- Produces: `enum LineFormat { paragraph, h1, h2, h3, h4, h5, h6, bullets, numbered, checklist, quote }`; `TextEditingValue applyLineFormat(TextEditingValue value, LineFormat format)`; `LineFormat? lineFormatAt(String text, int offset)`; `Future<LineFormat?> pickHeading(BuildContext context, LineFormat? current)`.

- [ ] Тесты: три строки выделены, `bullets` → все три с `- `; ещё раз → сняты; `## a` + `h3` → `### a`; `- [ ] a` + `bullets` → `- a`; `numbered` → `1. `, `2. `, `3. `; пустая строка и `![[x.png]]` пропускаются; курсор без выделения — одна строка; выделение после — те же строки целиком; `paragraph` снимает любой значок строки.
- [ ] Лист уровня: «Обычный текст», «Заголовок 1»…«Заголовок 6» своим размером, текущий отмечен; тест виджета: выбор «Заголовок 3» на строке `текст` → `### текст`.
- [ ] Кнопка «нумерованный список» в полосе (`format_list_numbered`) — рядом со списком.
- [ ] Коммит.

### Task 3: Значки прячутся при наборе

**Files:**
- Modify: `lib/features/item/markdown_controller.dart`
- Test: `test/features/item/markdown_controller_test.dart` (новый или дополнить `markdown_edit_test`)

**Interfaces:**
- Consumes: `inlineMarks` из `note_blocks.dart` (дополнится `==` в задаче 4 — тест здесь на `**`, `_`, `~~`, `` ` ``, `#`).
- Produces: поведение; `MarkdownController.headingSize(int level) → double` (H1 26, H2 22, H3 19, H4 17, H5 16, H6 15) — то же берёт чтение.

- [ ] Тесты по `buildTextSpan`: строка `**жирный** текст`, курсор в другой строке → куски `**` с `fontSize 0.01` и прозрачные, `жирный` — w700; курсор внутри `**жирный**` → `**` приглушены и видны; `## Заг` без курсора → `## ` спрятано, `Заг` размер 22; с курсором в строке — видно; `- пункт` → `- ` видно всегда; текст спана целиком равен тексту поля (склейка `toPlainText()` == `text`).
- [ ] Тест Review Focus 1: курсор после `**жирный**` (позиция конца), набор буквы → буква после закрывающих `**`, не внутри.
- [ ] Кадры правки (`tool/preview/…`) тёмная/светлая — посмотреть.
- [ ] Коммит.

### Task 4: Цвет текста, фон, маркер

**Files:**
- Create: `lib/core/theme/text_colors.dart` — `textInk`, `markFill`, `textPalette`
- Modify: `lib/domain/note_blocks.dart` — `inlineMarks` + `==…==`, `<span style="color:…">…</span>`, `<mark style="background:…">…</mark>`; `InlinePiece` + `Color? color, Color? mark, bool highlight`
- Modify: `lib/features/composer/markdown_edit.dart` — `applyTextColor`, `applyMark`, `clearColor`
- Modify: `markdown_controller.dart` (вид и прятанье тегов), страница чтения (где рисуются `InlinePiece`)
- Create: `lib/features/composer/text_color_sheet.dart` — окно выбора
- Modify: `markdown_bar.dart` — кнопки «Цвет текста», «Маркер»
- Test: `test/core/theme/text_colors_test.dart`, `test/domain/note_blocks_test.dart` (дополнить), `test/features/composer/markdown_edit_test.dart`

**Interfaces:**
- Produces: `Color textInk(Color stored, Color background)` (оттенок и насыщенность OKLCH те же, светлота — пока контраст к фону ≥ 4.5); `Color markFill(Color stored, Color background, Color text)` (доля 0.35 тёмная / 0.45 светлая, уменьшается до контраста текста ≥ 4.5); `const highlightDefault` — жёлтый палитры (`FolderPalette.colors['yellow']` или ближайший ключ); `TextEditingValue applyTextColor(TextEditingValue, Color?)`, `applyMark(TextEditingValue, Color?)` (null — `==…==` для маркера / снятие для цвета); `Future<Color?> pickTextColor(BuildContext, {required bool background, Color? current})` (возвращает `Colors.transparent` для «Без цвета»).

- [ ] Тесты цвета (Review Focus 3): для каждого из 12 цветов палитры и фонов всех палитр Stowa (`StowaPalette.graphiteDark`, светлая, `amoled()`, цветные) — контраст `textInk` к фону ≥ 4.5, контраст текста к `markFill` ≥ 4.5.
- [ ] Тесты разбора: `==a==` → highlight; `<span style="color:#FFA098">a **b**</span>` → два куска цвета, второй жирный (Review Focus 2); незакрытый тег — обычный текст; регистр и пробелы в `style` (`color: #ffa098;`) понимаются.
- [ ] Тесты правки: выделено `слово` + цвет → `<span style="color:#RRGGBB">слово</span>`, выделение на слове; повтор другим цветом — заменяет, не вкладывает; «Без цвета» снимает; маркер без выбора → `==слово==`; без выделения — вставка пустой обёртки и курсор внутри.
- [ ] Окно: ряд 12 кругов, «Без цвета», круг оттенков → `showColorPickerSheet`, пять последних (prefs `text_recent_colors`); тест виджета: выбрать круг → правка текста.
- [ ] Вид в правке: теги спрятаны вне куска (как задача 3), текст цветом `textInk`, фон `markFill`; кадры тёмная/светлая/цветная тема.
- [ ] Чтение: страница заметки рисует цвет и фон; тест рендера.
- [ ] Строки: `mdTextColor`, `mdHighlight`, `colorNone`.
- [ ] Коммит.

### Task 5: Выравнивание

**Files:**
- Modify: `note_blocks.dart` — `ParagraphBlock.align`, `HeadingBlock.align` (`TextAlign`), разбор `<p align="center">…</p>` и `<hN align="…">…</hN>` одной строкой
- Modify: `markdown_edit.dart` — `LineFormat`-соседи: `applyAlign(TextEditingValue, TextAlign)` на все затронутые строки (заголовок `## a` → `<h2 align="center">a</h2>`, обратно при `left`)
- Modify: `markdown_controller.dart` — теги спрятаны вне строки. `TextField` выравнивает всё поле разом, поэтому в правке строка остаётся у левого края, а выравнивание видно в чтении и PDF (тег виден, пока курсор в строке)
- Modify: страница чтения
- Modify: `markdown_bar.dart` — кнопка «Выравнивание», лист из трёх
- Test: `test/domain/note_blocks_test.dart`, `markdown_edit_test.dart`

**Interfaces:**
- Produces: `TextEditingValue applyAlign(TextEditingValue value, TextAlign align)`; `ParagraphBlock(String text, {TextAlign align = TextAlign.start})`, `HeadingBlock(int level, String text, {TextAlign align = TextAlign.start})`.

- [ ] Тесты: абзац → `<p align="center">…</p>`; заголовок → `<h2 align="right">…</h2>`; `left` снимает; две строки разом; разбор отдаёт align и уровень; внутри `**b**` — кусок жирный.
- [ ] Чтение выравнивает; тест рендера.
- [ ] Строки: `mdAlign`, `alignLeft`, `alignCenter`, `alignRight`.
- [ ] Коммит.

### Task 6: Короткий заголовок

**Files:**
- Modify: `lib/data/db/tables.dart`, `database.dart` — схема 26, `items.title_auto` (bool, по умолчанию false), миграция: `title_auto = 1` там, где заголовок из первой строки (вычисляется в Dart пачками, как `_restoreTitleLines`)
- Modify: `lib/domain/item_title.dart` — `String shortTitle(String text, {String? language})`
- Modify: `capture_service.dart` — без своего заголовка: `title = shortTitle(...)`, `title_auto = true`
- Modify: `items_repository.dart` — правка заголовка человеком → `title_auto = false`
- Modify: `lib/services/ai_worker.dart` (+ запрос модели) — требование к `title`, замена при `title_auto`
- Test: `test/domain/short_title_test.dart`, `test/services/capture_title_test.dart`, `test/services/ai_worker_test.dart` (дополнить)

**Interfaces:**
- Produces: `shortTitle(text, {language})` — ≤ 5 слов и ≤ `titleLimit`; правила: без разметки, ссылок, тегов; без кусков, которые разбор понял как время/место (`parseReminder`/`placeCue` дают диапазоны — вырезать); первое предложение/клауза до `.!?;:` или запятой, если дальше перечисление; служебные слова по краям (`isServiceWord`) обрезаются; перечисление из ≥ 3 коротких пунктов без глагола → тема (`topicsOfName`/`topics.dart`) именем («Покупки», «Рецепт», …) по языку текста, нет темы — первое слово перечисления; с заглавной, без точки.

- [ ] Тесты алгоритма (ru и en): «Купить молоко, хлеб и яйца завтра в 10» → «Купить молоко, хлеб и яйца»; «Напомни позвонить маме в пятницу» → «Позвонить маме»; «Встреча с дизайнером в пятницу. Обсудить новый логотип» → «Встреча с дизайнером»; «молоко\nхлеб\nяйца» → тема «Покупки»/«Shopping»; одна строка из трёх слов → она же; ссылка с подписью → подпись; пусто → как сейчас (`titleFor`).
- [ ] Тест Review Focus 4: заметка со своим заголовком (`CaptureInput(title:)`), заметка, прочитанная из Obsidian (имя файла), — заголовок не меняется ни при сохранении, ни после ответа модели.
- [ ] ИИ: ответ модели с `title` заменяет при `title_auto`; человек переименовал — больше нет.
- [ ] Миграция 25→26 — тест миграций (`test/data/migration_test.dart` по образцу) с снятием триггеров, если `ALTER` их задевает.
- [ ] Коммит.

### Task 7: HTML в чтении

**Files:**
- Create: `lib/domain/note_html.dart` — `HtmlBlock` в разборе, `String sanitizeHtml(String)`, `String htmlDocument(String bodyHtml, {required HtmlTheme theme, required List<String> css})`, `obsidianVariables(HtmlTheme)`
- Create: `lib/services/vault/css_snippets.dart` — `Future<List<String>> enabledSnippets(Directory vault)` (`.obsidian/appearance.json` → `enabledCssSnippets` → `.obsidian/snippets/<имя>.css`)
- Create: `lib/features/item/html_block_view.dart` (+ `_web.dart`, `_linux.dart` выбор по платформе условным импортом)
- Modify: `note_blocks.dart` (блок), страница чтения
- Modify: `pubspec.yaml` — `webview_flutter`; Linux: `linux/runner/` канал `stowa/html` (WebKitGTK снимок), `linux/CMakeLists.txt` — `webkit2gtk-4.1` по `pkg_check_modules` необязательно; `tool/linux/package.sh`/`install.sh` — подсказка пакета
- Test: `test/domain/note_html_test.dart`, `test/services/vault/css_snippets_test.dart`, `test/features/item/html_block_test.dart`

**Interfaces:**
- Produces: `class HtmlBlock extends NoteBlock { final String source; }`; `sanitizeHtml(String) → String` (вырезает `<script>…</script>`, `on*=`, `javascript:`, `<iframe>`, `<object>`, `<embed>`); `htmlDocument(...)`; `enum HtmlTheme { stowa, obsidianLight }`; `HtmlBlockView(source: String, filesRoot: Directory)` — виджет; вне поддерживаемых платформ (тесты) — исходник моноширинным.

- [ ] Тесты разбора: блок титульного листа лабы (вставить текст из письма-примера в тест дословно — `<div class="a4">…</div>`) → один `HtmlBlock` до пустой строки; строка `<span…>` внутри абзаца — не блок; `<p align>` одной строкой — абзац (задача 5), не блок.
- [ ] Тест Review Focus 5: `sanitizeHtml('<div onclick="x()">a<script>alert(1)</script><a href="javascript:x">b</a></div>')` → без `onclick`, без скрипта, ссылка без `javascript:`.
- [ ] Тест сниппетов: временное хранилище с `appearance.json` (`["a4","nope"]`) и `snippets/a4.css` → один CSS; без `.obsidian` → пусто.
- [ ] Виджет: на Android/iPhone — `WebViewWidget`, документ с CSP `script-src 'none'`, высота от `scrollHeight`, ссылки — `openInBrowser`; сайт — `HtmlElementView` с `iframe` `sandbox=""`/`srcdoc`; Linux — `Image.memory` снимка. Тест (стенд): исходник показан, исключений нет.
- [ ] Проверка: лаба хозяина (копия заметки и `a4.css`) — кадр сайта в Playwright (`tool/web`), Android — эмулятор по слову хозяина / `ios.yml` снимок.
- [ ] Коммит.

### Task 8: Экспорт в PDF

**Files:**
- Create: `lib/domain/note_pdf_html.dart` — `String notePdfHtml(ItemFull item, {required Map<String, String> images, required List<String> css, required String fontFamily, String? math})` (весь документ: H1 — имя, блоки, `@page { size: A4; margin: … }`)
- Create: `lib/services/pdf_export.dart` — `Future<File?> exportNotePdf(...)` по платформам: канал `stowa/pdf` (Android `PdfPrinter.kt`: WebView вне экрана → `createPrintDocumentAdapter` → файл; iOS `PdfPrinter.swift`: `WKWebView` + `UIPrintPageRenderer` A4 → `Data`; Linux раннер: `WebKitPrintOperation` в файл; сайт — `iframe.print()`)
- Modify: `item_screen.dart` — `_MenuAction.pdf` в «⋮», после — «Поделиться» файлом (телефон), «Сохранить как» (Linux, сайт — окно браузера)
- Modify: `lib/features/workspace/workspace_keys.dart` — `WsCommand('exportPdf', 'notes', 'picture_as_pdf', ['Ctrl+Shift+E'])` и обработка
- Test: `test/domain/note_pdf_html_test.dart`, `test/features/item/pdf_menu_test.dart`

**Interfaces:**
- Consumes: `htmlDocument`, `sanitizeHtml`, `enabledSnippets` (задача 7), `textInk/markFill` от белого фона (задача 4), `HeadingBlock.align` (5).
- Produces: `notePdfHtml(...)`, `exportNotePdf(BuildContext, String itemId) → Future<void>`, команда `exportPdf`.

- [ ] Тесты HTML документа: H1 = заголовок заметки; `**b**` → `<strong>`; таблица с выравниванием → `<td style="text-align:right">`; галочки → `<input type="checkbox" checked disabled>`; выноска `> [!note]` → `<div class="callout" data-callout="note">`; картинка `![[x.png]]` → `<img src="data:image/png;base64,…">`; HTML-блок — как есть после `sanitizeHtml`; `@page` A4; формула — `<img src="data:image/svg+xml…">` или `<span class="math">` с SVG.
- [ ] Тест меню: «⋮ → Экспорт в PDF» зовёт подменённый `pdfExporterProvider` с id заметки; `Ctrl+Shift+E` на мониторе — то же.
- [ ] Платформы: Android и Linux — проверка руками на стенде/эмуляторе (по слову), iPhone — `ios.yml` (сохранить PDF в артефакт), сайт — Playwright `page.pdf()` того же документа; сравнить с PDF из Obsidian на лабе хозяина: титульный лист на первой странице, таблицы, формулы, поля.
- [ ] Строки: `itemExportPdf`, `pdfSaved`, `pdfNeedsWebkit`.
- [ ] CLAUDE.md проекта: раздел «Редактор, HTML, PDF».
- [ ] Коммит.
