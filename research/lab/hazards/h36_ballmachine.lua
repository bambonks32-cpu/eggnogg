-- MAP=maps/hzF (built-in map 2 room 2 copy). Track spike balls and mine fuses for 1500 ticks; then a player standing near the holes.
return function(lab)
  local C = lab.include("common")
  lab.section("machine")
  lab.reset()
  lab.place(0, { x = 760, facing = 1 }) lab.place(1, { x = 824, facing = -1 })
  local p0x, p0y = lab.p(0).x, lab.p(0).y
  lab.note(("players at %.1f,%.1f  %.1f,%.1f"):format(p0x, p0y, lab.p(1).x, lab.p(1).y))
  local balls = C.things(lab, 3)
  for _, b in ipairs(balls) do lab.note(("ball at start %.1f,%.1f"):format(b.x, b.y)) end
  local fuses, prevn, ev = {}, 0, {}
  local track = {}
  lab.run(1500, nil, nil, { log = false, each = function(t)
    local fs = C.things(lab, 4)
    if #fs > prevn then for _, f in ipairs(fs) do ev[#ev + 1] = ("t%d lit %.0f"):format(t, f.x) end end
    if #fs < prevn then ev[#ev + 1] = ("t%d blast"):format(t) end
    prevn = #fs
    for i, b in ipairs(C.things(lab, 3)) do
      local k = math.floor(b.x / 100)
      track[i] = track[i] or { miny = 999, minx = 9999, maxx = 0 }
      local tr = track[i]
      if b.y < tr.miny then tr.miny, tr.mt = b.y, t end
      tr.minx = math.min(tr.minx, b.x) tr.maxx = math.max(tr.maxx, b.x)
      if t % 50 == 0 then tr.s = (tr.s or "") .. ("%d:%.0f,%.0f "):format(t, b.x, b.y) end
    end
  end })
  lab.note("fuse events: " .. table.concat(ev, " "))
  for i, tr in ipairs(track) do lab.note(("ball %d: x %.0f..%.0f, highest y %.0f at t%d; every 50: %s"):format(i, tr.minx, tr.maxx, tr.miny, tr.mt or -1, tr.s or "")) end
  lab.section("standing near the hole")
  for _, hx in ipairs({ 696, 872 }) do
    local s = {}
    for _, dx in ipairs({ -24, -16, -12, -10, -8, 8, 10, 12, 16, 24 }) do
      lab.reset()
      lab.place(1, { x = hx > 800 and 600 or 1000, facing = 1 })
      lab.place(0, { x = hx + dx, facing = 1, sword = false, from_y = 60 })
      local d
      lab.run(900, nil, nil, { log = false, each = function(t) if not d and lab.p(0).dead then d = t end end, stop = function() return d ~= nil end })
      s[#s + 1] = ("dx%d:%s"):format(dx, d and ("K" .. d) or "alive")
    end
    lab.note(("standing beside the hole at x %d (900 ticks): %s"):format(hx, table.concat(s, " ")))
  end
end
