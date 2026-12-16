import sys,re,collections
fn=sys.argv[1]; ca,cb=sys.argv[2],sys.argv[3]
tabs=collections.OrderedDict()
for ln in open(fn,errors='replace'):
    if not ln.startswith('# T '): continue
    p=ln.split(); name=p[2]; rest=p[3:]
    if rest[0]=='tk': tabs[name]={'h':rest[1:],'r':{}}; continue
    if name in tabs: tabs[name]['r'][int(rest[0])]=rest[1:]
for n,t in tabs.items():
    h=t['h']
    if ca not in h or cb not in h: continue
    ia,ib=h.index(ca),h.index(cb); d=[]
    for k,r in sorted(t['r'].items()):
        if r[ia]!=r[ib]: d.append(f"{k}:{r[ia]}/{r[ib]}")
    if d: print(n, ' '.join(d[:12]), '...' if len(d)>12 else '')
