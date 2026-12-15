import json,os,sys,copy
def room(feat):
    g=[[' ']*33 for _ in range(12)]
    for r in (0,1,9,10,11):
        for c in range(33): g[r][c]='@'
    for (r,c,ch) in feat: g[r][c]=ch
    return ['"'+''.join(row)+'"' for row in g]
outer=open('/home/user/eggnogg/tools/lab/arena/data.map').read().split('[outer]')[1].strip().splitlines()
def write(name, rooms, order, rules=None):
    os.makedirs(name,exist_ok=True)
    s='; eggnogg-map/v1 '+name+'\n'
    for rid,rows in rooms.items():
        s+='\n['+rid+']\n'+'\n'.join(rows)+'\n'
    open(name+'/data.map','w').write(s)
    j=json.load(open('/home/user/eggnogg/tools/lab/arena/data.json'))
    j['id']='lab_'+name; j['name']='Lab '+name
    j['layout']['order']=order
    j['rooms']={k:{"ambient":"dust"} for k in order}
    if rules: j['rules'].update(rules)
    json.dump(j,open(name+'/data.json','w'),indent=2)
    for k in os.listdir('/home/user/eggnogg/tools/lab/arena'):
        if k not in ('data.map','data.json'):
            os.system(f'cp -r /home/user/eggnogg/tools/lab/arena/{k} {name}/')
pit=lambda c:[(9,c,' '),(10,c,' '),(11,c,' ')]
hz=[]
hz+=pit(22)
hz+=[(9,24,'X')]
hz+=[(8,26,'X')]
hz+=[(9,28,'m')]
hz+=[(9,30,'w')]
hz+=[(9,31,'W')]
hz+=pit(3)+[(6,3,'!')]
hz+=pit(5)+[(6,5,'@')]
hz+=[(7,7,'@')]
hz+=[(9,9,'X')]
hz+=[(7,11,'v')]
write('hz',{'center':room(hz),'outer':outer},['center','outer'])
# flat 3-roomdef map for room entry: center, mid (flat), outer
write('rooms',{'center':room([]),'mid':room([]),'outer':outer},['center','mid','outer'])
