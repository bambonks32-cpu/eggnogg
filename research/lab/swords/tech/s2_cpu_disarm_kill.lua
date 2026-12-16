-- s2 beating the built-in CPU: the CPU only copies guard height and never attacks, so it blocks every stab, fleche and throw tried.
-- Walk in to gap <= 20, hold up, attack 3 ticks later (press disarm), keep up until the stun is nearly over, switch to low, stab:
-- killed the CPU from all 20 start gaps 30..68.
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local wins, det = 0, {}
  for i = 0, 19 do
    local gap = 30 + 2 * i
    lab.reset(); lab.poke(0x55A184, 0, "u32", 1)
    lab.place(0, { x = 792 - math.floor(gap / 2), facing = 1, sword = true }); lab.place(1, { x = 792 - math.floor(gap / 2) + gap, facing = -1, sword = true }); lab.run(20, nil, nil, { log = false })
    local pt
    local in0 = function(t, l)
      if pt then if t == pt + 3 then return "up+attack" end; if t >= pt + 28 and t <= pt + 32 then return "down" end
        if t == pt + 33 then return "down+attack" end; return (t < pt + 28) and "up" or "down" end
      if l.p(1).x - l.p(0).x <= 20 then pt = t; return "up" end; return "right" end
    local r = C.trial(200, in0, nil)
    if r.d1 and not r.d0 then wins = wins + 1 end
    det[#det + 1] = gap .. ":" .. C.oc(r)
  end
  lab.reset(); lab.poke(0x55A184, 0, "u32", 1)
  lab.place(0, { x = 777, facing = 1, sword = true }); lab.place(1, { x = 807, facing = -1, sword = true }); lab.run(20, nil, nil, { log = false })
  local s = C.trial(100, C.sched({ { 1, 1, "attack" } }), nil)
  lab.note(("RESULT s2_cpu_disarm_kill %s (%d/20 kills; plain stab vs CPU = %s; %s)"):format((wins >= 19 and not s.d1) and "WORKS" or "FAILS", wins, C.oc(s), table.concat(det, " ")))
end
