#!/usr/bin/env python3
"""Generate the trainer_test map package (data.json, data.map, tiles.png, entities.json, map.lua).
Usage: gen_trainer_test.py <out_dir> [variant]"""
import json, os, sys
from PIL import Image, ImageDraw

out = sys.argv[1]
variant = sys.argv[2] if len(sys.argv) > 2 else "main"
os.makedirs(out, exist_ok=True)

# ---------------------------------------------------------------- tiles.png (8 cells of 16x16, 4x2)
img = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
def cell(i):
    return (i % 4) * 16, (i // 4) * 16
# 0 stone block (solid custom)
x, y = cell(0); d.rectangle([x, y, x + 15, y + 15], fill=(120, 90, 200, 255)); d.rectangle([x, y, x + 15, y + 15], outline=(230, 220, 255, 255))
d.line([x + 2, y + 8, x + 13, y + 8], fill=(230, 220, 255, 255))
# 1 target idle (ring)
x, y = cell(1); d.ellipse([x + 2, y + 2, x + 13, y + 13], outline=(255, 60, 60, 255), width=2); d.ellipse([x + 6, y + 6, x + 9, y + 9], fill=(255, 60, 60, 255))
# 2 target hit (filled green)
x, y = cell(2); d.ellipse([x + 1, y + 1, x + 14, y + 14], fill=(60, 255, 90, 255))
# 3 spring idle
x, y = cell(3); d.rectangle([x + 1, y + 10, x + 14, y + 15], fill=(255, 210, 40, 255)); d.line([x + 3, y + 9, x + 12, y + 9], fill=(255, 255, 255, 255))
# 4 spring extended
x, y = cell(4); d.rectangle([x + 1, y + 2, x + 14, y + 6], fill=(255, 210, 40, 255)); d.line([x + 4, y + 7, x + 11, y + 15], fill=(255, 255, 255, 255)); d.line([x + 11, y + 7, x + 4, y + 15], fill=(255, 255, 255, 255))
# 5 door segment
x, y = cell(5); d.rectangle([x + 2, y, x + 13, y + 15], fill=(200, 120, 40, 255)); d.rectangle([x + 2, y, x + 13, y + 15], outline=(90, 40, 10, 255))
# 6 glass (pass-through decor)
x, y = cell(6); d.rectangle([x, y, x + 15, y + 15], fill=(120, 220, 255, 90)); d.line([x + 2, y + 13, x + 13, y + 2], fill=(220, 250, 255, 200))
# 7 marker cross
x, y = cell(7); d.line([x, y, x + 15, y + 15], fill=(255, 255, 255, 255)); d.line([x + 15, y, x, y + 15], fill=(255, 255, 255, 255))
img.save(os.path.join(out, "tiles.png"))

# ---------------------------------------------------------------- rooms
def grid(w, h, ch=" "):
    return [[ch] * w for _ in range(h)]
def fill(g, x0, y0, x1, y1, ch):
    for yy in range(y0, y1 + 1):
        for xx in range(x0, x1 + 1):
            g[yy][xx] = ch
def put(g, x, y, s):
    for i, ch in enumerate(s):
        g[y][x + i] = ch

W, H = 96, 40
big = grid(W, H)
fill(big, 0, 0, W - 1, 1, "@")          # ceiling
fill(big, 0, H - 3, W - 1, H - 1, "@")  # bottom floor (rows 37-39)
fill(big, 0, 0, 1, H - 1, "@")          # left wall
fill(big, W - 2, 0, W - 1, H - 1, "@")  # right wall
fill(big, 0, 17, W - 1, 20, "@")        # middle floor/divider rows 17-20
fill(big, 31, 0, 32, H - 1, "@")        # divider A|B
fill(big, 63, 0, 64, H - 1, "@")        # divider B|C
fill(big, W - 2, 13, W - 1, 16, " ")    # door rows 13-16 on the right edge (to small)
# chamber A (cols 2-30, rows 2-16, floor row 17): P1 start, targets, spring
put(big, 18, 11, "0 0")                 # two targets at (18,11) and (20,11)
big[17][12] = ">"                       # spring in the floor
put(big, 3, 12, "$$$")                  # custom solid ledge
put(big, 3, 9, "%%%")                   # custom pass-through
# chamber B (cols 33-62): P2 start, a target and spring
big[11][50] = "0"
big[17][45] = ">"
# chamber C (cols 65-93): sword pickup, custom solid steps
big[16][70] = "*"
put(big, 80, 14, "$$")
# chamber D (cols 2-30, rows 21-36, floor 37): hazards
put(big, 4, 36, "XXX")                  # ground spikes on floor
big[36][10] = "m"                       # mine on floor
big[30][16] = "K"                       # spike ball
put(big, 20, 37, "wwwww")               # shallow water replacing floor top
put(big, 20, 38, "WWWWW")
put(big, 6, 21, "vvv")                  # hanging spikes under ceiling row 20
# chamber E (cols 33-62): decorations
big[36][36] = "G"
put(big, 40, 36, "iiii")
big[22][50] = "C"
big[36][56] = "Q"
put(big, 44, 36, "+")
# chamber F (cols 65-93): goal tiles
put(big, 80, 36, "^")
put(big, 86, 36, "1")

SW, SH = 20, 10
small = grid(SW, SH)
fill(small, 0, 0, SW - 1, 0, "@")
fill(small, 0, SH - 1, SW - 1, SH - 1, "@")
fill(small, 0, 0, 0, 4, "@")            # left edge closed above the door rows 5-8
fill(small, SW - 1, 0, SW - 1, SH - 1, "@")
fill(small, 8, SH - 1, 10, SH - 1, " ") # hole for vertical connection
small[5][14] = "0"

shaft = grid(SW, SH)
fill(shaft, 0, 0, SW - 1, 0, "@")
fill(shaft, 8, 0, 10, 0, " ")
fill(shaft, 0, SH - 1, SW - 1, SH - 1, "@")
fill(shaft, 0, 0, 0, SH - 1, "@")
fill(shaft, SW - 1, 0, SW - 1, SH - 1, "@")

fill(shaft, SW - 1, 6, SW - 1, 8, " ")  # right-wall opening rows 6-8 (to tiny)
TW, TH = 10, 8
tiny = grid(TW, TH)
fill(tiny, 0, 0, TW - 1, 0, "@")
fill(tiny, 0, 5, TW - 1, TH - 1, "@")
fill(tiny, TW - 1, 0, TW - 1, TH - 1, "@")
fill(tiny, 0, 0, 0, 1, "@")             # left edge open rows 2-4

rooms = {"big": big, "small": small, "shaft": shaft, "tiny": tiny}
lines = ["; eggnogg-map/v2", "; trainer_test: big 96x40 chamber room, small 20x10, shaft 20x10, tiny 10x8", ""]
for name, g in rooms.items():
    lines.append("[%s]" % name)
    for row in g:
        lines.append('"' + "".join(row) + '"')
    lines.append("")
open(os.path.join(out, "data.map"), "w").write("\n".join(lines))

# ---------------------------------------------------------------- data.json
data = {
    "format": "eggnogg-map/v2",
    "id": "trainer_test",
    "name": "Trainer Test",
    "author": "trainer",
    "description": "Map capability test package: room graph, variable cells, custom tiles, map.lua.",
    "sort_order": -100,
    "rules": {"mode": "swords", "round_end_rooms": "any", "score_target": None, "armed_respawn_limit": 4},
    "layout": {
        "kind": "room_graph",
        "room_format": "variable_cells",
        "start": "big",
        "nodes": [
            {"id": "big", "room": "big", "x": 0, "y": 0, "mirror_x": False, "appearance": "primary"},
            {"id": "small", "room": "small", "x": 96, "y": 8, "mirror_x": False, "appearance": "primary",
             "overrides": {"opponent_spawn": "never", "ambient": "bubbles"}},
            {"id": "shaft", "room": "shaft", "x": 96, "y": 18, "mirror_x": False, "appearance": "primary"},
            {"id": "tiny", "room": "tiny", "x": 116, "y": 22, "mirror_x": False, "appearance": "primary"},
        ],
        "connections": [
            {"id": "big_small", "from": "big", "from_side": "right", "from_offset": 13, "to": "small",
             "to_side": "left", "to_offset": 5, "span": 4, "one_way": False, "players": "both", "focus": "crossing"},
            {"id": "small_shaft", "from": "small", "from_side": "bottom", "from_offset": 8, "to": "shaft",
             "to_side": "top", "to_offset": 8, "span": 3, "one_way": False, "players": "both", "focus": "crossing"},
            {"id": "shaft_tiny", "from": "shaft", "from_side": "right", "from_offset": 6, "to": "tiny",
             "to_side": "left", "to_offset": 2, "span": 3, "one_way": False, "players": "both", "focus": "go"},
        ],
    },
    "tileset": {
        "sprite_sheet": "tiles.png", "cell_w": 16, "cell_h": 16, "padding": 0,
        "tiles": [
            {"id": "stone", "symbol": "$", "collision": "solid", "sprite_index": 0},
            {"id": "target", "symbol": "0", "collision": "pass_through", "sprite_index": 1, "layer": 1},
            {"id": "spring", "symbol": ">", "collision": "solid", "native_visual": "underlay", "sprite_index": 3},
            {"id": "glass", "symbol": "%", "collision": "pass_through", "sprite_index": 6},
        ],
    },
    "defaults": {"room": {"ambient": "dust"}},
    "rooms": {
        "big": {
            "ambient": "none",
            "appearance": {"primary": {"fg1": [0.9, 0.85, 0.7], "fg2": [0.6, 0.55, 0.45], "bg1": [0.12, 0.1, 0.16],
                                        "bg2": [0.05, 0.04, 0.08], "water": [0.1, 0.3, 0.8], "water_hi": [0.6, 0.8, 1.0],
                                        "special": [1.0, 0.3, 0.3], "special2": [0.3, 1.0, 0.3]}},
            "spawn": {
                "players": {"1": {"x": 6, "y": 17, "facing": "right"}, "2": {"x": 40, "y": 17, "facing": "left"}},
                "markers": [
                    {"x": 6, "y": 17, "kind": "allow_p1"},
                    {"x": 9, "y": 17, "kind": "allow_p1"},
                    {"x": 40, "y": 17, "kind": "allow_p2"},
                    {"x": 55, "y": 17, "kind": "allow_p2"},
                    {"x": 25, "y": 17, "kind": "deny"},
                ],
            },
        },
    },
}
if variant == "nostart":
    data["rooms"]["big"]["spawn"] = {}
    data["rooms"]["big"].pop("spawn")
if variant == "nomarkers":
    data["rooms"]["big"]["spawn"].pop("markers")
if variant == "denyonly":
    data["rooms"]["big"]["spawn"]["markers"] = [{"x": x, "y": 17, "kind": "deny"} for x in list(range(2, 31)) + list(range(33, 63)) if x not in (12, 50)]
if variant == "colors":
    data["rooms"]["big"]["appearance"]["primary"] = {"fg1": [1, 0, 0], "fg2": [0, 1, 0], "bg1": [0, 0, 1], "bg2": [1, 1, 0],
        "water": [1, 0, 1], "water_hi": [0, 1, 1], "special": [1, 0.5, 0], "special2": [1, 1, 1]}
    data["rules"]["eggnogg_color"] = [0.2, 1.0, 0.2]
    data["tileset"]["tiles"][3].update({"frame_count": 2, "sprite_index": 6, "frame_ticks": 20, "tint": [1, 0.3, 0.3, 1]})
if variant == "nolua":
    os.remove(os.path.join(out, "map.lua")) if os.path.exists(os.path.join(out, "map.lua")) else None
if variant != "main":
    data["id"] = "trainer_test_" + variant
json.dump(data, open(os.path.join(out, "data.json"), "w"), indent=1)

ents = {
    "schema": 2, "capacity": 8,
    "types": [{
        "key": "trainer:door",
        "regions": [{"id": 1, "name": "block", "role": "solid", "layer": 1, "mask": 1, "x": -8, "y": -32, "width": 16, "height": 64}],
        "visual": {"sheet": "tiles.png", "sprite": 5, "scale_y": 4},
    }],
    "placements": [{"name": "door_a", "type": "trainer:door", "room": "big", "instance": "big", "x": 424, "y": 240}],
}
if variant != "noent":
    json.dump(ents, open(os.path.join(out, "entities.json"), "w"), indent=1)

lua = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trainer_map.lua")).read()
if variant != "nolua":
    open(os.path.join(out, "map.lua"), "w").write(lua)
print("wrote", out)
