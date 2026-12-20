#!/usr/bin/env python3
"""Makes the two alarm sounds from scratch, so they carry no one else's copyright: a whistled kingfisher call and soft waves."""
import math, pathlib, random, struct, wave
R, OUT = 44100, pathlib.Path(__file__).parent.parent / "App"
def save(name, s):
    top = max(map(abs, s)) / 0.85
    with wave.open(str(OUT / name), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes(b"".join(struct.pack("<h", int(32767 * v / top)) for v in s))
def whistle(s, at, length, lo, hi):
    p = 0
    for i in range(int(length * R)):
        t = i / (length * R); p += 2 * math.pi * (lo + (hi - lo) * math.sin(math.pi * t)) / R
        s[int(at * R) + i] += math.sin(math.pi * t) ** 0.6 * (math.sin(p) + 0.18 * math.sin(2 * p))
s = [0.0] * (12 * R)
for n in range(4):
    for at, length, lo, hi in [(0.2, .16, 2900, 3700), (0.48, .16, 2900, 3700), (0.8, .10, 3200, 4000), (0.95, .10, 3200, 4000), (1.1, .34, 2700, 3900)]: whistle(s, n * 3 + at, length, lo, hi)
save("kingfisher.wav", s)
random.seed(7); s, a, b = [], 0.0, 0.0
for i in range(16 * R):
    t = i / R; swell = (0.5 - 0.5 * math.cos(2 * math.pi * t / 5.333)) ** 2.2
    a += (0.03 + 0.12 * swell) * (random.uniform(-1, 1) - a); b += 0.004 * (a - b)
    s.append((a - b) * (0.12 + swell) * min(1, t * 2, (16 - t) * 2))
save("waves.wav", s)
