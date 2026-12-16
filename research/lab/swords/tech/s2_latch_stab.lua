-- s2 latch stab: hold up (or down) for ONE tick, press attack on the next tick -> the stab is already full height
-- (angle -19 at the press, -40 three ticks later) and kills a mid guard at gap 40. Releasing the direction after the press changes nothing.
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local ok = true; local det = {}
  for _, dir in ipairs({ "up", "down" }) do
    for _, after in ipairs({ "keep", "release" }) do
      C.duel2(40)
      local l = { { 1, 1, dir }, { 2, 2, dir .. "+attack" } }
      if after == "keep" then l[#l + 1] = { 3, 99, dir } end
      local r = C.trial(60, C.sched(l), nil)
      det[#det + 1] = dir .. "/" .. after .. "=" .. C.oc(r)
      if not (r.d1 and not r.d0) then ok = false end
    end
  end
  C.duel2(40); local r = C.trial(60, C.sched({ { 2, 2, "attack" } }), nil)   -- control: no direction -> blocked
  det[#det + 1] = "control=" .. C.oc(r); if r.d1 then ok = false end
  lab.note(("RESULT s2_latch_stab %s (%s)"):format(ok and "WORKS" or "FAILS", table.concat(det, " ")))
end
