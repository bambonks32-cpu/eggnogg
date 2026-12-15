#!/usr/bin/env python3
"""Build the Arcade's map package and the room table the mod reads.

    tools/arcade/build_map.py            # writes maps/arcade/ and mods/arcade/lib/rooms.lua

Every challenge room ("chamber") is a text file in tools/arcade/rooms/: a few
`key: value` lines, a line of dashes, then the room drawn with the game's own map
symbols. Symbols the game does not know are markers for the mod (where the player
starts, where an egg hangs...; the list is in mods/arcade/lib/things.lua and arcade.lua): they are taken out of the map and listed in
rooms.lua with their positions.

The game allows 17 rooms per map, far fewer than there are challenges, so the
chambers are packed side by side into a few very large rooms, one per theme, each
chamber sealed inside solid rock. The mod moves the player between them.

The game also insists that every room can be reached from the first one, so each
big room is joined to the next by a doorway that leads nowhere: two open cells on
each side of the border, buried in the rock where no player and no camera gets.
"""
import hashlib, json, os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "tools", "arcade", "rooms")
MAP_OUT = os.path.join(ROOT, "maps", "arcade")
LUA_OUT = os.path.join(ROOT, "mods", "arcade", "lib", "rooms.lua")

CELL = 16
MAX_W, MAX_H = 128, 64          # the largest room the game accepts, in cells
MARGIN = 9                      # solid cells around the chambers of a room: no camera ever sees past the rock
GAP = 3                         # solid cells between two chambers
LINK_ROW, LINK_SPAN = 3, 2      # the buried doorway that joins two neighbouring big rooms

# Lines of a chamber file that do not change how the room plays. Everything else, and the
# drawing itself, goes into the room's hash: a saved best run counts only for the version
# of the room it was made in.
NOT_PLAY = {"name", "theme", "next", "dev", "platinum", "gold", "silver", "bronze"}

# Symbols the game itself understands (MAP_FORMAT.md, "Allowed glyphs").
NATIVE = set(" !#()*+-.12:=?@ACEFGHIKLNOPQSTWXYZ^_`cefilmqstuvwx|~")

# Room looks, one very large room per theme. Colours are the game's palette slots.
THEMES = {
    "hall": {"ambient": "dust", "appearance": {"primary": {
        "fg1": [0.93, 0.86, 0.72], "fg2": [0.55, 0.46, 0.40], "bg1": [0.16, 0.11, 0.16], "bg2": [0.07, 0.05, 0.09],
        "water": [0.15, 0.30, 0.60], "water_hi": [0.60, 0.80, 1.00], "special": [1.00, 0.80, 0.30], "special2": [0.90, 0.40, 0.30]}}},
    "cave": {"ambient": "dust", "appearance": {"primary": {
        "fg1": [0.70, 0.85, 0.95], "fg2": [0.35, 0.45, 0.62], "bg1": [0.08, 0.11, 0.20], "bg2": [0.03, 0.05, 0.10],
        "water": [0.10, 0.30, 0.70], "water_hi": [0.60, 0.85, 1.00], "special": [0.40, 0.90, 1.00], "special2": [0.30, 0.50, 1.00]}}},
}


def read_chamber(path):
    head, grid, in_grid = {}, [], False
    for line in open(path, encoding="utf-8").read().split("\n"):
        if in_grid:
            grid.append(line)
        elif line.strip().startswith("---"):
            in_grid = True
        elif line.strip() and not line.startswith("#"):
            key, _, value = line.partition(":")
            head[key.strip()] = value.strip()
    while grid and not grid[-1].strip():
        grid.pop()
    if not grid:
        sys.exit("%s: no room after the --- line" % path)
    width = max(len(r) for r in grid)
    grid = [list(r.ljust(width)) for r in grid]
    name = os.path.splitext(os.path.basename(path))[0]
    for r, row in enumerate(grid):
        for c, ch in enumerate(row):
            edge = r in (0, len(grid) - 1) or c in (0, width - 1)
            if edge and ch != "@":
                sys.exit("%s: row %d col %d is %r; the outer ring of a chamber must be solid (@)" % (name, r + 1, c + 1, ch))
    play = ["%s:%s" % (k, v) for k, v in sorted(head.items()) if k not in NOT_PLAY and not k.startswith("door")]
    digest = hashlib.sha1("\n".join(play + ["".join(row) for row in grid]).encode("utf-8")).hexdigest()[:8]
    return {"id": name, "head": head, "grid": grid, "w": width, "h": len(grid), "hash": digest}


def pack(chambers):
    """Shelf packing: fills rows left to right; opens a new big room when one is full."""
    rooms, cur = [], None
    def new_room():
        return {"items": [], "x": MARGIN, "y": MARGIN, "shelf_h": 0, "w": 0, "h": 0}
    for ch in sorted(chambers, key=lambda c: (-c["h"], c["id"])):
        if ch["w"] + 2 * MARGIN > MAX_W or ch["h"] + 2 * MARGIN > MAX_H:
            sys.exit("%s: %dx%d is too large for one room" % (ch["id"], ch["w"], ch["h"]))
        if cur is None:
            cur = new_room(); rooms.append(cur)
        if cur["x"] + ch["w"] + MARGIN > MAX_W:               # next shelf
            cur["x"], cur["y"], cur["shelf_h"] = MARGIN, cur["y"] + cur["shelf_h"] + GAP, 0
        if cur["y"] + ch["h"] + MARGIN > MAX_H:               # next room
            cur = new_room(); rooms.append(cur)
        cur["items"].append((ch, cur["x"], cur["y"]))
        cur["w"] = max(cur["w"], cur["x"] + ch["w"] + MARGIN)
        cur["h"] = max(cur["h"], cur["y"] + ch["h"] + MARGIN)
        cur["x"] += ch["w"] + GAP
        cur["shelf_h"] = max(cur["shelf_h"], ch["h"])
    return rooms


def lua_value(v, indent=""):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return json.dumps(v)
    if isinstance(v, list):
        return "{ " + ", ".join(lua_value(x) for x in v) + " }"
    if isinstance(v, dict):
        parts = []
        for k, x in v.items():
            key = k if isinstance(k, str) and k.isidentifier() else "[%s]" % json.dumps(k)
            parts.append("%s = %s" % (key, lua_value(x)))
        return "{ " + ", ".join(parts) + " }"
    raise TypeError(v)


def main():
    files = sorted(f for f in os.listdir(SRC) if f.endswith(".txt"))
    chambers = [read_chamber(os.path.join(SRC, f)) for f in files]
    by_theme = {}
    for ch in chambers:
        theme = ch["head"].get("theme", "hall")
        if theme not in THEMES:
            sys.exit("%s: unknown theme %r" % (ch["id"], theme))
        by_theme.setdefault(theme, []).append(ch)

    nodes, room_defs, map_lines, table = [], {}, ["; eggnogg-map/v2", "; The Arcade: generated by tools/arcade/build_map.py, do not edit", ""], {}
    node_x, start, sizes, parks, grids = 0, None, [], [], []
    for theme in THEMES:
        for n, room in enumerate(pack(by_theme.get(theme, []))):
            rid = "%s%d" % (theme, n + 1)
            grid = [["@"] * room["w"] for _ in range(room["h"])]
            grid[3][3] = grid[4][3] = " "                     # a sealed closet where the unused player waits
            parks.append([(node_x + 3) * CELL + 8, 5 * CELL])
            for ch, ox, oy in room["items"]:
                marks = {}
                for r, row in enumerate(ch["grid"]):
                    for c, sym in enumerate(row):
                        if sym in NATIVE:
                            grid[oy + r][ox + c] = sym
                        else:
                            grid[oy + r][ox + c] = " "
                            marks.setdefault(sym, []).append([(node_x + ox + c) * CELL, (oy + r) * CELL])
                entry = {"room": len(nodes), "x": (node_x + ox) * CELL, "y": oy * CELL, "w": ch["w"] * CELL, "h": ch["h"] * CELL,
                         "hash": ch["hash"], "marks": marks}
                for key, value in ch["head"].items():
                    if key != "theme":
                        try: entry[key] = float(value) if "." in value else int(value)
                        except ValueError: entry[key] = value
                table[ch["id"]] = entry
                if ch["id"] == "hub":
                    start = (rid, ox, oy, marks)
            grids.append(grid)
            room_defs[rid] = dict(THEMES[theme])
            nodes.append({"id": rid, "room": rid, "x": node_x, "y": 0, "mirror_x": False, "appearance": "primary"})
            node_x += room["w"]
            sizes.append(room["h"])
    links = []
    for i in range(len(nodes) - 1):
        for r in range(LINK_ROW, LINK_ROW + LINK_SPAN):
            grids[i][r][-1] = grids[i + 1][r][0] = " "
        links.append({"id": "%s_%s" % (nodes[i]["id"], nodes[i + 1]["id"]), "from": nodes[i]["id"], "from_side": "right",
                      "from_offset": LINK_ROW, "to": nodes[i + 1]["id"], "to_side": "left", "to_offset": LINK_ROW,
                      "span": LINK_SPAN, "one_way": False, "players": "both", "focus": "go"})
    for node, grid in zip(nodes, grids):
        map_lines.append("[%s]" % node["id"])
        map_lines += ['"%s"' % "".join(row) for row in grid]
        map_lines.append("")
    if start is None:
        sys.exit("no hub.txt: the match needs a room to start in")
    rid, ox, oy, marks = start
    def spawn(sym, facing):
        if sym not in marks:
            sys.exit("hub.txt needs a %r marker" % sym)
        x, y = marks[sym][0]
        node = next(nd for nd in nodes if nd["id"] == rid)
        return {"x": x // CELL - node["x"], "y": y // CELL + 1, "facing": facing}
    room_defs[rid]["spawn"] = {"players": {"1": spawn(">", "right"), "2": spawn("p", "left")}}

    data = {
        "format": "eggnogg-map/v2", "id": "arcade", "name": "Arcade", "author": "bambonks32-cpu",
        "description": "The rooms of the Arcade mod. Start it from the main menu (ARCADE), not from the map list.",
        "sort_order": -1000000,
        "rules": {"mode": "swords", "round_end_rooms": "any", "score_target": None, "armed_respawn_limit": 4},
        "layout": {"kind": "room_graph", "room_format": "variable_cells", "start": start[0], "nodes": nodes, "connections": links},
        "defaults": {"room": {"ambient": "none"}},
        "rooms": room_defs,
    }
    os.makedirs(MAP_OUT, exist_ok=True)
    json.dump(data, open(os.path.join(MAP_OUT, "data.json"), "w"), indent=1)
    open(os.path.join(MAP_OUT, "data.map"), "w").write("\n".join(map_lines))
    with open(LUA_OUT, "w") as f:
        f.write("-- Generated by tools/arcade/build_map.py from tools/arcade/rooms/*.txt. Do not edit.\n")
        f.write("-- Per chamber: the big room it sits in, its place and size in world pixels, a hash of\n")
        f.write("-- everything that decides how it plays (saved runs carry it), and the top-left corner of\n")
        f.write("-- every marker cell. `_map` is the whole map's size, by which the mod recognises it.\nreturn {\n")
        f.write("  _map = { w = %d, h = %d },\n" % (node_x * CELL, max(sizes) * CELL))
        f.write("  _park = %s,   -- per big room: where the unused player stands (feet)\n" % lua_value(parks))
        for cid in sorted(table):
            f.write("  %s = %s,\n" % (cid if cid.isidentifier() else "[%s]" % json.dumps(cid), lua_value(table[cid])))
        f.write("}\n")
    print("rooms: %s | chambers: %d | map %dx%d cells" % (", ".join(nd["id"] for nd in nodes), len(table), node_x, max(sizes)))


if __name__ == "__main__":
    main()
