#!/usr/bin/env python3
"""Convert a picture to a Spectrum Next Layer 2 screen: 256x192, one byte per
pixel, with a 256-entry 9-bit (RGB333) palette.
Writes OUT.bin (49152 bytes, rows top to bottom) and OUT.pal (512 bytes, the
two bytes per entry that NEXTREG #44 takes: RRRGGGBB, then the low blue bit).
Usage: python3 tools/img_to_l2.py picture.png src/next/title_l2"""
import sys
from PIL import Image

TRANSPARENT = 0xE3               # Layer 2's transparency colour (RGB332)

src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGB").resize((256, 192), Image.LANCZOS)
q = im.quantize(256, method=Image.MEDIANCUT, dither=Image.NONE)
pal = q.getpalette()[:768]
pal += [0] * (768 - len(pal))
data = bytearray()
for i in range(256):
    r, g, b = (round(c * 7 / 255) for c in pal[i * 3:i * 3 + 3])
    if (r << 5) | (g << 2) | (b >> 1) == TRANSPARENT:
        g = 1
    data += bytes([(r << 5) | (g << 2) | (b >> 1), b & 1])
open(out + ".pal", "wb").write(data)
open(out + ".bin", "wb").write(bytes(q.getdata()))
print(f"{out}.bin: 49152 bytes, {len(set(q.getdata()))} colours")
