-- b8: above the top row of a room (out of bounds over the roof)
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function pi(i) local p = lab.p(i) return ("p%d %.1f,%.1f %s rm%d col%02x dead=%s"):format(i, p.x, p.y, C.st(lab, i), p.room, p.col, tostring(p.dead)) end
  local function park() lab.place(1, { x = 560, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  local function keep() lab.poke(1, 0x0D, "u8", 250) end
  lab.section("A place above solid roof")
  for _, y in ipairs({ -5, -30, -100, -400 }) do
    lab.reset(); park()
    lab.place(0, { x = 700, y = y, facing = 1, sword = true })
    local tr = C.trace(lab, 120, nil, nil, 0, { each = keep })
    local s = tr[#tr]
    n(("y0=%d: after 120 ticks %s (min y %.1f) solid=%s"):format(y, pi(0), (function() local m = 1e9 for _, r in ipairs(tr) do m = math.min(m, r.y) end return m end)(), tostring(s.solid)))
  end
  lab.section("A2 walk on the roof (non-leader, then leader)")
  lab.reset(); park()
  lab.place(0, { x = 700, y = -5, facing = 1, sword = true })
  lab.run(10, nil, nil, { log = false, each = keep })
  lab.run(200, "right", nil, { log = false, each = keep })
  n("non-leader holding right 200: " .. pi(0))
  lab.run(30, function(t) if t == 1 then return "right+jump" end return "right" end, nil, { log = false, each = keep })
  n("  + jump right: " .. pi(0))
  -- leader: kill p1 first (unfrozen p1 in centre)
  lab.reset()
  lab.place(1, { x = 800, sword = false })
  lab.place(0, { x = 700, y = -5, facing = 1, sword = true })
  lab.run(5, nil, nil, { log = false })
  lab.kill(1)
  local ev = {}
  lab.run(400, "right", nil, { log = false, events = "quiet", each = function(t, L)
    local p = L.p(0)
    if t % 25 == 0 then ev[#ev + 1] = ("t%d %.0f,%.0f rm%d ar%d"):format(t, p.x, p.y, p.room, L.active_room()) end end })
  n("leader on the roof holding right: " .. table.concat(ev, " "))
  n("  end " .. pi(0) .. " | " .. pi(1) .. " leader " .. tostring(lab.leader()) .. " aroom " .. lab.active_room())
  for _, e in ipairs(lab.last_events or {}) do if type(e) == "string" and (e:find("room") or e:find("leader") or e:find("ending") or e:find("st ")) then n("  E " .. e) end end
  lab.section("B hole in the roof")
  lab.reset(); park()
  C.rbox(1, 14, 14, 0, 1, 20)
  lab.place(0, { x = C.cx(1, 14), y = -30, facing = 1, sword = true })
  local tr = C.trace(lab, 80, nil, nil, 0, { each = keep })
  n("dropped above a 1-tile hole: " .. pi(0))
  lab.section("C chimney to the sky (armed endless climb), shaft col 16 rows 0..8 open at top")
  lab.reset()
  C.rbox(1, 14, 15, 0, 8, 1); C.rbox(1, 17, 18, 0, 8, 1); C.rbox(1, 16, 16, 0, 8, 20); C.rt(1, 16, 9, 2)
  park()
  lab.place(0, { x = 786, y = 143.85, facing = 1, sword = true })
  lab.run(6, nil, nil, { log = false, each = keep })
  local wjc, lastside, atk = 0, nil, -100
  local miny, tabove, ton = 1e9, nil, nil
  lab.run(2500, function(t, L)
    local p = L.p(0); local w = L.peek(0, 0x90, "u8"); local st = C.st(L, 0)
    if t == 1 then return "jump+left" end
    if p.y < -2 and t > atk + 30 then return "left" end
    if w > wjc and st == "jump" and not p.grounded then lastside = p.vx > 0 and "L" or "R"; if lastside == "L" then atk = t end end
    wjc = w
    if t == atk then return "attack+left" end
    if st == "jump" then
      local b = (lastside == "L" and t > atk) and "right" or "left"
      if lastside == "R" then b = "left" end
      local nearL = p.x - 784 <= 6
      if (nearL and (lastside ~= "R" or p.x - 784 <= 1)) or (not nearL and lastside ~= "R") then if t % 2 == 0 then b = b .. "+jump" end end
      return b
    end
    return "left" end, nil, { log = false, each = function(t, L) keep(); local p = L.p(0); miny = math.min(miny, p.y)
      if p.y < 0 and not tabove then tabove = t end
      if p.grounded and p.y < 1 and not ton then ton = t end end, stop = function(t, L) return ton and t > ton + 5 end })
  n(("chimney: min y %.1f, first above row 0 at t%s, standing on roof at t%s | %s"):format(miny, tostring(tabove), tostring(ton), pi(0)))
  local base = lab.save()
  lab.run(300, "left", nil, { log = false, each = keep })
  n("  then hold left 300: " .. pi(0))
  lab.load(base)
  lab.run(300, "right", nil, { log = false, each = keep })
  n("  then hold right 300: " .. pi(0))
end
