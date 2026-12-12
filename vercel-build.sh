#!/usr/bin/env bash
set -euo pipefail

# Vercel does not include Flutter by default, so install the stable SDK
# into the project build cache and build the same Flutter codebase for web.
if [ ! -x ".flutter-sdk/bin/flutter" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git .flutter-sdk
fi

export PATH="$PWD/.flutter-sdk/bin:$PATH"
flutter config --enable-web
flutter pub get

GOOGLE_WEB_CLIENT_ID_VALUE="${GOOGLE_WEB_CLIENT_ID:-${GOOGLE_SERVER_CLIENT_ID:-}}"
GOOGLE_SERVER_CLIENT_ID_VALUE="${GOOGLE_SERVER_CLIENT_ID:-$GOOGLE_WEB_CLIENT_ID_VALUE}"

flutter build web --release \
  --dart-define=STRIPE_API_BASE_URL=/api \
  --dart-define=GOOGLE_WEB_CLIENT_ID="$GOOGLE_WEB_CLIENT_ID_VALUE" \
  --dart-define=GOOGLE_SERVER_CLIENT_ID="$GOOGLE_SERVER_CLIENT_ID_VALUE"
