import json,os
OUTER=["@"*33]*2+[" "*33]*7+["@"*33]*3
def mk(name, center, outer=OUTER, mode="swords"):
    assert len(center)==12, name
    for r in center: assert len(r)==33, (name, r, len(r))
    os.makedirs(name, exist_ok=True)
    with open(f"{name}/data.map","w") as f:
        f.write("; eggnogg-map/v1 hazard lab\n\n[center]\n")
        for r in center: f.write(f'"{r}"\n')
        f.write("\n[outer]\n")
        for r in outer: f.write(f'"{r}"\n')
    j=json.load(open("/home/user/eggnogg/tools/lab/envs/hazards/data.json"))
    j["id"]=name; j["name"]=name; j["description"]="hazard lab"; j["rules"]["mode"]=mode
    json.dump(j,open(f"{name}/data.json","w"),indent=1)
S="@"*33; E=" "*33
#             0         1         2         3
#             012345678901234567890123456789012
mk("hzD",[S,S,E,E,E,E,E,E,E,
             "@@@@@@@@@@@@@@@@@@@@m@m@m@@@@@@@@",S,S])
mk("hzE",[S,S,E,E,
             "                           vvvvv ",
             "                     vvvvv       ",
             "       vvvvv                     ",
             " vvvvv                           ",
             E,
             "@@@m@@@@@m@@@@@@@@@@@@@m@@@@@m@@@",S,S])
mk("hzG",[S,S,E,E,E,E,E,E,E,
             "@@@@@@@XXXXXX@@@@@@@@XXXXXXm@@@@@",S,S])
# copy of built-in map selector 2, room 2 (spawners at row4 col21 and row6 col10 are spike balls K)
mk("hzF",[S,S,
             "_________@@@________@@@__________",
             "         ___        ___          ",
             "                     K           ",
             "                                 ",
             "@@@@@@@@@@K@@@@@@@@@@ @@@@@@@@@@@",
             "@@@@@@@@@@ @@@@@@@@@@ @@@@@@@@@@@",
             "@@@@@@@@@@m@@@@@@@@@@m@@@@@@@@@@@",
             "_________________________________",
             "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww",
             "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww"])
