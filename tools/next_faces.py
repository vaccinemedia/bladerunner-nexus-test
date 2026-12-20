#!/usr/bin/env python3
"""Converts the painted subject portraits in assets/next/faces/ for the Next.

One portrait per subject name (in subj_names order, src/core/subjects.asm),
named after the first name in lower case, plus mirror.jpg for level 25.
Each is cropped to 2:3 and scaled to the dossier size, 96x144; the Next
draws the 64x96 interrogation face from it by dropping every third row and
column. Writes:

  src/next/faces.bin     every face's rows, 85 to an 8K page (no row crosses
                         a page), faces one after another
  src/next/face_pal.bin  each face's 256-colour palette (512 bytes, Next
                         9-bit: RRRGGGBB then the low blue bit), then each
                         face's red eye-flash colours for entries 224-255
  src/next/faces_size.inc  sizes, for placing the data
  src/next/faces.inc     where each face starts
  src/next/face_zoom.inc where each face's eye close-up comes from
  out/faces_preview.png  every face at both sizes, and flashing

Colours 0-31 are left to the console drawn round the face; the face uses
32-223, and pixels in a band across the eyes get palette entries 224-255 of
their own, so the eye flash only has to rewrite those 32 colours.
"""
import os
import re

from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), ".."))
W, H = 96, 144
ROWS_PER_PAGE = 8192 // W                # 85
# The point between each face's eyes (found with OpenCV's eye detector on the
# paintings, checked and corrected by hand). The flash band and the close-up
# (src/next/eye_zoom.asm) are placed round it.
EYES = {"kira": (50, 46), "leon": (49, 49), "yuki": (49, 49), "cole": (48, 53), "reina": (48, 48),
        "dana": (52, 45), "alex": (51, 52), "nash": (48, 48), "jude": (50, 53), "mira": (50, 49),
        "anja": (49, 43), "sev": (49, 40), "iris": (49, 47), "marco": (48, 47), "tess": (48, 57),
        "omar": (48, 43), "lena": (49, 45), "kai": (48, 48), "noor": (50, 46), "vic": (47, 39),
        "esme": (48, 48), "bram": (47, 49), "suni": (49, 47), "hale": (50, 42), "pia": (49, 52),
        "gil": (47, 47), "zoe": (51, 52), "ivo": (48, 53), "ruth": (48, 48), "eden": (48, 48),
        "toma": (49, 44), "ada": (50, 44), "mirror": (47, 43)}
EYE_BAND = (35, 8)                       # flash band, round the eyes
ZOOM = (32, 16)                          # close-up, round the eyes
UI_COLOURS = 32                          # Layer 2 colours 0-31 are the console's (tools/next_ui.py)
EYE_BASE = 224
SEE_THROUGH = 0xE3                       # the Next's transparent colour


def names():
    src = open(os.path.join(ROOT, "src", "core", "subjects.asm")).read()
    return [n.split()[0].lower() for n in re.findall(r'SNAME "([^"]+)"', src)] + ["mirror"]


def rgb333(c):
    r, g, b = (round(v * 7 / 255) for v in c)
    if (r << 5 | g << 2 | b >> 1) == SEE_THROUGH:
        g = 1
    return r, g, b


def quantize(im, n):
    q = im.quantize(colors=n, method=Image.MEDIANCUT, dither=Image.FLOYDSTEINBERG)
    pal = q.getpalette()[:n * 3]
    pal += [0] * (n * 3 - len(pal))
    return list(q.getdata()), [rgb333(pal[i:i + 3]) for i in range(0, n * 3, 3)]


def around(name, size):
    """(x, y) of a size (w, h) box centred between the face's eyes, kept on the face."""
    (cx, cy), (w, h) = EYES[name], size
    return min(max(cx - w // 2, 0), W - w), min(max(cy - h // 2, 0), H - h)


def convert(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    cw = h * 2 // 3
    im = im.crop(((w - cw) // 2, 0, (w + cw) // 2, h)).resize((W, H), Image.LANCZOS)
    body, body_pal = quantize(im, EYE_BASE - UI_COLOURS)
    body = [UI_COLOURS + i for i in body]
    x, y = around(os.path.splitext(os.path.basename(path))[0], EYE_BAND)
    box = (x, y, x + EYE_BAND[0], y + EYE_BAND[1])
    eyes, eye_pal = quantize(im.crop(box), 256 - EYE_BASE)
    bw = box[2] - box[0]
    pix = body
    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            pix[y * W + x] = EYE_BASE + eyes[(y - box[1]) * bw + (x - box[0])]
    # The darkest sixth or so of the band (pupils, irises, lashes) glows red
    lums = sorted(lum(eye_pal[i]) for i in eyes)
    dark = lums[len(lums) * 3 // 20]
    flash = [glow(c) if lum(c) <= dark else c for c in eye_pal]
    return pix, [(0, 0, 0)] * UI_COLOURS + body_pal + eye_pal, flash


def lum(c):
    r, g, b = c
    return 0.3 * r + 0.59 * g + 0.11 * b


def glow(c):
    r, g, b = c
    return (min(7, max(5, r + 4)), round(g * 0.2), round(b * 0.2))


def pal_bytes(pal):
    out = bytearray()
    for r, g, b in pal:
        out += bytes((r << 5 | g << 2 | b >> 1, b & 1))
    return out


def to_rgb(pix, pal, w, h):
    im = Image.new("RGB", (w, h))
    im.putdata([tuple(v * 255 // 7 for v in pal[i]) for i in pix])
    return im


def small(pix):
    return [pix[y * W + x] for y in range(H) if y % 3 != 2 for x in range(W) if x % 3 != 2]


def write_zoom():
    with open(os.path.join(ROOT, "src", "next", "face_zoom.inc"), "w") as fh:
        fh.write("; Written by tools/next_faces.py\n")
        fh.write(f"ZOOM_W          EQU {ZOOM[0]}\n")
        fh.write(f"ZOOM_H          EQU {ZOOM[1]}\n")
        fh.write("; Per face: column and row of the eye close-up's top left\n")
        fh.write("face_zoom:\n")
        for n in names():
            fh.write("    DB {}, {}\n".format(*around(n, ZOOM)))


def main():
    faces = []
    for n in names():
        faces.append(convert(os.path.join(ROOT, "assets", "next", "faces", n + ".jpg")))

    data, table = bytearray(), []
    for pix, _, _ in faces:
        for y in range(H):
            if (len(data) % 8192) // W == ROWS_PER_PAGE:
                data += bytes(8192 - len(data) % 8192)
            if y == 0:
                table.append((len(data) // 8192, len(data) % 8192, (len(data) % 8192) // W))
            data += bytes(pix[y * W:(y + 1) * W])
    pages = (len(data) + 8191) // 8192
    with open(os.path.join(ROOT, "src", "next", "faces.bin"), "wb") as fh:
        fh.write(data)

    pal = bytearray()
    for _, p, _ in faces:
        pal += pal_bytes(p)
    for _, _, f in faces:
        pal += pal_bytes(f)
    with open(os.path.join(ROOT, "src", "next", "face_pal.bin"), "wb") as fh:
        fh.write(pal)

    with open(os.path.join(ROOT, "src", "next", "faces_size.inc"), "w") as fh:
        fh.write("; Written by tools/next_faces.py\n")
        fh.write(f"FACE_COUNT      EQU {len(faces)}\n")
        fh.write(f"FACE_W          EQU {W}\n")
        fh.write(f"FACE_H          EQU {H}\n")
        fh.write(f"FACE_ROWS_PAGE  EQU {ROWS_PER_PAGE}\n")
        fh.write(f"FACE_PAGES      EQU {pages}\n")
        fh.write(f"FACE_EYE_BASE   EQU {EYE_BASE}\n")
    with open(os.path.join(ROOT, "src", "next", "faces.inc"), "w") as fh:
        fh.write("; Written by tools/next_faces.py\n")
        fh.write("; Per face: 8K page from FACES_PAGE, offset in that page, row in that page\n")
        fh.write("face_tab:\n")
        for page, off, row in table:
            fh.write(f"    DB {page}\n    DW {off}\n    DB {row}\n")
    write_zoom()

    scale, gap = 2, 8
    cols = 6
    cell_w, cell_h = (W + gap + 64 + gap + 64) * scale + gap, H * scale + gap
    rows = (len(faces) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cell_w + gap, rows * cell_h + gap))
    for i, (pix, p, f) in enumerate(faces):
        x, y = gap + (i % cols) * cell_w, gap + (i // cols) * cell_h
        sheet.paste(to_rgb(pix, p, W, H).resize((W * scale, H * scale), Image.NEAREST), (x, y))
        sp = small(pix)
        sheet.paste(to_rgb(sp, p, 64, 96).resize((64 * scale, 96 * scale), Image.NEAREST), (x + (W + gap) * scale, y))
        sheet.paste(to_rgb(sp, p[:EYE_BASE] + f, 64, 96).resize((64 * scale, 96 * scale), Image.NEAREST),
                    (x + (W + gap + 64 + gap) * scale, y))
    os.makedirs(os.path.join(ROOT, "out"), exist_ok=True)
    sheet.save(os.path.join(ROOT, "out", "faces_preview.png"))
    print(f"{len(faces)} faces, {len(data)} bytes in {pages} pages, palettes {len(pal)} bytes")


if __name__ == "__main__":
    main()
