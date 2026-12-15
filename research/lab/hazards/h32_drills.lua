-- MAP=maps/hzD. R9 mine chase: p0 runs over the mine (856) from 700, p1 follows G px behind. R11: blast pushes a dummy into water.
return function(lab)
  local C = lab.include("common")
  lab.section("R9 chase")
  for _, armed in ipairs({ false, true }) do
    local s = {}
    for G = 20, 220, 10 do
      lab.reset() C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
      lab.place(0, { x = 700, facing = 1, sword = false })
      lab.place(1, { x = 700 - G, facing = 1, sword = armed })
      lab.run(1, nil, nil, { log = false })
      local d0, d1, lit, fin
      lab.run(200, "right", "right", { log = false, each = function(t)
        if not lit and C.thing(lab, 4) then lit = t end
        if not d0 and lab.p(0).dead then d0 = t end
        if not d1 and lab.p(1).dead then d1 = t end
        if not fin and lab.p(0).x >= 1000 then fin = t end
      end, stop = function(t) return lit and t > lit + 50 and fin end })
      s[#s + 1] = ("G%d:%s%s"):format(G, d1 and ("K" .. d1) or ".", d0 and "(p0dead)" or "")
    end
    lab.note(("chaser %s (p0 lights at its arrival, p0 reaches x1000 alive): %s"):format(armed and "armed" or "unarmed", table.concat(s, " ")))
  end
  lab.section("R11 push into water / pit")
  for _, kind in ipairs({ "water", "pit" }) do
    for _, c in ipairs({ 22, 23, 24 }) do
      local s = {}
      for dx = 23, 31 do
        lab.reset() C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
        if kind == "water" then C.box(c, 9, c + 3, 9, C.WATER) else C.box(c, 9, c + 3, 11, C.EMPTY) end
        lab.place(0, { x = 600, facing = 1, sword = false })
        lab.place(1, { x = 856 + dx, facing = -1, sword = false })
        lab.run(10, nil, nil, { log = false })
        C.trigger(856, 150)
        local d
        lab.run(120, nil, nil, { log = false, each = function(t) if not d and lab.p(1).dead then d = t end end })
        s[#s + 1] = ("dx%d:%s"):format(dx, d and ((d <= 46) and "BLAST" or ("in@" .. d)) or ".")
      end
      lab.note(("%s from x %d (%d px past the centre): %s"):format(kind, C.tx(c), C.tx(c) - 856, table.concat(s, " ")))
    end
  end
end
