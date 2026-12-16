import re
D='/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/'
s1=open(D+'lab/aerial/report_s1_original.md').read().splitlines()
rows=open(D+'lab/aerial/s2_rows.md').read().rstrip('\n').splitlines()
body=open(D+'lab/aerial/s2_body.md').read()
tail=open(D+'lab/aerial/s2_tail.md').read()
status=open(D+'lab/aerial/s2_status.txt').read().strip()
out=[]
for i,L in enumerate(s1):
    if i==0: out.append('# Verified aerial combat (EGGNOGG+): '+status); continue
    out.append(L)
    if L.startswith('| Air vs air'):
        out.extend(rows)
txt='\n'.join(out)
txt=txt.replace('## 6. Coverage and open (NOT TESTED YET)','## 6. Session 1 coverage (see section 13 for what session 2 added)')
txt=txt+'\n'+body+'\n'+tail
open(D+'research/verified_aerial.md','w').write(txt)
print(len(txt.splitlines()),'lines')
