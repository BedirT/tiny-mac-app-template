#!/bin/bash

set -euo pipefail

if [[ $# -ne 2 ]]; then
  printf 'Usage: %s "App Name" com.example.app-name\n' "$0" >&2
  exit 2
fi

DISPLAY_NAME="$1"
BUNDLE_ID="$2"
APP_NAME="$(printf '%s' "$DISPLAY_NAME" | tr -cd '[:alnum:]')"
ROOT="$(git rev-parse --show-toplevel)"

if [[ ! "$DISPLAY_NAME" =~ ^[A-Za-z][A-Za-z0-9[:space:]-]*$ ]]; then
  printf 'App name may contain letters, numbers, spaces, and hyphens.\n' >&2
  exit 2
fi

if [[ -z "$APP_NAME" || ! "$APP_NAME" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
  printf 'App name must contain letters and may contain numbers.\n' >&2
  exit 2
fi

if [[ ! "$BUNDLE_ID" =~ ^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ]]; then
  printf 'Invalid bundle identifier: %s\n' "$BUNDLE_ID" >&2
  exit 2
fi

if [[ ! -d "$ROOT/Sources/TinyMacApp" || ! -d "$ROOT/Tests/TinyMacAppTests" ]]; then
  printf 'This template has already been configured.\n' >&2
  exit 1
fi

mv "$ROOT/Sources/TinyMacApp" "$ROOT/Sources/$APP_NAME"
mv "$ROOT/Tests/TinyMacAppTests" "$ROOT/Tests/${APP_NAME}Tests"
mv "$ROOT/Sources/$APP_NAME/TinyMacAppApp.swift" "$ROOT/Sources/$APP_NAME/${APP_NAME}App.swift"
mv "$ROOT/Tests/${APP_NAME}Tests/TinyMacAppTests.swift" "$ROOT/Tests/${APP_NAME}Tests/${APP_NAME}Tests.swift"

for file in \
  "$ROOT/Package.swift" \
  "$ROOT/Sources/$APP_NAME/${APP_NAME}App.swift" \
  "$ROOT/Tests/${APP_NAME}Tests/${APP_NAME}Tests.swift"; do
  sed -i '' "s/TinyMacApp/$APP_NAME/g" "$file"
done
sed -i '' "s/Tiny Mac App/$DISPLAY_NAME/g" "$ROOT/Sources/$APP_NAME/${APP_NAME}App.swift"

{
  printf 'APP_NAME=%s\n' "$APP_NAME"
  printf 'DISPLAY_NAME=%s\n' "$DISPLAY_NAME"
  printf 'BUNDLE_ID=%s\n' "$BUNDLE_ID"
  printf 'MINIMUM_SYSTEM_VERSION=%s\n' '14.0'
} > "$ROOT/app.conf"

printf 'Configured %s (%s).\n' "$DISPLAY_NAME" "$BUNDLE_ID"
printf 'Next: scripts/verify.sh\n'
