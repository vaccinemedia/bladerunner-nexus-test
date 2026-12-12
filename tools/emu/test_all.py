"""Play every build in parallel: a full run with correct verdicts (all 25
levels, glitches, mirror ending), a run of wrong verdicts (game over,
high score entry) and a check of the replies from both dialogue pools.
Takes about six minutes.
Usage: python3 tools/emu/test_all.py [seconds]"""
import os, subprocess, sys
from zrcp import BUILDS

HERE = os.path.dirname(os.path.abspath(__file__))
secs = sys.argv[1] if len(sys.argv) > 1 else "330"
runs = []
for i, build in enumerate(BUILDS):
    runs.append(["--build", build, secs, "--port", str(10320 + 2 * i)])
    runs.append(["--build", build, "100", "--wrong", "--port", str(10321 + 2 * i)])
procs = [subprocess.Popen([sys.executable, os.path.join(HERE, "play.py")] + r, stdout=subprocess.PIPE, text=True)
         for r in runs]
procs += [subprocess.Popen([sys.executable, os.path.join(HERE, "dialogue.py"), build, "16", str(10340 + i)],
                           stdout=subprocess.PIPE, text=True) for i, build in enumerate(BUILDS)]
failed = False
for p in procs:
    out = p.communicate()[0].strip()
    print(out, flush=True)
    first = out.splitlines()[0] if out else ""
    if p.returncode or ("rounds=" in first and "wrong]" not in first and ("wrong=0" not in first or "25]" not in first)):
        failed = True
print("FAILED" if failed else "all builds passed")
sys.exit(1 if failed else 0)
