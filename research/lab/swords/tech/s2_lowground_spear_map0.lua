-- s2 low-ground spear on built-in map 0: the floor steps down one tile (16 px) at x 2740. Attacker p0 at 2720 (upper floor),
-- defender p1 at 2750 (lower floor) holding a high guard. p0's mid stab: the ATTACKER dies (t18); walking in mid also dies (t25).
-- On level ground (x 2800) the same mid stab kills the high guard (t4). Walking in from 2710 into the step: nothing happens.
return { map = 0, run = function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local function duel(xa, ina)
    lab.reset()
    lab.place(0, { x = xa, facing = 1, sword = true }); lab.place(1, { x = xa + 30, facing = -1, sword = true })
    lab.run(20, nil, "up", { log = false })
    return C.trial(160, ina, "up", { tail = 30 })
  end
  local a = duel(2720, C.sched({ { 1, 1, "attack" } }))
  local w = duel(2710, "right")
  local f = duel(2800, C.sched({ { 1, 1, "attack" } }))
  local ok = a.d0 and not a.d1 and f.d1 and not f.d0
  lab.note(("RESULT s2_lowground_spear_map0 %s (step stab %s, step walk-in %s, level stab %s)"):format(ok and "WORKS" or "FAILS", C.oc(a), C.oc(w), C.oc(f)))
end }
