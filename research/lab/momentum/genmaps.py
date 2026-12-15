import os, shutil, json
base='map_ledge'
def make(name, edits):
    d='m_'+name
    if os.path.exists(d): shutil.rmtree(d)
    shutil.copytree('/home/user/eggnogg/tools/lab/envs/flat', d)
    if os.path.exists(d+'/spots.lua'): os.remove(d+'/spots.lua')
    s=open(d+'/data.map').read(); lines=s.split('\n'); i=lines.index('[center]')
    rows=[list(lines[i+1+r].strip('"')) for r in range(12)]
    for (r0,r1,c0,c1,ch) in edits:
        for r in range(r0,r1+1):
            for c in range(c0,c1+1): rows[r][c]=ch
    for r in range(12): lines[i+1+r]='"'+''.join(rows[r])+'"'
    open(d+'/data.map','w').write('\n'.join(lines))
    j=json.load(open(d+'/data.json')); j['id']='mom_'+name; j['name']='Mom '+name
    json.dump(j,open(d+'/data.json','w'),indent=1)
make('wall4',[(5,8,22,23,'@')])
make('wall2',[(7,8,22,23,'@')])
make('step1',[(8,8,22,32,'@')])
make('pit3',[(9,11,22,24,' ')])
make('tun1',[(7,7,22,27,'@')])
make('tun2',[(6,6,22,27,'@')])
make('tun3',[(5,5,22,27,'@')])
make('ledge2',[(7,8,0,21,'@')])
