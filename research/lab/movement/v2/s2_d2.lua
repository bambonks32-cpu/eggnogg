-- s2_d2: pit recovery with a neutral fall, wide-pit far-wall crossing search, floating platform recovery
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
local TOP = 47.85
local PC = 20
local LIP = C.tx(PC)
math.randomseed(777)
local function geo(w, d) return function()
  C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 3, 32, 11, true)
  C.box(PC, 3, PC + w - 1, 2 + (d or 8), false) end end
local function mash(dir) return function(t, p) return (t % 2 == 0) and (dir .. "+jump") or dir end end

sec("D4 deepest start per pit width: placed in the pit at depth D below the lip, falling (vy of a walk-off fall), random policy search")
for _, w in ipairs({1, 2, 3, 4}) do
  C.BUILD = geo(w, 8)
  local res = {}
  for _, D in ipairs({8, 16, 24, 32, 40, 48, 56, 64}) do
    local nok, best = 0, nil
    for trial = 1, 120 do
      local x0 = LIP + 0.5 + math.random() * (16 * w - 1)
      local prm = { v = {}, side = {}, a = {} }
      for i = 1, 3 do prm.v[i] = ({-3, -1.5, -1, -0.5, 0, 0.5, 1, 1.5, 2, 3})[math.random(10)]; prm.side[i] = math.random(2); prm.a[i] = ({0, 2, 4, 8, 12})[math.random(5)] end
      prm.side[0] = math.random(2)
      C.setup{ x = x0, y = TOP + D, vy = math.min(3.15, math.sqrt(0.3 * D)), sword = false, settle = 0 }
      local nwj, lw = 0, -100
      local r = C.trace(300, function(t, p)
        if p.wj > nwj then nwj = p.wj; lw = t end
        local i = nwj + 1
        local tgt = (i <= 3) and prm.side[i] or prm.side[0]
        local hold = tgt == 1 and "left" or "right"
        if nwj > 0 and t < lw + (prm.a[nwj] or 0) then hold = (hold == "left") and "right" or "left" end
        local face = tgt == 1 and LIP or LIP + 16 * w
        local near = math.abs(p.x - face) <= 6
        if i <= 3 and near and p.vy >= prm.v[i] and t % 2 == 0 then return hold .. "+jump" end
        return hold end, function(t, p) return t > 1 and p.col % 2 == 1 end)
      local fin = r[#r]
      if fin.col % 2 == 1 and fin.y < TOP + 1 then nok = nok + 1; if not best or #r < best then best = #r end end
    end
    res[#res+1] = ("D%d:%d/120(%s)"):format(D, nok, tostring(best))
  end
  note(("w%d: %s"):format(w, table.concat(res, " ")))
end

-- D3 wide pits: random search of far-wall routes. Params: takeoff (coyote k or ground jump X px before the lip), then hold right;
-- wall jump i fires when touching the far wall (x >= FAR-6) and vy >= v[i]; after each wall jump hold left a[i] ticks then right.
sec("D3 random search: cross pits of width 5..7 via the far wall (depth 8)")
local function pick(t) return t[math.random(#t)] end
for _, w in ipairs({5, 6, 7}) do
  C.BUILD = geo(w, 8)
  local FAR = LIP + 16 * w
  for _, sw in ipairs({false, true}) do
    local nok, best, bestp, tried = 0, 1e9, nil, 0
    local mind = 1e9
    for trial = 1, (w == 5 and 300 or 700) do
      local prm = { mode = pick({"coy", "gnd"}), k = math.random(0, 5), X = math.random(0, 30), v = {}, a = {}, early = math.random() < 0.3 }
      for i = 1, 3 do prm.v[i] = pick({-3, -1.5, -1, -0.5, 0, 0.5, 1, 1.5, 2, 3}); prm.a[i] = pick({0, 0, 2, 4, 6, 8, 10, 14}) end
      C.setup{ x = 600, y = TOP, sword = sw }
      local lv, jt, nwj, lastwj = nil, nil, 0, -100
      tried = tried + 1
      local r = C.trace(400, function(t, p)
        if not lv and p.col % 2 == 0 then lv = t end
        if not jt then
          if prm.mode == "gnd" and p.x >= LIP - prm.X then jt = t; return "right+jump" end
          if prm.mode == "coy" and lv and t == lv + prm.k then jt = t; return "right+jump" end
          return "right"
        end
        if p.wj > nwj then nwj = p.wj; lastwj = t end
        local d = (nwj > 0 and t < lastwj + (prm.a[nwj] or 0)) and "left" or "right"
        local i = nwj + 1
        if i <= 3 and p.x >= FAR - 6 and p.vy >= (prm.v[i] or 9) and (t % 2 == 0) then return d .. "+jump" end
        return d end, function(t, p) return lv and t > lv + 2 and p.col % 2 == 1 end)
      local fin = r[#r]
      local mny = C.minmax(r, "y", lv or 1)
      if fin.col % 2 == 1 and fin.y < TOP + 1 and fin.x > FAR then
        nok = nok + 1
        if #r < best then best = #r; bestp = prm end
      end
      local miss = select(1, C.minmax(r, "y")) -- unused
    end
    local ps = bestp and ("%s k%d X%d v=%.1f,%.1f,%.1f a=%d,%d,%d"):format(bestp.mode, bestp.k, bestp.X, bestp.v[1], bestp.v[2], bestp.v[3], bestp.a[1], bestp.a[2], bestp.a[3]) or "-"
    note(("w%d %s: %d/%d crossed, best %s ticks from start (%s)"):format(w, sw and "armed" or "unarmed", nok, tried, best < 1e9 and best or "-", ps))
  end
end

sec("C3n floating 1-tile platform (x 784..800, top 95.85): walk off right from 796, recovery by coyote jump back: press at leave+k holding left n ticks then neutral")
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true); C.box(16, 6, 16, 6, true) end
for _, sw in ipairs({false}) do
  local rows = {}
  for k = 0, 5 do
    local s = {}
    for n = 0, 30, 2 do
      C.setup{ x = 796, y = 95.85, sword = sw }
      local lv
      local r = C.trace(120, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv then return "right" end
        if t == lv + k then return "left+jump" end; if t > lv + k and t <= lv + k + n then return "left" end; return "" end,
        function(t, p) return lv and t > lv + 1 and p.col % 2 == 1 end)
      local fin = r[#r]
      s[#s+1] = (fin.col % 2 == 1 and fin.y < 96.5) and "Y" or "."
    end
    note(("k%d n0..30 step2: %s"):format(k, table.concat(s)))
  end
  -- face recovery: hold left from leave+k (cling on the 16 px face?), mash jump with toward held, then hold left after wj for a ticks
  local s2 = {}
  for k = 6, 20, 2 do
    for _, a in ipairs({0, 4, 8, 12}) do
      C.setup{ x = 796, y = 95.85, sword = sw }
      local lv, lw, nwj = nil, nil, 0
      local hang = false
      local r = C.trace(200, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv then return "right" end
        if t < lv + k then return "" end
        if p.col >= 8 and math.abs(p.vy) < 0.01 then hang = true end
        if p.wj > nwj then nwj = p.wj; lw = t end
        if lw and t < lw + a then return "right" end
        return (t % 2 == 0) and "left+jump" or "left" end, function(t, p) return lv and t > lv + 1 and p.col % 2 == 1 end)
      local fin = r[#r]
      s2[#s2+1] = ("k%d/a%d:%s%s"):format(k, a, (fin.col % 2 == 1 and fin.y < 96.5) and "Y" or ".", hang and "h" or "")
    end
  end
  note("face recovery (h = hung on the face): " .. table.concat(s2, " "))
end
end
