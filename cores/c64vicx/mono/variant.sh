# SPDX-License-Identifier: GPL-3.0-or-later
# The variants of the C64-vicx core: ONE source tree, two bundles. Sourced by build.sh and pack.sh; ../app/regen.sh reads it too.
# A variant is: the blocks its bitstream leaves out (TRX_CUT of the copy's build.tcl), what its bundle is called, and the folder
# ../app/variant/<name>/ whose files replace the same names of ../app/ when its app is linked and packed (none for eth).
#
#   eth   (default) the Ethernet port, no WiFi: the WiFi module's UART is cut. Bundle c64vicx.cor, the name and version of core.toml.
#   wifi  the WiFi module, no Ethernet: the Ethernet MAC is cut. Bundle c64vicx-wifi.cor.
#
# Both carry the core id c64vicx and the folder c64vicx, so the ROM files and the settings on the medium are one set for both.
# The variant's part of the name stands here and nowhere else: pack.sh and ../app/regen.sh append V_NAME_SUFFIX to the name of
# core.toml and of ../app/desc.core.toml.
vicx_variant() {
  V_COMMON="engine streams sampler overlay cartmodels"
  case "$1" in
    eth)  V_CUT="$V_COMMON wifi dbg sockaud drvdbg"; V_FILE="c64vicx";      V_NAME_SUFFIX="";        V_VER_SUFFIX="" ;;
    wifi) V_CUT="$V_COMMON eth dbg sockaud drvdbg";  V_FILE="c64vicx-wifi"; V_NAME_SUFFIX=" (WiFi)"; V_VER_SUFFIX="-wifi" ;;
    *) echo "unknown variant '$1': eth or wifi" >&2; return 2 ;;
  esac
}
