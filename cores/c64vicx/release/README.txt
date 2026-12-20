C64 with VIC-X for TRX64U MultiCore, version 0.1.3 (2026-12-14)
================================================================

A Commodore 64 core with the VIC-X video hardware added, for the Commodore 64
Ultimate / Ultimate 64 Elite II running the TRX64U MultiCore host, plus nine
VIC-X demos. Not an official TRX64 release.

Two builds of the same core. Pick the one that matches how your board is on
the network:

  cores/c64vicx.cor        "C64 with VIC-X (Ethernet)"  wired network, no WiFi
  cores/c64vicx-wifi.cor   "C64 with VIC-X (WiFi)"      WiFi, no wired network

The FPGA has room for only one of the two network interfaces next to VIC-X.
Use the WiFi build without an Ethernet cable plugged in. Both can be installed
side by side.

What you need
-------------
- A Commodore 64 Ultimate or Ultimate 64 Elite II with the TRX64U MultiCore
  host installed, version 0.2.1 (the version this was tested on):
  https://github.com/Jondalar/TRX64U-MultiCore
- Your own C64 ROM files. None are included.

Install
-------
1. Copy the .cor file to the cores folder of the board's SD card:
     /SD/cores/c64vicx.cor       or      /SD/cores/c64vicx-wifi.cor
2. Put your ROM files into the core's own folder, named after the .cor file:
     /SD/cores/c64vicx/roms/         for the Ethernet build
     /SD/cores/c64vicx-wifi/roms/    for the WiFi build
   The files, with these names:
     basic.bin     C64 BASIC ROM, 8 KB
     kernal.bin    C64 KERNAL ROM, 8 KB
     chargen.bin   C64 character ROM, 4 KB
     1541.rom      1541 drive ROM, 16 KB
   Each build reads only its own folder, so two builds need two sets.
   Do this before the first start. A start without the ROM files stops with a
   "ROM files" message, and later starts can then say "Libraries skipped":
   in that case set lib_attempt=0 in the board's /Flash/boot.cfg.
3. In the host's boot menu press F3, go to /SD/cores, select the .cor file
   and press A to add it to the boot menu.
4. Start "C64 with VIC-X" from the boot menu.

Run a demo
----------
1. Copy the vicx-demos folder to the SD card.
2. In the core's menu, turn the RAM expansion unit on and set the REU size to
   16 MB. The demos keep their data in XRAM, which is the REU's memory.
3. In the menu's file browser select the demo's .reu file, "Load into REU".
4. Select the demo's .prg file, "Run PRG".

Demos: parallax, bullets, gallery, bigworld, wide, sixteen, blitter, desktop,
video.
desktop is used with a joystick in port 2 (this core has no mouse input).
The first eight were run on the board with both builds of 0.1.0, and in PAL
and NTSC with the Ethernet build.
video was added to this package on 2026-12-19: 48 seconds of full-motion
video in 256 colors with sound, looping. It plays 25 pictures a second on a
PAL machine and 30 on an NTSC machine. Its .reu file is 16 MB, and "Load
into REU" takes about half a minute. It was run on the board in NTSC with a
newer Ethernet build of this core, not with the two builds in this package.
In PAL it was run only in the VICE emulator.

Known limits of 0.1.3
---------------------
- No mouse or paddles (1351, POTX/POTY).
- Cartridges: an Action Replay 6 image runs, with its fast loader on a real
  1541. An Action Replay 5 image stopped a long load part way in one try.
  Epyx FastLoad and Final Cartridge III images are not supported.
- Some functions of the stock core are cut to make room for VIC-X, among them
  the sample player, the audio streams and the machine-code monitor.
- The menu's "WiFi" row is also shown in the Ethernet build, where it does
  nothing.

Changes
-------
2026-12-19  The video demo was added to this package. The cores and the
       other demos are the files of 0.1.3 as published on 2026-12-14.
0.1.3  Fixes for faults found with a game on the board. With turbo on, an
       REU transfer could move one byte more than asked (a write to $DF01
       in the cycle a badline starts was taken twice), and a read of a
       VIC-X data port could return $FF before its data had arrived. At
       any speed, bytes the CPU wrote to VRAM through a data port while
       the blitter filled VRAM could be lost, and a port read during such
       a fill returned $FF. New in VIC-X: the DMA fault bit (IRQ_STAT bit
       3) and protected lists (DMA_CMD bit 3); CAP_BLIT reads $DF.
       Both builds were tested on the board.
0.1.2  VIC-X: the scaled copy can start part of the way into its first
       source row and byte (start fractions, descriptor +28/+29, CAP_BLIT
       bit 6). Sprite collisions are reported again when the sprite
       window ends on the frame's last line (NTSC). A reset during a VRAM
       read no longer leaves VRAM dead. With turbo on (Turbo Control "U64
       Turbo Registers"), programs reach VIC-X's
       registers; before, they reached the VIC-II's. The XRAM windows still
       need turbo off. The Ethernet build was tested on the board; the WiFi
       build of 0.1.2 was not started before this release.
0.1.1  The application is built on the newer base of TRX64U MultiCore
       (SDK 0.6.2): REST answers in the Ultimate's format too, and the menu
       follows the host's newer layout rules. The FPGA part is unchanged.
       The Ethernet build was started and tested on the board; the WiFi
       build of 0.1.1 was not started before this release.
0.1.0  First release.

Source
------
This core is free software under the GNU General Public License, version 3.
  Core:  https://github.com/NebulaSleuth/TRX64U-MultiCore  (cores/c64vicx)
  VIC-X: https://github.com/NebulaSleuth/VIC-X
Specification and documentation: https://extrastrength.com/vic-x-docs.html
