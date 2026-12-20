#!/usr/bin/env bash
# 把 deerly/web 下的网页前端同步到两个壳（单一来源：deerly/web）
#   - Android: deerly/android/assets/                            （不入库，打包时复制）
#   - 鸿蒙:   deerly/harmony/entry/src/main/resources/rawfile/  （入库，方便直接用 DevEco Studio 打开运行）
# 改完 deerly/web 后跑一次本脚本（或直接跑 build-apk.sh / build-hap.sh），两端就都是最新页面。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB="$SCRIPT_DIR/web"

for dir in "$SCRIPT_DIR/android/assets" "$SCRIPT_DIR/harmony/entry/src/main/resources/rawfile"; do
  mkdir -p "$dir"
  cp "$WEB/index.html" "$WEB/style.css" "$WEB/app.js" "$dir/"
done
echo "web synced -> android/assets, harmony/rawfile (index.html, style.css, app.js)"
