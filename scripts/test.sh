#!/bin/bash

# Lightweight test script - Runs unit tests (Dart, Kotlin, Swift)

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

# CocoaPods fails with "Unicode Normalization not appropriate for ASCII-8BIT"
# unless the locale is UTF-8.
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# android/build.gradle needs the Flutter SDK. A fresh checkout has no
# android/local.properties, so fall back to FLUTTER_ROOT, found from `flutter`.
if [ -z "${FLUTTER_ROOT:-}" ] && command -v flutter >/dev/null 2>&1; then
    FLUTTER_ROOT="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")"
    export FLUTTER_ROOT
fi

# Each platform step runs in a subshell: `(cd dir && cmd)`. Written as
# `cd dir && cmd && cd ..`, a failing cmd would not stop the script (set -e
# ignores failures inside && lists) and would leave it in the wrong directory.

# ============================================================================
# Dart Tests
# ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧪 Running Dart tests..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
flutter test

# ============================================================================
# Kotlin Tests (Android)
# ============================================================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧪 Running Kotlin tests (Android)..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f "android/gradlew" ]; then
    (cd android && ./gradlew test --no-daemon)
else
    echo "⚠️  Skipping Kotlin tests (gradlew not found)"
fi

# ============================================================================
# Swift Tests (iOS)
# ============================================================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧪 Running Swift tests (iOS)..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if command -v pod >/dev/null 2>&1; then
    (cd ios && pod lib lint --allow-warnings)
else
    echo "⚠️  Skipping iOS Swift tests (pod not found)"
fi

# ============================================================================
# Swift Tests (macOS)
# ============================================================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧪 Running Swift tests (macOS)..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if command -v pod >/dev/null 2>&1; then
    (cd macos && pod lib lint --allow-warnings)
else
    echo "⚠️  Skipping macOS Swift tests (pod not found)"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ All tests completed!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
