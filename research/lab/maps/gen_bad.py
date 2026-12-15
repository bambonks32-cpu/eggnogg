#!/usr/bin/env python3
"""Build a multi-package folder: a dummy top data.json (no data.map, so discovery descends),
the good trainer_test, and many deliberately broken copies, one error each.
Usage: gen_bad.py <good_pkg_dir> <out_dir>"""
import json, os, shutil, sys

good, out = sys.argv[1], sys.argv[2]
shutil.rmtree(out, ignore_errors=True)
os.makedirs(out)
json.dump({"note": "container only"}, open(os.path.join(out, "data.json"), "w"))
shutil.copytree(good, os.path.join(out, "trainer_test"))

base_json = json.load(open(os.path.join(good, "data.json")))
base_map = open(os.path.join(good, "data.map")).read()
base_lua = open(os.path.join(good, "map.lua")).read()


def rooms_of(text):
    rooms, cur = {}, None
    for line in text.splitlines():
        if line.startswith("["):
            cur = line[1:-1]
            rooms[cur] = []
        elif line.startswith('"') and cur:
            rooms[cur].append(list(line[1:-1]))
    return rooms


def map_text(rooms):
    lines = ["; eggnogg-map/v2"]
    for k, g in rooms.items():
        lines.append("[%s]" % k)
        lines += ['"' + "".join(r) + '"' for r in g]
        lines.append("")
    return "\n".join(lines)


def make(name, jmod=None, mmod=None, lua=None, extra=None, drop=None):
    d = os.path.join(out, name)
    shutil.copytree(good, d)
    j = json.loads(json.dumps(base_json))
    j["id"] = name
    j["name"] = name
    j["sort_order"] = 500
    if jmod:
        jmod(j)
    json.dump(j, open(os.path.join(d, "data.json"), "w"), indent=1)
    if mmod:
        r = rooms_of(base_map)
        mmod(r)
        open(os.path.join(d, "data.map"), "w").write(map_text(r))
    if lua is not None:
        open(os.path.join(d, "map.lua"), "w").write(lua)
    if extra:
        for fn, content in extra.items():
            open(os.path.join(d, fn), "w").write(content)
    for fn in drop or []:
        os.remove(os.path.join(d, fn))


def spawn(j):
    return j["rooms"]["big"]["spawn"]

make("bad_marker_air", lambda j: spawn(j)["markers"].append({"x": 6, "y": 16, "kind": "allow"}))
make("bad_marker_wall", lambda j: spawn(j)["markers"].append({"x": 0, "y": 10, "kind": "deny"}))
make("bad_marker_kind", lambda j: spawn(j)["markers"].append({"x": 7, "y": 17, "kind": "allow_p3"}))
make("bad_start_air", lambda j: spawn(j)["players"].update({"1": {"x": 6, "y": 10, "facing": "right"}}))
make("bad_tile_unknown_key", lambda j: j["tileset"]["tiles"][0].update({"colour": [1, 0, 0]}))
make("bad_tile_symbol_dup", lambda j: j["tileset"]["tiles"].append({"id": "stone2", "symbol": "$", "collision": "solid"}))
make("bad_tile_collision", lambda j: j["tileset"]["tiles"][0].update({"collision": "water"}))
make("bad_native_glyph_G", lambda j: j["tileset"]["tiles"].append({"id": "g", "symbol": "&", "native_glyph": "G"}))
make("bad_native_glyph_K", lambda j: j["tileset"]["tiles"].append({"id": "k", "symbol": "&", "native_glyph": "K"}))
make("bad_sprite_range", lambda j: j["tileset"]["tiles"][0].update({"sprite_index": 8}))
make("bad_png_missing", lambda j: j["tileset"].update({"sprite_sheet": "nothere.png"}))
make("bad_layer2", lambda j: j["tileset"]["tiles"][0].update({"layer": 2}))
def too_many_tiles(j):
    for i in range(61):
        j["tileset"]["tiles"].append({"id": "t%d" % i, "symbol": chr(0x41 + i) if i < 0 else "", "collision": "solid"})
def tiles65(j):
    syms = [chr(c) for c in range(0x21, 0x7f) if chr(c) not in '"$0>%@ ']
    for i in range(61):
        j["tileset"]["tiles"].append({"id": "t%d" % i, "symbol": syms[i], "collision": "solid"})
make("bad_tiles_65", tiles65)
make("bad_id_long", lambda j: j.update({"id": "x" * 44}))
make("bad_room_width7", mmod=lambda r: r.update({"small": [row[:7] for row in r["small"]]}))
make("bad_room_width129", mmod=lambda r: r.update({"big": [row + [" "] * 33 for row in r["big"]]}))
make("bad_room_height65", mmod=lambda r: r.update({"big": r["big"] + [list("@" * 96)] * 25}))
make("bad_row_ragged", mmod=lambda r: r["small"][3].append(" "))
make("bad_glyph", mmod=lambda r: r["small"][3].__setitem__(5, "é") if False else r["small"][3].__setitem__(5, "\\"))
make("bad_overlap", lambda j: j["layout"]["nodes"][1].update({"x": 95}))
make("bad_conn_offset", lambda j: j["layout"]["connections"][0].update({"to_offset": 6}))
make("bad_conn_span", lambda j: j["layout"]["connections"][0].update({"span": 9}))
make("bad_conn_players", lambda j: j["layout"]["connections"][0].update({"players": "nobody"}))
make("bad_unreachable", lambda j: j["layout"].update({"connections": j["layout"]["connections"][1:]}))
make("bad_start_node", lambda j: j["layout"].update({"start": "nowhere"}))
def nodes18(j):
    for i in range(14):
        j["layout"]["nodes"].append({"id": "extra%d" % i, "room": "tiny", "x": 200 + 12 * i, "y": 200, "mirror_x": False, "appearance": "primary"})
make("bad_nodes_18", nodes18)
make("bad_opp_spawn", lambda j: j["layout"]["nodes"][1]["overrides"].update({"opponent_spawn": "sometimes"}))
make("bad_ambient", lambda j: j["rooms"]["big"].update({"ambient": "rain"}))
make("bad_colour", lambda j: j["rooms"]["big"]["appearance"]["primary"].update({"fg1": [1.5, 0, 0]}))
make("bad_eggnogg_color", lambda j: j["rules"].update({"eggnogg_color": [1, 1]}))
make("bad_rules_mode", lambda j: j["rules"].update({"mode": "guns"}))
make("bad_score_target", lambda j: j["rules"].update({"score_target": 0}))
make("warn_unknown_top", lambda j: j.update({"flavour": "vanilla"}))
make("warn_unknown_rule", lambda j: j["rules"].update({"timer": 30}))
def k14(r):
    for i in range(14):
        r["big"][30][3 + i] = "K"
make("bad_k_budget", mmod=k14)
make("bad_lua_syntax", lua=base_lua + "\nfunction (\n")
make("bad_lua_pow", lua=base_lua + "\nmap.state.p = 2 ^ 3\n")
make("bad_lua_upvalue", lua="local n = 1\nmap.on_tick(function() map.state.n = n end)\n")
make("bad_lua_unknown_tile", lua="map.on_enter(\"Q\", function(o, t) end)\n")
make("bad_lua_dup_register", lua="map.on_enter(\"0\", function(o, t) end)\nmap.on_enter(\"0\", function(o, t) end)\n")
make("bad_lua_runtime_load", lua="map.state.t = {}\n")
make("bad_lua_pairs", lua="for k in pairs(map) do end\n")
make("bad_lua_global_write", lua="counter = 0\nmap.on_tick(function() counter = counter + 1 end)\n")
make("bad_lua_big", lua="-- " + "x" * (256 * 1024) + "\n")
make("bad_entity_field", extra={"entities.json": json.dumps({"schema": 2, "capacity": 8, "types": [{"key": "trainer:door", "regions": [{"id": 1, "role": "solid", "layer": 1, "mask": 1, "x": -8, "y": -32, "width": 16, "height": 64, "bouncy": True}]}], "placements": []})})
make("bad_entity_instance", extra={"entities.json": json.dumps({"schema": 2, "capacity": 8, "types": [{"key": "trainer:door", "regions": [{"id": 1, "role": "solid", "layer": 1, "mask": 1, "x": -8, "y": -32, "width": 16, "height": 64}]}], "placements": [{"name": "door_a", "type": "trainer:door", "room": "big", "x": 424, "y": 240}]})})
make("bad_no_map", drop=["data.map"])
make("bad_v1_tileset", lambda j: j.update({"format": "eggnogg-map/v1"}))
print("wrote", out, len(os.listdir(out)) - 1, "packages")
