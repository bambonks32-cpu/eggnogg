return function(L) lab = L
  N("flag 0x55a2fc=%d  0x55a310=%d", lab.peek(0x55a2fc,0,"i32"), lab.peek(0x55a310,0,"i32"))
  -- HP regen: kick from behind (-50), wait 1200 ticks
  lab.reset(); put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  lab.run(30, {{1,1,"attack"}}, nil, {log=false})
  local h1 = HP(1); lab.run(1200, nil, nil, {log=false})
  N("REGEN hp after hit %d, after 1200 idle ticks %d", h1, HP(1))
  -- respawn: damage P0 then kill P1 by kicks; check HP of killed P1 after respawn and P0 HP; then P0 walks to next room
  lab.reset(); put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  lab.run(30, {{1,1,"attack"}}, nil, {log=false})            -- P1 -50
  put(0, 760, -1); put(1, 788, -1); lab.run(12, nil, nil, {log=false})
  lab.run(30, nil, {{1,1,"attack"}}, {log=false})            -- P1 kicks P0 from behind? (P1 faces -1, P0 faces -1 -> P1 behind P0)
  N("before kill: P0 hp %d P1 hp %d leader %s", HP(0), HP(1), tostring(lab.leader()))
  put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  local dt
  lab.run(60, {{1,1,"attack"}}, nil, {log=false, stop=function(t) if lab.p(1).dead then dt = t; return true end end})
  N("P1 dead at %s, P0 hp %d, leader %s, goal dir P0 %d", tostring(dt), HP(0), tostring(lab.leader()), F(0,0x9c,"i8"))
  local lastr, s = nil, ""
  local dir = F(0,0x9c,"i8") > 0 and "right" or "left"
  lab.run(600, dir, nil, {log=false, each=function(t)
    local p0, p1 = lab.p(0), lab.p(1)
    local k = fmt("rm%d/%d d1=%d hp0=%d hp1=%d inv1=%d", p0.room, lab.active_room(), p1.respawn, HP(0), HP(1), F(1,0x7c,"i32"))
    if k ~= lastr then s = s .. fmt(" | t%d x0=%.0f %s %s", t, p0.x, k, S(1)); lastr = k end end})
  N("ROOMRUN%s", s)
end
