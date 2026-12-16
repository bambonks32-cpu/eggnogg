-- G7 demo (arena): leader on a 3-tile island, pits to both room ends -> respawn search fails,
-- victim appears in mid-air at y=80, falls into the pit, leader keeps the GO. Repeats every 120 ticks.
return function(lab)
  local C = lab.include("common2")
  lab.reset()
  C.rbox(1, 0, 32, 2, 8, 20)
  for c = 0, 32 do if c >= 14 and c <= 16 then C.rt(1, c, 9, 2) else C.rbox(1, c, c, 9, 11, 20) end end
  lab.place(0, { x = C.cx(1, 15), y = 143.85, facing = 1 })
  lab.place(1, { x = C.cx(1, 15) + 40, y = 143.85, facing = -1 })
  lab.run(3, nil, nil, { log = false })
  lab.kill(1)
  local ev = C.watch(lab, 600, nil, nil)
  local deaths, ups80 = 0, 0
  for _, e in ipairs(ev) do
    if e.i == 1 and e.dead then deaths = deaths + 1 end
    if e.i == 1 and not e.dead and math.abs(e.y - 80) < 1 then ups80 = ups80 + 1 end
  end
  lab.note(C.evs(ev))
  local ok = deaths >= 3 and ups80 >= 3 and lab.leader() == 0 and not lab.p(0).dead
  lab.note(("RESULT %s (p1 deaths %d, appearances at y=80: %d, leader %s)"):format(ok and "WORKS" or "FAILS", deaths, ups80, tostring(lab.leader())))
end
