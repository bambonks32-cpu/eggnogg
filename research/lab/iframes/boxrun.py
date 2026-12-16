import re, sys
f=sys.argv[1]; skip=int(sys.argv[2]) if len(sys.argv)>2 else 0
cur=None; runs=[]; out=[]
def flush():
    if cur: out.append('== '+cur); out.extend('  k%s-%s %s %s'%(a,b,r[0],r[1]) for a,b,r in runs)
for line in open(f):
    if not line.startswith('# B '): continue
    m=re.match(r'# B (.*?)\s+k(\d+)\s+(\S+) \| (.*)$',line.strip())
    name,k,row,info=m.groups()
    info=re.sub(r' y[\d.]+ x[\d.]+','',info); info=' '.join(info.split())
    key=(row,info)
    if name!=cur: flush(); cur=name; runs=[]
    if runs and runs[-1][2]==key: runs[-1][1]=k
    else: runs.append([k,k,key])
flush()
print('\n'.join(out[skip:]))
