#!/bin/bash
# Agent Platform Android 零依赖离线构建（aapt2 + javac + d8 + zipalign + apksigner）
# 兼容 Windows(Git Bash) 与 GitHub Actions Ubuntu
# 用法: ./build-apk.sh [输出apk路径]
set -e
cd "$(dirname "$0")"

IS_WIN=0
uname -s | grep -qi mingw && IS_WIN=1
OS_EXT=""; D8_EXT=""
[ "$IS_WIN" = "1" ] && OS_EXT=".exe" && D8_EXT=".bat"

SDK="${ANDROID_SDK_ROOT:-$LOCALAPPDATA/Android/Sdk}"
[ -d "$SDK" ] || SDK="${ANDROID_HOME:-/usr/local/lib/android/sdk}"
BT="$SDK/build-tools/34.0.0"
PLAT="$SDK/platforms/android-34/android.jar"
KEYSTORE="keystore/debug.keystore"
OUT="${1:-out/AgentPlatform-android.apk}"
VC=4; VN=1.1.0

AAPT2="$BT/aapt2$OS_EXT"
AAPT="$BT/aapt$OS_EXT"
D8="$BT/d8$D8_EXT"
ZIPALIGN="$BT/zipalign$OS_EXT"
APKSIGNER="$BT/apksigner$D8_EXT"

for f in "$AAPT2" "$PLAT" "$D8" "$ZIPALIGN" "$APKSIGNER"; do
  [ -f "$f" ] || { echo "ERROR: missing build tool: $f"; exit 1; }
done

[ -f "$KEYSTORE" ] || {
  mkdir -p keystore
  keytool -genkeypair -keystore "$KEYSTORE" -alias agentplatform \
    -storepass wyagent2027 -keypass wyagent2027 \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Agent Platform,OU=BanWanYinHua,O=wy,L=CN,C=CN"
  echo "keystore generated"
}

rm -rf build && mkdir -p build/gen build/classes build/dex
mkdir -p "$(dirname "$OUT")"
OUT_ABS="$(pwd)/$OUT"

echo "[1/6] aapt2 compile"
"$AAPT2" compile --dir res -o build/res.zip

echo "[2/6] aapt2 link"
"$AAPT2" link -I "$PLAT" --manifest AndroidManifest.xml \
  -A assets --java build/gen -o build/base.apk build/res.zip \
  --version-code "$VC" --version-name "$VN"

echo "[3/6] javac"
find src build/gen -name "*.java" > build/sources.txt
javac -source 1.8 -target 1.8 -encoding UTF-8 \
  -bootclasspath "$PLAT" -d build/classes @build/sources.txt

echo "[4/6] d8"
(cd build/classes && "$D8" --release --lib "$PLAT" --output ../dex $(find . -name "*.class"))

echo "[5/6] pack dex + zipalign"
cp build/base.apk build/packed.apk
(cd build/dex && "$AAPT" add ../packed.apk classes.dex)
"$ZIPALIGN" -f 4 build/packed.apk build/aligned.apk

echo "[6/6] apksigner"
"$APKSIGNER" sign --ks "$KEYSTORE" --ks-key-alias agentplatform \
  --ks-pass pass:wyagent2027 --key-pass pass:wyagent2027 \
  --out "$OUT_ABS" build/aligned.apk

"$APKSIGNER" verify --print-certs "$OUT_ABS" | head -3
echo "DONE: $OUT_ABS ($(stat -c %s "$OUT_ABS") bytes)"
