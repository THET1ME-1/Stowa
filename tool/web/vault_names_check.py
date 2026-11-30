"""Сверка в браузере берёт заметки с двоеточием в имени, в папке и в корне хранилища.

Запуск: python3 tool/web/vault_names_check.py <адрес сборки>   (сборку раздаёт tool/web/serve.py)

30.11.2026 одна такая заметка роняла сверку целиком: в браузере package:path считал
«Meeting: review.md» адресом, и в базу не ложилась ни одна заметка. Сценарий заливает три
заметки в чистый профиль, открывает сборку, выгружает базу из хранилища браузера и
сравнивает карту файлов. Выход 0 — легли все, 1 — нет.
"""
import asyncio
import base64
import pathlib
import shutil
import sqlite3
import subprocess
import sys
import tempfile

from playwright.async_api import async_playwright

url = sys.argv[1].rstrip('/')
here = pathlib.Path(__file__).parent
work = pathlib.Path(tempfile.mkdtemp(prefix='stowa-names-'))
vault, profile = work / 'vault', work / 'profile'
expected = ['Top: level.md', 'Work/Meeting: review.md', 'Work/Plain note.md']
for relative in expected:
    (vault / relative).parent.mkdir(parents=True, exist_ok=True)
    (vault / relative).write_text(f'{relative}\n')
subprocess.run(['python3', str(here / 'load_vault.py'), str(profile), url, str(vault)], check=True, capture_output=True)

DUMP = """async () => {
  let dir = await navigator.storage.getDirectory();
  dir = await (await dir.getDirectoryHandle('drift_db')).getDirectoryHandle('stowa');
  const bytes = new Uint8Array(await (await (await dir.getFileHandle('database')).getFile()).arrayBuffer());
  let text = '';
  for (let i = 0; i < bytes.length; i += 8192) text += String.fromCharCode.apply(null, bytes.subarray(i, i + 8192));
  return btoa(text);
}"""


async def main():
    async with async_playwright() as p:
        context = await p.chromium.launch_persistent_context(str(profile), service_workers='block', locale='en-US')
        page = context.pages[0]
        await page.goto(url + '/')
        # первая сверка трёх файлов укладывается в секунды, остальное — запас на загрузку сборки
        await page.wait_for_timeout(14000)
        await page.goto(url + '/version.json')
        (work / 'database').write_bytes(base64.b64decode(await page.evaluate(DUMP)))
        await context.close()


asyncio.run(main())
found = [row[0] for row in sqlite3.connect(work / 'database').execute('SELECT path FROM vault_files ORDER BY path')]
shutil.rmtree(work, ignore_errors=True)
print('в базе:', found)
sys.exit(0 if found == expected else 1)
