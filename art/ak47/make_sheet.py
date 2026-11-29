#!/usr/bin/env python3
"""Generate the placeholder AK-47 sprite sheet (16x16 cells, 8 columns).

    python3 art/ak47/make_sheet.py            # writes maps/ak47_arena/ak47.png

Placeholder art: every cell is drawn from the ASCII grids below so it is easy
to tweak or replace. Keep the cell order; entities.json refers to cells by index.
"""
import sys
from pathlib import Path
from PIL import Image

CELL, COLS, ROWS = 16, 8, 4
PALETTE = {
    ".": (0, 0, 0, 0),
    "M": (58, 60, 66, 255),      # gun metal, dark
    "m": (112, 116, 124, 255),   # gun metal, light
    "W": (150, 86, 38, 255),     # wood
    "w": (196, 124, 60, 255),    # wood highlight
    "Y": (255, 232, 96, 255),    # tracer / flash yellow
    "O": (255, 150, 40, 255),    # orange
    "H": (255, 255, 255, 255),   # white
    "R": (232, 48, 48, 255),     # warning red
    "B": (214, 170, 60, 255),    # brass
    "K": (24, 24, 28, 255),      # outline black
    "G": (92, 62, 30, 255),      # crate dark wood
}

def cell(*rows):
    return [r for r in rows]

CELLS = {
    # 0: ammo crate (a solid decorative tile, fills the whole cell)
    0: cell("KKKKKKKKKKKKKKKK", "KWWWWWWWWWWWWWWK", "KWGGGGGGGGGGGGWK", "KWGwwwwwwwwwwGWK",
            "KWGwGGGGGGGGwGWK", "KWGwGwwwwwwGwGWK", "KWGwGwGGGGwGwGWK", "KWGwGwGYYGwGwGWK",
            "KWGwGwGYYGwGwGWK", "KWGwGwGGGGwGwGWK", "KWGwGwwwwwwGwGWK", "KWGwGGGGGGGGwGWK",
            "KWGwwwwwwwwwwGWK", "KWGGGGGGGGGGGGWK", "KWWWWWWWWWWWWWWK", "KKKKKKKKKKKKKKKK"),
    # 1: AK-47 facing right, centred on the grip
    1: cell("................", "................", "................", "................",
            "................", ".........m......", "WW.mMMMMwwwMMMm.", "WWWMMMMMwww.....",
            ".W..W.MM........", "....W..MM.......", "........M.......", "................",
            "................", "................", "................", "................"),
    # 2: bullet tracer travelling right
    2: cell("................", "................", "................", "................",
            "................", "................", "................", "....OYYYYH......",
            "................", "................", "................", "................",
            "................", "................", "................", "................"),
    # 3: muzzle flash
    3: cell("................", "................", "................", "................",
            "......O.O.......", ".......Y........", ".....OYHYO......", "....YYHHHYY.....",
            ".....OYHYO......", ".......Y........", "......O.O.......", "................",
            "................", "................", "................", "................"),
    # 4: spent casing
    4: cell("................", "................", "................", "................",
            "................", "................", "................", ".......BB.......",
            ".......BB.......", "................", "................", "................",
            "................", "................", "................", "................"),
    # 5: incoming-drop warning marker
    5: cell("................", ".......RR.......", "......RYYR......", "......RYYR......",
            ".....RYKKYR.....", ".....RYKKYR.....", "....RYYKKYYR....", "....RYYKKYYR....",
            "...RYYYKKYYYR...", "...RYYYYYYYYR...", "..RYYYYKKYYYYR..", "..RYYYYKKYYYYR..",
            ".RYYYYYYYYYYYYR.", ".RRRRRRRRRRRRRR.", "................", "................"),
    # 6: arrow pointing right (toward the unheld AK)
    6: cell("................", "................", "................", "................",
            "........K.......", "........KK......", "...KKKKKKYK.....", "...KYYYYYYYK....",
            "...KKKKKKYK.....", "........KK......", "........K.......", "................",
            "................", "................", "................", "................"),
    # 7: reloading icon
    7: cell("................", "................", "................", "................",
            "................", "..KKKKKKKKKKKK..", "..KR.R.R.R.R.K..", "..K.R.R.R.R.RK..",
            "..KKKKKKKKKKKK..", "................", "................", "................",
            "................", "................", "................", "................"),
}

def ammo_cell(rounds):
    """Cells 8..16: a bar with 0..8 lit pips."""
    rows = ["................"] * 16
    pips = "".join(("Y" if i < rounds else "M") + ("." if i < 7 else "") for i in range(8))
    line = "." + pips  # 15 px wide, one pixel left margin
    rows = list(rows)
    for y in (6, 7, 8):
        rows[y] = line
    return rows

for n in range(9):
    CELLS[8 + n] = ammo_cell(n)

def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "maps/ak47_arena/ak47.png"
    sheet = Image.new("RGBA", (CELL * COLS, CELL * ROWS), (0, 0, 0, 0))
    for index, rows in CELLS.items():
        assert len(rows) == CELL and all(len(r) == CELL for r in rows), f"cell {index} is not 16x16"
        ox, oy = (index % COLS) * CELL, (index // COLS) * CELL
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                sheet.putpixel((ox + x, oy + y), PALETTE[ch])
    sheet.save(out)
    print(f"wrote {out} ({sheet.width}x{sheet.height}, {len(CELLS)} cells)")

if __name__ == "__main__":
    main()
