#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cmake -S "$ROOT_DIR/openttd" -B "$ROOT_DIR/build/host-tools" \
    -G Ninja \
    -DOPTION_TOOLS_ONLY=ON \
    -DCMAKE_BUILD_TYPE=Release
JOBS="${JOBS:-$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 8)}"
cmake --build "$ROOT_DIR/build/host-tools" --parallel "$JOBS"
echo "Host tools built in $ROOT_DIR/build/host-tools"
