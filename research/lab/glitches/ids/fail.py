#!/usr/bin/env python3
"""Predict respawn failures (find_good_spot finds no tile-2 floor) on the built-in maps from the tile-id dumps."""
import re, sys
OUT = "/home/user/eggnogg/.game/inst/12/out/ids%d.txt"
SOLID = {1, 2, 3, 4, 5, 6}
LIQUID_ABOVE = {14, 15, 30}
DEADLY = {5: "spike", 6: "mine", 14: "Wwater", 15: "water", 30: "pool", 9: "egg9", 10: "egg10"}

def load(m):
    rows = []
    for line in open(OUT % m):
        mm = re.match(r"# ROW (\d+) (.*)", line)
        if mm:
            s = mm.group(2).strip()
            rows.append([int(s[i:i + 2], 16) if s[i:i+2] != "--" else 0 for i in range(0, len(s), 2)])
    return rows

def ok_floor(g, col, row):
    if g[row][col] != 2:
        return False
    if row == 0:
        return True
    return g[row - 1][col] not in LIQUID_ABOVE

def scan(g, room, startx, dirn, lcol):
    nrow = len(g)
    c = int(startx // 16)
    lo, hi = room * 33, room * 33 + 32
    c = max(lo + 1, min(hi - 1, c))  # clamp like find_good_spot (cols 1..31)
    k = 0
    while lo <= c <= hi and k < 33:
        if abs(c - lcol) > 1:
            for row in range(nrow):
                if ok_floor(g, c, row):
                    return (c, row)
        c += dirn
        k += 1
    return None

def respawn(g, room, L, dirn, d, lcol):
    rx0 = room * 528
    f4 = dirn * d
    t = L + f4
    if t <= rx0 + 8 or t >= rx0 + 528 - 8:
        f4 = -0.5 * f4
        t = L + f4
    tries = [t, L + f4 * 0.5, L - f4 * 0.5]
    for i, x in enumerate(tries):
        r = scan(g, room, x, dirn, lcol)
        if r:
            return i, r, None
    x = tries[-1]
    c = int(max(room * 33 + 1, min(room * 33 + 31, x // 16)))
    return 3, None, c

def main():
    for m in range(5):
        g = load(m)
        nrow, ncol = len(g), len(g[0])
        nroom = ncol // 33
        print(f"== map {m}: {nroom} rooms")
        for room in range(nroom):
            for dirn in (1, -1):
                fails = []
                for lc in range(room * 33, room * 33 + 33):
                    # standable rows: empty tile with solid below
                    stand = [r for r in range(1, nrow) if g[r][lc] in SOLID and g[r - 1][lc] not in SOLID]
                    L = lc * 16 + 8
                    res = [respawn(g, room, L, dirn, d, lc) for d in (64, 72, 80, 88, 96)]
                    if any(r[0] == 3 for r in res):
                        fc = [r[2] for r in res if r[0] == 3]
                        c = fc[0]
                        col = [g[r][c] for r in range(nrow)]
                        what = "pit" if not any(v in SOLID for v in col) else ("SOLID@row5" if g[5][c] in SOLID else "air->floor")
                        below = [DEADLY.get(v, "") for v in col if v in DEADLY]
                        fails.append(f"lc{lc - room*33}{'s' if stand else 'a'}->c{c - room*33}:{what}{('/' + ','.join(set(below))) if below else ''}")
                if fails:
                    print(f"  room {room} dir {dirn:+d}: " + " ".join(fails))

main()

def scan2(g, room, startx, dirn, lcol, top):
    nrow = len(g)
    c = int(startx // 16)
    lo, hi = room * 33, room * 33 + 32
    c = max(lo + 1, min(hi - 1, c))
    while lo <= c <= hi:
        if abs(c - lcol) > 1:
            rows = range(nrow) if top else range(nrow - 1, -1, -1)
            for row in rows:
                if ok_floor(g, c, row):
                    return (c, row)
        c += dirn
    return None

def spawn(g, room, L, dirn, d, lcol, top):
    rx0 = room * 528
    f4 = dirn * d
    t = L + f4
    behind = False
    if t <= rx0 + 8 or t >= rx0 + 528 - 8:
        f4 = -0.5 * f4; t = L + f4; behind = True
    for x in (t, L + f4 * 0.5, L - f4 * 0.5):
        r = scan2(g, room, x, dirn, lcol, top)
        if r:
            return r, behind
    return None, behind

def beside(g, c, row, side):
    """what lies next to spawn floor (c,row) on side: pit/water/spikes/mine/None"""
    nrow = len(g)
    cc = c + side
    if cc < 0 or cc >= len(g[0]):
        return None
    # tile at standing level (row-1) in neighbour column
    if g[row - 1][cc] in SOLID:
        return None  # wall
    for r in range(row, nrow):
        v = g[r][cc]
        if v in (14, 15, 30):
            return "water" if r == row else f"water-{r-row}"
        if v == 5:
            return "spikes" if r == row else f"spikes-drop{r-row}"
        if v == 6:
            return "mine" if r == row else None
        if v in SOLID:
            return None if r == row else (f"drop{r-row}" if r - row >= 2 else None)
    return "PIT"

def main2():
    print("\n#### spawns next to a hazard on the far side from the leader")
    for m in range(4):
        g = load(m)
        nrow, ncol = len(g), len(g[0])
        nroom = ncol // 33
        cen = nroom // 2
        for room in range(1, nroom - 1):
            dirs = [1, -1] if room == cen else ([1] if room > cen else [-1])
            for dirn in dirs:
                hits = {}
                for lc in range(room * 33 + 1, room * 33 + 32):
                    stand = [r for r in range(1, nrow) if g[r][lc] in SOLID and g[r - 1][lc] not in SOLID]
                    if not stand:
                        continue
                    for L in (lc * 16, lc * 16 + 8):
                        for d in (64, 72, 80, 88, 96):
                            for top in (True, False):
                                r, behind = spawn(g, room, L, dirn, d, lc, top)
                                if not r:
                                    continue
                                c, row = r
                                away = 1 if c * 16 + 8 > L else -1
                                b = beside(g, c, row, away)
                                if b and not b.startswith("drop"):
                                    key = (c - room * 33, row, b, "behind" if behind else "ahead")
                                    hits.setdefault(key, set()).add(L - room * 528)
                for key, Ls in sorted(hits.items()):
                    print(f"  map{m} room{room} dir{dirn:+d}: spawn col {key[0]} row {key[1]} ({key[3]}), far side: {key[2]}; leader x(room-rel) {min(Ls)}..{max(Ls)}")

main2()
