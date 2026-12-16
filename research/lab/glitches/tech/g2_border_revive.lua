-- G2 (generalised, MAP=rooms 5 flat rooms): the leader P0 running right is stabbed at the room 2/3 border on the tick
-- its body (and dropped sword) are already past the border: P1 becomes leader and P0 is revived 7 ticks later instead of 120.
return function(lab)
  local C = lab.include("common2")
  lab.reset()
  lab.place(0, { x = 1300 }); lab.place(1, { x = 1240 })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  lab.place(0, { x = 1550, y = 143.85, facing = 1, vx = 2.0 })
  lab.place(1, { x = 1530, y = 143.85, facing = 1, vx = 2.0, sword = true })
  local ev = C.watch(lab, 60, "right", function(t) if t == 10 then return "right+attack" end if t < 10 then return "right" end end)
  lab.note(C.evs(ev))
  local d, u
  for _, e in ipairs(ev) do if e.i == 0 and e.dead and not d then d = e end if e.i == 0 and not e.dead and d and not u then u = e end end
  local ok = d and u and (u.t - d.t) <= 20 and lab.leader() == 1
  lab.note(("RESULT %s (p0 death t%s, back t%s, leader %s)"):format(ok and "WORKS" or "FAILS", d and d.t or "-", u and u.t or "-", tostring(lab.leader())))
end
