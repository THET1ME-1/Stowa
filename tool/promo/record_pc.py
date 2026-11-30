# Видео прохода по Stowa на компьютере: широкий экран сайта, стрелка мыши, кадры через screencast
import sys, base64, json, pathlib, shutil
from playwright.sync_api import sync_playwright

profile = sys.argv[1]
frames = pathlib.Path(sys.argv[2]).resolve()
shutil.rmtree(frames, ignore_errors=True)
frames.mkdir(parents=True)

# стрелка мыши поверх страницы: системный курсор в screencast не попадает
cursor_js = """
const style = document.createElement('style');
style.textContent = `#arrow{position:fixed;left:0;top:0;width:22px;height:30px;pointer-events:none;z-index:2147483647;opacity:0;
  transition:opacity .3s;filter:drop-shadow(0 1px 2px rgba(0,0,0,.45))}
#ring{position:fixed;left:0;top:0;width:34px;height:34px;margin:-17px 0 0 -17px;border-radius:50%;border:2px solid rgba(255,255,255,.85);
  pointer-events:none;z-index:2147483646;opacity:0;transform:scale(.4);transition:transform .35s ease-out,opacity .35s ease-out}
#ring.on{opacity:1;transform:scale(1);transition:none}`;
document.head.appendChild(style);
const arrow = document.createElement('div'); arrow.id = 'arrow';
arrow.innerHTML = '<svg width="22" height="30" viewBox="0 0 22 30"><path d="M2 2 L2 24 L7.5 18.8 L11.4 27.6 L15 26 L11.2 17.4 L18.6 17.2 Z" fill="#111" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/></svg>';
const ring = document.createElement('div'); ring.id = 'ring';
document.body.append(ring, arrow);
addEventListener('pointermove', e => { arrow.style.left = (e.clientX - 2) + 'px'; arrow.style.top = (e.clientY - 2) + 'px'; arrow.style.opacity = 1; ring.style.left = e.clientX + 'px'; ring.style.top = e.clientY + 'px'; }, true);
addEventListener('pointerdown', () => { ring.classList.add('on'); }, true);
addEventListener('pointerup', () => { requestAnimationFrame(() => ring.classList.remove('on')); }, true);
"""

GPU = ['--use-angle=vulkan', '--enable-features=Vulkan', '--ignore-gpu-blocklist']

with sync_playwright() as playwright:
    context = playwright.chromium.launch_persistent_context(profile, service_workers='block', args=GPU, viewport={'width': 1440, 'height': 780},
                                                           device_scale_factor=1.25, locale='en-US', timezone_id='Europe/Chisinau')
    page = context.pages[0] if context.pages else context.new_page()
    errors = []
    page.on('pageerror', lambda error: errors.append(str(error)))
    page.goto('http://127.0.0.1:8793/')
    page.wait_for_timeout(9000)

    # прогрев вне кадра: первый заход на заметку и папку в браузере грузит их код, и
    # середина окна полсекунды пустая. Потом вкладки прогрева закрываются, остаётся «Home»
    def click(x, y, pause):
        page.mouse.click(x, y)
        page.wait_for_timeout(pause)
    click(460, 480, 1800)
    click(370, 69, 1000)
    click(1070, 224, 1800)
    click(955, 128, 1500)
    click(862, 128, 1000)
    click(725, 68, 800)
    click(537, 69, 1000)
    page.mouse.move(900, 420)
    page.wait_for_timeout(1200)
    page.evaluate(cursor_js)
    page.wait_for_timeout(400)

    stamps = []
    cdp = context.new_cdp_session(page)
    def on_frame(event):
        number = len(stamps)
        (frames / f'{number:05d}.jpg').write_bytes(base64.b64decode(event['data']))
        stamps.append(event['metadata']['timestamp'])
        cdp.send('Page.screencastFrameAck', {'sessionId': event['sessionId']})
    cdp.on('Page.screencastFrame', on_frame)
    cdp.send('Page.startScreencast', {'format': 'jpeg', 'quality': 94, 'maxWidth': 1800, 'maxHeight': 975, 'everyNthFrame': 1})

    def move_to(x, y, steps=28):
        page.mouse.move(x, y, steps=steps)

    def tap(x, y, pause=800):
        move_to(x, y)
        page.wait_for_timeout(140)
        page.mouse.down()
        page.wait_for_timeout(90)
        page.mouse.up()
        page.wait_for_timeout(pause)

    def write(text, pause=900):
        page.keyboard.type(text, delay=45)
        page.wait_for_timeout(pause)

    def drag(x, y, dx, dy, steps=50):
        move_to(x, y)
        page.wait_for_timeout(150)
        page.mouse.down()
        page.wait_for_timeout(200)
        page.mouse.move(x + dx, y + dy, steps=steps)
        page.wait_for_timeout(150)
        page.mouse.up()

    page.mouse.move(900, 420)
    page.wait_for_timeout(1500)

    # заметка сама ложится в «Recipes»
    tap(600, 734, 400)
    write('Carbonara: guanciale, pecorino, 3 yolks, black pepper', 1400)
    tap(1030, 732, 1900)

    # напоминание словами и папка «Personal»
    tap(600, 734, 300)
    write('Call mom tomorrow at 7 pm', 1500)
    tap(1030, 732, 2000)

    # поиск понимает «фото» и «прошлым летом», найденное открывается вкладкой
    tap(600, 734, 300)
    write('photos last summer', 1700)
    tap(600, 516, 1200)
    # запрос остаётся в строке: стереть
    tap(500, 686, 150)
    page.keyboard.press('Control+a')
    page.keyboard.press('Backspace')
    page.keyboard.press('Escape')
    page.wait_for_timeout(300)
    move_to(760, 420, 25)
    for _ in range(6):
        page.mouse.wheel(0, 90)
        page.wait_for_timeout(60)
    page.wait_for_timeout(1700)

    # папка на доске и на холсте
    tap(370, 69, 900)
    tap(1070, 224, 1900)
    tap(955, 128, 1300)
    drag(672, 495, 175, -263)
    page.wait_for_timeout(500)
    drag(672, 407, 260, -10)
    page.wait_for_timeout(1300)
    tap(370, 69, 900)
    move_to(860, 420, 30)
    page.wait_for_timeout(1500)

    cdp.send('Page.stopScreencast')
    print('кадров', len(stamps), 'ошибки', errors)
    context.close()

(frames / 'stamps.json').write_text(json.dumps(stamps))
print('длина', round(stamps[-1] - stamps[0], 1), 'с')
