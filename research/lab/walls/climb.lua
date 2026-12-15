-- wall jump chains, climb heights, down-kick. Map: blankarmed
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  -- single wall cols 20-21, 18 tiles high (rows 4..21); face x = 848 (left side), 880 (right side)
  local function W1() C.wall(20, 21, 18) end
  lab.reset(); W1()
  lab.note(("check: solid(847,340)=%s solid(848,340)=%s solid(879,340)=%s solid(880,340)=%s solid(850,63)=%s solid(850,64)=%s p0y=%.2f"):format(
    tostring(lab.solid(847,340)), tostring(lab.solid(848,340)), tostring(lab.solid(879,340)), tostring(lab.solid(880,340)),
    tostring(lab.solid(850,63)), tostring(lab.solid(850,64)), lab.p(0).y))

  lab.section("A down wall kick")
  -- ground jump t1, press jump at k with down held over [k+a, k+b]
  local rows = {}
  for k = 6, 16, 2 do rows[#rows+1] = k end
  local cols = { "d:k-3..", "d:k-1..", "d:k..", "d:k only", "d:k+1..", "none" }
  lab.table("down kick: wall right of player; cell = vx/vy after the wall jump (vy 0.15 = flat)", rows, cols, function(k, c)
    C.setup(lab, 846, { draw = W1 })
    local inp = { {1,1,"jump"}, {k,k,"jump"} }
    if c == "d:k-3.." then inp[#inp+1] = {k-3, 80, "down"} end
    if c == "d:k-1.." then inp[#inp+1] = {k-1, 80, "down"} end
    if c == "d:k.." then inp[#inp+1] = {k, 80, "down"} end
    if c == "d:k only" then inp[#inp+1] = {k, k, "down"} end
    if c == "d:k+1.." then inp[#inp+1] = {k+1, 80, "down"} end
    local rec = C.trace(lab, 80, inp)
    local t = C.first(rec, function(r) return r.wj >= 1 end)
    if not t then return "no" end
    -- horizontal distance until landing
    local tl = C.first(rec, function(r, tt) return tt > t and r.grounded end)
    return ("t%d %.2f/%.2f land+%s x%.0f"):format(t, rec[t].vx, rec[t].vy, tl and (tl - t) or "-", tl and rec[tl].x or 0)
  end, { corner = "k" })

  lab.section("B mash chains")
  -- mash: jump pressed on every odd tick
  local function mash(t) return (t % 2 == 1) and "jump" or "" end
  local shafts = {
    { "wall R side", function() W1() end, 846, "right" },
    { "wall L side", function() W1() end, 882, "left" },
  }
  for w = 1, 4 do
    shafts[#shafts+1] = { "shaft w"..w, function() C.wall(10, 10, 18); C.wall(11 + w, 11 + w, 18) end, C.cx(11) + 2, "left" }
  end
  for _, sh in ipairs(shafts) do
    for _, hold in ipairs({ "toward", "none", "next", "away" }) do
      C.setup(lab, sh[3], { draw = sh[2] })
      local dir = sh[4]
      local h = hold
      if hold == "away" then h = "toward"; dir = (sh[4] == "left") and "right" or "left" end
      local r = C.climb(lab, { hold = h, dir = dir, extra = function(t) return mash(t) end, n = 200 })
      local parts = {}
      for i, t in ipairs(r.wjt) do parts[#parts+1] = ("t%d y%.1f vy%.2f"):format(t, FL - r.rec[t].y, r.rec[t].vy) end
      lab.note(("mash %-12s hold %-6s: apex %.1f px at t%d, wjs %d [%s] final %s"):format(sh[1], hold, r.apex, r.tapex, r.wj,
        table.concat(parts, "; "), C.fmt(r.last)))
    end
  end
end
