#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Link the C64-vicx core's own app from the SDK package and pack c64vicx.cor (T263 P9), the way the pipeline does for a large core:
# tools/sdk_core_app.sh (the app from cores/c64vicx/app and the package alone), then tools/pack_large_cor.sh (bitstream, app, record 6).
#
#   cores/c64vicx/mono/pack.sh [--variant eth|wifi] [--no-app] <trx64-sdk-x.y.z.tar.gz> <c64_basic.bit> [out dir]
#
# --variant (mono/variant.sh; default eth) says which bundle: eth packs c64vicx.cor, wifi packs c64vicx-wifi.cor from the bitstream of
# mono/build.sh --variant wifi. The app is the same image for both; a variant's bundle differs in its bitstream, its name and version
# and its tile (mono/variant.sh) and its description (app/variant/<name>/desc.toml, made by app/regen.sh). The core id is c64vicx for both; the
# core's folder on the medium follows the bundle's file name (cores/c64vicx/, cores/c64vicx-wifi/).
# <c64_basic.bit> is the bitstream of mono/build.sh --bit (mono/work/designs/c64_basic/<build name>/c64_basic.bit). Default out dir: dist/.
# The link needs riscv32-unknown-elf-gcc. Where it is missing and TRX_BUILD_IMAGE names a container image that has it (the image of
# ci/build/Dockerfile: docker build --build-context codehash=ci -t <name> ci/build), the link runs in that image with docker; the pack
# itself is python3 only. --no-app packs the app already in <out dir>/app/.
# Name, short title and version come from mono/core.toml and app/desc.core.toml (T263 Q12 leaves the name open).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
. "$HERE/variant.sh"
APP=1 VARIANT=eth
while :; do
  case "${1:-}" in
    --no-app) APP=0; shift;;
    --variant) VARIANT="${2:?variant}"; shift 2;;
    *) break;;
  esac
done
vicx_variant "$VARIANT"
SDK="${1:?usage: pack.sh [--variant eth|wifi] [--no-app] <trx64-sdk-x.y.z.tar.gz> <c64_basic.bit> [out dir]}"
BIT="${2:?the bitstream of mono/build.sh --bit}"
OUT="${3:-$ROOT/dist}"
[ -s "$SDK" ] && [ -s "$BIT" ] || { echo "pack.sh: no such file: $SDK or $BIT" >&2; exit 1; }
mkdir -p "$OUT/app"
OUT="$(cd "$OUT" && pwd)"
get() { TRX_CORE_DESC="$HERE/core.toml" python3 "$ROOT/tools/core_toml.py" get c64vicx "$1"; }
NAME="${V_NAME:-$(get name)}"; VER="$(get version)$V_VER_SUFFIX"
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
BITC="$(sed -n 's/^commit *= *\(........\).*/\1/p' "$HERE/FROM")"; APPC="$(git -C "$ROOT" rev-parse --short=8 HEAD)"
DESC="$HERE/../app/variant/$VARIANT/desc.toml"
if [ ! -f "$DESC" ]; then
  # the default variant: the pipeline's packer, which takes the description app/desc.toml and the icon by itself
  bash "$ROOT/tools/pack_large_cor.sh" --id c64vicx --name "$NAME" --short "$SHORT" --version "$VER" --bit "$BIT" \
    --app-bin "$OUT/app/c64vicx.app" --sizes "$HERE/../app/sdk.toml" --ops "$HERE/../app/ops.txt" \
    --bit-commit "$BITC" --app-commit "$APPC" --out "$OUT"
else
  # a variant with a description of its own: tools/pack_large_cor.sh always takes app/desc.toml and writes <id>.cor, so this is its call
  # of cor_pack.py with the variant's description and file name (the same records otherwise; core.toml names no heap and no files to install)
  grep -q "^name = \"$NAME\"" "$DESC" || { echo "pack.sh: $DESC does not name \"$NAME\": run app/regen.sh" >&2; exit 1; }
  ICON="$HERE/../logo/$V_ICON"
  args=(--id c64vicx --name "$NAME" --short "$SHORT" --version "$VER" --bit "$BIT" --app "$OUT/app/c64vicx.app" --desc "$DESC"
        --sizes "$HERE/../app/sdk.toml" --ops "$HERE/../app/ops.txt" --bit-commit "$BITC" --app-commit "$APPC")
  [ "$(wc -c < "$ICON" 2>/dev/null | tr -d ' ')" != 2048 ] || args+=(--icon "$ICON")
  python3 "$ROOT/tools/cor_pack.py" pack-large -o "$OUT/$V_FILE.cor" "${args[@]}"
  python3 "$ROOT/tools/cor_pack.py" check "$OUT/$V_FILE.cor" > /dev/null
  ls -l "$OUT/$V_FILE.cor"
  shasum -a 256 "$OUT/$V_FILE.cor" 2>/dev/null || sha256sum "$OUT/$V_FILE.cor"
fi
