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
| `mono/patches/0005-vicx-fractions-turbo-sprites.patch` | VIC-X `main` f563f40 (start fractions for the scaled copy, CAP_BLIT `$5F`; the reset-during-fetch fix; the sprite collision list when the window ends the frame), and TRX64-VIC-X's turbo fix (PR #2): with turbo on, `$D040-$D06F` are bus cycles and VIC-X is strobed once per access (`TRX_VICX`) |
| `mono/patches/0006-port-wait-reu-guard-dma-fault.patch` | VIC-X's branch `dma-fault` at fcd7ff7 (its pull requests 18 and 19: `port_rdy`, four write-queue entries kept for the CPU, the blitter's pause for a waiting port fetch, the DMA fault bit and protected lists, CAP_BLIT `$DF`), and TRX64-VIC-X's port-read wait and REU guard (its pull requests 3 and 4) |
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
Ethernet MAC out. "On the board" below has what was run.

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
| Core id | `c64vicx` | the same |
| Folder on the medium (ROM files, settings, token) | `cores/c64vicx/` | `cores/c64vicx-wifi/` |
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
- **Run, and not as first written here:** the two bundles do not share a folder. The base makes the core's folder from the path
  of the `.cor` (`coreapp/src/corefolder.cc`), not from the description's `folder`: the WiFi bundle reads its ROM files from
  `cores/c64vicx-wifi/roms/` and keeps its own settings (`c64vicx-wifi.cfg`) and its own token there. So each bundle wants its own
  set of ROM files, and neither touches the other's settings.

### On the board (run, 2026-11-28)

`dist/c64vicx-wifi.cor` of the build above (sha256 `0c862b7e...4475610`), copied to `/SD/cores/c64vicx-wifi.cor` over FTP while the
host was on WiFi, added in the host's F3 browser by the core's author and started with the host's `/v1/boot`. Host 0.2.1, no
Ethernet cable, the ROM files in `/SD/cores/c64vicx-wifi/roms/`. Everything below went over WiFi.

- **Run:** the host lists "C64 with VIC-X (Ethernet)" and "C64 with VIC-X (WiFi)" side by side, both with the id `c64vicx`, and
  starts the WiFi one: "Reading the settings", "ROM files, then the core", then the app answers `/v1/info` as
  "C64 with VIC-X (WiFi)", app `0.2.1-dev+3624ec20`, 166 operations and 122 states. The C64 is at BASIC's `READY.`.
- **Run:** the WiFi is up under the core at the address the host had: `wifi.state` "Link up", `wifi.onoff` "On", a network name
  and an address in `wifi.ssid` and `wifi.ip`. The REST service, the UI service's grant and FTP answer.
- **Run:** the wired interface is there without a link, as read above: `net.eth_status` "No link", `net.eth_ip` "-".
- **Run (2026-11-29):** version 0.1.1, the same bitstream with the app linked from SDK 0.6.2 (base 4.1, source 64bc8486), started
  from host 0.2.1: "C64 with VIC-X (Ethernet)", 167 operations, BASIC READY, the saved settings read (REU 16 MB, NTSC),
  `/v1/info` valid JSON with the Ultimate-format members, and the same 32 of 33 conformance tests pass. The link from SDK 0.6.1
  ran the same way, but its `/v1/info` was not valid JSON (upstream's fix is 0.6.2). The only source change for base 4.1: the
  Input tab's task is named "Map buttons, port 2" (`cut_menu.py`, T273 D4). Not run on 0.1.1: the WiFi bundle, a demo, host 0.3.0.
- **Run:** the VIC-X conformance tests, 33 programs: 30 pass with the defaults, 32 with the REU on and 16 MB (t27_windows and
  t28_dma need it, as on the Ethernet build). t02_stock_unlock fails with 02 as in every build: no "VIC-X off" switch. One request
  of the first run got no answer in time and was repeated; an earlier run of the unchanged test script stopped at such a timeout.
- **Seen:** the two REU settings set over REST were written to the bundle's settings file.
- **Run (2026-11-29):** the nine VIC-X demos, each started over WiFi from its REU image and PRG, the REU on with 16 MB, no
  cartridge. Every REU image loads, every PRG starts and the machine stays "Running"; no request timed out. The demos' own
  readouts, read from screen memory, are the Ethernet bundle's: `parallax` FPS 50 with a counting score, `bullets` 64 sprites
  with a counting hit count, `bigworld` FPS 50, `wide` FPS 50, `blitter` FPS 32 in the expand scene. `gallery`, `sixteen`,
  `desktop` and `timewarrior` have no text to read. The HDMI picture was not judged from here.
- **Run (2026-11-29), by the core's author:** a real drive on the IEC port loads a game. Action Replay 6 (`.crt`) attached: its
  fastload loads that game from the real drive, and the game runs.
- **Run (2026-11-29), a fault not explained:** Action Replay 5 (`.crt`) attached, its fastload on, the same game from the same
  real disk: the game's 89-block file stops after 27 blocks with the status "end of file" and no error. Read from the C64's
  memory against a D64 of the disk: the 27 blocks of tracks 17 and 16 are right to the byte, the first block of track 15 never
  arrives, and the two shorter files of the disk are whole. Tried once. Not tried: a second load, another long file, the D64 in
  the built-in drive, the Ethernet bundle. So it is open whether this is the core's IEC timing, that cartridge image or the disk.
- **Not run:** the menu on the screen (the Network page with the group "WiFi"), the settings of the Services group and what
  `net.fx` does with them, a long transfer, the radio's switch, a start with an Ethernet cable in the socket.

## On the board: the Ethernet bundle (run, 2026-11-28)

`dist/c64vicx.cor` of the build above (sha256 `b84d35eb...687741`), copied to `/SD/cores/c64vicx.cor`, the four ROM files in
`/SD/cores/c64vicx/roms/`, added in the host's F3 browser and started from the boot menu. Host 0.2.1.

- **Run:** the host starts the bundle; the app answers `/v1/info` as "C64 with VIC-X", app `0.2.1-dev+3624ec20`, 166 operations
  and 122 states (the library registered). The ROMs load and the C64 is at BASIC's `READY.`.
- **Run:** the menu stops the machine with the debugger cut (`dbg`): the jiffy clock at `$A0` counts 62 in a second with the menu
  closed, 0 with it open, 61 after it closes. No `dbgslim` build is needed for that.
- **Run:** the VIC-X conformance tests (`run_vicx_tests.py` of the port's repository): 32 of the 33 it runs pass (t06_reset and t09_snapshot of the 35 need the emulator's monitor and are not in its list). t27_windows and t28_dma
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

- **Run:** the same nine demos in NTSC ("System Mode" set to NTSC over REST, live, not saved; the KERNAL's flag `$02A6` read 0),
  bundle "C64 with VIC-X (Ethernet)", each looked at by the core's author: all nine look right. Readouts: `parallax`, `wide` and
  `bigworld` FPS 60; `blitter` FPS 30 in its expand scene (half rate, as in PAL); `bullets` counts hits with 64 sprites;
  `timewarrior` with sound; `desktop` with the joystick.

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

## Version 0.1.2 (2026-12-03)

- **Built:** `mono/patches/0005-vicx-fractions-turbo-sprites.patch` on the same import: VIC-X's three files are VIC-X `main`
  f563f40 (0.1.1 had b3de072), so the scaled copy's start fractions (CAP_BLIT `$5F`), the reset-during-fetch fix and the sprite
  collision list at the frame's end come in; and TRX64-VIC-X's turbo fix (its PR #2): with turbo on, `$D040-$D06F` are bus cycles
  and VIC-X is strobed once per access. `build.tcl` now defines `TRX_VICX`, which turns the turbo side on (`c64_top.v` `VX_TURBO`).
  Eth 29,331 LUT, 71 tiles, WNS +0.080 ns; WiFi 29,214 LUT, 70.5 tiles, WNS +0.261 ns (`mono/reports/README.md`). Packed with
  SDK 0.6.2 as 0.1.2 and 0.1.2-wifi.
- **Run, Ethernet bundle (C64U, host 0.2.1):** the conformance tests of VIC-X `main`: 32 of 33 with the REU on and 16 MB
  (t02 as always; t27 and t28 need the REU, as on 0.1.1), t36_fraction included. With Turbo Control "U64 Turbo Registers" and
  the turbo PR's test sets (`$D031` = `$0F` and `$8F`, built 2026-12-01): t01 (check 9), t02 and t27 fail as the turbo PR
  documents; t04 fails at check `$16` (CAP_BLIT bits 5-7 read 0), which those older binaries ask and bit 6 now breaks; the
  same t04 at 1 MHz from `main` passes. A probe under turbo read every register write back. The TRX64-VIC-X 0.1.2 build gave
  the same results.
- **Not run:** the WiFi bundle on the board, the demos, the turbo sim bench with VIC-X (`sim/turbo`, PR #2 ran it on the same
  `c64_turbo.v`), turbo test sets rebuilt from `main`.

## Version 0.1.3 (2026-12-14)

Four faults found with a game on the board, and two additions to VIC-X. `mono/reports/README.md` has the builds.

- **Built:** `mono/patches/0006-port-wait-reu-guard-dma-fault.patch` on the same import.
  - *An REU transfer in turbo could move one byte too many.* The turbo engine's bus cycle ends only at a PHI2 fall with RDY; a
    write to `$DF01` in the cycle BA goes low stayed on the bus through the badline and the transfer, and the REU took it again
    when the transfer ended. `c64_top.v` hides such an access from the REU until the stage lets go of it (`reu_wheld`). `c64_reu.v`
    and the stage are TRX64-Ultimate's own, so the stock core very likely has this too; it was not tested there.
  - *A read of a VIC-X data port in turbo could come before its block.* VIC-X now says when a port's byte is there (`port_rdy`)
    and `c64_top.v` holds the read by RDY until then (`vx_pw_hold`, `vx_pwait`); a read that has waited 255 cycles is made anyway.
  - *CPU port writes to VRAM were lost while the blitter filled VRAM*, about half of them at any CPU speed: the blitter kept the
    shared write queue full. It now leaves four entries to the CPU.
  - *A port read during a fill found no block until the fill ended.* The blitter now pauses for a port that waits.
  - *New:* the DMA fault bit (`IRQ_STAT`/`IRQ_EN` bit 3) and protected lists (`DMA_CMD` bit 3); CAP_BLIT reads `$DF`. VIC-X's
    `hdl/dma-fault-protected-lists.md`.
  Eth 29,409 LUT, 71 tiles, WNS +0.112 ns; WiFi 29,209 LUT, 70.5 tiles, WNS +0.117 ns. Packed with the app of 0.1.2 (`--no-app`:
  the app is unchanged) as 0.1.3 and 0.1.3-wifi.
- **Run, Ethernet bundle (C64U, host 0.2.1, PAL):** VIC-X's board tests `tests/hw`: `reu_turbo` (0 extra bytes in 60,000 turbo
  fetches with the screen on; 0.1.2: 77 and 96), `port_fill` (0 of 51,200 port writes lost during fills, 0 wrong reads during
  fills; 0.1.2: about 27,000 lost), `list_stress` (8,000 lists uploaded and run at once, at 1 MHz and `$D031` = `$8F`, with REU
  fetches and with interrupts: every counter 0), `t37_dma_fault`. The conformance tests of VIC-X: 32 pass at 1 MHz (t01 fails
  check `$0F` with Turbo Control "U64 Turbo Registers", t02 as always); the turbo set (`$D031` = `$8F`) as on 0.1.2 (t01, t02,
  t27, and the set's old t04, which now stops at check `$10`: IRQ_EN keeps bit 3). The TRX64-VIC-X 0.1.3 build gave the same
  results.
- **Run, WiFi bundle (same board, over WiFi with the network cable out, later on 2026-12-14, after the release was published):**
  the same programs with the same results: `reu_turbo` twice (0 extra bytes), `port_fill` twice (0 lost, 0 wrong reads),
  `list_stress` (every counter 0), `t37_dma_fault`, `t04_id_caps`; 32 conformance tests pass at 1 MHz (t01, t02 fail as above),
  29 in the turbo set (t01, t02, t04, t27 as above). No REST request had to be repeated. With the cable in, this bundle does not
  come up on the network at all: the first attempt, with nobody at the board, ended there.
- **Not run:** the demos. The turbo sim bench.

## Version 0.1.4 (2026-12-19)

0.1.4 is not built from this folder. Its two bundles come from the core's own repository,
[NebulaSleuth/TRX64-Ultimate](https://github.com/NebulaSleuth/TRX64-Ultimate) (TRX64 Ultimate with VIC-X, branches
`c64vicx` and `wifi`), where the port is kept in step with upstream: the Ethernet bundle from the tag
`c64vicx-0.1.4-eth`, the WiFi bundle from `c64vicx-0.1.4-wifi`, both by that repository's `tools/vicx_release.sh`
(`docs/vicx/RELEASE.md` there). `mono/` here (the import at `bd6e682` and its six patches) and `app/` stay at 0.1.3.

- **Read:** the bundles are TRX64 Ultimate 0.4.2 (`1157c2e`) with VIC-X v1 as in 0.1.3 (VIC-X `main` `fcd7ff7`,
  CAP_BLIT `$DF`), the cut list `engine streams sampler overlay cartmodels dbgslim sockaud drvdbg avout` and `wifi` or
  `eth`. The application is byte for byte that release's `trx64u` application; only the descriptor carries the name
  "C64 with VIC-X", for both bundles (no "(Ethernet)" or "(WiFi)" in the name).
- **Read:** Ethernet 29,898 LUT, WNS +0.004 ns; WiFi 29,770 LUT, 70.5 block RAM tiles, WNS +0.124 ns (that
  repository's merge of upstream 0.4.2, `114af34`, and its `docs/vicx/builds/wifi/`).
- **Run, Ethernet bundle (C64U, host 0.3.3, NTSC, REU 16 MB, 2026-12-16):** swapped in as `/SD/cores/c64vicx.cor` over
  0.1.3, whose settings and ROM files it took. VIC-X's conformance tests: 33 of 34 (t02 as always). `t37_dma_fault`,
  `port_fill`, `reu_turbo` and `list_stress` pass.
- **Not run:** the WiFi bundle, on any board. A new installation. The application's menus, drives and cartridges; the
  Protopad, the POT lines and the board's buttons that 0.4.2 brings; the turbo test set; the demos but `video`.
- **Built:** the package `vicx-trx64-0.1.4.zip` holds the two bundles as `cores/c64vicx.cor` and
  `cores/c64vicx-wifi.cor`, `release/README.txt` and ten demos: the nine of the 0.1.3 package and `shooter` (Sky
  Raxor) assembled with `VICX_DEMO_DEFS=SPR64` for this core's 64 sprites, from VIC-X `main` `c9e9f9c`. `unlock` is left
  out: it uses 112 sprites.

## Version 0.2.1 (2026-12-24)

0.2.1 is 0.2.0 with VIC-X v2.1. Built like 0.2.0, not from this folder: from
[NebulaSleuth/TRX64-Ultimate](https://github.com/NebulaSleuth/TRX64-Ultimate), tag `c64vicx-0.2.1`, by that repository's
`tools/vicx_release.sh`, which now passes `VICX_FEAT=63` from `vicx.env` as `TRX_VICX_FEAT`.

- **Read:** VIC-X tag `v2.1` (fd7f8bf): the frame latch, CTRL bit 6 by `CAP_FEAT` bit 5 (`CAP_FEAT` reads `$BF`), `flat`,
  `f_set` and `s_set` in `vicx.vhd`. Everything else is 0.2.0's, the application byte for byte.
- **Read:** 29,932 LUT (91.8 %), all 75 block RAM tiles, WNS +0.195 ns on the first placement directive (that repository's
  `docs/vicx/builds/both/`).
- **Run (C64U, host 0.3.3, NTSC, 2026-12-24):** copied over 0.2.0 as `/SD/cores/c64vicx.cor`. VIC-X's conformance tests:
  39 of 47 pass, t48 and t49 (the frame latch) among them, 6 skip, t01 fails on the turbo setting and t02 as always.
  `port_fill`, `reu_turbo` and `list_stress` pass. VIC-X BASIC's TILES scrolls without a tear (watched on the screen).
- **Not run with 0.2.1:** the other board tests and VICE's VIC-II programs (0.2.0's results stand for what did not
  change), and what 0.2.0 did not run.
- **Built:** `vicx-trx64-0.2.1.zip` is 0.2.0's package with the new bundle, this `release/README.txt` and the VIC-X
  BASIC disk with the new TILES; the demos byte for byte.

## Version 0.2.0 (2026-12-23)

0.2.0 is VIC-X v2.0 and one bundle with both networks. Like 0.1.4 it is not built from this folder: it comes
from the core's own repository, [NebulaSleuth/TRX64-Ultimate](https://github.com/NebulaSleuth/TRX64-Ultimate), tag
`c64vicx-0.2.0`, by that repository's `tools/vicx_release.sh` (`docs/vicx/RELEASE.md` there). `mono/` and `app/` here
stay at 0.1.3.

- **Read:** the bundle is TRX64 Ultimate 0.4.2 with VIC-X v2.0 (VIC-X `d374521`): `CAP_FEAT2` `$A0` (the maths unit and
  the no-badlines bit, whose hook is in the VIC-II, `vicii.v` `vx_nobadl` and `vx_hidegfx`), `VERSION` `$02`, 128
  sprites in the table and 16 on a line, both layers from VIC-X's shared engine (`LAYER_SHARED`). The shared engine
  freed the room for both networks, the full debugger and the cartridge models: the cut list is
  `engine streams sampler overlay sockaud drvdbg avout`. The application is byte for byte 0.1.4's.
- **Read:** 29,867 LUT (91.6 %), all 75 block RAM tiles, WNS +0.043 ns, on the eighth placement directive tried in the
  trial and the first in the release build, which reproduced it (that repository's `docs/vicx/builds/both/`).
- **Run (C64U, host 0.3.3, NTSC, REU 16 MB, 2026-12-22):** as `/SD/cores/c64vicx-v15.cor` beside 0.1.4, with a copy of
  its ROM files and settings. VIC-X's conformance tests: 37 of 45 pass, 6 skip (features of VIC-X v3 the build does not
  have), t01 fails on the turbo setting and t02 as always. `ram_check`, `vram_check`, `reu_check`, `port_fill`,
  `reu_turbo`, `list_stress`, `turbo_irq` and `turbo_speed` pass. 26 self-checking VIC-II programs of VICE's test
  collection give the same verdicts as on 0.1.4.
- **Seen and not explained:** in one session the wired address did not answer for 7 to 20 s about ten times within
  twenty minutes, and once more an hour later, while the WiFi address did; not in the hours before. A 16 MB FTP download
  from the card does not cause it (40 connections during one, the slowest 0.15 s).
- **Not run:** WiFi without the cable. A new installation, or the file copied over 0.1.4. The application's menus,
  drives and cartridges, the cartridge models and the debugger that are back in the build. A PAL machine. The demos.
- **Built:** the package `vicx-trx64-0.2.0.zip` holds the bundle as `cores/c64vicx.cor`, `release/README.txt` and the
  ten demos of the 0.1.4 package, byte for byte.

## Decided (the core's author, 2026-11-28)

- **A self-managed core.** The bundle is built and released by its author, not by the pipeline (the maintainer on issue 149:
  "You can manage the core yourself also"). The gateware stays the import described below.
- **VIC-X BASIC comes later, installed by the app.** Once VIC-X BASIC exists (and the v2 hardware work is finished), the core's
  app gets a menu entry that writes the image to `$C000` and sets BASIC's vectors, from a file in the core's folder: no change
  to the bitstream. The built-in install of the VIC-X spec (`$42` to `$D06F`) is v2 hardware and not planned for this build.

## Gateware: an import, not a copy

T263 D3 and D7 describe a copy: the core's own host files as `cores/c64scpu/mono/host`, and `c64_basic` at a pinned
commit. This folder keeps the C64 as an import (a pinned commit of TRX64-Ultimate plus six patches) for now, because:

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
