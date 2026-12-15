-- b5: wall / ceiling / floor bounces, self-kills, ricochet kills from behind (map box: walls x<544 and x>=1040, ceiling y<32, floor 144)
local T, F
local WALL = 1040

local function aimseg(P, a)
  if a == "N" then return nil end
  local d = a:sub(1, 1) == "U" and "up" or "down"
  local n = tonumber(a:sub(2)) or 5
  return { P + 15 - n, P + 14, d }
end
local THROWS = {
  { "sN", 12, "N", "s" }, { "sU1", 12, "U1", "s" }, { "sU2", 12, "U2", "s" }, { "sU3", 12, "U3", "s" }, { "sU", 12, "U", "s" },
  { "sD1", 12, "D1", "s" }, { "sD2", 12, "D2", "s" }, { "sD", 12, "D", "s" },
  { "rN", 21, "N", "r" }, { "j2N", 2, "N", "j" }, { "j18N", 18, "N", "j" }, { "j10D", 10, "D", "j" }, { "j2U", 2, "U", "j" },
}
local function names(l) local o = {} for k, v in ipairs(l) do o[k] = v[1] end return o end
local function segs_for(th)
  local P = th[2]
  local s
  if th[4] == "s" then s = { {P - 1, P + 14, "right"} }
  elseif th[4] == "r" then s = { {1, P + 14, "right"} }
  else s = { {1, 1, "jump"} } end
  s[#s + 1] = { P, P + 19, "attack" }
  local a = aimseg(P, th[3]); if a then s[#s + 1] = a end
  return s, P
end

-- thrower p0 at x facing right; after the throw input `after` (function of t relative to press) ; target p1 options
local function trial(lab, th, x, o)
  o = o or {}
  lab.reset()
  lab.place(0, { x = x, facing = 1, sword = true })
  lab.place(1, { x = o.tx or 600, facing = o.tf or 1, sword = o.tsword ~= false })
  if not o.tx then lab.place(1, { x = 560, facing = 1 }) end
  T.clear_swords(lab)
  lab.run(10, nil, nil, { log = false, each = function() if not o.tx then T.god(lab, 1) end end })
  local s, P = segs_for(th)
  local in0 = s
  if o.after then
    in0 = function(t) local b = o.after(t - P) if b then return b end
      local m = {} for _, g in ipairs(s) do if t >= g[1] and t <= g[2] then m[#m + 1] = g[3] end end
      return table.concat(m, "+") end
  end
  local w = T.watch(lab, 0)
  local hits = {}
  local lastvx
  lab.run(o.n or 300, in0, o.tin, { log = false, each = T.chain(w.each, function(t, lab)
    if not o.tx then T.god(lab, 1) end
    local tr = w.trace[#w.trace]
    if tr and #w.trace >= 2 then
      local q = w.trace[#w.trace - 1]
      if q.vx > 0 and tr.vx < 0 then hits[#hits + 1] = F("W+%d@%.0f,%.0f", t - P, tr.x, tr.y - 143.85) end
      if q.vy < 0 and tr.vy >= 0 and tr.y < 60 then hits[#hits + 1] = F("C+%d@%.0f", t - P, tr.x) end
    end
  end), stop = function(t) return (w.deaths[0] or w.deaths[1]) and t > math.max(w.deaths[0] or 0, w.deaths[1] or 0) + 3 end })
  return w, P, hits
end

return function(lab)
  T = lab.include("tl"); F = T.F
  -- W1 self ricochet: thrower at distance d from the right wall, stays idle after the throw
  local D = { 12, 20, 30, 50, 80, 120, 160, 200, 250, 300, 400 }
  lab.table("W1 self-ricochet: thrower idle after the throw; cell = tick (from press) the thrower dies (X) or '.'; first wall hit tick",
    names(THROWS), D, function(_, d, r)
      local w, P, hits = trial(lab, THROWS[r], WALL - d)
      return (w.deaths[0] and ("X" .. (w.deaths[0] - P)) or ".") .. (hits[1] and ("/" .. hits[1]:match("^(%a%+%d+)")) or "")
    end, { corner = "throw" })
  -- W1d details for neutral standing
  for _, d in ipairs({ 30, 80, 160 }) do
    local w, P, hits = trial(lab, THROWS[1], WALL - d)
    lab.note(F("W1d sN d=%d: %s | hits %s", d, w.summary(), table.concat(hits, " ")))
  end
  -- W2 what the thrower does when its sword comes back (d = 80, sN): turn away, duck, jump at tick k, walk away
  local acts = {
    { "idle", nil },
    { "turn-away (left from +16)", function(t) if t >= 16 then return "left" end end },
    { "duck (down+jump at +16, hold down)", function(t) if t == 16 then return "down+jump" elseif t > 16 then return "down" end end },
    { "back-run (left from +16 hold)", function(t) if t >= 16 then return "left" end end },
  }
  for _, a in ipairs(acts) do
    for _, d in ipairs({ 30, 80, 160 }) do
      local w, P = trial(lab, THROWS[1], WALL - d, { after = a[2] })
      lab.note(F("W2 d=%d %s: %s", d, a[1], w.summary()))
    end
  end
  -- W2j self catch from a wall rebound: jump at press+k, d = 30..160, holding nothing / toward the wall
  for _, hold in ipairs({ "", "right", "left" }) do
    lab.table(F("W2j self-catch of the rebound: jump at press+k (hold '%s' from +16); C=caught (tick), X=died, .=neither", hold),
      { 30, 50, 80, 120, 160 }, { 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 60, 64, 70, 76, 84, 92, 100 }, function(d, k)
        local w, P = trial(lab, THROWS[1], WALL - d, { after = function(t)
          if t == k then return "jump" .. (hold ~= "" and ("+" .. hold) or "") end
          if t > 15 and hold ~= "" then return hold end end })
        local caught
        if lab.p(0).sword and not lab.p(0).dead then caught = w.gone end
        if w.deaths[0] then return "X" .. (w.deaths[0] - P) end
        if caught then return "C" .. (caught - P) end
        return "."
      end, { corner = "d" })
  end
  -- W3 ricochet from behind: target guarding (mid / up / down) g px in front of the right wall, facing the thrower
  for _, guard in ipairs({ "mid", "up", "down" }) do
    local tin = guard ~= "mid" and guard or nil
    lab.table(F("W3 target %s guard, g px from the wall, thrower 200 px away: cell = K<tick>f (front) / K<tick>b (back) / B / .", guard),
      names(THROWS), { 8, 16, 24, 32, 48, 64 }, function(_, g, r)
        local tx = WALL - g
        local w, P = trial(lab, THROWS[r], tx - 200, { tx = tx, tf = -1, tin = tin })
        if w.deaths[1] then
          local s = w.trace[#w.trace]
          -- direction of the sword when it killed: look at the trace entry at death tick
          local dir = "?"
          for _, e in ipairs(w.trace) do if e.t == w.deaths[1] or e.t == w.deaths[1] - 1 then dir = e.vx < 0 and "b" or "f" end end
          return "K" .. (w.deaths[1] - P) .. dir .. (w.deaths[0] and "X" or "")
        end
        return w.deaths[0] and "X" or "."
      end, { corner = "throw" })
  end
  -- W5 ceiling: up throw bounce details
  for _, th in ipairs({ THROWS[5], THROWS[3], THROWS[13] }) do
    local w, P, hits = trial(lab, th, 560)
    lab.note(F("W5 %s from x=560: %s | hits %s", th[1], w.summary(), table.concat(hits, " ")))
    local parts = {}
    for k = 2, #w.trace do
      local a, b = w.trace[k - 1], w.trace[k]
      if (a.vy < 0 and b.vy >= 0 and b.y < 60) or (a.vy > 0 and b.vy <= 0) or (a.vx * b.vx < 0) then
        parts[#parts + 1] = F("[+%d %.0f,%.0f v%.2f,%.2f -> %.2f,%.2f]", b.t - P, b.x, b.y, a.vx, a.vy, b.vx, b.vy)
      end
    end
    lab.note("   bounces " .. table.concat(parts, " "))
  end
end
