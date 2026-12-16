-- Generic route planner.
-- A plan is a list of groups { t = start tick, name = action name, parts = { {dt, buttons, n}, ... } };
-- outside every group the base buttons ("right") are held. Later groups override earlier ones.
-- P.build: greedy insertion at the first failure (stall or death); P.refine: shift / suffix-shift /
-- delete each group and keep what lowers the end tick.
local P = {}

function P.buttons(plan, T, base)
  for i = #plan, 1, -1 do
    local g = plan[i]
    if T >= g.t then
      for j = #g.parts, 1, -1 do
        local p = g.parts[j]
        local a = g.t + p[1]
        if T >= a and T < a + (p[3] or 1) then return p[2] end
      end
    end
  end
  return base or "right"
end

local function sorted(plan)
  table.sort(plan, function(a, b) return a.t < b.t end)
  return plan
end
P.sorted = sorted
local function clone(plan)
  local c = {}
  for i, g in ipairs(plan) do c[i] = { t = g.t, name = g.name, parts = g.parts } end
  return c
end
P.clone = clone

-- spec: { seed, cpu, setup(lab), each(T, lab, st), opp, max, base, stuck, dir }
-- Plays the plan from `from` ({blob, st, T}) or from the start; stops at the end, P0 death, a stall
-- (no new best x for spec.stuck ticks) or tick `to`. ring: per-tick save states (ring.every, ring.keep).
function P.sim(lab, plan, spec, from, to, ring)
  local C = lab.include("common")
  local st, T0
  if from then
    lab.load(from.blob); st = C.copy_st(from.st); T0 = from.T
  else
    C.start(lab, { seed = spec.seed, cpu = spec.cpu })
    if spec.setup then spec.setup(lab) end
    st = nil; T0 = 0
    if ring and ring.every then ring[0] = { blob = lab.save(), st = { cross = {}, rooms = {}, d0 = {}, d1 = {}, room0 = lab.active_room() }, T = 0 } end
  end
  local stuck = spec.stuck or 40
  local maxT = to or spec.max or 4000
  local best_x, best_t = -1e9, T0
  local blocked = 0
  if from and from.st.best_x then best_x, best_t, blocked = from.st.best_x, from.st.best_t, from.st.blocked or 0 end
  st = C.play(lab, function(T) return P.buttons(plan, T, spec.base) end, spec.opp, { t0 = T0, st = st, max = maxT - T0,
    each = function(T, lab, s)
      if spec.each then spec.each(T, lab, s) end
      local x = lab.p(0).x * (spec.dir or 1)
      if x > best_x + 0.5 then best_x, best_t = x, T end
      -- "blocked": standing in a fencing stance (state 1 armed / 2 unarmed) on the ground for many ticks
      local p0 = lab.p(0)
      if p0.grounded and (p0.state == 1 or p0.state == 2) then blocked = blocked + 1 else blocked = 0 end
      s.best_x, s.best_t, s.blocked = best_x, best_t, blocked
      local q = lab.p(1)
      s.gaps = s.gaps or {}
      s.gaps[T] = (q.state ~= 8 and q.state ~= 9) and (q.x - p0.x) * (spec.dir or 1) or 9999
      s.gaps[T - 200] = nil
      if ring and (not ring.every or T % ring.every == 0) then
        ring[T] = { blob = lab.save(), st = C.copy_st(s), T = T }
        if ring.keep then ring[T - ring.keep] = nil end
      end
    end,
    stop = function(T, lab, s)
      if spec.stop and spec.stop(T, lab, s) then return true end
      if T - best_t > stuck then s.stalled = true return true end
      if spec.block_limit and blocked > spec.block_limit then s.stalled = true; s.best_t = T - blocked; return true end
      return false
    end })
  st.best_x, st.best_t = best_x, best_t
  return st
end

local function ok(st) return st.t_end and #st.d0 == 0 end
P.ok = ok

local function value(st)
  if ok(st) then return 1e6 - st.t_end end
  local v = (st.best_x or 0) * 1.0
  if #st.d0 > 0 then return v - 5000 end
  if st.stalled then return v - 2000 end
  return v + (spec_bonus or 0)
end
P.value = value

-- Greedy construction. actions: { name = ..., parts = { {dt, buttons, n}, ... } }.
function P.build(lab, plan, spec, actions, log, opts)
  opts = opts or {}
  local W, H = opts.window or 70, opts.horizon or 160
  local banned = {}
  local fixed = #plan          -- groups given by the caller are never removed
  local inserted = {}
  local noprog = 0
  local lastbest, lastdied, undone = -1e9, false, false
  for iter = 1, opts.max_groups or 40 do
    local ring = { keep = W + (spec.stuck or 40) + 8 }
    local st = P.sim(lab, plan, spec, nil, nil, ring)
    if ok(st) then
      if log then log(("build: finished at %d with %d groups"):format(st.t_end, #plan)) end
      return st
    end
    local L = st.best_t
    -- progress is judged on the full replay (a candidate scored from a save state can look better than it is)
    if iter > 1 and not undone then
      if (st.best_x or -1e9) > lastbest + 1 or (#st.d0 == 0 and lastdied) then noprog = 0 else noprog = noprog + 1 end
    end
    undone = false
    if (st.best_x or -1e9) > lastbest then lastbest = st.best_x end
    lastdied = #st.d0 > 0
    if opts.value_hook then opts.value_hook(st) end
    local bestv, beste = nil, nil
    local maxx = -1e9
    local cand = actions
    if opts.near_actions then
      local near = false
      for k = math.max(1, L - W), L + 2 do local g = st.gaps and st.gaps[k]; if g and g > -40 and g < (opts.near or 170) then near = true end end
      if near then cand = opts.near_actions end
    end
    local k0 = math.max(opts.min_t or 1, L - W)
    for k = k0, math.max(L + 2, k0 + 20) do
      local from = ring[k - 1]
      if from or k == 1 then
        for _, a in ipairs(cand) do
          if banned[a.name .. "@" .. k] or banned[a.name .. "@" .. (k - 1)] or banned[a.name .. "@" .. (k + 1)]
            or banned[a.name .. "@" .. (k - 2)] or banned[a.name .. "@" .. (k + 2)] then goto continue end
          for _, g0 in ipairs(plan) do if g0.t == k and g0.name == a.name then goto continue end end
          local trial = clone(plan)
          trial[#trial + 1] = { t = k, name = a.name, parts = a.parts }
          sorted(trial)
          local s2 = P.sim(lab, trial, spec, k > 1 and from or nil, k + H)
          local v = value(s2)
          if ok(s2) then maxx = 1e9 elseif (s2.best_x or 0) > maxx then maxx = s2.best_x end
          if opts.score then v = opts.score(s2, v) end
          if not bestv or v > bestv then bestv, beste = v, { t = k, name = a.name, parts = a.parts } end
          ::continue::
        end
      end
    end
    if not beste or noprog > (opts.patience or 3) then
      -- several presses in a row got no further: undo them and ban the first of them
      local first
      for u = 1, noprog - 1 do
        local last = table.remove(inserted)
        if not last then break end
        for i, g in ipairs(plan) do if g == last then table.remove(plan, i) break end end
        first = last
      end
      noprog = 0; undone = true; lastbest = -1e9
      if not first then if log then log("build: nothing to undo") end return st end
      banned[first.name .. "@" .. first.t] = true
      if log then log(("build %d: dead end near %d -> undo back to before %s@%d (banned)"):format(iter, L, first.name, first.t)) end
      goto nextiter
    end
    plan[#plan + 1] = beste
    inserted[#inserted + 1] = beste
    sorted(plan)
    if log then log(("build %d: stall/fail near %d (x %.0f%s) -> %s at %d (value %.1f)"):format(iter, L, st.best_x,
      #st.d0 > 0 and ", died" or "", beste.name, beste.t, bestv)) end
    ::nextiter::
  end
  return P.sim(lab, plan, spec)
end

-- Refinement on the end tick. Moves per group: shift it alone by -r..r, shift it and every later group
-- by -r..r, delete it. Uses save states every 10 ticks of the current best run.
function P.refine(lab, plan, spec, r, log, passes)
  local function full()
    local ring = { every = 10 }
    local s = P.sim(lab, plan, spec, nil, nil, ring)
    return s, ring
  end
  local base, ring = full()
  local bestT = ok(base) and base.t_end or 1e9
  local function from_for(t)
    local k = math.floor((t - 1) / 10) * 10
    while k > 0 and not ring[k] do k = k - 10 end
    return k > 0 and ring[k] or nil
  end
  for pass = 1, passes or 2 do
    local improved = false
    local i = 1
    while i <= #plan do
      local g = plan[i]
      local t0 = g.t
      local start_from = from_for(t0 - r)
      local bestmove = nil
      for d = -r, r do
        if d ~= 0 and t0 + d >= 1 then
          -- single shift
          g.t = t0 + d
          local s = P.sim(lab, plan, spec, start_from)
          if ok(s) and s.t_end < bestT then bestT, bestmove = s.t_end, { "single", d } end
          g.t = t0
          -- suffix shift
          for j = i, #plan do plan[j].t = plan[j].t + d end
          s = P.sim(lab, plan, spec, start_from)
          if ok(s) and s.t_end < bestT then bestT, bestmove = s.t_end, { "suffix", d } end
          for j = i, #plan do plan[j].t = plan[j].t - d end
        end
      end
      -- deletion
      table.remove(plan, i)
      local s = P.sim(lab, plan, spec, start_from)
      if ok(s) and s.t_end <= bestT then
        bestT = s.t_end
        bestmove = { "delete" }
      else
        table.insert(plan, i, g)
      end
      if bestmove then
        if bestmove[1] == "single" then g.t = t0 + bestmove[2]
        elseif bestmove[1] == "suffix" then for j = i, #plan do plan[j].t = plan[j].t + bestmove[2] end end
        sorted(plan)
        improved = true
        if log then log(("refine: group %d (%s@%d) %s %s -> %d"):format(i, g.name, t0, bestmove[1], tostring(bestmove[2] or ""), bestT)) end
        base, ring = full()
      end
      if not bestmove or bestmove[1] ~= "delete" then i = i + 1 end
    end
    if log then log(("refine pass %d: end %s"):format(pass, tostring(bestT))) end
    if not improved then break end
  end
  return bestT
end

-- Window of each group alone: end tick (or D = runner died, x = did not finish) for shifts -k..k.
function P.windows(lab, plan, spec, k)
  local out = {}
  for i, g in ipairs(plan) do
    local t0 = g.t
    local cells = {}
    for d = -k, k do
      g.t = t0 + d
      local s = P.sim(lab, plan, spec)
      cells[#cells + 1] = ok(s) and tostring(s.t_end) or (#s.d0 > 0 and "D" or "x")
    end
    g.t = t0
    out[i] = cells
  end
  return out
end

function P.fmt(plan)
  local parts = {}
  for _, g in ipairs(plan) do parts[#parts + 1] = ("%s@%d"):format(g.name, g.t) end
  return table.concat(parts, " ")
end

-- Standard actions (P0 running right).
P.A = {
  jump = { name = "jump", parts = { { 0, "right+jump", 1 } } },
  hop = { name = "hop", parts = { { 0, "jump", 1 } } },
  slide = { name = "slide", parts = { { 0, "right+down+jump", 1 }, { 1, "right+down", 14 } } },
  slidec = { name = "slidec", parts = { { 0, "right+down+jump", 1 }, { 1, "right+down", 14 }, { 15, "right+jump", 1 } } },
  throw = { name = "throw", parts = { { 0, "right+attack", 18 } } },
  throwd = { name = "throwd", parts = { { 0, "right+attack", 13 }, { 13, "right+down+attack", 5 } } },
  throwu = { name = "throwu", parts = { { 0, "right+attack", 13 }, { 13, "right+up+attack", 5 } } },
  fleche = { name = "fleche", parts = { { 0, "right+attack", 1 } } },
  flecheu = { name = "flecheu", parts = { { 0, "right+up", 6 }, { 6, "right+up+attack", 1 }, { 7, "right+up", 10 } } },
  fleched = { name = "fleched", parts = { { 0, "right+down", 6 }, { 6, "right+down+attack", 1 }, { 7, "right+down", 10 } } },
  stabu = { name = "stabu", parts = { { 0, "up+attack", 1 }, { 1, "up", 10 } } },
  stabd = { name = "stabd", parts = { { 0, "down+attack", 1 }, { 1, "down", 10 } } },
  wait = { name = "wait", parts = { { 0, "", 6 } } },
  duckpick = { name = "duckpick", parts = { { 0, "down+jump", 1 }, { 1, "down", 4 } } },
}

for d = 6, 26, 4 do
  P.A["jj" .. d] = { name = "jj" .. d, parts = { { 0, "right+jump", 1 }, { d, "right+jump", 1 } } }
end
-- names: list of action names; "jj" expands to every jj<d>
function P.acts(names)
  local l = {}
  for _, n in ipairs(names) do
    if n == "jj" then for d = 6, 26, 4 do l[#l + 1] = P.A["jj" .. d] end else l[#l + 1] = assert(P.A[n], n) end
  end
  return l
end

return P
