"""Minimal client for ZEsarUX's remote control protocol (ZRCP), plus a
helper that boots out/nexus.nex on the emulated Next with ZRCP enabled."""
import os, socket, subprocess, time

ZESARUX = "/Applications/zesarux.app/Contents/MacOS/zesarux"
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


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


def symbols():
    sym = {}
    for line in open(os.path.join(REPO, "out", "nexus.sym")):
        k, _, v = line.partition(": EQU ")
        if v:
            sym[k] = int(v, 16)
    return sym


def boot(port, wait=5):
    """Start ZEsarUX as a Next running out/nexus.nex; returns (process, Z)."""
    emu = subprocess.Popen([ZESARUX, "--noconfigfile", "--machine", "TBBlue", "--vo", "null", "--ao", "null",
                            "--enable-remoteprotocol", "--remoteprotocol-port", str(port),
                            "--snap", os.path.join(REPO, "out", "nexus.nex")],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(wait)
    return emu, Z(port)
