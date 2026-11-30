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

    # ---------------------------------------------------------------- tank
    # In the spirit of World of Tanks: a deep diesel that rumbles at idle and
    # revs when moving, a cannon that shakes the room, the loader ramming the
    # next shell, and the famous ricochet "ping".
    def diesel(t, i, rate, base, grit):
        # combustion pulses (a few per cycle) over a low fundamental
        phase = (t * rate) % 1.0
        pulse = math.exp(-phase * 9)
        return (0.9 * math.sin(2 * math.pi * base * t) * (0.6 + 0.4 * pulse) +
                0.7 * pulse * held_noise(i, 12) + grit * held_noise(i, 3) * pulse)
    def loop_window(t, length):
        return math.sin(math.pi * min(1.0, t / length)) ** 0.6
    save(out / "tank_idle.wav", render(0.5, lambda t, i:
         loop_window(t, 0.5) * diesel(t, i, 16, 38, 0.2)), 0.8, 1.6)
    def tank_move(t, i):
        clatter = 0.0
        phase = (t * 26) % 1.0
        if phase < 0.12:
            clatter = 0.8 * held_noise(i, 2) * (1 - phase / 0.12)
        return loop_window(t, 0.4) * (diesel(t, i, 24, 52, 0.3) + clatter)
    save(out / "tank_move.wav", render(0.4, tank_move), 0.8, 1.7)
    def tank_start(t, i):
        whine = 0.4 * math.sin(2 * math.pi * (200 + 300 * min(t, 0.4)) * t) * (1 - min(1, t / 0.5)) if t < 0.5 else 0.0
        catch = diesel(t, i, 6 + 18 * min(1.0, max(0.0, t - 0.35) / 0.5), 34, 0.3) if t > 0.35 else 0.0
        fade = 1.0 if t < 1.0 else max(0.0, 1 - (t - 1.0) / 0.3)
        return (whine + catch) * fade
    save(out / "tank_start.wav", render(1.3, tank_start), 0.9, 1.6)
    def tank_fire(t, i):
        crack = 3.0 * held_noise(i, 1) * math.exp(-t * 45)
        blast = 2.4 * held_noise(i, 6) * math.exp(-t * 7)
        sub = 3.0 * math.sin(2 * math.pi * (52 - 22 * t) * t) * math.exp(-t * 2.2)
        u = t - 0.16                               # the gun recoiling into its cradle
        clank = (1.4 * held_noise(i, 2) * math.exp(-u * 40) + 0.9 * square(u, 210) * math.exp(-u * 30)) if u > 0 else 0.0
        echo = 0.0
        for k, (delay, level) in enumerate(((0.22, 0.45), (0.48, 0.25), (0.8, 0.12))):
            v = t - delay
            if v > 0:
                echo += level * (1.8 * held_noise(i, 10 + 5 * k) * math.exp(-v * 5) +
                                 1.4 * math.sin(2 * math.pi * 48 * v) * math.exp(-v * 4))
        return crack + blast + sub + clank + echo
    save(out / "tank_fire.wav", render(2.0, tank_fire), 1.0, 2.8)
    def tank_reload(t, i):                         # shell slid in and rammed home
        slide = 0.7 * held_noise(i, 3) * (0.3 + 3 * t) if t < 0.18 else 0.0
        u = t - 0.18
        ram = (1.8 * held_noise(i, 3) * math.exp(-u * 35) + 1.4 * math.sin(2 * math.pi * 140 * u) * math.exp(-u * 18) +
               0.6 * square(u, 330) * math.exp(-u * 30)) if u > 0 else 0.0
        return slide + ram
    save(out / "tank_reload.wav", render(0.55, tank_reload), 1.0, 1.8)
    def tank_ready(t, i):                          # breech block slams shut
        a = 1.6 * held_noise(i, 2) * math.exp(-t * 70) + 1.0 * square(t, 520) * math.exp(-t * 60)
        u = t - 0.05
        b = (1.2 * square(u, 780) * math.exp(-u * 50) + 0.6 * held_noise(i, 1) * math.exp(-u * 90)) if u > 0 else 0.0
        return a + b
    save(out / "tank_ready.wav", render(0.25, tank_ready), 1.0, 1.6)
    def ricochet(t, i):                            # a sharp "ping", then a falling whine
        ping = 1.0 * held_noise(i, 1) * math.exp(-t * 200) + 0.9 * math.sin(2 * math.pi * 4200 * t) * math.exp(-t * 30)
        f = 3400 - 1900 * min(1.0, t / 0.45)
        vib = 1 + 0.03 * math.sin(2 * math.pi * 22 * t)
        whine = 0.6 * math.sin(2 * math.pi * f * vib * t) * math.exp(-t * 4.5) * min(1.0, t / 0.02)
        return ping + whine
    save(out / "ricochet.wav", render(0.55, ricochet), 0.9)
    def tank_hit(t, i):                            # armour hit: crunch, boom and ringing steel
        crunch = 2.2 * held_noise(i, 2) * math.exp(-t * 25)
        thud = 2.0 * math.sin(2 * math.pi * (80 - 40 * t) * t) * math.exp(-t * 7)
        ring = 0.7 * (math.sin(2 * math.pi * 690 * t) + 0.6 * math.sin(2 * math.pi * 1130 * t)) * math.exp(-t * 6)
        return crunch + thud + ring
    save(out / "tank_hit.wav", render(0.8, tank_hit), 1.0, 2.0)
    def tank_jump(t, i):                           # hydraulics: hiss and a heavy clunk
        hiss = 0.8 * held_noise(i, 1) * math.exp(-t * 9) * min(1.0, t / 0.02)
        clunk = 1.4 * math.sin(2 * math.pi * 110 * t) * math.exp(-t * 20) + 0.8 * held_noise(i, 4) * math.exp(-t * 40)
        return hiss + clunk
    save(out / "tank_jump.wav", render(0.35, tank_jump), 1.0, 1.5)
    def tank_land(t, i):                           # forty tonnes coming down, tracks rattling
        slam = 3.0 * math.sin(2 * math.pi * (60 - 30 * t) * t) * math.exp(-t * 6) + 2.0 * held_noise(i, 5) * math.exp(-t * 20)
        rattle = 0.0
        for k in range(6):
            u = t - 0.06 - k * 0.045
            if u > 0:
                rattle += (0.8 - k * 0.1) * held_noise(i, 2) * math.exp(-u * 70)
        return slam + rattle
    save(out / "tank_land.wav", render(0.7, tank_land), 1.0, 2.4)
    save(out / "tank_turret.wav", render(0.3, lambda t, i:           # barrel elevation servo
         loop_window(t, 0.3) * (0.35 * square(t, 180) + 0.25 * math.sin(2 * math.pi * 540 * t) + 0.15 * held_noise(i, 2))), 0.8)
    def tank_crush(t, i):                          # run over: a crunch and a wet thump
        crunch = 1.8 * held_noise(i, 3) * math.exp(-t * 18)
        thump = 1.5 * math.sin(2 * math.pi * 70 * t) * math.exp(-t * 14)
        crack = 0.0
        for k in range(4):
            u = t - 0.03 * k
            if u > 0:
                crack += 0.8 * held_noise(i, 1) * math.exp(-u * 120)
        return crunch + thump + crack
    save(out / "tank_crush.wav", render(0.45, tank_crush), 1.0, 1.8)
    def tank_destroyed(t, i):                      # the blast, then the ammunition cooking off
        blast = 3.2 * held_noise(i, 2) * math.exp(-t * 14) + 3.0 * math.sin(2 * math.pi * (55 - 25 * t) * t) * math.exp(-t * 1.8)
        roar = 1.6 * held_noise(i, 20) * math.exp(-t * 1.5)
        pops = 0.0
        for k in range(10):
            u = t - 0.35 - k * 0.11 - (k * 7 % 5) * 0.02
            if u > 0:
                pops += (0.9 - k * 0.06) * held_noise(i, 2 + k % 3) * math.exp(-u * 60)
        return blast + roar + pops
    save(out / "tank_destroyed.wav", render(2.2, tank_destroyed), 1.0, 2.8)

    # ---------------------------------------------------------------- sportbike
    # An electric machine, kept soft: a low hum, a smooth turbine that rises
    # with speed, a whoosh for the flip, springs and tyres.
    #
    # The motor is not one looping sample (a mod cannot stop a single looping
    # voice): it is a stream of overlapping grains. Each grain is ENGINE_TICKS
    # * 2 long under a sine window and lib/bike.lua starts one every
    # ENGINE_TICKS, so two always overlap and their windows add up to a steady
    # level (sin^2 + cos^2 = 1): no pumping, and a change of speed just fades
    # into the next grain. Three takes of each, slightly detuned, so the stream
    # never repeats one grain.
    ENGINE_TICKS = 12
    grain = 2 * ENGINE_TICKS / 60
    def lowpass_noise(seed, cutoff):
        r = random.Random(seed)
        a = math.exp(-2 * math.pi * cutoff / RATE)
        out, y = [], 0.0
        for _ in range(int(RATE * grain) + 1):
            y = a * y + (1 - a) * r.uniform(-1, 1)
            out.append(y)
        peak = max(abs(v) for v in out) or 1
        return [v / peak for v in out]
    def window(t):
        return math.sin(math.pi * min(1.0, max(0.0, t / grain)))
    def resonance(seed, f, q, length):
        """White noise through a two-pole resonator at f: a hum that is really
        a narrow band of noise. Two takes never cancel each other the way two
        copies of a tone a few milliseconds apart do."""
        r = random.Random(seed)
        w = 2 * math.pi * f / RATE
        rad = math.exp(-w / (2 * q))
        a1, a2 = 2 * rad * math.cos(w), -rad * rad
        y1 = y2 = 0.0
        out = []
        for _ in range(int(RATE * 0.3)):                      # settle first
            y = r.uniform(-1, 1) + a1 * y1 + a2 * y2
            y2, y1 = y1, y
        for _ in range(length):
            y = r.uniform(-1, 1) + a1 * y1 + a2 * y2
            y2, y1 = y1, y
            out.append(y)
        rms = math.sqrt(sum(v * v for v in out) / len(out)) or 1
        return [v / rms for v in out]
    def steady(x):
        """Even out the slow swells a narrow band of noise has, so every grain
        is equally loud from end to end (else the stream pumps at the grain
        rate)."""
        a = math.exp(-2 * math.pi * 6 / RATE)
        env, p = [], sum(v * v for v in x[:400]) / 400
        for v in x:
            p = a * p + (1 - a) * v * v
            env.append(p)
        back, p = [], env[-1]
        for e in reversed(env):                      # forwards and backwards: no lag
            p = a * p + (1 - a) * e
            back.append(p)
        back.reverse()
        return [v / math.sqrt(max(e, 1e-6)) for v, e in zip(x, back)]
    def motor(f, whine, air, take):
        n = int(RATE * grain) + 1
        seed = 1000 * take + int(f)
        # Each band about 12-30 Hz wide: wide enough that two overlapping grains
        # never lock into cancelling each other, narrow enough to hum.
        parts = [(resonance(seed + 1, f, f / 16, n), 0.30), (resonance(seed + 2, 2 * f, 2 * f / 14, n), 0.16),
                 (resonance(seed + 3, 3 * f, 3 * f / 16, n), 0.07), (resonance(seed + 4, 6 * f, 6 * f / 30, n), whine)]
        hiss = lowpass_noise(seed + 5, 300 + f * 2)
        mix = steady([sum(sig[i] * g for sig, g in parts) + air * hiss[i] for i in range(n)])
        level = 0.36
        def fn(t, i):
            return window(t) * level * mix[i]
        return fn
    for take in range(3):
        save(out / f"bike_idle{take + 1}.wav", render(grain, motor(64, 0.03, 0.22, take)), 0.55)
        save(out / f"bike_low{take + 1}.wav", render(grain, motor(84, 0.06, 0.28, take)), 0.6)
        save(out / f"bike_mid{take + 1}.wav", render(grain, motor(118, 0.07, 0.36, take)), 0.6)
        save(out / f"bike_high{take + 1}.wav", render(grain, motor(156, 0.08, 0.45, take)), 0.6)
    def bike_rev(t, i):
        f = 70 + 120 * min(1.0, t / 0.4) ** 1.2
        env = min(1.0, t / 0.03) * math.exp(-max(0, t - 0.3) * 7)
        return env * (0.6 * math.sin(2 * math.pi * f * t) + 0.2 * math.sin(2 * math.pi * 2 * f * t) +
                      0.05 * math.sin(2 * math.pi * 6 * f * t) + 0.12 * held_noise(i, 8))
    save(out / "bike_rev.wav", render(0.6, bike_rev), 0.6)
    def bike_jump(t, i):
        boing = 0.6 * math.sin(2 * math.pi * (140 + 220 * t) * t) * math.exp(-t * 12)
        whoosh = 0.35 * held_noise(i, max(2, int(8 - 20 * t))) * math.sin(math.pi * min(1.0, t / 0.25))
        return boing + whoosh
    save(out / "bike_jump.wav", render(0.25, bike_jump), 0.8)
    whoosh_noise = lowpass_noise(300, 900)
    def bike_flip(t, i):
        sweep = math.sin(math.pi * min(1.0, t / 0.5)) ** 1.5
        return sweep * (0.9 * whoosh_noise[i % len(whoosh_noise)] + 0.08 * math.sin(2 * math.pi * (120 + 160 * t) * t))
    save(out / "bike_flip.wav", render(0.5, bike_flip), 0.8)
    def bike_land(t, i):
        thump = 1.4 * math.sin(2 * math.pi * (80 - 50 * t) * t) * math.exp(-t * 14)
        spring = 0.3 * math.sin(2 * math.pi * 220 * t) * math.exp(-t * 10) * math.sin(2 * math.pi * 14 * t)
        return thump + spring + 0.4 * held_noise(i, 4) * math.exp(-t * 40)
    save(out / "bike_land.wav", render(0.3, bike_land), 0.9, 1.4)
    scrub = lowpass_noise(400, 1400)
    def bike_skid(t, i):
        env = min(1.0, t / 0.02) * (1 - t / 0.22)
        return env * (0.8 * scrub[i % len(scrub)] + 0.15 * math.sin(2 * math.pi * 640 * t))
    save(out / "bike_skid.wav", render(0.22, bike_skid), 0.55)
    def bike_crash(t, i):
        crash = 1.6 * held_noise(i, 3) * math.exp(-t * 9)
        clang = 0.5 * (math.sin(2 * math.pi * 620 * t) + 0.6 * math.sin(2 * math.pi * 990 * t)) * math.exp(-t * 8)
        thump = 1.5 * math.sin(2 * math.pi * (80 - 40 * t) * t) * math.exp(-t * 10)
        return crash + clang + thump
    save(out / "bike_crash.wav", render(0.8, bike_crash), 0.9, 1.8)

if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets"
    target.mkdir(parents=True, exist_ok=True)
    make(target)
    print("wrote", ", ".join(sorted(p.name for p in target.glob("*.wav"))))
