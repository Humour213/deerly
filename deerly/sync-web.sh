#!/usr/bin/env bash
# 把 deerly/web 的网页前端同步到 Android 壳（deerly/android/assets，不入库，打包时复制）。
# 鸿蒙版是原生 ArkUI 工程，不再使用网页前端，改页面时要同步手改 harmony 下的 ets。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB="$SCRIPT_DIR/web"
DIR="$SCRIPT_DIR/android/assets"

mkdir -p "$DIR"
cp "$WEB/index.html" "$WEB/style.css" "$WEB/app.js" "$DIR/"
echo "web synced -> android/assets (index.html, style.css, app.js)"
