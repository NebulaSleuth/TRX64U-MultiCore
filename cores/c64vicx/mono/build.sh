#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build the C64-vicx investigation core (T263) flat, in mono/work/ (make it first with mono/import.sh).
#
#   cores/c64vicx/mono/build.sh <build name> [--sprites 64/16|128/32] [--cut "<TRX_CUT tokens>"] [--sid redip8|redip2] [--bit]
#
# Defaults are T263's own list for the 50T: D1 (no ring, no debugger, no drive debugger) and the levers of D2 that the
# copy has a switch for (UDP streams, sampler, two SIDs; the JTAG debug master is off unless TRX_FEATURES=jtag), with the
# full VIC-X (128 table entries, 32 sprites on a line). Turbo, the fourth lever, has no switch in the copy and stays in.
# No bitstream unless --bit: the trx64u application cannot drive a build without trx_dbg (its menu pauses the machine
# through it), so a bitstream is of use only with the core's own app.
# Two builds at the same time need a cache folder each ($TRX_CACHE): they would both generate the same IP into it.
# Vivado: $VIVADO (default the path in work/designs/c64_basic/run_vivado.sh), threads $THREADS (default 8).
# Output: work/designs/c64_basic/<build name>/ (utilization*.rpt, timing.rpt), log <build name>.out beside it.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
D="$HERE/work/designs/c64_basic"
[ -f "$D/build.tcl" ] || { echo "no work copy: run mono/import.sh first" >&2; exit 2; }
NAME="${1:?build name}"; shift
SPR="128/32" CUT="engine dbg drvdbg streams sampler" SID="redip2" BIT=0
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
