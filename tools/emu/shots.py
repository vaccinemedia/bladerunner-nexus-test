"""Boot a build, step through title -> level intro -> interrogation and save
each screen as a PNG. Usage: python3 tools/emu/shots.py [v1|v2|next] [outdir]"""
import os, sys, time
from PIL import Image
from zrcp import boot, symbols

PALETTE = [(0, 0, 0), (0, 0, 205), (205, 0, 0), (205, 0, 205), (0, 205, 0), (0, 205, 205), (205, 205, 0), (205, 205, 205)]
BRIGHT = [(0, 0, 0), (0, 0, 255), (255, 0, 0), (255, 0, 255), (0, 255, 0), (0, 255, 255), (255, 255, 0), (255, 255, 255)]


def scr_png(z, path, scale=2):
    scr = z.rd(0x4000, 6912)
    img = Image.new("RGB", (256, 192))
    px = img.load()
    for y in range(192):
        row = ((y & 0xC0) << 5) | ((y & 7) << 8) | ((y & 0x38) << 2)
        for cx in range(32):
            attr = scr[6144 + (y >> 3) * 32 + cx]
            pal = BRIGHT if attr & 0x40 else PALETTE
            ink, paper = pal[attr & 7], pal[(attr >> 3) & 7]
            b = scr[row + cx]
            for bit in range(8):
                px[cx * 8 + bit, y] = ink if b & (0x80 >> bit) else paper
    img.resize((256 * scale, 192 * scale), Image.NEAREST).save(path)


if __name__ == "__main__":
    build = sys.argv[1] if len(sys.argv) > 1 else "next"
    out = sys.argv[2] if len(sys.argv) > 2 else f"/tmp/nexus-shots-{build}"
    os.makedirs(out, exist_ok=True)
    SYM = symbols(build)
    emu, z = boot(build, 10302)
    state = lambda: z.rd(SYM["game_state"])[0]

    def wait_for(s, timeout=30):
        t = time.time()
        while state() != s and time.time() - t < timeout:
            time.sleep(0.1)
        return state() == s

    try:
        wait_for(0); time.sleep(1.5)
        scr_png(z, f"{out}/1-title.png")
        while state() in (0, 6):
            z.cmd("send-keys-string 60 \" \"")
            time.sleep(0.5)
        while state() == 10:
            z.cmd("send-keys-string 60 \" \"")
            time.sleep(1.5)
        wait_for(1); time.sleep(1)
        scr_png(z, f"{out}/2-level-intro.png")
        z.cmd("send-keys-string 60 \" \"")
        wait_for(2); time.sleep(2)
        scr_png(z, f"{out}/3-interrogation.png")
        print("saved to", out)
    finally:
        emu.kill()
