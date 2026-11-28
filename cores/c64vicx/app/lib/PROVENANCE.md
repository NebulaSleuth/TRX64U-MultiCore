# cores/c64vicx/app: where the files come from (T263 P9, Q11 B)

The gateware of this core is TRX64-Ultimate's `designs/c64_basic` (the commit of `../../mono/FROM`) with VIC-X. Its app is
therefore that machine's: the application part of the `trx64u` core, `software/trx64u` of
https://github.com/Jondalar/TRX64-Ultimate at the same commit, `bd6e6827` (GPL-3.0-or-later; the files of Gideon
Zweijtzer's firmware among them are GPL-3.0, each names its origin in its header).

That commit builds against SDK 0.4.6 (base API 3.4) and loads its libraries as `.u2a` files. This copy is linked from
SDK 0.6.0 (base API 4.0), which loads no library file, so it is ported. TRX64-Ultimate's own port to base 4.0 is not in
its public repository; when it is, this copy should be renewed from it and the list below shrinks.

## The files

| Here | From `software/trx64u/` | Changed |
|---|---|---|
| `lib/lib_trx64u.cc` | `base/lib_trx64u.cc` | yes, below |
| `lib/trx64u_lib.h` | `base/trx64u_lib.h` | yes, below |
| `lib/trx64u_ops.cc` | `base/trx64u_ops.cc` | one line: the cartridge detect |
| `lib/trxuci_exports.cc` | `uci/trxuci_exports.cc` | the export |
| `lib/c64_go.cc` | `base/c64_go.cc` | `c64_go_available()` answers false |
| `lib/setlists.h` | made by `lib/setlists.py` from the cut menu | generated |
| every other file of `lib/` | `base/` and `uci/`, same name | no |
| `gateware.toml` | `gateware/c64_basic.toml` | identity `VICX`; the block `u64_sys` added |
| `desc.core.toml` | `base/desc.toml` | identity, names, folder, hooks; no `ring` capability |
| `desc.toml` | `base/menu.toml` through `cut_menu.py`, then `desc.core.toml` | generated |
| `ops.txt` | `base/ops_trx64u.txt` through `cut_menu.py ops` | generated |

Not copied: `base/libc_extra.c` (the C library of a stand-alone library image; the app's base has it), `base/Makefile`,
the libraries `ring/` and `monitor/` with `trxmon/` and `fwabi/`, the sub-apps `apps/online` and `apps/trex_crt`, and
`base/icon.rgb565` (the trx64u tile: this core has no tile of its own yet, the host shows its short title).

## The port to base 4.0

- **Registration.** `lib_register` is `c64vicx_register`, named by `register` in `../sdk.toml`; no entry section.
- **Exports of other libraries.** `x_table` takes a table from its slot (`lib_slot(LIBSLOT_<name>, &size)`);
  `api->lib->find` is gone. The UCI library declares its export in the TOML B (`uci_table`); `LibLoader::add_export` is gone.
- **The C64's memory.** `c64_peek`, `c64_poke`, `ram_read` and `ram_write` go through `api->io->ram_read` and
  `ram_write`; `api->c64` is gone.
- **Cartridge detect.** `api->c64->cart_detect()` is the property `u64_sys.cart_detect` of the TOML A.
- **`SVC_HAS`.** Base 4.0's `libapi.h` defines a two-argument macro of that name; this library's three-argument one
  replaces it after an `#undef`.

## What went with ring and monitor

- `hook_start` starts the command interface only (no `ring.init`); `menu_closed` is null (no `monitor.release`,
  no `ring.unfreeze`); `menu_video` sets the still's palette and calls no `ringstill`.
- `cut_menu.py` takes out of the menu: the pages Timewarp and Monitor and the rows and hotkeys that open them, their key
  tables, "Save frame", "Save the ring", "Save .C64RE dump", the file types `.c64re`, `.c64rering` and `.trxring`, the
  settings "Timewarp ring" and "Instruction trace". For the blocks the bitstream leaves out (`../../mono/core.toml`):
  the Streams page and its settings, the WiFi rows, the four sampler volume and pan settings.
- The two vendor defaults of the static address and gateway are `0.0.0.0` (`cut_menu.py` says why).

## Not done

- `c64_go.cc` sets the CPU's address through the debugger block (`trx_debug`, `trx_dbg_run`). The bitstream has none
  (`TRX_CUT` holds `dbg`) and `trx_io.v`'s CAPS byte still names it, so `c64_go_available()` answers false here: a load
  to an address starts with a typed SYS, and a program below `$0400` cannot be started that way (`c64core.cc`
  `queue_prg`). The debug and engine blocks of the TOML A are still in `gateware.toml`; their registers read 0.
- The states `machine.suggest.tw` and `machine.suggest.ring` are still registered; nothing in the menu names them.
- No VIC-X settings group and no "VIC-X off" (T263 Q11): the gateware has no register for it.
- No tests (`app/tests`), no emulator profile (`ue2emu.toml`), no menu simulator run.
