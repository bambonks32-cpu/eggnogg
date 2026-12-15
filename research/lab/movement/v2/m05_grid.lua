-- m05: exhaustive grids for single-wall mounting and shaft exits (tile-edited, ENV=flat)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3, btn = C.P, lab.note, lab.section, C.f2, C.f3, C.btn
local WC = 20
local FACE = C.tx(WC)
local VG = { -2.06, -1.7, -1.3, -0.9, -0.5, -0.1, 0.3, 9 }   -- 9 = wait for cling hang (vy==0 for 3 ticks)

-- policy: dirmode "toward" (single wall) or "motion" (shaft); v1..v3 thresholds; delay a after each wj before steering
local function run_policy(startx, v, a, dirmode, walls, goal, maxt, sw, initdir)
  C.setup{ x = startx, sword = sw, facing = initdir or 1 }
  local y0 = P(0).y
  local lastwj, wjt, hang = 0, -100, 0
  local rows = C.trace(maxt, function(t, p)
    if t == 1 then return btn(initdir == -1 and "left" or "right", "jump") end
    if p.wj ~= lastwj then lastwj = p.wj; wjt = t end
    -- nearest wall
    local best, wd = 1e9, 0
    for _, w in ipairs(walls) do
      if p.x <= w[1] and w[1] - p.x < best then best, wd = w[1] - p.x, 1 end
      if p.x >= w[2] and p.x - w[2] < best then best, wd = p.x - w[2], -1 end
    end
    local dir
    if t - wjt < a then dir = 0
    elseif dirmode == "toward" then dir = wd
    else dir = (p.vx > 0.05) and 1 or ((p.vx < -0.05) and -1 or wd) end
    if math.abs(p.vy) < 0.01 and p.c88 ~= 0 then hang = hang + 1 else hang = 0 end
    local j
    if p.st == "jump" and p.wj < 3 and best < 6 then
      local th = v[p.wj + 1]
      if (th == 9 and hang >= 3) or (th ~= 9 and p.vy >= th) then if t % 2 == 0 then j = "jump" end end
    end
    return btn(dir == 1 and "right" or (dir == -1 and "left" or ""), j)
  end, function(t, p) return goal(p) or p.dead end)
  local mn, _, tmn = C.minmax(rows, "y")
  return (goal(rows[#rows]) and not rows[#rows].dead) and #rows or nil, y0 - mn, rows, tmn
end
local function grid(label, startx, dirmode, walls, goal, maxt, avals, initdir)
  local best, bh, bv, ba, bestH, bestHv = nil, -1, nil, nil, -1, nil
  local n, okn = 0, 0
  for _, a in ipairs(avals) do for _, v1 in ipairs(VG) do for _, v2 in ipairs(VG) do for _, v3 in ipairs(VG) do
    local v = { v1, v2, v3 }
    local t, h = run_policy(startx, v, a, dirmode, walls, goal, maxt, false, initdir)
    n = n + 1
    if t then okn = okn + 1 end
    if t and (not best or t < best) then best, bv, ba = t, v, a end
    if h > bestH then bestH, bestHv = h, { v1, v2, v3, a } end
  end end end end
  local s = "-"
  if best then
    local t, h, rows = run_policy(startx, bv, ba, dirmode, walls, goal, maxt, false, initdir)
    local seq = {}
    for k = 2, #rows do if rows[k].wj ~= rows[k-1].wj then seq[#seq+1] = ("wj%d@t%d h%.1f"):format(rows[k].wj, k, 143.85 - rows[k].y) end end
    local ta = run_policy(startx, bv, ba, dirmode, walls, goal, maxt, true, initdir)
    s = ("fastest %d ticks (armed same inputs: %s) v=%s,%s,%s a=%d | %s"):format(best, tostring(ta), bv[1], bv[2], bv[3], ba, table.concat(seq, " "))
  end
  note(("%s: %d/%d policies succeed | %s | max height %.2f px with v=%s,%s,%s a=%d"):format(label, okn, n, s, bestH, bestHv[1], bestHv[2], bestHv[3], bestHv[4]))
end

sec("A single wall, start touching the face, hold toward: mount h-tile wall")
for _, h in ipairs({3, 4}) do
  C.BUILD = function() C.box(WC, 9 - h, WC + 1, 8, true) end
  local top = C.fy(9 - h)
  grid("single wall h" .. h, FACE - 0.01, "toward", { { FACE, C.tx(WC + 2) } },
    function(p) return p.grounded and math.abs(p.y - top) < 0.5 end, 200, { 0, 3 })
end
sec("A2 single wall h4 with a running start (jump at gap J), then same grid (a=0)")
C.BUILD = function() C.box(WC, 5, WC + 1, 8, true) end
-- run start: we emulate by placing with vx; lab.place supports vx
for _, J in ipairs({0, 8, 16, 24}) do
  local best
  for _, v1 in ipairs(VG) do for _, v2 in ipairs(VG) do for _, v3 in ipairs(VG) do
    C.setup{ x = FACE - J - 0.01, sword = false }
    lab.poke(0, 0x34, "f32", 2.52)
    local lastwj, hang = 0, 0
    local rows = C.trace(220, function(t, p)
      if t == 1 then return "right+jump" end
      if math.abs(p.vy) < 0.01 and p.c88 ~= 0 then hang = hang + 1 else hang = 0 end
      local j
      if p.st == "jump" and p.wj < 3 and FACE - p.x < 6 then
        local th = ({ v1, v2, v3 })[p.wj + 1]
        if (th == 9 and hang >= 3) or (th ~= 9 and p.vy >= th) then if t % 2 == 0 then j = "jump" end end
      end
      return btn("right", j) end, function(t, p) return (p.grounded and math.abs(p.y - C.fy(5)) < 0.5) or p.dead end)
    if rows[#rows].grounded and math.abs(rows[#rows].y - C.fy(5)) < 0.5 then if not best or #rows < best then best = #rows end end
  end end end
  note(("h4 with 2.52 run-in, jump at gap %d: fastest mount %s"):format(J, tostring(best)))
end

sec("B shafts: exit (land on top) when walls are H tiles, width w, start in the middle; dir = with motion")
for _, H in ipairs({3, 4, 5}) do
  for _, w in ipairs({1, 2, 3, 4}) do
    local L0 = 16
    C.BUILD = function() C.box(L0 - 2, 9 - H, L0 - 1, 8, true); C.box(L0 + w, 9 - H, L0 + w + 1, 8, true) end
    local top = C.fy(9 - H)
    local walls = { { C.tx(L0 - 2), C.tx(L0) }, { C.tx(L0 + w), C.tx(L0 + w + 2) } }
    grid(("shaft H%d w%d"):format(H, w), C.tx(L0) + w * 8 - 2, "motion", walls,
      function(p) return p.grounded and math.abs(p.y - top) < 0.5 end, 260, { 0 })
  end
end
end
