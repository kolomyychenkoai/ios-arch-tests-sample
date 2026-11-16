#!/usr/bin/env bash
# Архтесты.
#   scripts/arch-tests.sh                    — проверить
#   scripts/arch-tests.sh --update-baseline  — записать нынешние нарушения в ArchTests/baseline/
# С Xcode — прямо на маке; без Xcode — в контейнере Swift для Linux (нужен Docker).
set -euo pipefail
cd "$(dirname "$0")/.."

update=0
[[ "${1:-}" == "--update-baseline" ]] && update=1

if [[ "$(xcode-select -p 2>/dev/null)" == *.app/* ]]; then
  (cd ArchTests && ARCH_UPDATE_BASELINE=$update swift test)
else
  echo "Xcode не выбран (xcode-select -p: $(xcode-select -p 2>/dev/null || echo нет)) — запускаю в контейнере swift:6.3" >&2
  docker run --rm -e ARCH_UPDATE_BASELINE=$update -v "$PWD":/repo -v ios-arch-tests-build:/repo/ArchTests/.build \
    -w /repo/ArchTests swift:6.3 swift test
fi
