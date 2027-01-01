"""Makes the sounds of the demo's small scenes out of nothing: a wooden note for the mushrooms, a church bell, a bee. All of them are our own.
Needs numpy, and ffmpeg to pack them (the path in FFMPEG, or ffmpeg on the PATH).

    python tools/make_scene_sounds.py        ->  source/GMSteamAudio_gml/datafiles/scenes/*.ogg
"""
import os, subprocess, wave
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "source", "GMSteamAudio_gml", "datafiles", "scenes")
R = 48000
r = np.random.default_rng(11)


def band(x, lo, hi, soft=1.4):
    f = np.fft.rfftfreq(len(x), 1 / R)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** (4 * soft)) / (1 + (f / hi) ** (4 * soft))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def note():
    """a kalimba over a hollow gourd, A4"""
    t = np.arange(int(R * 1.9)) / R
    x = np.zeros(len(t))
    for ratio, loud, fall in ((1, 1, 2.6), (2, 0.20, 4.2), (3.01, 0.07, 7), (5.42, 0.16, 17), (8.9, 0.06, 32)):
        x += loud * np.sin(2 * np.pi * 440 * ratio * t) * np.exp(-t * fall)
    x += band(r.standard_normal(len(t)), 500, 3500) * np.exp(-t * 130) * 0.35
    return x * np.minimum(1, t * 700) * np.minimum(1, (t[-1] - t) * 12)


def bell():
    """a big bronze bell: hum, prime, tierce, quint, nominal and what lies above them, each as a pair that beats slowly"""
    t = np.arange(int(R * 6.5)) / R
    x = np.zeros(len(t))
    f = 196.0
    for ratio, loud, fall in ((0.5, 0.55, 0.42), (1, 0.75, 0.62), (1.19, 0.70, 0.75), (1.5, 0.32, 1.0), (2, 0.95, 1.05), (2.51, 0.35, 1.7), (2.66, 0.30, 1.9),
                              (3.01, 0.42, 2.0), (4.17, 0.30, 2.9), (5.43, 0.22, 4.0), (6.8, 0.15, 5.4), (8.2, 0.10, 7.0), (11.0, 0.07, 10)):
        for side in (-1, 1):
            x += 0.5 * loud * np.sin(2 * np.pi * (f * ratio + side * (0.28 + 0.11 * ratio)) * t + ratio * 3) * np.exp(-t * fall)
    x += band(r.standard_normal(len(t)), 700, 6000) * np.exp(-t * 55) * 0.8
    return x * np.minimum(1, t * 900) * np.minimum(1, (t[-1] - t) * 3)


def bee():
    """two seconds of wings that run into each other: whole turns only, so that it loops"""
    n = 2 * R
    t = np.arange(n) / R
    sway = 5.0 * np.sin(2 * np.pi * 1.5 * t) + 3.0 * np.sin(2 * np.pi * 3.5 * t + 1) + 1.5 * np.sin(2 * np.pi * 8 * t)
    ph = 2 * np.pi * np.cumsum(214 + sway) / R
    ph *= 2 * np.pi * round(ph[-1] / (2 * np.pi)) / ph[-1]
    x = np.zeros(n)
    for k in range(1, 24):
        x += np.sin(ph * k + 0.7 * k * k) / k ** 0.75 * (1 + 0.9 * np.exp(-((214 * k - 1500) / 700) ** 2))
    hiss = band(r.standard_normal(n), 2500, 9000) * (0.5 + 0.5 * np.sin(ph)) * 0.35
    return (x + hiss) * (1 + 0.22 * np.sin(2 * np.pi * 5 * t) + 0.12 * np.sin(2 * np.pi * 11 * t + 2))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name, make, loud in (("note", note, 0.8), ("bell", bell, 0.9), ("bee", bee, 0.7)):
        x = make()
        x = x / np.abs(x).max() * loud
        tmp = os.path.join(OUT, name + ".wav")
        with wave.open(tmp, "wb") as f:
            f.setnchannels(1), f.setsampwidth(2), f.setframerate(R)
            f.writeframes((x * 32767).astype("<i2").tobytes())
        subprocess.run([os.environ.get("FFMPEG", "ffmpeg"), "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "5", tmp[:-4] + ".ogg"], check=True)
        os.remove(tmp)
        print(name, f"{len(x) / R:.2f} s, {os.path.getsize(tmp[:-4] + '.ogg') // 1024} KB")
