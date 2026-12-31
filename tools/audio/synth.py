"""Synthesizes the sound effects and the music loop (original, no samples).

python3 tools/audio/synth.py
"""
import math, pathlib, random, struct, wave

RATE = 22050
OUT = pathlib.Path(__file__).resolve().parents[2] / 'app/assets/audio'


def save(name, samples):
    peak = max(1e-9, max(abs(s) for s in samples))
    gain = 0.9 / peak
    path = OUT / name
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(
            struct.pack('<h', int(max(-1, min(1, s * gain)) * 32767))
            for s in samples))


def silence(sec):
    return [0.0] * int(RATE * sec)


def mix(*tracks, at=None):
    at = at or [0] * len(tracks)
    n = max(int(o * RATE) + len(t) for t, o in zip(tracks, at))
    out = [0.0] * n
    for t, o in zip(tracks, at):
        o = int(o * RATE)
        for i, s in enumerate(t):
            out[o + i] += s
    return out


def clack(rng, length=0.07, pitch=2400, body=900, decay=90):
    """Two hard tiles hitting: a noise transient plus damped resonances."""
    n = int(RATE * length)
    out, lp = [], 0.0
    for i in range(n):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        lp += 0.35 * (noise - lp)
        env = math.exp(-t * decay)
        out.append(env * (0.6 * lp
                          + 0.5 * math.sin(2 * math.pi * pitch * t) * math.exp(-t * 160)
                          + 0.35 * math.sin(2 * math.pi * body * t)))
    return out


def bell(freq, length, decay=4.0, partials=((1, 1), (2.01, 0.4), (3.02, 0.15))):
    n = int(RATE * length)
    return [sum(a * math.sin(2 * math.pi * freq * m * i / RATE) for m, a in partials)
            * math.exp(-i / RATE * decay) * min(1, i / 40) for i in range(n)]


def pluck(freq, length, decay=3.0):
    """Koto-like: bright attack, odd partials falling faster."""
    n = int(RATE * length)
    out = []
    for i in range(n):
        t = i / RATE
        s = 0.0
        for k, a in ((1, 1.0), (2, 0.5), (3, 0.3), (4, 0.12), (5, 0.08)):
            s += a * math.sin(2 * math.pi * freq * k * t) * math.exp(-t * decay * k ** 0.7)
        out.append(s * min(1, i / 30))
    return out


def note(semis, base=146.83):  # D3
    return base * 2 ** (semis / 12)


rng = random.Random(7)
save('sfx/draw.wav', clack(rng, 0.05, pitch=3200, body=1300, decay=120))
save('sfx/discard.wav', clack(rng, 0.09, pitch=2200, body=800, decay=70))
save('sfx/call.wav', mix(clack(rng), clack(rng), clack(rng), at=[0, 0.07, 0.13]))
save('sfx/riichi.wav', mix(clack(rng, 0.08, 1800, 600, 60),
                           bell(note(24), 0.9), bell(note(31), 0.9), at=[0, 0.05, 0.15]))
save('sfx/win.wav', mix(*[bell(note(s), 1.4, 3) for s in (12, 17, 19, 24, 29)],
                        at=[0, 0.09, 0.18, 0.27, 0.36]))
save('sfx/draw_end.wav', mix(bell(note(7), 1.2, 3), bell(note(1), 1.5, 2.5), at=[0, 0.25]))
save('sfx/turn.wav', bell(note(36), 0.25, 18, ((1, 1),)))
# Last seconds of the turn: a dry wood-block tick, distinct from the tiles.
save('sfx/tick.wav', mix(clack(rng, 0.04, pitch=1500, body=700, decay=110),
                         bell(note(31), 0.12, 30, ((1, 1),))))

# Music: a slow loop in the miyako-bushi scale (D Eb G A Bb), koto over a drone.
# Bars repeat a seeded phrase so the loop sounds composed, not random.
scale = [0, 1, 5, 7, 8, 12, 13, 17, 19, 20, 24]
beat, bars = 0.5, 32
length = beat * 4 * bars
rng = random.Random(1)
phrases = [[rng.choice(range(2, 9)) for _ in range(8)] for _ in range(4)]
tracks, at = [], []
for bar in range(bars):
    p = phrases[(bar // 2) % 4]
    half = p[:4] if bar % 2 == 0 else p[4:]
    for j, idx in enumerate(half):
        if rng.random() < 0.22 and j:
            continue
        tracks.append([s * 0.5 for s in pluck(note(scale[idx] + 12), 1.6)])
        at.append(bar * 4 * beat + j * beat)
    if bar % 2 == 0:
        tracks.append([s * 0.35 for s in pluck(note(scale[rng.choice((0, 3))]), 3.5, 1.2)])
        at.append(bar * 4 * beat)
music = mix(*tracks, at=at)
n = int(length * RATE)
# Wrap the tail into the head so the loop has no seam.
loop = music[:n]
for i, s in enumerate(music[n:]):
    loop[i] += s
drone = [0.06 * (math.sin(2 * math.pi * note(-12) * i / RATE)
                 + 0.5 * math.sin(2 * math.pi * note(-5) * i / RATE)) for i in range(n)]
save('music/table.wav', [a + b for a, b in zip(loop, drone)])
print('ok')
