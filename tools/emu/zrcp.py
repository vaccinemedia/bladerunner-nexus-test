"""Minimal client for ZEsarUX's remote control protocol (ZRCP), plus a
helper that boots one of the builds with ZRCP enabled:
  v1, v2  out/nexus-v1.tap / out/nexus-v2.tap, loaded from tape on a 128K
          (MACHINE=P2A41 etc. to try another model)
  next    out/nexus.nex on a Next"""
import os, socket, subprocess, time

ZESARUX = "/Applications/zesarux.app/Contents/MacOS/zesarux"
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BUILDS = ("v1", "v2", "next")


class Z:
    def __init__(self, port):
        self.s = socket.create_connection(("127.0.0.1", port))
        self.s.settimeout(10)
        self.read_prompt()

    def read_prompt(self):
        buf = b""
        while not buf.endswith(b"command> ") and not buf.endswith(b"command@cpu-step> "):
            chunk = self.s.recv(65536)
            if not chunk:
                break
            buf += chunk
        return buf.decode(errors="replace")

    def cmd(self, c):
        self.s.sendall((c + "\n").encode())
        return self.read_prompt().rsplit("command", 1)[0].strip()

    def rd(self, addr, n=1):
        return bytes.fromhex(self.cmd(f"read-memory {addr} {n}").strip())


def symbols(build):
    sym = {}
    for line in open(os.path.join(REPO, "out", f"{build}.sym")):
        k, _, v = line.partition(": EQU ")
        if v:
            sym[k] = int(v, 16)
    return sym


def boot(build, port):
    """Start ZEsarUX running the given build; returns (process, Z)."""
    if build == "next":
        media = ["--machine", "TBBlue", "--snap", os.path.join(REPO, "out", "nexus.nex")]
        wait = 5
    else:
        media = ["--machine", os.environ.get("MACHINE", "128k"), "--tape", os.path.join(REPO, "out", f"nexus-{build}.tap")]
        wait = 9
    emu = subprocess.Popen([ZESARUX, "--noconfigfile", "--vo", "null", "--ao", "null",
                            "--enable-remoteprotocol", "--remoteprotocol-port", str(port)] + media,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(wait)
    return emu, Z(port)
