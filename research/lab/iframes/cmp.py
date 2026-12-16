# compare e02 rows: python3 cmp.py file1[:cfg:role] file2[:cfg:role]  -> rows whose char strings differ
import sys, re
def load(spec):
    parts = spec.split(':'); f = parts[0]; cfg = parts[1] if len(parts) > 1 else None; role = parts[2] if len(parts) > 2 else None
    rows = {}
    for line in open(f):
        if not line.startswith('# G '): continue
        p = [x.strip() for x in line[4:].split('|')]
        geo, c, r, vic, att, par, chars = p[:7]
        if cfg and c != cfg: continue
        if role and r != role: continue
        rows[(vic, att)] = (chars, p[7] if len(p) > 7 else '', par)
    return rows
a, b = load(sys.argv[1]), load(sys.argv[2])
n = 0
for k in a:
    if k in b and a[k][0] != b[k][0]:
        n += 1
        print('%-8s %-11s %-6s A %s | %s' % (k[0], k[1], a[k][2], a[k][0], a[k][1]))
        print('%-8s %-11s %-6s B %s | %s' % ('', '', '', b[k][0], b[k][1]))
print('differing rows:', n, 'of', len(a))
