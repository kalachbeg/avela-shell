#!/usr/bin/env python3
"""Draws grain-fine.png, the grain of the noisy glass: one small tile without a seam. Needed only to change it.
Every point is a little lighter or darker than its neighbours, and no larger patch is: that is why neither the edge nor the repeating can be seen."""
import os, random, struct, zlib
N, STEPS = 128, 8; r = random.Random(7)
a = [r.gauss(0, 1) for _ in range(N * N)]
def soft(a, d):      # a mean over the neighbours, around the edge to the other side
    for step in (1, N): a = [sum(a[(i // N * N + (i + k) % N) if step == 1 else (i + k * N) % (N * N)] for k in range(-d, d + 1)) / (2 * d + 1) for i in range(N * N)]
    return a
for _ in range(2): a = [x - y for x, y in zip(a, soft(a, 2))]      # patches go, single points stay
order = sorted(range(N * N), key=a.__getitem__); level = [0] * (N * N)      # as many light as dark points: the colour stays the same
for n, i in enumerate(order): level[i] = n * 2 * STEPS // (N * N)
rows = b''.join(b'\0' + bytes(level[y * N + x] << 4 | level[y * N + x + 1] for x in range(0, N, 2)) for y in range(N))
def part(k, d): return struct.pack('>I', len(d)) + k + d + struct.pack('>I', zlib.crc32(k + d))
paint = b''.join(bytes([255 if n >= STEPS else 0] * 3) for n in range(2 * STEPS)); clear = bytes(round(255 * abs(n + .5 - STEPS) / STEPS) for n in range(2 * STEPS))
with open(os.path.dirname(os.path.realpath(__file__)) + '/grain-fine.png', 'wb') as f:
    f.write(b'\x89PNG\r\n\x1a\n' + part(b'IHDR', struct.pack('>IIBBBBB', N, N, 4, 3, 0, 0, 0)) + part(b'PLTE', paint) + part(b'tRNS', clear) + part(b'IDAT', zlib.compress(rows, 9)) + part(b'IEND', b''))
