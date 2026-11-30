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

def save(path, samples, gain=1.0, drive=None):
    """drive: soft-clip with tanh for loud, dense sounds (heavy weapons)."""
    data = bytearray()
    norm = math.tanh(drive) if drive else 1.0
    for s in samples:
        s = s * gain
        if drive:
            s = math.tanh(s * drive) / norm
        s = max(-1.0, min(1.0, s))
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

    # Pistol: a short, bright, high snap (the first version was too low).
    save(out / "pistol.wav", render(0.11, lambda t, i:
         1.6 * held_noise(i, 1) * math.exp(-t * 95) +
         0.7 * held_noise(i, 2) * math.exp(-t * 40) +
         0.8 * math.sin(2 * math.pi * (720 - 2600 * t) * t) * math.exp(-t * 45)), 1.3, 1.6)
    # Pistol slide slamming home after a new magazine.
    def slide(t, i):
        a = 1.0 * held_noise(i, 1) * math.exp(-t * 150) + 0.6 * square(t, 1500) * math.exp(-t * 130)
        u = t - 0.035
        b = (1.1 * held_noise(i, 2) * math.exp(-u * 110) + 0.7 * square(u, 980) * math.exp(-u * 90)) if u > 0 else 0.0
        return a + b
    save(out / "pistol_slide.wav", render(0.11, slide), 1.2)

    # Anti-materiel rifle: an enormous crack, a chest-thumping low boom and a long
    # echo rolling off the walls.
    def amr_core(t, i):
        if t < 0:
            return 0.0
        crack = 2.6 * held_noise(i, 1) * math.exp(-t * 70)
        body = 2.0 * held_noise(i, 5) * math.exp(-t * 10)
        boom = 2.4 * math.sin(2 * math.pi * (62 - 30 * t) * t) * math.exp(-t * 3.2)
        mid = 1.2 * math.sin(2 * math.pi * 130 * t) * math.exp(-t * 9)
        return crack + body + boom + mid
    def sniper(t, i):
        echo = 0.0
        for k, (delay, level) in enumerate(((0.16, 0.5), (0.34, 0.3), (0.55, 0.17), (0.8, 0.09))):
            u = t - delay
            if u > 0:
                echo += level * (1.6 * held_noise(i, 9 + 4 * k) * math.exp(-u * 7) +
                                 1.2 * math.sin(2 * math.pi * 58 * u) * math.exp(-u * 5))
        rumble = 0.6 * held_noise(i, 40) * math.exp(-t * 2.2)
        return amr_core(t, i) + echo + rumble
    save(out / "sniper.wav", render(1.5, sniper), 1.0, 2.4)
    # Bolt: lift (click), pull back (scrape and clack), push forward and lock.
    save(out / "amr_bolt_up.wav", render(0.07, lambda t, i:
         1.0 * held_noise(i, 2) * math.exp(-t * 120) + 0.7 * square(t, 760) * math.exp(-t * 110)), 1.2)
    def bolt_back(t, i):
        scrape = 0.7 * held_noise(i, 3) * (0.4 + 6 * t) if t < 0.06 else 0.0
        u = t - 0.06
        clack = (1.5 * held_noise(i, 3) * math.exp(-u * 70) + 1.0 * square(u, 420) * math.exp(-u * 60)) if u > 0 else 0.0
        return scrape + clack
    save(out / "amr_bolt_back.wav", render(0.2, bolt_back), 1.2, 1.5)
    def bolt_fwd(t, i):
        scrape = 0.6 * held_noise(i, 3) * (0.4 + 6 * t) if t < 0.05 else 0.0
        u = t - 0.05
        lock = (1.7 * held_noise(i, 2) * math.exp(-u * 60) + 1.1 * square(u, 330) * math.exp(-u * 45) +
                1.2 * math.sin(2 * math.pi * 95 * u) * math.exp(-u * 25)) if u > 0 else 0.0
        return scrape + lock
    save(out / "amr_bolt_fwd.wav", render(0.24, bolt_fwd), 1.2, 1.6)
    # Heavy magazine out and in.
    save(out / "mag_heavy_out.wav", render(0.16, lambda t, i:
         1.4 * held_noise(i, 6) * math.exp(-t * 40) + 0.9 * square(t, 240) * math.exp(-t * 45) +
         0.9 * math.sin(2 * math.pi * 110 * t) * math.exp(-t * 30)), 1.2, 1.5)
    def mag_heavy_in(t, i):
        a = 1.2 * held_noise(i, 4) * math.exp(-t * 90)
        u = t - 0.07
        b = (1.8 * held_noise(i, 4) * math.exp(-u * 55) + 1.1 * square(u, 300) * math.exp(-u * 50) +
             1.3 * math.sin(2 * math.pi * 90 * u) * math.exp(-u * 22)) if u > 0 else 0.0
        return a + b
    save(out / "mag_heavy_in.wav", render(0.28, mag_heavy_in), 1.2, 1.7)

    # RPG launch: a deep punch, a burst and a long tearing roar.
    def rocket(t, i):
        punch = 2.6 * math.sin(2 * math.pi * (85 - 50 * t) * t) * math.exp(-t * 5)
        burst = 2.2 * held_noise(i, 2) * math.exp(-t * 18)
        roar = 1.6 * held_noise(i, max(2, int(12 - 10 * t))) * min(1.0, t / 0.04) * math.exp(-t * 2.4)
        return punch + burst + roar
    save(out / "rocket.wav", render(1.1, rocket), 1.0, 2.6)
    # Rocket in flight: a hissing roar with a faint whistle. Played over and over
    # while the rocket flies; the soft ends let the copies overlap smoothly.
    def fly(t, i):
        window = math.sin(math.pi * t / 0.34)
        return window * (1.1 * held_noise(i, 3) + 0.6 * held_noise(i, 11) +
                         0.35 * math.sin(2 * math.pi * 1650 * t))
    save(out / "rocket_fly.wav", render(0.34, fly), 0.9, 1.4)
    # RPG stood on the floor: a heavy metal thunk. Rocket pushed in: scrape, clunk.
    save(out / "rpg_set.wav", render(0.25, lambda t, i:
         2.0 * math.sin(2 * math.pi * (95 - 80 * t) * t) * math.exp(-t * 16) +
         1.3 * held_noise(i, 5) * math.exp(-t * 35) + 0.8 * square(t, 190) * math.exp(-t * 38)), 1.1, 1.8)
    def rpg_load(t, i):
        scrape = 0.8 * held_noise(i, 4) * (0.3 + 4 * t) if t < 0.12 else 0.0
        u = t - 0.12
        clunk = (1.8 * held_noise(i, 3) * math.exp(-u * 45) + 1.6 * math.sin(2 * math.pi * 120 * u) * math.exp(-u * 18) +
                 0.8 * square(u, 260) * math.exp(-u * 40)) if u > 0 else 0.0
        return scrape + clunk
    save(out / "rpg_load.wav", render(0.4, rpg_load), 1.1, 1.8)
    # Explosion: a hard crack, a huge falling boom and a long crumbling tail.
    def boom(t, i):
        crack = 3.0 * held_noise(i, 2) * math.exp(-t * 26)
        low = 3.0 * math.sin(2 * math.pi * (68 - 32 * t) * t) * math.exp(-t * 2.6)
        mid = 2.0 * held_noise(i, 14) * math.exp(-t * 4.5)
        rumble = 1.3 * held_noise(i, 38) * math.exp(-t * 1.6)
        return crack + low + mid + rumble
    save(out / "boom.wav", render(1.8, boom), 1.0, 3.0)
    # Rubble: a string of small rocky knocks after the blast.
    def rubble(t, i):
        total = 0.0
        for k in range(9):
            u = t - 0.05 - k * 0.055 - (k * k % 5) * 0.006
            if u > 0:
                total += (0.9 - k * 0.07) * held_noise(i, 6 + (k * 3) % 9) * math.exp(-u * 60)
        return total
    save(out / "rubble.wav", render(0.7, rubble), 1.2)
    # Grenade pin: a thin metallic ping and a little spring.
    save(out / "pin.wav", render(0.16, lambda t, i:
         0.55 * math.sin(2 * math.pi * 2900 * t) * math.exp(-t * 34) +
         0.35 * math.sin(2 * math.pi * 4350 * t) * math.exp(-t * 50) +
         0.5 * held_noise(i, 2) * math.exp(-t * 180)))
    # Fuse: one small dry tick, repeated faster and faster by the mod.
    save(out / "fuse.wav", render(0.04, lambda t, i:
         0.5 * square(t, 1760) * math.exp(-t * 110)))

if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets"
    target.mkdir(parents=True, exist_ok=True)
    make(target)
    print("wrote", ", ".join(sorted(p.name for p in target.glob("*.wav"))))
