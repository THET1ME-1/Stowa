# Stowa в App Store — план до подачи

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** подать Stowa 1.0 в App Store одной заявкой, которую не за что отклонить: iPhone и iPad, учётка и ключ для проверяющего, согласие на сторонний ИИ, ролик и заметки по каждому разрешению.

**Architecture:** код общий с сайтом и Android. iPad получает рабочее пространство сайта (`lib/features/workspace/`) с правками под касание и экранную клавиатуру. Сервер stowa-sync получает вход для проверяющего без письма. Карточка и заявка — скриптами `tool/store/` по API, то, чего API не умеет, — через браузер.

**Tech Stack:** Flutter (Dart), Swift (каналы iPhone), Dart-сервер stowa-sync, App Store Connect API (`tool/store/asc.py`), GitHub Actions `ios.yml`, `ios-testflight.yml`.

**Spec:** `docs/specs/2026-12-03-app-store-submission-design.md`

## Global Constraints

- Семь языков интерфейса (ru, en, uk, ro, pl, de, es), ru и en заполнены всегда; строки — `python3 tool/add_strings.py`.
- В сборке App Store ни слова про Lava и Android (правила 3.1.1, 2.3.10).
- Почта и код проверяющего, ключ OpenRouter — только в `~/keys/stowa-review.env`, в репозиторий не кладутся (репозиторий открытый).
- Тесты локально — только затронутые файлы, с потолком из CLAUDE.md; весь набор — `check.yml`.
- Сборки (`ios-testflight.yml`) и подача — только по слову хозяина.
- Сайт порог рабочего пространства не меняет: 1000 точек.

## Review Focus

1. iPad в Split View на трети экрана (~320 точек) — телефонный вид без переполнений, как iPhone SE.
2. Поворот iPad с открытой экранной клавиатурой посреди набора в строке — набранный текст и фокус остаются.
3. Человек, который согласился на ИИ у OpenRouter, а потом вставил ключ Anthropic, — окно согласия появляется снова, разбор до ответа не идёт.
4. Проверяющий жмёт «Восстановить покупку» на учётке, где подписка выдана `admin grant`, — экран говорит «уже есть», а не ошибку.
5. Перетаскивание на холст с iPad файла из iCloud, который ещё не скачан, — файл ложится после загрузки или понятная плашка, без падения.

---

### Task 1: Согласие на отправку заметок стороннему ИИ

Правило 5.1.2(i). Делается на всех платформах.

**Files:**
- Modify: `lib/data/settings_repository.dart` (`AiSettings`: поле `consentHost`, prefs `ai_consent_host`; `active` требует согласия для хоста нынешнего `baseUrl`)
- Create: `lib/features/settings/ai_consent_sheet.dart`
- Modify: `lib/features/settings/settings_screen.dart` (`_KeySheet._save`: после `client.check()`, до `saveKey`)
- Modify: место смены поставщика (`setProvider`) и выключателя `_MainSwitch` — тот же вопрос, если хост изменился
- Test: `test/features/settings/ai_consent_test.dart`

**Interfaces:**
- Produces: `bool AiSettings.consented` (хост `baseUrl` совпал с `consentHost`); `Future<bool> askAiConsent(BuildContext context, AiProvider? provider, String baseUrl)`; `SettingsRepository.saveConsent(String? host)`.

- [ ] **Step 1: тесты** — `ключ без согласия разбор не запускает` (`AiWorker` не шлёт запрос в `world.aiHttp`), `согласие с OpenRouter не годится для Anthropic` (сменили `baseUrl` — `consented == false`), `отказ в окне оставляет ключ и выключает разбор`, `окно называет поставщика и адрес` (текст содержит `openrouter.ai`).
- [ ] **Step 2: прогнать — падают.**
- [ ] **Step 3: окно согласия.** Лист через `showStowaSheet`: кому уходит (имя из `ai_providers.dart` и хост), что уходит (текст заметок, расшифровка голосовых, текст страниц по ссылкам, картинки — если модель видит), что Stowa ключ и заметки себе не берёт; кнопки «Разрешить» (залитая) и «Не сейчас» поровну на всю ширину. Подсказки — одним предложением.
- [ ] **Step 4: старые установки.** Ключ есть, `ai_consent_host` пуст — при первом открытии главной окно спрашивает один раз; до ответа очередь стоит, плашка паузы не показывается.
- [ ] **Step 5: строки на семи языках, тесты зелёные, кадры окна** `tool/preview/ai_consent_preview_test.dart` (360 и 320), посмотреть глазами.
- [ ] **Step 6: политика** — абзац про согласие в `web/legal/privacy.html` и `web/legal/ru/privacy.html`, `docs/store/privacy-answers.md`; страницы — `scp` на сервер.
- [ ] **Step 7: коммит** «ИИ: согласие перед первой отправкой заметок поставщику — правило Apple 5.1.2(i)».

### Task 2: Учётка для проверяющего (сервер stowa-sync)

**Files (репозиторий `~/Projects/GitHub/stowa-sync`):**
- Modify: `lib/config.dart` (`reviewEmail`, `reviewCode` из `STOWA_REVIEW_EMAIL`, `STOWA_REVIEW_CODE`; пусто — входа нет)
- Modify: `lib/api.dart` (`_start`: почта проверяющего — без письма, без `mail_log` и счётчиков, в `codes` хеш постоянного кода; `_verify` без изменений)
- Test: `test/api_test.dart`
- Create: `~/keys/stowa-review.env` (почта проверяющего — только там, в открытом репозитории её нет; код из шести цифр, ключ OpenRouter — когда хозяин даст)

**Interfaces:**
- Produces: вход почтой и кодом из `~/keys/stowa-review.env` на https://sync.stowa.work.

- [ ] **Step 1: тесты** — `почта проверяющего входит постоянным кодом без письма` (поддельная почта не вызвана), `чужая почта по-прежнему получает письмо`, `шестой запрос кода проверяющего за час не 429`, `без STOWA_REVIEW_CODE почта проверяющего — обычная`.
- [ ] **Step 2: прогнать — падают. Step 3: сделать. Step 4: зелёные.**
- [ ] **Step 5: выкатка** по CLAUDE.md stowa-sync (стенд, затем Timeweb), переменные в env контейнера; `admin grant почта-проверяющего 365`.
- [ ] **Step 6: наполнить облако.** Демо-хранилище `python3 -I tool/promo/make_vault.py <папка> design/mockup/img` (из Stowa), вход этой учёткой со стенда Linux, отправка; проверить приём в пустое хранилище второго «устройства».
- [ ] **Step 7: коммит** в stowa-sync «Вход для проверки App Store без письма».

### Task 3: iPad — где включается рабочее пространство

**Files:**
- Modify: `lib/features/workspace/workspace_shell.dart:38` — `workspaceFrom` остаётся 1000; добавить `double workspaceFromFor({required bool tablet})` → `tablet ? 744 : 1000`
- Modify: `lib/core/platform.dart` — `bool isTablet(BuildContext)`: iPhone-сборка и `MediaQuery.sizeOf(context).shortestSide >= 600`
- Modify: `lib/features/home/home_screen.dart:541` — порог через `workspaceFromFor`
- Modify: `lib/features/workspace/workspace_model.dart` — `docksOverlay` при ширине < 1000: `leftOpen` и правый док по умолчанию закрыты, открываются поверх окон с затемнением, касание мимо закрывает
- Modify: `ios/Runner.xcodeproj/project.pbxproj` — `TARGETED_DEVICE_FAMILY = "1,2"` уже стоит, проверить, что `UIRequiresFullScreen` нет
- Test: `test/features/workspace/ipad_layout_test.dart`

**Interfaces:**
- Produces: `workspaceFromFor`, `isTablet`, `WorkspaceController.docksOverlay` (bool, считается от ширины).

- [ ] **Step 1: тесты** — размеры 744×1133, 820×1180, 1032×1376, 1180×820, 1376×1032, 320×1133 (Split View): с 744 рабочее пространство, ниже — телефон; при 820 доки закрыты и открываются поверх; ни одного переполнения (`tester.takeException() == null`).
- [ ] **Step 2–4:** падают → сделать → зелёные.
- [ ] **Step 5: кадры** `tool/preview/ipad_preview_test.dart` для всех шести размеров, посмотреть глазами, особенно 744 и 820.
- [ ] **Step 6: коммит.**

### Task 4: iPad — пальцы наравне с мышью

**Files:**
- Modify: всё из `grep -rln -E "onSecondaryTap|MouseRegion|onHover" lib/features/workspace lib/features/canvas lib/features/item lib/features/home` (сейчас: `workspace_home.dart`, `workspace_settings.dart`, `workspace_docks.dart`, `workspace_shell.dart`, `canvas_kit.dart`, `canvas_file_screen.dart`, `item_screen.dart`)
- Create: `lib/core/widgets/pointer_kind.dart` — `bool hasMouse(BuildContext)` по `RendererBinding.instance.mouseTracker.mouseIsConnected`, слушает смену
- Test: `test/features/workspace/touch_parity_test.dart`

**Interfaces:**
- Produces: `hasMouse(context)`; правило — у каждого `onSecondaryTap` есть `onLongPress` с тем же действием.

- [ ] **Step 1: тест-сторож** читает исходники `lib/` и падает, если в файле `onSecondaryTap` больше, чем `onLongPress` рядом (как сторож путей `paths_test.dart`); тесты касанием: долгое нажатие на вкладке, на карточке холста, на заметке в доке открывает то же меню, что правая кнопка.
- [ ] **Step 2–4:** падают → сделать → зелёные. Скрытое до наведения без мыши видно всегда; цели касания от 44; ручка деления окна ловит полосу 24.
- [ ] **Step 5: коммит.**

### Task 5: iPad — экранная клавиатура в рабочем пространстве

**Files:**
- Modify: `lib/features/workspace/workspace_shell.dart` — строка ввода поднимается над клавиатурой через `AboveSystemBar(lift:)`, окна и доки не читают `viewInsets`
- Test: `test/features/home/keyboard_frames_test.dart` — добавить случай «рабочее пространство 1180×820»

- [ ] **Step 1: тест** — за 20 кадров выезда клавиатуры в рабочем пространстве ни одной сборки окон, доков и карточек; строка над клавиатурой целиком.
- [ ] **Step 2–4:** падает → сделать → зелёный.
- [ ] **Step 5: коммит.**

### Task 6: iPad — поворот и Split View без потерь

**Files:**
- Modify: `lib/features/home/home_screen.dart` — `WorkspaceController` живёт выше переключения `wide`/`phone`, телефонный вид его не сбрасывает; набранное в строке — общий `LineController`
- Test: `test/features/workspace/rotation_test.dart`

- [ ] **Step 1: тест** — открыть две вкладки и деление, сменить размер 1180→820→320→1180: вкладки и деление на месте; набрать «купить хлеб» при 1180, сменить на 820 — текст и фокус в строке.
- [ ] **Step 2–4:** падает → сделать → зелёный.
- [ ] **Step 5: коммит.**

### Task 7: iPad — файлы на холст перетаскиванием

**Files:**
- Create: `ios/Runner/DropChannel.swift` — `UIDropInteraction` на виде Flutter, канал `stowa/drop`: копирует файлы в `tmp/drop/<uuid>/`, шлёт `{paths: [...], x, y}` в точках вида; файл из iCloud ждёт `loadFileRepresentation`
- Modify: `ios/Runner/AppDelegate.swift` или `SceneDelegate.swift` — регистрация
- Create: `lib/core/fs/drop_source.dart` — общий вход: `desktop_drop` на сайте и компьютере, `stowa/drop` на iPad; экраны холста зовут его, а не `desktop_drop` напрямую
- Modify: `lib/features/canvas/canvas_kit.dart`, `canvas_file_screen.dart`
- Test: `test/core/fs/drop_source_test.dart` (подменённый канал), `tool/ios_tests/` — нет, проверка в ios.yml

**Interfaces:**
- Produces: `Stream<DroppedFiles> dropsOf(BuildContext)`; `DroppedFiles {List<String> paths; Offset at;}`.

- [ ] **Step 1: тест** — сообщение канала `{paths, x, y}` даёт карточку холста в точке `x, y` с переносом файла (не копией: файл временный, свой).
- [ ] **Step 2–4:** падает → сделать → зелёный.
- [ ] **Step 5: коммит.**

### Task 8: Проход экранов на iPad, снимки 13"

**Files:**
- Modify: `.github/workflows/ios.yml` — вход `device: iphone|ipad`, для `ipad` симулятор `iPad Pro 13-inch`, проход дважды: портрет и пейзаж. Поворачивает сам маршрут: шаг `rotate` зовёт `SystemChrome.setPreferredOrientations` и ждёт новый размер (у `simctl` команды поворота нет)
- Modify: `integration_test/walk.dart` — шаги рабочего пространства (вкладки, деление, док поверх, холст)
- Modify: `tool/store/fill_asc_listing.py` — набор `APP_IPAD_PRO_3GEN_129`, 2064×2752, по 8 снимков en-US и ru

- [ ] **Step 1:** `gh workflow run ios.yml -f device=ipad`, ждать по CLAUDE.md, листы по пять — глазами каждый кадр.
- [ ] **Step 2:** то же `device=iphone` — ничего не сломалось.
- [ ] **Step 3:** снимки карточки iPad — те же сцены, что у iPhone 6.7; залить скриптом, проверить через API (`appScreenshotSets`).
- [ ] **Step 4: коммит.**

### Task 9: Сборка в TestFlight и живой iPhone

- [ ] **Step 1:** в портале developer.apple.com есть группа `group.app.stowa`, привязана к `app.stowa`, `app.stowa.Share`, `app.stowa.Widget` (проверить, не создана — создать через браузер).
- [ ] **Step 2:** по слову хозяина — `gh workflow run ios-testflight.yml`; шаг «Права, манифесты и версии в .ipa» зелёный; значок из `tool/brand/make_icons.py` в сборке (запись «ждёт логотип» в CLAUDE.md устарела — проверить и поправить).
- [ ] **Step 3:** сборка `VALID` в ASC (`/v1/builds`), анкета шифрования (`usesNonExemptEncryption`) — только стандартное шифрование ОС и HTTPS → освобождение; в `Info.plist` `ITSAppUsesNonExemptEncryption = NO`, если ещё нет.
- [ ] **Step 4:** если у хозяина есть iPhone — прогон из TestFlight по списку ролика (Task 10), падения — в Bugsink проект 3.

### Task 10: Ролик и заметки для проверяющего

**Files:**
- Modify: `.github/workflows/ios.yml` — вход `video: true`: `xcrun simctl io <dev> recordVideo out/review.mp4` вокруг отдельного маршрута `integration_test/review_walk.dart`
- Create: `integration_test/review_walk.dart`
- Create: `web/review/ios/index.html` (ролик и оглавление по секундам, en), выкладка как `web/review/`
- Create: `docs/store/app-review-notes.md` — текст заметок (без почты, кода и ключа: их скрипт берёт из `~/keys/stowa-review.env`)
- Modify: `tool/store/fill_asc_listing.py` — `appStoreReviewDetail` (контакт, телефон, `demoAccountRequired`, `demoAccountName`, `demoAccountPassword` = код, `notes`), вложение ролика (`appStoreReviewAttachments`, порядок — память `asc_api_submission`)

Ролик по порядку, с подписями на кадре: место — напоминание у места при закрытом приложении (`simctl location set` внутрь круга) и окно «всегда»; голосовая (микрофон); камера и фото; «Поделиться» из Safari; виджеты; кнопки уведомления «Готово» и «Через час»; ввод ключа, окно согласия, разбор; вход учёткой проверяющего, синхронизация; покупка в песочнице, «Восстановить покупку»; удаление аккаунта; iPad — рабочее пространство.

- [ ] **Step 1:** маршрут и запись, ролик просмотреть целиком глазами, длина до 3 минут.
- [ ] **Step 2:** заметки: по каждому разрешению (камера, микрофон, фото, сохранение в фото, место «при использовании» и «всегда», Face ID, уведомления, фон `fetch` и `processing`) — когда спрашивается, что без него не работает, секунда в ролике. Вычитать `stop-slop`.
- [ ] **Step 3:** залить, проверить API, коммит.

### Task 11: Карточка, подписки и подача

- [ ] **Step 1: подписки** — снимок экрана покупки для проверки у трёх (`asc_subscriptions.py скриншот()`), локализации, статус `READY_TO_SUBMIT`.
- [ ] **Step 2: Китай** — `CANNOT_SELL` → `available: false` (память `asc_api_submission`).
- [ ] **Step 3: анкета приватности** в ASC через браузер по `docs/store/privacy-answers.md` (API — 404); проверить, что про согласие на ИИ и синхронизацию ответы совпадают с политикой.
- [ ] **Step 4: сборка к версии** (`PATCH /relationships/build`), `whatsNew` не нужен для 1.0, рейтинг пересмотреть (ИИ-содержимое — вопрос анкеты).
- [ ] **Step 5: подача по слову хозяина.** Версия в заявку; первые подписки — руками в ASC «Добавить для проверки» на странице каждой подписки и группы (память `asc_api_submission`); `submitted: true`; состояние `WAITING_FOR_REVIEW` проверить API.
- [ ] **Step 6:** CLAUDE.md проекта и память `project_stowa` — что подано и когда.
