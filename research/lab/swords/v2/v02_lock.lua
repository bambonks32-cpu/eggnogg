local C
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("press at 1 and 20, then presses at 41,61,81,101: trace")
  C.duel(200)
  lab.run(110, { {1,1,"attack"}, {20,20,"attack"}, {41,41,"attack"}, {61,61,"attack"}, {81,81,"attack"}, {101,101,"attack"} }, nil,
    { log=false, each=function(t) lab.note(("t%d %s tm=%d c89=%d ab=%d cmd=%x fl=%x d=%d 0d=%d"):format(t, C.st(0), C.timer(0), C.cnt(0), C.b(0,0xa1), C.b(0,0x9f), C.flags(0), C.b(0,0x0d), C.b(0,0x0e))) end })
  lab.section("raw: press at 1 and 20")
  C.duel(200)
  lab.run(60, { {1,1,"attack"}, {20,20,"attack"}, {41,41,"attack"} }, nil, { raw=true })
end
