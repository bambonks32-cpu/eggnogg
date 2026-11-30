#!/usr/bin/env python3
"""Generate the AK-47 mod's sound effects as small 8-bit WAV files.

    python3 art/ak47/make_sounds.py       # writes mods/ak47/assets/*.wav

Deliberately lo-fi (22,050 Hz, 8-bit, hard clipped) to sit next to the game's
synth blips. Deterministic: the noise uses a fixed seed.
"""
import math
import random
import struct
import sys
import wave
from pathlib import Path

RATE = 22050

def render(seconds, fn):
    n = int(RATE * seconds)
    return [fn(i / RATE, i) for i in range(n)]

def save(path, samples, gain=1.0):
    data = bytearray()
    for s in samples:
        s = max(-1.0, min(1.0, s * gain))
        data.append(int(round(127.5 + s * 127.5)))
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1); w.setsampwidth(1); w.setframerate(RATE)
        w.writeframes(bytes(data))

def square(t, freq):
    return 1.0 if math.sin(2 * math.pi * freq * t) >= 0 else -1.0

def make(out):
    rng = random.Random(47)
    noise = [rng.uniform(-1, 1) for _ in range(RATE)]
    def held_noise(i, hold):               # sample-and-hold noise: lower "pitch", crunchier
        return noise[(i // hold) % len(noise)]

    # Gunshot: crunchy noise crack over a falling low thump.
    save(out / "shot.wav", render(0.22, lambda t, i:
         1.6 * held_noise(i, 2) * math.exp(-t * 38) +
         1.1 * held_noise(i, 9) * math.exp(-t * 16) +
         1.3 * math.sin(2 * math.pi * (150 - 380 * t) * t) * math.exp(-t * 20)), 1.5)
    # Shotgun blast: longer, lower and fuller than the AK.
    save(out / "blast.wav", render(0.34, lambda t, i:
         1.8 * held_noise(i, 3) * math.exp(-t * 22) +
         1.4 * held_noise(i, 14) * math.exp(-t * 9) +
         1.6 * math.sin(2 * math.pi * (110 - 190 * t) * t) * math.exp(-t * 11)), 1.6)
    # Magazine out: one dull clack.
    save(out / "mag_out.wav", render(0.07, lambda t, i:
         held_noise(i, 5) * math.exp(-t * 70) + 0.6 * square(t, 420) * math.exp(-t * 90)))
    # Magazine in: two quick clicks.
    def mag_in(t, i):
        a = held_noise(i, 3) * math.exp(-t * 110)
        u = t - 0.06
        b = (held_noise(i, 4) * math.exp(-u * 80) + 0.7 * square(u, 620) * math.exp(-u * 90)) if u > 0 else 0.0
        return a + b
    save(out / "mag_in.wav", render(0.14, mag_in))
    # Bolt rack: scrape then a hard stop.
    def bolt(t, i):
        scrape = 0.5 * held_noise(i, 3) * (0.3 + 3 * t) if t < 0.07 else 0.0
        u = t - 0.07
        stop = (1.2 * held_noise(i, 2) * math.exp(-u * 85) + 0.8 * square(u, 300) * math.exp(-u * 70)) if u > 0 else 0.0
        return scrape + stop
    save(out / "bolt.wav", render(0.16, bolt))
    # Dry fire: an empty, hollow double click.
    def dry(t, i):
        a = 0.9 * held_noise(i, 2) * math.exp(-t * 160) + 0.5 * square(t, 1500) * math.exp(-t * 200)
        u = t - 0.045
        b = (0.7 * held_noise(i, 3) * math.exp(-u * 140) + 0.5 * square(u, 900) * math.exp(-u * 160)) if u > 0 else 0.0
        return a + b
    save(out / "dry.wav", render(0.1, dry))
    # Casing: a tiny bright tink.
    save(out / "casing.wav", render(0.05, lambda t, i:
         0.6 * math.sin(2 * math.pi * 3400 * t) * math.exp(-t * 90)))
    # Pickup: rising three-note square arpeggio.
    def pickup(t, i):
        note = (330, 495, 660)[min(2, int(t / 0.055))]
        return 0.55 * square(t, note) * math.exp(-(t % 0.055) * 12)
    save(out / "pickup.wav", render(0.2, pickup))
    # Incoming notice: one soft, low, rounded blip (a sine with a gentle attack and
    # decay). The old two-tone square beep was harsh and far too loud.
    save(out / "warn.wav", render(0.12, lambda t, i:
         0.22 * math.sin(2 * math.pi * 520 * t) * min(1.0, t / 0.012) * math.exp(-t * 26)))
    # Landing and thrown-gun impact: low thud.
    save(out / "thud.wav", render(0.16, lambda t, i:
         1.2 * math.sin(2 * math.pi * (120 - 300 * t) * t) * math.exp(-t * 26) +
         0.5 * held_noise(i, 8) * math.exp(-t * 45)), 1.3)
    # Throw: short rising whoosh.
    save(out / "throw.wav", render(0.16, lambda t, i:
         0.7 * held_noise(i, max(1, int(9 - 45 * t))) * math.sin(math.pi * t / 0.16)))
    # Bullet hitting a wall: dry tick.
    save(out / "impact.wav", render(0.05, lambda t, i:
         0.9 * held_noise(i, 3) * math.exp(-t * 120)))

if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets"
    target.mkdir(parents=True, exist_ok=True)
    make(target)
    print("wrote", ", ".join(sorted(p.name for p in target.glob("*.wav"))))
