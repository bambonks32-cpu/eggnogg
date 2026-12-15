import re,sys
M=0xFFFFFFFF
def mrand(s):
    u=(s*0x41C64E6D+0x3039)&M
    s=((u>>1)^u^((-(u&1))&0xD0000001))&M
    return s, s>>16
rows=[]
for l in open(sys.argv[1]):
    m=re.search(r'sb=(\d+) x=([\d.]+)',l)
    if m: rows.append((int(m.group(1)),float(m.group(2))))
def ok(x,d):
    c=int((760+d)//16)*16+8
    return c==x
for div in (65535.0,65536.0,32767.0,32768.0):
  for shift in (16,):
    good=[]
    for k in range(0,40):
        n=0
        for sb,x in rows:
            s=sb
            for i in range(k+1):
                s,r=mrand(s)
            d=16*(4+2*r/div)
            if ok(x,d): n+=1
        good.append((n,k))
    good.sort(reverse=True)
    print(div,good[:4],len(rows))
