"""Synthesises every sound in the game into art/export/audio/*.wav. All original: no samples.

Run: python art/build_audio.py. Loops are written so that their end runs into their start.
"""
import os
import wave

import numpy as np

RATE = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "export", "audio")
rng = np.random.default_rng(7)
SOUNDS = {}


def sound(peak, loop=False):
    def add(fn):
        SOUNDS[fn.__name__] = (fn, peak, loop)
        return fn
    return add


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def hz(note):  # MIDI number
    return 440 * 2 ** ((note - 69) / 12)


def noise(seconds, low, high):
    """Noise between two frequencies. It repeats exactly, so it can loop."""
    n = int(seconds * RATE)
    f = np.fft.rfftfreq(n, 1 / RATE)
    spectrum = np.fft.rfft(rng.standard_normal(n))
    spectrum *= 1 / (1 + (low / np.maximum(f, 1)) ** 4) / (1 + (f / high) ** 4)
    out = np.fft.irfft(spectrum, n)
    return out / np.abs(out).max()


def tone(freq, seconds, decay, partials=((1, 1.0),), attack=0.004):
    x = t(seconds)
    out = sum(a * np.sin(2 * np.pi * freq * k * x) * np.exp(-x * decay * (0.6 + 0.4 * k)) for k, a in partials)
    return out * np.minimum(1, x / attack)


MUSIC_BOX = ((1, 1.0), (2.0, 0.25), (5.4, 0.18), (8.9, 0.05))
BELL = ((0.5, 0.4), (1, 1.0), (1.19, 0.5), (1.5, 0.35), (2, 0.6), (2.74, 0.25), (3.76, 0.12))
PIANO = ((1, 1.0), (2, 0.4), (3, 0.18), (4, 0.08))


def mix(length, events, wrap=False):
    n = int(length * RATE)
    out = np.zeros(n)
    for at, piece in events:
        i = int(at * RATE)
        if wrap:
            np.add.at(out, (i + np.arange(len(piece))) % n, piece)
        else:
            end = min(n, i + len(piece))
            out[i:end] += piece[:end - i]
    return out


def room(x, wrap=False, amount=0.25):
    out = x.copy()
    for delay, gain in ((0.031, 0.6), (0.047, 0.5), (0.071, 0.4), (0.109, 0.3), (0.163, 0.2)):
        d = int(delay * RATE)
        echo = np.roll(x, d) if wrap else np.concatenate([np.zeros(d), x[:-d]])
        out += echo * gain * amount
    return out


@sound(0.35, loop=True)
def bed_gallery():  # building hum and distant air conditioning
    x = t(16)
    hum = sum(a * np.sin(2 * np.pi * f * x) for f, a in ((50, 0.5), (100, 0.35), (150, 0.12)))
    swell = 0.75 + 0.25 * np.sin(2 * np.pi * x / 8)
    return hum * 0.35 + noise(16, 60, 420) * swell


@sound(0.5, loop=True)
def clock_tick():
    def tick(f):
        n = noise(0.05, 1200, 6000) * np.exp(-t(0.05) * 140)
        return n * 0.6 + tone(f, 0.05, 90)
    return room(mix(2, [(0, tick(2100)), (1, tick(1650) * 0.8)], wrap=True), wrap=True)


@sound(0.6)
def step_marble():
    x = t(0.22)
    return room(noise(0.22, 900, 4500) * np.exp(-x * 60) * 0.6 + tone(190, 0.22, 45), amount=0.6)


@sound(0.6)
def step_wood():
    x = t(0.2)
    return noise(0.2, 200, 1400) * np.exp(-x * 45) * 0.6 + tone(120, 0.2, 30, ((1, 1), (2.3, 0.4)))


@sound(0.4)
def step_carpet():
    return noise(0.18, 120, 900) * np.exp(-t(0.18) * 30) * np.minimum(1, t(0.18) / 0.012)


@sound(0.6)
def reveal_correct():
    return room(mix(1.8, [(0, tone(hz(76), 1.4, 3.5, BELL)), (0.13, tone(hz(83), 1.6, 3, BELL))]))


@sound(0.7)
def reveal_missed():  # record scratch
    parts = []
    for seconds, a, b in ((0.16, 500, 2600), (0.12, 2400, 700), (0.22, 600, 3200)):
        x = np.linspace(0, 1, int(seconds * RATE))
        f = a + (b - a) * x ** 1.5
        saw = 2 * ((np.cumsum(f) / RATE) % 1) - 1
        parts.append((saw * 0.4 + noise(seconds, 700, 7000)) * np.sin(np.pi * x) ** 0.5)
    return np.concatenate(parts + [np.zeros(int(0.1 * RATE))])


@sound(0.55)
def strike():
    x = t(0.7)
    buzz = np.tanh(3 * (np.sin(2 * np.pi * 110 * x) + 0.8 * np.sin(2 * np.pi * 116.5 * x)))
    return buzz * np.minimum(1, x / 0.01) * np.minimum(1, (0.7 - x) / 0.08)


@sound(0.55)
def boss():  # a muffled, wordless "Again?!"
    out = []
    for seconds, start, end, mouth in ((0.2, 150, 165, 500), (0.42, 170, 245, 950)):
        x = np.linspace(0, 1, int(seconds * RATE))
        phase = np.cumsum(start + (end - start) * x ** 2) / RATE
        voice = np.zeros(len(x))
        for k in range(1, 16):
            f = k * (start + end) / 2
            voice += np.sin(2 * np.pi * k * phase) * (np.exp(-((f - mouth * (0.7 + 0.6 * x)) / 260) ** 2) + 0.25 / k)
        out.append(voice * np.sin(np.pi * x) ** 0.6)
        out.append(np.zeros(int(0.05 * RATE)))
    return np.concatenate(out)


@sound(0.6)
def hour_bell():
    return room(tone(hz(57), 4, 1.1, BELL), amount=0.4)


@sound(0.65)
def sunrise():  # rising major chords
    events = []
    for i, note in enumerate((60, 64, 67, 72, 76, 79, 84)):
        events.append((i * 0.16, tone(hz(note), 3.2, 1.3, PIANO) * 0.7))
    x = t(4)
    for note in (48, 55, 64, 72):
        pad = np.sin(2 * np.pi * hz(note) * x + 0.6 * np.sin(2 * np.pi * 5 * x)) * np.sin(np.pi * x / 4) ** 2
        events.append((0.5, pad * 0.35))
    return room(mix(4.6, events), amount=0.5)


@sound(0.65)
def fired():  # a sad trombone of our own: three steps down and a slump
    out = []
    for seconds, a, b in ((0.3, 62, 61.6), (0.3, 60, 59.6), (0.3, 57, 56.6), (1.1, 55, 50)):
        x = np.linspace(0, 1, int(seconds * RATE))
        f = hz(a + (b - a) * x ** 2 + 0.25 * np.sin(2 * np.pi * 5.5 * x * seconds) * x)
        phase = np.cumsum(f) / RATE
        brass = sum(np.sin(2 * np.pi * k * phase) / k ** 1.2 for k in range(1, 9))
        out.append(brass * np.minimum(1, x * seconds / 0.03) * np.minimum(1, (1 - x) * seconds / 0.06))
    return room(np.concatenate(out + [np.zeros(int(0.3 * RATE))]))


@sound(0.6, loop=True)
def music_box():  # an original waltz, 8 bars in A minor
    beat = 0.42
    tune = [(0, 81), (1, 84), (2, 88), (3, 86), (5, 84), (6, 83), (7, 80), (8, 76), (9, 81), (12, 77), (13, 81), (14, 84),
            (15, 83), (17, 81), (18, 80), (19, 83), (20, 86), (21, 81)]
    bass = [(0, 57), (3, 52), (6, 56), (9, 57), (12, 53), (15, 52), (18, 56), (21, 57)]
    events = [(b * beat + 0.012 * (b % 3), tone(hz(n), 2.2, 2.6, MUSIC_BOX)) for b, n in tune]
    events += [(b * beat, tone(hz(n + 12), 2.2, 2.6, MUSIC_BOX) * 0.5) for b, n in bass]
    return room(mix(24 * beat, events, wrap=True), wrap=True)


@sound(0.5)
def globe_chime():
    return room(mix(2.6, [(i * 0.11, tone(hz(n), 1.6, 4, MUSIC_BOX)) for i, n in enumerate((91, 88, 93, 86, 95, 98))]))


@sound(0.4, loop=True)
def light_buzz():
    x = t(4)
    buzz = np.tanh(4 * np.sin(2 * np.pi * 100 * x)) * (0.7 + 0.3 * np.sin(2 * np.pi * 7 * x))
    return buzz * 0.5 + noise(4, 2500, 7000) * 0.35


@sound(0.4, loop=True)
def score():  # soft chords and a wandering vibraphone, 32 seconds
    length, events = 32, []
    x = t(10)
    for i, chord in enumerate(((50, 57, 60, 65), (46, 53, 58, 62), (43, 55, 58, 62), (45, 52, 57, 61))):
        for note in chord:
            pad = (np.sin(2 * np.pi * hz(note) * x) + 0.3 * np.sin(2 * np.pi * hz(note) * 1.003 * x)) * np.sin(np.pi * x / 10) ** 1.5
            events.append((i * 8, pad * 0.35))
    for at, note in ((1, 77), (2.5, 76), (4, 72), (9, 74), (10.5, 70), (13, 77), (17, 74), (18.5, 70), (20, 67), (25, 73), (26.5, 76), (29, 69)):
        events.append((at, tone(hz(note), 3, 1.6, ((1, 1.0), (4, 0.12))) * 0.55))
    return room(mix(length, events, wrap=True), wrap=True, amount=0.5)


@sound(0.35)
def tag():
    return mix(0.25, [(0, tone(hz(79), 0.2, 22, PIANO)), (0.06, tone(hz(86), 0.19, 20, PIANO))])


@sound(0.4)
def ping():
    return tone(hz(88), 0.6, 7, ((1, 1.0), (3, 0.15)))


@sound(0.35)
def creak():  # old wood under load: a stick-slip buzz that slows down and speeds up
    seconds = 0.55
    x = np.linspace(0, 1, int(seconds * RATE))
    rate = 34 + 40 * np.sin(np.pi * x) ** 2 + 6 * np.sin(2 * np.pi * 3.3 * x)
    clicks = np.maximum(0, np.cos(2 * np.pi * np.cumsum(rate) / RATE)) ** 24
    wood = sum(np.sin(2 * np.pi * f * x * seconds) for f in (410, 655, 1130)) / 3
    return room(clicks * (wood + 0.6 * noise(seconds, 300, 1800)) * np.sin(np.pi * x) ** 0.7)


@sound(0.35)
def puff():
    x = t(0.6)
    return noise(0.6, 250, 2200) * np.minimum(1, x / 0.02) * np.exp(-x * 9)


@sound(0.7)
def scare():  # a comic orchestra hit: a short rise, then a clashing chord
    x = t(1.1)
    rise = np.linspace(0, 1, int(0.12 * RATE))
    swoop = np.sin(2 * np.pi * np.cumsum(300 + 1500 * rise ** 2) / RATE) * rise
    chord = sum(np.tanh(2 * np.sin(2 * np.pi * hz(n) * x)) for n in (50, 56, 61, 67, 74)) / 5
    hit = chord * np.exp(-x * 4.5) + noise(1.1, 100, 3500) * np.exp(-x * 16) * 0.7
    return room(np.concatenate([swoop * 0.5, hit]), amount=0.5)


@sound(0.6)
def spring():  # a jack-in-the-box: boing, then a toy squeak
    x = t(0.9)
    f = 170 + 130 * np.exp(-x * 3) * np.sin(2 * np.pi * (16 - 7 * x) * x)
    boing = np.sin(2 * np.pi * np.cumsum(f) / RATE + 1.2 * np.sin(2 * np.pi * 2 * np.cumsum(f) / RATE)) * np.exp(-x * 3.5)
    s = np.linspace(0, 1, int(0.22 * RATE))
    squeak = np.sin(2 * np.pi * np.cumsum(900 + 700 * np.sin(np.pi * s)) / RATE) * np.sin(np.pi * s) ** 0.5 * 0.5
    return mix(1.0, [(0, boing), (0.18, squeak)])


@sound(0.45)
def pop():  # the BOO! sticker
    x = t(0.14)
    return np.sin(2 * np.pi * np.cumsum(380 + 900 * np.exp(-x * 40)) / RATE) * np.exp(-x * 26)


def build():
    os.makedirs(OUT, exist_ok=True)
    for name, (fn, peak, loop) in SOUNDS.items():
        x = fn()
        x = x / np.abs(x).max() * peak
        if not loop:
            fade = int(0.01 * RATE)
            x[-fade:] *= np.linspace(1, 0, fade)
        with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(RATE)
            f.writeframes((x * 32767).astype("<i2").tobytes())
        seam = abs(x[0] - x[-1]) if loop else 0
        print(f"{name:15s} {len(x) / RATE:5.2f}s peak {np.abs(x).max():.2f} rms {np.sqrt((x ** 2).mean()):.3f}" + (f" seam {seam:.3f}" if loop else ""))


if __name__ == "__main__":
    build()
