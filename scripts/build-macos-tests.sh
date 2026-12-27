#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cmake -S "$ROOT_DIR/openttd" -B "$ROOT_DIR/build/macos" \
    -G Ninja \
    -DCMAKE_BUILD_TYPE=Release
JOBS="${JOBS:-$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 8)}"
cmake --build "$ROOT_DIR/build/macos" --target openttd_test --parallel "$JOBS"
"$ROOT_DIR/build/macos/openttd_test" "[controller]" || "$ROOT_DIR/build/macos/openttd_test" "ControllerConfig*"
