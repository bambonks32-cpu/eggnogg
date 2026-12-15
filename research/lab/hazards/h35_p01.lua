-- MAP=maps/hzG. Blast push on the spike field: victim p0 or p1, other player parked / standing far / near.
return function(lab)
  local C = lab.include("common")
  for _, v in ipairs({ { 0, "park" }, { 0, "far" }, { 1, "far" }, { 1, "park" } }) do
    local s = {}
    for _, dx in ipairs({ 24, 26, 28, 30 }) do
      lab.reset()
      local o = 1 - v[1]
      if v[2] == "park" then C.park(lab, o) else lab.place(o, { x = 1040, facing = -1 }) end
      lab.place(v[1], { x = 968 - dx, facing = 1, sword = false })
      lab.run(10, nil, nil, { log = false, each = function() if v[2] == "park" then lab.poke(o, 0x0D, "i8", 120) end end })
      C.trigger(968, 150)
      local d, maxy, vys = nil, 999, {}
      lab.run(80, nil, nil, { log = false, each = function(t)
        if v[2] == "park" then lab.poke(o, 0x0D, "i8", 120) end
        local p = lab.p(v[1])
        if t >= 44 and t <= 54 then vys[#vys + 1] = ("%.2f/%.1f"):format(p.vy, 143.85 - p.y) end
        if not d and p.dead then d = t end end })
      s[#s + 1] = ("dx%d:%s [%s]"):format(dx, d and ("K" .. d) or "alive", table.concat(vys, " "))
    end
    lab.note(("victim p%d, other %s: %s"):format(v[1], v[2], table.concat(s, " ; ")))
  end
end
