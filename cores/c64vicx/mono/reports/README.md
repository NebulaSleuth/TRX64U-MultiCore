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

## What does fit, for comparison

The same sources with a longer cut list route and run on a Commodore 64 Ultimate: 29,438 LUT (90.3 %), 71 tiles,
worst setup slack +0.008 ns on the second placement pass. That build has 64/16 sprites and cuts, beyond the list
above: the cartridge model's EEPROM and flash (no GMod2 save, no EasyFlash write), the WiFi module's UART, the SID
sockets' audio. It keeps a reduced `trx_dbg` (pause, run and the steps), which the trx64u application needs for its
menu; a core with its own app would not. Its reports are not in this repository.

## What this does not show

- Picture path B or C (D5). Path A costs 16 tiles here; a path with fewer tiles moves the block RAM result.
- The lens unit and the state bus's pages out of `trx_io`, `trx_sys` and `dma_win` (D1). `trx_sys` is 442 LUT
  in these runs; how much of it goes is not measured.
- Turbo out. It is 300 LUT.
- Vivado 2024.1, the CI's version. Whether it synthesises this design smaller or larger than 2026.2 is not measured.
- Any build with fewer SIDs than two, or with the DMA engine or the XRAM windows left out of VIC-X.
