#!/bin/sh
# سكريبت تثبيت Flutter على Alpine Linux
# يستخدم في بيئة HEROES Linux Sandbox

set -e

echo "🔧 تثبيت Flutter على Alpine Linux..."

# تحديث الحزم
apk update && apk add --no-cache \
    bash \
    curl \
    git \
    unzip \
    xz \
    libc6-compat \
    libstdc++ \
    openjdk17 \
    python3 \
    make \
    clang \
    lld \
    ninja \
    cmake \
    pkgconf \
    gtk+3.0-dev \
    libblkid-dev \
    libmount-dev \
    xz-dev \
    zlib-dev \
    openssl-dev

# إنشاء مستخدم غير جذر
adduser -D -s /bin/bash flutteruser
echo "flutteruser ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/flutteruser

# تحميل Flutter
cd /home/flutteruser
FLUTTER_VERSION="3.19.6"
FLUTTER_CHANNEL="stable"
FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/${FLUTTER_CHANNEL}/linux/flutter_linux_${FLUTTER_VERSION}-${FLUTTER_CHANNEL}.tar.xz"

echo "📥 تحميل Flutter ${FLUTTER_VERSION}..."
curl -L -o flutter.tar.xz "$FLUTTER_URL"
tar -xf flutter.tar.xz
rm flutter.tar.xz

# إضافة Flutter إلى PATH
echo 'export PATH="$PATH:/home/flutteruser/flutter/bin"' >> /home/flutteruser/.bashrc
echo 'export PATH="$PATH:/home/flutteruser/flutter/bin"' >> /home/flutteruser/.profile

# تعيين الملكية
chown -R flutteruser:flutteruser /home/flutteruser/flutter

# التحقق من التثبيت
su - flutteruser -c "flutter --version"

# تفعيل دعم Android
su - flutteruser -c "flutter config --enable-android"

echo "✅ تم تثبيت Flutter بنجاح!"
echo "📱 لتشغيل المشروع:"
echo "   cd /path/to/hero_clock_weather"
echo "   flutter pub get"
echo "   flutter run"
echo "   flutter build apk --release"