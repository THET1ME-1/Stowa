# Видео прохода по Stowa: веб-версия в размере телефона, кружок касания, кадры через screencast
import sys, base64, json, pathlib, shutil, subprocess
from playwright.sync_api import sync_playwright

profile = sys.argv[1]
frames = pathlib.Path(sys.argv[2]).resolve()
raw_video = pathlib.Path(sys.argv[3]).resolve()
shutil.rmtree(frames, ignore_errors=True)
frames.mkdir(parents=True)

touch_js = """
const style = document.createElement('style');
style.textContent = `#touch{position:fixed;left:0;top:0;width:38px;height:38px;margin:-19px 0 0 -19px;border-radius:50%;
  background:rgba(246,246,244,.22);border:2.5px solid rgba(255,255,255,.9);pointer-events:none;z-index:2147483647;
  transition:transform .12s,opacity .3s;opacity:0}
#touch.down{transform:scale(.75);background:rgba(246,246,244,.4)}`;
document.head.appendChild(style);
const touch = document.createElement('div'); touch.id = 'touch'; document.body.appendChild(touch);
addEventListener('pointermove', e => { touch.style.left = e.clientX + 'px'; touch.style.top = e.clientY + 'px'; touch.style.opacity = 1; }, true);
addEventListener('pointerdown', () => touch.classList.add('down'), true);
addEventListener('pointerup', () => touch.classList.remove('down'), true);
"""

GPU = ['--use-angle=vulkan', '--enable-features=Vulkan', '--ignore-gpu-blocklist']

with sync_playwright() as playwright:
    context = playwright.chromium.launch_persistent_context(profile, service_workers='block', args=GPU, viewport={'width': 390, 'height': 844},
                                                           device_scale_factor=2, locale='en-US', timezone_id='Europe/Chisinau')
    page = context.pages[0] if context.pages else context.new_page()
    errors = []
    page.on('pageerror', lambda error: errors.append(str(error)))
    page.goto('http://127.0.0.1:8793/')
    page.wait_for_timeout(9000)

    # прогрев вне кадра: первый заход на экран заметки, папки и холста в браузере грузится с пустым кадром
    def click(x, y, pause):
        page.mouse.click(x, y)
        page.wait_for_timeout(pause)
    click(200, 400, 1800)
    click(38, 38, 1200)
    click(330, 103, 1000)
    click(60, 195, 1800)
    click(198, 141, 1800)
    click(78, 141, 1000)
    click(38, 38, 1200)
    click(289, 195, 1200)
    page.mouse.move(300, 560)
    page.wait_for_timeout(1000)
    page.evaluate(touch_js)
    page.wait_for_timeout(500)

    # кадры приходят только когда картинка меняется, время берём из метки кадра
    stamps = []
    cdp = context.new_cdp_session(page)
    def on_frame(event):
        number = len(stamps)
        (frames / f'{number:05d}.jpg').write_bytes(base64.b64decode(event['data']))
        stamps.append(event['metadata']['timestamp'])
        cdp.send('Page.screencastFrameAck', {'sessionId': event['sessionId']})
    cdp.on('Page.screencastFrame', on_frame)
    cdp.send('Page.startScreencast', {'format': 'jpeg', 'quality': 94, 'maxWidth': 780, 'maxHeight': 1688, 'everyNthFrame': 1})

    position = [300, 560]

    def move_to(x, y, steps=20):
        page.mouse.move(x, y, steps=steps)
        position[:] = [x, y]

    def tap(x, y, pause=800):
        move_to(x, y)
        page.wait_for_timeout(160)
        page.mouse.down()
        page.wait_for_timeout(100)
        page.mouse.up()
        page.wait_for_timeout(pause)

    def write(text, pause=900):
        page.keyboard.type(text, delay=48)
        page.wait_for_timeout(pause)

    def drag(x, y, dx, dy, steps=45):
        move_to(x, y)
        page.wait_for_timeout(150)
        page.mouse.down()
        page.wait_for_timeout(250)
        page.mouse.move(x + dx, y + dy, steps=steps)
        page.wait_for_timeout(150)
        page.mouse.up()
        position[:] = [x + dx, y + dy]

    page.mouse.move(*position)
    page.wait_for_timeout(1500)

    # заметка сама ложится в «Recipes»
    tap(150, 763, 500)
    write('Carbonara: guanciale, pecorino, 3 yolks, black pepper', 1400)
    tap(330, 807, 1900)

    # напоминание словами и папка «Personal»
    tap(150, 763, 400)
    write('Call mom tomorrow at 7 pm', 1500)
    tap(330, 807, 2000)

    # поиск понимает «фото» и «прошлым летом»
    tap(150, 763, 400)
    write('photos last summer', 1700)
    tap(180, 606, 2300)
    tap(38, 38, 900)
    # строку очистить: запрос остаётся в ней после возврата
    tap(200, 763, 200)
    page.keyboard.press('Control+a')
    page.keyboard.press('Backspace')
    page.wait_for_timeout(300)
    tap(90, 30, 600)

    # папки, доска и холст
    tap(330, 103, 900)
    tap(322, 145, 1700)
    tap(198, 141, 1500)
    drag(147, 630, 104, 0)
    page.wait_for_timeout(1200)
    tap(38, 38, 1200)
    move_to(330, 520, 30)
    page.wait_for_timeout(1500)

    cdp.send('Page.stopScreencast')
    print('кадров', len(stamps), 'ошибки', errors)
    context.close()

(frames / 'stamps.json').write_text(json.dumps(stamps))

# склейка с настоящими паузами между кадрами
lines = []
for number in range(len(stamps)):
    duration = (stamps[number + 1] - stamps[number]) if number + 1 < len(stamps) else 1.0
    lines.append(f"file '{frames / f'{number:05d}.jpg'}'\nduration {duration:.4f}")
lines.append(f"file '{frames / f'{len(stamps) - 1:05d}.jpg'}'")
(frames / 'list.txt').write_text('\n'.join(lines))
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-threads', '4', '-f', 'concat', '-safe', '0', '-i', str(frames / 'list.txt'),
                '-vf', 'fps=30,scale=780:1688,format=yuv420p', '-c:v', 'libx264', '-crf', '14', '-preset', 'medium', str(raw_video)], check=True)
print('длина', round(stamps[-1] - stamps[0], 1), 'с')
