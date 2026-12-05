#!/usr/bin/env python3
"""Залить AAB в дорожку Google Play и выпустить на ней одной правкой.

    python3 tool/store/play_release.py <Stowa-версия-play.aab> <дорожка> <заметки.json>

Дорожка — `alpha` (закрытый тест) или другая. Заметки — `{"ru-RU": "…", "en-US": "…"}`, до
500 знаков на язык. Номер сборки у Google одноразовый: залитый однажды, даже в брошенную
правку, второй раз не примется — поднять `version` в pubspec и собрать заново.
Страны и тестировщики дорожки правкой выпуска не трогаются.
"""
from __future__ import annotations

import json
import pathlib
import re
import sys
import urllib.error
import urllib.request

from play_api import ПАКЕТ, call, токен

ЗАГРУЗКА = 'https://androidpublisher.googleapis.com/upload/androidpublisher/v3'


def залить(правка: str, файл: pathlib.Path) -> int:
    запрос = urllib.request.Request(
        f'{ЗАГРУЗКА}/applications/{ПАКЕТ}/edits/{правка}/bundles?uploadType=media',
        data=файл.read_bytes(), method='POST')
    запрос.add_header('Authorization', 'Bearer ' + токен())
    запрос.add_header('Content-Type', 'application/octet-stream')
    try:
        with urllib.request.urlopen(запрос, timeout=600) as ответ:
            return json.loads(ответ.read())['versionCode']
    except urllib.error.HTTPError as ошибка:
        raise SystemExit(f'заливка → {ошибка.code}\n{ошибка.read().decode(errors="replace")[:600]}')


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    файл, дорожка, заметки = pathlib.Path(sys.argv[1]), sys.argv[2], json.loads(pathlib.Path(sys.argv[3]).read_text())
    for язык, текст in заметки.items():
        if len(текст) > 500:
            raise SystemExit(f'заметки {язык}: {len(текст)} знаков, Google принимает до 500')
    база = f'/applications/{ПАКЕТ}/edits'
    правка = call('POST', база, {})['id']
    номер = залить(правка, файл)
    print(f'залит номер {номер}')
    # «Stowa-0.1.4-18-play.aab» → «0.1.4»: номер сборки допишется в скобках, как в консоли
    имя = re.sub(r'-\d+$', '', файл.stem.removeprefix('Stowa-').removesuffix('-play'))
    call('PUT', f'{база}/{правка}/tracks/{дорожка}', {
        'track': дорожка,
        'releases': [{
            'name': f'{имя} ({номер})',
            'versionCodes': [str(номер)],
            'status': 'completed',
            'releaseNotes': [{'language': язык, 'text': текст} for язык, текст in заметки.items()],
        }],
    })
    # правка уходит на проверку Google сама: флаг changesNotSentForReview Google здесь отвергает
    call('POST', f'{база}/{правка}:commit')
    # что теперь на дорожке — из новой правки, её же и бросаем
    проверка = call('POST', база, {})['id']
    for выпуск in call('GET', f'{база}/{проверка}/tracks/{дорожка}').get('releases', []):
        print(дорожка, выпуск.get('status'), выпуск.get('versionCodes'), выпуск.get('name'))
    call('DELETE', f'{база}/{проверка}')


if __name__ == '__main__':
    main()
