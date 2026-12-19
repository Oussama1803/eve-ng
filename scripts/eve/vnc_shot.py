#!/usr/bin/env python3
# Capture l'ecran d'un noeud VNC d'EVE-NG en PNG, sans client VNC (protocole RFB, encodage brut).
# A lancer sur EVE : python3 vnc_shot.py PORT_CONSOLE sortie.png   (ex. 32769)
# EVE-NG ne met pas de mot de passe VNC sur les noeuds : le script refuse sinon.
import socket, struct, sys, zlib
port, out = int(sys.argv[1]), sys.argv[2]
s = socket.create_connection(("127.0.0.1", port), timeout=15)
def rx(n):
    b = b""
    while len(b) < n:
        c = s.recv(n - len(b))
        if not c: raise EOFError
        b += c
    return b
ver = rx(12); s.sendall(b"RFB 003.008\n")
n = rx(1)[0]; types = rx(n)
if 1 not in types: sys.exit("auth requise: %r" % types)
s.sendall(b"\x01"); assert struct.unpack(">I", rx(4))[0] == 0
s.sendall(b"\x01")
w, h = struct.unpack(">HH", rx(4)); rx(16); rx(struct.unpack(">I", rx(4))[0])
s.sendall(struct.pack(">B3xBBBBHHHBBB3x", 0, 32, 24, 0, 1, 255, 255, 255, 16, 8, 0))
s.sendall(struct.pack(">BBH", 2, 0, 1) + struct.pack(">i", 0))
s.sendall(struct.pack(">BBHHHH", 3, 0, 0, 0, w, h))
fb = bytearray(w * h * 4)
while True:
    t = rx(1)[0]
    if t != 0:
        if t == 2: continue
        sys.exit("message inattendu %d" % t)
    rx(1); nr = struct.unpack(">H", rx(2))[0]
    for _ in range(nr):
        x, y, rw, rh, enc = struct.unpack(">HHHHi", rx(12))
        data = rx(rw * rh * 4)
        for r in range(rh):
            o = ((y + r) * w + x) * 4
            fb[o:o + rw * 4] = data[r * rw * 4:(r + 1) * rw * 4]
    break
rows = []
for r in range(h):
    row = bytearray(b"\x00")
    for p in range(w):
        o = (r * w + p) * 4
        row += bytes((fb[o + 2], fb[o + 1], fb[o]))
    rows.append(bytes(row))
raw = b"".join(rows)
def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
open(out, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
print("capture %dx%d -> %s" % (w, h, out))
