#!/usr/bin/env python3
"""Generate the basketball sprite (16x16 cell): mods/ak47/assets/ball.png.

    python3 art/ak47/make_ball.py

A 7-pixel ball, centred in the cell so lib/draw_court.lua can spin and squash it
about its middle. Lit from the upper left like the rest of the mod: a pale spot,
the orange body, a darker lower right, black seams (one across, one curving down
the middle) that show the spin.
"""
import math
import sys
from pathlib import Path
from PIL import Image

PALETTE = {
    "h": (255, 196, 132), "o": (236, 118, 36), "d": (184, 74, 22), "k": (40, 18, 12),
}
CX, CY, RADIUS = 7.5, 7.5, 3.7


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets/ball.png"
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y in range(16):
        for x in range(16):
            dx, dy = x + 0.5 - CX, y + 0.5 - CY
            d = math.hypot(dx, dy)
            if d > RADIUS:
                continue
            light = -(dx + dy) / max(d, 0.01)
            c = "o"
            if d > RADIUS - 1.2 and light < -0.2:
                c = "d"                                   # the shaded rim, lower right
            if light > 0.55 and RADIUS - 2.6 < d < RADIUS - 1.0:
                c = "h"                                   # a small highlight, upper left
            if abs(dy) < 0.5 or abs(dx - 0.6 * dy * dy / RADIUS) < 0.5:
                c = "k"                                   # seams
            img.putpixel((x, y), PALETTE[c] + (255,))
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    print("wrote", out)


if __name__ == "__main__":
    main()
