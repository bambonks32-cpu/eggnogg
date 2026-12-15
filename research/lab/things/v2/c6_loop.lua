-- c6 (ENV=flat): throw twice (re-arm loops, fixed controller), wall-free version; room border as non-leader / leader.
local T, F
local function p0throw(P) return { {P - 1, P + 14, "right"}, {P, P + 19, "attack"} } end
local function segfn(s)
  return function(t)
    local m = {}
    for _, g in ipairs(s) do if t >= g[1] and t <= g[2] then m[#m + 1] = g[3] end end
    return table.concat(m, "+")
  end
end
return function(lab)
  T = lab.include("tl"); F = T.F
  lab.section("L throw twice (P0 at 600, first press tick 2, release 17)")
  local function loop(name, sx, mode)
    lab.reset()
    lab.place(0, { x = 600, facing = 1, sword = true }); lab.place(1, { x = 1000, facing = -1, sword = false })
    T.clear_swords(lab); lab.run(10, nil, nil, { log = false })
    if sx then lab.spawn_sword(sx, 149.9, 0, 0, 0); lab.run(3, nil, nil, { log = false }) end
    local seen = {}
    for _, s in ipairs(T.swords(lab)) do seen[s.ptr] = true end
    local rel, armed2, w2 = {}, nil, nil
    local in0 = function(t, lab)
      local p = lab.p(0)
      if t <= 21 then return segfn(p0throw(2))(t) end
      if not p.sword then
        local best
        for _, s in ipairs(T.swords(lab)) do
          local q = T.sread(lab, s.ptr)
          if q.x > p.x - 10 and (q.vx * q.vx + q.vy * q.vy) < 0.5 and (not best or q.x < best.x) then best = q end
        end
        if not best then return "" end
        local dx = best.x - p.x
        if mode == "slide" then
          if p.state == 3 then return "right+down" end
          if dx < 22 and p.vx > 1.0 and p.state == 0 then return "right+down+jump" end
          return "right"
        else
          if dx <= 9 then return (t % 2 == 0) and "down+jump" or "down" end
          return "right"
        end
      end
      armed2 = armed2 or t
      if p.state == 4 then return "right+attack" end
      if p.state == 0 and p.grounded and t > armed2 then w2 = w2 or t; return (t == w2) and "right+attack" or "right" end
      return "right"
    end
    lab.run(400, in0, nil, { log = false, each = function(t, lab)
      for _, s in ipairs(T.swords(lab)) do
        if not seen[s.ptr] then seen[s.ptr] = true; rel[#rel + 1] = t end
      end
    end, stop = function() return #rel >= 2 end })
    lab.note(F("L %s: releases t%s; re-armed t%s; 2nd press t%s; gap between releases %s ticks; P0 dead %s", name,
      table.concat(rel, ","), tostring(armed2), tostring(w2), rel[2] and (rel[2] - rel[1]) or "-", tostring(lab.p(0).dead)))
  end
  loop("own sword, slide", nil, "slide")
  loop("own sword, walk+duck", nil, "duck")
  for _, sx in ipairs({ 616, 630, 640, 660, 680, 720, 760 }) do
    loop("spare at +" .. (sx - 600) .. ", slide", sx, "slide")
    loop("spare at +" .. (sx - 600) .. ", walk+duck", sx, "duck")
  end

  lab.section("E room border (room x 528..1056): sword life near the border")
  local function bordershot(x, f, label)
    lab.place(0, { x = x, facing = f, sword = true }); lab.run(5, nil, nil, { log = false })
    local d = f == 1 and "right" or "left"
    local w = T.watch(lab, 0)
    lab.run(120, { {1, 16, d}, {2, 21, "attack"} }, nil, { log = false, each = w.each })
    local tr = w.trace[#w.trace]
    lab.note(F("E %s x%d facing %d: leader %s room %s | sword last at %.1f,%.1f v%.2f, gone %s | P0 at %.0f",
      label, x, f, tostring(lab.leader()), tostring(lab.active_room()), tr and tr.x or -1, tr and tr.y or -1, tr and tr.vx or 0,
      w.gone and ("t" .. w.gone) or "no", lab.p(0).x))
  end
  for _, x in ipairs({ 1000, 1030, 1050 }) do lab.reset(); lab.place(1, { x = 700, facing = 1 }); T.clear_swords(lab); bordershot(x, 1, "no leader") end
  for _, x in ipairs({ 580, 545 }) do lab.reset(); lab.place(1, { x = 900, facing = -1 }); T.clear_swords(lab); bordershot(x, -1, "no leader") end
  -- make P0 leader: kill P1
  lab.reset(); lab.place(1, { x = 700, facing = 1 }); lab.kill(1); T.clear_swords(lab); lab.run(30, nil, nil, { log = false })
  local saved = lab.save()
  lab.note(F("E after killing P1: leader %s", tostring(lab.leader())))
  for _, x in ipairs({ 1000, 1040 }) do lab.load(saved); T.clear_swords(lab); bordershot(x, 1, "P0 leader, toward its goal") end
  lab.load(saved); T.clear_swords(lab); bordershot(560, -1, "P0 leader, backwards")
  -- P1 leader: kill P0, P1 throws? use P0 as non-leader throwing toward P1's goal
  lab.reset(); lab.place(0, { x = 900, facing = -1 }); lab.kill(0); lab.run(130, nil, nil, { log = false })
  lab.note(F("E after killing P0: leader %s, P0 respawned at %.0f", tostring(lab.leader()), lab.p(0).x))
  local saved2 = lab.save()
  lab.load(saved2); T.clear_swords(lab); bordershot(1040, 1, "P1 leader, P0 throws right")
  lab.load(saved2); T.clear_swords(lab); bordershot(560, -1, "P1 leader, P0 throws left")
end
