-- m01: flat-ground fundamentals (run with ENV=flat)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3, btn = C.P, lab.note, lab.section, C.f2, C.f3, C.btn
local SW = { {"unarmed", false}, {"armed", true} }

sec("A run accel / top speed / time to distance (who x sword x dir)")
for who = 0, 1 do for _, sw in ipairs(SW) do for _, dir in ipairs({1, -1}) do
  local x0 = dir == 1 and 540 or 1044
  C.setup{ who = who, x = x0, sword = sw[2], facing = dir }
  local x0r = P(C.W).x
  local r = C.trace(240, function() return dir == 1 and "right" or "left" end)
  local _, s = C.reach(r, x0r, dir)
  local v = {}
  for _, t in ipairs({1,2,3,4,5,8,10,15,20,30,40,60,80}) do v[#v+1] = t .. "=" .. f3(math.abs(r[t].vx)) end
  note(("p%d %s dir%d: %s | vx %s | states %s,%s,%s"):format(who, sw[1], dir, s, table.concat(v, " "), r[1].st, r[2].st, r[3].st))
end end end

sec("B jumps: standstill and full run")
for _, sw in ipairs(SW) do
  for _, mode in ipairs({"stand none", "stand hold", "run hold", "run release", "run back"}) do
    C.setup{ x = 560, sword = sw[2] }
    local pre = 0
    if mode:find("run") then C.trace(80, function() return "right" end); pre = 80 end
    local p0 = P(0); local x0, y0 = p0.x, p0.y
    local r = C.trace(80, function(t)
      local d = ""
      if mode == "stand hold" or mode == "run hold" then d = "right" elseif mode == "run back" and t > 1 then d = "left" end
      if mode == "run release" and t == 1 then d = "right" end
      if mode == "run back" and t == 1 then d = "right" end
      return btn(d, t == 1 and "jump" or nil) end, function(t, p) return t > 2 and p.grounded end)
    local ymin, _, tmin = C.minmax(r, "y")
    local land = #r
    note(("%s %s: takeoff vx %.3f -> %.3f vy %.3f | apex %.2f px (%.2f tiles) at t%d | land t%d dx %.2f | land vx %.3f st %s"):format(
      sw[1], mode, p0.vx, r[1].vx, r[1].vy, y0 - ymin, (y0 - ymin) / 16, tmin, land, r[land].x - x0, r[land].vx, r[land].st))
  end
end
sec("B2 jump hold length 1..40 ticks: apex")
local res = {}
for _, h in ipairs({1, 2, 3, 5, 8, 12, 17, 25, 40}) do
  C.setup{ x = 600, sword = false }
  local r = C.trace(60, function(t) return t <= h and "jump" or "" end)
  local ymin = C.minmax(r, "y")
  res[#res+1] = h .. ":" .. f2(143.85 - ymin)
end
note("hold ticks:apex " .. table.concat(res, " "))

sec("C landing buffer: jump pressed d ticks before landing (standing jump, no dir)")
for _, sw in ipairs(SW) do
  local out = {}
  for d = -2, 12 do
    C.setup{ x = 600, sword = sw[2] }
    -- standing jump lands at t=37 (first grounded); press at 37-d
    local pt = 37 - d
    local r = C.trace(80, function(t) return (t == 1 or t == pt) and "jump" or "" end)
    local g = C.first(r, function(p, t) return t > 2 and p.grounded end)
    local second = C.first(r, function(p, t) return t > 20 and p.vy < -2 end)
    out[#out+1] = ("d%d:%s"):format(d, second and ("hop@" .. second .. (g and ("/g" .. g) or "")) or ("none/g" .. tostring(g)))
  end
  note(sw[1] .. " " .. table.concat(out, " "))
end
sec("C2 bunny hop chain vs run (hold right, jump re-pressed every 2 ticks), 300 ticks")
for _, sw in ipairs(SW) do
  for _, pre in ipairs({0, 80}) do
    C.setup{ x = 536, sword = sw[2] }
    if pre > 0 then C.trace(pre, function() return "right" end) end
    local x0 = P(0).x
    local r = C.trace(300, function(t) return btn("right", (t % 2 == 1) and "jump" or nil) end)
    local _, s = C.reach(r, x0, 1)
    local hops = 0; for t = 2, #r do if r[t].vy < -2.4 and r[t-1].vy >= -2.4 then hops = hops + 1 end end
    note(("%s prerun%d bhop: %s hops %d avg vx last 100: %.3f"):format(sw[1], pre, s, hops, (r[300].x - r[200].x) / 100))
  end
end

sec("D slide entry: run k ticks then down+jump (held down+right after)")
for _, sw in ipairs(SW) do
  local out = {}
  for k = 1, 14 do
    C.setup{ x = 560, sword = sw[2] }
    local r = C.trace(60, function(t) if t <= k then return "right" end; return btn("right+down", t == k + 1 and "jump" or nil) end)
    local s = C.first(r, function(p) return p.st == "duck" end)
    out[#out+1] = ("k%d:%s"):format(k, s and (s .. "/" .. (r[s].c88 == 1 and "slide" or "duck") .. f2(r[s].vx)) or "-")
  end
  note(sw[1] .. " " .. table.concat(out, " "))
end
sec("D2 down alone / down+dir alone from stance and run (expect no duck)")
for _, inp in ipairs({"down", "down+right"}) do
  for _, pre in ipairs({0, 40}) do
    C.setup{ x = 560, sword = false }
    if pre > 0 then C.trace(pre, function() return "right" end) end
    local r = C.trace(30, function() return inp end)
    local sts = {}
    for t = 1, 30, 5 do sts[#sts+1] = r[t].st .. "/" .. f2(r[t].vx) end
    note(("prerun%d hold %s: %s"):format(pre, inp, table.concat(sts, " ")))
  end
end
sec("D3 slide from full run: distance, duration, crawl")
for _, sw in ipairs(SW) do
  for _, hold in ipairs({"down", "down+right", "down+left"}) do
    C.setup{ x = 560, sword = sw[2] }
    C.trace(80, function() return "right" end)
    local x0, v0 = P(0).x, P(0).vx
    local r = C.trace(400, function(t) return btn(hold, t == 1 and "jump" or nil) end)
    local t1 = C.first(r, function(p) return math.abs(p.vx) <= 1.0 end)
    local t0 = C.first(r, function(p, t) return t > 2 and math.abs(p.vx) < 0.01 end)
    local crawl = C.first(r, function(p, t) return t > 10 and math.abs(math.abs(p.vx) - 0.25) < 0.001 end)
    local x1 = r[t1 or 1].x
    note(("%s hold %s: v0 %.3f slide st %s sp%d | |vx|<=1 at t%s after %.2f px | stop t%s at %.2f px | crawl 0.25 from t%s | x@400 %.2f sprites %d,%d,%d"):format(
      sw[1], hold, v0, r[2].st, r[2].sprite, tostring(t1), x1 - x0, tostring(t0), t0 and (r[t0].x - x0) or -1, tostring(crawl), r[400].x - x0, r[100].sprite, r[200].sprite, r[300].sprite))
  end
end
sec("D4 slide: release down at slide tick s (hold right after) ; and jump press at slide tick s")
for _, act in ipairs({"release", "jump", "release+jump"}) do
  local out = {}
  for _, s in ipairs({1, 5, 10, 14, 15, 16, 17, 20, 30, 40, 60}) do
    C.setup{ x = 560, sword = false }
    C.trace(80, function() return "right" end)
    local r = C.trace(60, function(t)
      if t == 1 then return "right+down+jump" end
      if t < s then return "right+down" end
      if act == "release" then return "right" end
      if act == "jump" then return btn("right+down", t == s and "jump" or nil) end
      return btn("right", t == s and "jump" or nil)
    end)
    local seq = {}
    for t = s, math.min(s + 6, 60) do seq[#seq+1] = r[t].st .. (r[t].c88 == 1 and "S" or "") .. f2(r[t].vx) .. (r[t].vy < -1 and "^" or "") end
    out[#out+1] = ("s%d[%s]"):format(s, table.concat(seq, ","))
  end
  note(act .. ": " .. table.concat(out, " "))
end

sec("E stance glide after releasing from full run")
for _, sw in ipairs(SW) do
  C.setup{ x = 560, sword = sw[2] }
  C.trace(80, function() return "right" end)
  local x0, v0 = P(0).x, P(0).vx
  local r = C.trace(60, function() return "" end)
  local t0 = C.first(r, function(p) return math.abs(p.vx) < 0.02 end)
  note(("%s: v0 %.3f glide %.2f px stop t%s state %s"):format(sw[1], v0, r[60].x - x0, tostring(t0), r[1].st))
end

sec("F turnaround from full right run")
for _, sw in ipairs(SW) do
  local vt = sw[2] and -1.9 or -2.3
  for _, rel in ipairs({0, 1, 2, 3, 5, 8}) do
    C.setup{ x = 800, sword = sw[2] }
    C.trace(80, function() return "right" end)
    local x0 = P(0).x
    local r = C.trace(120, function(t) if t <= rel then return "" end; return "left" end)
    local tf = C.first(r, function(p) return p.facing == -1 end)
    local tv = C.first(r, function(p) return p.vx <= vt end)
    local tb = C.first(r, function(p) return p.x <= x0 end)
    local mx = select(2, C.minmax(r, "x"))
    note(("%s release %d then left: facing flips t%s, vx<=%.1f at t%s, back at start t%s, overshoot %.2f px, st t1..4 %s,%s,%s,%s"):format(
      sw[1], rel, tostring(tf), vt, tostring(tv), tostring(tb), mx - x0, r[1].st, r[2].st, r[3].st, r[4].st))
  end
  for _, per in ipairs({1, 2, 3, 4, 6, 8}) do
    C.setup{ x = 800, sword = sw[2] }
    C.trace(80, function() return "right" end)
    local x0 = P(0).x
    local r = C.trace(60, function(t) return (math.floor((t - 1) / per) % 2 == 0) and "left" or "right" end)
    local mn, mx = C.minmax(r, "x")
    local sts = {}; for t = 1, 60 do sts[r[t].st] = (sts[r[t].st] or 0) + 1 end
    local ss = {}; for k, v in pairs(sts) do ss[#ss+1] = k .. v end
    note(("%s dashdance period %d: x range %.2f..%.2f rel start, end vx %.3f states %s"):format(sw[1], per, mn - x0, mx - x0, r[60].vx, table.concat(ss, " ")))
  end
end

sec("G left+right and up+down together")
for _, sw in ipairs(SW) do
  for _, inp in ipairs({"left+right", "up+down", "left+right+down", "up"}) do
    for _, pre in ipairs({0, 60}) do
      C.setup{ x = 800, sword = sw[2], facing = -1 }
      if pre > 0 then C.trace(pre, function() return "left" end) end
      local x0 = P(0).x
      local r = C.trace(40, function() return inp end)
      note(("%s pre-left-run %d hold %s: st %s->%s facing %d->%d dx40 %.2f vx40 %.3f sprite %d"):format(
        sw[1], pre, inp, r[1].st, r[40].st, r[1].facing, r[40].facing, r[40].x - x0, r[40].vx, r[40].sprite))
    end
  end
end

sec("H fencing walk vs forced run near an opponent (opp 50 px, facing each other)")
for _, sw in ipairs(SW) do
  for _, osw in ipairs({true, false}) do
    for _, inp in ipairs({"walk right", "walk left", "down+right+jump", "down+left+jump", "jump+right", "down+right then jump t5"}) do
      C.setup{ x = 760, sword = sw[2], opp = { x = 810, facing = -1, sword = osw } }
      local x0 = P(0).x
      local r = C.trace(40, function(t)
        if inp == "walk right" then return "right" elseif inp == "walk left" then return "left"
        elseif inp == "down+right+jump" then return btn("down+right", t == 1 and "jump" or nil)
        elseif inp == "down+left+jump" then return btn("down+left", t == 1 and "jump" or nil)
        elseif inp == "jump+right" then return btn("right", t == 1 and "jump" or nil)
        else return btn("down+right", t == 5 and "jump" or nil) end end)
      local sts = {}
      for _, t in ipairs({1, 2, 5, 10, 20}) do sts[#sts+1] = t .. r[t].st .. "/" .. f2(r[t].vx) end
      local tc = C.first(r, function(p) return math.abs(p.x - p.o.x) <= 12.5 end)
      note(("me %s opp %s %s: %s | dx10 %.2f dx20 %.2f | contact t%s"):format(sw[1], osw and "armed" or "unarmed", inp, table.concat(sts, " "), r[10].x - x0, r[20].x - x0, tostring(tc)))
    end
  end
end
end
