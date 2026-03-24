#!/usr/bin/env bash
# Minimal CI script: analyze, test, and optionally build (no-op for web/ios/android here)
set -euo pipefail

echo "Running flutter pub get"
flutter pub get

echo "Analyzing..."
flutter analyze

echo "Running tests..."
flutter test --concurrency=4 --reporter compact

echo "CI checks completed."


