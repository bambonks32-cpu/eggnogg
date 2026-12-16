#!/usr/bin/env python3
"""Build the Arcade's sprite sheet from the pixel drawings below.

    tools/arcade/build_art.py [preview.png]

Writes mods/arcade/assets/arcade.png (16 x 16 cells, 8 per row) and
mods/arcade/lib/art.lua (the cell number of every drawing). With an argument it
also writes an enlarged preview on the game's dark background.

Every drawing is our own, made to sit next to the game's: one drawn pixel per
game pixel, no outlines, the game's four greys for anything that is not a sword
(the only coloured things in the game are swords), light from the upper left.

The second half of the file is map tiles (MAP_TILES): drawings the game itself
draws as part of a wing's map, under the players, in the wing's colours.
tools/arcade/build_map.py asks wing_tiles() for them.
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


# A chain across a door that is still locked (two cells side by side), and its padlock.
DRAWINGS["chain"] = """
................
................
................
................
................
................
.WWL.....WWL....
W...LMMMW...LMMM
.LLM.....LLM....
................
................
................
................
................
................
................
"""
DRAWINGS["padlock"] = """
................
................
................
......LLLL......
.....L....M.....
.....L....M.....
.....L....M.....
....WWWWWWLL....
....WLLLLLLM....
....WLLKKLLM....
....WLLKKLMM....
....WLLLLMMM....
.....LMMMMM.....
................
................
................
"""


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


# ---------------------------------------------------------------- map tiles
#
# A wing's map may bring tiles of its own (MAP_FORMAT.md, "V2 symbolic tiles"): the game
# draws them with the map, under the players, and multiplies them by the room's colours.
# So they are drawn in greys and take on the wing's palette, like the game's own tiles.
# Background architecture stays in the lower greys: bright is for what is solid.
#
# A tile is one letter in a room's drawing. A drawing larger than a cell stands on its
# letter's cell and grows up and to the right from it. `mark`: the mod is told where the
# letters are (lib/rooms.lua, like the eggs' and the cup's).
TILE_GREYS = {".": None, "#": 0, "K": 32, "k": 56, "D": 88, "d": 120, "M": 152, "L": 200, "W": 255}

# The hall's door: a wooden leaf in a stone arch, and over it the plate on which the
# medal sword of its room hangs. Two cells wide, four high.
DOOR = """
................................
................................
................................
................................
.......MMMMMMMMMMMMMMMMMM.......
......M##################k......
......M#KDKKKKKKKKKKKKDKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
.......kkkkkkkkkkkkkkkkkk.......
................................
................................
................................
................................
............MMMMMMMk............
............MDDDDDDk............
............MDDDDDDk............
..........MMKDDDDDDKdd..........
........MMDDKDDDDDDKDDdd........
.......MDDDDKkkkkkkKDDDDd.......
......MKDDDk########kDDDKk......
.....MDDKk##kkKkkkKk##kKDDk.....
....MDDDk#KkkkKkkkKkkk#kDDDk....
....MDDk#kKkkkKkkkKkkkK#kDDk....
...KKDDk#kKkkkKkkkKkkkKkkDDKK...
...MDKK#kkKkkkKkkkKkkkKk#KKDk...
..MDDDk#kkKkkkKkkkKkkkKkkdDDDk..
..MDDk#kkkKkkkKkkkKkkkKkk#dDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..KKKK#kkkKkkkKkkkKkkkKkkkKKKK..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#ddddddddddddddddddkdDDk..
..MDDk#DMDDDMDDDMDDDMDDDMkdDDk..
..MDDk#KKKKKKKKKKKKKKKKKKkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..KKKK#kkkKkkkKkkkKkkkKkkkKKKK..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkdddkkkdDDk..
..MDDk#kkkKkkkKkkkKkMKMkkkdDDk..
..MDDk#kkkKkkkKkkkKkM#MkkkdDDk..
..MDDk#kkkKkkkKkkkKkdMdkkkdDDk..
..KKKK#kkkKkkkKkkkKkkkKkkkKKKK..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#ddddddddddddddddddkdDDk..
..MDDk#DMDDDMDDDMDDDMDDDMkdDDk..
..MDDk#KKKKKKKKKKKKKKKKKKkdDDk..
..KKKK#kkkKkkkKkkkKkkkKkkkKKKK..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
..MDDk#kkkKkkkKkkkKkkkKkkkdDDk..
.MMMMMk#kkKkkkKkkkKkkkKkkMMMMMk.
.MDDDDk#kkKkkkKkkkKkkkKkkdDDDDk.
.MDDDDk#kkKkkkKkkkKkkkKkkdDDDDk.
.MDDDDk#kkKkkkKkkkKkkkKkkdDDDDk.
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMk
DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDk
"""

# The hall's stairwell: the door's arch and plate around an open doorway, a flight of steps
# going up in it. (The plate shows where it leads: arrows drawn by the mod.)
STAIRS = """
................................
................................
................................
................................
.......MMMMMMMMMMMMMMMMMM.......
......M##################k......
......M#KDKKKKKKKKKKKKDKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
......M#KKKKKKKKKKKKKKKKKk......
.......kkkkkkkkkkkkkkkkkk.......
................................
................................
................................
................................
............MMMMMMMk............
............MDDDDDDk............
............MDDDDDDk............
..........MMKDDDDDDKdd..........
........MMDDKDDDDDDKDDdd........
.......MDDDDKkkkkkkKDDDDd.......
......MKDDDk#########DDDKk......
.....MDDKk#############KDDk.....
....MDDDk###############DDDk....
....MDDk#################DDk....
...KKDDk#################DDKK...
...MDKK##################KKDk...
..MDDDk##################dDDDk..
..MDDk####################dDDk..
..MDDk####################dDDk..
..MDDk####################dDDk..
..KKKK####################KKKK..
..MDDk####################dDDk..
..MDDk####################dDDk..
..MDDk################MddddDDk..
..MDDk################DkkkdDDk..
..MDDk################DkkkdDDk..
..MDDk################DkkkdDDk..
..KKKK################DkkkKKKK..
..MDDk############MdddDkkkdDDk..
..MDDk############DkkkDkkkdDDk..
..MDDk############DkkkDkkkdDDk..
..MDDk############DkkkDkkkdDDk..
..MDDk############DkkkDkkkdDDk..
..MDDk########MdddDkkkDkkkdDDk..
..KKKK########DkkkDkkkDkkkKKKK..
..MDDk########DkkkDkkkDkkkdDDk..
..MDDk########DkkkDkkkDkkkdDDk..
..MDDk########DkkkDkkkDkkkdDDk..
..MDDk####MdddDkkkDkkkDkkkdDDk..
..MDDk####DkkkDkkkDkkkDkkkdDDk..
..MDDk####DkkkDkkkDkkkDkkkdDDk..
..KKKK####DkkkDkkkDkkkDkkkKKKK..
..MDDk####DkkkDkkkDkkkDkkkdDDk..
..MDDkMdddDkkkDkkkDkkkDkkkdDDk..
.MMMMMkkkkDkkkDkkkDkkkDkkMMMMMk.
.MDDDDkkkkDkkkDkkkDkkkDkkdDDDDk.
.MDDDDkkkkDkkkDkkkDkkkDkkdDDDDk.
.MDDDDkkkkDkkkDkkkDkkkDkkdDDDDk.
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMk
DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDk
"""

# A column between two sets of doors: capital, shaft (as many as it takes), base.
COLUMN_TOP = """
MDDDDDDDDDDDDDDk
MDDDDDDDDDDDDDDk
.kkkkkkkkkkkkkk.
.MDDDDDDDDDDDDk.
..MDDDDDDDDDDk..
..kkkkkkkkkkkk..
..MddDDKDDKDDk..
..kkkkkkkkkkkk..
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
"""
COLUMN_SHAFT = "\n".join(["...MdDDKDDKDk..."] * 16)
COLUMN_BASE = """
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
...MdDDKDDKDk...
..MddDDKDDKDDk..
..MDDDDDDDDDDk..
..kkkkkkkkkkkk..
.MMMMMMMMMMMMMk.
.MDDDDDDDDDDDDk.
.MDDDDDDDDDDDDk.
MMMMMMMMMMMMMMMk
DDDDDDDDDDDDDDDk
"""

# A chain a sign hangs on.
CHAIN = "\n".join([
    ".......Md.......",
    "......M..d......",
    "......M..d......",
    "......M..d......",
    ".......dD.......",
    ".......DD.......",
    ".......DD.......",
    ".......DD.......",
] * 2)


def board(width):
    """The board a set's name is written on (by the mod): dark, a light rim, a nail in every corner."""
    rows = []
    for y in range(16):
        row = []
        for x in range(width):
            if y in (0, 15) or (x in (0, width - 1) and y in (1, 14)):
                ch = "."
            elif y == 1 or x == 0:
                ch = "M"
            elif y == 14 or x == width - 1:
                ch = "k"
            elif y == 2 or x == 1:
                ch = "#"
            else:
                ch = "K"
            row.append(ch)
        rows.append(row)
    for x in (3, width - 4):
        for y in (4, 11):
            rows[y][x] = "D"
    return "\n".join("".join(r) for r in rows)


# The sheet's file in a map's folder. (Not "tiles.png": that is the name of the game's own
# sheet, which this repository's .gitignore keeps out.)
SHEET_NAME = "wing.png"

MAP_TILES = {
    "hall": [
        {"id": "door", "symbol": "D", "mark": True, "art": DOOR},
        {"id": "stairs", "symbol": "U", "mark": True, "art": STAIRS},
        {"id": "sign", "symbol": "B", "mark": True, "art": board(96)},
        {"id": "chain", "symbol": "h", "art": CHAIN},
        {"id": "column_top", "symbol": "J", "art": COLUMN_TOP},
        {"id": "column", "symbol": "j", "art": COLUMN_SHAFT},
        {"id": "column_base", "symbol": "b", "art": COLUMN_BASE},
    ],
}


def wing_tiles(wing):
    """A wing's own tiles: (sheet image, the map's "tileset", the letters the mod wants marked).
    None for a wing without any. Drawings of one size share a row of the sheet."""
    tiles = MAP_TILES.get(wing)
    if not tiles:
        return None
    sizes, drawn = {}, []
    for t in tiles:
        rows = t["art"].strip("\n").split("\n")
        w, h = len(rows[0]), len(rows)
        if any(len(r) != w for r in rows) or w % CELL or h % CELL:
            raise SystemExit("tile %s is not a whole number of cells, or its rows differ in length" % t["id"])
        drawn.append((t, rows, w, h))
        sizes.setdefault((w, h), []).append(t["id"])
    bands, y = {}, 0
    for (w, h), ids in sizes.items():
        bands[(w, h)] = y
        y += h
    sheet = Image.new("RGBA", (max(w * len(ids) for (w, h), ids in sizes.items()), y), (0, 0, 0, 0))
    defs = []
    for t, rows, w, h in drawn:
        index, top = sizes[(w, h)].index(t["id"]), bands[(w, h)]
        for py, row in enumerate(rows):
            for px, ch in enumerate(row):
                grey = TILE_GREYS[ch]
                if grey is not None:
                    sheet.putpixel((index * w + px, top + py), (grey, grey, grey, 255))
        defs.append({"id": t["id"], "symbol": t["symbol"], "collision": "pass_through", "layer": 0, "sprite_index": index,
                     "source_x": 0, "source_y": top, "source_w": w * len(sizes[(w, h)]), "source_h": h, "cell_w": w, "cell_h": h,
                     # (a tile is drawn about its cell's middle; its offset counts upwards)
                     "offset_x": w // 2 - CELL // 2, "offset_y": h // 2 - CELL // 2})
    tileset = {"sprite_sheet": SHEET_NAME, "cell_w": CELL, "cell_h": CELL, "tiles": defs}
    return sheet, tileset, {t["symbol"] for t in tiles if t.get("mark")}


if __name__ == "__main__":
    main()
