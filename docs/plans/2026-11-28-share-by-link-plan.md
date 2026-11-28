# По ссылке — план реализации

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Подписчик создаёт публичную ссылку на заметку, папку или доску. Гость видит содержимое в браузере без входа, текст зашифрован от сервера.

**Architecture:** Сервер stowa-sync хранит зашифрованные пакеты (`shares`+`share_blobs`), отдаёт их без аутентификации. Приложение шифрует ключом из URL-фрагмента. Страница `stowa.work/s/<id>` — статический HTML с Web Crypto API.

**Tech Stack:** Dart (сервер + клиент), HTML/JS/CSS (страница просмотра), AES-256-GCM, Web Crypto API, marked.js

**Spec:** `docs/specs/2026-11-28-share-by-link-design.md`

## Global Constraints

- Подписка обязательна для создания ссылок
- Шифрование от края до края: сервер не видит открытого текста
- 10 ссылок на аккаунт, 32 МБ на ссылку
- Скрытые папки не шарятся
- Семь языков интерфейса (ru, en, uk, ro, pl, de, es)

## Review Focus

1. Утечка `share_key` в логах сервера или в `Referer` при загрузке blob-ов — ключ только в `#`, fetch без credentials
2. Пакет без ключа в `#` показывает мусор, а не пустую страницу — проверить сообщение «Ссылка неполная»
3. Удаление аккаунта каскадно стирает все share-ы
4. Обновление ссылки после правки заметки не ломает старый URL
5. Файлы больше 32 МБ суммарно отсекаются до загрузки, а не падают на сервере

---

### Task 1: Сервер — миграция и маршруты

**Files:**
- Create: `stowa-sync/migrations/007_shares.sql`
- Modify: `stowa-sync/lib/api.dart`
- Create: `stowa-sync/lib/shares.dart`
- Test: `stowa-sync/test/shares_test.dart`

**Interfaces:**
- Consumes: `SyncApi` (db, billing для проверки подписки, auth middleware)
- Produces: `SharesApi.create(Request) -> Response`, `SharesApi.get(Request) -> Response`, `SharesApi.getPublic(Request) -> Response`, `SharesApi.getBlob(Request) -> Response`, `SharesApi.delete(Request) -> Response`, `SharesApi.update(Request) -> Response`, `SharesApi.list(Request) -> Response`

- [ ] **Step 1: Написать миграцию `007_shares.sql`**

```sql
CREATE TABLE shares (
  id TEXT PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  bundle BYTEA NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  views INTEGER NOT NULL DEFAULT 0,
  active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX shares_account ON shares (account_id);

CREATE TABLE share_blobs (
  share_id TEXT NOT NULL REFERENCES shares(id) ON DELETE CASCADE,
  hash TEXT NOT NULL,
  data BYTEA NOT NULL,
  PRIMARY KEY (share_id, hash)
);
```

- [ ] **Step 2: Написать `lib/shares.dart`**

Класс `SharesApi`:
- `_generateId()` — 12 символов base62 (Random.secure)
- `create(Request, int accountId)` — парсит multipart, проверяет лимиты (10 ссылок, 32 МБ), пишет `shares` + `share_blobs` в транзакции, возвращает `{id}`
- `list(Request, int accountId)` — `SELECT id, created_at, updated_at, views FROM shares WHERE account_id = $1 AND active`
- `delete(Request, int accountId, String id)` — `UPDATE shares SET active = false WHERE id = $1 AND account_id = $2`
- `update(Request, int accountId, String id)` — заменяет bundle и blob-ы в транзакции
- `getPublic(Request, String id)` — `SELECT bundle FROM shares WHERE id = $1 AND active`, инкремент views
- `getBlob(Request, String id, String hash)` — `SELECT data FROM share_blobs WHERE share_id = $1 AND hash = $2`

- [ ] **Step 3: Подключить маршруты в `api.dart`**

```dart
..post('/v1/shares', _paid(_shares.create))
..get('/v1/shares', _paid(_shares.list))
..delete('/v1/shares/<id>', _paidWith(_shares.delete))
..patch('/v1/shares/<id>', _paidWith(_shares.update))
..get('/v1/shared/<id>', _shares.getPublic)
..get('/v1/shared/<id>/blob/<hash>', _shares.getBlob)
```

Публичные маршруты (`getPublic`, `getBlob`) без `_signed`/`_paid`.

- [ ] **Step 4: Написать тесты `test/shares_test.dart`**

- Создание ссылки и получение пакета
- Лимит 10 ссылок
- Лимит 32 МБ
- Удаление (active=false, GET возвращает 404)
- Обновление (новый пакет, старый URL работает)
- Список своих ссылок
- Получение blob-а
- Чужая ссылка — 403 на delete/update
- Удаление аккаунта каскадом стирает shares

- [ ] **Step 5: Запустить тесты**

Run: `cd ~/Projects/GitHub/stowa-sync && nice -n 19 dart test -j 1 test/shares_test.dart`
Expected: PASS

- [ ] **Step 6: Коммит**

```bash
cd ~/Projects/GitHub/stowa-sync
git add migrations/007_shares.sql lib/shares.dart lib/api.dart test/shares_test.dart
git commit -m "feat: share by link — server endpoints and schema"
```

---

### Task 2: Сервер — CORS и Caddy для публичных маршрутов

**Files:**
- Modify: `stowa-sync/lib/api.dart` (CORS для `/v1/shared/`)

**Interfaces:**
- Consumes: маршруты из Task 1
- Produces: заголовки CORS `Access-Control-Allow-Origin: *` на `/v1/shared/*`

- [ ] **Step 1: Добавить CORS middleware для публичных маршрутов**

В `_router()` публичные маршруты `/v1/shared/*` отвечают с `Access-Control-Allow-Origin: *`. Для `OPTIONS` — 204 с заголовками. Страница `stowa.work/s/<id>` будет на том же домене, что и API, но CORS нужен на случай открытия с другого домена.

- [ ] **Step 2: Коммит**

```bash
cd ~/Projects/GitHub/stowa-sync
git add lib/api.dart
git commit -m "feat: CORS for public share endpoints"
```

---

### Task 3: Приложение — шифрование пакета и API-клиент

**Files:**
- Create: `Stowa/lib/services/sync/share_crypto.dart`
- Create: `Stowa/lib/services/sync/share_api.dart`
- Test: `Stowa/test/services/share_crypto_test.dart`

**Interfaces:**
- Consumes: `VaultKey` из `sync_crypto.dart`, `SyncHttp` из `sync_http.dart`
- Produces: `ShareCrypto.seal(ShareBundle, ShareKey) -> (encryptedBundle, encryptedBlobs)`, `ShareCrypto.open(encryptedBundle, ShareKey) -> ShareBundle`, `ShareKey.generate() -> ShareKey`, `ShareKey.toUrlSafe() -> String`, `ShareKey.fromUrlSafe(String) -> ShareKey`, `ShareApi.create(bundle, blobs) -> shareId`, `ShareApi.list() -> List<ShareInfo>`, `ShareApi.delete(id)`, `ShareApi.update(id, bundle, blobs)`

- [ ] **Step 1: Написать тест шифрования**

```dart
test('seal and open roundtrip', () async {
  final key = ShareKey.generate();
  final bundle = ShareBundle(type: ShareType.note, name: 'Test', items: [...]);
  final sealed = await ShareCrypto.seal(bundle, key);
  final opened = await ShareCrypto.open(sealed.bundle, key);
  expect(opened.name, 'Test');
});
```

- [ ] **Step 2: Запустить, убедиться, что падает**

- [ ] **Step 3: Реализовать `share_crypto.dart`**

`ShareKey` — обёртка над 32 байтами, `generate()`, `toUrlSafe()` (base64url без паддинга), `fromUrlSafe()`.

`ShareCrypto.seal()` — шифрует каждое текстовое поле AES-GCM ключом `ShareKey`, файлы-blob-ы шифрует тем же ключом, возвращает JSON-пакет и map blob-хеш → зашифрованные данные.

`ShareCrypto.open()` — обратная операция.

- [ ] **Step 4: Реализовать `share_api.dart`**

HTTP-клиент: `create`, `list`, `delete`, `update` через `SyncHttp`.

- [ ] **Step 5: Запустить тесты**

Run: `cd ~/Projects/GitHub/Stowa && flutter test test/services/share_crypto_test.dart`
Expected: PASS

- [ ] **Step 6: Коммит**

```bash
cd ~/Projects/GitHub/Stowa
git add lib/services/sync/share_crypto.dart lib/services/sync/share_api.dart test/services/share_crypto_test.dart
git commit -m "feat: share crypto and API client"
```

---

### Task 4: Приложение — сборка пакета из заметки и папки

**Files:**
- Create: `Stowa/lib/services/sync/share_packer.dart`
- Test: `Stowa/test/services/share_packer_test.dart`

**Interfaces:**
- Consumes: `ItemsRepository`, `FoldersRepository`, `VaultReader`, `ShareCrypto`
- Produces: `SharePacker.packNote(itemId) -> (ShareBundle, Map<String, List<int>>)`, `SharePacker.packFolder(folderId) -> (ShareBundle, Map<String, List<int>>)`

- [ ] **Step 1: Написать тест**

```dart
test('packNote includes title, body, attachments', () async {
  // TestWorld с заметкой и фото
  final (bundle, blobs) = await packer.packNote(item.id);
  expect(bundle.items.length, 1);
  expect(bundle.items.first.title, 'Test Note');
  expect(blobs, isNotEmpty);
});
```

- [ ] **Step 2: Реализовать `share_packer.dart`**

- `packNote`: читает `ItemFull`, Markdown-текст, вложения (фото < 1200px через `image` package, файлы < 8 МБ), теги, обложку ссылки. Собирает `ShareBundle`.
- `packFolder`: читает папку, все `ItemCard` первого уровня, для каждой читает текст и миниатюру. Итого: список элементов с текстом и blob-ами.
- Оба проверяют, что суммарный размер < 32 МБ.
- Скрытая папка — `ShareError.hidden`.

- [ ] **Step 3: Тесты**

- [ ] **Step 4: Коммит**

---

### Task 5: Приложение — UI создания и управления ссылками

**Files:**
- Create: `Stowa/lib/features/share/share_link_sheet.dart`
- Create: `Stowa/lib/features/settings/share_links_screen.dart`
- Modify: `Stowa/lib/features/item/item_screen.dart` (пункт меню)
- Modify: `Stowa/lib/features/folder/folder_screen.dart` (пункт меню)
- Create: `Stowa/lib/services/sync/share_service.dart`
- Modify: строки `lib/l10n/dict/`

**Interfaces:**
- Consumes: `SharePacker`, `ShareApi`, `ShareCrypto`, `SubscriptionService`
- Produces: `ShareService.createLink(path) -> String url`, `ShareService.removeLink(shareId)`, `ShareService.listLinks() -> List<ShareLink>`, `ShareLinkSheet` (виджет), `ShareLinksScreen` (виджет)

- [ ] **Step 1: Добавить строки**

`tool/add_strings.py` — ключи `shareLink`, `shareLinkCopy`, `shareLinkRemove`, `shareLinkCreating`, `shareLinkNoSubscription`, `shareLinkLimit`, `shareLinkTooLarge`, `shareLinksTitle`, `shareLinkEmpty`, `shareLinkIncomplete`, `shareLinkViews`.

- [ ] **Step 2: Реализовать `share_service.dart`**

Провайдер `shareServiceProvider`. Методы: `createLink(path, type)` → URL, `removeLink(shareId)`, `updateLink(shareId, path, type)`, `listLinks()`. Хранит `share_links` в локальной базе (миграция).

- [ ] **Step 3: Реализовать `share_link_sheet.dart`**

Лист снизу: адрес ссылки, кнопка «Копировать» (Clipboard), QR-код (`qr_flutter`), «Снять ссылку». При создании — прогресс.

- [ ] **Step 4: Добавить пункт «По ссылке» в меню заметки**

В `_NoteMenu` (`item_screen.dart`): после «Поделиться», значок `link`. Без подписки — ведёт на `paywallRoute()`.

- [ ] **Step 5: Добавить пункт «По ссылке» в меню папки**

В `_FolderMenu` (`folder_screen.dart`): аналогично.

- [ ] **Step 6: Реализовать `share_links_screen.dart`**

Список ссылок в настройках Stowa Sync: заголовок, дата, счётчик просмотров, свайп удаляет.

- [ ] **Step 7: Кадры**

`tool/preview/share_link_preview_test.dart` — лист и экран списка.

- [ ] **Step 8: Коммит**

---

### Task 6: Веб-страница просмотра

**Files:**
- Create: `Stowa/site/s/index.html`

**Interfaces:**
- Consumes: `GET /v1/shared/<id>`, `GET /v1/shared/<id>/blob/<hash>`
- Produces: HTML-страница, рендерящая заметку или папку из зашифрованного пакета

- [ ] **Step 1: Написать `site/s/index.html`**

Одна HTML-страница:
- Скрипт берёт `share_id` из `location.pathname`, `share_key` из `location.hash`
- Без `#` — сообщение «Ссылка неполная»
- `fetch` пакета → AES-GCM decrypt (Web Crypto API) → JSON
- Заметка: `marked.js` рендерит Markdown, фото ленивой загрузкой (fetch blob → decrypt → blob URL)
- Папка/доска: карточки в колонках, нажатие раскрывает заметку
- Стиль: графит (#141517 фон, #F2F2F0 текст), Unbounded + Onest с Google Fonts
- Знак S вверху, «Stowa» внизу
- Адаптивный от 320px
- Тёмная/светлая тема по `prefers-color-scheme`

- [ ] **Step 2: Настроить Caddy для `stowa.work/s/*`**

Caddy rewrite: `/s/<id>` → `site/s/index.html` (SPA). Сейчас `stowa.work` отдаёт Flutter-сайт. Нужно: `/s/*` → статический `site/s/index.html`, остальное — Flutter.

- [ ] **Step 3: Проверить в браузере**

Создать тестовую ссылку, открыть в Chromium, убедиться, что заметка и папка рендерятся.

- [ ] **Step 4: Коммит**

---

### Task 7: Обновление ссылки при синхронизации

**Files:**
- Modify: `Stowa/lib/services/sync/sync_service.dart`
- Modify: `Stowa/lib/services/sync/share_service.dart`

**Interfaces:**
- Consumes: `SyncService._loop`, `ShareService`
- Produces: автообновление ссылок после каждого прохода синхронизации

- [ ] **Step 1: Добавить хук в `SyncService`**

После успешного прохода (`_loop`, после `_send` и `_receive`): если есть активные ссылки, проверить, изменились ли зашарированные файлы, и обновить пакет.

- [ ] **Step 2: Тест**

Правка заметки → синхронизация → публичная ссылка отдаёт новый текст.

- [ ] **Step 3: Коммит**

---

### Task 8: Выкатка сервера и страницы

**Files:**
- stowa-sync: docker build, deploy
- Caddy: настройка `/s/*`
- GitHub Pages: `site/s/index.html`

- [ ] **Step 1: Выкатить stowa-sync**

```bash
cd ~/Projects/GitHub/stowa-sync
docker build -t stowa-sync:latest .
docker save stowa-sync:latest | gzip -1 | ssh -i ~/.ssh/togetherly_vps root@86.110.220.22 'gunzip | docker load'
ssh -i ~/.ssh/togetherly_vps root@86.110.220.22 'cd /opt/stowa-sync && docker compose up -d sync'
```

- [ ] **Step 2: Настроить Caddy**

Добавить rewrite `/s/*` → статическая страница перед Flutter-маршрутами.

- [ ] **Step 3: Проверить живьём**

Создать ссылку через API, открыть `stowa.work/s/<id>#<key>`.

- [ ] **Step 4: Коммит CLAUDE.md**

Описать фичу в памяти проекта.
