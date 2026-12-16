return function(lab)
  local C = lab.include("s2_common"); C.setup(lab)
  lab.section("duck hold")
  C.duel2(100)
  local seq = {}
  lab.run(60, nil, C.sched({{1,1,"down+jump"},{1,60,"down"}}), { log=false, each=function(t) seq[#seq+1]=C.sh(1) end })
  lab.note("p1 duck: " .. table.concat(seq))
  lab.section("glide stab")
  C.duel2(240)
  local s2 = {}
  lab.run(50, C.sched({{1,30,"right"},{31,31,"attack"}}), nil, { log=false, each=function(t) if t>=28 then s2[#s2+1]=("%d:%s %.2f"):format(t,C.sh(0),lab.p(0).vx) end end })
  lab.note(table.concat(s2, " "))
  lab.section("speed")
  local c0 = os.clock()
  for i = 1, 200 do C.duel2(100); C.trial(100, "right", nil) end
  lab.note(("200 trials of 120 ticks: %.2f s"):format(os.clock() - c0))
  local c1 = os.clock()
  for i = 1, 200 do C.duel2(100); local b = lab.save(); lab.load(b) end
  lab.note(("200 reset+save/load: %.2f s"):format(os.clock() - c1))
end
