return function(lab)
  local C = lab.include("common")
  local GOAL = 1000
  -- identify map
  local m = "flat"
  if lab.solid(890, 100) and lab.solid(890, 136) then m = "wall4"
  elseif lab.solid(890, 120) and lab.solid(890, 136) and lab.solid(1000, 120) then m = "step1"  -- placeholder
  end
  local fy = lab.floor_y(890, 60)
  if lab.solid(890, 136) and not lab.solid(890, 120) and lab.solid(1000, 136) then m = "step1" end
  if lab.solid(890, 120) and lab.solid(890, 136) and not lab.solid(890, 100) and not lab.solid(1000, 136) then m = "wall2" end
  if not lab.solid(890, 150) then m = "pit3" end
  if lab.solid(890, 120) and not lab.solid(890, 136) then m = "tun1" end
  if lab.solid(890, 104) and not lab.solid(890, 120) then m = "tun2" end
  if lab.solid(890, 88) and not lab.solid(890, 104) then m = "tun3" end
  if lab.solid(600, 120) and not lab.solid(890, 120) then m = "ledge2" end
  lab.note("map = " .. m)
  local function attempt(armed, strat, n)
    local x0 = m == "ledge2" and 560 or 560
    C.setup(lab, x0, 1, armed, 536)
    local ctx = { }
    local goal_t, dead_t, maxdx, px = -1, -1, 0, lab.p(0).x
    local evs = {}
    local lastcol = 0
    lab.run(n or 300, function(t, lab) return strat(t, lab, ctx) end, nil, { log = false, each = function(t, lab)
      local p = lab.p(0)
      if goal_t < 0 and p.x >= GOAL then goal_t = t end
      if dead_t < 0 and p.dead then dead_t = t end
      local d = p.x - px; px = p.x
      if d > maxdx then maxdx = d end
      local c = p.col
      if bit.band(c, 2) ~= 0 and bit.band(lastcol, 2) == 0 then evs[#evs + 1] = "ceil@" .. t .. string.format("(vx%.2f)", p.vx) end
      if bit.band(c, 4) ~= 0 and bit.band(lastcol, 4) == 0 then evs[#evs + 1] = "wallR@" .. t .. string.format("(vx%.2f x%.1f)", p.vx, p.x) end
      lastcol = c
    end, stop = function(t, lab) return goal_t > 0 or (dead_t > 0) end })
    return goal_t, dead_t, maxdx, table.concat(evs, " "), lab.p(0)
  end
  local function at(X, act) -- hold right; when x >= X do act (a string for one tick), then hold right
    return function(t, lab, ctx)
      local p = lab.p(0)
      if not ctx.done and p.x >= X then ctx.done = t; return act end
      return ctx.hold or "right"
    end
  end
  local strategies = {}
  local function add(name, f) strategies[#strategies + 1] = { name, f } end
  add("run", function() return "right" end)
  for X = 780, 876, 4 do add("jump@" .. X, at(X, "right+jump")) end
  for X = 780, 876, 4 do
    add("slide@" .. X, function(t, lab, ctx)
      local p = lab.p(0)
      if not ctx.done and p.x >= X then ctx.done = t; return "right+down+jump" end
      if ctx.done and not ctx.rel then
        -- keep sliding until past the feature (x > 990) or slow (<1.05), then release down
        if p.x > 985 or math.abs(p.vx) < 1.02 then ctx.rel = t end
        return "right+down"
      end
      return "right"
    end)
  end
  -- double jump attempts (wall jumps) for walls
  for X = 820, 868, 8 do
    add("jump@" .. X .. "+walljumps", function(t, lab, ctx)
      local p = lab.p(0)
      if not ctx.done and p.x >= X then ctx.done = t; return "right+jump" end
      if ctx.done and (t - ctx.done) % 6 == 5 then return "right+jump" end
      return "right"
    end)
  end
  for _, armed in ipairs({ false, true }) do
    local best, bestn = 1e9, ""
    local rows = {}
    for _, s in ipairs(strategies) do
      local g, d, mx, ev, p = attempt(armed, s[2])
      local tag = g > 0 and ("T" .. g) or (d > 0 and ("DEAD@" .. d) or ("stuck x=" .. string.format("%.0f", p.x)))
      rows[#rows + 1] = s[1] .. "=" .. tag
      if g > 0 and g < best then best = g; bestn = s[1] end
      if s[1] == "run" or s[1]:match("^slide@8[0-9][0-9]$") and (s[1] == "slide@860" or s[1] == "slide@868") or s[1] == "jump@860" then
        lab.note(("  detail armed=%s %s: %s maxdx=%.2f ev=%s"):format(tostring(armed), s[1], tag, mx, ev))
      end
    end
    lab.note(("course %s armed=%s best=%s T%d"):format(m, tostring(armed), bestn, best))
    lab.note("  all: " .. table.concat(rows, " "))
  end
end
