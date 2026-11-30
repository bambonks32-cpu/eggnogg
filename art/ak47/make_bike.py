#!/usr/bin/env python3
"""Generate the sportbike's sprite sheet (48x32 cells, 8 columns).

    python3 art/ak47/make_bike.py         # writes mods/ak47/assets/bike.png

An original bike modelled on the silhouette of the bikes in Akira (reference:
a red replica photographed side on). Facing right: a big front wheel with a
red disc and a glowing cyan rim, a tall angular cowl with a clear canopy over
the front, the body dropping steeply to a low black seat, a tall red tail fin
behind the seat, a matching rear wheel and a red hub cap sticking out of the
back with the tail light at its end. No markings.

Drawn at the game's own pixel size. Shading: angular painted panels lit from
the upper left, each facet a flat value with hard creases between them (sky
facets light, side facets base red, lower facets a purple-shifted shadow, a dark
core along the underside and a mid-tone rim of reflected light), small sharp
speculars on the glossy curves, dark tinted glass with one hard reflection.

The rider is the game's own ducking player frame, pixel for pixel, as white
masks tinted with the player's colours in code, like assets/body.png.

All cells share one centre: the cell centre (24, 16) is the bike's middle, so
lib/draw.lua turns every part about the same point for the backflip. The tyres
touch the ground at the bottom of row 30.

Cells:
  0-2  wheels, three frames of spin        3  body
  4    rider, skin   5  rider, clothing    6  rider, dark (eyes, belt)
"""
import math
import sys
from pathlib import Path
from PIL import Image

CW, CH, COLS, ROWS = 48, 32, 8, 1
PALETTE = {
    # glossy red paint: specular, sky facet, base, shadow facet (toward purple), core, reflected light
    "H": (255, 228, 216), "L": (252, 104, 88), "r": (218, 30, 44), "s": (152, 18, 58),
    "k": (80, 10, 44), "m": (170, 46, 82),
    # metal, rubber, glow
    "W": (255, 255, 255), "w": (190, 190, 204), "g": (120, 120, 138), "d": (82, 82, 100),
    "D": (52, 52, 68), "B": (24, 22, 30), "b": (46, 44, 58),
    "C": (120, 240, 255), "c": (60, 170, 220),                      # wheel rim light
    "T": (34, 48, 84), "t": (150, 190, 240), "Y": (255, 220, 96), "R": (255, 52, 52),
    "M": (255, 255, 255),                                            # rider masks (tinted in code)
}
REAR, FRONT, RADIUS = (9.5, 24.5), (40.5, 24.5), 5.8


class Grid:
    def __init__(self):
        self.px = {}

    def set(self, x, y, c):
        if 0 <= x < CW and 0 <= y < CH:
            self.px[(x, y)] = c


def inside(poly, x, y):
    """Point-in-polygon test at a pixel's centre."""
    px, py, hit = x + 0.5, y + 0.5, False
    for i in range(len(poly)):
        x0, y0 = poly[i]
        x1, y1 = poly[(i + 1) % len(poly)]
        if (y0 > py) != (y1 > py) and px < x0 + (py - y0) * (x1 - x0) / (y1 - y0):
            hit = not hit
    return hit


def fill(g, poly, colour):
    xs = [p[0] for p in poly]; ys = [p[1] for p in poly]
    for y in range(int(min(ys)), int(max(ys)) + 1):
        for x in range(int(min(xs)), int(max(xs)) + 1):
            if inside(poly, x, y):
                g.set(x, y, colour)


def line(g, x0, y0, x1, y1, colour):
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(steps + 1):
        g.set(round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps), colour)


def body():
    g = Grid()
    # Under the seat: a red frame in shadow with the dark motor block in it, and
    # the swing arm out to the rear hub. (Proportions measured off the reference.)
    fill(g, [(11, 20), (25, 19), (31, 23), (30, 26), (15, 26), (11, 23)], "s")
    fill(g, [(17, 23), (28, 23), (28, 27), (17, 27)], "D")
    line(g, 17, 23, 28, 23, "d")
    line(g, 11, 23, 30, 26, "k")
    fill(g, [(9, 24), (17, 23), (17, 25), (9, 25)], "r")
    line(g, 9, 24, 17, 23, "L")
    # Tail fin: a tall backrest right behind the seat, dropping to the rear wheel.
    fill(g, [(9, 20), (11, 16), (13, 13), (15, 12), (17, 14), (18, 20)], "r")
    fill(g, [(11, 16), (13, 13), (15, 12), (16, 13), (13, 15)], "L")     # facing the sky
    fill(g, [(9, 20), (10, 18), (14, 18), (14, 20)], "s")              # rear facet, in shadow
    line(g, 13, 13, 15, 12, "H")
    line(g, 17, 14, 18, 19, "k")                                       # its front edge
    # The seat: low and black, a little gloss on top.
    fill(g, [(18, 18), (25, 18), (25, 20), (18, 20)], "B")
    line(g, 19, 18, 24, 18, "b")
    # The front cowl: a red wedge under a clear canopy. Its rear edge runs from
    # the handlebars down to a pointed chin behind the front wheel; its lower
    # edge sweeps up over the top of the wheel to the nose.
    cowl = [(25, 15), (39, 14), (42, 18), (40, 20), (32, 25)]
    fill(g, cowl, "r")
    fill(g, [(25, 15), (39, 14), (40, 16), (27, 17)], "L")            # the strip under the glass catches the sky
    line(g, 27, 18, 40, 17, "k")                                       # crease along the side
    fill(g, [(29, 21), (38, 19), (40, 20), (32, 25)], "s")            # the lower facet, toward the chin
    line(g, 31, 24, 39, 20, "k")                                       # dark edge over the wheel
    line(g, 32, 25, 40, 21, "m")                                       # reflected light under it
    line(g, 36, 15, 39, 15, "H")                                       # glint on the nose
    g.set(41, 18, "Y")                                                 # headlight
    g.set(42, 18, "W")
    # The canopy: tinted glass rising from the nose back to the rider, one hard
    # reflection across it, the handlebars just under its back end.
    fill(g, [(25, 15), (26, 12), (30, 11), (34, 12), (39, 14)], "T")
    line(g, 28, 12, 33, 12, "t")
    line(g, 34, 13, 36, 13, "t")
    fill(g, [(24, 14), (26, 14), (26, 15), (24, 15)], "g")             # handlebar
    g.set(24, 14, "w")
    # Where the body sits over a wheel, a hard dark edge, so the parts read apart.
    body_px = dict(g.px)
    for (x, y), c in body_px.items():
        for nx, ny in ((x, y + 1), (x - 1, y), (x + 1, y)):
            if (nx, ny) not in body_px and in_wheel(nx, ny):
                g.set(x, y, "B" if c in "BDdb" else "k")
                break
    # The light pod on the rear wheel's upper back: a red cylinder, outlined,
    # with the tail light at its end.
    fill(g, [(2, 17), (9, 17), (9, 22), (2, 22)], "B")
    fill(g, [(3, 18), (8, 18), (8, 21), (3, 21)], "r")
    line(g, 3, 18, 8, 18, "L")
    line(g, 4, 18, 5, 18, "H")
    line(g, 3, 21, 8, 21, "k")
    for y in range(18, 22):
        g.set(2, y, "R")
    g.set(1, 19, "R")
    g.set(1, 20, "R")
    return g


def in_wheel(x, y):
    for cx, cy in (REAR, FRONT):
        if math.hypot(x + 0.5 - cx, y + 0.5 - cy) <= RADIUS:
            return True
    return False


def wheel(g, centre, frame):
    cx, cy = centre
    for y in range(int(cy - RADIUS) - 1, int(cy + RADIUS) + 2):
        for x in range(int(cx - RADIUS) - 1, int(cx + RADIUS) + 2):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            d = math.hypot(dx, dy)
            if d > RADIUS:
                continue
            if d > RADIUS - 1.1:
                c = "B"                          # tyre
            elif d > RADIUS - 1.9:
                c = "C" if dy < 0 else "c"       # the glowing rim, brighter on top
            elif d > RADIUS - 2.6:
                c = "k"                          # a dark ring between rim and disc
            elif d > 1.2:                        # the disc: darker than the body panels
                lit = -(dx + dy) / max(d, 0.01)
                c = "r" if lit > 0.6 else ("s" if lit > -0.3 else "k")
            else:
                c = "D"                          # hub
            g.set(x, y, c)
    g.set(int(cx - 2), int(cy - 3), "H")         # one sharp specular on the disc
    for k in range(3):                           # bolts that turn with the wheel
        a = math.radians(k * 120 + frame * 40)
        g.set(int(cx + 2.4 * math.cos(a)), int(cy + 2.4 * math.sin(a)), "k")


def wheels(frame):
    g = Grid()
    wheel(g, REAR, frame)
    wheel(g, FRONT, frame)
    return g


# The rider, seated: the game's own head (sprite 9, its top six rows, pixel
# for pixel: hair, face, eyes, chin), its torso and shorts leaning forward over
# the seat, the near thigh along the seat, the knee, the shin back down to the
# foot peg, and the arm out to the grip. Same parts, sizes and line widths as
# the game's player: a skin, c clothing, b dark; A is the arm on the grip, kept
# in a cell of its own so lib/draw.lua can swap it for an arm holding the G-17.
RIDER = [
    "....a.a.a.....",      # y 7   hair            (game sprite 9, row 0)
    ".....aaaaa....",      # y 8   head            (rows 1-4)
    ".....aaaaaa...",      # y 9
    ".....aabaab...",      # y 10  eyes
    ".....aabaab...",      # y 11
    "....ccaaaaa...",      # y 12  collar and chin (row 5)
    "...ccccAA.....",      # y 13  back bent forward; the upper arm
    "..cccccAAAA...",      # y 14  forearm, level
    "..cccc...AAA..",      # y 15  the hand round the grip
    "..bbbb........",      # y 16  belt
    "..ccccaaaa....",      # y 17  shorts on the seat; the thigh along it, to the knee
    "........aa....",      # y 18  shin, straight down like the game's legs
    "........aa....",      # y 19
    "........aaa...",      # y 20  foot on the peg
]
RIDER_X, RIDER_Y = 15, 7          # where RIDER's column 0 / row 0 land in the cell
GRIP = (26, 15)                   # where the hand closes on the grip (lib/bike.lua)


def rider_layer(keys):
    g = Grid()
    for dy, row in enumerate(RIDER):
        for dx, ch in enumerate(row):
            if ch in keys:
                g.set(RIDER_X + dx, RIDER_Y + dy, "M")
    return g


CELLS = {
    0: wheels(0), 1: wheels(1), 2: wheels(2), 3: body(),
    4: rider_layer("a"), 5: rider_layer("c"), 6: rider_layer("b"), 7: rider_layer("A"),
}


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets/bike.png"
    sheet = Image.new("RGBA", (CW * COLS, CH * ROWS), (0, 0, 0, 0))
    for index, grid in CELLS.items():
        ox, oy = (index % COLS) * CW, (index // COLS) * CH
        for (x, y), c in grid.px.items():
            sheet.putpixel((ox + x, oy + y), PALETTE[c] + (255,))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"wrote {out} ({sheet.width}x{sheet.height}, {len(CELLS)} cells)")


if __name__ == "__main__":
    main()
