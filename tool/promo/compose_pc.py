# Склейка прохода по сайту в ролик 1920×1080: окно браузера с адресом stowa.work на светлом фоне
import sys, json, pathlib, subprocess
from PIL import Image, ImageDraw, ImageFont, ImageStat

frames = pathlib.Path(sys.argv[1]).resolve()
stamps = json.loads((frames / 'stamps.json').read_text())
video_file = pathlib.Path(sys.argv[2]).resolve()
work = pathlib.Path(sys.argv[3]).resolve()
work.mkdir(parents=True, exist_ok=True)

# пустой кадр — веб-сборка грузит экран: ровный тёмный фон
def blank(path):
    image = Image.open(path).convert('L').resize((180, 98))
    return ImageStat.Stat(image).stddev[0] < 9

keep, dropped = [], 0.0
for number in range(len(stamps)):
    duration = (stamps[number + 1] - stamps[number]) if number + 1 < len(stamps) else 1.0
    if blank(frames / f'{number:05d}.jpg'):
        dropped += duration
        continue
    keep.append((number, duration))
print('вырезано пустых', round(dropped, 2), 'с')
lines = [f"file '{frames / f'{number:05d}.jpg'}'\nduration {duration:.4f}" for number, duration in keep]
lines.append(f"file '{frames / f'{keep[-1][0]:05d}.jpg'}'")
(work / 'list.txt').write_text('\n'.join(lines))

# окно: страница 1800×975 → 1728×936, сверху полоса браузера 44
width, height, bar, radius = 1728, 936, 44, 16
left, top = (1920 - width) // 2, (1080 - height - bar) // 2
page_top = top + bar
back, bar_color, pill_color = (230, 230, 226, 255), (36, 37, 40, 255), (24, 25, 27, 255)

frame = Image.new('RGBA', (1920, 1080), back)
hole = Image.new('L', (1920, 1080), 0)
ImageDraw.Draw(hole).rounded_rectangle((left, top, left + width - 1, page_top + height - 1), radius=radius, fill=255)
frame.paste((0, 0, 0, 0), mask=hole)
draw = ImageDraw.Draw(frame)
draw.rounded_rectangle((left, top, left + width - 1, page_top + radius), radius=radius, fill=bar_color, corners=(True, True, False, False))
frame.paste((0, 0, 0, 0), (left, page_top, left + width, page_top + radius + 1))
# три кнопки окна
for index, color in enumerate([(255, 95, 87), (254, 188, 46), (40, 200, 64)]):
    x, y = left + 24 + index * 20, top + bar // 2
    draw.ellipse((x - 6, y - 6, x + 6, y + 6), fill=color)
# строка адреса с замком
pill = (left + width // 2 - 260, top + 9, left + width // 2 + 260, top + bar - 9)
draw.rounded_rectangle(pill, radius=13, fill=pill_color)
font = ImageFont.truetype('/home/alelx/.local/share/fonts/togetherly/Onest.ttf', 15)
font.set_variation_by_name('Medium')
text = 'stowa.work'
text_width = draw.textlength(text, font=font)
text_x = (pill[0] + pill[2]) / 2 - text_width / 2 + 9
middle = (pill[1] + pill[3]) / 2
draw.text((text_x, middle), text, font=font, fill=(214, 214, 210, 255), anchor='lm')
lock_x = text_x - 18
draw.rounded_rectangle((lock_x - 5, middle - 2, lock_x + 5, middle + 6), radius=2, fill=(160, 160, 156, 255))
draw.arc((lock_x - 3.5, middle - 8, lock_x + 3.5, middle + 1), start=180, end=360, fill=(160, 160, 156, 255), width=2)
frame.save(work / 'window.png')

graph = (f'[0:v]fps=30,scale={width}:{height}:flags=lanczos,pad=1920:1080:{left}:{page_top}:color=0xE6E6E2[page];'
         f'[page][1:v]overlay=0:0:eof_action=repeat,format=yuv420p')
subprocess.run(['nice', '-n', '15', 'ffmpeg', '-loglevel', 'error', '-y', '-threads', '3', '-f', 'concat', '-safe', '0', '-i', str(work / 'list.txt'),
                '-i', str(work / 'window.png'), '-filter_complex', graph, '-filter_complex_threads', '2',
                '-c:v', 'libx264', '-crf', '18', '-preset', 'medium', '-movflags', '+faststart', str(video_file)], check=True)
print('готово', video_file)
