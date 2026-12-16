-- Screenshot of map 2 at the start and after 60 ticks of running right (player 1 idle), plus positions.
return { map = 2, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  C.start(lab, {})
  lab.show(2, "", nil, { log = false })
  lab.shot("map2_start")
  local p, q = lab.p(0), lab.p(1)
  lab.note(("START p0 %.1f,%.1f st %d sw %s | p1 %.1f,%.1f st %d sw %s"):format(p.x, p.y, p.state, tostring(p.sword), q.x, q.y, q.state, tostring(q.sword)))
  lab.show(60, "right", nil, { log = false })
  lab.shot("map2_t60")
  p, q = lab.p(0), lab.p(1)
  lab.note(("T60 p0 %.1f,%.1f st %d | p1 %.1f,%.1f st %d"):format(p.x, p.y, p.state, q.x, q.y, q.state))
end }
