#!/usr/bin/env python3
"""crop.py FREEZE.ppm X Y W H OUT.png: cuts a rectangle, in real pixels, out of what grim saw."""
import struct, sys, zlib

src, x, y, w, h, out = sys.argv[1], *map(int, sys.argv[2:6]), sys.argv[6]
with open(src, "rb") as f:
    head = []
    while len(head) < 4:  # P6, width, height, 255
        head += f.readline().split(b"#")[0].split()
    width, height = int(head[1]), int(head[2])
    x, y = max(0, min(x, width - 1)), max(0, min(y, height - 1))
    w, h = max(1, min(w, width - x)), max(1, min(h, height - y))
    start, size = f.tell(), w * 3
    # Each row is stored as its difference from the row above (PNG's "Up" filter): much smaller files.
    high = int.from_bytes(b"\x80" * size, "big")
    above, rows = 0, []
    for row in range(y, y + h):
        f.seek(start + (row * width + x) * 3)
        line = int.from_bytes(f.read(size), "big")
        diff = ((line | high) - (above & ~high)) ^ ((line ^ ~above) & high)
        rows.append(b"\x02" + diff.to_bytes(size, "big"))
        above = line


def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))


with open(out, "wb") as f:
    f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(b"".join(rows), 6)) + chunk(b"IEND", b""))
