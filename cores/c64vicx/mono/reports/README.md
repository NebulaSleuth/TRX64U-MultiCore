# C64-vicx on the XC7A50T: what T263's list comes to

2026-11-27. Flat builds of `mono/work/designs/c64_basic` (TRX64-Ultimate `bd6e682` plus `mono/patches/`), part
`xc7a50tfgg484-1`, Vivado 2026.2 on Windows, no bitstream. Every figure is from the report named beside it.

The device has 32,600 LUT and 75 block RAM tiles. T263 S10 asks for at most 27,710 LUT (85 %) and 74 tiles.

## The three runs

All three: `trx_engine`, `trx_dbg` and `drv_dbg` out (D1), UDP streams and sampler out, two reDIP SIDs, JTAG debug
master off (the levers of D2 that have a switch). Turbo is in (300 LUT, `c64_turbo` in the hierarchy reports).

| Run | VIC-X sprites | Also cut | LUT after synthesis | Block RAM tiles | Result |
|---|---|---|---|---|---|
| `t263_full` | 128 entries, 32 on a line | | 33,090 (101.5 %) | 81.5 (108.7 %) | not placed: UTLZ-1, 163 RAMB18-size cells of 150 and 32,646 LUT of 32,600 after optimisation |
| `t263_s64` | 64 entries, 16 on a line | | 31,991 (98.1 %) | 75.5 (100.7 %) | not placed: UTLZ-1, 151 RAMB18-size cells of 150 |
| `t263_s64_noovl` | 64 entries, 16 on a line | the menu overlay, as `c64scpu` | 31,455 (96.5 %) | 72 (96.0 %) | not placed: Place 30-99, the placer gives up |

Sources: `<run>/utilization_synth.rpt` (LUT, tiles), `<run>/errors.txt` (the errors as Vivado printed them),
`<run>/utilization_hier_synth.rpt` (the blocks below).

No run reached routing, so there is no routed LUT count and no slack to report.

## Where the room goes (`t263_full`, after synthesis)

| Block | LUT | RAMB36 | RAMB18 |
|---|---|---|---|
| `c64` (the C64 with VIC-X inside) | 19,075 | 37 | |
| of it `vicx_0` (VIC-X, full) | 9,312 | 8 | |
| of it the sprite engine at 128/32 | 2,884 | 5 | |
| of it one reDIP SID block | 1,795 | 4 | |
| of it turbo | 299 | 0 | |
| `ult` (RISC-V system, drive, USB, network) | 7,220 | 7 | 11 |
| `ovl` (menu overlay) | 461 | 3 | 1 |
| `scaler` (picture path A: the ring holds RGB565) | 198 | 16 | |

At 64/16 the sprite engine is 1,814 LUT and 2 RAMB36, and VIC-X 8,251 LUT and 5 RAMB36 (`t263_s64`).

## The build that fits: `vicx_dbg` (2026-11-28)

The variant of `mono/core.toml`, which `mono/build.sh` builds by default: sprites 64/16, two reDIP SIDs, JTAG debug master off,
`TRX_CUT="engine streams sampler overlay cartmodels wifi dbg sockaud drvdbg"`. Beyond T263's list it cuts the menu overlay, the
cartridge model's EEPROM and flash (no GMod2 save, no EasyFlash write), the WiFi module's UART and the SID sockets' audio. The
sources are `bd6e682` plus the three patches (the identity `VICX` among them). Vivado 2026.2 on Windows, bitstream written.

| | Routed | Of the device | Source |
|---|---|---|---|
| LUT | 29,170 | 89.48 % | `vicx_dbg/utilization.rpt` |
| Registers | 26,604 | 40.80 % | the same |
| Block RAM tiles | 71 | 94.67 % | the same |
| DSP | 21 | 17.50 % | the same |
| Worst setup slack | +0.074 ns | first placement pass | `vicx_dbg/timing_summary.txt`, `vicx_dbg/steps.txt` |
| Worst hold slack | +0.025 ns | | the same |
| Unrouted or failed nets | 0 | | `vicx_dbg/steps.txt` |

Above T263 S10's budget (27,710 LUT, 85 %); the maintainer, on issue 149, 2026-11-28: the budget is a rule of thumb, a core that
builds in Vivado is fine.

### `dbg` against `dbgslim`

The same build with `dbgslim` in place of `dbg` (a reduced `trx_dbg` with pause, run and the steps: what the trx64u application
needs, because it sets the CPU's address through that block) was built on 2026-11-27 from the same sources without patch 0003,
which changes four constants. Its reports are not in this repository.

| | `dbgslim` | `dbg` | Gives back |
|---|---|---|---|
| LUT after synthesis | 30,827 | 30,525 | 302 |
| LUT routed | 29,441 (90.31 %) | 29,170 (89.48 %) | 271 |
| Block RAM tiles | 71 | 71 | 0 |
| Worst setup slack | +0.011 ns (first pass) | +0.074 ns (first pass) | |

So the debugger's last 605 LUT (the slim block after synthesis) come to 271 routed LUT and no block RAM; the slack difference is
within what placement moves from run to run. The core's own app does not use the block (`app/lib/PROVENANCE.md`).

## The WiFi variant: `vicx_wifi` (2026-11-28)

`mono/build.sh build_vicx_wifi --variant wifi --bit`: the same build with the Ethernet MAC cut and the WiFi module's UART in,
`TRX_CUT="engine streams sampler overlay cartmodels eth dbg sockaud drvdbg"`, sprites 64/16, two reDIP SIDs, JTAG debug master off.
The sources are `bd6e682` plus the four patches; the capability bit CAPAB_ETH_RMII stays 1 (no `--eth-cap 0`, patch 0004 says why).
Vivado 2026.2 on Windows, bitstream written.

| | Routed | Of the device | Source |
|---|---|---|---|
| LUT | 29,029 | 89.05 % | `vicx_wifi/utilization.rpt`, "Slice LUTs" |
| LUT after synthesis | 30,345 | 93.08 % | `vicx_wifi/utilization_synth.rpt`, "Slice LUTs*" |
| Registers | 26,162 | 40.13 % | `vicx_wifi/utilization.rpt`, "Slice Registers" |
| Block RAM tiles | 70.5 | 94.00 % | the same, "Block RAM Tile" |
| DSP | 20 | 16.67 % | the same, "DSPs" |
| Worst setup slack | +0.110 ns | third placement pass | `vicx_wifi/timing_summary.txt` (WNS), `vicx_wifi/steps.txt` |
| Worst hold slack | +0.044 ns | | `vicx_wifi/timing_summary.txt` (WHS) |
| Unrouted or failed nets | 0 | | `vicx_wifi/steps.txt` |

Timing was not met on the first pass, as it was for `vicx_dbg`. `vicx_wifi/steps.txt` has the three passes of the copy's `build.tcl`:

| Pass | Placement directive | Worst setup slack |
|---|---|---|
| 1 | ExtraTimingOpt | -0.389 ns |
| 2 | AltSpreadLogic_high | -0.706 ns |
| 3 | ExtraNetDelay_high | +0.110 ns, kept |

Against `vicx_dbg`: 141 routed LUT, half a block RAM tile and one DSP less. The slack is as thin; which pass meets it is
placement's doing, so another run of the same sources may need a different pass or fail all three.

The host name is taken out of the copied reports and the cache paths in `steps.txt` are shortened to `work/`. The run used a short
temporary folder (`vivado -tempDir`, set through `$VIVADO`) because the build folder's path was too long for Vivado's own
temporary files on Windows; with it Vivado printed "Directory in which file top_rda.json is to be written does not exist" after
each checkpoint it wrote. The checkpoints were written and read back by the later passes.

## Version 0.1.2: `vicx012` and `vicx012_wifi` (2026-12-03)

The same two variants with `mono/patches/0005-vicx-fractions-turbo-sprites.patch`: VIC-X `main` f563f40 (start fractions,
CAP_BLIT `$5F`; the reset-during-fetch fix; the sprite collision list at the frame's end) and the turbo fix of TRX64-VIC-X
PR #2 (`TRX_VICX` defined). Bitstreams, first placement pass each.

| Run | Variant | LUT (routed) | Block RAM tiles | WNS | WHS |
|---|---|---|---|---|---|
| `vicx012` | eth | 29,331 (89.97 %) | 71 | +0.080 ns | +0.009 ns |
| `vicx012_wifi` | wifi | 29,214 (89.61 %) | 70.5 | +0.261 ns | +0.051 ns |

Sources: `<run>/utilization.rpt`, `<run>/timing_summary.txt`, `<run>/steps.txt`.

## Version 0.1.3: `vicx013` and `vicx013_wifi` (2026-12-14)

The same two variants with `mono/patches/0006-port-wait-reu-guard-dma-fault.patch`: VIC-X's branch `dma-fault` at fcd7ff7
(`port_rdy`, the write queue's entries for the CPU, the blitter's pause for a waiting port fetch, the DMA fault bit and protected
lists: CAP_BLIT `$DF`), the port-read wait and the REU guard in `c64_top.v`. Bitstreams, first placement pass each.

| Run | Variant | LUT (routed) | Block RAM tiles | WNS | WHS |
|---|---|---|---|---|---|
| `vicx013` | eth | 29,409 (90.21 %) | 71 | +0.112 ns | +0.012 ns |
| `vicx013_wifi` | wifi | 29,209 (89.60 %) | 70.5 | +0.117 ns | +0.051 ns |

Sources: `<run>/utilization.rpt`, `<run>/timing_summary.txt`, `<run>/steps.txt`.

A first pair of 0.1.3 builds (eth +0.016 ns, wifi +0.079 ns) was thrown away: one hunk of the patch had not applied, `c64_top.v`
left VIC-X's `port_rdy` unconnected, and every port read waited out the 255-cycle limit (seen on the board as tests that passed
but took three times as long). The patch as committed was checked by importing afresh and comparing the new logic with
TRX64-VIC-X's line by line.

## What this does not show

- Picture path B or C (D5). Path A costs 16 tiles here; a path with fewer tiles moves the block RAM result.
- The lens unit and the state bus's pages out of `trx_io`, `trx_sys` and `dma_win` (D1). `trx_sys` is 442 LUT
  in these runs; how much of it goes is not measured.
- Turbo out. It is 300 LUT.
- Vivado 2024.1, the CI's version. Whether it synthesises this design smaller or larger than 2026.2 is not measured.
- Any build with fewer SIDs than two, or with the DMA engine or the XRAM windows left out of VIC-X.
