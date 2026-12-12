"""Boot the NEX and report CPU state, game state and music mode every few
seconds. Usage: python3 tools/emu/smoke.py [seconds]"""
import sys, time
from zrcp import boot, symbols

SYM = symbols()
emu, z = boot(10300)
try:
    for i in range(int(sys.argv[1]) // 4 if len(sys.argv) > 1 else 4):
        time.sleep(4)
        r = z.cmd("get-registers")
        print(f"{(i + 1) * 4:3d}s", r[:52], "IM2" if "IM2" in r else "IM?",
              "state", z.rd(SYM["game_state"])[0], "music", z.rd(SYM["music_mode"])[0], flush=True)
finally:
    emu.kill()
