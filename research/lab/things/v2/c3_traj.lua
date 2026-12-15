-- c3: target-practice trajectories (map sky: floor top y=160, left wall x<544 rows 2-9 (top y=32), no ceiling).
-- For each performer state x 11 aims: height h of the sword above the thrower's floor feet line at every 16 px of
-- horizontal distance from the feet at the PRESS tick, the tick (from the press) it gets there, first landing, apex,
-- how far it stays lethal. Kill rule for a standing target on the same floor: h in [-6, +9].
local T, F
local X0 = 600
local FLOORFEET -- feet y on the floor

local AIMS = {
  { "N", function(P) return {} end },
  { "U1", function(P) return { {P + 14, P + 14, "up"} } end },
  { "U2", function(P) return { {P + 13, P + 14, "up"} } end },
  { "U3", function(P) return { {P + 12, P + 14, "up"} } end },
  { "U4", function(P) return { {P + 11, P + 14, "up"} } end },
  { "U", function(P) return { {P, P + 14, "up"} } end },
  { "D1", function(P) return { {P + 14, P + 14, "down"} } end },
  { "D2", function(P) return { {P + 13, P + 14, "down"} } end },
  { "D3", function(P) return { {P + 12, P + 14, "down"} } end },
  { "D4", function(P) return { {P + 11, P + 14, "down"} } end },
  { "D", function(P) return { {P, P + 14, "down"} } end },
}

local function states()
  local S = {}
  S[#S + 1] = { "stand", {}, function(P) return { {P - 1, P + 40, "right"} } end, 12 }
  S[#S + 1] = { "run40", {}, function(P) return { {1, P + 40, "right"} } end, 41 }
  for _, j in ipairs({ 1, 2, 6, 10, 14, 18, 22, 26, 30, 34 }) do
    S[#S + 1] = { "sjump" .. j, {}, function(P) return { {1, 1, "jump"} } end, j }
  end
  for _, j in ipairs({ 2, 10, 18, 26, 34 }) do
    S[#S + 1] = { "rjump" .. j, {}, function(P) return { {1, P + 40, "right"}, {31, 31, "jump"} } end, 30 + j }
  end
  for _, k in ipairs({ 1, 10, 20 }) do
    S[#S + 1] = { "fall" .. k, { fall = true }, function(P) return {} end, k } -- placed 40 px above the floor
  end
  S[#S + 1] = { "cling", { cling = true }, function(P) return { {1, 400, "left"} } end, 10 }
  for _, k in ipairs({ 2, 8, 16 }) do
    S[#S + 1] = { "walljump" .. k, { cling = true }, function(P) return { {1, 1, "jump+right"}, {2, 60, "right"} } end, k }
  end
  return S
end

local function prep(lab, st)
  local o = st[2]
  lab.reset()
  lab.place(1, { x = 536, from_y = 0, facing = -1, sword = true })
  lab.place(0, { x = o.x or X0, facing = 1, sword = true })
  T.clear_swords(lab)
  lab.run(10, nil, nil, { log = false })
  FLOORFEET = FLOORFEET or lab.p(0).y
  if o.fall then
    lab.place(0, { x = X0, y = FLOORFEET - 40, vy = 0, facing = 1 })
  elseif o.cling then
    lab.place(0, { x = 562, facing = -1 })
    lab.run(3, nil, nil, { log = false })
    lab.run(80, { {1, 1, "jump"}, {1, 80, "left"} }, nil, { log = false, stop = function(t, lab)
      return lab.peek(0, 0x88, "u8") ~= 0 and lab.p(0).vy >= -0.01 and t > 5 end })
  end
end

local function fly(lab, st, aim)
  prep(lab, st)
  local P = st[4]
  local segs = st[3](P)
  segs[#segs + 1] = { P, P + 20, "attack" }
  for _, s in ipairs(aim[2](P)) do segs[#segs + 1] = s end
  local w = T.watch(lab, 0)
  local px, py
  lab.run(P + 420, segs, nil, { log = false, each = function(t, lab)
    w.each(t, lab)
    if t == P then local p = lab.p(0); px, py = p.x, p.y end
  end, stop = function(t) return w.gone or (w.trace[#w.trace] and w.trace[#w.trace].lie ~= 0) end })
  return w, P, px, py
end

return function(lab)
  T = lab.include("tl"); F = T.F
  lab.section("TR trajectories: h = height above the floor feet line (px, up positive) at each 16 px from the feet at the press; t = ticks from the press")
  for _, st in ipairs(states()) do
    for _, aim in ipairs(AIMS) do
      local w, P, px, py = fly(lab, st, aim)
      local tr = w.trace
      if #tr == 0 then
        lab.note(F("TR %s %s: no throw (%s)", st[1], aim[1], w.seqs()))
      else
        local r = tr[1]
        local hs, ts = {}, {}
        local nextx = 16
        local land, apexh, apexdx, lethal
        apexh = -999
        local f = w.p.f
        local d1 = (tr[1].x - px) * f
        while nextx < d1 do hs[#hs + 1] = "-"; ts[#ts + 1] = "-"; nextx = nextx + 16 end
        for k = 1, #tr do
          local s = tr[k]
          local dx = (s.x - px) * f
          local h = FLOORFEET - s.y
          if h > apexh then apexh = h; apexdx = dx end
          if k > 1 then
            local q = tr[k - 1]
            local qdx = (q.x - px) * f
            while dx >= nextx and qdx < nextx and not land do
              local a = (nextx - qdx) / (dx - qdx)
              local hh = FLOORFEET - (q.y + a * (s.y - q.y))
              hs[#hs + 1] = F("%d", math.floor(hh + 0.5))
              ts[#ts + 1] = F("%d", q.t - P + 1)
              nextx = nextx + 16
            end
            if not land and q.vy > 0 and s.vy <= 0 and math.abs(s.vy) < q.vy then land = s; land.dx = dx end
            if not land and q.vx * s.vx < 0 then land = s; land.dx = dx; land.wall = true end
          end
          if (s.vx * s.vx + s.vy * s.vy) >= 0.5 then lethal = dx end
        end
        lab.note(F("TR %s %s | rel +%d at dx %.1f h %.1f v(%.2f,%.2f) | press feet h %.1f | apex h %.0f at dx %.0f | land dx %.0f t+%d h %.0f%s | lethal to dx %.0f",
          st[1], aim[1], w.t0 - P, (r.x - px) * f, FLOORFEET - r.y, r.vx, r.vy, FLOORFEET - py, apexh, apexdx,
          land and land.dx or -1, land and (land.t - P) or -1, land and (FLOORFEET - land.y) or 0, land and land.wall and " WALL" or "", lethal or -1))
        lab.note("   h@16: " .. table.concat(hs, ","))
        lab.note("   t@16: " .. table.concat(ts, ","))
      end
    end
  end
end
