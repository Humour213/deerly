#!/usr/bin/env bash
# 鹿了吗 · 一键打包鸿蒙 HAP（调用 DevEco Studio 自带的 hvigorw）
# 用法：bash deerly/build-hap.sh
# 依赖：DevEco Studio（默认 D:/DevEco Studio，可用 DEVECO_HOME 覆盖）
#
# 说明：仓库不附带鸿蒙签名材料。没在 DevEco Studio 里配置自动签名时，产出的是未签名 HAP
#      （只用于确认能编译通过）；在 DevEco Studio 里勾选一次自动签名后，本脚本会自动产出已签名 HAP。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -m "$ROOT")"; fi

HARMONY="$ROOT/deerly/harmony"
VERSION_NAME="${VERSION_NAME:-2.1.10}"

# 1) 找 DevEco Studio（hvigorw + 自带 node / ohpm）
DEVECO="${DEVECO_HOME:-}"
if [ -z "$DEVECO" ]; then
  for cand in "D:/DevEco Studio" "C:/Program Files/Huawei/DevEco Studio" "$HOME/AppData/Local/Huawei/DevEco Studio"; do
    if [ -d "$cand/tools/hvigor" ]; then DEVECO="$cand"; break; fi
  done
fi
if [ -z "$DEVECO" ] || [ ! -d "$DEVECO/tools/hvigor" ]; then
  echo "未找到 DevEco Studio，请设置 DEVECO_HOME（例如 export DEVECO_HOME='D:/DevEco Studio'）" >&2
  exit 1
fi

if [ -f "$DEVECO/tools/node/node.exe" ]; then
  export PATH="$DEVECO/tools/node:$PATH"
elif [ -d "$DEVECO/tools/node/bin" ]; then
  export PATH="$DEVECO/tools/node/bin:$PATH"
fi
export PATH="$DEVECO/tools/ohpm/bin:$PATH"
# hvigor 需要知道 SDK 位置（DevEco Studio 打开工程时会自动设置，命令行下手动补上）
if [ -z "$DEVECO_SDK_HOME" ]; then
  export DEVECO_SDK_HOME="$DEVECO/sdk"
fi

if [ -f "$DEVECO/tools/hvigor/bin/hvigorw.bat" ]; then
  HVIGORW="$DEVECO/tools/hvigor/bin/hvigorw.bat"
else
  HVIGORW="$DEVECO/tools/hvigor/bin/hvigorw"
fi

# 2) 构建 release HAP
cd "$HARMONY"
"$HVIGORW" assembleHap --mode module -p product=default -p buildMode=release --no-daemon

# 3) 收集产物
OUT_DIR="$HARMONY/entry/build/default/outputs/default"
SIGNED="$OUT_DIR/entry-default-signed.hap"
UNSIGNED="$OUT_DIR/entry-default-unsigned.hap"
if [ -f "$SIGNED" ]; then
  cp -f "$SIGNED" "$ROOT/deerly-harmony-v${VERSION_NAME}.hap"
  mkdir -p "$ROOT/dist"
  cp -f "$SIGNED" "$ROOT/dist/deerly-harmony-v${VERSION_NAME}.hap"
  echo "HAP built (signed): $ROOT/dist/deerly-harmony-v${VERSION_NAME}.hap"
elif [ -f "$UNSIGNED" ]; then
  cp -f "$UNSIGNED" "$ROOT/deerly-harmony-v${VERSION_NAME}-unsigned.hap"
  mkdir -p "$ROOT/dist"
  cp -f "$UNSIGNED" "$ROOT/dist/deerly-harmony-v${VERSION_NAME}-unsigned.hap"
  echo "HAP built (UNSIGNED): $ROOT/dist/deerly-harmony-v${VERSION_NAME}-unsigned.hap"
  echo "  要得到可直接安装的已签名 HAP：用 DevEco Studio 打开 deerly/harmony，登录华为账号后"
  echo "  File → Project Structure → Signing Configs 勾选 Automatically generate signature，再重新运行本脚本。"
else
  echo "构建结束但未找到 HAP 产物，请检查上面的 hvigor 输出。" >&2
  exit 1
fi
