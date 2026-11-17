#!/usr/bin/env bash
# Собрать приложение и прогнать XCUITest на первом доступном симуляторе iPhone. Нужны Xcode и XcodeGen.
#   scripts/ui-tests.sh            — все тесты
#   scripts/ui-tests.sh SearchTests — один класс
set -euo pipefail
cd "$(dirname "$0")/.."

xcodegen generate --quiet
device=$(xcrun simctl list devices available | grep -E '^\s+iPhone' | head -1 | sed -E 's/^ +(.*) \(([0-9A-F-]{36})\).*/\2/')
[[ -n "$device" ]] || { echo "нет доступного симулятора iPhone" >&2; exit 1; }
echo "симулятор: $(xcrun simctl list devices | grep "$device" | sed 's/^ *//')"

# Пустой массив под set -u в bash 3.2 (системный на маке) — «unbound variable»,
# поэтому ниже раскрываем его через ${only[@]+…}.
only=()
[[ $# -gt 0 ]] && only=(-only-testing:"CatalogUITests/$1")

rm -rf build/UITests.xcresult
xcodebuild test \
  -project Catalog.xcodeproj -scheme Catalog \
  -destination "id=$device" \
  -resultBundlePath build/UITests.xcresult \
  ${only[@]+"${only[@]}"} | tail -40
