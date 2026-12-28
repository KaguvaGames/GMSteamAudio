"""Makes the sounds of the demo's house out of nothing: a waltz for the gramophone, water, rain, a cat. All of them are our own. Needs numpy,
and ffmpeg to pack them (the path in FFMPEG, or ffmpeg on the PATH).

    python tools/make_house_sounds.py        ->  source/GMSteamAudio_gml/datafiles/house/*.ogg
"""
import os, subprocess, sys, wave
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "source", "GMSteamAudio_gml", "datafiles", "house")
R = 48000
r = np.random.default_rng(7)


def band(x, lo, hi, soft=1.4):
    f = np.fft.rfftfreq(len(x), 1 / R)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** (4 * soft)) / (1 + (f / hi) ** (4 * soft))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def put(out, at, x):
    """adds x; what runs over the end comes in again at the start, so that the sound loops"""
    i = (int(at * R) + np.arange(len(x))) % len(out)
    np.add.at(out, i, x)


def piano(note, long, loud):
    f, n = 440 * 2 ** ((note - 69) / 12), int(R * min(long + 1.2, 3.2))
    t = np.arange(n) / R
    x = np.zeros(n)
    for k in range(1, 13):
        fk = f * k * np.sqrt(1 + 0.0004 * k * k)
        if fk > 9000:
            break
        x += np.sin(2 * np.pi * fk * t + k) * np.exp(-t * (1.1 + 0.55 * k) * (f / 262) ** 0.5) / k ** (1.25 - 0.4 * loud)
    knock = band(r.standard_normal(n), 300, 2500) * np.exp(-t * 90) * 0.25
    return (x + knock) * loud * np.minimum(1, t * 400) * np.where(t < long, 1, np.exp(-(t - long) * 7))


def waltz():
    beat = 60 / 138
    bars = [("F2", "A3 C4 E4"), ("D2", "F3 C4 E4"), ("G2", "F3 A#3 D4"), ("C2", "E3 A#3 D4"), ("A2", "G3 C4 E4"), ("D2", "F#3 C4 D4"), ("G2", "F3 A#3 D4"), ("C2", "E3 A#3 C4"),
            ("F2", "A3 C4 E4"), ("F2", "A3 D#4 F4"), ("A#1", "A3 D4 F4"), ("A#1", "G#3 C#4 F4"), ("F2", "A3 C4 F4"), ("D2", "F#3 C4 D4"), ("G2", "A#3 D4 F4"), ("C2", "E3 A#3 C4")]
    tune = [("C5", 0, 2), ("A5", 2, 1), ("G5", 3, 1), ("F5", 4, 1), ("E5", 5, 1), ("D5", 6, 2), ("A#5", 8, 1), ("A5", 9, 1), ("G5", 10, 1), ("D5", 11, 1),
            ("E5", 12, 2), ("C6", 14, 1), ("A#5", 15, 1), ("A5", 16, 1), ("F#5", 17, 1), ("G5", 18, 1), ("A5", 19, 1), ("A#5", 20, 1), ("E5", 21, 3),
            ("C5", 24, 2), ("A5", 26, 1), ("C6", 27, 2), ("A5", 29, 1), ("D6", 30, 3), ("C#6", 33, 2), ("A#5", 35, 1), ("C6", 36, 2), ("A5", 38, 1),
            ("F#5", 39, 1), ("A5", 40, 1), ("D5", 41, 1), ("G5", 42, 1), ("A#5", 43, 1), ("D6", 44, 1), ("C6", 45, 1), ("E5", 46, 1), ("G5", 47, 1)]
    names = {n: i for i, n in enumerate("C C# D D# E F F# G G# A A# B".split())}
    num = lambda s: names[s[:-1]] + 12 * (int(s[-1]) + 1)
    x = np.zeros(int(len(bars) * 3 * beat * R))
    for b, (low, chord) in enumerate(bars):
        put(x, b * 3 * beat, piano(num(low), beat * 1.6, 0.55))
        for k in (1, 2):
            for c in chord.split():
                put(x, (b * 3 + k) * beat + r.random() * 0.012, piano(num(c), beat * 0.45, 0.20))
    for n, at, long in tune:
        put(x, at * beat + 0.012 * r.random(), piano(num(n), beat * long * 0.95, 0.62))
    # an old record: a little wow, crackle, no deep bass
    t = np.arange(len(x))
    turn = 2 * np.pi * t / len(x)
    x = np.interp((t + 26 * np.sin(turn * 12)) % len(x), t, x)
    x = band(x, 110, 7000)
    x /= np.abs(x).max()
    dust = np.zeros(len(x))
    for _ in range(260):
        put(dust, r.random() * len(x) / R, band(r.standard_normal(400), 1500, 9000) * np.exp(-np.arange(400) / 30) * r.random() ** 3 * 0.22)
    return x * 0.85 + dust + band(r.standard_normal(len(x)), 800, 6000) * 0.006


def water():
    """a fountain: many bubbles, and now and then a big drop"""
    x = np.zeros(R * 6)
    for _ in range(1500):
        f, n = 500 * 2 ** (r.random() * 2.6), 2600
        t = np.arange(n) / R
        put(x, r.random() * 6, np.sin(2 * np.pi * (f * t + f * 3.5 * t * t)) * np.exp(-t * (70 + f / 14)) * r.random() ** 2 * 0.12)
    for at in (0.7, 2.35, 3.6, 5.2):
        n = 9000
        t = np.arange(n) / R
        f = 760 + 240 * r.random()
        put(x, at, np.sin(2 * np.pi * (f * t + f * 4 * t * t)) * np.exp(-t * 34) * 0.75)
    return x


def rain():
    x = band(r.standard_normal(R * 6), 900, 9000, 0.6) * 0.34
    x *= 1 + 0.25 * np.sin(np.arange(len(x)) / len(x) * 2 * np.pi * 2)
    for _ in range(5200):
        n = 500
        put(x, r.random() * 6, band(r.standard_normal(n), 1200, 7000) * np.exp(-np.arange(n) / (20 + 60 * r.random())) * r.random() ** 4 * 1.1)
    return x


def meow():
    n = int(0.95 * R)
    t = np.arange(n) / n
    f = np.interp(t, [0, 0.12, 0.35, 0.7, 1], [520, 700, 790, 640, 430]) * (1 + 0.008 * np.sin(t * 60))
    ph = 2 * np.pi * np.cumsum(f) / R
    one, two = np.interp(t, [0, 0.25, 0.5, 1], [600, 1500, 1350, 700]), np.interp(t, [0, 0.25, 0.5, 1], [2300, 2900, 2500, 1700])
    x = np.zeros(n)
    for k in range(1, 15):
        fk = f * k
        x += np.sin(ph * k) * (np.exp(-((fk - one) / 480) ** 2) + 0.55 * np.exp(-((fk - two) / 620) ** 2) + 0.10 / k)
    x += band(r.standard_normal(n), 2500, 8000) * 0.05
    return np.concatenate([x * np.interp(t, [0, 0.10, 0.5, 0.8, 1], [0, 0.8, 1, 0.5, 0]), np.zeros(R // 10)])


def door():
    n = int(0.9 * R)
    t = np.arange(n) / R
    creak = np.sin(2 * np.pi * np.cumsum(210 + 120 * t + 25 * np.sin(t * 47)) / R)
    creak = np.sign(creak) * np.abs(creak) ** 0.4 * (np.sin(2 * np.pi * 38 * t) > 0.2) * np.interp(t, [0, 0.08, 0.42, 0.5, 0.9], [0, 0.3, 0.22, 0, 0])
    x = band(creak, 300, 3500)
    thud = np.zeros(n)
    i = int(0.52 * R)
    u = t[:n - i]
    thud[i:] = (np.sin(2 * np.pi * 82 * u) * np.exp(-u * 26) + band(r.standard_normal(n - i), 150, 1800) * np.exp(-u * 60) * 1.4)
    return x + thud * 0.9


def step():
    t = np.arange(3600) / R
    return band(r.standard_normal(3600), 250, 2600) * np.exp(-t * 95) * np.minimum(1, t * 900)


os.makedirs(OUT, exist_ok=True)
for name, make, loud in (("waltz", waltz, 0.8), ("water", water, 0.7), ("rain", rain, 0.6), ("meow", meow, 0.8), ("door", door, 0.8), ("step", step, 0.5)):
    x = make()
    x = x / np.abs(x).max() * loud
    tmp = os.path.join(OUT, name + ".wav")
    with wave.open(tmp, "wb") as f:
        f.setnchannels(1), f.setsampwidth(2), f.setframerate(R)
        f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run([os.environ.get("FFMPEG", "ffmpeg"), "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", tmp[:-4] + ".ogg"], check=True)
    os.remove(tmp)
    print(name, f"{len(x) / R:.2f} s, {os.path.getsize(tmp[:-4] + '.ogg') // 1024} KB")
