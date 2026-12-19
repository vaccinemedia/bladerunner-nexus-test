"""Ask questions in a running build and check every reply the game prints
against the source: at the first subject's difficulty every reply must be a
base-pool line for the subject's real type; with the difficulty forced to
the top tier, every reply must be a base- or hard-pool line of that type,
mostly hard; with every topic guarded, every reply must be one of that
type's deflections.
Usage: python3 tools/emu/dialogue.py [v1|v2|next] [asks per phase] [port]"""
import os, re, sys, time
from zrcp import boot, symbols

SUBJ_DIFFICULTY = 5
CORE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "src", "core")

strings = {}
for name in ("data_text.asm", "strings5.asm", "dialogue_base.asm", "dialogue_hard.asm"):
    for m in re.finditer(r"^(\w+):\s*DB (.*)$", open(os.path.join(CORE, name)).read(), re.M):
        s = ""
        for tok in re.findall(r'"[^"]*"|\b\d+\b', m.group(2)):
            s += tok[1:-1] if tok.startswith('"') else {"1": "\x01", "2": "\x02", "0": ""}[tok]
        strings[m.group(1)] = s
nouns = [v for k, v in strings.items() if re.match(r"n\d+_\d$", k)]


def pool(prefix, t):
    out = set()
    for k, v in strings.items():
        if re.match(rf"{prefix}_[a-z]+_{t}\d+$", k):
            for n in (nouns if "\x01" in v else [""]):
                e = v.replace("\x01", n)
                out.add(e[:1].upper() + e[1:])
    return out


POOLS = {(p, t): pool(p, t) for p in ("ir", "hr") for t in "ha"}
for t in "ha":
    POOLS[("gd", t)] = {v for k, v in strings.items() if re.match(rf"gd{t}_\d+$", k)}

build = sys.argv[1] if len(sys.argv) > 1 else "next"
asks = int(sys.argv[2]) if len(sys.argv) > 2 else 20
SYM = symbols(build)
emu, z = boot(build, int(sys.argv[3]) if len(sys.argv) > 3 else 10330)
st = lambda: z.rd(SYM["game_state"])[0]
key = lambda c: z.cmd(f"send-keys-string 60 {c}")
failed = False
try:
    t = time.time() + 40
    while st() != 2 and time.time() < t:
        key(" "); time.sleep(0.5)
    human = z.rd(SYM["current_subject"])[0] == 0
    t_ = "ha"[not human]
    z.cmd(f"write-memory {SYM['guard_mask']} 0 0")
    for phase, prefix in (("base", "ir"), ("hard", "hr"), ("guarded", "gd")):
        if phase == "hard":
            z.cmd(f"write-memory {SYM['current_subject'] + SUBJ_DIFFICULTY} 5")
        if phase == "guarded":
            z.cmd(f"write-memory {SYM['guard_mask']} 255 255")
        ok = bad = hard = 0
        for i in range(asks):
            for c in "qaop"[i % 4] * (i % 3 + 1) + " ":
                key(c); time.sleep(0.15)
            z.cmd("send-keys-ascii 60 13"); time.sleep(1.2)
            if st() != 2:
                break
            raw = z.rd(SYM["response_buffer"], 128)
            reply = raw[:raw.index(0)].decode("latin-1")
            if reply in POOLS[(prefix, t_)]:
                ok += 1
                hard += prefix == "hr"
            elif phase == "hard" and reply in POOLS[("ir", t_)]:
                ok += 1
            else:
                bad += 1
                where = [k for k, v in POOLS.items() if reply in v]
                print(f"  {phase}: unexpected reply {reply!r} (found in {where})")
        print(f"[{build}] {'human' if human else 'android'} subject, {phase} pool: {ok} correct, {bad} wrong")
        failed |= bad > 0 or ok == 0 or (phase == "hard" and hard * 2 < ok)
finally:
    emu.kill()
sys.exit(1 if failed else 0)
