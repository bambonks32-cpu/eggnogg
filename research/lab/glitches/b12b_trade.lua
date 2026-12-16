-- b12b (ENV=flat): same-tick double kill (mid vs high stab, gap 30, offset 0) with a leader set. Who gets the GO, who comes back when.
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  for _, Lp in ipairs({ -1, 0, 1 }) do
    lab.reset()
    if Lp >= 0 then
      lab.kill(1 - Lp); lab.run(130, nil, nil, { log = false })
    end
    n(("before: leader %s aroom %d"):format(tostring(lab.leader()), lab.active_room()))
    local cx = 900
    lab.place(0, { x = cx - 15, y = 143.85, facing = 1, sword = true }); lab.place(1, { x = cx + 15, y = 143.85, facing = -1, sword = true })
    lab.run(2, nil, nil, { log = false })
    local ev = C.watch(lab, 300, function(t) if t == 10 then return "attack" end end, function(t) if t == 10 then return "up+attack" end return "up" end)
    n(("leader set %d: %s | end leader %s aroom %d"):format(Lp, C.evs(ev), tostring(lab.leader()), lab.active_room()))
  end
end
