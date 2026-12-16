import sys,re,collections
# summarize lab.table blocks: per table counts and compact grid (one char per cell)
f=sys.argv[1]; pat=sys.argv[2] if len(sys.argv)>2 else ''; grid='-g' in sys.argv
lines=open(f,errors='replace').read().splitlines()
i=0
while i<len(lines):
    L=lines[i]
    if L.startswith('T == ') and pat in L:
        title=L[5:]; hdr=[c.strip() for c in lines[i+1][2:].split('|')]
        rows=[]; j=i+2
        while j<len(lines) and lines[j].startswith('T ') and not lines[j].startswith('T =='):
            cells=[c.strip() for c in lines[j][2:].split('|')]; rows.append(cells); j+=1
        cnt=collections.Counter()
        for r in rows:
            for c in r[1:]: cnt[c[:1] if c else '?']+=1
        print('##',title,'|',' '.join(f'{k}{v}' for k,v in sorted(cnt.items())))
        if grid:
            print('   cols',' '.join(hdr[1:]))
            for r in rows: print('   %4s'%r[0], ' '.join('%-2s'%c for c in r[1:]))
        i=j
    else: i+=1
