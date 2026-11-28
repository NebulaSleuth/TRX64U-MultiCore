#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""The C64-vicx tile of the host's boot menu: 32 x 32, "VIC" in white over an X in the colours of a palette sweep.
make_icon.py writes logo-32.png and icon.rgb565 (RGB565, little endian, 2048 bytes: record 4 of the .cor) next to itself. Needs Pillow."""
import colorsys, os, struct
from PIL import Image

FONT = {"V": ["10001", "10001", "10001", "10001", "01010", "01010", "00100"],
        "I": ["111", "010", "010", "010", "010", "010", "111"],
        "C": ["01110", "10001", "10000", "10000", "10000", "10001", "01110"]}
img = Image.new("RGB", (32, 32), (0, 0, 0))
px = img.load()
x = 7                                              # "VIC": 5 + 1 + 3 + 1 + 5 = 15 wide, with a 2-pixel gap = 17, from x 7
for ch in "VIC":
    g = FONT[ch]
    for r, row in enumerate(g):
        for c, bit in enumerate(row):
            if bit == "1":
                px[x + c, 2 + r] = (255, 255, 255)
    x += len(g[0]) + 2
TOP, H, LEFT, W, T = 12, 18, 6, 20, 5              # the X: two strokes T wide, a hue per row
for r in range(H):
    col = tuple(int(255 * v) for v in colorsys.hsv_to_rgb(r / H * 0.83, 0.9, 1.0))
    a = round(r * (W - T) / (H - 1))
    for k in range(T):
        px[LEFT + a + k, TOP + r] = col
        px[LEFT + W - T - a + k, TOP + r] = col
here = os.path.dirname(os.path.abspath(__file__))
img.save(os.path.join(here, "logo-32.png"))
with open(os.path.join(here, "icon.rgb565"), "wb") as f:
    for y in range(32):
        for xx in range(32):
            r, g, b = px[xx, y]
            f.write(struct.pack("<H", (r >> 3) << 11 | (g >> 2) << 5 | (b >> 3)))
