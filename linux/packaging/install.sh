#!/usr/bin/env bash
# Поставить Stowa из этого архива для себя, без sudo: программа — в ~/.local/opt/stowa,
# ярлык в меню приложений и значки — в ~/.local/share, команда stowa — в ~/.local/bin.
#   ./install.sh           поставить или обновить
#   ./install.sh --remove  убрать программу и ярлык; заметки и настройки остаются
#
# Не в ~/.local/share/stowa: папку с именем программы там Flutter считает папкой данных
# приложения, и база с настройками легли бы внутрь программы — обновление стёрло бы их.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
target="$HOME/.local/opt/stowa"
bin="$HOME/.local/bin"

# страховка: в папке программы не бывает базы и настроек; есть — это чужие данные, не трогаем
if [ -e "$target/shared_preferences.json" ] || ls "$target"/*.sqlite >/dev/null 2>&1; then
  echo "В $target лежат данные Stowa, установка их не тронет. Перенеси их и запусти снова." >&2
  exit 1
fi

if [ "${1:-}" = "--remove" ]; then
  rm -rf "$target" "$data/applications/app.stowa.desktop" "$bin/stowa"
  find "$data/icons/hicolor" -name 'app.stowa.*' -delete 2>/dev/null || true
  gtk-update-icon-cache -q "$data/icons/hicolor" 2>/dev/null || true
  update-desktop-database -q "$data/applications" 2>/dev/null || true
  echo "Stowa убрана. Заметки остались на месте."
  exit 0
fi

# открытую установленную Stowa перед обновлением закрываем: файлы программы меняются под ней.
# Другие копии (распакованный архив, сборка разработчика) установке не мешают
for pid in $(pgrep -x stowa 2>/dev/null || true); do
  if [ "$(readlink "/proc/$pid/exe" 2>/dev/null)" = "$target/stowa" ]; then
    echo "Закрой Stowa и запусти установку снова." >&2
    exit 1
  fi
done

# новая версия ложится рядом и встаёт на место одной сменой имён
rm -rf "$target.next"
mkdir -p "$target.next"
cp -a "$here/stowa" "$here/lib" "$here/data" "$target.next/"
rm -rf "$target.prev"
[ ! -d "$target" ] || mv "$target" "$target.prev"
mv "$target.next" "$target"
rm -rf "$target.prev"

mkdir -p "$bin" "$data/applications" "$data/icons/hicolor"
ln -sf "$target/stowa" "$bin/stowa"
cp -a "$here/icons/hicolor/." "$data/icons/hicolor/"
sed "s|^Exec=.*|Exec=\"$target/stowa\"|" "$here/app.stowa.desktop" > "$data/applications/app.stowa.desktop"
gtk-update-icon-cache -q "$data/icons/hicolor" 2>/dev/null || true
update-desktop-database -q "$data/applications" 2>/dev/null || true

echo "Stowa поставлена: она в меню приложений, из терминала — stowa."
# голосовые и кадры роликов пишут и читают программы системы
missing=()
for tool in ffmpeg ffprobe parecord pacat; do command -v "$tool" >/dev/null 2>&1 || missing+=("$tool"); done
if [ ${#missing[@]} -gt 0 ]; then
  echo "Для голосовых и роликов нужны: ${missing[*]} (Ubuntu: sudo apt install ffmpeg pulseaudio-utils)."
fi
