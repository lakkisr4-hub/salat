#!/usr/bin/env bash
# Builds the Salat Android app (APK) from the web files in this repo.
set -euo pipefail
ROOT="$(pwd)"
rm -rf app && mkdir app && cd app
npm init -y >/dev/null
npm i @capacitor/core@6 @capacitor/cli@6 @capacitor/android@6 @capacitor/local-notifications@6
npx cap init "Salat" com.lakkisr4.salat --web-dir www
mkdir www
cp "$ROOT/index.html" "$ROOT/adhan.mp3" "$ROOT/silence.wav" "$ROOT/manifest.json" "$ROOT/icon-192.png" "$ROOT/icon-512.png" "$ROOT/sw.js" www/
npx cap add android

# adhan sound for the alarm channel
mkdir -p android/app/src/main/res/raw
cp "$ROOT/adhan.mp3" android/app/src/main/res/raw/adhan.mp3

# native plugin (alarm-stream channel) + activity
JAVA=android/app/src/main/java/com/lakkisr4/salat
mkdir -p "$JAVA"
cp "$ROOT/AdhanChannelPlugin.java" "$ROOT/MainActivity.java" "$JAVA/"

# permissions
sed -i 's#</manifest>#<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/><uses-permission android:name="android.permission.USE_EXACT_ALARM"/><uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/><uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/><uses-permission android:name="android.permission.VIBRATE"/></manifest>#' android/app/src/main/AndroidManifest.xml

# app icon
RES=android/app/src/main/res
rm -rf "$RES"/mipmap-anydpi-v26
for d in "$RES"/mipmap-*; do
  cp "$ROOT/icon-192.png" "$d/ic_launcher.png"
  cp "$ROOT/icon-192.png" "$d/ic_launcher_round.png"
  cp "$ROOT/icon-192.png" "$d/ic_launcher_foreground.png"
done

npx cap sync android
cd android
chmod +x gradlew
./gradlew assembleDebug --no-daemon
cp app/build/outputs/apk/debug/app-debug.apk "$ROOT/salat.apk"
echo "APK built"
