#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out=work/out
python3 verify.py config "$out/.config"
python3 verify.py crc "$out/Module.symvers"
grep -Eq '^5\.10\.226-r0q-a17$' "$out/include/config/kernel.release"
python3 - "$out/arch/arm64/boot/Image" <<'PY'
from pathlib import Path
import sys
image=Path(sys.argv[1]).read_bytes()
if image[56:60] != b'ARM\x64' or b'Linux version 5.10.226-r0q-a17 ' not in image:
    raise SystemExit("Unexpected ARM64 image or release")
PY
mkdir dist
cp "$out/arch/arm64/boot/Image" "$out/Module.symvers" "$out/include/config/kernel.release" work/wlan-check.log dist/
cp "$out/.config" dist/kernel.config
printf '%s\n' 'Development kernel for r0q only. Not a flashable ZIP. Boot and full vendor compatibility unverified.' > dist/README.txt
git rev-parse HEAD > dist/source-commit.txt
(cd dist && sha256sum Image Module.symvers kernel.config kernel.release source-commit.txt > SHA256SUMS)
