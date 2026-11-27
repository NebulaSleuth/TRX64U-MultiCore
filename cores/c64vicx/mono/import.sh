#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Make mono/work/: TRX64-Ultimate at the commit of mono/FROM with mono/patches/*.patch applied in order.
#   cores/c64vicx/mono/import.sh <path of a TRX64-Ultimate clone that has the commit>
# An existing work/ is replaced, except its Vivado output (designs/c64_basic/build_*), which is kept.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${1:?path of a TRX64-Ultimate clone}"
COMMIT="$(sed -n 's/^commit *= *//p' "$HERE/FROM")"
git -C "$SRC" cat-file -e "$COMMIT^{commit}" || { echo "$SRC has no commit $COMMIT" >&2; exit 1; }
W="$HERE/work"
KEEP="$HERE/.keep_builds"
rm -rf "$KEEP"
if [ -d "$W/designs/c64_basic" ]; then
  mkdir -p "$KEEP"
  for d in "$W"/designs/c64_basic/build_*; do [ -e "$d" ] && mv "$d" "$KEEP/"; done
fi
rm -rf "$W"; mkdir -p "$W"
git -C "$SRC" archive "$COMMIT" cores designs vendor tools/vivado_lib.tcl constraints | tar -x -C "$W"
for p in "$HERE"/patches/*.patch; do
  echo "apply $(basename "$p")"
  # inside this repository git apply would skip, without a word, every path outside the current folder: hide the repository from it
  (cd "$W" && GIT_CEILING_DIRECTORIES="$HERE" git apply --whitespace=nowarn "$p")
done
if [ -d "$KEEP" ]; then mv "$KEEP"/* "$W/designs/c64_basic/" 2>/dev/null || true; rm -rf "$KEEP"; fi
echo "$COMMIT" > "$W/IMPORTED"
echo "work/ is TRX64-Ultimate $COMMIT plus $(ls "$HERE"/patches/*.patch | wc -l) patch(es)"
