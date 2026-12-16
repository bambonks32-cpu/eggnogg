# summarize e02 output: python3 summ.py file [cfg] [role]  -> per config/role a table attack x victim
# cell = kill params range (K) or other outcome letters present; '-' none valid
import sys, collections
f = sys.argv[1]; want_cfg = sys.argv[2] if len(sys.argv) > 2 else None; want_role = sys.argv[3] if len(sys.argv) > 3 else None
T = collections.OrderedDict()
for line in open(f):
    if not line.startswith('# G '): continue
    p = [x.strip() for x in line[4:].split('|')]
    geo, c, r, vic, att, par, chars = p[:7]
    if want_cfg and c != want_cfg: continue
    if want_role and r != want_role: continue
    p0, st = map(int, par.split(':'))
    raw = line[4:].split('|')[6]
    chars = raw[1:-1] if raw.startswith(' ') else raw
    ks = [p0 + i * st for i, ch in enumerate(chars) if ch in 'K']
    xs = [p0 + i * st for i, ch in enumerate(chars) if ch == 'X']
    rs = [p0 + i * st for i, ch in enumerate(chars) if ch == 'R']
    other = ''.join(sorted(set(ch for ch in chars if ch not in 'KXR. ')))
    def rg(l): return '' if not l else (str(l[0]) if len(l) == 1 else '%d-%d' % (l[0], l[-1]))
    cell = ''
    if ks: cell += 'K' + rg(ks)
    if xs: cell += ' X' + rg(xs)
    if rs: cell += ' R' + rg(rs)
    if other: cell += ' ' + other
    if not cell.strip(): cell = '.' if chars.strip() else '-'
    T.setdefault((c, r), collections.OrderedDict()).setdefault(att, collections.OrderedDict())[vic] = cell.strip()
for (c, r), rows in T.items():
    vics = list(next(iter(rows.values())).keys())
    print('== %s | %s' % (c, r))
    print('| attack | ' + ' | '.join(vics) + ' |')
    for att, cells in rows.items():
        print('| %s | ' % att + ' | '.join(cells.get(v, '') for v in vics) + ' |')
