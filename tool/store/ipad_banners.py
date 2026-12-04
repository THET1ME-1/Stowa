#!/usr/bin/env python3
"""Снимки iPad 13" для карточки App Store (2064×2752) в виде снимков iPhone 6.7".

Те же восемь сцен и подписей, что у iPhone: тёмный фон, заголовок Unbounded, подзаголовок
Onest, короткая цветная полоса (цвет — как у снимка iPhone с тем же номером), под ней экран
приложения. Шестая сцена своя, iPad: окна рядом.

Экраны рисует само приложение настоящим кодом:
    TMPDIR=~/.cache/flutter-tmp flutter test tool/preview/ipad_store_preview_test.dart
Потом:
    python3 tool/store/ipad_banners.py
Итог: build/store/ipad/<en|ru>/banner-<1..8>.png.
"""
from __future__ import annotations

import pathlib

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
FONTS = ROOT / 'assets' / 'fonts'
OUT = ROOT / 'build' / 'store' / 'ipad'

W, H = 2064, 2752
BACKGROUND = (20, 21, 23)
TITLE = (245, 245, 243)
SUBTITLE = (150, 151, 155)

# цвета полос — сняты со снимков iPhone в карточке (по порядку)
ACCENTS = [(253, 159, 151), (245, 168, 115), (252, 197, 101), (223, 211, 104),
           (180, 224, 132), (117, 211, 163), (80, 211, 204), (94, 203, 243)]

CAPTIONS = {
    'en': [
        ('Everything in place', 'Daily feed, colored folders'),
        ('Folders with character', 'Icon, color and three views'),
        ("Won't forget", 'Checklists and reminders'),
        ('One search bar', 'Search and save in one'),
        ('Write freely', 'Markdown in a tab of its own'),
        ('Side by side', 'Tabs, split windows, side panels'),
        ('Make it yours', '10 colors and custom shades'),
        ('Auto-sort rules', "Type 'recipe' — filed away"),
    ],
    'ru': [
        ('Всё на месте', 'Лента по дням, цветные папки'),
        ('Папки с характером', 'Иконка, цвет и три вида'),
        ('Не забудешь', 'Чеклисты и напоминания'),
        ('Одна строка', 'Ищет и сохраняет'),
        ('Пишите свободно', 'Markdown в своей вкладке'),
        ('Окна рядом', 'Вкладки, деление окна, панели'),
        ('Под вас', '10 цветов и свой оттенок'),
        ('Правила сортировки', 'Набрал «рецепт» — ушло в папку'),
    ],
}


def font(name: str, size: int, weight: bytes | None = None) -> ImageFont.FreeTypeFont:
    face = ImageFont.truetype(str(FONTS / name), size)
    if weight:
        face.set_variation_by_name(weight)
    return face


def centered(draw: ImageDraw.ImageDraw, y: int, text: str, face: ImageFont.FreeTypeFont, fill) -> None:
    width = draw.textlength(text, font=face)
    draw.text(((W - width) / 2, y), text, font=face, fill=fill)


def banner(raw: pathlib.Path, title: str, subtitle: str, accent: tuple[int, int, int]) -> Image.Image:
    canvas = Image.new('RGB', (W, H), BACKGROUND)
    draw = ImageDraw.Draw(canvas)
    title_face = font('Unbounded.ttf', 118, b'Bold')
    # длинный заголовок не шире поля
    while draw.textlength(title, font=title_face) > W - 200:
        title_face = font('Unbounded.ttf', title_face.size - 4, b'Bold')
    centered(draw, 200, title, title_face, TITLE)
    centered(draw, 372, subtitle, font('Onest.ttf', 58, b'Medium'), SUBTITLE)
    # полоса над экраном, как у iPhone
    draw.rounded_rectangle(((W - 120) / 2, 520, (W + 120) / 2, 534), radius=7, fill=accent)

    # экран: по ширине с полями, скругление и тонкая обводка, низ уходит за край
    screen = Image.open(raw).convert('RGB')
    width = 1840
    height = round(screen.height * width / screen.width)
    screen = screen.resize((width, height), Image.LANCZOS)
    left, top = (W - width) // 2, 600
    mask = Image.new('L', (width, height), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, width - 1, height - 1), radius=56, fill=255)
    canvas.paste(screen, (left, top), mask)
    draw.rounded_rectangle((left - 2, top - 2, left + width + 1, top + height + 1), radius=58, outline=(52, 53, 57), width=3)
    return canvas


def main() -> None:
    for lang, captions in CAPTIONS.items():
        folder = OUT / lang
        for number, ((title, subtitle), accent) in enumerate(zip(captions, ACCENTS), start=1):
            raw = folder / f'raw-{number}.png'
            if not raw.exists():
                raise SystemExit(f'нет {raw}: сперва flutter test tool/preview/ipad_store_preview_test.dart')
            banner(raw, title, subtitle, accent).save(folder / f'banner-{number}.png', optimize=True)
            print(f'{lang} {number}: {title}')


if __name__ == '__main__':
    main()
