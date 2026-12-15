-- map haz: wall A (3 tiles + spike row = 4 tiles, left face 624) climbed with the 4-tile method; D run-in.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function go(x, inp, n, armed)
    lab.reset(); lab.place(0, { x = x, facing = 1, sword = armed, from_y = 345 })
    lab.place(1, { x = 1040, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250)
    lab.run(6, nil, nil, { log = false })
    return C.trace(lab, n, inp)
  end
  for _, armed in ipairs({ false, true }) do
    for _, th1 in ipairs({ -1.5, -1.3, -1.0 }) do
      local rec = go(622, function(t, lab)
        local p = C.S(lab, 0); local b = { "right" }
        if t == 1 then b[2] = "jump" end
        local th = ({ th1, -0.5, -0.1 })[p.wj + 1]
        if t > 6 and th and p.vy >= th and t % 2 == 0 and p.st == "jump" then b[2] = "jump" end
        return table.concat(b, "+") end, 150, armed)
      local dead = C.first(rec, function(r) return r.st == "dead" end)
      local top = C.first(rec, function(x) return x.grounded and x.y < 300 end)
      local m = C.apex(rec)
      lab.note(("A armed=%s th1=%.1f: apex %.1f, on top t%s at y %.1f, dead t%s"):format(tostring(armed), th1, FL - m, tostring(top), top and FL - rec[top].y or 0, tostring(dead)))
    end
    local rec = go(926, function(t, lab) local p = lab.p(0); if p.x >= 940 and p.grounded then return "right+jump" end; return "right" end, 120, armed)
    local dead = C.first(rec, function(r) return r.st == "dead" end)
    lab.note(("D armed=%s run 926 jump at 940 over the floor spikes to the wall: end %s dead t%s"):format(tostring(armed), C.fmt(rec[120]), tostring(dead)))
  end
end
