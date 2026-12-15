#!/usr/bin/env python3
"""Take a screenshot of a running QEMU guest through its HMP monitor socket and save it as PNG.

Usage: screendump.py SOCKET OUT.png
QEMU writes the screen as PPM (HMP `screendump FILE`, QEMU docs S29); this converts it to PNG with the standard
library only (zlib + struct), so the spike needs no imaging package. Spike code.
"""
import os
import socket
import struct
import sys
import time
import zlib


def hmp(sock_path: str, command: str, timeout: float = 30.0) -> str:
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.settimeout(timeout)
    s.connect(sock_path)
    buf = b""
    while b"(qemu)" not in buf:          # banner and first prompt
        buf += s.recv(4096)
    s.sendall(command.encode() + b"\n")
    out = b""
    while out.count(b"(qemu)") < 1:      # the command's output ends at the next prompt
        chunk = s.recv(4096)
        if not chunk:
            break
        out += chunk
    s.close()
    return out.decode(errors="replace")


def read_ppm(path: str):
    data = open(path, "rb").read()
    tokens, pos = [], 0
    while len(tokens) < 4:
        while data[pos:pos + 1].isspace():
            pos += 1
        if data[pos:pos + 1] == b"#":
            pos = data.index(b"\n", pos) + 1
            continue
        start = pos
        while not data[pos:pos + 1].isspace():
            pos += 1
        tokens.append(data[start:pos])
    if tokens[0] != b"P6" or tokens[3] != b"255":
        raise ValueError(f"unsupported PPM header {tokens!r}")
    w, h = int(tokens[1]), int(tokens[2])
    pixels = data[pos + 1:pos + 1 + w * h * 3]
    return w, h, pixels


def write_png(path: str, w: int, h: int, rgb: bytes) -> None:
    def chunk(kind: bytes, body: bytes) -> bytes:
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)

    raw = b"".join(b"\x00" + rgb[y * w * 3:(y + 1) * w * 3] for y in range(h))
    with open(path, "wb") as fh:
        fh.write(b"\x89PNG\r\n\x1a\n")
        fh.write(chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)))
        fh.write(chunk(b"IDAT", zlib.compress(raw, 6)))
        fh.write(chunk(b"IEND", b""))


def main() -> int:
    sock_path, out_png = sys.argv[1], sys.argv[2]
    ppm = out_png[:-4] + ".ppm" if out_png.endswith(".png") else out_png + ".ppm"
    if os.path.exists(ppm):
        os.remove(ppm)
    reply = hmp(sock_path, f"screendump {ppm}")
    for _ in range(20):                   # wait until the file stops growing
        if os.path.exists(ppm) and os.path.getsize(ppm) > 0:
            size = os.path.getsize(ppm)
            time.sleep(0.5)
            if os.path.getsize(ppm) == size:
                break
        time.sleep(0.5)
    if not os.path.exists(ppm):
        print(f"screendump failed: {reply.strip()}", file=sys.stderr)
        return 1
    w, h, px = read_ppm(ppm)
    write_png(out_png, w, h, px)
    os.remove(ppm)
    print(f"screenshot {out_png} {w}x{h}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
