#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build the C64-vicx core (T263) flat, in mono/work/ (make it first with mono/import.sh).
#
#   cores/c64vicx/mono/build.sh <build name> [--sprites 64/16|128/32] [--cut "<TRX_CUT tokens>"] [--sid redip8|redip2] [--bit]
#
# Defaults are the variant of mono/core.toml: sprites 64/16, two reDIP SIDs, and the cut list that places and routes on the 50T (the ring's
# engine, the debugger and the drive debugger of T263 D1; streams and sampler of D2; and the menu overlay, the cartridge model's EEPROM and
# flash, the WiFi module's UART and the SID sockets' audio). The JTAG debug master is off unless TRX_FEATURES=jtag. T263's own list
# (--cut "engine dbg drvdbg streams sampler", with either sprite size) does not place: mono/reports/README.md.
# No bitstream unless --bit. A bitstream without trx_dbg is for the core's own app (mono/pack.sh); the trx64u application needs at least
# dbgslim in place of dbg.
# Two builds at the same time need a cache folder each ($TRX_CACHE): they would both generate the same IP into it.
# Vivado: $VIVADO (default the path in work/designs/c64_basic/run_vivado.sh), threads $THREADS (default 8).
# Output: work/designs/c64_basic/<build name>/ (utilization*.rpt, timing.rpt), log <build name>.out beside it.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
D="$HERE/work/designs/c64_basic"
[ -f "$D/build.tcl" ] || { echo "no work copy: run mono/import.sh first" >&2; exit 2; }
NAME="${1:?build name}"; shift
SPR="64/16" CUT="engine streams sampler overlay cartmodels wifi dbg sockaud drvdbg" SID="redip2" BIT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --sprites) SPR="$2"; shift 2;;
    --cut) CUT="$2"; shift 2;;
    --sid) SID="$2"; shift 2;;
    --bit) BIT=1; shift;;
    *) echo "unknown option $1" >&2; exit 2;;
  esac
done
args=("TRX_CUT=$CUT" "TRX_SID=$SID" "TRX_VICX_SPR=$SPR" "TRX_CACHE=${TRX_CACHE:-$HERE/work/.cache}")
[ "$BIT" = 1 ] || args+=("TRX_NOBIT=1")
echo "c64vicx: $NAME  sprites $SPR  cut {$CUT}  SID $SID  bitstream $BIT"
sh "$D/run_vivado.sh" "$NAME" "${args[@]}"
