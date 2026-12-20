C64 with VIC-X for TRX64U MultiCore, version 0.1.4 (2026-12-19)
================================================================

A Commodore 64 core with the VIC-X video hardware added, for the Commodore 64
Ultimate running the TRX64U MultiCore host, plus ten VIC-X demos. Not an
official TRX64 release.

READ THIS FIRST: 0.1.4 is 0.1.3's VIC-X on a newer TRX64 Ultimate (0.4.2). The
Ethernet build was run on a Commodore 64 Ultimate with VIC-X's tests. THE WIFI
BUILD HAS NOT BEEN RUN ON A BOARD. If you need a WiFi build that was tested,
stay with 0.1.3:
  https://github.com/NebulaSleuth/TRX64U-MultiCore/releases/tag/c64vicx-0.1.3

Two builds of the same core. Pick the one that matches how your board is on
the network:

  cores/c64vicx.cor        Ethernet: wired network, no WiFi
  cores/c64vicx-wifi.cor   WiFi: WiFi, no wired network (not run on a board)

The FPGA has room for only one of the two network interfaces next to VIC-X.
Use the WiFi build without an Ethernet cable plugged in. Both are named
"C64 with VIC-X" in the host's boot menu (0.1.3 named them "(Ethernet)" and
"(WiFi)").

What you need
-------------
- A Commodore 64 Ultimate with the TRX64U MultiCore host installed. The
  Ethernet build was run with host 0.3.3:
  https://github.com/Jondalar/TRX64U-MultiCore
- Your own C64 ROM files. None are included.

Install
-------
Over 0.1.3: copy the new .cor file over the old one of the same name. The
boot menu's entry, the ROM files and the settings stay. This is how the
Ethernet build was run on the board.

New:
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
   Do this before the first start.
3. In the host's boot menu press F3, go to /SD/cores, select the .cor file
   and press A to add it to the boot menu.
4. Start "C64 with VIC-X" from the boot menu.
A new installation of 0.1.4 was not tried; these are the steps of 0.1.3.

Run a demo
----------
1. Copy the vicx-demos folder to the SD card.
2. In the core's menu, turn the RAM expansion unit on and set the REU size to
   16 MB. The demos keep their data in XRAM, which is the REU's memory.
3. In the menu's file browser select the demo's .reu file, "Load into REU".
4. Select the demo's .prg file and run it.

Demos: parallax, bullets, gallery, bigworld, wide, sixteen, blitter, desktop,
video, shooter.
- The first eight were run on the board with 0.1.0, in PAL and NTSC. They
  were not run again with 0.1.4.
- video: 48 seconds of full-motion video in 256 colors with sound, looping,
  25 pictures a second on a PAL machine and 30 on an NTSC machine. Its .reu
  file is 16 MB, and "Load into REU" takes about half a minute. It was run on
  the board in NTSC with an Ethernet build newer than 0.1.3; in PAL only in
  the VICE emulator.
- shooter is Sky Raxor, a vertical shooter in four levels that fills the
  whole frame, for one player or two at once, in its build for this core's
  64 sprites. It plays itself behind its menu. Player 1: a joystick in port
  2, or W A S D or the cursor keys and space. Player 2: a joystick in port 1,
  or I J K L and return. A build of 2026-11-30 was run on a Commodore 64
  Ultimate; this one, of 2026-12-19, was run only in the VICE emulator.
- The unlock demo of the VICE and MiSTer packages is not here: it uses 112
  sprites, and this core has 64.

What is new in 0.1.4
--------------------
- The core is built on TRX64 Ultimate 0.4.2 (0.1.3: an older TRX64 Ultimate),
  and its application is that release's, under this core's name. Its menu
  and its REST service are 0.4.2's, not 0.1.3's.
- From TRX64 Ultimate 0.4.2, in the build and not tried on the board: a USB
  pad as a Protopad; paddles, a 1351 mouse and a USB mouse as a 1351 on the
  POT lines; the board's three buttons.
- A CPU write to $0000 or $0001 puts the bus's byte into RAM, as on a C64.
- VIC-X is unchanged: the same as in 0.1.3 (CAP_BLIT reads $DF).

Tested (Ethernet build, Commodore 64 Ultimate, host 0.3.3, NTSC, REU 16 MB)
---------------------------------------------------------------------------
VIC-X's conformance tests: 33 of 34 pass (t02 fails as on every build so far).
Its board tests port_fill, reu_turbo, list_stress and t37_dma_fault pass.
The tests read their results from memory; nobody looked at the picture for
them. Not tested: the WiFi build, the application's menus, drives and
cartridges, the turbo test set, and what is listed as not tried above.

Known limits of 0.1.4
---------------------
- 64 sprites, 16 on a line (VICE and the MiSTer core have 128 and 32).
- No analogue picture on the A/V port; the picture is on HDMI.
- Some functions of TRX64 Ultimate are cut to make room for VIC-X: Timewarp,
  the UDP streams, the sample player, the cartridge write-back models and
  part of the debugger.
- The XRAM windows need turbo off.
- VIC-X BASIC is not included.

Changes
-------
0.1.4  See "What is new in 0.1.4".
0.1.3  Fixes for faults found with a game on the board. With turbo on, an
       REU transfer could move one byte more than asked, and a read of a
       VIC-X data port could return $FF before its data had arrived. At
       any speed, bytes the CPU wrote to VRAM through a data port while
       the blitter filled VRAM could be lost, and a port read during such
       a fill returned $FF. New in VIC-X: the DMA fault bit (IRQ_STAT bit
       3) and protected lists (DMA_CMD bit 3); CAP_BLIT reads $DF.
0.1.2  VIC-X: start fractions for the scaled copy (CAP_BLIT bit 6). Sprite
       collisions are reported again when the sprite window ends on the
       frame's last line. A reset during a VRAM read no longer leaves VRAM
       dead. With turbo on, programs reach VIC-X's registers.
0.1.1  The application on the newer base of TRX64U MultiCore (SDK 0.6.2).
0.1.0  First release.

Source
------
This core is free software under the GNU General Public License, version 3.
  Core:  https://github.com/NebulaSleuth/TRX64-Ultimate
         Ethernet build: tag c64vicx-0.1.4-eth
         WiFi build:     tag c64vicx-0.1.4-wifi
  VIC-X: https://github.com/NebulaSleuth/VIC-X
Specification and documentation: https://extrastrength.com/vic-x-docs.html
