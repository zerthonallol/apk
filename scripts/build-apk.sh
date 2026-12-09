#!/usr/bin/env bash
# Сборка APK: нужны Node 20+, JDK 21, Android SDK (ANDROID_HOME) и интернет (только на время сборки).
# Результат: europa4.apk — работает без интернета, без Google-сервисов.
set -euo pipefail
cd "$(dirname "$0")/.."

npm install
node scripts/fetch-fonts.mjs
npm run build

[ -d android ] || npx cap add android
npx cap sync android

APP=android/app/src/main
# иконки
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  mkdir -p "$APP/res/mipmap-$d"
  cp assets/icons/mipmap-$d/*.png "$APP/res/mipmap-$d/"
done
mkdir -p "$APP/res/mipmap-anydpi-v26" "$APP/res/values"
cat > "$APP/res/mipmap-anydpi-v26/ic_launcher.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@mipmap/ic_launcher_background"/>
  <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
XML
cp "$APP/res/mipmap-anydpi-v26/ic_launcher.xml" "$APP/res/mipmap-anydpi-v26/ic_launcher_round.xml"
rm -f "$APP"/res/mipmap-*/ic_launcher_foreground.xml "$APP/res/drawable-v24/ic_launcher_foreground.xml" "$APP/res/drawable/ic_launcher_background.xml" 2>/dev/null || true

# горизонтальная ориентация
sed -i 's|<activity|<activity android:screenOrientation="sensorLandscape"|' "$APP/AndroidManifest.xml"
grep -q sensorLandscape "$APP/AndroidManifest.xml"

# полноэкранная активность
cp android-overrides/MainActivity.java "$APP/java/com/zerthonal/europa4/MainActivity.java"

(cd android && ./gradlew assembleDebug)
cp android/app/build/outputs/apk/debug/app-debug.apk europa4.apk
echo "Готово: $(pwd)/europa4.apk"
