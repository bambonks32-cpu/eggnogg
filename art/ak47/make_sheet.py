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

CELL, COLS, ROWS = 16, 8, 4
PALETTE = {
    ".": (0, 0, 0, 0),
    "W": (255, 255, 255, 255),   # bright metal
    "w": (184, 184, 196, 255),   # metal mid
    "g": (112, 112, 128, 255),   # metal dark
    "Y": (255, 214, 64, 255),    # wood highlight / hot core
    "O": (255, 136, 0, 255),     # wood
    "R": (216, 60, 12, 255),     # wood shadow
    "G": (124, 164, 72, 255),    # olive (rocket warhead, grenade)
    "d": (72, 104, 52, 255),     # olive shadow
    "L": (176, 214, 112, 255),   # olive highlight
    "C": (120, 240, 255, 255),   # glowing core (portal gun)
    "c": (40, 150, 200, 255),    # core, dimmer
    "K": (44, 44, 54, 255),      # black grip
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
    7: grid({8: "......OYYY......"}),                # big spent case (anti-materiel rifle)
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

# --- G-17 pistol -----------------------------------------------------------
G17 = {5: ".........O......", 6: "...WWWWWWW......", 7: "...wwwwwww......",
       8: "...ggg.g........", 9: "...gg...........", 10: "...gg..........."}
G17_NO_MAG = dict(G17)
G17_NO_MAG.update({10: BLANK})
CELLS.update({
    12: grid(G17),
    13: grid({7: ".......g........", 8: ".......gg.......", 9: "........g......."}),   # pistol magazine
    14: grid(G17_NO_MAG),                                                                  # magazine out
})

# --- Anti-materiel rifle: two cells long (16 = rear half, 17 = barrel half) --
# The bolt knob sits on top of the receiver (column 3, row 5); the support hand
# holds the handguard under the barrel (columns 10-15, row 8).
AMR = {
    4:  ".....RWWWWWg....",
    5:  "...Wg.g...g.....",
    6:  "gggwWWWWWWWWWWWW",
    7:  "gggwwwwwwwwwwwww",
    8:  "gg..g.ggg.gggggg",
    9:  "g...g.ggg.......",
    10: "......ggg.......",
}
AMR_NO_MAG = dict(AMR)
AMR_NO_MAG.update({8: "gg..g.....gggggg", 9: "g...g...........", 10: BLANK})
CELLS.update({
    16: grid(AMR),
    17: grid({5: "...........g.g..", 6: "WWWWWWWWWWWWWWW.", 7: ".gggg......g.g.."}),
    18: grid(AMR_NO_MAG),
    19: grid({6: ".......ggg......", 7: ".......gwg......", 8: ".......ggg......", 9: ".......ggg......"}),  # AMR magazine
})

# --- RPG-7 -------------------------------------------------------------------
# 20: the launcher tube, facing right, a full 16 pixels: rear blast cone
# (columns 0-2), wooden heat guard, optical sight, rear grip (column 6) and
# trigger grip (column 9), muzzle at column 15. The rocket is its own sprite (22),
# drawn sticking out of the muzzle when loaded: about 22 pixels in all.
CELLS.update({
    20: grid({4:  ".........gg.....",
              5:  "gg.......Wg.....",
              6:  "gggWWWOOOOOWWWWg",
              7:  "gggwwwOOOOOwwwwg",
              8:  "gggwggRRRRRggggg",
              9:  "gg....g..g......",
              10: "......g..gg....."}),
    # 22: the rocket: yellow fins, grey stem and a big green warhead. Its axis is
    # the boundary between rows 7 and 8; the warhead base is column 8.
    22: grid({5:  ".........GG.....",
              6:  "...Y....dLGG....",
              7:  "...YggggdLLGGY..",
              8:  "...YggggdGGGdY..",
              9:  "...Y....dGdd....",
              10: ".........dd....."}),
})

# --- Grenade -----------------------------------------------------------------
# A bright metal "pineapple" with a yellow lever and an orange ring pin, so it
# reads against the dark rooms like the game's other weapons.
GRENADE = {
    6:  "........gYY.....",
    7:  ".......wWwY.....",
    8:  "......wWWWwY....",
    9:  "......wgwgw.....",
    10: "......wWWWw.....",
    11: ".......wgw......",
}
PINNED = dict(GRENADE)
PINNED.update({4: "......OO........", 5: ".....O..O.......", 6: "......OOgYY....."})
CELLS.update({
    24: grid(PINNED),                                                       # pinned
    25: grid(GRENADE),                                                      # pin pulled
    26: grid({7: "......OO........", 8: ".....O..Ogg.....", 9: "......OO........"}),   # the pin
})

# Portal gun: a PLACEHOLDER, meant to be repainted. A chunky white body with a
# black grip, a glowing core in the middle and three prongs round the muzzle.
# Facing right; the grip sits where the other guns' grips do (lib/weapon.lua).
PORTAL_GUN = {
    4:  ".....wWWWW......",
    5:  "....wWWWWWWw..g.",
    6:  "...wWWcCCcWWwgK.",
    7:  "..wWWWCCCCWWwKCC",
    8:  "..gwwwcCCcwwwgK.",
    9:  "...ggKKgwwgg..g.",
    10: "....KK..........",
    11: "....KK..........",
}
CELLS.update({
    27: grid(PORTAL_GUN),                                                   # held
    28: grid(PORTAL_GUN),                                                   # on the floor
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
