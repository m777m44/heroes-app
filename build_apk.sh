#!/bin/sh
set -eu

FLUTTER_VERSION="3.24.5"
ROOT_HOME="${HOME:-/workspace}"
FLUTTER_HOME="${FLUTTER_HOME:-$ROOT_HOME/flutter}"
ANDROID_HOME="${ANDROID_HOME:-$ROOT_HOME/android-sdk}"
export ANDROID_HOME
export ANDROID_SDK_ROOT="$ANDROID_HOME"

if [ ! -f pubspec.yaml ]; then
  echo "خطأ: شغّل هذا السكربت من جذر مشروع Flutter الذي يحتوي pubspec.yaml" >&2
  exit 1
fi

echo "[1/6] تثبيت أدوات النظام..."
if command -v apk >/dev/null 2>&1; then
  apk add --no-cache bash curl git unzip xz tar python3 make ca-certificates gcompat libc6-compat
  apk add --no-cache openjdk17-jdk || apk add --no-cache openjdk17 || apk add --no-cache default-jdk
elif command -v apt-get >/dev/null 2>&1; then
  apt-get update
  DEBIAN_FRONTEND=noninteractive apt-get install -y bash curl git unzip xz-utils zip python3 make openjdk-17-jdk
else
  echo "خطأ: لم يتم العثور على apk أو apt-get" >&2
  exit 1
fi

echo "[2/6] تثبيت Flutter $FLUTTER_VERSION عند الحاجة..."
if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  FLUTTER_PARENT=$(dirname "$FLUTTER_HOME")
  mkdir -p "$FLUTTER_PARENT"
  curl -fL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" -o /tmp/flutter.tar.xz
  tar -xJf /tmp/flutter.tar.xz -C "$FLUTTER_PARENT"
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ] && [ -x "$FLUTTER_PARENT/flutter/bin/flutter" ]; then
    rm -rf "$FLUTTER_HOME"
    mv "$FLUTTER_PARENT/flutter" "$FLUTTER_HOME"
  fi
fi

PATH="$FLUTTER_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
export PATH
hash -r 2>/dev/null || true

if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  echo "خطأ: لم يتم تثبيت Flutter في $FLUTTER_HOME" >&2
  exit 1
fi

echo "[3/6] التحقق من Dart/Flutter..."
if ! command -v dart >/dev/null 2>&1; then
  echo "خطأ: dart غير موجود في PATH رغم تثبيت Flutter: $FLUTTER_HOME/bin" >&2
  exit 1
fi
dart --version
flutter --version

echo "[4/6] تثبيت Android SDK عند الحاجة..."
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  curl -fL "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip" -o /tmp/android-cmdtools.zip
  rm -rf /tmp/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
  unzip -q /tmp/android-cmdtools.zip -d /tmp
  mv /tmp/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
fi
yes | sdkmanager --licenses >/dev/null 2>&1 || true
sdkmanager "platform-tools" "platforms;android-34" "platforms;android-35" "build-tools;34.0.0" "build-tools;35.0.0"

echo "[5/6] إعداد Flutter وجلب الحزم..."
flutter config --no-analytics --android-sdk "$ANDROID_HOME"
yes | flutter doctor --android-licenses >/dev/null 2>&1 || true
flutter precache --android
flutter pub get
flutter analyze
flutter test

echo "[6/6] بناء APK..."
flutter build apk --release --split-per-abi

APK_SRC="build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
APK_DST="mahami-arm64-v8a-release.apk"
if [ -f "$APK_SRC" ]; then
  cp "$APK_SRC" "$APK_DST"
  echo "تم بناء APK للهواتف الحديثة: $APK_DST"
else
  echo "لم يتم العثور على APK المتوقع. ملفات APK المتاحة:" >&2
  ls -lh build/app/outputs/flutter-apk/ >&2
  exit 1
fi
ls -lh "$APK_DST"
echo "DONE: $APK_DST"