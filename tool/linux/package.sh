#!/usr/bin/env bash
# Собрать Stowa для Linux и сложить архив выпуска Stowa-<версия>-linux-x64.tar.gz в dist/:
# папка Stowa с программой, значками, ярлыком и install.sh.
#
# Запуск из корня репозитория: tool/linux/package.sh
# Сборка привязана к glibc системы, на которой собрана: выпуск собирает build.yml на
# старой Ubuntu, чтобы архив шёл и на ней, и на всех новее.
set -euo pipefail
cd "$(dirname "$0")/../.."

flutter build linux --release --no-tree-shake-icons
bundle=build/linux/x64/release/bundle
version=$(sed -n 's/^version: \([^+]*\).*/\1/p' pubspec.yaml)

# имя приложения в уведомлениях и «О программе» берётся из version.json — там имя пакета
# «stowa»; людям показываем «Stowa»
sed -i 's/"app_name":"stowa"/"app_name":"Stowa"/' "$bundle/data/flutter_assets/version.json"

out=dist/linux
rm -rf "$out"
mkdir -p "$out/Stowa"
cp -a "$bundle/." "$out/Stowa/"
cp -a linux/packaging/icons "$out/Stowa/icons"
cp linux/packaging/app.stowa.desktop linux/packaging/install.sh "$out/Stowa/"
chmod +x "$out/Stowa/install.sh" "$out/Stowa/stowa"

archive="dist/Stowa-$version-linux-x64.tar.gz"
tar -C "$out" -czf "$archive" Stowa
echo "$archive"
