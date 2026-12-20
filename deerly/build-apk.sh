#!/usr/bin/env bash
# 鹿了吗 v1.0 — 一键打包 APK（aapt2 + javac + d8 + zipalign + apksigner，无需 Gradle）
set -e
ROOT="C:/Users/Humour/WorkBuddy/2026-12-20-18-50-34"
PRJ="$ROOT/deerly"
SDK="$ROOT/.build/android-sdk"
BT="$SDK/build-tools/34.0.0"
AJ="$SDK/platforms/android-34/android.jar"
WORK="$ROOT/.build/apk"
JAVA_HOME="C:/Program Files/Java/jdk-21.0.11"
JAVAC="$JAVA_HOME/bin/javac.exe"; KEYTOOL="$JAVA_HOME/bin/keytool.exe"
mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex" "$PRJ/android/assets"
rm -rf "$WORK/classes" "$WORK/dex" "$WORK/gen" "$WORK/res.zip" "$WORK/base.apk" "$WORK/aligned.apk"
mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex"
cp "$PRJ/web/index.html" "$PRJ/web/style.css" "$PRJ/web/app.js" "$PRJ/android/assets/"
cd "$PRJ/android"
"$BT/aapt2.exe" compile --dir res -o "$WORK/res.zip"
"$BT/aapt2.exe" link -o "$WORK/base.apk" -I "$AJ" --manifest AndroidManifest.xml \
  -R "$WORK/res.zip" --java "$WORK/gen" -A assets \
  --min-sdk-version 26 --target-sdk-version 34 --version-code 4 --version-name 1.0.3 --auto-add-overlay
"$JAVAC" -nowarn --release 8 -encoding UTF-8 -classpath "$AJ" -d "$WORK/classes" \
  $(find "$WORK/gen" -name "*.java") java/com/deerly/app/MainActivity.java 2>&1 | grep -v "bootstrap class path" || true
"$BT/d8.bat" --release --lib "$AJ" --min-api 26 --output "$WORK/dex" $(find "$WORK/classes" -name "*.class")
python - "$WORK" "$ROOT" <<'PY'
import sys, zipfile, shutil
work, root = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(work + '/base.apk', 'a', zipfile.ZIP_DEFLATED) as z:
    z.write(work + '/dex/classes.dex', 'classes.dex')
print('dex added')
PY
"$BT/zipalign.exe" -f -p 4 "$WORK/base.apk" "$WORK/aligned.apk"
if [ ! -f "$PRJ/deerly.keystore" ]; then
  "$KEYTOOL" -genkeypair -keystore "$PRJ/deerly.keystore" -alias deerly -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass deerly2026 -keypass deerly2026 -dname "CN=Deerly, O=Deerly, C=CN" 2>/dev/null
fi
"$BT/apksigner.bat" sign --ks "$PRJ/deerly.keystore" --ks-key-alias deerly \
  --ks-pass pass:deerly2026 --key-pass pass:deerly2026 --v1-signing-enabled true --v2-signing-enabled true \
  --out "$WORK/deerly-v1.0.apk" "$WORK/aligned.apk"
cp -f "$WORK/deerly-v1.0.apk" "$ROOT/deerly-v1.0.apk"
echo "APK built: $ROOT/deerly-v1.0.apk"
