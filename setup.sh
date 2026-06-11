#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
command -v flutter >/dev/null || { echo "[ERROR] flutter が見つからない"; exit 1; }
[ -d app ] || flutter create --org com.tkg --project-name slot_ledger --platforms android app
cp -r lib app/
cp pubspec.yaml app/
cp -r assets app/
cp -r android_overlay/. app/android/
cd app
flutter pub get
flutter build apk --release
echo "APK: $(pwd)/build/app/outputs/flutter-apk/app-release.apk"
