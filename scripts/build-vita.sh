#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export VITASDK="${VITASDK:-$ROOT_DIR/toolchain/vitasdk}"
export PATH="$VITASDK/bin:$PATH"

if [[ ! -x "$ROOT_DIR/build/host-tools/src/strgen/strgen" ]]; then
    "$ROOT_DIR/scripts/build-host-tools.sh"
fi

VITA_OPT_FLAGS="-O3 -mcpu=cortex-a9 -mtune=cortex-a9 -mfpu=neon -mfloat-abi=hard -ffunction-sections -fdata-sections -DNDEBUG"

cmake -S "$ROOT_DIR/openttd" -B "$ROOT_DIR/build/vita" \
    -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$VITASDK/share/vita.toolchain.cmake" \
    -DHOST_BINARY_DIR="$ROOT_DIR/build/host-tools" \
    -DVITA_PACKAGE_CMAKE="$ROOT_DIR/vita/vita-package.cmake" \
    -DVITA_COMPATIBLE_RELEASE_TAG="16.0" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_FLAGS_RELEASE="$VITA_OPT_FLAGS" \
    -DCMAKE_C_FLAGS_RELEASE="$VITA_OPT_FLAGS" \
    -DCMAKE_EXE_LINKER_FLAGS="-Wl,-z,nocopyreloc" \
    -DOPTION_USE_ASSERTS=OFF

JOBS="${JOBS:-$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 8)}"
cmake --build "$ROOT_DIR/build/vita" --parallel "$JOBS"
echo "Built PS Vita package: $ROOT_DIR/build/vita/openttd.vpk"
