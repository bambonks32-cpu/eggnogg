#!/usr/bin/env python3
"""Generate the tank's sprite sheet (80x48 cells, 4 columns).

    python3 art/ak47/make_tank.py         # writes mods/ak47/assets/tank.png

Drawn at the game's own pixel size: one pixel here is one game pixel, exactly
like the players and the floor tiles. Nothing is doubled or scaled.

The tank is split into parts so lib/draw.lua can animate them: tracks (three
frames of tread movement), hull, turret (hatch shut / open), barrel (rotated
for elevation, slid back for recoil), a muzzle flash, and burnt wreck parts.
Every part except the barrel, flash and flying turret shares one origin: the
bottom centre of the cell (column 40, bottom of row 47), where the tracks meet
the ground. The barrel's pivot (inside the mantlet) and the flash's centre are
the cell centre (40, 24).

Shape, measured from that origin for a tank facing right (lib/tank.lua uses
the same numbers): tracks -36..+35 wide; hull deck 23 high; turret -18..+15,
roof 34 high; hatch at -4; barrel pivot at (+16, 28 high), 36 long.
"""
import math
import sys
from pathlib import Path
from PIL import Image

CW, CH, COLS, ROWS = 80, 48, 4, 3
PALETTE = {
    "H": (214, 238, 160), "L": (176, 214, 112), "G": (124, 164, 72), "d": (72, 104, 52), "k": (48, 70, 36),
    "W": (255, 255, 255), "w": (184, 184, 196), "g": (112, 112, 128), "s": (84, 84, 98), "D": (56, 56, 68),
    "B": (28, 28, 34), "Y": (255, 214, 64), "O": (255, 136, 0), "R": (216, 60, 12),
}
BURNT = {
    "H": (110, 104, 98), "L": (92, 86, 80), "G": (64, 60, 56), "d": (44, 42, 40), "k": (30, 28, 28),
    "W": (150, 140, 130), "w": (110, 104, 100), "g": (74, 70, 70), "s": (56, 52, 54), "D": (40, 38, 40), "B": (20, 20, 22),
    "Y": (90, 70, 40), "O": (120, 60, 20), "R": (90, 30, 10),
}


class Grid:
    def __init__(self):
        self.px = {}

    def set(self, x, y, c):
        if 0 <= x < CW and 0 <= y < CH:
            self.px[(x, y)] = c

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.set(x, y, c)

    def hline(self, x0, x1, y, c):
        self.rect(x0, y, x1, y, c)

    def disc(self, cx, cy, r, c):
        """Filled circle centred between pixels when cx/cy end in .5."""
        for y in range(int(cy - r) - 1, int(cy + r) + 2):
            for x in range(int(cx - r) - 1, int(cx + r) + 2):
                if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r:
                    self.set(x, y, c)

    def erase(self, x, y):
        self.px.pop((x, y), None)

    def shifted(self, dx, dy):
        g = Grid()
        for (x, y), c in self.px.items():
            g.set(x + dx, y + dy, c)
        return g


# ---------------------------------------------------------------- tracks: rows 36-47
WHEELS = (18.5, 29.5, 40.5, 51.5, 62.5)      # road wheels
AXLE_Y = 41.5


def wheel(g, cx, r):
    """A rim, a dark dish and a hub, shaded (no highlights): the lower right of
    the rim is a step darker, and the rim's shadow falls across the top left of
    the dish."""
    inner = r - 1.6
    for y in range(int(AXLE_Y - r) - 1, int(AXLE_Y + r) + 2):
        for x in range(int(cx - r) - 1, int(cx + r) + 2):
            dx, dy = x + 0.5 - cx, y + 0.5 - AXLE_Y
            dist = (dx * dx + dy * dy) ** 0.5
            if dist > r:
                continue
            if dist > inner:                               # the rim
                g.set(x, y, "s" if dx + dy > 1 else "g")
            elif dist > inner - 1.1 and dx + dy < -1:      # shadow inside the rim
                g.set(x, y, "B")
            else:                                          # the dish
                g.set(x, y, "D")
    hx, hy = int(cx) - 1, int(AXLE_Y) - 1                  # the hub
    g.rect(hx, hy, hx + 1, hy + 1, "g")
    g.set(hx + 1, hy + 1, "s")


def tracks(frame):
    g = Grid()
    # the loop of track: a rounded band
    g.rect(9, 36, 70, 47, "D")
    g.disc(9.5, AXLE_Y, 6, "D")
    g.disc(70.5, AXLE_Y, 6, "D")
    g.rect(9, 38, 70, 45, "B")                 # inside of the loop
    g.disc(9.5, AXLE_Y, 4, "B")
    g.disc(70.5, AXLE_Y, 4, "B")
    wheel(g, 9.5, 4)                           # drive sprocket (rear)
    wheel(g, 70.5, 4)                          # idler (front)
    for cx in WHEELS:
        wheel(g, cx, 4.6)
    for x in (24, 35, 46, 57):                 # return rollers under the top run
        g.rect(x, 38, x + 1, 38, "g")
    # tread links: one light pixel every third pixel, moving along the loop
    for x in range(9, 71):
        if (x + frame) % 3 == 0:
            g.set(x, 36, "g")
        if (x - frame) % 3 == 0:
            g.set(x, 47, "g")
    for i, a in enumerate(range(100, 270, 16)):  # round the ends
        t = math.radians(a)
        if (i + frame) % 3 == 0:
            g.set(int(9.5 + 5.6 * math.cos(t)), int(AXLE_Y + 5.6 * math.sin(t)), "g")
        if (i - frame) % 3 == 0:
            g.set(int(70.5 - 5.6 * math.cos(t)), int(AXLE_Y + 5.6 * math.sin(t)), "g")
    return g


# ---------------------------------------------------------------- hull: rows 24-35
def hull():
    g = Grid()
    g.rect(3, 26, 66, 35, "G")                 # the side of the hull
    for i in range(11):                        # sloped front plate (glacis)
        x = 66 + i
        g.rect(x, 25 + i, x, 35, "G")
        g.set(x, 25 + i, "L")
    g.hline(6, 66, 25, "L")                    # the deck's edge
    g.hline(4, 66, 26, "H")
    g.rect(1, 27, 3, 34, "d")                  # rear plate
    g.rect(4, 22, 7, 25, "D")                  # exhaust stacks
    g.rect(10, 23, 12, 25, "D")
    g.hline(4, 7, 22, "g")
    g.hline(10, 12, 23, "g")
    g.hline(3, 77, 33, "d")                    # fender, overhanging the tracks
    g.hline(3, 77, 34, "k")
    g.hline(3, 77, 35, "k")
    g.hline(4, 76, 32, "L")
    g.rect(14, 28, 23, 31, "d")                # tool box
    g.hline(14, 23, 28, "G")
    g.set(18, 30, "k")
    for x in range(28, 64, 6):                 # rivets
        g.set(x, 30, "L")
    g.set(2, 28, "R")                          # tail light
    g.rect(68, 29, 69, 30, "Y")                # headlight, on the front plate
    g.set(69, 29, "W")
    return g


# ---------------------------------------------------------------- turret: rows 11-25
def turret(open_hatch):
    g = Grid()
    g.hline(30, 48, 14, "L")
    g.hline(27, 51, 15, "L")
    g.hline(28, 50, 15, "H")
    g.rect(24, 16, 54, 23, "G")
    g.rect(25, 24, 53, 24, "d")                # turret ring
    g.rect(27, 25, 51, 25, "k")
    g.hline(24, 54, 22, "d")
    g.hline(24, 54, 23, "d")
    for y, x in ((16, 55), (17, 56), (18, 56), (19, 56), (20, 56), (21, 55)):   # rounded front
        g.rect(54, y, x, y, "G")
    g.rect(55, 17, 59, 22, "k")                # gun mantlet
    g.hline(55, 59, 17, "d")
    g.rect(22, 17, 26, 22, "d")                # stowage bin on the rear
    g.hline(22, 26, 17, "G")
    g.rect(48, 18, 50, 18, "B")                # vision slit
    g.rect(44, 12, 45, 13, "g")                # periscope
    g.set(44, 12, "w")
    if open_hatch:
        g.rect(33, 13, 39, 14, "B")            # the open hatch
        g.rect(31, 6, 32, 13, "g")             # its lid, standing up
        g.rect(31, 6, 31, 12, "w")
    else:
        g.rect(33, 12, 39, 14, "g")            # the shut cupola
        g.hline(34, 38, 12, "w")
        g.set(36, 11, "g")
    return g


# ---------------------------------------------------------------- barrel (pivot = cell centre)
def barrel():
    g = Grid()
    g.rect(40, 22, 74, 25, "G")
    g.hline(40, 74, 22, "L")
    g.hline(40, 74, 23, "H")
    g.hline(40, 74, 25, "d")
    g.rect(52, 21, 57, 26, "G")                # fume extractor
    g.hline(52, 57, 21, "L")
    g.hline(52, 57, 26, "d")
    g.rect(71, 21, 76, 26, "g")                # muzzle brake
    g.hline(71, 76, 21, "w")
    g.rect(73, 23, 74, 24, "B")
    return g


def flash(big):
    """Muzzle flash centred on the cell centre, pointing right."""
    g = Grid()
    length, height = (18, 7) if big else (10, 4)
    for x in range(-length, length + 1):
        reach = height * (1 - abs(x) / (length + 1)) ** 0.8
        for y in range(-height, height + 1):
            if abs(y) <= reach:
                d = max(abs(x) / length, abs(y) / max(reach, 0.1))
                g.set(40 + x, 24 + y, "W" if d < 0.35 else ("Y" if d < 0.7 else "O"))
    for x in range(-length - 4, -length + 2, 2):   # sparks flung out of the side ports
        g.set(40 + x, 24 - height, "Y")
        g.set(40 + x, 24 + height, "Y")
    return g


CELLS = {
    0: (tracks(0), PALETTE), 1: (tracks(1), PALETTE), 2: (tracks(2), PALETTE),
    3: (hull(), PALETTE), 4: (turret(False), PALETTE), 5: (turret(True), PALETTE),
    6: (barrel(), PALETTE),
    7: (turret(True).shifted(40 - 39, 24 - 18), BURNT),   # blown-off turret, centred
    8: (tracks(0), BURNT), 9: (hull(), BURNT),
    10: (flash(True), PALETTE), 11: (flash(False), PALETTE),
}


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets/tank.png"
    sheet = Image.new("RGBA", (CW * COLS, CH * ROWS), (0, 0, 0, 0))
    for index, (grid, pal) in CELLS.items():
        ox, oy = (index % COLS) * CW, (index // COLS) * CH
        for (x, y), c in grid.px.items():
            sheet.putpixel((ox + x, oy + y), pal[c] + (255,))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"wrote {out} ({sheet.width}x{sheet.height}, {len(CELLS)} cells)")


if __name__ == "__main__":
    main()
