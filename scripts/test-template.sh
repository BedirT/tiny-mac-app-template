#!/bin/bash

set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/tiny-mac-app-template.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

tar -C "$ROOT" --exclude .git --exclude .build --exclude dist -cf - . |
  tar -C "$TMP" -xf -
git -C "$TMP" init -q

(cd "$TMP" && scripts/configure.sh "Harness Smoke" com.example.harness-smoke >/dev/null)
test -f "$TMP/Package.swift"
test -f "$TMP/Sources/HarnessSmoke/HarnessSmokeApp.swift"
test -f "$TMP/Tests/HarnessSmokeTests/HarnessSmokeTests.swift"

(cd "$TMP" && scripts/verify.sh >/dev/null)
(cd "$TMP" && VERSION=0.0.1 scripts/package.sh >/dev/null)

APP_BUNDLE="$TMP/dist/Harness Smoke.app"
ARCHIVE="$TMP/dist/HarnessSmoke-0.0.1.zip"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP_BUNDLE/Contents/Info.plist")" = \
  "com.example.harness-smoke"
codesign --verify --deep --strict "$APP_BUNDLE"
test -f "$ARCHIVE"
test -f "$ARCHIVE.sha256"
(cd "$TMP/dist" && shasum -a 256 -c "$(basename "$ARCHIVE").sha256" >/dev/null)

if (cd "$TMP" && scripts/configure.sh "Harness Smoke" com.example.harness-smoke >/dev/null 2>&1); then
  printf 'configure unexpectedly rewrote an initialized app\n' >&2
  exit 1
fi

printf 'test-template: OK\n'
