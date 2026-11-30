#!/usr/bin/env python3
"""Generate the armed-player body sheet for the AK-47 mod.

    python3 art/ak47/make_body.py         # writes mods/ak47/assets/body.png

While a player holds the AK the mod hides the game's body and draws these frames
instead, so the arms can hold the gun. They follow the six frames the game uses
for a bare-fisted player (two idle, one skid, three run/jump), redrawn without
arms; the mod draws the arms itself, pixel by pixel, from the shoulder to the gun.

Like the game's own sheet, each frame has three parts tinted per player:
  a = skin, c = clothing, b = dark (eyes, belt).
The sheet stores them as three rows of white masks, 16 cells wide: row 0 skin,
row 1 clothing, row 2 dark (so a frame's cells are column, 16 + column, 32 + column). Columns follow FRAMES below; lib/weapon.lua maps the game's sprite
numbers to these columns.
"""
import sys
from pathlib import Path
from PIL import Image

CELL = 16

FRAMES = {
    "idle_a": [  # game sprite 24
        "................", ".....a.a.a......", "......aaaaa.....", "......aaaaaa....",
        "......aabaab....", "......aabaab....", ".....caaaaaa....", ".....ccccc......",
        ".....ccccc......", ".....ccccc......", "......bbb.......", "......ccccc.....",
        "......cccccc....", ".....aaa..aa....", "....aaa..aa.....", "....aa....aa....",
    ],
    "idle_b": [  # game sprite 25
        "................", "......a.a.a.....", ".......aaaaa....", ".......aaaaaa...",
        ".......aabaab...", ".......aabaab...", "......caaaaaa...", "......ccccc.....",
        "......ccccc.....", "......cccc......", "......cbbb......", ".......cccc.....",
        "......cccccc....", "....aaaa..aaa...", "...aaaa....aa...", "...a.......aaa..",
    ],
    "skid": [  # game sprite 26
        "................", ".....a.a.a......", "......aaaaa.....", "......aaaaaa....",
        "......aabaab....", "......aabaab....", ".....caaaaaa....", ".....ccccc......",
        ".....ccccc......", ".....ccccc......", "......bbb.......", "......cccc......",
        ".......cccc.....", "......aaaaa.....", ".....aaa.aa.....", "......aa.aaa....",
    ],
    "run_a": [  # game sprite 8 (also rising in a jump)
        "................", ".....aaaaa......", "....aaaaaaa.....", ".....aabaab.....",
        ".....aabaab.....", "......aaaaa.....", ".....cccc.......", ".....cccc.......",
        ".....cccb.......", ".....ccbbc......", ".....aacccc.....", ".....ccccaa.....",
        "....aaa..aa.....", "...aaa...aaa....", "...aa...........", "...aa...........",
    ],
    "run_b": [  # game sprite 9 (also falling)
        "......a.a.a.....", ".......aaaaa....", ".......aaaaaa...", ".......aabaab...",
        ".......aabaab...", ".......caaaaa...", ".......cccc.....", ".......ccc......",
        ".......ccc......", ".......bbb......", ".......cccc.....", "....aaaccccc....",
        "....aaaa..aaa...", "...........aa...", "...........aaa..", "................",
    ],
    "run_c": [  # game sprite 10
        "................", "......a.a.a.....", ".......aaaaa....", ".......aaaaaa...",
        ".......aabaab...", ".......aabaab...", "........aaaaa...", ".......cccc.....",
        ".......ccc......", ".......ccc......", ".......bbb......", ".......ccc......",
        "......aaaa......", "......aaaa......", ".......aa.......", ".......aaa......",
    ],
    # Melee frames, so a held grenade can stay in the fist while punching and
    # kicking. The game draws its fist arms separately; these are its bodies.
    "punch": [  # game sprite 32
        "................", "......a.a.a.....", ".......aaaaa....", ".......aaaaaa...",
        ".......aaaaab...", ".......aaaaab...", ".......ccccaa...", "......ccccc.....",
        "......ccccc.....", "......cccc......", "......bbb.......", "......cccc......",
        ".....cccccc.....", "...aaaa..aaa....", "..aaaa....aa....", "..a.......aaa...",
    ],
    "recover": [  # game sprite 21
        "................", "....a.a.a.......", ".....aaaaa......", ".....aaaaaa.....",
        ".....aaaaab.....", ".....aaaaab.....", ".....ccccaa.....", "....ccccc.......",
        "....ccccc.......", "....cccc........", ".....bbb........", ".....ccccc......",
        ".....cccccc.....", "....aaa..aa.....", "...aaa..aa......", "...aa....aa.....",
    ],
    "kick": [  # game sprite 36
        "................", "................", ".a.a.a..........", "aaaaa...........",
        "aaaaaa..........", "aaaaab..........", "aaaaab..........", "aaaaaa..........",
        ".cccccc.........", ".cccaaacb.......", "..cccaaacc......", ".....cccc.......",
        ".....aaa........", ".....aa.........", "....aa..........", "...aaa..........",
    ],
    "windup": [  # throwing pose: leaning back, front foot planted forward
        "................", "....a.a.a.......", ".....aaaaa......", ".....aaaaaa.....",
        ".....aabaab.....", ".....aabaab.....", "....caaaaaa.....", ".....ccccc......",
        ".....ccccc......", ".....ccccc......", "......bbb.......", "......ccccc.....",
        ".....cccccc.....", "....aaa...aa....", "...aaa.....aa...", "...aa......aaa..",
    ],
    "reload": [  # standing reload: head dropped and pushed forward, looking at the gun
        "................", "................", "......a.a.a.....", ".......aaaaa....",
        ".......aaaaaa...", ".......aabaab...", ".....ccaabaab...", ".....ccaaaaaa...",
        ".....ccccc......", ".....ccccc......", "......bbb.......", "......ccccc.....",
        "......cccccc....", ".....aaa..aa....", "....aaa..aa.....", "....aa....aa....",
    ],
}
ORDER = ["idle_a", "idle_b", "skid", "run_a", "run_b", "run_c", "reload", "punch", "recover", "kick", "windup"]
COLS = 16
LAYERS = "acb"

def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "mods/ak47/assets/body.png"
    sheet = Image.new("RGBA", (CELL * COLS, CELL * len(LAYERS)), (0, 0, 0, 0))
    for column, name in enumerate(ORDER):
        rows = FRAMES[name]
        assert len(rows) == CELL and all(len(r) == CELL for r in rows), f"{name} is not 16x16"
        for layer, key in enumerate(LAYERS):
            for y, row in enumerate(rows):
                for x, ch in enumerate(row):
                    assert ch in ".acb", f"{name}: unexpected {ch!r}"
                    if ch == key:
                        sheet.putpixel((column * CELL + x, layer * CELL + y), (255, 255, 255, 255))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"wrote {out} ({sheet.width}x{sheet.height}, {len(ORDER)} frames x {len(LAYERS)} layers)")

if __name__ == "__main__":
    main()
