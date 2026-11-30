# Склейка кадров прохода в ролик 1920×1080: телефон по центру на светлом фоне, пустые кадры загрузки вырезаны
import sys, json, pathlib, subprocess
from PIL import Image, ImageStat

frames = pathlib.Path(sys.argv[1]).resolve()
stamps = json.loads((frames / 'stamps.json').read_text())
video_file = pathlib.Path(sys.argv[2]).resolve()
work = pathlib.Path(sys.argv[3]).resolve()
work.mkdir(parents=True, exist_ok=True)

# пустой кадр — веб-сборка грузит экран: ровный тёмный фон, только кружок касания
def blank(path):
    image = Image.open(path).convert('L').resize((195, 422))
    return ImageStat.Stat(image).stddev[0] < 9

keep = []
dropped = 0.0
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

# экран 780×1688 → 468×1013 по высоте кадра; углы скругляет неподвижная накладка цвета фона поверх
width, height = 468, 1013
back = '#E6E6E2'
left, top = (1920 - width) // 2, (1080 - height) // 2
corners = work / 'corners.png'
subprocess.run(['magick', '-size', '1920x1080', f'xc:{back}', '(', '-size', '1920x1080', 'xc:white', '-fill', 'black', '-draw',
                f'roundrectangle {left},{top},{left + width - 1},{top + height - 1},40,40', ')', '-alpha', 'off', '-compose', 'CopyOpacity', '-composite', corners], check=True)
graph = (f'[0:v]fps=30,scale={width}:{height}:flags=lanczos,pad=1920:1080:{left}:{top}:color=0xE6E6E2[screen];'
         f'[screen][1:v]overlay=0:0:eof_action=repeat,format=yuv420p')
subprocess.run(['nice', '-n', '15', 'ffmpeg', '-loglevel', 'error', '-y', '-threads', '3', '-f', 'concat', '-safe', '0', '-i', str(work / 'list.txt'),
                '-i', str(corners), '-filter_complex', graph, '-filter_complex_threads', '2',
                '-c:v', 'libx264', '-crf', '18', '-preset', 'medium', '-movflags', '+faststart', str(video_file)], check=True)
print('готово', video_file)
