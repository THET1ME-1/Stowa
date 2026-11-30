# шаги по экрану: click x y | type текст | wait мс | shot имя | key Name | wheel dy
import sys, asyncio
from playwright.async_api import async_playwright
profile, out = sys.argv[1], sys.argv[2]
steps = sys.argv[3:]
GPU = ['--use-angle=vulkan', '--enable-features=Vulkan', '--ignore-gpu-blocklist']
async def main():
    async with async_playwright() as p:
        ctx = await p.chromium.launch_persistent_context(profile, service_workers='block', args=GPU, viewport={'width': 390, 'height': 844}, device_scale_factor=2, locale='en-US', timezone_id='Europe/Chisinau')
        page = ctx.pages[0] if ctx.pages else await ctx.new_page()
        page.on('pageerror', lambda e: print('ошибка', e))
        await page.goto('http://127.0.0.1:8793/')
        await page.wait_for_timeout(9000)
        for s in steps:
            cmd, _, arg = s.partition(' ')
            if cmd == 'click':
                x, y = map(float, arg.split()); await page.mouse.click(x, y); await page.wait_for_timeout(700)
            elif cmd == 'type':
                await page.keyboard.type(arg, delay=40); await page.wait_for_timeout(900)
            elif cmd == 'key':
                await page.keyboard.press(arg); await page.wait_for_timeout(700)
            elif cmd == 'wait':
                await page.wait_for_timeout(int(arg))
            elif cmd == 'wheel':
                await page.mouse.move(195, 400); await page.mouse.wheel(0, float(arg)); await page.wait_for_timeout(800)
            elif cmd == 'shot':
                await page.screenshot(path=f'{out}/{arg}.png')
        await page.wait_for_timeout(1500)
        await ctx.close()
asyncio.run(main())
