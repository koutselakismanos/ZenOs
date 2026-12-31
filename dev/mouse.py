"""Holds one virtual mouse and obeys lines from a pipe: m X Y, d (button down), u (button up), s N (scroll)."""
import os, socket, struct, time
s = socket.socket(socket.AF_UNIX); s.connect(os.environ["XDG_RUNTIME_DIR"] + "/" + os.environ["WAYLAND_DISPLAY"])
def msg(o, op, *a):
    b = b""
    for x in a:
        if isinstance(x, str): e = x.encode() + b"\0"; b += struct.pack("I", len(e)) + e + b"\0" * (-len(e) % 4)
        else: b += struct.pack("i" if x < 0 else "I", x)
    s.sendall(struct.pack("II", o, (8 + len(b)) << 16 | op) + b)
msg(1, 1, 2); msg(1, 0, 3); time.sleep(.2); d = s.recv(65536); i = 0; name = None
while i < len(d):
    o, w = struct.unpack_from("II", d, i); n = w >> 16
    if o == 2 and w & 0xffff == 0:
        num, ln = struct.unpack_from("II", d, i + 8); f = d[i + 16:i + 16 + ln - 1].decode()
        if f == "zwlr_virtual_pointer_manager_v1": name = num
    i += n
msg(2, 0, name, "zwlr_virtual_pointer_manager_v1", 1, 4); msg(4, 0, 0, 5)
t = lambda: int(time.time() * 1000) & 0xffffffff
p = "/tmp/mouse"
if not os.path.exists(p): os.mkfifo(p)
while True:
    for l in open(p):
        a = l.split()
        if a[0] == "m": msg(5, 1, t(), int(a[1]), int(a[2]), 1440, 900)
        if a[0] in "du": msg(5, 2, t(), 272, int(a[0] == "d"))
        if a[0] == "s": msg(5, 3, t(), 0, int(a[1]) * 256 * 15)
        msg(5, 4)
