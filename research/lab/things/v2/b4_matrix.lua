-- b4: real throws against real targets, distance sweep (ENV=flat). Outcome per cell.
local T, F

local function aimseg(P, a)
  if a == "N" then return nil end
  local d = a:sub(1, 1) == "U" and "up" or "down"
  local n = tonumber(a:sub(2)) or 5
  return { P + 15 - n, P + 14, d }
end
-- throws: name, press tick, base segments
local THROWS = {
  { "sN", 12, "N", function(P) return { {P - 1, P + 20, "right"} } end },
  { "sU1", 12, "U1", function(P) return { {P - 1, P + 20, "right"} } end },
  { "sU2", 12, "U2", function(P) return { {P - 1, P + 20, "right"} } end },
  { "sU", 12, "U", function(P) return { {P - 1, P + 20, "right"} } end },
  { "sD1", 12, "D1", function(P) return { {P - 1, P + 20, "right"} } end },
  { "sD2", 12, "D2", function(P) return { {P - 1, P + 20, "right"} } end },
  { "sD", 12, "D", function(P) return { {P - 1, P + 20, "right"} } end },
  { "rN", 21, "N", function(P) return { {1, P + 20, "right"} } end },
  { "j2N", 2, "N", function(P) return { {1, 1, "jump"} } end },
  { "j10N", 10, "N", function(P) return { {1, 1, "jump"} } end },
  { "j18N", 18, "N", function(P) return { {1, 1, "jump"} } end },
  { "j10D", 10, "D", function(P) return { {1, 1, "jump"} } end },
  { "j10U", 10, "U", function(P) return { {1, 1, "jump"} } end },
}
local TARGETS = {
  { "mid", {}, nil },
  { "up", {}, "up" },
  { "down", {}, "down" },
  { "away", { face = 1 }, nil },
  { "unarmed", { unarmed = true }, nil },
  { "duck", {}, "down", function(t) if t == 3 then return "down+jump" elseif t > 1 then return "down" end end },
  { "toward", {}, "left" },
  { "fleeing", {}, "right" },
}
local DIST = { 12, 24, 40, 57, 70, 90, 120, 150, 200, 250, 300, 400 }

local function trial(lab, who, th, tg, d)
  local oth = 1 - who
  lab.reset()
  local x0 = who == 0 and 560 or 1024
  local f = who == 0 and 1 or -1
  lab.place(who, { x = x0, facing = f, sword = true })
  lab.place(oth, { x = x0 + f * d, facing = (tg[2].face == 1) and f or -f, sword = not tg[2].unarmed })
  T.clear_swords(lab)
  local pre = tg[4] or (type(tg[3]) == "string" and tg[3] ~= "left" and tg[3] ~= "right" and tg[3]) or nil
  if who == 1 then pre = T.mirror(pre) end
  lab.run(20, nil, nil, { log = false })
  if pre then
    local i0 = who == 1 and pre or nil
    local i1 = who == 0 and pre or nil
    lab.run(20, i0, i1, { log = false })
  end
  local P = th[2]
  local segs = th[4](P)
  segs[#segs + 1] = { P, P + 19, "attack" }
  local a = aimseg(P, th[3]); if a then segs[#segs + 1] = a end
  local tin = tg[3]
  if tg[4] then tin = "down" end
  if who == 1 then segs = T.mirror(segs); tin = T.mirror(tin) end
  local w = T.watch(lab, who)
  local blocked, sp
  local n = lab.run(260, who == 0 and segs or tin, who == 1 and segs or tin, { log = false, each = T.chain(w.each, function(t, lab)
    if w.ptr and not blocked and w.trace[#w.trace] then
      local s = w.trace[#w.trace]
      if s.vx * f < 0 and not sp then
        -- reversal: blocked if near the target, else a wall/floor
        local q = lab.p(oth)
        if math.abs(s.x - q.x) < 16 then blocked = t else sp = t end
      end
    end
  end), stop = function(t) return (w.deaths[0] or w.deaths[1]) and t > (math.max(w.deaths[0] or 0, w.deaths[1] or 0) + 2) end })
  local c
  if w.deaths[oth] and w.ptr and w.deaths[oth] >= w.t0 then c = "K" .. (w.deaths[oth] - P)
  elseif w.deaths[oth] then c = "S" .. (w.deaths[oth] - P)
  elseif not w.ptr then c = "-"
  elseif blocked then c = "B"
  else c = "." end
  if w.deaths[who] then c = c .. "X" .. (w.deaths[who] - P) end
  return c
end

local function names(l) local o = {} for k, v in ipairs(l) do o[k] = v[1] end return o end
return function(lab)
  T = lab.include("tl"); F = T.F
  for _, tg in ipairs(TARGETS) do
    lab.table(F("M target=%s: rows throw, cols distance; K<t>=killed t ticks after press, B=blocked, .=survived, -=no throw, S=killed without thrown sword, X<t>=thrower died", tg[1]),
      names(THROWS), DIST, function(_, d, r) return trial(lab, 0, THROWS[r], tg, d) end, { corner = "throw" })
  end
  -- p1 as thrower (mirror) for a subset
  for _, k in ipairs({ 1, 5 }) do
    local tg = TARGETS[k]
    local sub = { THROWS[1], THROWS[8], THROWS[10], THROWS[4] }
    lab.table(F("M1 p1 throws, target=%s", tg[1]), names(sub), DIST,
      function(_, d, r) return trial(lab, 1, sub[r], tg, d) end, { corner = "throw" })
  end
end
