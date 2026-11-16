#!/usr/bin/env bash
# Архтесты. С Xcode — прямо на маке; без него — в контейнере Swift для Linux (нужен Docker).
set -euo pipefail
cd "$(dirname "$0")/.."

if xcodebuild -version >/dev/null 2>&1; then
  (cd ArchTests && swift test)
else
  docker run --rm -v "$PWD":/repo -v ios-arch-tests-build:/repo/ArchTests/.build -w /repo/ArchTests swift:6.3 swift test
fi
