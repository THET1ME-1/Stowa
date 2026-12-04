#!/usr/bin/env python3
"""Заливка описания и скриншотов Stowa в App Store Connect.

Запуск:
    python3 tool/store/fill_asc_listing.py [--banners ПАПКА]   описание и снимки iPhone 6.7"
    python3 tool/store/fill_asc_listing.py --ipad build/store/ipad   только снимки iPad 13"
Снимки iPad собирает tool/store/ipad_banners.py.
"""
from __future__ import annotations

import hashlib
import pathlib
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from asc import call, get, APP_ID

VERSION_ID = 'fc7f2ce5-f037-4bdf-8ca8-cbb084ec90f1'

DESC_RU = """\
Закинул и пошёл. Stowa сохраняет заметку за долю секунды: текст, ссылку, фото, голосовое. Потом раскладывает её по папкам, ставит теги и находит в тексте напоминание.

Одна строка и ищет, и сохраняет. Набрал «рецепт», и заметка ушла в нужную папку. Дописал «завтра в 10», и Stowa напомнит.

Что умеет:
• Папки с иконками и цветами
• Теги и правила сортировки: набрал слово, заметка легла куда надо
• Markdown: заголовки, списки, код, формулы
• Напоминания из текста: «в пятницу», «через 2 часа», «12 декабря в 09:00»
• Напоминания у места: «купить молоко у аптеки»
• Чеклисты с галочками прямо в ленте
• Превью ссылок, статьи целиком, обложки роликов
• Поиск по тексту, тегам, папкам и вложениям
• Холсты и базы в формате Obsidian
• На iPad рабочее пространство: вкладки, деление окна, боковые панели
• Виджеты на экране «Домой»
• Темы: графит, 10 цветов, свой оттенок, чёрный фон
• Скрытые папки под Face ID или кодом

ИИ работает по вашему собственному ключу: OpenRouter, Anthropic, OpenAI и другие поставщики. Перед первой отправкой Stowa спрашивает разрешение и показывает, что уйдёт поставщику. Без ключа заметки раскладывают правила и вы сами.

Заметки лежат на устройстве обычными файлами Markdown, хранилище открывается в Obsidian. Аккаунт не нужен.

Stowa Sync — подписка на синхронизацию между устройствами: шифрование на устройстве, история версий, облако для файлов. Подписка продлевается автоматически, отключить продление можно в настройках Apple ID не позже чем за сутки до конца срока.

Условия: https://stowa.work/ru/terms
Политика конфиденциальности: https://stowa.work/ru/privacy"""

DESC_EN = """\
Drop it and go. Stowa saves a note in a split second: text, link, photo, voice memo. Then it files the note into a folder, adds tags and finds the reminder in your words.

One bar searches and saves. Type "recipe" and the note lands in the right folder. Add "tomorrow at 10" and Stowa reminds you.

What it does:
• Folders with icons and colors
• Tags and sorting rules: type a word, the note goes where it belongs
• Markdown: headings, lists, code, formulas
• Reminders from text: "on Friday", "in 2 hours", "December 12 at 9 AM"
• Location reminders: "buy milk near the pharmacy"
• Checklists you tick right in the feed
• Link previews, full articles, video covers
• Search across text, tags, folders and attachments
• Canvases and bases in Obsidian format
• iPad workspace: tabs, split windows, side panels
• Home Screen widgets
• Themes: graphite, 10 colors, your own shade, true black
• Hidden folders behind Face ID or a passcode

AI runs on your own key: OpenRouter, Anthropic, OpenAI and other providers. Before the first request Stowa asks for your permission and shows what will be sent. Without a key, rules and you do the sorting.

Notes live on your device as plain Markdown files, and the vault opens in Obsidian. No account required.

Stowa Sync is a subscription for syncing between devices: on-device encryption, version history, cloud storage for files. It renews automatically; turn off renewal in your Apple ID settings at least 24 hours before the period ends.

Terms of Use: https://stowa.work/terms
Privacy Policy: https://stowa.work/privacy"""

KEYWORDS_RU = "заметки, блокнот, markdown, напоминания, папки, теги, чеклист, дневник, сортировка, telegram"
KEYWORDS_EN = "notes, notepad, markdown, reminders, folders, tags, checklist, journal, sorting, telegram"

PROMO_RU = "Закинул и пошёл. Заметки с папками, тегами и ИИ-разбором."
PROMO_EN = "Drop it and go. Notes with folders, tags and AI sorting."

WHATS_NEW_RU = "Первый выпуск Stowa."
WHATS_NEW_EN = "First release of Stowa."


def ensure_locale(version_id: str, locale: str) -> str:
    """Создаёт локализацию, если нет. Возвращает id."""
    locs = get(f'/v1/appStoreVersions/{version_id}/appStoreVersionLocalizations')
    for l in locs.get('data', []):
        if l['attributes']['locale'] == locale:
            return l['id']
    result = call('POST', '/v1/appStoreVersionLocalizations', json={
        'data': {
            'type': 'appStoreVersionLocalizations',
            'attributes': {'locale': locale},
            'relationships': {
                'appStoreVersion': {
                    'data': {'type': 'appStoreVersions', 'id': version_id}
                }
            }
        }
    })
    return result['data']['id']


def update_locale(loc_id: str, description: str, keywords: str,
                  promo: str):
    """Обновляет тексты локализации."""
    call('PATCH', f'/v1/appStoreVersionLocalizations/{loc_id}', json={
        'data': {
            'type': 'appStoreVersionLocalizations',
            'id': loc_id,
            'attributes': {
                'description': description,
                'keywords': keywords,
                'promotionalText': promo,
            }
        }
    })


IPHONE = 'APP_IPHONE_67'
# iPad Pro 13" (2064×2752): обязателен, раз сборка заявлена и для iPad
IPAD = 'APP_IPAD_PRO_3GEN_129'


def delete_all_screenshots(loc_id: str, display: str = IPHONE):
    """Удаляет все скриншоты локализации одного размера экрана."""
    shots = get(f'/v1/appStoreVersionLocalizations/{loc_id}/appScreenshotSets',
                **{'filter[screenshotDisplayType]': display})
    for s in shots.get('data', []):
        existing = get(f'/v1/appScreenshotSets/{s["id"]}/appScreenshots')
        for sc in existing.get('data', []):
            call('DELETE', f'/v1/appScreenshots/{sc["id"]}')
        time.sleep(0.3)


def get_or_create_screenshot_set(loc_id: str, display: str = IPHONE) -> str:
    """Получает или создаёт набор скриншотов одного размера экрана."""
    sets = get(f'/v1/appStoreVersionLocalizations/{loc_id}/appScreenshotSets',
               **{'filter[screenshotDisplayType]': display})
    if sets.get('data'):
        return sets['data'][0]['id']
    result = call('POST', '/v1/appScreenshotSets', json={
        'data': {
            'type': 'appScreenshotSets',
            'attributes': {'screenshotDisplayType': display},
            'relationships': {
                'appStoreVersionLocalization': {
                    'data': {'type': 'appStoreVersionLocalizations', 'id': loc_id}
                }
            }
        }
    })
    return result['data']['id']


def upload_screenshot(set_id: str, path: pathlib.Path, position: int):
    """Загружает один скриншот в App Store Connect."""
    data = path.read_bytes()
    md5 = hashlib.md5(data).hexdigest()
    size = len(data)

    reservation = call('POST', '/v1/appScreenshots', json={
        'data': {
            'type': 'appScreenshots',
            'attributes': {
                'fileName': path.name,
                'fileSize': size,
            },
            'relationships': {
                'appScreenshotSet': {
                    'data': {'type': 'appScreenshotSets', 'id': set_id}
                }
            }
        }
    })

    screenshot_id = reservation['data']['id']
    ops = reservation['data']['attributes'].get('uploadOperations', [])

    for op in ops:
        url = op['url']
        headers_list = op.get('requestHeaders', [])
        offset = op.get('offset', 0)
        length = op.get('length', size)
        chunk = data[offset:offset + length]

        import urllib.request
        req = urllib.request.Request(url, data=chunk, method=op['method'])
        for h in headers_list:
            req.add_header(h['name'], h['value'])
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                r.read()
        except Exception as e:
            print(f"    Ошибка загрузки чанка: {e}")
            return None

    call('PATCH', f'/v1/appScreenshots/{screenshot_id}', json={
        'data': {
            'type': 'appScreenshots',
            'id': screenshot_id,
            'attributes': {
                'uploaded': True,
                'sourceFileChecksum': md5,
            }
        }
    })

    return screenshot_id


def upload_set(loc_id: str, img_dir: pathlib.Path, display: str) -> None:
    """Заменяет набор снимков одного размера экрана файлами banner-*.png из папки."""
    print(f"  {display}: удаляю старые снимки...")
    delete_all_screenshots(loc_id, display)
    set_id = get_or_create_screenshot_set(loc_id, display)
    files = sorted(img_dir.glob('banner-*.png'), key=lambda f: int(f.stem.split('-')[1]))
    for i, f in enumerate(files):
        print(f"  {f.name} ({i+1}/{len(files)})...", end=' ', flush=True)
        print("ОК" if upload_screenshot(set_id, f, i) else "ОШИБКА")
        time.sleep(1)


def main():
    banner_base = None
    ipad_base = None
    for i, arg in enumerate(sys.argv[1:], 1):
        if arg == '--banners' and i < len(sys.argv) - 1:
            banner_base = pathlib.Path(sys.argv[i + 1])
        if arg == '--ipad' and i < len(sys.argv) - 1:
            ipad_base = pathlib.Path(sys.argv[i + 1])

    # только снимки iPad: описание и снимки iPhone не трогаем
    if ipad_base:
        for locale in ('ru', 'en-US'):
            loc_id = ensure_locale(VERSION_ID, locale)
            print(f"Локализация {locale}")
            upload_set(loc_id, ipad_base / locale[:2], IPAD)
        return

    if not banner_base:
        banner_base = pathlib.Path(
            "/tmp/claude-1000/-home-alelx/7fd52c49-904f-4adf-9783-dd7069ed758f/"
            "scratchpad/store-screenshots-v4/banners/ios"
        )

    for locale, desc, kw, promo in [
        ('ru', DESC_RU, KEYWORDS_RU, PROMO_RU),
        ('en-US', DESC_EN, KEYWORDS_EN, PROMO_EN),
    ]:
        print(f"\n{'='*40}")
        print(f"Локализация {locale}")
        print(f"{'='*40}")

        loc_id = ensure_locale(VERSION_ID, locale)
        print(f"  id: {loc_id}")

        print("  Описание...", end=' ', flush=True)
        update_locale(loc_id, desc, kw, promo)
        print("ОК")

        lang_short = locale[:2]
        img_dir = banner_base / lang_short
        if not img_dir.is_dir():
            print(f"  Папка {img_dir} не найдена, скриншоты пропущены.")
            continue

        print("  Удаляю старые скриншоты...")
        delete_all_screenshots(loc_id)

        set_id = get_or_create_screenshot_set(loc_id)
        print(f"  Набор скриншотов: {set_id}")

        files = sorted(img_dir.glob('banner-*.png'))
        for i, f in enumerate(files):
            print(f"  {f.name} ({i+1}/{len(files)})...", end=' ', flush=True)
            result = upload_screenshot(set_id, f, i)
            if result:
                print("ОК")
            else:
                print("ОШИБКА")
            time.sleep(1)

    print("\nГотово. Страница App Store обновлена.")


if __name__ == '__main__':
    main()
