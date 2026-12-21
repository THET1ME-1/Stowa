# Режим «Попросить ИИ» — план

**Цель:** поручение в строке («составь список покупок на неделю», «собери отчёт о продажах из заметок») превращается в готовые заметки.

**Устройство:** договор с моделью в `domain/ask_contract.dart`, исполнитель `services/ask_service.dart` со своим провайдером, запись через `CaptureService.captureAll` с `byAi`, режим строки — флаг `LineController.asking` и кнопка-искорка в `LineDock`.

**Описание:** `docs/specs/2026-12-21-ask-mode-design.md`.

## Общие правила

- ИИ только по ключу человека; клиент — как у очереди (`active`, `retryAt`).
- Скрытое модель не видит: папки `hidden = 0`, найденное из скрытых папок выбрасывается.
- Строки — `tool/add_strings.py`, ru и en обязательны, остальные пять языков тоже; «заметки», подсказка в одно предложение.
- Код — Read и Edit, `dart format` не гонять; тесты только затронутые, с потолком (`systemd-run … -p CPUQuota=500% … flutter test -j 3 <файлы>`).

## Что проверить особо

1. Открытая скрытая папка: найденная в ней заметка не уходит модели (тест в задаче 2).
2. Модель вернула чужой id папки или источника, прошлое время, 40 заметок — отброшено и урезано до 10 (задача 1).
3. Ответ без схемы, обёрнутый в текст, разбирается (задача 1).
4. Ошибка сети — текст поручения возвращается в строку в режиме (задача 4).
5. «на неделю» в режиме не даёт чипа напоминания (задача 3).

---

### Задача 1. Договор с моделью

Файлы: создать `lib/domain/ask_contract.dart`, тест `test/domain/ask_contract_test.dart`; в `ai_contract.dart` открыть `_jsonObject` как `firstJsonObject` (для повторного использования).

Даёт:
- `class AskContext { request, folders: List<FolderForAi>, tags: List<TagForAi>, now, timeZone, found: List<FoundNote>? }`
- `class FoundNote { id, title, text, folderName?, createdAt }`
- `class AskNote { title, body, folderId?, newFolder: NewFolder?, tagNames, reminder? }`
- `class AskAnswer { notes: List<AskNote>, search: List<String>, sources: List<String> }`
- `List<Map<String, Object?>> buildAskMessages(AskContext)`, `Map<String, Object?> askResponseFormat()`, `AskAnswer? parseAskAnswer(String content, AskContext context, {bool Function(String)? isIcon})`
- `const askNotesLimit = 10`, `askSearchLimit = 4`.

Тесты: папка по id и по имени; чужой id → null; напоминание в прошлом → null, полночь → 9:00; заметок 12 → 10; пустой заголовок и текст → заметка выброшена; источники только из `found`; поиск не больше 4 и без пустых; ответ в ограде ```json разбирается; найденные заметки попадают в сообщение, скрытых в контексте нет (это обязанность сборщика контекста, тут — что `found` идёт как дали).

### Задача 2. Исполнитель и запись

Файлы: `lib/services/ask_service.dart`, `lib/services/capture_service.dart` (поле `byAi`), `lib/services/ai_worker.dart` (вынести `foldersForAi(db)` и `createAiFolder(db, name, icon, clock)` наверх), `lib/data/providers.dart` (`askServiceProvider`, `askAvailableProvider`), `lib/main.dart` (`_runPanel`: `askAvailableProvider` → false), тест `test/services/ask_service_test.dart`.

Даёт:
- `CaptureInput.byAi` (bool, по умолчанию false): папка от модели — `SortedBy.ai`, задачи ИИ нет, `sortState` — sorted; `CaptureInput.aiTagNames` — теги с `TagSource.ai`.
- `class AskService { Future<AskResult> run(AskRequest request); void cancel(int id); Stream<AskProgress> get progress }`
- `class AskRequest { text, chosenFolderId?, chosenTags, sourceReason }`
- `sealed AskResult`: `AskDone(ids, titles)`, `AskFailed(AskFailure reason, {String? detail})`, `AskCancelled`
- `enum AskFailure { off, network, auth, payment, rateLimit, timeout, empty, nothingFound }`

Тесты (MockClient): список покупок одним запросом — 1 заметка с `- [ ]`, `sortedBy ai`, нет строки в `ai_jobs`; отчёт — первый ответ с `search`, второй получает найденную заметку и ставит связь-источник; заметка в открытой скрытой папке не попадает во второй запрос; чип папки главнее модели (`SortedBy.user`); 401 → пауза `auth`, результат `AskFailed(auth)`; поиск пуст → `nothingFound`, второго запроса нет; журнал `ai_log` пишется.

### Задача 3. Режим строки

Файлы: `lib/features/composer/line_controller.dart` (`asking`), `lib/domain/ask_cue.dart` (`looksLikeAsk(text)` — повелительный глагол первым словом, семь языков), `lib/domain/line_query.dart` (`LineCommand.ask`), `panel_model.dart` (`AskRow`, режим), `panel_text.dart`, словари, тесты `test/domain/ask_cue_test.dart`, `test/features/composer/line_controller_test.dart` (дописать).

Тесты: `looksLikeAsk('составь список дел')` — да, `('купить молоко')` — нет, `('make a packing list')` — да; `asking` = true → `reminder` и `placeCue` пусты для «на неделю в пятницу в 10»; `buildPanel` в режиме даёт одну `AskRow` и никакого поиска; вне режима с «составь …» и `askAvailable` — `AskRow` над `SaveRow`, белая остаётся `SaveRow`.

### Задача 4. Строка в приложении

Файлы: `lib/features/composer/line_dock.dart`, `lib/features/home/saved_toast.dart` (`busy`), тест `test/features/composer/ask_mode_test.dart`, кадры `tool/preview/ask_mode_preview_test.dart` (320, 360, 412).

Тесты (виджет): искорки нет без ключа и под `writeOnly`; касание искорки — чип «Попросить ИИ», кнопка «Сделать»; «Сделать» — строка пуста, плашка «Делаю»; ответ модели — плашка «Готово: …», «Отменить» уносит заметку в корзину; 401 — текст снова в строке в режиме.

### Задача 5. Политика и память

`web/legal/privacy.html`, `web/legal/ru/privacy.html`, `docs/store/privacy-answers.md`, раздел в `CLAUDE.md` проекта. Анализ, затронутые тесты, коммит и пуш в `main`, `check.yml` зелёный.
