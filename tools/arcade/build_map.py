#!/usr/bin/env python3
"""Build the Arcade's maps and the room table the mod reads.

    tools/arcade/build_map.py     # writes maps/arcade_<wing>/ and mods/arcade/lib/rooms.lua

Every challenge room ("chamber") is a text file in tools/arcade/rooms/: a few
`key: value` lines, a line of dashes, then the room drawn with the game's own map
symbols. Symbols the game does not know are markers for the mod (where the player
starts, where an egg hangs...; the list is in mods/arcade/lib/things.lua and
arcade.lua): they are taken out of the map and listed in rooms.lua with their
positions. A wing may also have tiles of its own, drawn in tools/arcade/build_art.py
(the hall's doors, for one): the game draws those as part of the map.

The chambers are grouped in wings. A wing is one map with a single wide room in
which its chambers lie side by side, each sealed in solid rock. The mod puts the
player into a chamber; for a chamber of another wing it first starts a match on
that wing's map, which the game does within one tick. Several small maps rather
than one huge one, because the game goes through every cell of the map on every
tick (about 20 ns a cell on the test machine: 0.4 ms for 256x64 cells), and
because it computes in 32-bit world coordinates, which are finest near the origin.

Places are for ever. A saved run is the buttons of every tick, and it only is that
run again if the room stands exactly where it stood. So a chamber never moves once
it has a place:
  - a wing's room has a fixed width and only ever grows downwards, so adding a
    chamber moves nothing;
  - tools/arcade/places.json remembers the wings in the order they were made and
    every chamber's place; a new chamber goes into the first free spot of its wing;
  - only a chamber whose size or wing changes gets a new place. The place is part
    of the room's hash, so runs saved for another place no longer count.
Commit places.json together with the room files.

A wing's room is 128 cells wide minus the wing's number, so no two of the maps
have the same size: that is how the mod knows which map the game is on (the game
offers nothing else to ask).

The developer's run of a room is found by search (tools/arcade/solve.py) and kept
in tools/arcade/dev/<room>.txt as "<room hash> <ticks> <tape> <ticks of the fastest
route> <tape of the first route that finishes>". From the first three come the room's
developer time and its developer ghost; the last is what the teacher plays on the
room's card (`teach` in rooms.lua). The search starts from a route: `route:` lines in the room's file (steps separated by commas; the lines of
one route add up; `route2:`, `route3:` ... are other ways to try). A step is
buttons and how long, for example

    route: right until col 6, right jump for 2, right until land
    route: right

See tools/arcade/solve.lua for the words a step may use.

In a chamber `*` is a sword lying on the floor under its cell, and it is the mod's doing too:
the game has only a few places for loose things (13 for the whole map), so a wing with swords
has a small sealed store of them (its "armory", real `*` cells beside the closets) and the mod
moves as many as a chamber wants to the chamber's `*` cells when the player goes in (the rest
are put away). Mines (`m`) are the game's own; the mod is told where they are, because their
blasts pop eggs.

Other lines of a chamber file: `name:` (on the card and in the hall), `tip:` (a few
words shown while the teacher plays; `{jump}`, `{attack}`, `{up}`, `{down}`, `{left}`,
`{right}` become the game's own pictures), `wing:`, `next:` (the
room the result screen leads on to), `sword: no` (the player starts unarmed),
`start: -4` (the player starts so many pixels right of the middle of the start's cell;
where a room is built on what a throw from the start hits, a pixel matters), `pile: -2 6`
(swords lying at the start, so many pixels right of it: nearer to each other than `*`
cells can be), and `dev:`, `platinum:`, `gold:`, `silver:`, `bronze:` to set a medal's
time by hand.
"""
import hashlib, io, json, math, os, re, shutil, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_art

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "tools", "arcade", "rooms")
DEV = os.path.join(ROOT, "tools", "arcade", "dev")
PLACES = os.path.join(ROOT, "tools", "arcade", "places.json")
MAPS_OUT = os.path.join(ROOT, "maps")
LUA_OUT = os.path.join(ROOT, "mods", "arcade", "lib", "rooms.lua")

CELL = 16
MAX_W, MAX_H = 128, 64          # the largest room the game accepts, in cells
MARGIN = 9                      # solid cells left of and above the chambers of a wing (the closets are in there)
EDGE = 5                        # solid cells right of and below them
GAP = 5                         # solid cells between two chambers (a wide window shows more than a small chamber)
CLOSETS = (3, 6)                # columns of the two sealed closets in the top left corner (rows 3 and 4)
ARMORY_ROW, ARMORY_MAX = 7, 7   # a wing's store of swords: cells of this row, from column 1 on; the most it can hold
SORT_ORDER = 1000000            # the maps come last in the game's own map list
DEV_MARGIN = 0.04               # the developer medal: this close to the developer's own run
RULES = 2                       # raise when the mod changes what decides a run (lib/things.lua): runs saved before no longer count
TIP_FITS = 28                   # letters of a room's tip that fit the screen (a picture counts as one)
SCREEN = (15, 10)               # cells of a chamber that one screen shows
# What is written at the top of the screen during a run (lib/hud.lua), in pixels of the
# screen: left, top, right, bottom. An egg is 8 by 10 pixels.
HUD = {"the clock": (80, 0, 160, 34), "the count of eggs": (0, 0, 38, 17), "the best time": (178, 0, 240, 17)}
EGG, EGG_HALF = "o", (4, 5)
NO_FOOTING = set("@wWXm")       # cells nobody stands in: under a row of only these, a row is never stood on
PICTURES = {"up", "down", "left", "right", "jump", "attack"}     # ... and the pictures it may use (lib/hud.lua)

# Lines of a chamber file that do not change how the room plays. Everything else, the
# drawing and the room's place go into its hash: a saved best run counts only for the
# version of the room it was made in.
NOT_PLAY = {"name", "tip", "wing", "next", "dev", "platinum", "gold", "silver", "bronze"}

# Symbols the game itself understands (MAP_FORMAT.md, "Allowed glyphs").
NATIVE = set(" !#()*+-.12:=?@ACEFGHIKLNOPQSTWXYZ^_`cefilmqstuvwx|~")
LAID = "*"                      # ... of which this one, in a chamber, is the mod's: a sword from the wing's armory
TOLD = {"m"}                    # ... and these are listed for the mod as well (lib/things.lua)
ROCK, STAIRS = "@", "U"         # the hall: what its floors end in, and the stairwell that every floor has one of

# The wings and their looks. Colours are the game's palette slots. New wings go at the end.
# `armory`: how many swords the wing keeps for its chambers (the most that lie in any one).
WINGS = {
    "hall": {"title": "Hall", "ambient": "dust", "appearance": {"primary": {
        "fg1": [0.93, 0.86, 0.72], "fg2": [0.55, 0.46, 0.40], "bg1": [0.16, 0.11, 0.16], "bg2": [0.07, 0.05, 0.09],
        "water": [0.15, 0.30, 0.60], "water_hi": [0.60, 0.80, 1.00], "special": [1.00, 0.80, 0.30], "special2": [0.90, 0.40, 0.30]}}},
    "foot": {"title": "Footwork", "ambient": "dust", "appearance": {"primary": {
        "fg1": [0.98, 0.78, 0.45], "fg2": [0.70, 0.38, 0.30], "bg1": [0.22, 0.10, 0.20], "bg2": [0.10, 0.04, 0.12],
        "water": [0.10, 0.35, 0.55], "water_hi": [0.70, 0.95, 1.00], "special": [1.00, 0.85, 0.40], "special2": [0.95, 0.45, 0.30]}}},
    "walls": {"title": "Walls", "ambient": "dust", "appearance": {"primary": {
        "fg1": [0.55, 0.85, 0.75], "fg2": [0.20, 0.45, 0.50], "bg1": [0.08, 0.16, 0.24], "bg2": [0.03, 0.07, 0.13],
        "water": [0.10, 0.30, 0.70], "water_hi": [0.60, 0.85, 1.00], "special": [0.80, 1.00, 0.90], "special2": [0.30, 0.70, 0.80]}}},
    "range": {"title": "The Range", "ambient": "dust", "armory": 6, "appearance": {"primary": {
        "fg1": [0.80, 0.72, 0.96], "fg2": [0.42, 0.34, 0.62], "bg1": [0.14, 0.10, 0.27], "bg2": [0.06, 0.04, 0.14],
        "water": [0.12, 0.26, 0.62], "water_hi": [0.66, 0.86, 1.00], "special": [1.00, 0.86, 0.56], "special2": [0.86, 0.46, 0.66]}}},
    "danger": {"title": "Danger", "ambient": "dust", "armory": 2, "appearance": {"primary": {
        "fg1": [0.96, 0.50, 0.38], "fg2": [0.56, 0.20, 0.22], "bg1": [0.21, 0.07, 0.09], "bg2": [0.09, 0.02, 0.04],
        "water": [0.08, 0.22, 0.46], "water_hi": [0.62, 0.84, 1.00], "special": [1.00, 0.90, 0.62], "special2": [0.98, 0.62, 0.30]}}},
}


def read_chamber(path):
    head, routes, grid, in_grid = {}, {}, [], False
    for line in open(path, encoding="utf-8").read().split("\n"):
        if in_grid:
            grid.append(line)
        elif line.strip().startswith("---"):
            in_grid = True
        elif line.strip() and not line.startswith("#"):
            key, _, value = line.partition(":")
            key, value = key.strip(), value.strip()
            if key.startswith("route"):
                # a way through the room for the solver (solve.py): steps, over as many lines as it takes
                routes.setdefault(key, []).extend(step.strip() for step in value.split(",") if step.strip())
            else:
                head[key] = value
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
    wing = head.get("wing", "hall")
    if wing not in WINGS:
        sys.exit("%s: unknown wing %r" % (name, wing))
    tip = head.get("tip", "")
    for word in re.findall(r"\{(\w*)\}", tip):
        if word not in PICTURES:
            sys.exit("%s: the tip names a picture {%s}; there are %s" % (name, word, ", ".join(sorted(PICTURES))))
    if len(re.sub(r"\{\w*\}", "#", tip)) > TIP_FITS:
        sys.exit("%s: the tip is longer than the %d letters that fit the screen" % (name, TIP_FITS))
    # the hall's sets of doors: "setN: NAME = room room room" and, for a set that is not open
    # from the start, "| medals it takes"
    sets = []
    for key in sorted((k for k in head if k.startswith("set")), key=lambda k: int(k[3:])):
        title, _, rest = head[key].partition("=")
        ids, _, needs = rest.partition("|")
        sets.append({"name": title.strip(), "rooms": ids.split(), "needs": int(needs or 0)})
    # ... and its floors, from the ground up: "floorN: what the stairwell says of it"
    floors = [head[key] for key in sorted((k for k in head if k.startswith("floor")), key=lambda k: int(k[5:]))]
    return {"id": name, "head": head, "grid": grid, "w": width, "h": len(grid), "wing": wing, "sets": sets, "floors": floors,
            "routes": [routes[key] for key in sorted(routes)]}


def still_view(ch):
    """The part of a chamber the view keeps to, [x, y, w, h] in cells, or None for all of it.
    A chamber one cell wider or a cell or two taller than the screen would make the view
    follow the player by just that much, hiding now this end of the room and now that one.
    But its outer ring is only rock: so the view leaves out half a cell of each side wall, or
    the ceiling, and the bottom row as well where nobody can stand on it, and stands still."""
    x, y, w, h = 0, 0, ch["w"], ch["h"]
    if w - SCREEN[0] == 1:
        x, w = 0.5, SCREEN[0]
    floor_shows = any(sym not in NO_FOOTING for sym in ch["grid"][-2])
    if 1 <= h - SCREEN[1] <= (1 if floor_shows else 2):
        y, h = 1, SCREEN[1]
    return [x, y, w, h] if (w, h) != (ch["w"], ch["h"]) else None


def under_writing(ch, view):
    """Says which eggs of a chamber lie under the writing at the top of the screen (HUD):
    in a room whose view stands still they would stay hidden for the whole run."""
    if view[2] > SCREEN[0] or view[3] > SCREEN[1]:
        return
    for r, row in enumerate(ch["grid"]):
        for c, sym in enumerate(row):
            x, y = (c + 0.5 - view[0]) * CELL, (r + 0.5 - view[1]) * CELL
            if sym != EGG or y + EGG_HALF[1] <= 0:
                continue
            for name, (x0, y0, x1, y1) in HUD.items():
                if x + EGG_HALF[0] > x0 and x - EGG_HALF[0] < x1 and y + EGG_HALF[1] > y0 and y - EGG_HALF[1] < y1:
                    print("%s: the egg in column %d, row %d lies under %s" % (ch["id"], c, r, name))


def room_hash(ch, place):
    play = ["%s:%s" % (k, v) for k, v in sorted(ch["head"].items()) if k not in NOT_PLAY and not k.startswith(("set", "floor"))]
    text = "\n".join(play + ["".join(row) for row in ch["grid"]] + ["@%s,%d,%d" % tuple(place[:3])] + ["rules %d" % RULES])
    return hashlib.sha1(text.encode("utf-8")).hexdigest()[:8]


def find_places(chambers):
    """Every chamber's place: [wing, x, y, w, h] in cells. See "Places are for ever"."""
    reg = json.load(open(PLACES)) if os.path.exists(PLACES) else {}
    wings, places = reg.get("wings", []), reg.get("places", {})
    for cid in sorted(set(places) - {c["id"] for c in chambers}):
        print("places: %s is gone, its place is free again" % cid)
        del places[cid]
    used = {c["wing"] for c in chambers}
    wings += [w for w in WINGS if w in used and w not in wings]
    if len(wings) > MAX_W - 64:
        sys.exit("too many wings")

    def first_fit(wing, w, h):
        width = MAX_W - wings.index(wing)
        taken = [p for p in places.values() if p[0] == wing]
        for y in range(MARGIN, MAX_H - EDGE - h + 1):
            for x in range(MARGIN, width - EDGE - w + 1):
                if all(x + w + GAP <= px or px + pw + GAP <= x or y + h + GAP <= py or py + ph + GAP <= y for _, px, py, pw, ph in taken):
                    return x, y
        sys.exit("wing %s is full (no room for %dx%d cells): start a new wing" % (wing, w, h))

    for ch in sorted(chambers, key=lambda c: c["id"]):
        cid, w, h, wing = ch["id"], ch["w"], ch["h"], ch["wing"]
        old = places.get(cid)
        if old and old[0] == wing and old[3:] == [w, h]:
            continue
        places.pop(cid, None)
        x, y = first_fit(wing, w, h)
        print("places: %s %s in %s at %d,%d" % (cid, "moved" if old else "is new", wing, x, y))
        places[cid] = [wing, x, y, w, h]
    rows = ['  %s: %s' % (json.dumps(cid), json.dumps(places[cid])) for cid in sorted(places)]
    text = '{\n "wings": %s,\n "places": {\n%s\n }\n}\n' % (json.dumps(wings), ",\n".join(rows))
    if not os.path.exists(PLACES) or open(PLACES).read() != text:
        open(PLACES, "w").write(text)
    return wings, places


def developer_run(cid, digest):
    """The solved run of a chamber, if it is of this version of the room: (ticks, tape, the
    teacher's tape or None)."""
    path = os.path.join(DEV, cid + ".txt")
    if not os.path.exists(path):
        return None
    fields = open(path).read().split()
    made_for, ticks, tape = fields[:3]
    if made_for != digest:
        print("dev: the run of %s is of another version of the room; solve it again" % cid)
        return None
    teach = fields[4] if len(fields) > 4 and fields[4] != "-" else None
    return int(ticks), tape, teach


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
    if not any(ch["id"] == "hub" for ch in chambers):
        sys.exit("no hub.txt: the Arcade needs a room to start in")
    wings, places = find_places(chambers)
    known = {ch["id"] for ch in chambers}
    for ch in chambers:
        wanted = [cid for st in ch["sets"] for cid in st["rooms"]]
        for cid in wanted:
            if cid not in known:
                sys.exit("%s: a set names the room %s, which does not exist" % (ch["id"], cid))
        doors = sum(row.count("D") for row in ch["grid"])
        if wanted and doors != len(wanted):
            sys.exit("%s: %d doors (D) for %d rooms in its sets" % (ch["id"], doors, len(wanted)))

    table, maps, folders = {}, [], set()
    for n, wing in enumerate(wings):
        width = MAX_W - n
        mine = [ch for ch in chambers if ch["wing"] == wing]
        height = max([places[ch["id"]][2] + ch["h"] for ch in mine] + [MARGIN]) + EDGE
        grid = [["@"] * width for _ in range(height)]
        # tiles of the wing's own (build_art.py): the game draws them, the mod is told where some are
        sheet, tileset, marked = build_art.wing_tiles(wing) or (None, None, set())
        own = {t["symbol"] for t in tileset["tiles"]} if tileset else set()
        for c in CLOSETS:
            grid[3][c] = grid[4][c] = " "
        armory = WINGS[wing].get("armory", 0)
        if armory > ARMORY_MAX:
            sys.exit("wing %s: an armory holds %d swords at most" % (wing, ARMORY_MAX))
        for c in range(1, 1 + armory):
            grid[ARMORY_ROW][c] = LAID
        for ch in mine:
            place = places[ch["id"]]
            ox, oy = place[1], place[2]
            marks = {}
            for r, row in enumerate(ch["grid"]):
                for c, sym in enumerate(row):
                    native = (sym in NATIVE and sym != LAID) or sym in own
                    grid[oy + r][ox + c] = sym if native else " "
                    if sym in marked or sym in TOLD or not native:
                        marks.setdefault(sym, []).append([(ox + c) * CELL, (oy + r) * CELL])
            # "start: 4": the player starts so many pixels right of the middle of the start's cell
            # (left: a negative number); "pile: -2 6": swords lie at the start, so many pixels right of it
            start = (marks.get(">") or marks.get("<") or [None])[0]
            if start:
                start[0] += int(ch["head"].get("start", 0))
                for off in ch["head"].get("pile", "").split():
                    marks.setdefault(LAID, []).append([start[0] + int(off), start[1]])
            if len(marks.get(LAID, [])) > armory:
                sys.exit("%s: %d swords lie in it, the armory of wing %s holds %d" % (ch["id"], len(marks[LAID]), wing, armory))
            entry = {"map": n + 1, "x": ox * CELL, "y": oy * CELL, "w": ch["w"] * CELL, "h": ch["h"] * CELL,
                     "hash": room_hash(ch, place), "marks": marks}
            for key, value in ch["head"].items():
                if key not in ("wing", "start", "pile") and not key.startswith(("set", "floor")):
                    try: entry[key] = float(value) if "." in value else int(value)
                    except ValueError: entry[key] = value
            if ch["sets"]:
                entry["sets"] = ch["sets"]
            if ch["floors"]:
                # a floor: what the stairwell says of it, and how far it goes (to the rock at its
                # ends, one tile of which is part of it)
                wells = sorted(((r, row.index(STAIRS)) for r, row in enumerate(ch["grid"]) if STAIRS in row), reverse=True)
                if len(wells) != len(ch["floors"]) or sum(row.count(STAIRS) for row in ch["grid"]) != len(wells):
                    sys.exit("%s: %d floors are named, each needs one stairwell (%s)" % (ch["id"], len(ch["floors"]), STAIRS))
                entry["floors"] = []
                for title, (r, c) in zip(ch["floors"], wells):
                    row = ch["grid"][r]
                    left = max(i for i in range(c) if row[i] == ROCK)
                    right = min(i for i in range(c, len(row)) if row[i] == ROCK)
                    entry["floors"].append({"name": title, "x": (ox + left) * CELL, "w": (right - left + 1) * CELL})
            view = still_view(ch)
            if view:
                entry["view"] = {"x": int((ox + view[0]) * CELL), "y": (oy + view[1]) * CELL, "w": view[2] * CELL, "h": view[3] * CELL}
            under_writing(ch, view or [0, 0, ch["w"], ch["h"]])
            run = developer_run(ch["id"], entry["hash"])
            if run:
                entry["solved"], entry["tape"] = run[:2]
                if run[2]:
                    entry["teach"] = run[2]
                entry.setdefault("dev", math.ceil(run[0] * (1 + DEV_MARGIN)))
            table[ch["id"]] = entry
        look = {k: v for k, v in WINGS[wing].items() if k not in ("title", "tileset", "armory")}
        # both players start a match in the closets; the mod puts them where a room wants them
        look["spawn"] = {"players": {"1": {"x": CLOSETS[1], "y": 5, "facing": "right"}, "2": {"x": CLOSETS[0], "y": 5, "facing": "right"}}}
        data = {
            "format": "eggnogg-map/v2", "id": "arcade_" + wing, "name": "Arcade: " + WINGS[wing]["title"], "author": "bambonks32-cpu",
            "description": "A wing of the Arcade mod. Start the Arcade from the main menu (ARCADE), not from the map list.",
            "sort_order": SORT_ORDER + n,
            "rules": {"mode": "swords", "round_end_rooms": "any", "score_target": None, "armed_respawn_limit": 4},
            "layout": {"kind": "room_graph", "room_format": "variable_cells", "start": wing, "connections": [],
                       "nodes": [{"id": wing, "room": wing, "x": 0, "y": 0, "mirror_x": False, "appearance": "primary"}]},
            "defaults": {"room": {"ambient": "none"}},
            "rooms": {wing: look},
        }
        if tileset:
            data["tileset"] = tileset
        lines = ["; eggnogg-map/v2", "; A wing of the Arcade: generated by tools/arcade/build_map.py, do not edit", "", "[%s]" % wing]
        lines += ['"%s"' % "".join(row) for row in grid] + [""]
        folder = os.path.join(MAPS_OUT, "arcade_" + wing)
        folders.add(folder)
        os.makedirs(folder, exist_ok=True)
        for name, text in (("data.json", json.dumps(data, indent=1)), ("data.map", "\n".join(lines))):
            path = os.path.join(folder, name)
            if not os.path.exists(path) or open(path).read() != text:
                open(path, "w").write(text)
        png = os.path.join(folder, build_art.SHEET_NAME)
        if sheet:
            data_png = io.BytesIO()
            sheet.save(data_png, "PNG")
            if not os.path.exists(png) or open(png, "rb").read() != data_png.getvalue():
                open(png, "wb").write(data_png.getvalue())
        for name in os.listdir(folder):
            if name.endswith(".png") and not (sheet and name == build_art.SHEET_NAME):
                os.remove(os.path.join(folder, name))
        maps.append({"id": wing, "w": width * CELL, "h": height * CELL, "closets": [[c * CELL + 8, 5 * CELL] for c in CLOSETS]})
        if armory:
            maps[-1]["armory"] = [armory, (ARMORY_ROW + 1) * CELL]
    # maps of wings that no longer exist
    for name in os.listdir(MAPS_OUT):
        folder = os.path.join(MAPS_OUT, name)
        if (name == "arcade" or name.startswith("arcade_")) and folder not in folders and all(f in ("data.json", "data.map") or f.endswith(".png") for f in os.listdir(folder)):
            shutil.rmtree(folder)

    # a room that leads on to one not built yet leads nowhere for now: its result says so
    for cid in sorted(table):
        after = table[cid].get("next")
        if after and after not in table:
            print("%s: its next room, %s, is not built yet (left out)" % (cid, after))
            del table[cid]["next"]

    with open(LUA_OUT, "w") as f:
        f.write("-- Generated by tools/arcade/build_map.py from tools/arcade/rooms/*.txt. Do not edit.\n")
        f.write("-- `_maps`: the wings' maps in order (maps/arcade_<id>): the size in world pixels, by which\n")
        f.write("-- the mod knows a map, and the feet of its two sealed closets ([1] the unused second\n")
        f.write("-- player's; [2] the first player's when a match starts), and with an `armory` how many\n")
        f.write("-- swords lie in its store and the top of the floor they lie on.\n")
        f.write("-- Per chamber: its map, its place and size in world pixels, a hash of everything that\n")
        f.write("-- decides how it plays (saved runs carry it), the top-left corner of every marker cell;\n")
        f.write("-- `view`: the part of it the camera keeps to, where that is not all of it (still_view);\n")
        f.write("-- with a solved developer run, its time (`solved`), its tape and the developer medal's\n")
        f.write("-- time (`dev`).\nreturn {\n")
        f.write("  _maps = {\n")
        for m in maps:
            f.write("    %s,\n" % lua_value(m))
        f.write("  },\n")
        for cid in sorted(table):
            f.write("  %s = %s,\n" % (cid if cid.isidentifier() else "[%s]" % json.dumps(cid), lua_value(table[cid])))
        f.write("}\n")
    print("wings: %s | chambers: %d" % (", ".join("%s %dx%d" % (m["id"], m["w"] // CELL, m["h"] // CELL) for m in maps), len(table)))


if __name__ == "__main__":
    main()
