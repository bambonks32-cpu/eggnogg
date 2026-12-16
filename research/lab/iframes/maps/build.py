# builds 5-room geometry maps for the iframes session 2 (centre room = x 1056..1584, col c -> x 1056+16c)
import json, os, sys
D = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(D, '..', 'map_ifr')
W, H = 33, 12
def blank():
    g = [[' '] * W for _ in range(H)]
    for r in (0, 1, 9, 10, 11):
        g[r] = ['@'] * W
    return g
def fill(g, r0, r1, c0, c1):
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            g[r][c] = '@'
maps = {}
g = blank(); maps['flat'] = g
g = blank(); fill(g, 8, 8, 21, 32); maps['up1'] = g          # floor raised 1 tile from x 1392
g = blank(); fill(g, 7, 8, 21, 32); maps['up2'] = g          # raised 2 tiles from x 1392
g = blank(); fill(g, 8, 8, 21, 26); fill(g, 7, 8, 27, 32); maps['stairs'] = g  # 1 tile at 1392, 2 tiles at 1488
g = blank(); fill(g, 2, 8, 26, 32); maps['wall'] = g         # wall face at x 1472 (full height)
g = blank(); fill(g, 2, 6, 20, 32); maps['t2'] = g           # tunnel 2 tiles high (ceiling underside y 112) from x 1376 to the room end
g = blank(); fill(g, 2, 7, 20, 32); maps['t1'] = g           # tunnel 1 tile high (underside y 128) from x 1376
g = blank(); fill(g, 2, 5, 20, 32); maps['t3'] = g           # tunnel 3 tiles high (underside y 96)
src = open(os.path.join(SRC, 'data.map')).read()
tail = src[src.index('[mid]'):]
meta = json.load(open(os.path.join(SRC, 'data.json')))
for name, g in maps.items():
    out = os.path.join(D, 'geo_' + name)
    os.makedirs(out, exist_ok=True)
    rows = '\n'.join('"' + ''.join(r) + '"' for r in g)
    open(os.path.join(out, 'data.map'), 'w').write('; eggnogg-map/v1 iframes geo ' + name + '\n\n[center]\n' + rows + '\n\n' + tail)
    m = dict(meta); m['id'] = 'ifr_geo_' + name; m['name'] = 'Ifr geo ' + name
    json.dump(m, open(os.path.join(out, 'data.json'), 'w'), indent=2)
    print(name); print(rows)
