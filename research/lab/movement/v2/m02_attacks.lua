-- m02: run start oddity, attacks used as movement, strategies for 500 px (ENV=flat)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3, btn = C.P, lab.note, lab.section, C.f2, C.f3, C.btn
local SW = { {"unarmed", false}, {"armed", true} }

sec("A run start: ticks in stance before run, by start x / dir / facing")
for _, sw in ipairs(SW) do
  for _, x in ipairs({540, 560, 600, 700, 792, 900, 1000, 1044}) do
    local out = {}
    for _, dir in ipairs({1, -1}) do for _, fac in ipairs({1, -1}) do
      C.setup{ x = x, sword = sw[2], facing = fac }
      local r = C.trace(20, function() return dir == 1 and "right" or "left" end)
      local tr = C.first(r, function(p) return p.st == "run" end)
      out[#out+1] = ("d%d f%d:run@%s"):format(dir, fac, tostring(tr))
    end end
    note(sw[1] .. " x" .. x .. " " .. table.concat(out, " "))
  end
end
sec("A2 trace start at 540 facing right holding right (hand point)")
C.setup{ x = 540, sword = false, facing = 1 }
local r = C.trace(12, function() return "right" end)
for t = 1, 12 do note(t .. ":" .. C.short(r[t]) .. (" hand %.2f,%.2f f%d"):format(lab.peek(0, 0x54, "f32"), lab.peek(0, 0x58, "f32"), r[t].facing)) end

sec("B crawl and duck-walk speeds")
for _, sw in ipairs(SW) do
  C.setup{ x = 600, sword = sw[2] }
  local r = C.trace(200, function(t) return btn("down", t == 6 and "jump" or nil, t > 30 and "right" or nil) end)
  local x0 = r[60].x
  note(("%s duck-walk: st %s sp %d, dx(60..200)/140 = %.4f, vx samples %.3f %.3f %.3f sprites %d %d"):format(sw[1], r[60].st, r[60].sprite, (r[200].x - x0) / 140, r[100].vx, r[101].vx, r[102].vx, r[100].sprite, r[103].sprite))
  C.setup{ x = 560, sword = sw[2] }
  C.trace(80, function() return "right" end)
  r = C.trace(400, function(t) return btn("down+right", t == 1 and "jump" or nil) end)
  local vs = {}
  for t = 50, 120, 5 do vs[#vs+1] = f3(r[t].vx) end
  note(("%s slide->crawl: vx t50..120/5: %s | dx(200..400)/200 = %.4f c12=%d"):format(sw[1], table.concat(vs, " "), (r[400].x - r[200].x) / 200, r[300].c12))
end

sec("C attacks from standstill and from full run (no opponent): per-tick dx, total over 40/60 ticks")
local function att(sw, pre, inp, n)
  C.setup{ x = 600, sword = sw }
  if pre > 0 then C.trace(pre, function() return "right" end) end
  local x0, v0 = P(0).x, P(0).vx
  local r = C.trace(n or 60, inp)
  local mx, tmx = 0, 0
  local prevx = x0
  for t = 1, #r do local d = r[t].x - prevx; if d > mx then mx, tmx = d, t end; prevx = r[t].x end
  local sts, last = {}, nil
  for t = 1, #r do if r[t].st ~= last then sts[#sts+1] = t .. r[t].st; last = r[t].st end end
  local back = C.first(r, function(p, t) return t > 1 and (p.st == "run" or p.st == "stance") and r[t-1].st ~= p.st end)
  return ("dx20 %.2f dx40 %.2f dx60 %.2f maxstep %.2f@t%d | states %s | sword %s things %d"):format(
    r[20].x - x0, r[40].x - x0, r[math.min(60, #r)].x - x0, mx, tmx, table.concat(sts, ","), tostring(P(0).sword), #lab.things())
end
for _, sw in ipairs(SW) do
  for _, pre in ipairs({0, 80}) do
    note(("%s pre%d attack tap, no dir: %s"):format(sw[1], pre, att(sw[2], pre, function(t) return t == 1 and "attack" or "" end)))
    note(("%s pre%d attack tap, hold right: %s"):format(sw[1], pre, att(sw[2], pre, function(t) return btn("right", t == 1 and "attack" or nil) end)))
    for _, h in ipairs({2, 4, 6, 8, 10, 14, 16, 20, 30}) do
      note(("%s pre%d attack held %d, hold right: %s"):format(sw[1], pre, h, att(sw[2], pre, function(t) return btn("right", t <= h and "attack" or nil) end)))
    end
  end
end
sec("C2 air attacks during a running jump (attack at air tick a), hold right")
for _, sw in ipairs(SW) do
  local out = {}
  for _, a in ipairs({1, 3, 6, 10, 15, 20, 25, 30, 32, 33, 34, 35, 36}) do
    C.setup{ x = 560, sword = sw[2] }
    C.trace(80, function() return "right" end)
    local x0 = P(0).x
    local r = C.trace(120, function(t) return btn("right", t == 1 and "jump" or nil, t == 1 + a and "attack" or nil) end)
    local g = C.first(r, function(p, t) return t > 3 and p.grounded end)
    local fin = C.first(r, function(p, t) return t > 3 and p.grounded and (p.st == "run" or p.st == "stance") end)
    out[#out+1] = ("a%d:land%s/x%.1f ctl%s/x%.1f st%s"):format(a, tostring(g), g and r[g].x - x0 or -1, tostring(fin), fin and r[fin].x - x0 or -1, g and r[g].st or "?")
  end
  note(sw[1] .. " " .. table.concat(out, " "))
end

sec("D strategies: ticks to 100/200/500 px from standstill at x=536 (room edge 1048)")
local function strat(name, sw, fn)
  C.setup{ x = 536, sword = sw }
  local x0 = P(0).x
  local r = C.trace(400, fn, function(t, p) return p.x - x0 >= 500 end)
  local _, s = C.reach(r, x0, 1)
  note(("%s %s: %s | sword end %s"):format(sw and "armed" or "unarmed", name, s, tostring(P(0).sword)))
end
for _, sw in ipairs(SW) do
  strat("run", sw[2], function() return "right" end)
  strat("bhop", sw[2], function(t) return btn("right", t % 2 == 1 and "jump" or nil) end)
  -- kick-hop chain: jump when grounded in run/stance; attack when airborne and y > floor - h and falling
  for _, h in ipairs({2, 4, 6, 8, 10}) do
    strat("kickhop h" .. h, sw[2], function(t, p)
      if (p.st == "run" or p.st == "stance") and p.grounded then return btn("right", t % 2 == 1 and "jump" or nil) end
      if p.st == "jump" and p.vy > 0 and p.y > 143.85 - h then return btn("right", t % 2 == 1 and "attack" or nil) end
      return "right" end)
  end
  for _, per in ipairs({20, 25, 30, 40}) do
    strat("run+attack every " .. per, sw[2], function(t) return btn("right", (t % per == 0) and "attack" or nil) end)
  end
  strat("run, attack at 60 then run", sw[2], function(t) return btn("right", (t == 60) and "attack" or nil) end)
  for _, a in ipairs({17, 25, 30}) do
    strat("jump+airattack@" .. a .. " chain", sw[2], function(t, p)
      if (p.st == "run" or p.st == "stance") and p.grounded then return btn("right", t % 2 == 1 and "jump" or nil) end
      if p.st == "jump" and p.timer >= a then return btn("right", t % 2 == 1 and "attack" or nil) end
      return "right" end)
  end
end
end
