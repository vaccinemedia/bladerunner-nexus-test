"""Play a build in ZEsarUX: random probing, then the correct verdict (or the
wrong one with --wrong). Reports levels reached and music mode per state.
Usage: python3 tools/emu/play.py SECONDS [--build v1|v2|next] [--wrong] [--port N]"""
import argparse, random, time
from zrcp import boot, symbols

ap = argparse.ArgumentParser()
ap.add_argument("seconds", type=float)
ap.add_argument("--build", default="next")
ap.add_argument("--wrong", action="store_true")
ap.add_argument("--port", type=int, default=10310)
args = ap.parse_args()

SYM = symbols(args.build)
emu, z = boot(args.build, args.port)
st = lambda: z.rd(SYM["game_state"])[0]
mode = lambda: z.rd(SYM["music_mode"])[0]
key = lambda c: z.cmd(f"send-keys-string 60 {c}")
modes, levels = {}, set()
rounds = wrong = 0
try:
    end = time.time() + args.seconds
    while time.time() < end:
        s = st()
        modes.setdefault(s, set()).add(mode())
        if s == 2:
            t = time.time() + random.uniform(3, 5)
            while time.time() < t and st() == 2:
                modes[2].add(mode())
                c = random.choice("qaop e")
                z.cmd("send-keys-ascii 60 13") if c == "e" else key(c)
                time.sleep(0.4)
            if st() != 2:
                continue
            levels.add(z.rd(SYM["level_num"])[0])
            human = z.rd(SYM["current_subject"])[0] == 0
            key("h" if human != args.wrong else "r")
            time.sleep(1.5)
            rounds += 1
            wrong += z.rd(SYM["verdict_correct"])[0] == 0
            modes.setdefault(st(), set()).add(mode())
            key(" ")
        elif s == 6:
            key("ABC"); time.sleep(0.6); z.cmd("send-keys-ascii 60 13"); time.sleep(0.6); key(" "); time.sleep(0.5)
        else:
            key(" " if s != 8 else "y"); time.sleep(0.4)
    regs = z.cmd("get-registers")
    print(f"[{args.build}{' wrong' if args.wrong else ''}] rounds={rounds} wrong={wrong} levels={sorted(levels)}")
    print("music modes per state:", {k: sorted(v) for k, v in sorted(modes.items())})
    print(regs[:52], "IM2" in regs)
finally:
    emu.kill()
