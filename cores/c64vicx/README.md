# C64-vicx: the trx64 C64 with VIC-X, as a large core with its own app (T263)

Spec: `docs/specs/T263-c64-vicx-core.md`. This folder is the core in the SDK's shape: its descriptor, its own app linked
from the SDK package, and the scripts that build its bitstream and pack `c64vicx.cor`. It is not in the pipeline
(`mono/core.toml`: `pipeline = false`); the section "Gateware: an import, not a copy" says why.

Every statement below is marked **built** (made here, the output read), **run** (started on a board or in an emulator)
or **read** (taken from the code or a document, not tried). The section "On the board" has what was run.

## What is here

| File | What it is |
|---|---|
| `mono/core.toml` | The core's descriptor: id `c64vicx`, name "C64 with VIC-X (Ethernet)", large core, `pipeline = false`, the build variant |
| `mono/FROM` | The TRX64-Ultimate commit the C64 is taken from (T263 D7) |
| `mono/import.sh` | Exports that commit into `mono/work/` (ignored) and applies `mono/patches/` |
| `mono/patches/0001-vicx-port.patch` | VIC-X and its glue: bus, the VIC-II's pixel flags, VRAM in the DDR2, XRAM on the REU's memory, XRAM windows, the picture path, and stubs for the blocks that can be cut |
| `mono/patches/0002-sprite-sizes-switch.patch` | `TRX_VICX_SPR`: 64/16 or 128/32 sprites as a build switch |
| `mono/patches/0003-core-identity.patch` | The identity word reads `VICX`, not `TRX2` |
| `mono/patches/0004-eth-capability-switch.patch` | `TRX_ETH_CAP=0`: the Ethernet capability bit reads 0 in a build without the MAC (a switch, off by default) |
| `mono/variant.sh` | The variants `eth` (default) and `wifi`: cut list, bundle file name, suffix of name and version |
| `mono/build.sh` | Runs the flat build of `mono/work/designs/c64_basic`, `--variant` picks the cut list |
| `mono/pack.sh` | Links the app from an SDK package and packs `c64vicx.cor`, or with `--variant wifi` `c64vicx-wifi.cor` |
| `mono/reports/` | The Vivado runs' results and reports |
| `logo/` | The tile of the host's boot menu: `make_icon.py` draws `logo-32.png` and `icon.rgb565` (32 x 32), which `tools/pack_large_cor.sh` takes by itself; `make_icon.py wifi` draws the WiFi build's tile (`logo-wifi-32.png`, `icon-wifi.rgb565`: a radio fan in the corner), passed with `--icon` |
| `app/sdk.toml` | TOML B: what the app is linked from |
| `app/gateware.toml` | TOML A: the registers of the bitstream, identity `VICX` |
| `app/desc.core.toml`, `app/desc.toml` | The core's description (record 6 of the `.cor`): the descriptor's data, and the generated join with the menu |
| `app/cut_menu.py` | Makes `desc.toml` and `ops.txt` from TRX64-Ultimate's menu and operation list |
| `app/regen.sh` | Runs `cut_menu.py` for every variant from a TRX64-Ultimate clone |
| `app/variant/wifi/desc.toml` | The wifi variant's description (generated): what replaces `app/desc.toml` in its bundle |
| `app/lib/` | The library `c64vicx`, the core's code, and the UCI library; `app/lib/PROVENANCE.md` says where each file is from and what changed |

## The app (built)

The gateware is TRX64-Ultimate's `c64_basic`, so the app is that machine's: the `trx64u` base library of TRX64-Ultimate
at the commit of `mono/FROM`, without ring, monitor and online search (T263 D1, Q11 B), ported from base API 3.4 to 4.0
and linked through the TOML B. The menu is `trx64u`'s without the Timewarp and Monitor pages and without the rows of the
blocks this bitstream leaves out (streams, sampler, WiFi).

- **Built:** `tools/sdk_core_app.sh` with `trx64-sdk-0.6.0.tar.gz` (release `sdk-0.6.0-3624ec20` of the builds
  repository, sha256 `a9ccedcf...`) in the image of `ci/build/Dockerfile` (xPack GCC 11.3.0) links `c64vicx.app`:
  1,490,900 bytes, "link map checked". `tools/descrec.py compile` makes record 6 (59,550 bytes).
  `tools/pack_large_cor.sh` packs and `cor_pack.py check` reads the bundle back; every operation, state and binding
  the record names is in `app/ops.txt`. Heap: 7,995,392 bytes left behind the image.
- **Built, clean:** `tools/check_public_tree.py --files` over every file here; `tools/rtl_check.py lint-src app/lib`
  ("no literal I/O address in 33 file(s)").
- **Built, red:** `tools/toml_a_list.py check c64vicx`: 22 differences. The list compare does not follow `trx_io.v`'s
  page decode into `trx_sys.v`, `trx_engine.v` and `trx_dbg.v`; TRX64-Ultimate checked this TOML A with
  `rtl_check.py` instead (its U18 section 5). Step 4 of the matrix would be red for this core as it stands.
- **Not built:** tests (`app/tests`), an emulator profile (`app/ue2emu.toml`), a menu simulator run, the `ux-review`
  of the changed menu. `app/ops.txt` is TRX64-Ultimate's measured list minus the cut names, not a measurement of this app.
- **Run:** see "On the board". The menu's stop of the machine goes through the gate of `trx_sys.v` (`[freeze]` of the
  description), which the debugger cut does not touch.
- **Not there:** a VIC-X settings group and "VIC-X off" (T263 Q11). The gateware has no register that turns VIC-X off, so the
  app has nothing to switch; it needs a bit in the gateware first.

## The gateware

`mono/core.toml` names the variant: sprites 64/16, two reDIP SIDs, and the cut list
`engine streams sampler overlay cartmodels wifi dbg sockaud drvdbg`. `mono/reports/README.md` has every run.

- **Built:** `mono/build.sh` with that variant (Vivado 2026.2 on Windows) places, routes and writes a bitstream: 29,170 LUT
  (89.48 %), 71 of 75 block RAM tiles, worst setup slack +0.074 ns on the first placement pass, hold +0.025 ns, no unrouted
  net (`mono/reports/vicx_dbg/`).
- **Built:** `dbg` in place of `dbgslim` gives back 271 routed LUT (302 after synthesis) and no block RAM. The reduced
  debugger was there only because the trx64u application sets the CPU's address through it; this core's app does not
  (a load to an address starts with a typed SYS instead).
- **Built:** `mono/pack.sh` packs that bitstream and the app as `dist/c64vicx.cor` (3,341,932 bytes, kind `large`, id
  `c64vicx`, name "C64 with VIC-X (Ethernet)" since 2026-11-28 (the author: the WiFi build gets "(WiFi)", so the boot menu tells them apart), short `VICX`, version 0.1.0); `cor_pack.py check` reads it back.
- **Run:** host 0.2.1 starts the bundle, and the conformance tests pass on this bitstream (see "On the board").
- **Known gap:** `trx_io.v`'s CAPS byte is a constant and still names the debug and engine pages that are stubs here.
- **Not measured:** Vivado 2024.1, the pipeline's version.

## The WiFi variant

One tree builds two bundles (`mono/variant.sh`): `eth`, the default and everything above, and `wifi`: the WiFi module in, the
Ethernet MAC out. Nothing of this section has been on a board.

    cores/c64vicx/mono/build.sh build_vicx_wifi --variant wifi --bit
    cores/c64vicx/mono/pack.sh --variant wifi <trx64-sdk-0.6.0.tar.gz> cores/c64vicx/mono/work/designs/c64_basic/build_vicx_wifi/c64_basic.bit

What a variant changes, and what it does not:

| | `eth` | `wifi` |
|---|---|---|
| Cut list (`TRX_CUT`) | `... wifi dbg sockaud drvdbg` | `... eth dbg sockaud drvdbg` |
| Bundle | `c64vicx.cor` | `c64vicx-wifi.cor` |
| Name, version | "C64 with VIC-X (Ethernet)", 0.1.0 | "C64 with VIC-X (WiFi)", 0.1.0-wifi |
| Tile | `logo/icon.rgb565` | `logo/icon-wifi.rgb565` |
| Description | `app/desc.toml` | `app/variant/wifi/desc.toml` |
| Core id, folder on the medium, settings store | `c64vicx`, `c64vicx`, "C64 VIC-X Settings" | the same |
| App image, `app/ops.txt`, `app/lib/setlists.h` | | the same files |

- **Built:** the bitstream places and routes with timing met on the third placement pass (ExtraNetDelay_high; the first two fail
  with -0.389 ns and -0.706 ns): 29,029 LUT (89.05 %; `mono/reports/vicx_wifi/utilization.rpt`, "Slice LUTs"), 70.5 of 75 block
  RAM tiles ("Block RAM Tile"), worst setup slack +0.110 ns and hold +0.044 ns (`mono/reports/vicx_wifi/timing_summary.txt`), no
  unrouted net (`mono/reports/vicx_wifi/steps.txt`).
- **Built:** `mono/pack.sh --variant wifi` packs `dist/c64vicx-wifi.cor`: 3,357,491 bytes, kind `large`, id `c64vicx`, name
  "C64 with VIC-X (WiFi)", short `VICX`, version 0.1.0-wifi, the WiFi tile; `cor_pack.py check` reads it back. Its record 6 is 57,509
  bytes. The app in it is byte for byte the Ethernet bundle's (1,490,900 bytes, the same sha256).
- **Built:** `app/regen.sh` makes `app/desc.toml` and `app/ops.txt` again without a changed byte, and the wifi description beside
  them. That description has the three Wi-Fi rows of TRX64-Ultimate's menu (status, network, address) in place of the two Ethernet
  rows, and no group "Ethernet" (DHCP and the static address of the wired interface).
- **Read:** the name is in the description as well as in the manifest because the application starts the machine only when the
  two are equal (`coreapp/src/start.cc`, `bundle_names`; this description has no `core_id`, so the name decides).
- **Read:** the WiFi needs nothing from this core's menu. The network and its password are the host's WiFi page; the address
  settings are the host's too, read by the base at its start (`coreapp/src/hostwifi.cc`); the row "WiFi" on the System page
  (`coreapp/src/menutree.cc`) switches the radio.
- **Read, and why the Ethernet capability bit stays set:** `TRX_CUT eth` alone leaves CAPAB_ETH_RMII at 1, so the application
  makes its Ethernet interface on a MAC that is a stub: it never sends or receives. Patch 0004 can set the bit to 0
  (`build.sh --eth-cap 0`), and then Gideon's RMII driver makes no interface (`rmii_interface.cc`). This build does not, because
  the "Ethernet Settings" store goes with the interface and the base's `net.fx` returns when that store is missing
  (`coreapp/src/netops.cc`, `fx_net`): the host name, the network password, the services' switches and the time settings would
  not reach the stack, and `netsvc_apply` (the REST password and switch, the ident service, the DMA service on TCP 64, syslog)
  would not run. That is a matter for the SDK's base; with it changed, `--eth-cap 0` is the cleaner build.
- **Read, a consequence:** the PHY's management lines are outside the cut MAC, so with a cable in the socket the application sees
  a link, brings the wired interface up and asks for an address it can never get. Use this build without an Ethernet cable.
- **Not run:** everything on a board: the start from the host, WiFi itself (no VIC-X build has had it tested), the menu's Network
  page with the group "WiFi" first, the settings.
- **Not known, the shared folder:** both bundles use the folder `c64vicx`, so the ROM files and the UI token are one set. The
  settings file is shared too, and the wifi menu has five keys fewer ("Use DHCP" and the four static values). Whether a save from
  the wifi bundle keeps or drops the Ethernet bundle's values of those keys is not read to the end and not tried; the worst case
  is that they are back at their defaults. Whether the host's boot menu is content with two bundles of one id is not tried either
  (it showed three bundles of one name on 2026-11-28). If either turns out badly, the cure is a folder and store of its own in
  `app/variant/wifi/desc.toml`, at the price of a second set of ROM files.

## On the board (run, 2026-11-28)

`dist/c64vicx.cor` of the build above (sha256 `b84d35eb...687741`), copied to `/SD/cores/c64vicx.cor`, the four ROM files in
`/SD/cores/c64vicx/roms/`, added in the host's F3 browser and started from the boot menu. Host 0.2.1.

- **Run:** the host starts the bundle; the app answers `/v1/info` as "C64 with VIC-X", app `0.2.1-dev+3624ec20`, 166 operations
  and 122 states (the library registered). The ROMs load and the C64 is at BASIC's `READY.`.
- **Run:** the menu stops the machine with the debugger cut (`dbg`): the jiffy clock at `$A0` counts 62 in a second with the menu
  closed, 0 with it open, 61 after it closes. No `dbgslim` build is needed for that.
- **Run:** the VIC-X conformance tests (`run_vicx_tests.py` of the port's repository): 34 of 35 pass. t27_windows and t28_dma
  pass with the REU on and 16 MB (they fail with the defaults, REU off and 2 MB: XRAM is the REU's memory). t02_stock_unlock
  fails with 02 as in every build so far: it is the test for VIC-X switched off, and this build has no switch.
- **Run:** the nine VIC-X demos, each started from its REU image and PRG (`run_demo.py`) and looked at on the HDMI picture by
  the core's author; the frame rate is the demo's own readout.

  | Demo | Result |
  |---|---|
  | `parallax` | looks right, FPS 50 |
  | `bullets` | looks right, 64 sprites. A bullet goes at the top and left edge when its corner reaches 0: the demo's bounds test (`0 <= x < 328`, `0 <= y < 208`), not VIC-X |
  | `bigworld` | looks right, FPS 50, with its music: the two SIDs sound |
  | `gallery` | looks right, FPS 50 |
  | `wide` | looks right, FPS 50 |
  | `sixteen` | looks right |
  | `blitter` | runs, FPS 32 in the expand scene (that scene is at half rate on the MiSTer too). Garbage in the bottom rows for a moment when the lists scene starts: the demo writes its lists into rows 184-199 before it turns the split on that hides them |
  | `desktop` | runs with a joystick in port 2. No mouse: the trx64 C64 has no 1351 or paddle path (POTX/POTY read `$FF`) |
  | `timewarrior` | looks right (16 MB REU image) |

- **Run:** the menu opened from the keyboard stops the machine too (the state read "Frozen" while it was open).
- **Run:** a real 1541 on the IEC port, the built-in drive moved to device 9 in the menu: a commercial game loads from
  device 8 and runs (seen by the core's author).
- **Run:** the built-in drive on device 9 with the real 1541 on 8: a blank D64 made by the app (`drive.create`) and mounted
  (`drive.mount`), `SAVE"T9",9`, `NEW`, `LOAD"T9",9`, `RUN` prints the program's line, and `LOAD"$",9` lists the disk's name,
  `T9` and 663 blocks free (typed through the keyboard buffer over REST, the screen read from memory).
- **Run, refused:** an Epyx FastLoad cartridge image: "Cartridge type 10 is not supported". Not this build: type 10 is in the
  SDK's cartridge library's list of types it does not have (`coreapp/cores/c64_cart.cc`, `unsupported`), for every C64 core.
- **Seen:** the System page shows a "WiFi" row ("No module") although this bitstream has no WiFi. The row is a fixed entry of
  the SDK's base (`coreapp/src/menutree.cc` adds it for every core); a description cannot take it out.
- **Seen:** `c64.type_script` resets the machine before it types, and takes 10 keys at most.
- **Not run:** a cartridge the library does have, the menu's pages one by one, a save of the settings.
- **Seen on the way, not this core's:** coreapp's crash guard keeps one counter for all cores (`lib_attempt` in the host's
  `boot.cfg`) and clears it only when a start finishes. A start that stops at missing ROM files leaves it set; the next start
  of a C64 core then skips its libraries, has no `c64.put_basic`, stops at the ROM files too and leaves it set again. It had to be
  cleared by hand in the file.

## Decided (the core's author, 2026-11-28)

- **A self-managed core.** The bundle is built and released by its author, not by the pipeline (the maintainer on issue 149:
  "You can manage the core yourself also"). The gateware stays the import described below.
- **VIC-X BASIC comes later, installed by the app.** Once VIC-X BASIC exists (and the v2 hardware work is finished), the core's
  app gets a menu entry that writes the image to `$C000` and sets BASIC's vectors, from a file in the core's folder: no change
  to the bitstream. The built-in install of the VIC-X spec (`$42` to `$D06F`) is v2 hardware and not planned for this build.

## Gateware: an import, not a copy

T263 D3 and D7 describe a copy: the core's own host files as `cores/c64scpu/mono/host`, and `c64_basic` at a pinned
commit. This folder keeps the C64 as an import (a pinned commit of TRX64-Ultimate plus four patches) for now, because:

- **The size of a copy.** `c64_basic` at the pinned commit reads 644 files of `cores/`, `designs/`, `vendor/` and
  `constraints/` of TRX64-Ultimate. `cores/c64scpu/mono` copies only the host files (64) because its C64 is this
  repository's `cores/c64u` and `vendor/icepi`; the trx64 C64 with ring-era `trx_io`, `trx_sys` and `dma_win` is not in
  this repository in any form (T263 1.3.2), so a copy brings all of it.
- **What cannot be checked here.** A copy has to build with `mono/build_mono.tcl` in the `vivado-env` container
  (Vivado 2024.1) against this repository's `vendor/gideon` and `vendor/icepi`, whose versions differ from
  TRX64-Ultimate's. This machine has Vivado 2026.2 and no such container; a copy made here would be untested in the flow
  it is made for.
- **The clean-room rule.** The imported tree holds Gideon's VHDL as files nobody here opens; copying it in by hand means
  choosing files out of it.
- **Renewal.** A later trx64 fix arrives by changing `mono/FROM` and applying the patches again.

The price: no pipeline stage can build the bitstream (no `mono/build_mono.tcl`, no `mono/host`), there is no cache key,
and `tools/toml_a_list.py` reads the RTL only where `mono/import.sh` has run. Becoming a copy is the step that puts the
core into the matrix; it is the maintainer's flow and wants his decision on which tree the standard blocks come from.

## To repeat

    cores/c64vicx/mono/import.sh <a TRX64-Ultimate clone>
    cores/c64vicx/mono/build.sh build_vicx --bit
    cores/c64vicx/mono/pack.sh <trx64-sdk-0.6.0.tar.gz> cores/c64vicx/mono/work/designs/c64_basic/build_vicx/c64_basic.bit

The WiFi bundle is the same three steps with `--variant wifi` in `build.sh` and `pack.sh` (section "The WiFi variant").
`build.sh` runs the copy's own `run_vivado.sh` (Vivado on Windows; `$VIVADO`, `$THREADS`, `$TRX_CACHE`). Two builds at
the same time need a cache folder each. `pack.sh` needs `python3`, and `riscv32-unknown-elf-gcc` or `TRX_BUILD_IMAGE`.
The bundle goes to `<medium>/cores/c64vicx.cor`; the ROMs the person supplies go to `<medium>/cores/c64vicx/roms/`.
