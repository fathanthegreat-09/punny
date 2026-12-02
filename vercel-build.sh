#!/bin/bash
set -e

if [ ! -d "/tmp/flutter_sdk" ]; then
  echo "Installing Flutter stable SDK..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 /tmp/flutter_sdk
fi

export PATH="/tmp/flutter_sdk/bin:$PATH"
flutter --version
flutter config --enable-web
flutter pub get
flutter build web --release
