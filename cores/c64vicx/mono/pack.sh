#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Link the C64-vicx core's own app from the SDK package and pack c64vicx.cor (T263 P9), the way the pipeline does for a large core:
# tools/sdk_core_app.sh (the app from cores/c64vicx/app and the package alone), then tools/pack_large_cor.sh (bitstream, app, record 6).
#
#   cores/c64vicx/mono/pack.sh <trx64-sdk-x.y.z.tar.gz> <c64_basic.bit> [out dir]
#
# <c64_basic.bit> is the bitstream of mono/build.sh --bit (mono/work/designs/c64_basic/<build name>/c64_basic.bit). Default out dir: dist/.
# The link needs riscv32-unknown-elf-gcc. Where it is missing and TRX_BUILD_IMAGE names a container image that has it (the image of
# ci/build/Dockerfile: docker build --build-context codehash=ci -t <name> ci/build), the link runs in that image with docker; the pack
# itself is python3 only. --no-app packs the app already in <out dir>/app/.
# Name, short title and version come from mono/core.toml and app/desc.core.toml (T263 Q12 leaves the name open).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
APP=1
[ "${1:-}" != --no-app ] || { APP=0; shift; }
SDK="${1:?usage: pack.sh [--no-app] <trx64-sdk-x.y.z.tar.gz> <c64_basic.bit> [out dir]}"
BIT="${2:?the bitstream of mono/build.sh --bit}"
OUT="${3:-$ROOT/dist}"
[ -s "$SDK" ] && [ -s "$BIT" ] || { echo "pack.sh: no such file: $SDK or $BIT" >&2; exit 1; }
mkdir -p "$OUT/app"
OUT="$(cd "$OUT" && pwd)"
get() { TRX_CORE_DESC="$HERE/core.toml" python3 "$ROOT/tools/core_toml.py" get c64vicx "$1"; }
NAME="$(get name)"; VER="$(get version)"
SHORT="$(sed -n 's/^short_title = "\(.*\)".*/\1/p' "$HERE/../app/desc.core.toml")"
[ -n "$NAME" ] && [ -n "$VER" ] && [ -n "$SHORT" ] || { echo "pack.sh: name, version or short title missing" >&2; exit 1; }

if [ "$APP" = 1 ]; then
  if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
    bash "$ROOT/tools/sdk_core_app.sh" "$SDK" c64vicx "$OUT/app"
  elif [ -n "${TRX_BUILD_IMAGE:-}" ]; then
    # the repository, the package and the out dir are mounted; nothing is written into the repository
    sdkdir="$(cd "$(dirname "$SDK")" && pwd)"
    win() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }
    MSYS_NO_PATHCONV=1 docker run --rm -v "$(win "$ROOT"):/work:ro" -v "$(win "$sdkdir"):/sdk:ro" -v "$(win "$OUT/app"):/out" "$TRX_BUILD_IMAGE" \
      bash -c "git config --global --add safe.directory /work; bash /work/tools/sdk_core_app.sh /sdk/$(basename "$SDK") c64vicx /out"
  else
    echo "pack.sh: no riscv32-unknown-elf-gcc and no TRX_BUILD_IMAGE: the app cannot be linked" >&2; exit 1
  fi
fi
[ -s "$OUT/app/c64vicx.app" ] || { echo "pack.sh: no $OUT/app/c64vicx.app" >&2; exit 1; }
bash "$ROOT/tools/pack_large_cor.sh" --id c64vicx --name "$NAME" --short "$SHORT" --version "$VER" --bit "$BIT" \
  --app-bin "$OUT/app/c64vicx.app" --sizes "$HERE/../app/sdk.toml" --ops "$HERE/../app/ops.txt" \
  --bit-commit "$(sed -n 's/^commit *= *\(........\).*/\1/p' "$HERE/FROM")" --app-commit "$(git -C "$ROOT" rev-parse --short=8 HEAD)" --out "$OUT"
