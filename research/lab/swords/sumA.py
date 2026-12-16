import sys,re
for f in sys.argv[1:]:
  for line in open(f):
    m=re.match(r'# CELL gap=(\d+) def=(\w) best: (.*)',line.strip())
    if not m: continue
    g,d,rest=m.groups()
    items=re.findall(r'(\w+):(\S+?)->K(\d+)\(n(\d+),r(-?\d+)\)\[([^\]]*)\]',rest)
    print(g,d,' | '.join(f'{f} {p} K{k} n{n} r{r} [{s}]' for f,p,k,n,r,s in items[:6]))
