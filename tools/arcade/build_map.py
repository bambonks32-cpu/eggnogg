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
big room is joined to a neighbour by a doorway that leads nowhere: two open cells
on each side of the border, buried in the rock where no player and no camera gets.

Places are for ever. A saved run is the buttons of every tick, and it only is that
run again if the room stands exactly where it stood (the game computes in 32-bit
world coordinates). So a chamber never moves once it has a place:
  - every big room is as large as the game allows and they are laid out on a fixed
    grid, so no big room ever grows or pushes another one along;
  - tools/arcade/places.json remembers the big rooms in the order they were made
    and each chamber's place; a new chamber goes into the first free spot of a big
    room of its theme, or into a new big room at the end of the list;
  - only a chamber whose size or theme changes gets a new place (its drawing
    changed, so its runs are void anyway).
Commit places.json together with the room files.

The developer's run of a room is found by search (tools/arcade/solve.py) and kept
in tools/arcade/dev/<room>.txt as "<room hash> <ticks> <tape>". From it come the
room's developer time and the tape of its demonstration.
"""
import hashlib, json, math, os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "tools", "arcade", "rooms")
DEV = os.path.join(ROOT, "tools", "arcade", "dev")
PLACES = os.path.join(ROOT, "tools", "arcade", "places.json")
MAP_OUT = os.path.join(ROOT, "maps", "arcade")
LUA_OUT = os.path.join(ROOT, "mods", "arcade", "lib", "rooms.lua")

CELL = 16
ROOM_W, ROOM_H = 128, 64        # every big room: the largest the game accepts, in cells
COLUMNS = 4                     # big rooms per row of the grid (keeps world coordinates small: 32-bit floats)
MAX_ROOMS = 17                  # the game's limit
MARGIN = 9                      # solid cells around the chambers of a room: no camera ever sees past the rock
GAP = 6                         # solid cells between two chambers (a wide window shows more than the chamber)
LINK_ROW, LINK_COL, LINK_SPAN = 3, 12, 2    # the buried doorways: to the room on the left, to the room above
CLOSETS = (3, 6)                # columns of the two sealed closets in the top left corner (rows 3 and 4)
DEV_MARGIN = 0.04               # the developer medal: this close to the developer's own run

# Lines of a chamber file that do not change how the room plays. Everything else, and the
# drawing itself, goes into the room's hash: a saved best run counts only for the version
# of the room it was made in.
NOT_PLAY = {"name", "theme", "next", "dev", "platinum", "gold", "silver", "bronze", "route"}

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


def find_places(chambers):
    """Every chamber's place: (big room index, x, y) in cells. See "Places are for ever"."""
    reg = json.load(open(PLACES)) if os.path.exists(PLACES) else {"rooms": [], "places": {}}
    rooms, places = reg["rooms"], reg["places"]
    theme_of = {rid: theme for rid, theme in rooms}
    for cid in sorted(set(places) - {c["id"] for c in chambers}):
        print("places: %s is gone, its place is free again" % cid)
        del places[cid]

    def free(rid, x, y, w, h):
        return all(x + w + GAP <= px or px + pw + GAP <= x or y + h + GAP <= py or py + ph + GAP <= y
                   for prid, px, py, pw, ph in places.values() if prid == rid)

    def first_fit(rid, w, h):
        for y in range(MARGIN, ROOM_H - MARGIN - h + 1):
            for x in range(MARGIN, ROOM_W - MARGIN - w + 1):
                if free(rid, x, y, w, h):
                    return x, y
        return None

    for ch in sorted(chambers, key=lambda c: c["id"]):
        cid, w, h, theme = ch["id"], ch["w"], ch["h"], ch["theme"]
        old = places.get(cid)
        if old and old[3:] == [w, h] and theme_of[old[0]] == theme:
            continue
        if w + 2 * MARGIN > ROOM_W or h + 2 * MARGIN > ROOM_H:
            sys.exit("%s: %dx%d is too large for one room (at most %dx%d)" % (cid, w, h, ROOM_W - 2 * MARGIN, ROOM_H - 2 * MARGIN))
        places.pop(cid, None)
        spot = None
        for rid, rtheme in rooms:
            spot = rtheme == theme and first_fit(rid, w, h)
            if spot:
                break
        if not spot:
            if len(rooms) == MAX_ROOMS:
                sys.exit("%s: all %d big rooms are full" % (cid, MAX_ROOMS))
            rid = "%s%d" % (theme, 1 + sum(1 for _, t in rooms if t == theme))
            rooms.append([rid, theme])
            theme_of[rid] = theme
            spot = (MARGIN, MARGIN)
        print("places: %s %s in %s at %d,%d" % (cid, "moved" if old else "is new", rid, spot[0], spot[1]))
        places[cid] = [rid, spot[0], spot[1], w, h]
    rows = ['  %s: %s' % (json.dumps(cid), json.dumps(places[cid])) for cid in sorted(places)]
    text = '{\n "rooms": %s,\n "places": {\n%s\n }\n}\n' % (json.dumps(rooms), ",\n".join(rows))
    if not os.path.exists(PLACES) or open(PLACES).read() != text:
        open(PLACES, "w").write(text)
    return rooms, places


def developer_run(ch):
    """The solved run of a chamber, if it is of this version of the room: (ticks, tape)."""
    path = os.path.join(DEV, ch["id"] + ".txt")
    if not os.path.exists(path):
        return None
    digest, ticks, tape = open(path).read().split()[:3]
    if digest != ch["hash"]:
        print("dev: the run of %s is of another version of the room; solve it again" % ch["id"])
        return None
    return int(ticks), tape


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
    for ch in chambers:
        ch["theme"] = ch["head"].get("theme", "hall")
        if ch["theme"] not in THEMES:
            sys.exit("%s: unknown theme %r" % (ch["id"], ch["theme"]))
    rooms, places = find_places(chambers)

    nodes, room_defs, links, grids, closets, table, start = [], {}, [], [], [], {}, None
    for n, (rid, theme) in enumerate(rooms):
        col, row = n % COLUMNS, n // COLUMNS
        node_x, node_y = col * ROOM_W, row * ROOM_H
        grid = [["@"] * ROOM_W for _ in range(ROOM_H)]
        for c in CLOSETS:
            grid[3][c] = grid[4][c] = " "
        closets.append([[(node_x + c) * CELL + 8, (node_y + 5) * CELL] for c in CLOSETS])
        grids.append(grid)
        room_defs[rid] = dict(THEMES[theme])
        nodes.append({"id": rid, "room": rid, "x": node_x, "y": node_y, "mirror_x": False, "appearance": "primary"})
        # the doorway to nowhere: to the room on the left, or (first of a row) to the room above
        if col > 0:
            other, sides, offset = n - 1, ("right", "left"), LINK_ROW
            for r in range(LINK_ROW, LINK_ROW + LINK_SPAN):
                grids[other][r][-1] = grid[r][0] = " "
        elif row > 0:
            other, sides, offset = n - COLUMNS, ("bottom", "top"), LINK_COL
            for c in range(LINK_COL, LINK_COL + LINK_SPAN):
                grids[other][-1][c] = grid[0][c] = " "
        if n > 0:
            links.append({"id": "%s_%s" % (rooms[other][0], rid), "from": rooms[other][0], "from_side": sides[0], "from_offset": offset,
                          "to": rid, "to_side": sides[1], "to_offset": offset, "span": LINK_SPAN,
                          "one_way": False, "players": "both", "focus": "go"})
    index = {rid: n for n, (rid, _) in enumerate(rooms)}
    for ch in chambers:
        rid, ox, oy = places[ch["id"]][:3]
        node, grid, marks = nodes[index[rid]], grids[index[rid]], {}
        for r, row in enumerate(ch["grid"]):
            for c, sym in enumerate(row):
                if sym in NATIVE:
                    grid[oy + r][ox + c] = sym
                else:
                    grid[oy + r][ox + c] = " "
                    marks.setdefault(sym, []).append([(node["x"] + ox + c) * CELL, (node["y"] + oy + r) * CELL])
        entry = {"room": index[rid], "x": (node["x"] + ox) * CELL, "y": (node["y"] + oy) * CELL, "w": ch["w"] * CELL, "h": ch["h"] * CELL,
                 "hash": ch["hash"], "marks": marks}
        for key, value in ch["head"].items():
            if key != "theme":
                try: entry[key] = float(value) if "." in value else int(value)
                except ValueError: entry[key] = value
        run = developer_run(ch)
        if run:
            entry["solved"], entry["tape"] = run
            entry.setdefault("dev", math.ceil(run[0] * (1 + DEV_MARGIN)))
        table[ch["id"]] = entry
        if ch["id"] == "hub":
            start = (rid, marks)
    if start is None:
        sys.exit("no hub.txt: the match needs a room to start in")
    rid, marks = start
    def spawn(sym, facing):
        if sym not in marks:
            sys.exit("hub.txt needs a %r marker" % sym)
        x, y = marks[sym][0]
        node = nodes[index[rid]]
        return {"x": x // CELL - node["x"], "y": y // CELL - node["y"] + 1, "facing": facing}
    room_defs[rid]["spawn"] = {"players": {"1": spawn(">", "right"), "2": spawn("p", "left")}}
    map_lines = ["; eggnogg-map/v2", "; The Arcade: generated by tools/arcade/build_map.py, do not edit", ""]
    for node, grid in zip(nodes, grids):
        map_lines.append("[%s]" % node["id"])
        map_lines += ['"%s"' % "".join(row) for row in grid]
        map_lines.append("")
    map_w = min(len(rooms), COLUMNS) * ROOM_W * CELL
    map_h = (1 + (len(rooms) - 1) // COLUMNS) * ROOM_H * CELL

    data = {
        "format": "eggnogg-map/v2", "id": "arcade", "name": "Arcade", "author": "bambonks32-cpu",
        "description": "The rooms of the Arcade mod. Start it from the main menu (ARCADE), not from the map list.",
        "sort_order": -1000000,
        "rules": {"mode": "swords", "round_end_rooms": "any", "score_target": None, "armed_respawn_limit": 4},
        "layout": {"kind": "room_graph", "room_format": "variable_cells", "start": rid, "nodes": nodes, "connections": links},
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
        f.write("-- every marker cell; with a solved developer run, its time (`solved`) and tape, and the\n")
        f.write("-- developer medal's time (`dev`). `_map` is the whole map's size, by which the mod recognises it.\nreturn {\n")
        f.write("  _map = { w = %d, h = %d },\n" % (map_w, map_h))
        f.write("  -- per big room, the feet of its two sealed closets: [1] where the unused player stands,\n")
        f.write("  -- [2] where the player waits while the big room is made ready\n")
        f.write("  _closets = %s,\n" % lua_value(closets))
        for cid in sorted(table):
            f.write("  %s = %s,\n" % (cid if cid.isidentifier() else "[%s]" % json.dumps(cid), lua_value(table[cid])))
        f.write("}\n")
    print("rooms: %s | chambers: %d | map %dx%d cells" % (", ".join(rid for rid, _ in rooms), len(table), map_w // CELL, map_h // CELL))


if __name__ == "__main__":
    main()
