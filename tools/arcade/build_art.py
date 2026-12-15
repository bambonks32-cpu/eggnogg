#!/usr/bin/env python3
"""Build the Arcade's sprite sheet from the pixel drawings below.

    tools/arcade/build_art.py [preview.png]

Writes mods/arcade/assets/arcade.png (16 x 16 cells, 8 per row) and
mods/arcade/lib/art.lua (the cell number of every drawing). With an argument it
also writes an enlarged preview on the game's dark background.

Every drawing is our own, made to sit next to the game's: one drawn pixel per
game pixel, no outlines, the game's four greys for anything that is not a sword
(the only coloured things in the game are swords), light from the upper left.
"""
import os, sys
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PNG_OUT = os.path.join(ROOT, "mods", "arcade", "assets", "arcade.png")
LUA_OUT = os.path.join(ROOT, "mods", "arcade", "lib", "art.lua")
CELL, COLS = 16, 8

# The game's own greys (data/misc.png) and sword colours.
PALETTE = {
    ".": None,
    "W": (255, 255, 255), "L": (223, 223, 223), "M": (160, 160, 160), "D": (96, 96, 96), "K": (32, 32, 32),
    "O": (255, 109, 0), "Y": (255, 255, 0), "G": (0, 64, 0),
}

# The game's sword (data/misc.png, cell 0), as a template: p pommel, g grip,
# x guard, y guard centre, 1..4 the blade from hilt to tip.
SWORD = [
    "....x...........",
    "....yx..........",
    ".pggxy11223344..",
    "....xx..........",
    "....x...........",
]
# Medal swords, worst to best: (pommel, grip, guard, guard centre, blade 1..4).
MEDALS = {
    "bronze":    ((150, 75, 30), (60, 30, 20), (150, 75, 30), (215, 130, 60), (120, 60, 30), (170, 95, 45), (215, 135, 70), (245, 185, 120)),
    "silver":    ((120, 130, 150), (40, 45, 60), (120, 130, 150), (200, 208, 222), (105, 112, 130), (150, 158, 175), (200, 208, 222), (255, 255, 255)),
    "gold":      ((230, 150, 0), (90, 50, 0), (230, 150, 0), (255, 235, 90), (185, 110, 0), (235, 165, 0), (255, 210, 40), (255, 245, 150)),
    "platinum":  ((70, 150, 190), (20, 50, 80), (70, 150, 190), (170, 245, 255), (60, 140, 175), (110, 205, 225), (170, 245, 255), (255, 255, 255)),
    "developer": ((108, 119, 236), (45, 20, 90), (108, 119, 236), (255, 150, 220), (190, 40, 130), (240, 70, 165), (255, 140, 205), (255, 225, 245)),
    "none":      ((70, 70, 78), (45, 45, 52), (70, 70, 78), (70, 70, 78), (58, 58, 66), (58, 58, 66), (58, 58, 66), (58, 58, 66)),
}

DRAWINGS = {}

# A full white cell. Every filled rectangle the mod draws (particles, the cover
# between rooms, the dimming behind the card) is this cell stretched and tinted,
# so rectangles go through the same sprite batch as everything else and are
# drawn in the order they were asked for.
DRAWINGS["white"] = "\n".join(["W" * 16] * 16)

DRAWINGS["egg"] = """
................
................
................
.......WW.......
......WWWL......
.....WWWWLL.....
.....WWWLLL.....
....WWWLLLLM....
....WWLLLLLM....
....WLLLLLMM....
....LLLLLMMM....
.....LLMMMM.....
......MMMM......
................
................
................
"""

# The two halves an egg breaks into.
DRAWINGS["shell_top"] = """
................
................
................
................
.......WW.......
......WWWL......
.....WWWWLL.....
.....WWWLLL.....
....WWWLLLLM....
....W.WL.LL.....
................
................
................
................
................
................
"""
DRAWINGS["shell_bottom"] = """
................
................
................
................
................
.....W.L.L.M....
....WWLLLLLM....
....WLLLLLMM....
....LLLLLMMM....
.....LLMMMM.....
......MMMM......
................
................
................
................
................
"""

# The cup that ends a run: a glass that fills with eggnogg as eggs are popped.
CUP_FOOT = [
    ".....MMMMMM.....",
    ".......LM.......",
    ".......LM.......",
    "......MLMM......",
    ".....MLLLMM.....",
    "....MMMMMMMM....",
]
def cup(top):
    return "\n".join(["................"] * 2 + top + CUP_FOOT + ["................"] * 2)
DRAWINGS["cup_empty"] = cup([
    "................",
    "..M..........M..",
    "..MW.........M..",
    "..MW.........M..",
    "...M........M...",
    "....M......M....",
])
DRAWINGS["cup_low"] = cup([
    "................",
    "..M..........M..",
    "..MW.........M..",
    "..MW.........M..",
    "...MWWLWWWWLM...",
    "....MWWWWLLM....",
])
DRAWINGS["cup_high"] = cup([
    "................",
    "..M..........M..",
    "..MWWLWWWWWWLM..",
    "..MWWWWWWWWLLM..",
    "...MWWWWWWLLM...",
    "....MWWWWLLM....",
])
DRAWINGS["cup_full"] = cup([
    "....WW..WWW.....",
    "..MWWWWWWWWWWM..",
    "..MWWWWWWWWWLM..",
    "..MWWWWWWWWLLM..",
    "...MWWWWWWLLM...",
    "....MWWWWLLM....",
])


def sword_rows(colours):
    pommel, grip, guard, centre = colours[:4]
    blade = colours[4:]
    key = {"p": pommel, "g": grip, "x": guard, "y": centre, "1": blade[0], "2": blade[1], "3": blade[2], "4": blade[3]}
    rows = [[None] * CELL for _ in range(CELL)]
    for r, line in enumerate(SWORD):
        for c, ch in enumerate(line):
            if ch != ".":
                rows[6 + r][c] = key[ch]
    return rows


def drawing_rows(text):
    lines = [l for l in text.strip("\n").split("\n")]
    if len(lines) != CELL or any(len(l) != CELL for l in lines):
        raise SystemExit("a drawing is not %dx%d:\n%s" % (CELL, CELL, text))
    return [[PALETTE[ch] for ch in line] for line in lines]


def main():
    cells = [(name, drawing_rows(text)) for name, text in DRAWINGS.items()]
    cells += [("sword_" + name, sword_rows(colours)) for name, colours in MEDALS.items()]
    rows_needed = (len(cells) + COLS - 1) // COLS
    sheet = Image.new("RGBA", (COLS * CELL, rows_needed * CELL), (0, 0, 0, 0))
    for i, (name, rows) in enumerate(cells):
        ox, oy = (i % COLS) * CELL, (i // COLS) * CELL
        for y in range(CELL):
            for x in range(CELL):
                if rows[y][x]:
                    sheet.putpixel((ox + x, oy + y), rows[y][x] + (255,))
    os.makedirs(os.path.dirname(PNG_OUT), exist_ok=True)
    sheet.save(PNG_OUT)
    with open(LUA_OUT, "w") as f:
        f.write("-- Generated by tools/arcade/build_art.py. Do not edit.\n-- The cell of every drawing in assets/arcade.png (16 x 16 cells).\nreturn {\n")
        for i, (name, _) in enumerate(cells):
            f.write("  %s = %d,\n" % (name, i))
        f.write("}\n")
    print("%d drawings -> %s" % (len(cells), os.path.relpath(PNG_OUT, ROOT)))
    if len(sys.argv) > 1:
        k = 8
        prev = Image.new("RGBA", (sheet.width * k, sheet.height * k), (14, 16, 30, 255))
        big = sheet.resize((sheet.width * k, sheet.height * k), Image.NEAREST)
        prev.alpha_composite(big)
        prev.convert("RGB").save(sys.argv[1])


if __name__ == "__main__":
    main()
