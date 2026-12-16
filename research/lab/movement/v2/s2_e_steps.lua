-- s2_e: steps and stairs; pit-5 window; chimney from a fall; tunnel exit jump (ENV=flat, tile edits)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
math.randomseed(4242)
local FACE = C.tx(20) -- 848
local GOAL = 1000
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function step(h) return function() flat(); C.box(20, 9 - h, 32, 8, true) end end
local function topy(h) return C.FLOOR - 16 * h end

sec("E0 flat reference: ticks from standstill at 560 to x 1000")
for _, sw in ipairs({false, true}) do
  C.BUILD = flat; C.setup{ x = 560, y = C.FLOOR, sword = sw }
  local r = C.trace(260, function() return "right" end)
  note((sw and "armed" or "unarmed") .. " flat: " .. tostring((C.run_to(r, GOAL))))
end

sec("E1 one-tile step at x 848, full run from 560, jump when the feet reach 848-X: ticks to x 1000 on top (w = touched the face)")
for _, sw in ipairs({false, true}) do
  C.BUILD = step(1)
  local out = {}
  for X = 0, 84, 4 do
    C.setup{ x = 560, y = C.FLOOR, sword = sw }
    local jt, wall = nil, false
    local r = C.trace(300, function(t, p) if p.col >= 4 then wall = true end; if not jt and p.x >= FACE - X then jt = t; return "right+jump" end; return "right" end,
      function(t, p) return p.x >= GOAL end)
    local fin = r[#r]
    out[#out+1] = ("X%d:%s%s"):format(X, (fin.x >= GOAL and fin.y < topy(1) + 1) and tostring(#r) or "-", wall and "w" or "")
  end
  note((sw and "armed " or "unarmed ") .. table.concat(out, " "))
end

sec("E2 two- and three-tile steps: random search (jump at 848-X, wall jumps when vy >= v[i] near the face, hold away a[i] ticks after each)")
for _, h in ipairs({2, 3}) do
  C.BUILD = step(h)
  for _, sw in ipairs({false, true}) do
    local best, bp, nok = 1e9, nil, 0
    for trial = 1, 300 do
      local prm = { X = math.random(0, 60), v = {}, a = {} }
      for i = 1, 3 do prm.v[i] = ({-3, -2.06, -1.5, -1, -0.5, 0, 0.5, 1, 2})[math.random(9)]; prm.a[i] = ({0, 0, 1, 2, 3, 4, 6})[math.random(7)] end
      C.setup{ x = 560, y = C.FLOOR, sword = sw }
      local jt, nwj, lw = nil, 0, -100
      local r = C.trace(320, function(t, p)
        if not jt then if p.x >= FACE - prm.X then jt = t; return "right+jump" end; return "right" end
        if p.wj > nwj then nwj = p.wj; lw = t end
        local d = (nwj > 0 and t < lw + (prm.a[nwj] or 0)) and "left" or "right"
        local i = nwj + 1
        if i <= 3 and FACE - p.x <= 6 and p.vy >= prm.v[i] and t % 2 == 0 then return d .. "+jump" end
        return d end, function(t, p) return p.x >= GOAL end)
      local fin = r[#r]
      if fin.x >= GOAL and fin.y < topy(h) + 1 then nok = nok + 1; if #r < best then best = #r; bp = prm end end
    end
    note(("h%d %s: %d/300 ok, best %s (X%s v=%s a=%s)"):format(h, sw and "armed" or "unarmed", nok, best < 1e9 and best or "-", bp and bp.X or "-",
      bp and table.concat(bp.v, ",") or "-", bp and table.concat(bp.a, ",") or "-"))
  end
end

sec("E3 stairs up: four 1-tile steps, each dd tiles deep, first face x 848; jump when the next face is <= X px ahead; ticks to x 1000")
for _, dd in ipairs({1, 2, 3, 4}) do
  local faces = {}
  C.BUILD = function() flat(); for s = 0, 3 do local c = 20 + s * dd; C.box(c, 8 - s, 32, 8, true); faces[s + 1] = C.tx(c) end end
  for _, sw in ipairs({false}) do
    local out = {}
    for _, X in ipairs({0, 4, 8, 12, 16, 20, 24, 28, 32, 40, 48, "mash"}) do
      C.setup{ x = 560, y = C.FLOOR, sword = sw }
      local r = C.trace(320, function(t, p)
        if X == "mash" then return (t % 2 == 0) and "right+jump" or "right" end
        local nf; for _, f in ipairs(faces) do if f > p.x + 0.01 then nf = f; break end end
        if nf and nf - p.x <= X and p.col % 2 == 1 then return "right+jump" end
        return "right" end, function(t, p) return p.x >= GOAL end)
      local fin = r[#r]
      out[#out+1] = ("X%s:%s"):format(tostring(X), (fin.x >= GOAL and fin.y < topy(4) + 1) and tostring(#r) or "-")
    end
    note(("depth %d tiles: %s"):format(dd, table.concat(out, " ")))
  end
end

sec("E4 stairs down: four 1-tile steps down, each dd tiles deep (top at the left); run off vs jumps; ticks from 560 to x 1000")
for _, dd in ipairs({1, 2, 3}) do
  C.BUILD = function() flat(); C.box(0, 5, 19, 8, true); for s = 0, 2 do local c = 20 + s * dd; C.box(c, 6 + s, 32, 8, true) end end
  local out = {}
  for _, m in ipairs({"run", "mash"}) do
    C.setup{ x = 560, y = C.FLOOR - 64, sword = false }
    local r = C.trace(320, function(t, p)
      if m == "run" then return "right" end
      if m == "mash" then return (t % 2 == 0) and "right+jump" or "right" end
      return "right" end, function(t, p) return p.x >= GOAL end)
    out[#out+1] = m .. ":" .. tostring(#r)
  end
  note(("depth %d: %s"):format(dd, table.concat(out, " ")))
end

-- pit 5 window: surface row 3, pit cols 20..24 (x 848..928), depth 8
sec("E5 pit of 5 tiles (80 px): coyote jump at leave+k (or ground jump at lip-X), then hold right and mash jump from takeoff+m")
local TOP = 47.85
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 3, 32, 11, true); C.box(20, 3, 24, 10, false) end
for _, sw in ipairs({false, true}) do
  local rows = {}
  for _, mode in ipairs({"c0", "c1", "c2", "c3", "c4", "c5", "g0", "g4", "g8", "g12", "g16", "g20"}) do
    local s = {}
    for m = 0, 20, 2 do
      for _, par in ipairs({0, 1}) do
        C.setup{ x = 600, y = TOP, sword = sw }
        local lv, jt
        local r = C.trace(400, function(t, p)
          if not lv and p.col % 2 == 0 then lv = t end
          if not jt then
            local k = tonumber(mode:match("c(%d)")); local X = tonumber(mode:match("g(%d+)"))
            if k and lv and t == lv + k then jt = t; return "right+jump" end
            if X and p.x >= 848 - X then jt = t; return "right+jump" end
            return "right" end
          if t > jt + m and (t + par) % 2 == 0 then return "right+jump" end
          return "right" end, function(t, p) return lv and t > lv + 2 and p.col % 2 == 1 end)
        local fin = r[#r]
        s[#s+1] = (fin.col % 2 == 1 and fin.x > 928 and fin.y < TOP + 1) and "Y" or "."
      end
    end
    rows[#rows+1] = mode .. ":" .. table.concat(s)
  end
  note((sw and "armed" or "unarmed") .. " (m0..20 step 2, each with two mash parities) " .. table.concat(rows, " "))
end

sec("E6 armed chimney out of a 1-wide pit after a neutral fall of k ticks")
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 3, 32, 11, true); C.box(20, 3, 20, 10, false) end
local function chimney(Lface)
  local wjc, lastside, atk = 0, nil, -100
  return function(t, p)
    if p.wj > wjc and p.st == "jump" and p.col % 2 == 0 then lastside = p.vx > 0 and "L" or "R"; if lastside == "L" then atk = t + 1 end end
    wjc = p.wj
    if t == atk then return "attack+left" end
    if p.st == "jump" then
      local b = (lastside == "L" and t > atk) and "right" or "left"
      if lastside == "R" then b = "left" end
      local nearL = p.x - Lface <= 6
      if (nearL and (lastside ~= "R" or p.x - Lface <= 1)) or (not nearL and lastside ~= "R") then if t % 2 == 0 then b = b .. "+jump" end end
      return b end
    return "left" end
end
do local out = {}
  for k = 0, 40, 4 do
    C.setup{ x = 842, y = TOP, sword = true }
    local lv, f
    local r = C.trace(900, function(t, p)
      if not lv and p.col % 2 == 0 then lv = t end
      if not lv then return "right" end
      if t < lv + k then return "" end
      f = f or chimney(848)
      return f(t, p) end, function(t, p) return lv and t > lv + 2 and p.col % 2 == 1 end)
    local fin = r[#r]
    out[#out+1] = ("k%d(d%.0f):%s"):format(k, lv and r[math.min(#r, lv + k)].y - TOP or -1, (fin.col % 2 == 1 and fin.y < TOP + 1) and tostring(#r - lv) or ("floor" .. ("%.0f"):format(fin.y)))
  end
  note(table.concat(out, " "))
end

sec("E7 tunnel exit jump (1-tile tunnel x 848..976, floor row 9): jump at X, landing tick and x; ticks to x 1040")
C.BUILD = function() flat(); C.box(20, 2, 27, 7, true) end
for _, sw in ipairs({false, true}) do
  local out = {}
  for X = 940, 984, 4 do
    C.setup{ x = 560, y = C.FLOOR, sword = sw }
    local jt
    local r = C.trace(320, function(t, p) if not jt and p.x >= X then jt = t; return "right+jump" end; return "right" end)
    local ld = C.land(r, jt)
    local mn = C.minmax(r, "y", jt)
    out[#out+1] = ("X%d:L%s apex %.1f t1040 %s"):format(X, tostring(ld and ld - jt), C.FLOOR - mn, tostring((C.run_to(r, 1040))))
  end
  note((sw and "armed " or "unarmed ") .. table.concat(out, " | "))
end
end
