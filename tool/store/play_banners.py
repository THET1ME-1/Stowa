#!/usr/bin/env python3
"""Снимки телефона для карточки Google Play (1080×1920, восемь штук на язык).

Раскладка — tool/store/play_banners.html: полоса 8640×1920 с формами M3 Expressive через стыки
кадров, телефоны с наклоном, подпись одним предложением. Экраны — настоящие снимки приложения
из прогона «Снимки и видео для магазинов (iPhone)»:

    gh run download <id> -R THET1ME-1/Stowa -n store-screenshots -D <папка>
    python3 tool/store/play_banners.py <папка>

Строку состояния iPhone рамка закрывает своей, цвет под ней берётся со снимка.
Итог: build/store/play/<ru|en>/banner-<1..8>.png и strip.png (вся полоса), их заливает
python3 tool/store/fill_play_listing.py --phones build/store/play (описание не трогает).
"""
from __future__ import annotations

import json
import pathlib
import sys
import urllib.parse

from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parents[2]
PAGE = ROOT / 'tool' / 'store' / 'play_banners.html'
OUT = ROOT / 'build' / 'store' / 'play'
SHOTS = ['01-home', '02-folder', '03-note', '04-search', '05-editor', '06-catalog', '07-themes', '08-tags']
TILE_W, TILE_H, COUNT = 1080, 1920, 8


def status_colors(source: pathlib.Path, lang: str) -> dict[str, str]:
    """Цвет под строкой состояния каждого снимка: пиксель у левого края под часами."""
    colors = {}
    for shot in SHOTS:
        image = Image.open(source / lang / f'{lang}-{shot}.png').convert('RGB')
        r, g, b = image.getpixel((8, 172))
        colors[shot] = f'#{r:02x}{g:02x}{b:02x}'
    return colors


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    source = pathlib.Path(sys.argv[1]).resolve()
    if (source / 'store-screenshots').is_dir():
        source = source / 'store-screenshots'
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch()
        page = browser.new_page(viewport={'width': TILE_W * COUNT, 'height': TILE_H}, device_scale_factor=1)
        for lang in ('ru', 'en'):
            query = urllib.parse.urlencode({
                'lang': lang,
                'src': source.as_uri(),
                'colors': json.dumps(status_colors(source, lang)),
            })
            page.goto(f'{PAGE.as_uri()}?{query}')
            page.evaluate('window.ready')
            folder = OUT / lang
            folder.mkdir(parents=True, exist_ok=True)
            strip_path = folder / 'strip.png'
            page.screenshot(path=str(strip_path), full_page=False)
            strip = Image.open(strip_path).convert('RGB')
            strip.save(strip_path, optimize=True)
            for number in range(COUNT):
                tile = strip.crop((number * TILE_W, 0, (number + 1) * TILE_W, TILE_H))
                tile.save(folder / f'banner-{number + 1}.png', optimize=True)
            print(f'{lang}: {folder}')
        browser.close()


if __name__ == '__main__':
    main()
