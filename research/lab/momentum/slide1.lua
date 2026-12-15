return function(lab)
  local C = lab.include("common")
  local function prep(armed, dir, k)
    local x0 = dir == 1 and 545 or 1039
    C.setup(lab, x0, dir, armed, dir == 1 and 1045 or 539)
    if k > 0 then lab.run(k, dir == 1 and "right" or "left", nil, { log = false }) end
    return lab.p(0)
  end
  local function dname(dir) return dir == 1 and "right" or "left" end
  -- S1: slide distance table by run ticks before the press (same-tick down+jump, keep dir+down)
  lab.section("S1 slide table")
  for _, armed in ipairs({ false, true }) do
    for _, dir in ipairs({ 1, -1 }) do
      for _, k in ipairs({ 3, 4, 5, 6, 7, 8, 10, 12, 15, 20, 30, 40, 60, 90 }) do
        local p = prep(armed, dir, k)
        local v0, xs = p.vx, p.x
        local d = dname(dir)
        local tr = C.trace(lab, 260, { {1, 260, d .. "+down"}, {1, 1, "jump"} })
        local s_start, s_end1, peak = -1, -1, 0
        for t = 1, #tr do
          if s_start < 0 and tr[t].st == "duck" and tr[t].aux == 1 then s_start = t end
          if s_start > 0 and s_end1 < 0 and math.abs(tr[t].vx) <= 1 then s_end1 = t end
          if math.abs(tr[t].vx) > peak then peak = math.abs(tr[t].vx) end
        end
        local dist_fast = s_end1 > 0 and math.abs(tr[s_end1].x - xs) or -1
        -- crawl start: first tick after s_end1 where |vx| == 0.25
        local crawl = -1
        for t = math.max(1, s_end1), #tr do if s_end1 > 0 and math.abs(math.abs(tr[t].vx) - 0.25) < 1e-4 then crawl = t break end end
        lab.note(("slide armed=%s dir=%d k=%d v0=%.3f start=%d vx@start=%.3f peak=%.3f t(|v|<=1)=%d dist_to_1=%.1f crawl_t=%d dist@crawl=%.1f states=%s"):format(
          tostring(armed), dir, k, v0, s_start, s_start > 0 and tr[s_start].vx or 0, peak, s_end1, dist_fast, crawl,
          crawl > 0 and math.abs(tr[crawl].x - xs) or -1, C.states(tr)))
        if k == 90 and dir == 1 then lab.note("  vx: " .. C.strace(tr, 1, 70)) end
      end
    end
  end
  -- S2: button order: down at tick D, jump at tick J (relative to tick 10 of a full-speed run). dir held throughout.
  lab.section("S2 button order")
  for _, armed in ipairs({ false, true }) do
    local rows = {}
    for _, D in ipairs({ -1, 0, 1, 2, 3, 4, 5, 6 }) do
      local cells = {}
      for _, J in ipairs({ 0, 1, 2, 3, 4, 5, 6, 8, 10, 11, 12 }) do
        prep(armed, 1, 80)
        local inp = { {1, 120, "right"}, {J + 1, J + 1, "jump"} }
        if D >= 0 then inp[#inp + 1] = { D + 1, 120, "down" } end
        local tr = C.trace(lab, 120, inp)
        local out = "run"
        for t = 1, #tr do
          if tr[t].st == "duck" then out = (tr[t].aux == 1 and "S" or "D") .. (t - 1) break end
          if tr[t].st == "jump" then out = "J" .. (t - 1) break end
          if tr[t].st == "stance" then out = "st" .. (t - 1) break end
        end
        cells[#cells + 1] = out
      end
      lab.note(("order armed=%s down@%d jump@0,1,2,3,4,5,6,8,10,11,12: %s"):format(tostring(armed), D, table.concat(cells, " ")))
    end
  end
  -- S3: exits during a full-speed slide: action at slide tick e
  lab.section("S3 exits")
  local actions = {
    release_down = function(e) return { {1, 1, "right+down+jump"}, {2, e, "right+down"}, {e + 1, 200, "right"} } end,
    release_all = function(e) return { {1, 1, "right+down+jump"}, {2, e, "right+down"} } end,
    jump = function(e) return { {1, 1, "right+down+jump"}, {2, 200, "right+down"}, {e + 1, e + 1, "jump"} } end,
    attack = function(e) return { {1, 1, "right+down+jump"}, {2, 200, "right+down"}, {e + 1, e + 1, "attack"} } end,
    back = function(e) return { {1, 1, "right+down+jump"}, {2, e, "right+down"}, {e + 1, 200, "left+down"} } end,
    nodir = function(e) return { {1, 1, "right+down+jump"}, {2, e, "right+down"}, {e + 1, 200, "down"} } end,
  }
  for _, armed in ipairs({ false, true }) do
    for _, an in ipairs({ "release_down", "release_all", "jump", "attack", "back", "nodir" }) do
      for _, e in ipairs({ 1, 5, 10, 14, 15, 16, 20, 30, 45 }) do
        local p = prep(armed, 1, 80)
        local xs = p.x
        local tr = C.trace(lab, 200, actions[an](e))
        -- after e: speed at e+1..e+5, state sequence, distance at 200
        lab.note(("exit armed=%s %s@%d: vx@e=%.2f vx@e+3=%.2f vx@e+10=%.2f dist200=%.1f states=%s"):format(tostring(armed), an, e,
          tr[math.max(1, e)].vx, tr[e + 3].vx, tr[e + 10].vx, tr[200].x - xs, C.states(tr)))
      end
    end
  end
end
