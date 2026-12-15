#!/usr/bin/env python3
"""Query a lab output file (tools/lab/run.sh).

  labq.py out.txt --list                         section names and row counts
  labq.py out.txt -s jump -c t,x0,y0,vy0,st0     chosen columns of sections whose name contains "jump"
  labq.py out.txt -s thrust --changes st0,sp0    only rows where one of these columns changed
  labq.py out.txt -s run -r 80:120 -e 5          ticks 80..120, every 5th row
  labq.py out.txt -s run --stats vx0,x0          min / max / first / last of columns

Rows are "R <cols>" lines; notes ("# ..."), byte diffs ("D ...") and things ("H ...") print as they are
unless --quiet. Columns: see the "#cols" line (t in0 cm0 x0 y0 vx0 vy0 st0 tm0 an0 sp0 f0 sw0 jb0 ab0 co0 rm0, same with 1).
"""
import argparse, sys

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("-s", "--section", default=None, help="substring of the section name")
    ap.add_argument("-c", "--cols", default=None, help="comma-separated columns")
    ap.add_argument("--changes", default=None, help="only rows where these columns changed")
    ap.add_argument("-r", "--range", default=None, help="tick range a:b")
    ap.add_argument("-e", "--every", type=int, default=1)
    ap.add_argument("--stats", default=None, help="min/max/first/last of these columns")
    ap.add_argument("-q", "--quiet", action="store_true", help="hide notes, diffs and thing rows")
    a = ap.parse_args()

    lo, hi = (None, None)
    if a.range:
        x, y = a.range.split(":")
        lo, hi = (int(x) if x else None, int(y) if y else None)
    want = a.cols.split(",") if a.cols else None
    watch = a.changes.split(",") if a.changes else None
    stat_cols = a.stats.split(",") if a.stats else None

    name, cols, counts, order = "(start)", [], {}, []
    active, last, stats = a.section is None, None, {}

    def flush_stats():
        if stat_cols and stats:
            for c in stat_cols:
                if c in stats:
                    v = stats[c]
                    print(f"  {c}: min {min(v):g} max {max(v):g} first {v[0]:g} last {v[-1]:g} n {len(v)}")
        stats.clear()

    for line in open(a.file, errors="replace"):
        line = line.rstrip("\r\n")
        if line.startswith("## "):
            if active and not a.list: flush_stats()
            name = line[3:]
            order.append(name); counts[name] = 0
            active = a.section is None or a.section in name
            last = None
            if active and not a.list: print(line)
            continue
        if line.startswith("#cols "):
            cols = line[6:].split()
            if active and not a.list and not stat_cols:
                print("  " + " ".join(want or cols))
            continue
        if line.startswith("R "):
            counts[name] = counts.get(name, 0) + 1
            if a.list or not active: continue
            cells = line[2:].split()
            row = dict(zip(cols, cells))
            t = int(row.get("t", 0))
            if (lo is not None and t < lo) or (hi is not None and t > hi): continue
            if stat_cols:
                for c in stat_cols:
                    try: stats.setdefault(c, []).append(float(row[c]))
                    except (KeyError, ValueError): pass
                continue
            if watch:
                key = tuple(row.get(c) for c in watch)
                if key == last: continue
                last = key
            elif a.every > 1 and t % a.every: continue
            print("  " + " ".join(row.get(c, "?") for c in (want or cols)))
            continue
        if active and not a.list and not a.quiet and line:
            print(line)
    if active and not a.list: flush_stats()
    if a.list:
        for n in order: print(f"{counts[n]:6d}  {n}")

if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:
        sys.exit(0)
