#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Make the generated descriptions of the C64-vicx core again, for every variant of ../mono/variant.sh, from TRX64-Ultimate's menu and
# operation list at the commit of ../mono/FROM:
#   cores/c64vicx/app/regen.sh <path of a TRX64-Ultimate clone that has the commit>
# Writes desc.toml and ops.txt (the eth variant, the default) and variant/wifi/desc.toml. A variant's folder holds only the files that
# differ from the default: the operation list is the same for both (cut_menu.py), and lib/setlists.h of the default menu holds every
# choice setting of the wifi menu too (one more, "Use DHCP", which the library then reads as its default), so both bundles carry one app.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${1:?path of a TRX64-Ultimate clone}"
COMMIT="$(sed -n 's/^commit *= *//p' "$HERE/../mono/FROM")"
. "$HERE/../mono/variant.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
git -C "$SRC" show "$COMMIT:software/trx64u/base/menu.toml" > "$T/menu.toml"
git -C "$SRC" show "$COMMIT:software/trx64u/base/ops_trx64u.txt" > "$T/ops.txt"
cd "$HERE"
python3 cut_menu.py desc "$T/menu.toml" desc.core.toml > desc.toml
python3 cut_menu.py ops "$T/ops.txt" > ops.txt
for v in wifi; do
  vicx_variant "$v"
  mkdir -p "variant/$v"
  python3 cut_menu.py --variant "$v" --name-suffix "$V_NAME_SUFFIX" desc "$T/menu.toml" desc.core.toml > "variant/$v/desc.toml"
done
echo "regen.sh: desc.toml, ops.txt, variant/wifi/desc.toml from $COMMIT"
