#!/usr/bin/env python3
"""Новая версия Stowa Notes в App Store: завести, заполнить и подать на проверку.

    python3 tool/store/asc_release.py prepare <версия> <заметки.json>
    python3 tool/store/asc_release.py submit <версия> <номер сборки>
    python3 tool/store/asc_release.py replace <версия> <номер сборки> <заметки.json>

`prepare` заводит версию (выпуск после одобрения сам), пишет «Что нового» из заметок —
тот же файл, что у Google Play (`docs/store/play-notes-<версия>.json`, ключи `ru-RU`,
`en-US`), — и переносит данные для проверяющего с прошлой версии.

`submit` ждёт, пока Apple обработает сборку из `ios-testflight.yml`, ставит её в версию
и подаёт версию на проверку. Состояние потом видно в `status`.

Apple иногда отвечает 500 на создание версии и не заводит её: тогда сценарий смотрит
список версий и пробует ещё раз.
"""
from __future__ import annotations

import json
import pathlib
import sys
import time

import asc

# языки заметок Google → языки App Store
LOCALES = {'ru-RU': 'ru', 'en-US': 'en-US'}

# что переносится с прошлой версии в данные для проверяющего
REVIEW_FIELDS = ['contactFirstName', 'contactLastName', 'contactPhone', 'contactEmail', 'demoAccountName', 'demoAccountPassword', 'demoAccountRequired', 'notes']


def versions() -> list[dict]:
    return asc.get(f'/v1/apps/{asc.APP_ID}/appStoreVersions', limit=20)['data']


def version_named(name: str) -> dict | None:
    return next((one for one in versions() if one['attributes']['versionString'] == name), None)


def status() -> None:
    for one in versions()[:5]:
        attributes = one['attributes']
        print(attributes['versionString'], attributes['appStoreState'], attributes.get('releaseType'))


def create_version(name: str) -> dict:
    found = version_named(name)
    if found:
        return found
    body = {'data': {
        'type': 'appStoreVersions',
        'attributes': {'platform': 'IOS', 'versionString': name, 'releaseType': 'AFTER_APPROVAL'},
        'relationships': {'app': {'data': {'type': 'apps', 'id': asc.APP_ID}}},
    }}
    for attempt in range(3):
        try:
            return asc.call('POST', '/v1/appStoreVersions', json=body)['data']
        except SystemExit as error:
            # 500 у Apple: версия могла и завестись
            found = version_named(name)
            if found:
                return found
            if attempt == 2:
                raise error
            time.sleep(10)
    raise SystemExit('версия не завелась')


def write_notes(version: dict, notes: dict[str, str]) -> None:
    localizations = asc.get(f"/v1/appStoreVersions/{version['id']}/appStoreVersionLocalizations")['data']
    by_locale = {one['attributes']['locale']: one for one in localizations}
    for play_locale, text in notes.items():
        locale = LOCALES.get(play_locale)
        if locale is None:
            continue
        if locale not in by_locale:
            print(f'нет языка {locale} у версии — «Что нового» не записано')
            continue
        asc.call('PATCH', f"/v1/appStoreVersionLocalizations/{by_locale[locale]['id']}", json={'data': {
            'type': 'appStoreVersionLocalizations', 'id': by_locale[locale]['id'], 'attributes': {'whatsNew': text},
        }})
        print(f'«Что нового» {locale}: {len(text)} знаков')


def copy_review_detail(version: dict) -> None:
    # прошлая вышедшая версия — та, что ниже новой в списке
    others = [one for one in versions() if one['id'] != version['id']]
    if not others:
        return
    previous = asc.get(f"/v1/appStoreVersions/{others[0]['id']}/appStoreReviewDetail").get('data')
    if not previous:
        print('у прошлой версии нет данных для проверяющего')
        return
    attributes = {name: previous['attributes'].get(name) for name in REVIEW_FIELDS}
    current = asc.get(f"/v1/appStoreVersions/{version['id']}/appStoreReviewDetail").get('data')
    if current:
        asc.call('PATCH', f"/v1/appStoreReviewDetails/{current['id']}", json={'data': {'type': 'appStoreReviewDetails', 'id': current['id'], 'attributes': attributes}})
    else:
        asc.call('POST', '/v1/appStoreReviewDetails', json={'data': {
            'type': 'appStoreReviewDetails',
            'attributes': attributes,
            'relationships': {'appStoreVersion': {'data': {'type': 'appStoreVersions', 'id': version['id']}}},
        }})
    print(f"данные для проверяющего — с версии {others[0]['attributes']['versionString']}")


def prepare(name: str, notes_path: str) -> None:
    notes = json.loads(pathlib.Path(notes_path).read_text(encoding='utf-8'))
    version = create_version(name)
    print(f"версия {name}: {version['attributes']['appStoreState']}")
    write_notes(version, notes)
    copy_review_detail(version)


def wait_build(name: str, number: str) -> dict:
    # сборка появляется в App Store Connect через несколько минут после заливки и ещё
    # обрабатывается; ждём до часа
    for _ in range(120):
        builds = asc.get('/v1/builds', **{
            'filter[app]': asc.APP_ID, 'filter[version]': number, 'filter[preReleaseVersion.version]': name,
        })['data']
        if builds:
            state = builds[0]['attributes']['processingState']
            if state == 'VALID':
                return builds[0]
            if state in ('FAILED', 'INVALID'):
                raise SystemExit(f'сборка {number}: {state}')
            print(f'сборка {number}: {state}, жду')
        else:
            print(f'сборки {number} ещё нет, жду')
        time.sleep(30)
    raise SystemExit(f'сборка {number} не обработалась за час')


def submit(name: str, number: str) -> None:
    version = version_named(name)
    if version is None:
        raise SystemExit(f'нет версии {name}: сперва prepare')
    build = wait_build(name, number)
    # шифрование только стандартное (HTTPS, AES из системы) — как у прошлых сборок
    if build['attributes'].get('usesNonExemptEncryption') is None:
        asc.call('PATCH', f"/v1/builds/{build['id']}", json={'data': {'type': 'builds', 'id': build['id'], 'attributes': {'usesNonExemptEncryption': False}}})
    asc.call('PATCH', f"/v1/appStoreVersions/{version['id']}/relationships/build", json={'data': {'type': 'builds', 'id': build['id']}})
    print(f'сборка {number} стоит в версии {name}')

    # заявка: незаконченная прежняя берётся снова, иначе новая
    open_ones = asc.get('/v1/reviewSubmissions', **{'filter[app]': asc.APP_ID, 'filter[state]': 'READY_FOR_REVIEW', 'filter[platform]': 'IOS'})['data']
    if open_ones:
        submission = open_ones[0]
    else:
        submission = asc.call('POST', '/v1/reviewSubmissions', json={'data': {
            'type': 'reviewSubmissions',
            'attributes': {'platform': 'IOS'},
            'relationships': {'app': {'data': {'type': 'apps', 'id': asc.APP_ID}}},
        }})['data']
    items = asc.get(f"/v1/reviewSubmissions/{submission['id']}/items")['data']
    if not items:
        asc.call('POST', '/v1/reviewSubmissionItems', json={'data': {
            'type': 'reviewSubmissionItems',
            'relationships': {
                'reviewSubmission': {'data': {'type': 'reviewSubmissions', 'id': submission['id']}},
                'appStoreVersion': {'data': {'type': 'appStoreVersions', 'id': version['id']}},
            },
        }})
    done = asc.call('PATCH', f"/v1/reviewSubmissions/{submission['id']}", json={'data': {
        'type': 'reviewSubmissions', 'id': submission['id'], 'attributes': {'submitted': True},
    }})['data']
    print(f"заявка {submission['id']}: {done['attributes']['state']}")


def replace(name: str, number: str, notes_path: str) -> None:
    """Версия ещё ждёт очереди, а сборка вышла новее: заявку отозвать и подать с новой."""
    # сперва сборка: без неё отзывать нечего, место в очереди пропало бы зря
    wait_build(name, number)
    state = version_named(name)['attributes']['appStoreState']
    if state == 'WAITING_FOR_REVIEW':
        waiting = asc.get('/v1/reviewSubmissions', **{'filter[app]': asc.APP_ID, 'filter[state]': 'WAITING_FOR_REVIEW', 'filter[platform]': 'IOS'})['data']
        for one in waiting:
            asc.call('PATCH', f"/v1/reviewSubmissions/{one['id']}", json={'data': {'type': 'reviewSubmissions', 'id': one['id'], 'attributes': {'canceled': True}}})
            print(f"заявка {one['id']} отозвана")
        for _ in range(40):
            state = version_named(name)['attributes']['appStoreState']
            if state in ('DEVELOPER_REJECTED', 'PREPARE_FOR_SUBMISSION'):
                break
            time.sleep(15)
    if state not in ('DEVELOPER_REJECTED', 'PREPARE_FOR_SUBMISSION'):
        raise SystemExit(f'версия {name}: {state} — сборку в ней уже не сменить')
    write_notes(version_named(name), json.loads(pathlib.Path(notes_path).read_text(encoding='utf-8')))
    submit(name, number)


def main() -> None:
    if len(sys.argv) >= 2 and sys.argv[1] == 'status':
        return status()
    if len(sys.argv) == 4 and sys.argv[1] == 'prepare':
        return prepare(sys.argv[2], sys.argv[3])
    if len(sys.argv) == 4 and sys.argv[1] == 'submit':
        return submit(sys.argv[2], sys.argv[3])
    if len(sys.argv) == 5 and sys.argv[1] == 'replace':
        return replace(sys.argv[2], sys.argv[3], sys.argv[4])
    raise SystemExit(__doc__)


if __name__ == '__main__':
    main()
