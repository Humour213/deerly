#!/usr/bin/env bash
# 鹿了吗 · 安卓原生版（Kotlin + Jetpack Compose）一键构建
# 用法：bash deerly/build-native.sh [gradle 任务，默认 assembleDebug]
#   bash deerly/build-native.sh                # 调试 APK（com.deerly.app.native，可与旧版共存）
#   bash deerly/build-native.sh testDebugUnitTest
#   bash deerly/build-native.sh assembleRelease
# 依赖：JDK 17+、Android SDK（platforms;android-34 与 build-tools;34.0.0，可用 ANDROID_SDK 指定）
# 说明：优先使用 .build/gradle 下的本地 Gradle 8.10.2，没有时回退到工程自带的 ./gradlew。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -m "$ROOT")"; fi

NATIVE="$ROOT/deerly/android-native"
export ANDROID_HOME="${ANDROID_SDK:-$ROOT/.build/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"

GRADLE="${GRADLE_BIN:-}"
if [ -z "$GRADLE" ] && [ -x "$ROOT/.build/gradle/gradle-8.10.2/bin/gradle" ]; then
  GRADLE="$ROOT/.build/gradle/gradle-8.10.2/bin/gradle"
fi
if [ -z "$GRADLE" ]; then
  GRADLE="$NATIVE/gradlew"
fi

TASK="${1:-assembleDebug}"
INIT_ARGS=""
if [ -f "$ROOT/.build/gradle-mirror.gradle" ]; then
  INIT_ARGS="--init-script $ROOT/.build/gradle-mirror.gradle"
fi

cd "$NATIVE"
# shellcheck disable=SC2086
"$GRADLE" $INIT_ARGS "$TASK" --no-daemon

if [ "$TASK" = "assembleDebug" ]; then
  echo "APK built: $NATIVE/app/build/outputs/apk/debug/app-debug.apk"
fi
