#!/usr/bin/env bash
# 鹿了吗 v1.0 — 一键打包 APK（aapt2 + javac + d8 + zipalign + apksigner，无需 Gradle）
# 用法：bash deerly/build-apk.sh
# 依赖：Android SDK build-tools 34.0.0 + platforms/android-34、JDK 17+、Python 3
# 可用环境变量覆盖：ANDROID_SDK（默认 <repo>/.build/android-sdk）、JAVA_HOME、BUILD_TOOLS
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# Git Bash 下转成 C:/... 形式，方便 Windows 版 aapt2 / javac 识别
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -m "$ROOT")"; fi

PRJ="$ROOT/deerly"
SDK="${ANDROID_SDK:-$ROOT/.build/android-sdk}"
BT="$SDK/build-tools/${BUILD_TOOLS:-34.0.0}"
AJ="$SDK/platforms/android-34/android.jar"
WORK="$ROOT/.build/apk"
VERSION_CODE="${VERSION_CODE:-41}"
VERSION_NAME="${VERSION_NAME:-1.0.40}"

# Windows(.exe/.bat) 与 macOS/Linux 共用脚本
AAPT2="$BT/aapt2";        [ -f "$BT/aapt2.exe" ] && AAPT2="$BT/aapt2.exe"
ZIPALIGN="$BT/zipalign";  [ -f "$BT/zipalign.exe" ] && ZIPALIGN="$BT/zipalign.exe"
D8="$BT/d8";              [ -f "$BT/d8.bat" ] && D8="$BT/d8.bat"
APKSIGNER="$BT/apksigner"; [ -f "$BT/apksigner.bat" ] && APKSIGNER="$BT/apksigner.bat"

# 未显式设置 JAVA_HOME 时，尝试本机已知的 JDK 21 路径
if [ -z "$JAVA_HOME" ] && [ -d "C:/Program Files/Java/jdk-21.0.11" ]; then
  JAVA_HOME="C:/Program Files/Java/jdk-21.0.11"
fi
if [ -n "$JAVA_HOME" ]; then
  JAVAC="$JAVA_HOME/bin/javac"; KEYTOOL="$JAVA_HOME/bin/keytool"
  [ -f "$JAVAC.exe" ] && { JAVAC="$JAVAC.exe"; KEYTOOL="$KEYTOOL.exe"; }
else
  JAVAC="javac"; KEYTOOL="keytool"
fi
PYTHON="${PYTHON:-python}"

mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex" "$PRJ/android/assets"
rm -rf "$WORK/classes" "$WORK/dex" "$WORK/gen" "$WORK/res.zip" "$WORK/base.apk" "$WORK/aligned.apk"
mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex"
cp "$PRJ/web/index.html" "$PRJ/web/style.css" "$PRJ/web/app.js" "$PRJ/android/assets/"
cd "$PRJ/android"
"$AAPT2" compile --dir res -o "$WORK/res.zip"
"$AAPT2" link -o "$WORK/base.apk" -I "$AJ" --manifest AndroidManifest.xml \
  -R "$WORK/res.zip" --java "$WORK/gen" -A assets \
  --min-sdk-version 26 --target-sdk-version 34 --version-code "$VERSION_CODE" --version-name "$VERSION_NAME" --auto-add-overlay
"$JAVAC" -nowarn --release 8 -encoding UTF-8 -classpath "$AJ" -d "$WORK/classes" \
  $(find "$WORK/gen" -name "*.java") java/com/deerly/app/MainActivity.java > "$WORK/javac.log" 2>&1 || {
    grep -v "bootstrap class path" "$WORK/javac.log" || true
    echo "JAVA COMPILE FAILED" >&2
    exit 1
  }
grep -v "bootstrap class path" "$WORK/javac.log" || true
"$D8" --release --lib "$AJ" --min-api 26 --output "$WORK/dex" $(find "$WORK/classes" -name "*.class")
"$PYTHON" - "$WORK" "$ROOT" <<'PY'
import sys, zipfile, shutil
work, root = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(work + '/base.apk', 'a', zipfile.ZIP_DEFLATED) as z:
    z.write(work + '/dex/classes.dex', 'classes.dex')
print('dex added')
PY
"$ZIPALIGN" -f -p 4 "$WORK/base.apk" "$WORK/aligned.apk"
if [ ! -f "$PRJ/deerly.keystore" ]; then
  # 仓库不附带签名密钥：本地首次构建自动生成一把（与 dist/ 中 APK 签名不同）
  "$KEYTOOL" -genkeypair -keystore "$PRJ/deerly.keystore" -alias deerly -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass deerly2026 -keypass deerly2026 -dname "CN=Deerly, O=Deerly, C=CN" 2>/dev/null
fi
"$APKSIGNER" sign --ks "$PRJ/deerly.keystore" --ks-key-alias deerly \
  --ks-pass pass:deerly2026 --key-pass pass:deerly2026 --v1-signing-enabled true --v2-signing-enabled true \
  --out "$WORK/deerly-v1.0.apk" "$WORK/aligned.apk"
cp -f "$WORK/deerly-v1.0.apk" "$ROOT/deerly-v1.0.apk"
mkdir -p "$ROOT/dist"
cp -f "$WORK/deerly-v1.0.apk" "$ROOT/dist/deerly-v${VERSION_NAME}.apk"
echo "APK built: $ROOT/dist/deerly-v${VERSION_NAME}.apk ($VERSION_NAME / $VERSION_CODE)"
