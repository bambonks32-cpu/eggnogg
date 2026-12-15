-- A fresh respawn is immune to a lethal sword for 13 ticks (0x7C 15..2): a sword spawned into it at respawn+2 passes.
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 900, true)
  lab.kill(1)
  local rt
  lab.run(200, nil, nil, { log = false, stop = function(t) if t > 5 and not lab.p(1).dead then rt = t; return true end end })
  lab.run(1, nil, nil, { log = false })
  local p = lab.p(1)
  local ptr = lab.spawn_sword(p.x - 12, p.y - 2, 4, 0, 0); lab.poke(ptr, 0x89, "u8", 0)
  local d1 = K.go(lab, 8)
  return K.report(lab, "respawn_immune", d1 == nil, "respawned t" .. tostring(rt) .. ", died " .. tostring(d1))
end
