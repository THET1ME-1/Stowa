"""Центр баннера уведомления на экране симулятора — для касания AXe.

Читает дерево `axe describe-ui` со входа и печатает «x y» самого маленького элемента в верхней
трети экрана, в подписи которого есть заданный текст (название заметки). Не нашлось — выход 1.

    axe describe-ui --udid <id> | python3 -I tool/store/banner_point.py "Raspberry tart"
"""

import json
import sys


def walk(node, found):
    if isinstance(node, list):
        for child in node:
            walk(child, found)
        return
    if not isinstance(node, dict):
        return
    label = ' '.join(str(node.get(key) or '') for key in ('AXLabel', 'label', 'AXValue', 'title'))
    frame = node.get('frame') or {}
    if frame and wanted in label:
        found.append(frame)
    walk(node.get('children') or [], found)


wanted = sys.argv[1]
try:
    tree = json.load(sys.stdin)
except ValueError:
    sys.exit(1)
found = []
walk(tree, found)
# баннер — вверху экрана; карточка заметки в приложении ниже и не годится
banners = [frame for frame in found if frame.get('y', 999) < 300 and frame.get('width', 0) > 100]
if not banners:
    sys.exit(1)
frame = min(banners, key=lambda frame: frame['width'] * frame['height'])
print(round(frame['x'] + frame['width'] / 2), round(frame['y'] + frame['height'] / 2))
