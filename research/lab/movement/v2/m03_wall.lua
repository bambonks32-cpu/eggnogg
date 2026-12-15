-- m03: single walls (tile-edited on ENV=flat): plain jump clearance, wall jump mechanics, cling
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3, btn = C.P, lab.note, lab.section, C.f2, C.f3, C.btn
local SW = { {"unarmed", false}, {"armed", true} }

sec("0 parking check")
C.setup{ x = 540, sword = false }
local q = P(1)
note(("p1 parked x%.2f y%.2f st %s room %s | p0 x%.2f"):format(q.x, q.y, q.st, tostring(q.room), P(0).x))

local WC = 20                      -- wall columns WC, WC+1 ; face at x = tx(WC) = 848
local FACE = C.tx(WC)
local function wall(h) C.BUILD = function() C.box(WC, 9 - h, WC + 1, 8, true) end end

sec("A plain jump onto a wall of height h: standstill at gap g (feet to face), hold right + jump t1")
for _, sw in ipairs(SW) do
  for h = 1, 2 do
    wall(h)
    local ok = {}
    for g = 0, 60, 2 do
      C.setup{ x = FACE - g - 0.01, sword = sw[2] }
      local r = C.trace(80, function(t) return btn("right", t == 1 and "jump" or nil) end, function(t, p) return t > 3 and p.grounded end)
      local last = r[#r]
      if math.abs(last.y - C.fy(9 - h)) < 0.5 then ok[#ok+1] = g end
    end
    note(("%s h%d standstill: gaps that land on top: %s"):format(sw[1], h, table.concat(ok, ",")))
    -- full run: jump when gap <= J
    local okr = {}
    for J = 0, 90, 3 do
      C.setup{ x = 560, sword = sw[2] }
      local jumped = false
      local r = C.trace(300, function(t, p) if not jumped and FACE - p.x <= J then jumped = true; return "right+jump" end; return "right" end,
        function(t, p) return jumped and t > 3 and p.grounded and p.st ~= "jump" and math.abs(p.vy) < 1 and (p.y < 143) end)
      local last = r[#r]
      if math.abs(last.y - C.fy(9 - h)) < 0.5 then okr[#okr+1] = J end
    end
    note(("%s h%d full run: jump at gap J that lands on top: %s"):format(sw[1], h, table.concat(okr, ",")))
  end
end

wall(6)
sec("B wall jump trigger distance: place in air falling at gap g, press jump")
for _, sw in ipairs(SW) do
  local out = {}
  for _, g in ipairs({0, 1, 2, 3, 4, 5, 5.5, 5.9, 6, 6.1, 6.5, 7, 8}) do
    for _, side in ipairs({1, -1}) do
      local x = side == 1 and (FACE - g - 0.001) or (C.tx(WC + 2) + g + 0.001)
      C.setup{ x = x, y = 100, sword = sw[2], settle = 1 }
      local r = C.trace(10, function(t) return t == 3 and "jump" or "" end)
      local wj = C.first(r, function(p) return p.wj > 0 end)
      out[#out+1] = ("g%s%s:%s"):format(tostring(g), side == 1 and "L" or "R", wj and ("wj vx" .. f2(r[wj].vx)) or "-")
    end
  end
  note(sw[1] .. " " .. table.concat(out, " "))
end

sec("C wall jump chain vy/vx: cling at a 6-tile wall, then presses; 4th press")
for _, sw in ipairs(SW) do
  for _, dirpol in ipairs({"none", "toward", "away"}) do
    C.setup{ x = FACE - 4, sword = sw[2] }
    local r = C.trace(160, function(t)
      local d = (dirpol == "toward") and "right" or ((dirpol == "away") and (t > 40 and "left" or "right") or (t < 40 and "right" or ""))
      local j = (t == 1 or t == 40 or t == 44 or t == 48 or t == 52 or t == 56) and "jump" or nil
      return btn(d, j) end)
    local s = {}
    for t = 38, 70 do s[#s+1] = ("%d:%s/%.2f,%.2f/w%d"):format(t, r[t].st, r[t].vx, r[t].vy, r[t].wj) end
    note(sw[1] .. " dir " .. dirpol .. ": " .. table.concat(s, " "))
  end
end

sec("D cling: hang speed by wall-jump count and down; release attempts")
for _, sw in ipairs(SW) do
  for _, test in ipairs({"hold toward", "release", "hold away", "hold down", "down+toward", "up", "jump spam none"}) do
    C.setup{ x = FACE - 4, sword = sw[2] }
    local r = C.trace(140, function(t)
      if t < 25 then return btn("right", t == 1 and "jump" or nil) end
      if test == "hold toward" then return "right" elseif test == "release" then return ""
      elseif test == "hold away" then return "left" elseif test == "hold down" then return "down"
      elseif test == "down+toward" then return "down+right" elseif test == "up" then return "up" end
      return "" end)
    local c = C.first(r, function(p) return p.c88 ~= 0 end)
    local vys = {}
    for _, t in ipairs({30, 40, 60, 90, 120, 139}) do vys[#vys+1] = ("t%d:%s y%.2f vy%.3f x%.2f c%d"):format(t, r[t].st, r[t].y, r[t].vy, r[t].x, r[t].c88) end
    note(("%s %s: cling starts t%s | %s"):format(sw[1], test, tostring(c), table.concat(vys, " ")))
  end
  -- cling after n wall jumps: use opposite wall? single wall: wall jump then come back holding toward
  for n = 1, 3 do
    C.setup{ x = FACE - 4, sword = sw[2] }
    local presses = { [1] = true, [30] = true, [31] = false }
    local cnt = 0
    local r = C.trace(240, function(t, p)
      if t == 1 then return "right+jump" end
      -- press jump when clinging and count < n
      if p.c88 ~= 0 and p.wj < n and t % 2 == 0 and p.timer > 3 then return "right+jump" end
      return "right" end)
    local segs = {}
    for t = 2, 240 do if r[t].c88 ~= 0 and r[t-1].c88 ~= 0 and r[t].wj == n and r[t].vy > -0.01 then segs[#segs+1] = f3(r[t].vy) end end
    note(("%s cling after %d wall jumps: vy samples %s"):format(sw[1], n, table.concat(segs, " ", 1, math.min(#segs, 30))))
  end
end

sec("E down wall-kick and wall attack launch from cling")
for _, sw in ipairs(SW) do
  for _, act in ipairs({"down+jump", "down+jump+away", "attack", "attack+away", "attack+down", "attack held 20"}) do
    C.setup{ x = FACE - 4, sword = sw[2] }
    local r = C.trace(100, function(t)
      if t < 30 then return btn("right", t == 1 and "jump" or nil) end
      if act == "down+jump" then return btn("down", t == 30 and "jump" or nil) end
      if act == "down+jump+away" then return btn("down+left", t == 30 and "jump" or nil) end
      if act == "attack" then return t == 30 and "attack" or "" end
      if act == "attack+away" then return btn("left", t == 30 and "attack" or nil) end
      if act == "attack+down" then return btn("down", t == 30 and "attack" or nil) end
      return t <= 50 and "attack" or "" end)
    local s = {}
    for t = 29, 40 do s[#s+1] = ("%s/%.2f,%.2f"):format(r[t].st, r[t].vx, r[t].vy) end
    local g = C.first(r, function(p, t) return t > 30 and p.grounded end)
    note(("%s %s: %s | lands t%s x-off %.2f | sword %s"):format(sw[1], act, table.concat(s, " "), tostring(g), g and (r[g].x - r[29].x) or 0, tostring(P(0).sword)))
  end
end

sec("F T20: 3 wall jumps then air attack, then more wall jumps? (2-wide gap between two 6-tile walls)")
C.BUILD = function() C.box(WC, 3, WC + 1, 8, true); C.box(WC - 4, 3, WC - 3, 8, true) end
for _, sw in ipairs(SW) do
  for _, atk in ipairs({0, 2, 6, 10}) do
    C.setup{ x = FACE - 16, sword = sw[2] }
    local phase = 0
    local r = C.trace(300, function(t, p)
      local d = (p.vx >= 0) and "right" or "left"
      if p.wj >= 3 and atk > 0 and p.st == "jump" and phase == 0 then phase = 1; return t % 2 == 0 and "attack" or "" end
      return btn(d, t % 2 == 1 and "jump" or nil) end)
    local mn, _, tmn = C.minmax(r, "y")
    local wjmax = 0; local resets = 0
    for t = 2, #r do if r[t].wj < r[t-1].wj then resets = resets + 1 end end
    local sts = {}; local last
    for t = 1, #r do if r[t].st ~= last then sts[#sts+1] = t .. r[t].st .. "w" .. r[t].wj; last = r[t].st end end
    note(("%s attack=%d: min y %.2f (height %.1f) at t%d resets %d | %s"):format(sw[1], atk, mn, 143.85 - mn, tmn, resets, table.concat(sts, ",", 1, math.min(#sts, 30))))
  end
end
end
