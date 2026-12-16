-- s2_d: pits (surface row 3, top y 47.85; pit cols 20.. rows 3..10, floor row 11 at 175.85), plus C1 extras and C3 debug
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
local TOP = 47.85
local PC = 20
local LIP = C.tx(PC)
local function geo(w, d) return function()
  C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 3, 32, 11, true)
  C.box(PC, 3, PC + w - 1, 2 + (d or 8), false) end end

-- chimney / mash policies. returns function(t,p) given state table
local function mash(dir) return function(t, p) return (t % 2 == 0) and (dir .. "+jump") or dir end end
local function chimney(Lface)
  local wjc, lastside, atk = 0, nil, -100
  local prevjump = false
  return function(t, p)
    local out
    if p.wj > wjc and p.st == "jump" and p.col % 2 == 0 then lastside = p.vx > 0 and "L" or "R"; if lastside == "L" then atk = t + 1 end end
    wjc = p.wj
    if t == atk then out = "attack+left"
    elseif p.st == "jump" then
      local b = (lastside == "L" and t > atk) and "right" or "left"
      if lastside == "R" then b = "left" end
      local nearL = p.x - Lface <= 6
      if (nearL and (lastside ~= "R" or p.x - Lface <= 1)) or (not nearL and lastside ~= "R") then if t % 2 == 0 then b = b .. "+jump" end end
      out = b
    else out = "left" end
    return out
  end
end

sec("D0 chimney sanity: armed, standing at the bottom of a 1-wide pit 8 deep (128 px)")
C.BUILD = geo(1, 8)
for _, who in ipairs({0, 1}) do
  C.setup{ x = LIP + 2, y = 175.85, sword = true, who = who }
  local pol = chimney(LIP)
  local r = C.trace(900, function(t, p) if t == 1 then return "jump+left" end; return pol(t, p) end, function(t, p) return p.col % 2 == 1 and p.y < TOP + 1 end)
  local mn = C.minmax(r, "y")
  note(("player %d: top reached at t%s, min y %.1f"):format(who, (r[#r].y < TOP + 1) and tostring(#r) or "-", mn))
end

sec("D1 fall into a pit (depth 8), policy starts at leave+k; result = ticks from leave to standing on top (depth at policy start)")
for _, w in ipairs({1, 2, 3, 4}) do
  C.BUILD = geo(w, 8)
  for _, entry in ipairs({"walk", "run"}) do
    for _, pol in ipairs({"far", "near", "chim"}) do
      for _, sw in ipairs({false, true}) do
        if not (pol == "chim" and (w > 1 or not sw)) then
          local out, best = {}, nil
          for k = 0, 40, 2 do
            C.setup{ x = entry == "walk" and (LIP - 6) or 600, y = TOP, sword = sw }
            local lv, f
            local r = C.trace(entry == "walk" and 700 or 900, function(t, p)
              if not lv and p.col % 2 == 0 then lv = t end
              if not lv or t < lv + k then return "right" end
              if not f then f = pol == "far" and mash("right") or (pol == "near" and mash("left") or chimney(LIP)) end
              return f(t, p) end, function(t, p) return lv and t > lv + 2 and p.col % 2 == 1 and p.y < TOP + 1 end)
            local ok = lv and r[#r].col % 2 == 1 and r[#r].y < TOP + 1
            local depth = lv and r[math.min(#r, lv + k)].y - TOP or 0
            if ok then best = ("k%d(depth %.0f)"):format(k, depth) end
            out[#out+1] = ok and tostring(#r - lv) or "-"
          end
          note(("w%d %s %s %s: deepest ok %s | k0..40 step2: %s"):format(w, entry, pol, sw and "armed" or "unarmed", tostring(best), table.concat(out, " ")))
        end
      end
    end
  end
end

sec("D2 crossing wide pits (depth 8) by kicking off the far wall: full run, take-off mode, hold right + mash jump after take-off")
for _, w in ipairs({3, 4, 5, 6, 7, 8}) do
  C.BUILD = geo(w, 8)
  local FAR = LIP + 16 * w
  for _, sw in ipairs({false, true}) do
    local out = {}
    for _, mode in ipairs({"runoff", "j0", "j8", "j16", "coy3", "coy5"}) do
      for _, mstart in ipairs({0, 10, 20}) do
        C.setup{ x = 600, y = TOP, sword = sw }
        local lv, jt
        local r = C.trace(500, function(t, p)
          if not lv and p.col % 2 == 0 then lv = t end
          local X = tonumber(mode:match("^j(%d+)"))
          if X and not jt and p.x >= LIP - X then jt = t; return "right+jump" end
          local cy = tonumber(mode:match("coy(%d+)"))
          if cy and lv and t == lv + cy then jt = t; return "right+jump" end
          if mode == "runoff" and lv and not jt then jt = lv end
          if jt and t > jt + mstart then return (t % 2 == 0) and "right+jump" or "right" end
          return "right" end, function(t, p) return lv and t > lv + 2 and p.col % 2 == 1 end)
        local fin = r[#r]
        local res = (fin.col % 2 == 1 and fin.y < TOP + 1) and (fin.x > FAR and ("F" .. (#r - (lv or 0))) or "back") or "pit"
        out[#out+1] = ("%s/m%d:%s"):format(mode, mstart, res)
      end
    end
    note(("w%d %s: %s"):format(w, sw and "armed" or "unarmed", table.concat(out, " ")))
  end
end

-- C1 extras on a 3-tile ledge (edge 784)
sec("C1x coyote: glide off (release dir at x X), fencing back-walk off (armed opponent on the ledge)")
local EDGE = 784
local function ledge() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true); C.box(0, 8, 15, 11, true) end
C.BUILD = ledge
for _, X in ipairs({768, 772, 776}) do
  C.setup{ x = 600, y = 127.85, sword = false }
  local r = C.trace(200, function(t, p) return p.x < X and t < 150 and "right" or "" end)
  local lv = C.leave(r)
  local out = {}
  if lv then for k = 0, 8 do
    C.setup{ x = 600, y = 127.85, sword = false }
    local r2 = C.trace(lv + 10, function(t, p) if t == lv + k then return "jump" end; return (p.x < X and t < 150) and "right" or "" end)
    local c = "-"; for t = lv + k, math.min(#r2, lv + k + 2) do if r2[t].vy < -1 then c = r2[t].wj > 0 and "W" or "C" end end
    out[#out+1] = c end end
  note(("glide released at %d: leave t%s vx %.2f st %s | k0..8 %s"):format(X, tostring(lv), lv and r[lv].vx or 0, lv and r[lv].st or "-", table.concat(out)))
end
do
  local function bw(t, p) return "right" end
  C.setup{ x = 772, y = 127.85, sword = true, facing = -1, opp = { x = 730, y = 127.85, facing = 1, sword = true } }
  local r = C.trace(120, bw)
  local lv = C.leave(r)
  local out = {}
  if lv then for k = 0, 8 do
    C.setup{ x = 772, y = 127.85, sword = true, facing = -1, opp = { x = 730, y = 127.85, facing = 1, sword = true } }
    local r2 = C.trace(lv + 10, function(t, p) if t == lv + k then return "right+jump" end; return "right" end)
    local c = "-"; for t = lv + k, math.min(#r2, lv + k + 2) do if r2[t].vy < -1 then c = r2[t].wj > 0 and "W" or "C" end end
    out[#out+1] = c end end
  note(("fencing back-walk (facing left, holding right): leave t%s vx %.2f st %s facing %s | k0..8 %s"):format(tostring(lv), lv and r[lv].vx or 0, lv and r[lv].st or "-", lv and r[lv].facing or "-", table.concat(out)))
end

sec("C3 debug: floating platform")
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true); C.box(16, 6, 16, 6, true) end
C.setup{ x = 796, y = 95.85, sword = false }
note(("after setup: x %.2f y %.2f st %s col %02x solid(792,100)=%s"):format(P(0).x, P(0).y, P(0).st, P(0).col, tostring(lab.solid(792, 100))))
local r = C.trace(40, function(t, p) return t < 3 and "right" or (t % 2 == 0 and "left+jump" or "left") end)
C.dump(r, 1, 40, "c3 ")
end
