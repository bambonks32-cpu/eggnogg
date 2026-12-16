-- Route executor and greedy timing search.
-- A route is { base = "right", steps = { step, ... } }. Steps fire in order; step i is armed only
-- after step i-1 fired. A step fires when its trigger holds:
--   d = n            n ticks after the previous step fired (the run's tick 0 for step 1)
--   x = X            P0's x >= X (or <= X when dir = -1)
--   cross = k, d = n n ticks after the k-th room crossing of this run
--   land = true, d = n   n ticks after the first landing after the previous step fired
-- When it fires it holds `b` for `n` ticks (default 1) instead of the base buttons, and may change
-- the base with `base = "..."`. `hold` (buttons) is ORed into the base from then on.
local R = {}

function R.new(route)
  local ex = { route = route, idx = 1, prev_t = 0, over = nil, rem = 0, base = route.base or "right",
    fired = {}, landed_after = nil, was_gnd = true }
  return ex
end

function R.copy(ex)
  local c = {}
  for k, v in pairs(ex) do c[k] = v end
  c.fired = {}
  for k, v in pairs(ex.fired) do c.fired[k] = v end
  return c
end

-- the per-tick policy; st is C.play's state (st.cross holds crossing ticks)
function R.policy(ex)
  return function(t, lab, st)
    local p = lab.p(0)
    -- landing detection (for land triggers)
    if p.grounded and not ex.was_gnd and not ex.landed_after then ex.landed_after = t end
    ex.was_gnd = p.grounded
    local steps = ex.route.steps
    while ex.idx <= #steps do
      local s = steps[ex.idx]
      local ok = false
      if s.x then ok = (s.dir or 1) * (p.x - s.x) >= 0
      elseif s.cross then local c = st.cross[s.cross]; ok = c ~= nil and t >= c + (s.d or 0)
      elseif s.land then ok = ex.landed_after ~= nil and t >= ex.landed_after + (s.d or 0)
      else ok = t >= ex.prev_t + (s.d or 0) end
      if s.when and ok then ok = s.when(t, lab, st, ex) end
      if not ok then break end
      ex.fired[ex.idx] = t
      ex.fired_x = ex.fired_x or {}
      ex.fired_x[ex.idx] = p.x
      ex.prev_t = t
      ex.landed_after = nil
      ex.was_gnd = p.grounded
      if s.base then ex.base = s.base end
      if s.b then ex.over = s.b; ex.rem = s.n or 1 end
      ex.idx = ex.idx + 1
    end
    local b
    if ex.rem > 0 then b = ex.over; ex.rem = ex.rem - 1 else b = ex.base end
    return b
  end
end

-- Run a route from the start state. opts: as C.play, plus setup(lab) before playing.
function R.play(lab, route, opp, opts)
  local C = lab.include("common")
  local ex = R.new(route)
  local st = C.play(lab, R.policy(ex), opp, opts)
  st.ex = ex
  return st
end

-- Full run from the start. spec: { seed, cpu, setup(lab), each(T, lab, st), max }
function R.run(lab, route, spec)
  local C = lab.include("common")
  C.start(lab, { seed = spec.seed, cpu = spec.cpu })
  if spec.setup then spec.setup(lab) end
  local ex = R.new(route)
  local st = C.play(lab, R.policy(ex), spec.opp, { max = spec.max or 4000, each = spec.each, stop = spec.stop })
  st.ex = ex
  return st
end

local function score(st)
  if st.t_end and #st.d0 == 0 then return st.t_end end
  if st.t_end then return st.t_end + 100000 end
  return 1000000 - (st.progress or 0)
end
R.score = score

-- Greedy search: for each step with a `sweep = {field, lo, hi}` the field is set to every value in
-- turn and the whole rest of the run is played from a save state taken just before the step can fire;
-- the best value is kept. passes = number of sweeps over all steps. Returns the best score.
function R.search(lab, route, spec, passes, log)
  local C = lab.include("common")
  local best = nil
  for pass = 1, passes or 1 do
    for i, s in ipairs(route.steps) do
      if s.sweep then
        -- play up to the moment step i is armed
        C.start(lab, { seed = spec.seed, cpu = spec.cpu })
        if spec.setup then spec.setup(lab) end
        local ex = R.new(route)
        local snap
        if i == 1 then snap = { blob = lab.save(), ex = R.copy(ex), st = { cross = {}, rooms = {}, d0 = {}, d1 = {}, room0 = lab.active_room() }, T = 0 } end
        local st = snap or C.play(lab, R.policy(ex), spec.opp, { max = spec.max or 4000, each = function(T, lab, st)
            if spec.each then spec.each(T, lab, st) end
          end, stop = function(T, lab, st)
            if ex.idx >= i then if ex.idx > i and log then log("search: step " .. i .. " fired with its predecessor") end
              snap = { blob = lab.save(), ex = R.copy(ex), st = C.copy_st(st), T = T } return true end
            return spec.stop and spec.stop(T, lab, st)
          end })
        if not snap then if log then log(("search: step %d never armed"):format(i)) end break end
        local field, lo, hi = s.sweep[1], s.sweep[2], s.sweep[3]
        local keep, bestv, bests = s[field], nil, nil
        local res = {}
        for v = lo, hi, s.sweep[4] or 1 do
          lab.load(snap.blob)
          s[field] = v
          local ex2 = R.copy(snap.ex)
          local st2 = C.copy_st(snap.st)
          st2 = C.play(lab, R.policy(ex2), spec.opp, { t0 = snap.T, st = st2, max = (spec.max or 4000) - snap.T,
            each = spec.each, stop = spec.stop })
          local sc = score(st2)
          res[#res + 1] = v .. ":" .. (sc < 100000 and sc or (sc >= 1000000 and "x" or "d"))
          if not bests or sc < bests then bests, bestv = sc, v end
        end
        s[field] = bests and bests < 100000 and bestv or keep
        best = bests
        if log then log(("search pass %d step %d (%s) %s -> %s = %s  [%s]"):format(pass, i, s.name or "", field,
          tostring(keep), tostring(s[field]), tostring(bests), table.concat(res, " "))) end
      end
    end
  end
  return best
end

-- One line per step: name, fire tick, x at firing.
function R.describe(st, route)
  local parts = {}
  for i, s in ipairs(route.steps) do
    local t = st.ex.fired[i]
    parts[#parts + 1] = ("%s@%s(x%s)"):format(s.name or ("s" .. i), tostring(t),
      st.ex.fired_x and st.ex.fired_x[i] and ("%.0f"):format(st.ex.fired_x[i]) or "-")
  end
  return table.concat(parts, " ")
end

-- Values of the swept fields, to paste back into a route.
function R.values(route)
  local parts = {}
  for i, s in ipairs(route.steps) do
    if s.sweep then parts[#parts + 1] = ("%s.%s=%s"):format(s.name or ("s" .. i), s.sweep[1], tostring(s[s.sweep[1]])) end
  end
  return table.concat(parts, " ")
end

return R
