#!/usr/bin/env python3
"""Check a recording of the Arcade against the log of the sounds it played.

    tools/arcade/check_sounds.py <recording.wav> <dev output.txt> [--picture out.png] [--row 12]

The log comes from tools/arcade/tests/d13_sounds.lua: "snd <tick> <voice> <a>/<b>
<seconds>" for every sound the mod played, "at <tick> <seconds> <what>" for what the
script did. The first three sounds are marks half a second apart: they tie the
log's clock to the recording.

For every logged sound: is it in the recording (a tone at the note's frequency for
a pip, level in the voice's band for the others), how loud, how late. Also counts
samples at full scale (voices that sound together add up and clip). Exit status 1
when a sound is missing or more than a handful of samples clip.
--picture draws the recording's spectrogram with every logged sound marked on it.
"""
import sys
import wave

import numpy as np

NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
C6 = 1046.5                 # the synth's pip at pitch 1
MAX_CLIPPED = 20            # samples at full scale that are let pass (a few come from the game's own sounds)


def read_wav(path):
    with wave.open(path, "rb") as w:
        rate, channels, width = w.getframerate(), w.getnchannels(), w.getsampwidth()
        raw = w.readframes(w.getnframes())
    if width != 2:
        raise SystemExit(f"{path}: 16-bit samples expected, not {8 * width}-bit")
    data = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768.0
    return rate, data[: len(data) // channels * channels].reshape(-1, channels).mean(axis=1)


def find_marks(x, rate):
    """The time of the first of three sounds half a second apart, each after silence."""
    n = max(1, int(rate * 0.004))
    loud = np.flatnonzero(np.convolve(np.abs(x), np.ones(n) / n, mode="same") > 0.004)
    starts, last = [], -10 ** 9
    for i in loud:
        if i - last > rate * 0.12:
            starts.append(i / rate)
        last = i
    for a, b, c in zip(starts, starts[1:], starts[2:]):
        if abs(b - a - 0.5) < 0.06 and abs(c - b - 0.5) < 0.06:
            return a
    raise SystemExit("the three marks are not in the recording")


def scan(x, rate, t, measure, width):
    """The highest value of measure(i) from 30 ms before t to 100 ms after it, and when a third of it is first reached."""
    values = []
    for start in np.arange(t - 0.03, t + 0.1, 0.002):
        i = int(start * rate)
        if i >= 0 and i + width <= len(x):
            values.append((measure(i), start + width / rate / 2))
    best = max((v for v, _ in values), default=0.0)
    first = next((when for v, when in values if best > 0 and v > best / 3), None)
    return best, first


def tone_level(x, rate, t, freq):
    """How loud a tone of `freq` gets around time t (its amplitude)."""
    n = int(0.012 * rate)
    window = np.hanning(n)
    probe = window * np.exp(-2j * np.pi * freq * np.arange(n) / rate)
    return scan(x, rate, t, lambda i: 2 * abs(np.dot(x[i:i + n], probe)) / window.sum(), n)


def band_level(x, rate, t, low, high):
    """How loud the band from `low` to `high` Hz gets around time t."""
    n = 512
    window = np.hanning(n)
    freqs = np.fft.rfftfreq(n, 1 / rate)
    inside = (freqs >= low) & (freqs <= high)

    def measure(i):
        spectrum = np.abs(np.fft.rfft(x[i:i + n] * window)) / (window.sum() / 2)
        return float(np.sqrt((spectrum[inside] ** 2).sum()))
    return scan(x, rate, t, measure, n)


def note_name(pitch):
    semitones = int(round(12 * np.log2(pitch)))
    return f"{NOTE_NAMES[semitones % 12]}{6 + semitones // 12}"


def listen(x, rate, t, s):
    """One logged sound against the recording: (what it is, its level, when it starts, whether it is there)."""
    voice, a, b = s["voice"], s["a"], s["b"]
    if voice == "pip":
        level, first = tone_level(x, rate, t, C6 * float(a))
        return f"pip {note_name(float(a)):3s} {C6 * float(a):6.0f} Hz {float(b):4.0f} ms", level, first, level > 0.12
    if voice == "noise":
        level, first = band_level(x, rate, t, 1500, 12000)
        return f"noise {float(a):5.0f} Hz {float(b):4.0f} ms", level, first, level > 0.03
    if voice == "thump":
        level, first = band_level(x, rate, t, 80, 1500)
        return f"thump {a}", level, first, level > 0.05
    if voice == "ching":
        level, first = band_level(x, rate, t, 2500, 8000)
        return f"ching {float(a):.2f} grit {float(b or 0):.2f}", level, first, level > 0.004 * max(0.3, float(a) * 10)
    return f"{voice} {a}/{b}", 0.0, None, False


def picture(path, x, rate, sounds, notes, when, t_mark, row_s):
    """The spectrogram in rows of `row_s` seconds, 150 px a second, every logged sound marked."""
    from PIL import Image, ImageDraw
    t_from, t_to = max(0.0, t_mark - 0.5), min(len(x) / rate, when(sounds[-1]["time"]) + 1.0)
    px_s, h_spec, h_row, win = 150, 110, 150, 1024
    rows, width = int(np.ceil((t_to - t_from) / row_s)), int(row_s * px_s)
    sheet = Image.new("RGB", (width + 20, rows * h_row + 10), (14, 14, 20))
    draw = ImageDraw.Draw(sheet)
    window = np.hanning(win)
    f_rows = np.exp(np.linspace(np.log(9000.0), np.log(150.0), h_spec))
    bins = np.clip(np.searchsorted(np.fft.rfftfreq(win, 1 / rate), f_rows), 1, win // 2)
    colours = {"pip": (120, 220, 255), "noise": (255, 200, 90), "thump": (255, 120, 120), "ching": (170, 255, 150)}
    for r in range(rows):
        y0, t_row = 5 + r * h_row, t_from + r * row_s
        img = np.zeros((h_spec, width), dtype=np.uint8)
        for xpx in range(width):
            i = int((t_row + xpx / px_s) * rate) - win // 2
            if i >= 0 and i + win <= len(x):
                db = 20 * np.log10(np.maximum(np.abs(np.fft.rfft(x[i:i + win] * window))[bins], 1e-9) / (win / 4))
                img[:, xpx] = (np.clip((db + 62) / 62, 0, 1) * 255).astype(np.uint8)
        sheet.paste(Image.fromarray(img).convert("RGB"), (10, y0 + 36))
        lanes = {}
        for s in sounds:
            tt = when(s["time"]) - t_row
            if not 0 <= tt < row_s:
                continue
            xs, colour = 10 + int(tt * px_s), colours.get(s["voice"], (255, 255, 255))
            draw.line([(xs, y0 + 26), (xs, y0 + 36 + h_spec)], fill=colour, width=1)
            if s["voice"] == "pip":
                text = note_name(float(s["a"]))
                yy = y0 + 36 + int(np.interp(np.log(C6 * float(s["a"])), np.log(f_rows[::-1]), np.arange(h_spec)[::-1]))
                draw.ellipse([xs - 2, yy - 2, xs + 2, yy + 2], outline=colour)
            else:
                text = s["voice"][0] + (s["a"][:4] if s["voice"] == "ching" else "")
            lane = 0
            while lanes.get(lane, -100) > xs - 2:
                lane += 1
            lanes[lane] = xs + 6 * len(text) + 2
            if lane < 3:
                draw.text((xs + 1, y0 + 24 - 11 * lane), text, fill=colour)
        for clock, what in notes:
            tt = when(clock) - t_row
            if 0 <= tt < row_s:
                xs = 10 + int(tt * px_s)
                draw.line([(xs, y0 + 36), (xs, y0 + 36 + h_spec)], fill=(255, 255, 255), width=1)
                draw.text((xs + 2, y0 + 36 + h_spec - 12), what[:26], fill=(255, 255, 255))
        draw.text((12, y0 + 38), f"{t_row - t_mark:.0f} s", fill=(200, 200, 200))
    sheet.save(path)


def main():
    args, options = [], {"--picture": None, "--row": "12"}
    argv = sys.argv[1:]
    while argv:
        arg = argv.pop(0)
        if arg in options:
            options[arg] = argv.pop(0)
        else:
            args.append(arg)
    if len(args) != 2:
        raise SystemExit(__doc__)
    rate, x = read_wav(args[0])
    sounds, notes = [], []
    for line in open(args[1], errors="replace"):
        p = line.rstrip("\n").split(" ")
        if p[0] == "snd" and len(p) >= 5:
            a, _, b = p[3].partition("/")
            sounds.append(dict(tick=int(p[1]), voice=p[2], a=a, b=b, time=float(p[4])))
        elif p[0] == "at" and len(p) >= 4:
            notes.append((float(p[2]), " ".join(p[3:])))
    if len(sounds) < 3:
        raise SystemExit("no sounds in the log")
    t_mark, clock0 = find_marks(x, rate), sounds[0]["time"]

    def when(clock):
        return t_mark + clock - clock0

    clipped = int((np.abs(x) >= 0.999).sum())
    print(f"# {args[0]}: {len(x) / rate:.1f} s; the first mark is at {t_mark:.2f} s")
    missing, waiting = 0, sorted(notes)
    for s in sounds:
        while waiting and waiting[0][0] <= s["time"]:
            clock, what = waiting.pop(0)
            print(f"--- {when(clock):7.2f} s  {what}")
        t = when(s["time"])
        label, level, first, heard = listen(x, rate, t, s)
        missing += not heard
        late = f"{(first - t) * 1000:+5.0f} ms" if first is not None else ""
        print(f"{s['tick']:6d} {t:7.2f} s  {label:28s} level {level:.3f}  {'heard    ' if heard else 'NOT HEARD'} {late}")
    for clock, what in waiting:
        print(f"--- {when(clock):7.2f} s  {what}")
    print(f"# {len(sounds)} sounds logged, {missing} not heard, {clipped} samples at full scale")
    if options["--picture"]:
        picture(options["--picture"], x, rate, sounds, notes, when, t_mark, float(options["--row"]))
    sys.exit(1 if missing or clipped > MAX_CLIPPED else 0)


if __name__ == "__main__":
    main()
