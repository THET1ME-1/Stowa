"""Собирает макет графиков: подшивает шрифты приложения (урезанные) в template.html.

Запуск: python3 build.py → Stowa-charts.html
"""
import base64
import io
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

HERE = Path(__file__).resolve().parent
FONTS = HERE.parent.parent / 'assets' / 'fonts'
LETTERS = ''.join(chr(c) for c in [*range(0x20, 0x7F), *range(0x400, 0x460)]) + '«»—–−·…’№ \u00a0\u202f'
ICONS = ''.join(chr(c) for c in [0xE5C4, 0xE145, 0xE31D, 0xF1CE, 0xE65F, 0xF039, 0xF0C6, 0xE5D8, 0xE5D4, 0xF097, 0xEF63, 0xEB43])


def packed(name: str, text: str) -> str:
    font = TTFont(FONTS / f'{name}.ttf')
    options = subset.Options()
    options.flavor = 'woff2'
    options.layout_features = ['*']
    worker = subset.Subsetter(options)
    worker.populate(text=text)
    worker.subset(font)
    font.flavor = 'woff2'
    out = io.BytesIO()
    font.save(out)
    return 'data:font/woff2;base64,' + base64.b64encode(out.getvalue()).decode()


html = (HERE / 'template.html').read_text(encoding='utf-8')
for mark, name, text in [('%ONEST%', 'Onest', LETTERS), ('%UNBOUNDED%', 'Unbounded', LETTERS), ('%SYMBOLS%', 'StowaSymbolsFilled', ICONS)]:
    html = html.replace(mark, packed(name, text))
(HERE / 'Stowa-charts.html').write_text(html, encoding='utf-8')
print(len(html) // 1024, 'КБ')
