"""Boot a build and report CPU state, game state and music mode every few
seconds. Usage: python3 tools/emu/smoke.py [v1|v2|next] [seconds]"""
import sys, time
from zrcp import boot, symbols

build = sys.argv[1] if len(sys.argv) > 1 else "next"
SYM = symbols(build)
emu, z = boot(build, 10300)
try:
    for i in range(int(sys.argv[2]) // 4 if len(sys.argv) > 2 else 4):
        time.sleep(4)
        r = z.cmd("get-registers")
        print(f"{(i + 1) * 4:3d}s", r[:52], "IM2" if "IM2" in r else "IM?",
              "state", z.rd(SYM["game_state"])[0], "music", z.rd(SYM["music_mode"])[0], flush=True)
finally:
    emu.kill()
