#!/usr/bin/env bash
# Yerel derleme: JDK 17 + Android SDK (build-tools ve platforms) kurulu olmalidir.
# Kullanim: bash build_apk.sh
set -euo pipefail
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
BT="$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -1 || true)"
PLATFORM="$(ls -d "$SDK"/platforms/android-35 2>/dev/null | head -1 || true)"
if [ -z "$PLATFORM" ]; then
  PLATFORM="$(ls -d "$SDK"/platforms/android-* 2>/dev/null | sort -V | tail -1 || true)"
fi
if [ -z "$BT" ] || [ -z "$PLATFORM" ]; then
  SDKM="$(command -v sdkmanager || echo "$SDK/cmdline-tools/latest/bin/sdkmanager")"
  (yes | "$SDKM" "platforms;android-35" "build-tools;35.0.0" >/dev/null) || true
  BT="$(ls -d "$SDK"/build-tools/* | sort -V | tail -1)"
  PLATFORM="$(ls -d "$SDK"/platforms/android-35 | head -1)"
fi
echo "SDK=$SDK"
echo "Build-tools=$BT"
echo "Platform=$PLATFORM"

rm -rf build
mkdir -p build/compiled build/gen build/classes build/dex

cp app/src/main/AndroidManifest.xml build/AndroidManifest.xml
sed -i 's|<manifest xmlns:android="http://schemas.android.com/apk/res/android">|<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.portfoy.takip">|' build/AndroidManifest.xml

"$BT/aapt2" compile --dir app/src/main/res -o build/compiled/res.zip
"$BT/aapt2" link -o build/base.apk \
  -I "$PLATFORM/android.jar" \
  --manifest build/AndroidManifest.xml \
  -A app/src/main/assets \
  --java build/gen \
  build/compiled/res.zip \
  --min-sdk-version 23 --target-sdk-version 34 \
  --version-code 2 --version-name 1.0.1

javac -nowarn -Xlint:-options -source 8 -target 8 \
  -classpath "$PLATFORM/android.jar" \
  -d build/classes \
  $(find build/gen app/src/main/java -name "*.java")

"$BT/d8" --release --lib "$PLATFORM/android.jar" --min-api 23 \
  --output build/dex $(find build/classes -name "*.class")

(cd build/dex && zip -q ../base.apk classes.dex)

keytool -genkeypair \
  -keystore build/debug.keystore -storepass android \
  -alias androiddebugkey -keypass android \
  -dname "CN=Portfoy Takip, OU=Mobil, O=Portfoy, L=Turkey, C=TR" \
  -keyalg RSA -keysize 2048 -validity 10000

"$BT/zipalign" -f 4 build/base.apk build/aligned.apk
"$BT/apksigner" sign \
  --ks build/debug.keystore --ks-pass pass:android --key-pass pass:android \
  --out build/portfoy-takip.apk build/aligned.apk
"$BT/apksigner" verify --verbose build/portfoy-takip.apk | head -8
ls -lh build/portfoy-takip.apk

