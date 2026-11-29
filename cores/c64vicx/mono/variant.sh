# SPDX-License-Identifier: GPL-3.0-or-later
# The variants of the C64-vicx core: ONE source tree, two bundles. Sourced by build.sh and pack.sh; ../app/regen.sh reads it too.
# A variant is: the blocks its bitstream leaves out (TRX_CUT of the copy's build.tcl), what its bundle is called, and the folder
# ../app/variant/<name>/ whose files replace the same names of ../app/ when its app is linked and packed (none for eth).
#
#   eth   (default) the Ethernet port, no WiFi: the WiFi module's UART is cut. Bundle c64vicx.cor, the name and version of core.toml.
#   wifi  the WiFi module, no Ethernet: the Ethernet MAC is cut. Bundle c64vicx-wifi.cor.
#
# Both carry the core id c64vicx. The core's folder on the medium is the bundle's file name without .cor (the base makes it from the
# path of the .cor, not from the description): cores/c64vicx/ and cores/c64vicx-wifi/, each with its own ROM files, settings and token.
# The eth variant's name is that of core.toml and ../app/desc.core.toml. Another variant's name stands here and nowhere else (V_NAME):
# pack.sh writes it into the manifest and ../app/regen.sh into the variant's description; the two must be equal or the application
# does not start the machine. V_ICON is the variant's tile of the host's boot menu (../logo/).
vicx_variant() {
  V_COMMON="engine streams sampler overlay cartmodels"
  case "$1" in
    eth)  V_CUT="$V_COMMON wifi dbg sockaud drvdbg"; V_FILE="c64vicx";      V_NAME="";                      V_ICON="icon.rgb565";      V_VER_SUFFIX="" ;;
    wifi) V_CUT="$V_COMMON eth dbg sockaud drvdbg";  V_FILE="c64vicx-wifi"; V_NAME="C64 with VIC-X (WiFi)"; V_ICON="icon-wifi.rgb565"; V_VER_SUFFIX="-wifi" ;;
    *) echo "unknown variant '$1': eth or wifi" >&2; return 2 ;;
  esac
}
