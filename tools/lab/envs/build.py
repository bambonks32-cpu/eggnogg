#!/usr/bin/env python3
"""Generate the lab's standard test environments.

Each environment is a small map package (three rooms of 33x12 tiles: the middle
room holds the features, the outer rooms are flat) plus spots.lua, a table of
named places in world pixels that scripts read as lab.spots. Run this file to
rebuild every package under tools/lab/envs/.

Coordinates: the middle room starts at x = 528; a tile is 16 px; a player
standing on the floor (row 9) has feet at y = 143.85. Both players start on the
middle room's floor at x = 760 and x = 824, so columns 13-19 stay clear.
"""
import json, os

W, H, ROOM_X = 33, 12, 528
HERE = os.path.dirname(os.path.abspath(__file__))


def blank():
    rows = [[" "] * W for _ in range(H)]
    for r in (0, 1, 9, 10, 11):
        rows[r] = ["@"] * W
    return rows


def fill(rows, c0, r0, c1, r1, ch="@"):
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            rows[r][c] = ch


def col_x(c):
    return ROOM_X + 16 * c + 8


def spot(c, row=9):
    """A place to stand: the middle of column c, on top of the tile at `row`."""
    return {"x": col_x(c), "y": 16 * row - 0.15, "col": c, "row": row}


def flat():
    return blank(), {"open": spot(16), "left": spot(4), "right": spot(28)}, "Flat floor, nothing else."


def walls():
    rows = blank()
    spots = {"open": spot(16)}
    for name, c, h in (("w1", 2, 1), ("w2", 6, 2), ("w3", 10, 3), ("w4", 21, 4), ("w6", 25, 6)):
        fill(rows, c, 9 - h, c + 1, 8)
        spots[name] = {"left": spot(c - 1), "right": spot(c + 2), "top": spot(c, 9 - h), "height": h,
                       "x0": ROOM_X + 16 * c, "x1": ROOM_X + 16 * (c + 2)}
    return rows, spots, "Walls two tiles thick and 1, 2, 3, 4 and 6 tiles high (w1..w6), each with .left / .right / .top."


def shafts():
    rows = blank()
    spots = {"open": spot(16)}
    # (name, first free column, width): walls from row 3 down, open above row 3.
    for name, c, w in (("s1", 3, 1), ("s2", 8, 2), ("s3", 22, 3), ("s4", 28, 4)):
        fill(rows, c - 1, 3, c - 1, 8)
        fill(rows, c + w, 3, c + w, 8)
        spots[name] = {"floor": spot(c + (w - 1) // 2), "width": w, "x0": ROOM_X + 16 * c, "x1": ROOM_X + 16 * (c + w),
                       "top_y": 48}
    return rows, spots, "Shafts 1, 2, 3 and 4 tiles wide (s1..s4), walls 6 tiles high, open at the top (two free rows above)."


def ceilings():
    rows = blank()
    spots = {"open": spot(16)}
    for name, c0, c1, h in (("c1", 2, 6, 1), ("c2", 8, 12, 2), ("c3", 21, 25, 3)):
        fill(rows, c0, 8 - h, c1, 8 - h)
        spots[name] = {"left": spot(c0 - 1), "right": spot(c1 + 1), "inside": spot((c0 + c1) // 2), "height": h,
                       "x0": ROOM_X + 16 * c0, "x1": ROOM_X + 16 * (c1 + 1), "on_top": spot((c0 + c1) // 2, 8 - h)}
    fill(rows, 29, 7, 29, 7)
    spots["bonk"] = {"left": spot(27), "right": spot(31), "x0": ROOM_X + 16 * 29, "x1": ROOM_X + 16 * 30}
    return rows, spots, "Tunnels with 1, 2 and 3 free tiles of height (c1..c3) and a single block one tile above the floor (bonk)."


def ledges():
    rows = blank()
    spots = {"open": spot(16)}
    for name, c0, c1 in (("pit3", 2, 4), ("pit5", 7, 11)):
        fill(rows, c0, 9, c1, 11, " ")
        spots[name] = {"left": spot(c0 - 1), "right": spot(c1 + 1), "width": c1 - c0 + 1,
                       "x0": ROOM_X + 16 * c0, "x1": ROOM_X + 16 * (c1 + 1)}
    fill(rows, 21, 6, 21, 6)
    spots["plat1"] = {"on": spot(21, 6), "below": spot(21)}
    fill(rows, 23, 7, 25, 7)
    spots["plat3"] = {"on": spot(24, 7), "below": spot(24), "x0": ROOM_X + 16 * 23, "x1": ROOM_X + 16 * 26}
    for i, c in enumerate((28, 29, 30)):
        fill(rows, c, 8 - i, c, 8)
    fill(rows, 31, 5, 32, 8)
    spots["stairs"] = {"bottom": spot(27), "step1": spot(28, 8), "step2": spot(29, 7), "step3": spot(30, 6),
                       "top": spot(31, 5)}
    return rows, spots, "Pits 3 and 5 tiles wide (falling in kills), a one-tile platform, a 3-tile platform, stairs of one-tile steps."


def pits():
    rows = blank()
    spots = {"open": spot(16)}
    for name, c0, c1 in (("pit4", 3, 6), ("pit6", 22, 27)):
        fill(rows, c0, 9, c1, 11, " ")
        spots[name] = {"left": spot(c0 - 1), "right": spot(c1 + 1), "width": c1 - c0 + 1,
                       "x0": ROOM_X + 16 * c0, "x1": ROOM_X + 16 * (c1 + 1)}
    fill(rows, 9, 5, 10, 8)
    spots["wall4_then_pit"] = {"left": spot(8), "right": spot(11), "top": spot(9, 5)}
    return rows, spots, "Pits 4 and 6 tiles wide, and a wall 4 tiles high next to open floor."


def hazards():
    rows = blank()
    spots = {"open": spot(16)}
    rows[9][3] = "m"
    rows[9][7] = "m"
    rows[9][8] = "m"
    spots["mine"] = {"on": spot(3), "left": spot(1), "right": spot(5)}
    spots["mines2"] = {"on_a": spot(7), "on_b": spot(8), "left": spot(5), "right": spot(10)}
    fill(rows, 10, 9, 12, 9, "X")
    spots["spikes"] = {"left": spot(9), "right": spot(13), "x0": ROOM_X + 16 * 10, "x1": ROOM_X + 16 * 13}
    fill(rows, 21, 6, 22, 6, "v")
    spots["hanging_spikes"] = {"below": spot(21), "x0": ROOM_X + 16 * 21, "x1": ROOM_X + 16 * 23, "tile_row": 6}
    fill(rows, 24, 9, 26, 9, "w")
    spots["water"] = {"left": spot(23), "right": spot(27), "x0": ROOM_X + 16 * 24, "x1": ROOM_X + 16 * 27}
    rows[8][30] = "K"
    spots["spike_ball"] = {"at": spot(30), "left": spot(28)}
    return rows, spots, "One mine, two mines side by side, ground spikes (3 tiles), hanging spikes, shallow water (3 tiles), a spike ball."


def swords():
    rows = blank()
    spots = {"open": spot(16)}
    for i, c in enumerate((2, 6, 10, 22, 26)):
        rows[7][c] = "*"
        spots["sword%d" % (i + 1)] = spot(c)
    fill(rows, 28, 6, 30, 6)
    rows[4][29] = "*"
    spots["sword_on_platform"] = {"on": spot(29, 6), "below": spot(29)}
    return rows, spots, "Five sword pickup tiles on the floor and one on a 3-tile platform."


ENVS = {"flat": flat, "walls": walls, "shafts": shafts, "ceilings": ceilings, "ledges": ledges, "pits": pits,
        "hazards": hazards, "swords": swords}


def lua(v, indent=1):
    if isinstance(v, dict):
        pad = "  " * indent
        items = ["%s%s = %s" % (pad, k, lua(x, indent + 1)) for k, x in v.items()]
        return "{\n" + ",\n".join(items) + "\n" + "  " * (indent - 1) + "}"
    if isinstance(v, str):
        return json.dumps(v)
    return repr(v)


def main():
    outer = blank()
    for name, make in ENVS.items():
        rows, spots, about = make()
        d = os.path.join(HERE, name)
        os.makedirs(d, exist_ok=True)
        manifest = {
            "format": "eggnogg-map/v1", "id": "lab_" + name, "name": "Lab " + name, "author": "bambonks32-cpu",
            "description": "Research only: " + about, "sort_order": 0,
            "rules": {"mode": "swords", "round_end_rooms": "inner_only", "score_target": None, "armed_respawn_limit": 4},
            "layout": {"kind": "mirrored_source_rooms", "room_format": "vanilla_33x12", "order": ["center", "outer"]},
            "defaults": {"room": {"ambient": "none"}}, "rooms": {"center": {}, "outer": {}},
        }
        with open(os.path.join(d, "data.json"), "w") as f:
            json.dump(manifest, f, indent=2)
            f.write("\n")
        with open(os.path.join(d, "data.map"), "w") as f:
            f.write("; eggnogg-map/v1  lab environment: %s\n\n" % name)
            for room, grid in (("center", rows), ("outer", outer)):
                f.write("[%s]\n" % room)
                for r in grid:
                    f.write('"%s"\n' % "".join(r))
                f.write("\n")
        spots["about"] = about
        spots["room_x0"], spots["room_x1"], spots["floor_y"] = ROOM_X, ROOM_X + 16 * W, 143.85
        with open(os.path.join(d, "spots.lua"), "w") as f:
            f.write("-- Generated by tools/lab/envs/build.py: named places in world pixels.\nreturn " + lua(spots) + "\n")
        print("%-9s %s" % (name, about))
        for r in rows:
            print("   " + "".join(r))


if __name__ == "__main__":
    main()
