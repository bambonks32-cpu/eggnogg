# usage: tdiff.py fileA nameA fileB nameB [shift]
# compares T tables cell by cell; shift = tick offset added to A's ticks (row and code) to align
import sys, re
def load(fn, name):
    hdr=None; rows={}
    for ln in open(fn, errors='replace'):
        if not ln.startswith('# T '+name+' '): continue
        parts=ln.split()[3:]
        if parts[0]=='tk': hdr=parts[1:]; continue
        rows[int(parts[0])]=parts[1:]
    return hdr, rows
fa,na,fb,nb=sys.argv[1:5]; sh=int(sys.argv[5]) if len(sys.argv)>5 else 0
ha,ra=load(fa,na); hb,rb=load(fb,nb)
if not ha or not hb: print('missing', na if not ha else '', nb if not hb else ''); sys.exit()
def norm(c, s):
    m=re.match(r'^([A-Za-z])(\d+)$', c)
    if m and s: return m.group(1)+str(int(m.group(2))+s)
    return c
out={}
for k in sorted(rb):
    ka=k-sh
    if ka not in ra: continue
    for i,col in enumerate(hb):
        if col not in ha: continue
        a=norm(ra[ka][ha.index(col)], sh); b=rb[k][i]
        if a!=b: out.setdefault(col,[]).append((k,a,b))
for col in hb:
    if col not in out: continue
    segs=[]; 
    for k,a,b in out[col]:
        if segs and segs[-1][1]==k-1 and segs[-1][2]==(a,b): segs[-1][1]=k
        else: segs.append([k,k,(a,b)])
    print(f"  {col}: "+"  ".join(f"{s}-{e}:{ab[0]}->{ab[1]}" for s,e,ab in segs))
