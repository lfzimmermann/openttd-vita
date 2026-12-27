#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VITASDK_DIR="${VITASDK:-$ROOT_DIR/toolchain/vitasdk}"
VDPM_REPO="$ROOT_DIR/toolchain/vdpm"

if [[ ! -d "$VDPM_REPO" ]]; then
    git clone https://github.com/vitasdk/vdpm.git "$VDPM_REPO"
fi

if [[ ! -d "$VITASDK_DIR" ]]; then
    "$VDPM_REPO/bootstrap-vitasdk.sh" --install-dir "$VITASDK_DIR"
fi

export VITASDK="$VITASDK_DIR"
export PATH="$VITASDK/bin:$PATH"

VDPM_NONINTERACTIVE=1 "$VITASDK/bin/vdpm" install \
    sdl3 zlib xz libpng freetype harfbuzz icu4c curl opusfile

# Relocate hardcoded /usr/local/vitasdk prefix in CI-built CMake and pkg-config files
if [[ "$VITASDK" != "/usr/local/vitasdk" ]]; then
    python3 - "$VITASDK" <<'PY'
import sys
from pathlib import Path

sdk = Path(sys.argv[1])
for sub in ("arm-vita-eabi/lib/cmake", "arm-vita-eabi/lib/pkgconfig"):
    root = sdk / sub
    if not root.exists():
        continue
    for path in root.rglob("*"):
        if path.is_file() and path.suffix in (".cmake", ".pc"):
            text = path.read_text(errors="ignore")
            if "/usr/local/vitasdk" in text:
                path.write_text(text.replace("/usr/local/vitasdk", str(sdk)))
PY
fi

echo "VitaSDK and OpenTTD dependencies installed at $VITASDK"
