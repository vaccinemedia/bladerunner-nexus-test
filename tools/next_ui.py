#!/usr/bin/env python3
"""The Next's full-colour game screens: the console drawn on Layer 2 behind
the level intro and interrogation screens, and the softer colours the
ordinary screen's text is shown in on top of it.

Layer 2 colours 0-31 belong to the console (faces use 32-255). Each screen
is a short list of shapes, drawn by the Next itself:

  rect  x, y, w, h, colour
  ramp  x, y, w, h, first colour, rows per step, scanlines
        colour goes up one shade every "rows per step" rows; with scanlines,
        each shade is a pair of colours and odd rows take the darker one

Writes src/next/ui_data.inc, src/next/ui_gauge.inc for the gauges and the
eye close-up, and src/next/ui_closing.inc for the verdict, game over and
high score screens. With captured screens (6912-byte .scr files of
the ordinary screen, e.g. from tools/emu), also renders previews:

  python3 tools/next_ui.py [intro.scr interrogation.scr]
"""
import os
import sys

from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), ".."))
SEE_THROUGH = (7, 1, 3)                  # #E3, the Next's transparent colour

# ---- Console colours (Layer 2 0-31), RGB 0-7 each ----
PAL = [(0, 0, 0)] * 32
GLASS = 1                                # 6 shades, each normal + scanline
for i, c in enumerate([(0, 0, 1), (0, 1, 1), (0, 1, 2), (1, 1, 2), (1, 2, 2), (1, 2, 3)]):
    PAL[GLASS + 2 * i] = c
    PAL[GLASS + 2 * i + 1] = tuple(max(0, v - 1) if v else 0 for v in c)
METAL = 13                               # 6 shades, dark to light
for i, c in enumerate([(1, 1, 1), (1, 1, 2), (2, 2, 2), (2, 2, 3), (3, 3, 4), (5, 5, 6)]):
    PAL[METAL + i] = c
GLOW, GLOW_DIM = 19, 20
PAL[GLOW], PAL[GLOW_DIM] = (2, 6, 7), (0, 3, 4)
AMBER, RED_LED, GREEN_LED, LED_OFF = 21, 22, 23, 24
PAL[AMBER], PAL[RED_LED], PAL[GREEN_LED], PAL[LED_OFF] = (7, 4, 0), (6, 0, 0), (0, 6, 1), (1, 0, 0)
BG = 25                                  # 4 shades of near-black
for i, c in enumerate([(0, 0, 0), (0, 0, 1), (0, 0, 1), (0, 1, 1)]):
    PAL[BG + i] = c
LIME, YELLOW, GAUGE_RED = 29, 30, 31      # the gauges; GAUGE_RED flickers
PAL[LIME], PAL[YELLOW], PAL[GAUGE_RED] = (4, 6, 0), (7, 6, 0), (7, 1, 0)
GAUGE_RED_DIM = (4, 0, 0)

# ---- Gauges: one colour per pixel along the bar, green to red. The 128K
# turns a bar yellow at 6 cells and red at 12; these bands keep those points.
GAUGE_PX = 17 * 8
GAUGE_ROW = [GREEN_LED] * 32 + [LIME] * 16 + [YELLOW] * 24 + [AMBER] * 24 + [GAUGE_RED] * 40
assert len(GAUGE_ROW) == GAUGE_PX
GAUGE_TRACK, GAUGE_NEEDLE = METAL, GLOW


def rect(x, y, w, h, c):
    return ("rect", x, y, w, h, c)


def ramp(x, y, w, h, c, step, scan=0):
    return ("ramp", x, y, w, h, c, step, scan)


def strip(y, x=0, w=256):
    """Horizontal bevelled metal bar, one character row tall."""
    return [rect(x, y, w, 1, METAL + 5), rect(x, y + 1, w, 1, METAL + 3),
            ramp(x, y + 2, w, 4, METAL + 2, 2), rect(x, y + 6, w, 1, METAL + 1), rect(x, y + 7, w, 1, METAL)]


def vstrip(x, y, h):
    return [rect(x, y, 1, h, METAL + 5), rect(x + 1, y, 1, h, METAL + 3), rect(x + 2, y, 4, h, METAL + 2),
            rect(x + 6, y, 1, h, METAL + 1), rect(x + 7, y, 1, h, METAL)]


def leds(x, y, colours):
    out = []
    for i, c in enumerate(colours):
        out += [rect(x + i * 6, y, 3, 2, c)]
    return out


INTERROGATION = (
    [ramp(0, 0, 256, 8, BG, 2)]
    + [rect(0, 7, 256, 1, GLOW_DIM)]
    + strip(8) + leds(222, 11, [GREEN_LED, AMBER, LED_OFF, LED_OFF, RED_LED])
    + vstrip(64, 16, 96)
    + [ramp(72, 16, 184, 96, GLASS, 16, 1), rect(72, 16, 184, 1, GLOW_DIM), rect(72, 79, 184, 1, GLOW_DIM)]
    + strip(112)
    + [ramp(0, 120, 256, 40, GLASS, 8, 1), rect(0, 127, 256, 1, GLOW_DIM)]
    + strip(160)
    + [ramp(0, 168, 256, 24, BG, 6)]
)

DOSSIER = (
    [ramp(0, 0, 256, 192, BG, 48)]
    + strip(0)
    + [rect(0, 8, 256, 8, METAL), rect(0, 16, 256, 1, GLOW)]
    + [rect(5, 21, 102, 150, GLOW_DIM), rect(6, 22, 100, 148, GLOW), rect(7, 23, 98, 146, 0)]
    + [ramp(108, 32, 144, 112, GLASS, 20, 1), rect(108, 32, 144, 1, GLOW_DIM), rect(108, 143, 144, 1, GLOW_DIM),
       rect(108, 32, 1, 112, GLOW_DIM), rect(251, 32, 1, 112, GLOW_DIM)]
    + leds(108, 150, [GREEN_LED, AMBER, LED_OFF])
    + strip(176)
)

# ---- The closing screens: verdict, game over, new high score, high scores.
# Their text is the 128K's, on see-through paper. ----
def banner(y, c):
    """A lit band behind a headline: y is its first line, 18 tall."""
    return [rect(0, y, 256, 1, GLOW_DIM), rect(0, y + 1, 256, 16, c), rect(0, y + 17, 256, 1, GLOW_DIM)]


def glass(x, y, w, h, step):
    return [ramp(x, y, w, h, GLASS, step, 1), rect(x, y, w, 1, GLOW_DIM), rect(x, y + h - 1, w, 1, GLOW_DIM),
            rect(x, y, 1, h, GLOW_DIM), rect(x + w - 1, y, 1, h, GLOW_DIM)]


def closing(*shapes):
    return [ramp(0, 0, 256, 192, BG, 48)] + strip(0) + strip(176) + leds(222, 3, [GREEN_LED, AMBER, LED_OFF]) + \
        [s for group in shapes for s in group]


VERDICT_FACE = (2, 50)                   # the subject's face, interrogation size
fx, fy = VERDICT_FACE
VERDICT = closing(
    [rect(fx - 2, fy - 2, 68, 100, GLOW), rect(fx - 1, fy - 1, 66, 98, 0)],
    glass(68, 56, 184, 88, 22))
BANNER_RIGHT, BANNER_WRONG = banner(27, GREEN_LED), banner(27, RED_LED)
GAMEOVER = closing(banner(35, RED_LED), glass(64, 72, 128, 48, 12))
NEW_HIGH = closing(banner(27, AMBER), glass(40, 50, 176, 76, 19))
HISCORES = closing([rect(72, 12, 112, 1, GLOW_DIM), rect(72, 27, 112, 1, GLOW_DIM)], glass(24, 28, 208, 104, 26))

# ---- The ordinary screen's colours on the console ----
# ULA palette: ink 0-7, bright ink 8-15, paper 16-23, bright paper 24-31.
# Black is see-through, and so is plain green paper, which the core uses
# only for the divider bars: the metal strips show through instead.
ULA_INK = [None, (0, 1, 5), (5, 1, 1), (5, 1, 5), (1, 5, 2), (1, 5, 6), (6, 5, 1), (5, 5, 6)]
ULA_BRIGHT = [None, (2, 3, 7), (7, 2, 2), (7, 3, 7), (3, 7, 4), (3, 7, 7), (7, 6, 2), (7, 7, 7)]
ULA_PAPER = [None, (0, 0, 4), (4, 0, 0), (4, 0, 4), None, (0, 4, 5), (5, 4, 0), (5, 5, 5)]
ULA_BPAPER = [None, (1, 2, 6), (7, 1, 1), (6, 1, 6), (1, 6, 3), (1, 6, 6), (7, 5, 0), (6, 6, 7)]
ULA = ULA_INK + ULA_BRIGHT + ULA_PAPER + ULA_BPAPER


def rgb8(c):
    return tuple(v * 255 // 7 for v in c)


def byte333(c):
    r, g, b = c
    return r << 5 | g << 2 | b >> 1


def render(shapes):
    px = [[0] * 256 for _ in range(192)]
    for s in shapes:
        x, y, w, h = s[1:5]
        for r in range(h):
            if s[0] == "rect":
                c = s[5]
            else:
                c0, step, scan = s[5:]
                c = c0 + (r // step) * (2 if scan else 1) + (r & 1 if scan else 0)
            for i in range(w):
                px[y + r][x + i] = c
    return px


def overlay(img, scr):
    """Draws a captured ordinary screen over img with the console colours."""
    p = img.load()
    for y in range(192):
        row = ((y & 0xC0) << 5) | ((y & 7) << 8) | ((y & 0x38) << 2)
        for cx in range(32):
            a = scr[6144 + (y >> 3) * 32 + cx]
            b = scr[row + cx]
            br = 8 if a & 0x40 else 0
            ink, paper = ULA[(a & 7) + br], ULA[16 + ((a >> 3) & 7) + br]
            for bit in range(8):
                c = ink if b & (0x80 >> bit) else paper
                if c is not None:
                    p[cx * 8 + bit, y] = rgb8(c)


def preview(shapes, scr, face, face_xy, path):
    px = render(shapes)
    img = Image.new("RGB", (256, 192))
    p = img.load()
    for y in range(192):
        for x in range(256):
            p[x, y] = rgb8(PAL[px[y][x]])
    if face:
        img.paste(face, face_xy)
    if scr:
        overlay(img, scr)
    img.resize((768, 576), Image.NEAREST).save(path)


def asm_list(name, shapes):
    out = [f"{name}:"]
    for s in shapes:
        x, y, w, h = s[1:5]
        w &= 255
        if s[0] == "rect":
            out.append(f"    DB UI_RECT, {x}, {y}, {w}, {h}, {s[5]}")
        else:
            out.append(f"    DB UI_RAMP, {x}, {y}, {w}, {h}, {s[5]}, {s[6]}, {s[7]}")
    out.append("    DB UI_END")
    return out


def main():
    for c in PAL + [c for c in ULA if c]:
        assert c != SEE_THROUGH
    lines = ["; Written by tools/next_ui.py", "UI_END   EQU 0", "UI_RECT  EQU 1", "UI_RAMP  EQU 2",
             "UI_COLOURS EQU 32", "; Layer 2 colours 0-31: RRRGGGBB, low blue bit", "ui_l2_pal:"]
    for c in PAL:
        lines.append(f"    DB {byte333(c)}, {c[2] & 1}")
    lines.append("; Ordinary screen colours over the console (see-through where 227)")
    lines.append("ui_ula_pal:")
    lines.append("    DB " + ", ".join(str(byte333(c) if c else 227) for c in ULA))
    lines += asm_list("ui_interrogation", INTERROGATION)
    lines += asm_list("ui_dossier", DOSSIER)
    with open(os.path.join(ROOT, "src", "next", "ui_data.inc"), "w") as fh:
        fh.write("\n".join(lines) + "\n")

    lines = ["; Written by tools/next_ui.py", f"UI_FRAME EQU {GLOW_DIM}",
             f"UI_TRACK EQU {GAUGE_TRACK}", f"UI_NEEDLE EQU {GAUGE_NEEDLE}",
             f"UI_GAUGE_RED EQU {GAUGE_RED}", f"UI_RED_HI EQU {byte333(PAL[GAUGE_RED])}",
             f"UI_RED_LO EQU {byte333(GAUGE_RED_DIM)}", "; Gauge colours along the bar, one per pixel",
             "ui_gauge_row:"]
    for i in range(0, GAUGE_PX, 17):
        lines.append("    DB " + ", ".join(str(c) for c in GAUGE_ROW[i:i + 17]))
    with open(os.path.join(ROOT, "src", "next", "ui_gauge.inc"), "w") as fh:
        fh.write("\n".join(lines) + "\n")

    lines = ["; Written by tools/next_ui.py", f"VERDICT_FACE_X EQU {VERDICT_FACE[0]}",
             f"VERDICT_FACE_Y EQU {VERDICT_FACE[1]}"]
    lines += asm_list("ui_verdict", VERDICT)
    lines += asm_list("ui_banner_right", BANNER_RIGHT)
    lines += asm_list("ui_banner_wrong", BANNER_WRONG)
    lines += asm_list("ui_gameover", GAMEOVER)
    lines += asm_list("ui_new_high", NEW_HIGH)
    lines += asm_list("ui_hiscores", HISCORES)
    with open(os.path.join(ROOT, "src", "next", "ui_closing.inc"), "w") as fh:
        fh.write("\n".join(lines) + "\n")

    if len(sys.argv) == 3:
        sys.path.insert(0, os.path.dirname(__file__))
        import next_faces as nf
        pix, pal, _ = nf.convert(os.path.join(ROOT, "assets", "next", "faces", "kira.jpg"))
        big = nf.to_rgb(pix, pal, nf.W, nf.H)
        small = nf.to_rgb(nf.small(pix), pal, 64, 96)
        os.makedirs(os.path.join(ROOT, "out"), exist_ok=True)
        intro, interro = (open(a, "rb").read() for a in sys.argv[1:])
        preview(DOSSIER, intro, big, (8, 24), os.path.join(ROOT, "out", "ui_dossier.png"))
        preview(INTERROGATION, interro, small, (0, 16), os.path.join(ROOT, "out", "ui_interrogation.png"))
        print("previews in out/ui_*.png")


if __name__ == "__main__":
    main()
