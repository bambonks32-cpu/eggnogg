#!/usr/bin/env python3
"""Generate the AK-47 mod's sprite sheet (16x16 cells, 8 columns).

    python3 art/ak47/make_sheet.py        # writes mods/ak47/assets/ak47.png

Style follows the game's own weapon sprites (data/misc.png): tiny shapes, a white
to grey ramp for metal and a red / orange / yellow ramp for accents, no outlines.
Only weapon pieces live here. Effects (sparks, smoke, rings, the indicator arrow)
are drawn from the game's built-in white primitives and tinted in code.

Each cell is an ASCII grid so the art is easy to edit or replace. Keep the cell
order: lib/draw.lua refers to cells by index.
"""
import sys
from pathlib import Path
from PIL import Image

CELL, COLS, ROWS = 16, 8, 2
PALETTE = {
    ".": (0, 0, 0, 0),
    "W": (255, 255, 255, 255),   # bright metal
    "w": (184, 184, 196, 255),   # metal mid
    "g": (112, 112, 128, 255),   # metal dark
    "Y": (255, 214, 64, 255),    # wood highlight / hot core
    "O": (255, 136, 0, 255),     # wood
    "R": (216, 60, 12, 255),     # wood shadow
}

BLANK = "................"

def grid(rows_by_y):
    return [rows_by_y.get(y, BLANK) for y in range(CELL)]

AK = {
    5:  "....g........g..",
    6:  "OOOWWWWWYYOwwwwg",
    7:  "ROOwwwwwOOR.....",
    8:  "RR..O.gg........",
    9:  "....R..gg.......",
    10: "........g.......",
}
AK_NO_MAG = dict(AK)
AK_NO_MAG.update({8: "RR..O...........", 9: "....R...........", 10: BLANK})

CELLS = {
    0: grid(AK),                                   # AK-47, facing right
    1: grid(AK_NO_MAG),                            # magazine out (reloading)
    2: grid({7: "......gg........", 8: ".......gg.......", 9: "........g......."}),  # magazine
    3: grid({8: "....ROYYWWWW...."}),                # tracer, travelling right
    4: grid({5: ".........Y......", 6: "......Y.YY......", 7: ".....OYWWWYY....",   # muzzle flash, big
             8: "....OYWWWWWWYY..", 9: ".....OYWWWYY....", 10: "......Y.YY......",
             11: ".........Y......"}),
    5: grid({7: "......YWY.......", 8: ".....OYWWWY.....", 9: "......YWY......."}),  # muzzle flash, small
    6: grid({8: ".......YO......."}),                # spent casing
}

CELLS.update({
    # 8: double-barrel shotgun, facing right (grip in the same place as the AK's)
    8: grid({6: "..OOwWWWWWWWWWWW", 7: "OOOOwwwwwwwwwwwg", 8: "ROO.O..YYO......", 9: "R...R..........."}),
    # 9: the stock half on its own (the part that stays in the hands when it is open)
    9: grid({6: "..OO............", 7: "OOOO............", 8: "ROO.O...........", 9: "R...R..........."}),
    # 11: the barrel half on its own, in the same place as in cell 8. It is drawn
    # rotated about the hinge (between columns 3 and 4, under the barrels).
    11: grid({6: "....wWWWWWWWWWWW", 7: "....wwwwwwwwwwwg", 8: ".......YYO......"}),
    # 10: shotgun shell
    10: grid({8: ".......RRY......"}),
})

def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets/ak47.png"
    sheet = Image.new("RGBA", (CELL * COLS, CELL * ROWS), (0, 0, 0, 0))
    for index, rows in CELLS.items():
        assert len(rows) == CELL and all(len(r) == CELL for r in rows), f"cell {index} is not 16x16"
        ox, oy = (index % COLS) * CELL, (index // COLS) * CELL
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                sheet.putpixel((ox + x, oy + y), PALETTE[ch])
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"wrote {out} ({sheet.width}x{sheet.height}, {len(CELLS)} cells)")

if __name__ == "__main__":
    main()
