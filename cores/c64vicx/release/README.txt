C64 with VIC-X for TRX64U MultiCore, version 0.2.1 (2026-12-24)
================================================================

A Commodore 64 core with the VIC-X video hardware added, for the Commodore 64
Ultimate running the TRX64U MultiCore host, plus ten VIC-X demos and VIC-X
BASIC. Not an official TRX64 release.

0.2.1 has VIC-X v2.1: v2.0's maths unit and no-badlines bit, and the frame
latch, which lets a program scroll the layers without tearing the picture.
It is one build with both networks, Ethernet and WiFi, as 0.2.0 is:

  cores/c64vicx.cor

What you need
-------------
- A Commodore 64 Ultimate with the TRX64U MultiCore host installed. This
  build was run with host 0.3.3:
  https://github.com/Jondalar/TRX64U-MultiCore
- Your own C64 ROM files. None are included.

Install
-------
Over 0.2.0: copy the new c64vicx.cor over the old one, under the same name.
The boot menu's entry, the ROM files and the settings stay. (This is how it
was run on the board.)

Over 0.1.4's Ethernet build: copy the new c64vicx.cor over the old one. The
boot menu's entry, the ROM files and the settings stay.

Over 0.1.4's WiFi build: copy the new c64vicx.cor to the card under the old
name, c64vicx-wifi.cor, and the entry, the ROM files and the settings stay;
or install it new, as below.

New:
1. Copy the .cor file to the cores folder of the board's SD card:
     /SD/cores/c64vicx.cor
2. Put your ROM files into the core's own folder, named after the .cor file:
     /SD/cores/c64vicx/roms/
   The files, with these names:
     basic.bin     C64 BASIC ROM, 8 KB
     kernal.bin    C64 KERNAL ROM, 8 KB
     chargen.bin   C64 character ROM, 4 KB
     1541.rom      1541 drive ROM, 16 KB
   Do this before the first start.
3. In the host's boot menu press F3, go to /SD/cores, select the .cor file
   and press A to add it to the boot menu.
4. Start "C64 with VIC-X" from the boot menu.
0.2.1 was run on the board copied over 0.2.0. Copying it over 0.1.4, or a
new installation, was not tried.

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
  were not run again since.
- video: 48 seconds of full-motion video in 256 colors with sound, looping,
  25 pictures a second on a PAL machine and 30 on an NTSC machine. Its .reu
  file is 16 MB, and "Load into REU" takes about half a minute. It was run on
  the board in NTSC with an Ethernet build newer than 0.1.3; in PAL only in
  the VICE emulator.
- shooter is Sky Raxor, a vertical shooter in four levels that fills the
  whole frame, for one player or two at once, in the build for 64 sprites
  that the 0.1.4 package had. It plays itself behind its menu. Player 1: a
  joystick in port 2, or W A S D or the cursor keys and space. Player 2: a
  joystick in port 1, or I J K L and return. A build of 2026-11-30 was run
  on a Commodore 64 Ultimate; this one, of 2026-12-19, was run only in the
  VICE emulator.
- The unlock demo of the VICE and MiSTer packages uses 112 sprites, which
  this core now has room for. It is not in this package and was not tried on
  the board.

VIC-X BASIC (added 2026-12-23)
------------------------------
VIC-X BASIC adds 26 statements and 5 functions to BASIC V2 for the layers,
palette, sprites, blitter and VRAM, so a VIC-X program takes a few lines
without POKE arithmetic. The commands:
https://extrastrength.com/vic-x-docs.html#vxbasic

The vicx-basic folder has it (vxbasic.prg) and its disk (vxbasic.d64),
which holds VIC-X BASIC and seven examples.
1. Copy the vicx-basic folder to the SD card.
2. In the menu's file browser select vxbasic.d64 and mount it on drive 8.
3. Type LOAD"VXBASIC",8 and RUN. It prints VIC-X BASIC 1.0.
4. Load an example: LOAD"DETECT",8 and RUN.
The examples on the disk: DETECT (what the machine has, and the v2
features), BITMAP, SPRITE, FADE, TILES, MATHS (the v2 maths unit) and
NOBADL (the v2 no-badlines bit). Each switches VIC-X on itself (VXON).
On VIC-X v2.x every command works except VMODE 5 to 9 (?ILLEGAL QUANTITY
ERROR) and VTEXT, which need VIC-X v3.
The core does not install VIC-X BASIC by itself: load it again after a
reset, and load the examples from the disk: a loader that resets the C64
removes VIC-X BASIC.
TILES uses the frame latch where the machine has it (VCTRL PEEK(53320) OR
64 after VMODE); on v2.0 it starts SCROLL when raster line 128 begins (192
on PAL), so the writes land in the border. TILES was run on the board with
0.2.1 and scrolls without a tear; the other examples were run in VICE.

What is new in 0.2.1
--------------------
- VIC-X v2.1: the frame latch. CTRL ($D048) bit 6, reported by CAP_FEAT
  ($D047) bit 5, so CAP_FEAT reads $BF (0.2.0: $9F). While the bit is set
  the two layers use a copy of their setup (mode, base, scroll, stride and
  the rest) made when the frame starts and when the bit is set: a change
  written while the picture is drawn shows from the next frame, all at
  once. CTRL itself, the palette, the layer order and the wide window
  still take effect line by line. VERSION still reads $02.
    https://extrastrength.com/vic-x-docs.html#v21
- The VIC-X BASIC disk's TILES uses it.
Nothing else changed: the application, the sprites (128, 16 on a line),
CAP_BLIT ($DF) and the networks are 0.2.0's.

Tested (Commodore 64 Ultimate, host 0.3.3, NTSC, 2026-12-24)
------------------------------------------------------------
Copied over 0.2.0. VIC-X's conformance tests, 47 of them: 39 pass, among
them the frame latch's (t48, t49), 6 end with SKIP (features of VIC-X v3),
2 fail as on 0.2.0 (t01 because the turbo registers were switched on in the
settings, t02 as on every build so far). The board tests port_fill,
reu_turbo and list_stress pass. TILES from the VIC-X BASIC disk scrolls
without a tear (watched on the screen).
Not tested with 0.2.1: the other board tests and VICE's VIC-II programs
(run with 0.2.0 below), WiFi without an Ethernet cable, a new
installation, the application's menus, drives and cartridges, the
debugger, a PAL machine, the demos.

What is new in 0.2.0
--------------------
- VIC-X v2.0. VERSION ($D042) reads $02, CAP_FEAT bit 7 is set and CAP_FEAT2
  ($D05C) reads $A0:
    the maths unit: 16 by 16 multiply and divide, unsigned and signed
      ($D061-$D069);
    the no-badlines bit: CTRL bit 5 hides the VIC-II's character and bitmap
      graphics and stops its badlines, so the CPU keeps those cycles.
  A v1 program runs unchanged. The specification has both:
    https://extrastrength.com/vic-x-docs.html#v2
- 128 sprites in the table (0.1.4: 64). Still 16 on a line.
- One build with Ethernet and WiFi. VIC-X now draws its two layers with one
  shared engine, which made the room. The picture is the same.
- Back in the build, and not tried on the board: the cartridge write-back
  models (GMod2 saves, EasyFlash writes) and the debugger's breakpoints and
  watches. The application is 0.1.4's, which was released without them.
- CAP_BLIT still reads $DF: every blitter operation of 0.1.4.

Tested (Commodore 64 Ultimate, host 0.3.3, NTSC, REU 16 MB, 2026-12-22)
-----------------------------------------------------------------------
VIC-X's conformance tests, 45 of them: 37 pass, 6 end with SKIP (they test
features this build does not have: hires, 2-bit and text layers, opaque
colour 0, the pixel blitter, port offsets), 2 fail as on 0.1.4 (t01 because
the turbo registers were switched on in the settings, t02 as on every build
so far). The maths unit's and the no-badlines bit's tests are among the 37.
The board tests ram_check, vram_check, reu_check, port_fill, reu_turbo,
list_stress, turbo_irq and turbo_speed pass.
26 self-checking VIC-II programs from VICE's test collection give the same
result as on 0.1.4 (11 pass; the others need a PAL machine).
The tests read their results from memory; nobody looked at the picture for
them. The board had an Ethernet cable plugged in and WiFi set up; both were
up, each with its own address.

Not tested: WiFi without an Ethernet cable; a new installation; the
application's menus, drives and cartridges; the debugger; the Protopad, the
POT lines and the buttons; a PAL machine; the demos.

Known limits of 0.2.1
---------------------
- 16 sprites on a line (VICE and the MiSTer core have 32).
- The FPGA is full: all 75 block RAM tiles are in use.
- In one test session the wired address did not answer for 7 to 20 seconds,
  about ten times within twenty minutes, and once more an hour later, while
  the WiFi address kept answering. It did not happen in the hours before.
  The cause is not known.
- No analogue picture on the A/V port; the picture is on HDMI.
- Some functions of TRX64 Ultimate are cut to make room for VIC-X: Timewarp,
  the UDP streams, the sample player and the disk drive's debugger.
- The XRAM windows need turbo off.

Changes
-------
0.2.1  See "What is new in 0.2.1".
0.2.0  See "What is new in 0.2.0".
0.1.4  On TRX64 Ultimate 0.4.2 (0.1.3: an older one), whose application it
       has under this core's name. A CPU write to $0000 or $0001 puts the
       bus's byte into RAM, as on a C64. VIC-X as in 0.1.3.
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
         tag c64vicx-0.2.1
  VIC-X: https://github.com/NebulaSleuth/VIC-X
Specification and documentation: https://extrastrength.com/vic-x-docs.html
