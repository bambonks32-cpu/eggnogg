import json,os,sys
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
#            0         1         2         3
#            012345678901234567890123456789012
mk("hzA",[  "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "                                 ",
            "                                 ",
            "                                 ",
            "                                 ",
            "  @@m@@                    @     ",
            "                           @     ",
            "                           @     ",
            "@@@@@@@@m@@@@@@@@@@@@@@@@@m@@@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"])
mk("hzB",[  "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "                      ~  C  c    ",
            "                      ~          ",
            "                      ~          ",
            "                      ~          ",
            "                      ~          ",
            "           A          ~          ",
            "                      ~ s  t  T  ",
            "@@WWWWW  @ww@@@@@@@@@@@@@@@@@@@@@",
            "@@WWWWW  @@@@@@@@@@@@@@@@@@@@@@@@",
            "@@WWWWW  @@@@@@@@@@@@@@@@@@@@@@@@"])
mk("hzC",[  "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "                                 ",
            "                                 ",
            "  K      @@@                     ",
            " @@@    vvvvv          @@@@@@    ",
            "         K            @@@@@@@    ",
            "    vvv               vvvvvvv  K ",
            "            m                    ",
            "@@@@XXX@XXX@@@@@@@@@@XXXXXXXX@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
            "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"])
