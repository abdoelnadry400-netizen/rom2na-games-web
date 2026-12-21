#!/usr/bin/env bash
# Builds the Alfeen (ألفين و٥٠٠) WebView APK.
# Usage: ./build.sh            -> build from app/assets/alfeen.html
#        ./build.sh path.html  -> copy that HTML in as the bundled app first
set -euo pipefail
cd "$(dirname "$0")"

HTML="${1:-}"
[ -n "$HTML" ] && cp "$HTML" app/assets/alfeen.html

VERSION_CODE=$(grep -oP 'VERSION_CODE=\K.*' version.properties)
VERSION_NAME=$(grep -oP 'VERSION_NAME=\K.*' version.properties)

SDK="${ANDROID_SDK_ROOT:-$HOME/android-sdk}"
BT_DIR="$SDK/build-tools/34.0.0"
AJ_JAR="$SDK/platforms/android-34/android.jar"
if [ ! -d "$BT_DIR" ] || [ ! -f "$AJ_JAR" ]; then
  mkdir -p "$SDK/cmdline-tools"
  curl -sSL -o /tmp/cmdline.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -q /tmp/cmdline.zip -d "$SDK/cmdline-tools"
  yes | "$SDK/cmdline-tools/cmdline-tools/bin/sdkmanager" --sdk_root="$SDK" --licenses >/dev/null
  "$SDK/cmdline-tools/cmdline-tools/bin/sdkmanager" --sdk_root="$SDK" "platforms;android-34" "build-tools;34.0.0" >/dev/null
fi

BT="$SDK/build-tools/34.0.0"
AJ="$SDK/platforms/android-34/android.jar"
OUT=build; rm -rf "$OUT"; mkdir -p "$OUT/classes" "$OUT/dex"

"$BT/aapt2" compile --dir app/res -o "$OUT/res.zip"
"$BT/aapt2" link -o "$OUT/base.apk" --manifest app/AndroidManifest.xml -I "$AJ" -A app/assets \
  --min-sdk-version 21 --target-sdk-version 34 --version-code "$VERSION_CODE" --version-name "$VERSION_NAME" "$OUT/res.zip"
javac -source 8 -target 8 -bootclasspath "$AJ" -d "$OUT/classes" app/java/com/rom2na/alfeen/MainActivity.java
"$BT/d8" --release --lib "$AJ" --min-api 21 --output "$OUT/dex" "$OUT"/classes/com/rom2na/alfeen/*.class
( cd "$OUT/dex" && zip -q ../base.apk classes.dex )
"$BT/zipalign" -p -f 4 "$OUT/base.apk" "$OUT/aligned.apk"

KS="${ALFEEN_KS:-keystore/alfeen-release.keystore}"
ALIAS="${ALFEEN_KS_ALIAS:-alfeen}"
PASS="${ALFEEN_KS_PASS:-}"
if [ -z "$PASS" ] && [ -f keystore/keystore-info.txt ]; then PASS=$(grep -oP 'storepass\s+:\s\K.*' keystore/keystore-info.txt); fi
if [ -z "$PASS" ] || [ ! -f "$KS" ]; then echo "Signing key not available (set ALFEEN_KS / ALFEEN_KS_PASS)." >&2; exit 2; fi
"$BT/apksigner" sign --ks "$KS" --ks-key-alias "$ALIAS" --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
  --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
  --out "Alfeen-$VERSION_NAME.apk" "$OUT/aligned.apk"
"$BT/apksigner" verify --verbose --print-certs "Alfeen-$VERSION_NAME.apk" | head -14
echo "built: $(pwd)/Alfeen-$VERSION_NAME.apk (versionCode $VERSION_CODE)"
