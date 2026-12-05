"""Synthesises the bundled cartoon sound effects (no internet, no licences)."""
import math, random, struct, wave, os
SR = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')
os.makedirs(OUT, exist_ok=True)

def write(name, samples):
    peak = max(1e-6, max(abs(s) for s in samples))
    with wave.open(os.path.join(OUT, name), 'w') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(s / peak * 0.92 * 32767)) for s in samples))

def env(i, n, a=0.01, r=0.3):
    t = i / SR; dur = n / SR
    if t < a: return t / a
    return max(0.0, 1 - (t - a) / max(1e-6, dur - a)) ** (1 / max(r, 0.05))

def tone(freq_fn, dur, shape=math.sin, a=0.005, r=0.5):
    n = int(SR * dur); ph = 0; out = []
    for i in range(n):
        ph += 2 * math.pi * freq_fn(i / SR) / SR
        out.append(shape(ph) * env(i, n, a, r))
    return out

def mix(*parts):
    n = max(len(p) for p in parts); return [sum(p[i] if i < len(p) else 0 for p in parts) for i in range(n)]

def concat(*parts):
    o = []
    for p in parts: o += p
    return o

write('pop.wav', tone(lambda t: 900 - 6000 * t, 0.09, r=0.3))
write('sparkle.wav', concat(*[tone(lambda t, f=f: f, 0.07, r=0.4) for f in (1568, 2093, 2637, 3136, 4186)]))
write('boing.wav', tone(lambda t: 220 + 120 * math.sin(2 * math.pi * 9 * t) * math.exp(-4 * t), 0.6, r=0.7))
giggle = []
for k in range(6):
    giggle += tone(lambda t, k=k: 700 + 80 * k + 300 * math.sin(2 * math.pi * 25 * t), 0.08, r=0.5) + [0] * int(SR * 0.03)
write('giggle.wav', giggle)
random.seed(3); n = int(SR * 1.6); ap = []
claps = sorted(random.random() * 1.4 for _ in range(70))
for i in range(n):
    t = i / SR; v = 0
    for c in claps:
        d = t - c
        if 0 <= d < 0.03: v += (random.random() * 2 - 1) * (1 - d / 0.03)
    ap.append(v * (1 - t / 1.6))
write('applause.wav', ap)
write('tap.wav', tone(lambda t: 600, 0.05, r=0.3))
write('whoosh.wav', [(random.random() * 2 - 1) * math.sin(math.pi * i / int(SR * 0.4)) * 0.6 for i in range(int(SR * 0.4))])
write('yawn.wav', tone(lambda t: 300 - 120 * t, 1.2, a=0.2, r=0.6))
print(os.listdir(OUT))
