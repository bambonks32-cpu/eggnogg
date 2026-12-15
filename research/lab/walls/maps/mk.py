import json, os, sys
def write(name, center, outer, desc, mode="karate", fmt="vanilla_33x12"):
    os.makedirs(name, exist_ok=True)
    def blk(rows): return "\n".join('"%s"' % r for r in rows)
    open(f"{name}/data.map","w").write(f"; eggnogg-map/v1 walls lab {name}\n\n[center]\n{blk(center)}\n\n[outer]\n{blk(outer)}\n")
    j = {"format":"eggnogg-map/v1","id":"wl_"+name,"name":"WL "+name,"author":"lab","description":desc,"sort_order":0,
         "rules":{"mode":mode,"round_end_rooms":"inner_only","score_target":None,"armed_respawn_limit":4},
         "layout":{"kind":"mirrored_source_rooms","room_format":fmt,"order":["center","outer"]},
         "defaults":{"room":{"ambient":"none"}},"rooms":{"center":{},"outer":{}}}
    json.dump(j, open(f"{name}/data.json","w"), indent=1)
def grid(w,h):
    return [[' ']*w for _ in range(h)]
def rows(g): return ["".join(r) for r in g]
def fill(g, c0, c1, r0, r1):
    for r in range(r0, r1+1):
        for c in range(c0, c1+1): g[r][c] = '@'
# tall map
H=20; W=33
g=grid(W,H); fill(g,0,W-1,0,1); fill(g,0,W-1,18,19)
for c0,c1 in [(2,3),(6,6),(8,8),(11,11),(21,21),(25,25),(29,30)]: fill(g,c0,c1,4,17)
o=grid(W,H); fill(o,0,W-1,0,1); fill(o,0,W-1,18,19)
write("tall", rows(g), rows(o), "tall walls 14 high, shafts 1/2/3", fmt="variable_cells")
# blank tall map: 33x24, floor rows 22-23 (floor top y=352), ceiling rows 0-1
H=24
g=grid(W,H); fill(g,0,W-1,0,1); fill(g,0,W-1,22,23)
o=grid(W,H); fill(o,0,W-1,0,1); fill(o,0,W-1,22,23)
write("blank", rows(g), rows(o), "blank 33x24 room for runtime tile drawing", fmt="variable_cells")
write("blankarmed", rows(g), rows(o), "blank 33x24 armed", mode="swords", fmt="variable_cells")
