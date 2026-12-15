-- b2: launch vectors per performer state and aim; flight physics; trajectories (map sky: floor y=160, wall x<544)
local T, F
local X0 = 600

-- aim specs: return extra segments given release tick R (= press + 15)
local AIMS = {
  { "N", function(P) return {} end },
  { "U", function(P) return { {P, P + 14, "up"} } end },
  { "U1", function(P) return { {P + 14, P + 14, "up"} } end },
  { "U2", function(P) return { {P + 13, P + 14, "up"} } end },
  { "U3", function(P) return { {P + 12, P + 14, "up"} } end },
  { "U4", function(P) return { {P + 11, P + 14, "up"} } end },
  { "D", function(P) return { {P, P + 14, "down"} } end },
  { "D1", function(P) return { {P + 14, P + 14, "down"} } end },
  { "D2", function(P) return { {P + 13, P + 14, "down"} } end },
  { "D3", function(P) return { {P + 12, P + 14, "down"} } end },
  { "D4", function(P) return { {P + 11, P + 14, "down"} } end },
}

-- performer states: name, setup options, base segments(P), press tick P, prefn (optional, run before)
local function states()
  local S = {}
  S[#S + 1] = { "stand", {}, function(P) return { {P - 1, P + 40, "right"} } end, 12 }
  for _, r in ipairs({ 1, 3, 6, 10, 20, 40 }) do
    S[#S + 1] = { "run" .. r, {}, function(P) return { {1, P + 40, "right"} } end, r + 1 }
  end
  S[#S + 1] = { "back20", { x = 760 }, function(P) return { {1, P - 1, "left"}, {P, P + 40, "right"} } end, 21 }
  S[#S + 1] = { "back20held", { x = 760 }, function(P) return { {1, P - 1, "left"}, {P, P, "right"}, {P + 1, P + 40, "left"} } end, 21 }
  for _, j in ipairs({ 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 21, 22, 24, 28, 32, 35, 36 }) do
    S[#S + 1] = { "sjump" .. j, {}, function(P) return { {1, 1, "jump"} } end, j }
  end
  for _, j in ipairs({ 1, 2, 4, 8, 12, 16, 20, 24, 28, 32, 35 }) do
    S[#S + 1] = { "rjump" .. j, {}, function(P) return { {1, P + 40, "right"}, {31, 31, "jump"} } end, 30 + j }
  end
  for _, j in ipairs({ 2, 8, 16, 24 }) do
    S[#S + 1] = { "rjump-noR" .. j, {}, function(P) return { {1, 31, "right"}, {31, 31, "jump"} } end, 30 + j }
  end
  for _, k in ipairs({ 1, 5, 10, 20, 30 }) do
    S[#S + 1] = { "fall" .. k, { fall = true }, function(P) return {} end, k }
  end
  for _, k in ipairs({ 1, 10, 30 }) do
    S[#S + 1] = { "cling" .. k, { cling = true }, function(P) return { {1, 400, "left"} } end, k }
  end
  for _, k in ipairs({ 1, 3, 6, 10 }) do
    S[#S + 1] = { "slide" .. k, { slide = true }, function(P) return { {1, P + 40, "right+down"} } end, k }
  end
  S[#S + 1] = { "duck", { duck = true }, function(P) return { {1, P + 40, "right+down"} } end, 10 }
  for _, d in ipairs({ -1, 0, 1, 2 }) do
    S[#S + 1] = { "land" .. d, {}, function(P) return { {1, 1, "jump"}, {30, P + 40, "right"} } end, 37 + d }
  end
  return S
end

local function prep(lab, st)
  local o = st[2]
  T.setup(lab, { x = o.x or X0, ox = 1040, of = -1 })
  if o.fall then
    lab.place(0, { x = X0, y = 60, vy = 0, facing = 1 })
  elseif o.cling then
    lab.place(0, { x = 560, facing = -1 })
    lab.run(3, nil, nil, { log = false })
    -- jump left into the wall and hold left until clinging (0x88 != 0)
    local n = lab.run(80, { {1, 1, "jump"}, {1, 80, "left"} }, nil, { log = false, stop = function(t, lab)
      return lab.peek(0, 0x88, "u8") ~= 0 and lab.p(0).vy >= -0.01 and t > 5 end })
  elseif o.slide then
    lab.run(30, "right", nil, { log = false })
    lab.run(1, "right+down+jump", nil, { log = false })
  elseif o.duck then
    lab.run(2, "down", nil, { log = false })
    lab.run(1, "down+jump", nil, { log = false })
    lab.run(6, "down", nil, { log = false })
  end
end

local function launch(lab, st, aim)
  prep(lab, st)
  local P = st[4]
  local segs = st[3](P)
  segs[#segs + 1] = { P, P + 20, "attack" }
  for _, s in ipairs(aim[2](P)) do segs[#segs + 1] = s end
  local w = T.watch(lab, 0)
  local pstate
  lab.run(P + 45, segs, nil, { log = false, stop = function(t) return w.trace[2] ~= nil end, each = T.chain(w.each, function(t, lab)
    T.god(lab, 1); if t == P then local p = lab.p(0); pstate = F("st%d %s vx%.2f vy%.2f", p.state, p.grounded and "g" or "a", p.vx, p.vy) end
  end) })
  return w, pstate, P
end

return function(lab)
  T = lab.include("tl"); F = T.F
  -- A: launch vectors
  for _, st in ipairs(states()) do
    local cells = {}
    local info
    for _, aim in ipairs(AIMS) do
      local w, ps, P = launch(lab, st, aim)
      if w.ptr then
        local s = w.trace[1]
        cells[#cells + 1] = F("%s:%d(%.2f,%.2f)@(%.1f,%.1f)", aim[1], w.t0 - P, s.vx, s.vy, s.x - w.p.x, s.y - w.p.y)
        if aim[1] == "N" then info = F("pl v(%.3f,%.3f) %s | press: %s", w.p.vx, w.p.vy, w.p.gnd and "g" or "a", ps or "?") end
      else
        cells[#cells + 1] = aim[1] .. ":none(" .. w.seqs() .. ")"
        if aim[1] == "N" then info = "press: " .. tostring(ps) end
      end
    end
    lab.note(F("A %s | %s", st[1], info or ""))
    lab.note("   " .. table.concat(cells, " "))
  end
  -- B: flight physics from a standing neutral and up throw: per-tick velocity deltas
  for _, aim in ipairs({ AIMS[1], AIMS[2] }) do
    local st = states()[1]
    prep(lab, st)
    local P = st[4]
    local segs = st[3](P); segs[#segs + 1] = { P, P + 20, "attack" }
    for _, s in ipairs(aim[2](P)) do segs[#segs + 1] = s end
    local w = T.watch(lab, 0)
    lab.run(400, segs, nil, { log = false, each = T.chain(w.each, function() T.god(lab, 1) end) })
    local parts = {}
    for k = 1, math.min(#w.trace, 400) do
      local s, q = w.trace[k], w.trace[k - 1]
      if k <= 6 or (q and (math.abs(s.vx - q.vx) > 1e-4 or math.abs(s.vy - q.vy - 0.075) > 1e-3)) then
        parts[#parts + 1] = F("[%d %.2f,%.2f v%.3f,%.3f lie%d cd%d]", s.t - w.t0, s.x - w.p.x, s.y - w.p.y, s.vx, s.vy, s.lie, s.cd)
      end
      if #parts > 40 then break end
    end
    lab.note(F("B %s flight: %s", aim[1], w.summary()))
    lab.note("   " .. table.concat(parts, " "))
  end
end
