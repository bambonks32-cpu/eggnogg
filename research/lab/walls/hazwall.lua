-- walls next to hazards. Map haz. A: cols 6-7 rows 19-21 (left face 624, top 304) with spikes on top (row 18).
-- B: cols 14-15 rows 14-21, mine tiles col 14 rows 18-19 (left face 752, heights 32..64).
-- C: cols 22-23 rows 10-21 (left face 880), ceiling row 16 cols 18-21, hanging spikes row 17 cols 18-21 (heights 64..80).
-- D: cols 28-29 rows 16-21 (left face 976), floor spikes cols 26-27 (x 944..976) at its foot.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function park() lab.place(1, { x = 1040, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  local function go(x, inp, n, o)
    o = o or {}
    lab.reset(); lab.place(0, { x = x, y = o.y, facing = 1, sword = o.sword or false, from_y = 345, vx = o.vx, vy = o.vy }); park()
    if not o.y then lab.run(6, nil, nil, { log = false }) end
    local rec = C.trace(lab, n, inp)
    local dead = C.first(rec, function(r) return r.st == "dead" or r.hp <= 0 end)
    local fuse = 0; for _, th in ipairs(lab.things()) do if th.type == 4 then fuse = fuse + 1 end end
    local m = C.apex(rec)
    return ("dead %s ap%.1f end %s y%.1f wjmax%d fuses%d"):format(dead and ("t" .. dead) or "no", FL - m, rec[n].st, FL - rec[n].y,
      (function() local w = 0; for t = 1, n do w = math.max(w, rec[t].wj) end; return w end)(), fuse), rec
  end
  local climb = function(ks) return function(t, lab)
    local p = C.S(lab, 0); local b = { "right" }
    if t == 1 then b[2] = "jump" end
    for _, k in ipairs(ks) do if t == k then b[2] = "jump" end end
    return table.concat(b, "+") end end
  lab.section("A 3-tile wall with spikes on top")
  for _, armed in ipairs({ false, true }) do
    lab.note("A climb onto spikes (jump, wj t6, t22): " .. go(622, climb({ 6, 22 }), 120, { sword = armed }))
    lab.note("A hang under the spike row (jump, hold): " .. go(622, climb({}), 120, { sword = armed }))
    lab.note("A wall jump at the spike height (jump, wj t6, wj t22, then away): " .. go(622, function(t) local b = (t < 30) and "right" or "left"; if t == 1 or t == 6 or t == 22 or t == 40 then b = b .. "+jump" end; return b end, 120, { sword = armed }))
  end
  lab.section("B wall face with mine tiles (heights 32..64)")
  for _, armed in ipairs({ false, true }) do
    lab.note("B jump, hang at 24 (below the mines): " .. go(750, climb({}), 100, { sword = armed }))
    lab.note("B climb across the mines (wj t6,t22,t38): " .. go(750, climb({ 6, 22, 38 }), 150, { sword = armed }))
    lab.note("B placed hanging at 40 (on the mine face): " .. go(750, "right", 120, { y = 312, vx = 0.5, vy = 0.5, sword = armed }))
    lab.note("B wall jump off the mine face at 40: " .. go(750, function(t) return t == 12 and "jump" or (t < 12 and "right" or "") end, 120, { y = 312, vx = 0.5, vy = 0.5, sword = armed }))
  end
  lab.section("C climbing into hanging spikes next to a wall")
  for _, armed in ipairs({ false, true }) do
    lab.note("C jump + hang (24): " .. go(878, climb({}), 100, { sword = armed }))
    lab.note("C wj t6,t22 (apex ~60): " .. go(878, climb({ 6, 22 }), 120, { sword = armed }))
    lab.note("C wj t19,t37,t51 (apex ~72): " .. go(878, climb({ 19, 37, 51 }), 150, { sword = armed }))
  end
  lab.section("D floor spikes at the foot of a wall")
  for _, armed in ipairs({ false, true }) do
    lab.note("D run in from 900, jump at 930 onto the wall face, hang: " .. go(900, function(t, lab) local p = lab.p(0); if p.x >= 930 and p.grounded then return "right+jump" end; return "right" end, 120, { sword = armed }))
    lab.note("D hang then drop with down: " .. go(974, function(t) if t < 60 then return "right" end; return "down" end, 140, { y = 300, vx = 0.5, vy = 0, sword = armed }))
    lab.note("D hang then wall jump away (over the spikes): " .. go(974, function(t) if t < 60 then return "right" end; if t == 60 then return "jump" end; return "left" end, 140, { y = 300, vx = 0.5, vy = 0, sword = armed }))
    lab.note("D hang then flat kick: " .. go(974, function(t) if t < 60 then return "right" end; if t == 60 then return "jump+down" end; return "" end, 140, { y = 300, vx = 0.5, vy = 0, sword = armed }))
    lab.note("D hang then cling attack: " .. go(974, function(t) if t < 60 then return "right" end; if t == 60 then return "attack" end; return "" end, 140, { y = 300, vx = 0.5, vy = 0, sword = armed }))
  end
end
