-- m04: wall-jump window, climbing search on single walls and shafts (tile-edited, ENV=flat)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3, btn = C.P, lab.note, lab.section, C.f2, C.f3, C.btn
math.randomseed(12345)

sec("0 parking check: start at 540 run right")
C.setup{ x = 540, sword = false }
local r0 = C.trace(5, function() return "right" end)
note(("p1 x%.1f y%.1f st %s ; p0 states %s %s vx %.3f"):format(P(1).x, P(1).y, P(1).st, r0[1].st, r0[2].st, r0[2].vx))

local WC = 20
local FACE = C.tx(WC)
sec("A wall-jump trigger distance (falling in air at gap g from a 6-tile wall face), press jump at t10")
C.BUILD = function() C.box(WC, 3, WC + 1, 8, true) end
for _, sw in ipairs({false, true}) do
  local out = {}
  for _, g in ipairs({0, 1, 3, 5, 5.5, 5.9, 5.99, 6.0, 6.01, 6.1, 6.5, 7}) do
    for _, side in ipairs({1, -1}) do
      local x = side == 1 and (FACE - g - 0.001) or (C.tx(WC + 2) + g)
      C.setup{ x = x, y = 60, sword = sw, settle = 1 }
      local r = C.trace(14, function(t) return t == 10 and "jump" or "" end)
      local wj = C.first(r, function(p) return p.wj > 0 end)
      out[#out+1] = ("g%s%s:%s"):format(tostring(g), side == 1 and "L" or "R", wj and ("t" .. wj .. "/vx" .. f2(r[wj].vx)) or "-")
    end
  end
  note((sw and "armed " or "unarmed ") .. table.concat(out, " "))
end
sec("A2 coyote from mid-air placement: placed in air, press jump at t1..8")
C.BUILD = nil
local out = {}
for k = 1, 8 do
  C.setup{ x = 700, y = 60, sword = false, settle = 1 }
  local r = C.trace(12, function(t) return t == k and "jump" or "" end)
  local j = C.first(r, function(p) return p.vy < -2 end)
  out[#out+1] = "k" .. k .. ":" .. tostring(j)
end
note("air-placed jump fires at: " .. table.concat(out, " "))

-- generic climb policy
-- prm: g0 (start gap or -1 run start), J (run jump gap), n (wall jumps), v[1..3] vy thresholds, a[0..3] ticks of mode m[0..3] (0 none,1 away,2 toward, 3 with-motion) then final mode f[k]
local function pick(t) return t[math.random(#t)] end
local function randprm(maxn)
  local p = { g0 = pick({0, 0, 0, 2, 4, 8, 12, 16, 24, 32, 48}), n = math.random(0, maxn or 3), v = {}, a = {}, m = {}, f = {}, atk = math.random() < 0.15 }
  for k = 0, 3 do p.a[k] = math.random(0, 14); p.m[k] = math.random(0, 3); p.f[k] = pick({2, 2, 3, 0}) end
  for k = 1, 3 do p.v[k] = pick({-2.06, -2.0, -1.5, -1.0, -0.5, 0, 0.3, 0.6, 1.0, 1.5, 2.0}) end
  return p
end
local function mutate(p)
  local q = { g0 = p.g0, n = p.n, v = {}, a = {}, m = {}, f = {}, atk = p.atk }
  for k = 0, 3 do q.a[k] = p.a[k]; q.m[k] = p.m[k]; q.f[k] = p.f[k] end
  for k = 1, 3 do q.v[k] = p.v[k] end
  local which = math.random(6)
  if which == 1 then q.g0 = math.max(0, q.g0 + math.random(-4, 4))
  elseif which == 2 then local k = math.random(0, 3); q.a[k] = math.max(0, q.a[k] + math.random(-3, 3))
  elseif which == 3 then local k = math.random(0, 3); q.m[k] = math.random(0, 3)
  elseif which == 4 then local k = math.random(1, 3); q.v[k] = q.v[k] + (math.random() - 0.5) * 0.6
  elseif which == 5 then q.n = math.random(0, 3)
  else local k = math.random(0, 3); q.f[k] = math.random(0, 3) end
  return q
end
local function pstr(p)
  return ("g0=%d n=%d v=%.2f,%.2f,%.2f a=%d,%d,%d,%d m=%d%d%d%d f=%d%d%d%d atk=%s"):format(p.g0, p.n, p.v[1], p.v[2], p.v[3], p.a[0], p.a[1], p.a[2], p.a[3], p.m[0], p.m[1], p.m[2], p.m[3], p.f[0], p.f[1], p.f[2], p.f[3], tostring(p.atk))
end
-- walls: list of {face_x_left, face_x_right} solid column ranges; nearest wall helper
local WALLS
local function near_wall(x)
  local best, dir = 1e9, 0
  for _, w in ipairs(WALLS) do
    if x <= w[1] then if w[1] - x < best then best, dir = w[1] - x, 1 end end
    if x >= w[2] then if x - w[2] < best then best, dir = x - w[2], -1 end end
  end
  return best, dir
end
-- run one climb trial; goal(p) -> true when done ; returns ticks or nil, max height
local function trial(prm, sw, startx, goal, maxt, initdir, record)
  C.setup{ x = startx, sword = sw, facing = initdir }
  local y0 = P(0).y
  local phase, pstart, lastwj, attacked = 0, 1, 0, false
  local rows = C.trace(maxt, function(t, p)
    if p.wj > lastwj then phase = p.wj; pstart = t; lastwj = p.wj end
    if p.wj < lastwj then lastwj = p.wj end
    local tw, wd = near_wall(p.x)
    local dir
    local k = math.min(phase, 3)
    local mode = (t - pstart < prm.a[k]) and prm.m[k] or prm.f[k]
    if t == 1 then return btn(initdir == 1 and "right" or "left", "jump") end
    local towardwall = wd
    local motion = (p.vx > 0.05) and 1 or ((p.vx < -0.05) and -1 or towardwall)
    if mode == 1 then dir = -towardwall elseif mode == 2 then dir = towardwall elseif mode == 3 then dir = motion else dir = 0 end
    local d = dir == 1 and "right" or (dir == -1 and "left" or "")
    local j
    if p.st == "jump" and p.wj < prm.n and tw <= 6 and p.vy >= prm.v[p.wj + 1] and t % 2 == 0 then j = "jump" end
    if prm.atk and not attacked and p.st == "jump" and p.wj >= prm.n and prm.n > 0 and t - pstart > prm.a[3] then attacked = true; j = "attack" end
    -- after attack ends allow 3 more wall jumps with the same thresholds
    if attacked and p.st == "jump" and p.wj < 3 and tw <= 6 and p.vy >= -2.0 and t % 2 == 1 then j = "jump" end
    return btn(d, j)
  end, function(t, p) return goal(p) or p.dead end)
  local mn = C.minmax(rows, "y")
  local done = goal(rows[#rows]) and not rows[#rows].dead
  return done and #rows or nil, y0 - mn, rows
end
local function search(label, sw, startx, goal, maxt, initdir, N, M, maxn)
  local best, bestp, besth = nil, nil, -1
  local function score(t, h) return t and (10000 - t) or h end
  for i = 1, N do
    local p = randprm(maxn); p.g0 = 0
    local t, h = trial(p, sw, startx, goal, maxt, initdir)
    if score(t, h) > score(best, besth) then best, bestp, besth = t, p, h end
  end
  for i = 1, M do
    local p = mutate(bestp)
    local t, h = trial(p, sw, startx, goal, maxt, initdir)
    if score(t, h) >= score(best, besth) then best, bestp, besth = t, p, h end
  end
  local t, h, rows = trial(bestp, sw, startx, goal, maxt, initdir)
  local seq = {}
  for k = 1, #rows do if rows[k].wj ~= (rows[k-1] and rows[k-1].wj or 0) or (k > 1 and rows[k].st ~= rows[k-1].st) then seq[#seq+1] = ("t%d %s w%d y%.1f"):format(k, rows[k].st, rows[k].wj, rows[k].y) end end
  note(("%s %s: best ticks %s, max height %.2f px | %s | %s"):format(label, sw and "armed" or "unarmed", tostring(t), besth, pstr(bestp), table.concat(seq, "; ")))
  return t, besth, bestp
end

sec("B single wall: get on top of an h-tile wall, start standing touching the wall (gap 0.01)")
for _, h in ipairs({2, 3, 4, 5}) do
  C.BUILD = function() C.box(WC, 9 - h, WC + 1, 8, true) end
  WALLS = { { FACE, C.tx(WC + 2) } }
  local top = C.fy(9 - h)
  local goal = function(p) return p.grounded and math.abs(p.y - top) < 0.5 end
  local t, hg, bp = search("wall h" .. h, false, FACE - 0.01, goal, 260, 1, 150, 250, 3)
  local ta, ha = trial(bp, true, FACE - 0.01, goal, 260, 1)
  note(("  same inputs armed: ticks %s height %.2f"):format(tostring(ta), ha))
end

sec("C shafts width w (walls 6 tiles high, open top): reach top of a wall")
for _, w in ipairs({1, 2, 3, 4}) do
  local L0 = 16                 -- left wall col 15, right wall col 16+w
  C.BUILD = function() C.box(L0 - 2, 3, L0 - 1, 8, true); C.box(L0 + w, 3, L0 + w + 1, 8, true) end
  WALLS = { { C.tx(L0 - 2), C.tx(L0) }, { C.tx(L0 + w), C.tx(L0 + w + 2) } }
  local top = C.fy(3)
  local goal = function(p) return p.grounded and math.abs(p.y - top) < 0.5 end
  local cx = C.tx(L0) + w * 8
  local t, hg, bp = search("shaft w" .. w, false, cx - 2, goal, 300, 1, 150, 250, 3)
  local ta, ha = trial(bp, true, cx - 2, goal, 300, 1)
  note(("  same inputs armed: ticks %s height %.2f"):format(tostring(ta), ha))
end
end
