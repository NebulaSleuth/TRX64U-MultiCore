# C64-vicx: investigation for T263

This folder asks one question of `docs/specs/T263-c64-vicx-core.md`: does the core it describes fit the XC7A50T?
It is not a core of this repository yet. Nothing in `ci/` builds it, it has no app, and `mono/core.toml` is a
placeholder.

## What is here

| File | What it is |
|---|---|
| `mono/FROM` | The TRX64-Ultimate commit the C64 is taken from (T263 D7) |
| `mono/import.sh` | Exports that commit into `mono/work/` (ignored) and applies `mono/patches/` |
| `mono/patches/0001-vicx-port.patch` | VIC-X and its glue: bus, the VIC-II's pixel flags, VRAM in the DDR2, XRAM on the REU's memory, XRAM windows, the picture path, and stubs for the blocks that can be cut |
| `mono/patches/0002-sprite-sizes-switch.patch` | `TRX_VICX_SPR`: 64/16 or 128/32 sprites as a build switch |
| `mono/build.sh` | Runs the flat build of `mono/work/designs/c64_basic` with T263's cut list |
| `mono/reports/` | The runs' results and their utilisation reports |

The glue in patch 0001 is not a sketch. Built with a longer cut list (below) it runs on a Commodore 64 Ultimate:
30 of 33 VIC-X conformance tests pass and the eight VIC-X demos run.

## How this differs from T263

| T263 | Here |
|---|---|
| D7: `c64_basic` at a pinned commit, ring and monitor cut by hand | The same base (a later commit, see `mono/FROM`); the cut blocks are replaced by stubs with the same ports, chosen by `TRX_CUT` |
| D1: no ring, no debugger, no lens unit, no state bus | `trx_engine`, `trx_dbg` and `drv_dbg` are stubs. The lens unit and the state bus's pages are still in `trx_io`, `trx_sys` and `dma_win` |
| D2: full VIC-X; streams, sampler, turbo, JTAG master and SID count give way | Streams and sampler are stubs, two SIDs, JTAG master off. Turbo has no switch and stays in |
| D4: VRAM in the DDR2 on the engine's client | The same |
| D5: picture path B or C, A is out | Path A: the scaler's ring holds RGB565 (16 block RAM tiles) |
| D6: turbo first | A window access holds the CPU with RDY; turbo and the windows are not used together |
| P9: own app | None. Without `trx_dbg` the trx64u application's menu does not open, so these builds are for the reports only |

## Results

See `mono/reports/README.md`.

## To repeat

    cores/c64vicx/mono/import.sh <a TRX64-Ultimate clone>
    cores/c64vicx/mono/build.sh build_t263_full --sprites 128/32
    cores/c64vicx/mono/build.sh build_t263_s64  --sprites 64/16

Vivado 2026.2 on Windows was used, not the 2024.1 container of this repository's CI.
